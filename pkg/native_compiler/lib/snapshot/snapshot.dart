// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:typed_data';

import 'package:cfg/ir/constant_value.dart';
import 'package:cfg/ir/field.dart';
import 'package:cfg/ir/functions.dart';
import 'package:cfg/ir/global_context.dart';
import 'package:cfg/ir/types.dart';
import 'package:cfg/utils/misc.dart';
import 'package:kernel/ast.dart' as ast;
import 'package:kernel/core_types.dart' show CoreTypes;
import 'package:kernel/src/printer.dart' as ast_printer show AstPrinter;
import 'package:kernel/external_name.dart' show getExternalName;
import 'package:kernel/type_algebra.dart' as ast_type_algebra;
import 'package:kernel/type_environment.dart'
    as ast_type_environment
    show StaticTypeContext;
import 'package:native_compiler/back_end/code.dart';
import 'package:native_compiler/back_end/code_metadata.dart';
import 'package:native_compiler/back_end/object_pool.dart';
import 'package:native_compiler/back_end/stub_code_generator.dart';
import 'package:native_compiler/configuration.dart';
import 'package:native_compiler/runtime/constant_objects.dart';
import 'package:native_compiler/runtime/names.dart';
import 'package:native_compiler/runtime/object_layout.dart';
import 'package:native_compiler/runtime/type_utils.dart';
import 'package:native_compiler/runtime/vm_defs.dart';
import 'package:vm/modular/transformations/pragma.dart';

/// Kinds of Dart snapshots.
/// Should match Snapshot::Kind enum in runtime/vm/snapshot.h.
enum SnapshotKind { full, fullJIT, fullAOT, module, invalid }

/// Dart snapshot constants.
class Snapshot {
  // Dart snapshot magic and header format.
  // Values of these constants should match corresponding constants
  // declared in Snapshot class in runtime/vm/snapshot.h.
  static const int magicValue = 0xdcdcf5f5;
  static const int magicOffset = 0;
  static const int lengthOffset = magicOffset + 4;
  static const int kindOffset = lengthOffset + 8;
  static const int headerSize = kindOffset + 8;

  /// Endianness for writing snapshots.
  /// All our targets are little-endian.
  static const Endian endianness = Endian.little;

  /// Version of module snapshot format.
  /// Should match ModuleSnapshot::kFormatVersion
  /// constant declared in runtime/vm/module_snapshot.cc.
  static const int moduleSnapshotFormatVersion = 1;
}

/// Predefined clusters in the module snapshots.
///
/// This enum should match ModuleSnapshot::PredefinedClusters
/// enum declared in runtime/vm/module_snapshot.cc.
enum PredefinedClusters {
  oneByteStrings,
  twoByteStrings,
  libraryRefs,
  libraries,
  libraryDependencyRefs,
  libraryDependencies,
  privateNames,
  qualifiedPrivateNames,
  scripts,
  lineStarts,
  classRefs,
  classes,
  fieldRefs,
  fields,
  functionRefs,
  closureFunctionRefs,
  closureRefs,
  closures,
  argumentsDescriptorRefs,
  recordShapeRefs,
  ints,
  doubles,
  records,
  typeParameters,
  interfaceTypes,
  functionTypes,
  recordTypes,
  typeParameterTypes,
  typeArguments,
  closureDatas,
  functions,
  lists,
  maps,
  sets,
  instances, // Separate cluster for every class.
  annotations,
  codes,
  icDatas,
  subtypeTestCaches,
  objectPools,
  exceptionHandlers,
  pcDescriptors,
  catchEntryMoves,
  compressedStackMaps,
  codeSourceMap,
}

/// Object pool entry kinds in the module snapshots.
///
/// This enum should match ModuleSnapshot::ObjectPoolEntryKind
/// enum declared in runtime/vm/module_snapshot.cc.
enum ObjectPoolEntryKind {
  objectRef,
  newObjectTags,
  staticFieldOffset,
  interfaceCall,
  dynamicCall,
  unboxedInt,
  unboxedDouble,
  nativeFunction,
}

/// Stages of post-load processing in module snapshots.
///
/// This enum should match DeserializationCluster::PostLoadStage
/// enum declared in runtime/vm/module_snapshot.cc.
enum PostLoadStage { finalize, canonicalize }

abstract base class SerializationCluster {
  /// Add [object] to the cluster and push its outgoing references.
  void trace(SnapshotSerializer serializer, Object object);

  /// Write the cluster type and information needed to
  /// reference imported objects.
  void writePreLoad(SnapshotSerializer serializer);

  /// Write information needed to allocate the cluster's objects.
  void writeAlloc(SnapshotSerializer serializer) {}

  /// Write contents of the cluster's objects.
  void writeFill(SnapshotSerializer serializer) {}

  /// Write information needed to post-process
  /// allocated objects (e.g. perform canonicalization).
  void writePostLoad(SnapshotSerializer serializer, PostLoadStage stage) {}
}

class SnapshotSerializer {
  // Discovered but not allocated yet.
  static const int unallocatedReference = -1;
  // The first allocated reference.
  static const int firstReference = 1;

  final TargetCPU targetCPU;
  final FunctionRegistry functionRegistry;
  final ObjectLayout objectLayout;
  final bool compilePlatform;
  int numBaseObjects = 0;
  int numObjects = 0;
  final List<Object?> _objects = [];
  final Map<Object?, int> _objectIds = {};
  final List<Object?> _stack = [];
  final List<SerializationCluster?> _clusters = List.filled(
    PredefinedClusters.values.length,
    null,
  );
  final Map<ast.Class, SerializationCluster> _instanceClusters = {};
  final SnapshotStreamWriter out = SnapshotStreamWriter();
  final Set<ast.Library> _declaredLibraries = {};
  ast.Library? _mainLibrary;
  final List<({StubCode stub, Code code})> _rootStubs = [];

  SnapshotSerializer(
    this.targetCPU,
    this.functionRegistry,
    this.objectLayout, {
    required this.compilePlatform,
  }) {
    addBaseObject(null);
    addBaseObject(true);
    addBaseObject(false);
    addBaseObject(SentinelConstant());
    addBaseObject(UnsetTypeArgumentsConstant());
    addBaseObject(const ast.DynamicType());
    addBaseObject(const ast.VoidType());
    addBaseObject(const ast.NullType());
    addBaseObject(const ast.NeverType.nonNullable());
    addBaseObject(
      ast.ListConstant(const ast.DynamicType(), ast.ConstantList.empty),
    );
    addBaseObject(UndefinedConstant());
    addBaseObject(ExceptionHandlers(hasAsyncHandler: false));
    addBaseObject(ExceptionHandlers(hasAsyncHandler: true));
    addBaseObject(PcDescriptors());
    addBaseObject(RuntimeConstantObject(.uninitializedIndex));
    addBaseObject(RuntimeConstantObject(.uninitializedData));
    addBaseObject(RuntimeConstantObject(.mutableEmptyList));
    for (final stub in StubFactory.platformStubs) {
      addBaseObject(stub);
    }
    // TODO: generate these stubs instead of referencing them from the VM.
    addBaseObject(StubCode.InstantiateTypeArguments);
    numObjects = numBaseObjects;
  }

  void writeModuleSnapshot() {
    out.reserve(Snapshot.headerSize);
    writeVersionAndFeatures();

    out.writeUint(numBaseObjects);
    out.writeUint(numObjects);

    final codeCluster = getPredefinedCluster(
      PredefinedClusters.codes,
    ) as CodeSerializationCluster;
    final lastCode = codeCluster._objects.last;
    out.writeUint(
      lastCode.instructionsImageOffset! + lastCode.instructions.lengthInBytes,
    );

    final clusters = [
      for (final clusterId in PredefinedClusters.values)
        if (clusterId == .instances)
          ..._instanceClusters.values
        else
          ?_clusters[clusterId.index],
    ];
    out.writeUint(clusters.length);

    for (final cluster in clusters) {
      cluster.writePreLoad(this);
    }
    for (final cluster in clusters) {
      cluster.writeAlloc(this);
    }
    assert(_objects.length == numObjects);

    for (final cluster in clusters) {
      cluster.writeFill(this);
    }
    for (final stage in PostLoadStage.values) {
      for (final cluster in clusters) {
        cluster.writePostLoad(this, stage);
      }
    }
    writeRoots();

    fillHeader(SnapshotKind.module);
  }

  void writeVersionAndFeatures() {
    out.writeUint(Snapshot.moduleSnapshotFormatVersion);
    final features = '${targetCPU.name}${compilePlatform ? ' platform' : ''}';
    out.writeUint8List(utf8.encode(features));
    out.writeByte(0);
  }

  void writeRoots() {
    writeUint(_rootStubs.length);
    for (final e in _rootStubs) {
      writeUint(e.stub.index);
      writeRefId(e.code);
    }
    writeRefId(_mainLibrary);
  }

  void fillHeader(SnapshotKind kind) {
    out.writeInt32At(Snapshot.magicOffset, Snapshot.magicValue);
    out.writeInt64At(Snapshot.lengthOffset, out.position);
    out.writeInt64At(Snapshot.kindOffset, kind.index);
  }

  void addBaseObject(Object? obj) {
    assignRef(obj);
    ++numBaseObjects;
  }

  void addRoot(Object obj) {
    push(obj);
    while (_stack.isNotEmpty) {
      trace(_stack.removeLast()!);
    }
  }

  void addRootStub(StubCode stub, Code code) {
    _rootStubs.add((stub: stub, code: code));
    addRoot(code);
  }

  void declareLibraries(List<ast.Library> libraries) {
    _declaredLibraries.addAll(libraries);
    for (final lib in libraries) {
      addRoot(lib);
    }
  }

  void addMainMethod(ast.Procedure mainMethod) {
    final mainLibrary = mainMethod.enclosingLibrary;
    if (_declaredLibraries.contains(mainLibrary)) {
      _mainLibrary = mainLibrary;
    }
  }

  /// Collects `@pragma` annotations of [node] for [declaration].
  /// Returns `true` if [node] has any `@pragma` annotations.
  bool addPragmas(Object declaration, ast.Annotatable node) {
    if (node.annotations.isEmpty) return false;
    final pragmaClass = GlobalContext.instance.coreTypes.pragmaClass;
    List<ast.InstanceConstant>? pragmas;
    for (final annotation in node.annotations) {
      if (annotation
          case ast.ConstantExpression(constant: ast.InstanceConstant constant)
          when constant.classNode == pragmaClass) {
        (pragmas ??= []).add(constant);
      }
    }
    if (pragmas == null) return false;
    final cluster = getPredefinedCluster(
      PredefinedClusters.annotations,
    ) as AnnotationsSerializationCluster;
    cluster.add(
      this,
      declaration,
      ast.ListConstant(const ast.DynamicType(), ast.ConstantList.from(pragmas)),
    );
    return true;
  }

  void markClassAllocated(ast.Class cls) {
    if (!_declaredLibraries.contains(cls.enclosingLibrary)) {
      final classRefCluster = getPredefinedCluster(
        PredefinedClusters.classRefs,
      ) as ClassRefSerializationCluster;
      classRefCluster._allocatedClasses.add(cls);
    }
  }

  Object? preprocess(Object? obj) => switch (obj) {
    ast.Name() => Name(obj.text, obj.library),
    ast.PrimitiveConstant() when obj is! ast.DoubleConstant => obj.value,
    ast.TypeLiteralConstant() => preprocess(obj.type),
    ast.SymbolConstant() => ast.InstanceConstant(
      GlobalContext.instance.coreTypes.internalSymbolClass.reference,
      ast.DartTypeList.empty,
      {
        GlobalContext.instance.coreTypes.index
            .getField('dart:_internal', 'Symbol', '_name')
            .fieldReference: getNameConstant(
          obj.name,
          obj.libraryReference?.asLibrary,
        ),
      },
    ),
    ast.FutureOrType() => ast.InterfaceType(
      GlobalContext.instance.coreTypes.deprecatedFutureOrClass,
      obj.declaredNullability,
      ast.DartTypeList(obj.typeArgument),
    ),
    ast.ExtensionType() => preprocess(obj.extensionTypeErasure),
    ast.NeverType() when obj.nullability == .nullable => const ast.NullType(),
    TypeArgumentsConstant() when isAllDynamic(obj.types) => null,
    LibraryDependencyConstant() => obj.dependency,
    WrapperConstant() => preprocess(obj.unwrap),
    _ => obj,
  };

  void trace(Object obj) {
    ++numObjects;
    final cluster = getCluster(obj);
    cluster.trace(this, obj);
  }

  void push(Object? obj) {
    obj = preprocess(obj);
    _objectIds.putIfAbsent(obj, () {
      _stack.add(obj);
      return unallocatedReference;
    });
  }

  int assignRef(Object? obj) {
    assert(identical(preprocess(obj), obj));
    final id = firstReference + _objects.length;
    _objects.add(obj);
    _objectIds[obj] = id;
    return id;
  }

  void writeUint(int value) {
    out.writeUint(value);
  }

  void writeInt(int value) {
    out.writeInt(value);
  }

  void writeRefId(Object? obj) {
    obj = preprocess(obj);
    final refId = _objectIds[obj]!;
    assert(refId >= firstReference);
    out.writeRefId(refId);
  }

  SerializationCluster getCluster(Object obj) => switch (obj) {
    // Program structure.
    ast.Library() => getPredefinedCluster(
      _declaredLibraries.contains(obj)
          ? PredefinedClusters.libraries
          : PredefinedClusters.libraryRefs,
    ),
    ast.LibraryDependency() => getPredefinedCluster(
      _declaredLibraries.contains(obj.enclosingLibrary)
          ? PredefinedClusters.libraryDependencies
          : PredefinedClusters.libraryDependencyRefs,
    ),
    ast.Class() => getPredefinedCluster(
      _declaredLibraries.contains(obj.enclosingLibrary)
          ? PredefinedClusters.classes
          : PredefinedClusters.classRefs,
    ),
    ast.Field() => getPredefinedCluster(
      _declaredLibraries.contains(obj.enclosingLibrary)
          ? PredefinedClusters.fields
          : PredefinedClusters.fieldRefs,
    ),
    CFunction() => getPredefinedCluster(
      _declaredLibraries.contains(obj.member.enclosingLibrary)
          ? PredefinedClusters.functions
          : (obj is ClosureFunction
                ? PredefinedClusters.closureFunctionRefs
                : PredefinedClusters.functionRefs),
    ),
    PrivateName() => getPredefinedCluster(PredefinedClusters.privateNames),
    QualifiedPrivateName() => getPredefinedCluster(
      PredefinedClusters.qualifiedPrivateNames,
    ),
    Script() => getPredefinedCluster(PredefinedClusters.scripts),
    LineStarts() => getPredefinedCluster(PredefinedClusters.lineStarts),
    ArgumentsShape() => getPredefinedCluster(
      PredefinedClusters.argumentsDescriptorRefs,
    ),
    RecordShape() => getPredefinedCluster(PredefinedClusters.recordShapeRefs),
    ClosureData() => getPredefinedCluster(PredefinedClusters.closureDatas),
    // Constants.
    String() => getPredefinedCluster(
      OneByteStringSerializationCluster.isOneByteString(obj)
          ? PredefinedClusters.oneByteStrings
          : PredefinedClusters.twoByteStrings,
    ),
    int() => getPredefinedCluster(PredefinedClusters.ints),
    ast.DoubleConstant() => getPredefinedCluster(PredefinedClusters.doubles),
    ast.ListConstant() => getPredefinedCluster(PredefinedClusters.lists),
    ast.MapConstant() => getPredefinedCluster(PredefinedClusters.maps),
    ast.SetConstant() => getPredefinedCluster(PredefinedClusters.sets),
    ast.RecordConstant() => getPredefinedCluster(PredefinedClusters.records),
    ast.InstanceConstant() => getInstanceCluster(obj.classNode),
    ast.InstantiationConstant() => getPredefinedCluster(
      PredefinedClusters.closures,
    ),
    ast.TearOffConstant() => getPredefinedCluster(
      _declaredLibraries.contains(obj.target.enclosingLibrary)
          ? PredefinedClusters.closures
          : PredefinedClusters.closureRefs,
    ),
    // Types.
    ast.InterfaceType() => getPredefinedCluster(
      PredefinedClusters.interfaceTypes,
    ),
    ast.FutureOrType() => getPredefinedCluster(
      PredefinedClusters.interfaceTypes,
    ),
    ast.FunctionType() => getPredefinedCluster(
      PredefinedClusters.functionTypes,
    ),
    ast.RecordType() => getPredefinedCluster(PredefinedClusters.recordTypes),
    ast.TypeParameterType() => getPredefinedCluster(
      PredefinedClusters.typeParameterTypes,
    ),
    ast.StructuralParameterType() => getPredefinedCluster(
      PredefinedClusters.typeParameterTypes,
    ),
    TypeParameters() => getPredefinedCluster(PredefinedClusters.typeParameters),
    TypeArgumentsConstant() => getPredefinedCluster(
      PredefinedClusters.typeArguments,
    ),
    // Generated code and object pool
    Code() => getPredefinedCluster(PredefinedClusters.codes),
    ICData() => getPredefinedCluster(PredefinedClusters.icDatas),
    SubtypeTestCache() => getPredefinedCluster(
      PredefinedClusters.subtypeTestCaches,
    ),
    ObjectPool() => getPredefinedCluster(PredefinedClusters.objectPools),
    ExceptionHandlers() => getPredefinedCluster(
      PredefinedClusters.exceptionHandlers,
    ),
    PcDescriptors() => getPredefinedCluster(PredefinedClusters.pcDescriptors),
    CatchEntryMoves() => getPredefinedCluster(
      PredefinedClusters.catchEntryMoves,
    ),
    CompressedStackMaps() => getPredefinedCluster(
      PredefinedClusters.compressedStackMaps,
    ),
    CodeSourceMap() => getPredefinedCluster(PredefinedClusters.codeSourceMap),
    _ => throw 'Unxpected ${obj.runtimeType} $obj',
  };

  SerializationCluster getPredefinedCluster(PredefinedClusters clusterId) =>
      (_clusters[clusterId.index] ??= _createPredefinedCluster(clusterId));

  SerializationCluster getInstanceCluster(ast.Class cls) =>
      (_instanceClusters[cls] ??= InstanceSerializationCluster(cls));

  SerializationCluster _createPredefinedCluster(PredefinedClusters clusterId) =>
      switch (clusterId) {
        .libraryRefs => LibraryRefSerializationCluster(),
        .libraries => LibrarySerializationCluster(),
        .libraryDependencyRefs => LibraryDependencyRefSerializationCluster(),
        .libraryDependencies => LibraryDependencySerializationCluster(),
        .scripts => ScriptSerializationCluster(),
        .lineStarts => LineStartsSerializationCluster(),
        .classRefs => ClassRefSerializationCluster(),
        .classes => ClassSerializationCluster(),
        .fieldRefs => FieldRefSerializationCluster(),
        .fields => FieldSerializationCluster(),
        .functionRefs => FunctionRefSerializationCluster(),
        .closureFunctionRefs => ClosureFunctionRefSerializationCluster(),
        .closureRefs => ClosureRefSerializationCluster(),
        .closures => ClosureSerializationCluster(),
        .argumentsDescriptorRefs =>
          ArgumentsDescriptorRefSerializationCluster(),
        .recordShapeRefs => RecordShapeRefSerializationCluster(),
        .closureDatas => ClosureDataSerializationCluster(),
        .oneByteStrings => OneByteStringSerializationCluster(),
        .twoByteStrings => TwoByteStringSerializationCluster(),
        .privateNames => PrivateNameSerializationCluster(),
        .qualifiedPrivateNames => QualifiedPrivateNameSerializationCluster(),
        .functions => FunctionSerializationCluster(),
        .ints => IntSerializationCluster(),
        .doubles => DoubleSerializationCluster(),
        .lists => ListSerializationCluster(),
        .maps => MapSerializationCluster(),
        .sets => SetSerializationCluster(),
        .records => RecordSerializationCluster(),
        .typeParameters => TypeParametersSerializationCluster(),
        .typeArguments => TypeArgumentsSerializationCluster(),
        .interfaceTypes => InterfaceTypeSerializationCluster(),
        .functionTypes => FunctionTypeSerializationCluster(),
        .recordTypes => RecordTypeSerializationCluster(),
        .typeParameterTypes => TypeParameterTypeSerializationCluster(),
        .codes => CodeSerializationCluster(),
        .icDatas => ICDataSerializationCluster(),
        .subtypeTestCaches => SubtypeTestCacheSerializationCluster(),
        .objectPools => ObjectPoolSerializationCluster(),
        .exceptionHandlers => ExceptionHandlersSerializationCluster(),
        .pcDescriptors => PcDescriptorsSerializationCluster(),
        .catchEntryMoves => CatchEntryMovesSerializationCluster(),
        .compressedStackMaps => CompressedStackMapsSerializationCluster(),
        .codeSourceMap => CodeSourceMapSerializationCluster(),
        .annotations => AnnotationsSerializationCluster(),
        .instances => throw 'Each class has a separate instance cluster',
      };
}

/// AST Constant which wraps an arbitrary object.
/// Used during snapshot serialization in order to embed arbitrary objects
/// (such as Name) into other constants (such as ListConstant).
class WrapperConstant(final Object? unwrap) extends ast.AuxiliaryConstant {
  @override
  void visitChildren(ast.Visitor v) => throw 'Should not be called.';

  @override
  void toTextInternal(ast_printer.AstPrinter printer) {
    printer.write('WrapperConstant(${unwrap})');
  }

  @override
  ast.DartType getType(ast_type_environment.StaticTypeContext context) =>
      throw 'Should not be called.';

  @override
  int get hashCode => unwrap.hashCode;

  @override
  bool operator ==(Object other) {
    return other is WrapperConstant && this.unwrap == other.unwrap;
  }
}

/// Wrap given [name] into a Constant.
/// Private names should have a non-null [library].
ast.Constant getNameConstant(String name, ast.Library? library) =>
    (library != null)
    ? WrapperConstant(PrivateName(name, library))
    : ast.StringConstant(name);

/// Create a ListConstant from given [elements], wrapping them if needed.
ast.ListConstant getListConstant(List<Object?> elements) => ast.ListConstant(
  const ast.DynamicType(),
  ast.ConstantList.mapped(
    elements,
    (e) => e is ast.Constant ? e : WrapperConstant(e),
  ),
);

final class LibraryRefSerializationCluster extends SerializationCluster {
  final List<ast.Library> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final library = object as ast.Library;
    _objects.add(library);
    serializer.push(library.importUri.toString());
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.libraryRefs.index);
    serializer.writeUint(_objects.length);
    for (final library in _objects) {
      serializer.assignRef(library);
      serializer.writeRefId(library.importUri.toString());
    }
  }
}

final class LibrarySerializationCluster extends SerializationCluster {
  final List<ast.Library> _objects = [];
  final List<ast.ListConstant> _dependencies = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final library = object as ast.Library;
    _objects.add(library);
    serializer.push(library.importUri.toString());
    serializer.push(library.name);
    final classCluster = serializer.getPredefinedCluster(
      PredefinedClusters.classes,
    ) as ClassSerializationCluster;
    serializer.push(classCluster.getTopLevelClass(library));
    for (final cls in library.classes) {
      serializer.push(cls);
    }
    final dependencies = getListConstant(library.dependencies);
    _dependencies.add(dependencies);
    serializer.push(dependencies);
    serializer.addPragmas(library, library);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.libraries.index);
    serializer.writeUint(_objects.length);
    for (final library in _objects) {
      serializer.assignRef(library);
      serializer.writeRefId(library.importUri.toString());
      serializer.writeRefId(library.name);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final dependencies in _dependencies) {
      serializer.writeRefId(dependencies);
    }
  }
}

final class LibraryDependencyRefSerializationCluster
    extends SerializationCluster {
  final List<ast.LibraryDependency> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final dep = object as ast.LibraryDependency;
    _objects.add(dep);
    serializer.push(dep.enclosingLibrary);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.libraryDependencyRefs.index);
    serializer.writeUint(_objects.length);
    for (final dep in _objects) {
      serializer.assignRef(dep);
      final library = dep.enclosingLibrary;
      final index = library.dependencies.indexOf(dep);
      assert(index >= 0);
      serializer.writeRefId(library);
      serializer.writeUint(index);
    }
  }
}

typedef _LibraryDependencyFields = ({
  ast.ListConstant? showNames,
  ast.ListConstant? hideNames,
});

final class LibraryDependencySerializationCluster extends SerializationCluster {
  final List<ast.LibraryDependency> _objects = [];
  final List<_LibraryDependencyFields> _fields = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final dep = object as ast.LibraryDependency;
    _objects.add(dep);
    final showNames = <String>[];
    final hideNames = <String>[];
    for (final combinator in dep.combinators) {
      if (combinator.isShow) {
        showNames.addAll(combinator.names);
      } else {
        hideNames.addAll(combinator.names);
      }
    }
    final showNamesList = showNames.isNotEmpty
        ? getListConstant(showNames)
        : null;
    final hideNamesList = hideNames.isNotEmpty
        ? getListConstant(hideNames)
        : null;
    _fields.add((showNames: showNamesList, hideNames: hideNamesList));
    serializer.push(dep.targetLibrary);
    serializer.push(dep.name);
    serializer.push(dep.enclosingLibrary);
    serializer.push(showNamesList);
    serializer.push(hideNamesList);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.libraryDependencies.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final dep in _objects) {
      serializer.assignRef(dep);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    final vmOffsets = serializer.objectLayout.vmOffsets;
    for (var i = 0; i < _objects.length; ++i) {
      final dep = _objects[i];
      final fields = _fields[i];
      serializer.writeRefId(dep.targetLibrary);
      serializer.writeRefId(dep.name);
      serializer.writeRefId(dep.enclosingLibrary);
      serializer.writeRefId(fields.showNames);
      serializer.writeRefId(fields.hideNames);
      final flags =
          (dep.isExport
              ? (1 << vmOffsets.LibraryDependency_kExportBitPos)
              : 0) |
          (dep.isDeferred
              ? (1 << vmOffsets.LibraryDependency_kDeferredBitPos)
              : 0);
      serializer.writeUint(flags);
    }
  }
}

class Script(final String uri, final LineStarts? lineStarts);

extension on ast.FileUriNode {
  Script getScript(SnapshotSerializer serializer) {
    final scriptCluster = serializer.getPredefinedCluster(
      PredefinedClusters.scripts,
    ) as ScriptSerializationCluster;
    return scriptCluster.getScript(
      this.fileUri,
      this.enclosingComponent?.uriToSource[this.fileUri],
    );
  }
}

final class ScriptSerializationCluster extends SerializationCluster {
  final List<Script> _objects = [];
  final Map<Uri, Script> _scripts = {};

  Script getScript(Uri fileUri, ast.Source? source) => _scripts[fileUri] ??=
      Script(fileUri.toString(), switch (source?.lineStarts) {
        final lineStarts? when lineStarts.isNotEmpty => LineStarts(lineStarts),
        _ => null,
      });

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final script = object as Script;
    _objects.add(script);
    serializer.push(script.uri);
    serializer.push(script.lineStarts);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.scripts.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final script in _objects) {
      serializer.assignRef(script);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final script in _objects) {
      serializer.writeRefId(script.uri);
      serializer.writeRefId(script.lineStarts);
      serializer.writeRefId(null); // TODO: constant_coverage
    }
  }
}

class LineStarts(final List<int> lineStarts) {
  static const int maxUint16 = 0xffff;
  static const int maxUint32 = 0xffffffff;

  bool get isUint16 => lineStarts.isEmpty || lineStarts.last <= maxUint16;
}

final class LineStartsSerializationCluster extends SerializationCluster {
  final List<LineStarts> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final lineStarts = object as LineStarts;
    _objects.add(lineStarts);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.lineStarts.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final obj in _objects) {
      serializer.assignRef(obj);
      final elementSize = obj.isUint16 ? 2 : 4;
      serializer.writeUint(obj.lineStarts.length * elementSize);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final obj in _objects) {
      final lineStarts = obj.lineStarts;
      final isUint16 = obj.isUint16;
      final encodedLength = (lineStarts.length << 1) | (isUint16 ? 0 : 1);
      serializer.writeUint(encodedLength);
      var prev = 0;
      for (final value in lineStarts) {
        assert(value >= prev);
        assert(
          isUint16
              ? value <= LineStarts.maxUint16
              : value <= LineStarts.maxUint32,
        );
        serializer.writeUint(value - prev);
        prev = value;
      }
    }
  }
}

const topLevelClassName = '##topLevel';

extension on ast.Class {
  Name? get mangledName => isTopLevel
      ? null
      : Name(name, name.startsWith('_') ? enclosingLibrary : null);
  bool get isTopLevel => name == topLevelClassName;

  static const _nativeFieldWrapperClassPrefix = 'NativeFieldWrapperClass';

  int _getOwnNumNativeFields(ast.Library nativewrappersLibrary) =>
      (enclosingLibrary == nativewrappersLibrary &&
          name.startsWith(_nativeFieldWrapperClassPrefix))
      ? int.parse(name.substring(_nativeFieldWrapperClassPrefix.length))
      : 0;

  /// Returns number of native fields in instances of [this].
  /// Native fields are inherited from
  /// `dart:nativewrappers::NativeFieldWrapperClassN` classes.
  int getNumNativeFields(ast.Library nativewrappersLibrary) {
    for (ast.Class? c = this; c != null; c = c.superclass) {
      final n = c._getOwnNumNativeFields(nativewrappersLibrary);
      if (n != 0) return n;
    }
    return 0;
  }
}

final class ClassRefSerializationCluster extends SerializationCluster {
  final List<ast.Class> _objects = [];
  final Set<ast.Class> _allocatedClasses = {};

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final classNode = object as ast.Class;
    _objects.add(classNode);
    serializer.push(classNode.enclosingLibrary);
    serializer.push(classNode.mangledName);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.classRefs.index);
    serializer.writeUint(_objects.length);
    for (final classNode in _objects) {
      serializer.assignRef(classNode);
      serializer.writeRefId(classNode.enclosingLibrary);
      serializer.writeRefId(classNode.mangledName);
      final isAllocated = _allocatedClasses.contains(classNode);
      serializer.writeUint(isAllocated ? 1 : 0);
    }
  }
}

typedef _ClassFields = ({
  Object? /*ast.Name|String|Null*/ name,
  ast.ListConstant functions,
  ast.ListConstant fields,
  ast.ListConstant interfaces,
  Script script,
  TypeParameters? typeParameters,
  ast.InterfaceType? superType,
  bool hasPragma,
});

final class ClassSerializationCluster extends SerializationCluster {
  final List<ast.Class> _objects = [];
  final Map<ast.Library, ast.Class> _topLevelClasses = {};
  int numRegularClasses = 0;
  int numTopLevelClasses = 0;
  final List<_ClassFields> _fields = [];
  final Map<ast.Class, bool> _isIsolateUnsendableCache = {};

  bool _isIsolateUnsendable(
    ast.Class cls,
    CoreTypes coreTypes,
    ast.Library nativewrappersLibrary,
  ) => _isIsolateUnsendableCache[cls] ??=
      (cls.isIsolateUnsendable(coreTypes) ||
      cls._getOwnNumNativeFields(nativewrappersLibrary) != 0 ||
      cls.supers.any(
        (supertype) => _isIsolateUnsendable(
          supertype.classNode,
          coreTypes,
          nativewrappersLibrary,
        ),
      ));

  ast.Class getTopLevelClass(ast.Library library) =>
      _topLevelClasses[library] ??= ast.Class(
        name: topLevelClassName,
        fileUri: library.fileUri,
      )..parent = library;

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final cls = object as ast.Class;
    _objects.add(cls);
    if (cls.isTopLevel) {
      ++numTopLevelClasses;
    } else {
      ++numRegularClasses;
    }
    final name = cls.mangledName;
    final library = cls.enclosingLibrary;
    final functions = getListConstant([
      for (final member
          in (cls.isTopLevel ? library.procedures : cls.procedures))
        serializer.functionRegistry.getFunction(
          member,
          isGetter: member.isGetter,
          isSetter: member.isSetter,
        ),
      for (final member in cls.constructors)
        serializer.functionRegistry.getFunction(member),
      for (final field in (cls.isTopLevel ? library.fields : cls.fields)) ...[
        if (field.hasGetter && !field.isStatic)
          serializer.functionRegistry.getFunction(field, isGetter: true),
        if (field.hasSetter && !field.isStatic)
          serializer.functionRegistry.getFunction(field, isSetter: true),
        if ((field.isStatic || field.isLate) && hasNonTrivialInitializer(field))
          serializer.functionRegistry.getFunction(field, isInitializer: true),
      ],
    ]);
    final fields = getListConstant(
      cls.isTopLevel ? library.fields : cls.fields,
    );
    final interfaces = getListConstant([
      for (final sup in cls.implementedTypes) sup.asInterfaceType,
    ]);
    final script = cls.getScript(serializer);
    final typeParameters = cls.typeParameters.isNotEmpty
        ? TypeParameters.fromTypeParameters(cls.typeParameters)
        : null;
    final superType = cls.supertype?.asInterfaceType;
    final hasPragma = serializer.addPragmas(cls, cls);
    serializer.push(name);
    serializer.push(functions);
    serializer.push(fields);
    serializer.push(interfaces);
    serializer.push(script);
    serializer.push(library);
    serializer.push(typeParameters);
    serializer.push(superType);
    _fields.add((
      name: name,
      functions: functions,
      fields: fields,
      interfaces: interfaces,
      script: script,
      typeParameters: typeParameters,
      superType: superType,
      hasPragma: hasPragma,
    ));
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.classes.index);
    if (serializer.compilePlatform) {
      // Library and name of each class are written in the PreLoad section
      // in order to allow VM to look up and reuse classes pre-allocated
      // by the VM when bootstrapping from the platform snapshot.
      serializer.writeUint(_objects.length);
      for (var i = 0; i < _objects.length; ++i) {
        final cls = _objects[i];
        serializer.assignRef(cls);
        serializer.writeRefId(cls.enclosingLibrary);
        serializer.writeRefId(_fields[i].name);
      }
    }
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    if (!serializer.compilePlatform) {
      serializer.writeUint(_objects.length);
      for (final cls in _objects) {
        serializer.assignRef(cls);
      }
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    final objectLayout = serializer.objectLayout;
    final compressedWordSize = objectLayout.compressedWordSize;
    final vmOffsets = objectLayout.vmOffsets;
    final coreTypes = GlobalContext.instance.coreTypes;
    final nativewrappersLibrary = GlobalContext.instance.coreLibraries
        .getLibrary('dart:nativewrappers');

    serializer.writeUint(numRegularClasses);
    serializer.writeUint(numTopLevelClasses);
    for (var i = 0; i < _objects.length; ++i) {
      final cls = _objects[i];
      final fields = _fields[i];
      var instanceSize = 0;
      var unalignedInstanceSize = 0;
      int typeArgsFieldOffset = vmOffsets.Class_kNoTypeArguments;
      if (!cls.isTopLevel) {
        instanceSize = objectLayout.getInstanceSize(cls) ~/ compressedWordSize;
        unalignedInstanceSize =
            objectLayout.getUnalignedInstanceSize(cls) ~/ compressedWordSize;
        final typeArgsField = objectLayout.getTypeArgumentsField(cls);
        if (typeArgsField != null) {
          typeArgsFieldOffset =
              objectLayout.getFieldOffset(typeArgsField) ~/ compressedWordSize;
        }
      }
      if (!serializer.compilePlatform) {
        serializer.writeRefId(fields.name);
      }
      serializer.writeRefId(fields.functions);
      serializer.writeRefId(fields.fields);
      serializer.writeRefId(fields.interfaces);
      serializer.writeRefId(fields.script);
      if (!serializer.compilePlatform) {
        serializer.writeRefId(cls.enclosingLibrary);
      }
      serializer.writeRefId(fields.typeParameters);
      serializer.writeRefId(fields.superType);
      serializer.writeInt(instanceSize);
      serializer.writeInt(unalignedInstanceSize);
      serializer.writeInt(typeArgsFieldOffset);
      serializer.writeInt(getNumberOfInstantiatorTypeArguments(cls));
      serializer.writeInt(cls.getNumNativeFields(nativewrappersLibrary));
      serializer.writeUint(cls.fileOffset + 1);
      serializer.writeUint(cls.fileEndOffset + 1);
      // TODO: ImplementedBit, IsDeeplyImmutableBit
      final stateBits =
          (vmOffsets.UntaggedClass_kFinalized <<
              vmOffsets.Class_kClassFinalizedBitsPos) |
          (vmOffsets.UntaggedClass_kTypeFinalized <<
              vmOffsets.Class_kClassLoadingBitsPos) |
          (1 << vmOffsets.Class_kIsLoadedBitPos) |
          (fields.hasPragma ? (1 << vmOffsets.Class_kHasPragmaBitPos) : 0) |
          (cls.hasConstConstructor ? (1 << vmOffsets.Class_kConstBitPos) : 0) |
          (cls.isAbstract ? (1 << vmOffsets.Class_kAbstractBitPos) : 0) |
          (cls.isEnum ? (1 << vmOffsets.Class_kEnumBitPos) : 0) |
          (cls.isEliminatedMixin
              ? (1 << vmOffsets.Class_kTransformedMixinApplicationBitPos)
              : 0) |
          (cls.isSealed ? (1 << vmOffsets.Class_kSealedBitPos) : 0) |
          (cls.isMixinClass ? (1 << vmOffsets.Class_kMixinClassBitPos) : 0) |
          (cls.isBase ? (1 << vmOffsets.Class_kBaseClassBitPos) : 0) |
          (cls.isInterface ? (1 << vmOffsets.Class_kInterfaceClassBitPos) : 0) |
          (cls.isFinal ? (1 << vmOffsets.Class_kFinalBitPos) : 0) |
          (_isIsolateUnsendable(cls, coreTypes, nativewrappersLibrary)
              ? (1 << vmOffsets.Class_kIsIsolateUnsendableBitPos)
              : 0);
      serializer.writeUint(stateBits);
    }
  }
}

extension on ast.Member {
  ast.Class getOwner(SnapshotSerializer serializer) {
    final cls = this.enclosingClass;
    if (cls != null) {
      return cls;
    }
    final classCluster = serializer.getPredefinedCluster(
      PredefinedClusters.classes,
    ) as ClassSerializationCluster;
    return classCluster.getTopLevelClass(this.enclosingLibrary);
  }
}

final class FieldRefSerializationCluster extends SerializationCluster {
  final List<ast.Field> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final field = object as ast.Field;
    _objects.add(field);
    serializer.push(field.getOwner(serializer));
    serializer.push(field.name);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.fieldRefs.index);
    serializer.writeUint(_objects.length);
    for (final field in _objects) {
      serializer.assignRef(field);
      serializer.writeRefId(field.getOwner(serializer));
      serializer.writeRefId(field.name);
    }
  }
}

typedef _FieldFields = ({
  ast.Class owner,
  CFunction? initializerFunction,
  Object? initialValue,
  bool hasPragma,
});

final class FieldSerializationCluster extends SerializationCluster {
  final List<ast.Field> _objects = [];
  final List<_FieldFields> _fields = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final field = object as ast.Field;
    _objects.add(field);

    final owner = field.getOwner(serializer);
    final hasInitializerFunction =
        (field.isStatic || field.isLate) && hasNonTrivialInitializer(field);
    final initializerFunction = hasInitializerFunction
        ? serializer.functionRegistry.getFunction(field, isInitializer: true)
        : null;
    final initializer = field.initializer;
    Object? initialValue;
    if (field.isStatic) {
      initialValue = hasInitializerFunction
          ? SentinelConstant()
          : switch (initializer) {
              null => field.isLate ? SentinelConstant() : null,
              ast.DoubleLiteral() => ast.DoubleConstant(initializer.value),
              ast.BasicLiteral() => initializer.value,
              ast.ConstantExpression() => initializer.constant,
              _ =>
                throw 'Unexpected initializer ${initializer.runtimeType} $initializer',
            };
    }

    final hasPragma = serializer.addPragmas(field, field);
    serializer.push(field.name);
    serializer.push(owner);
    serializer.push(field.type);
    serializer.push(initializerFunction);
    serializer.push(initialValue);
    _fields.add((
      owner: owner,
      initializerFunction: initializerFunction,
      initialValue: initialValue,
      hasPragma: hasPragma,
    ));
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.fields.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final field in _objects) {
      serializer.assignRef(field);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    final objectLayout = serializer.objectLayout;
    final vmOffsets = objectLayout.vmOffsets;
    final coreTypes = GlobalContext.instance.coreTypes;

    for (var i = 0; i < _objects.length; i++) {
      final field = _objects[i];
      final fields = _fields[i];
      serializer.writeRefId(field.name);
      serializer.writeRefId(fields.owner);
      serializer.writeRefId(field.type);
      serializer.writeRefId(fields.initializerFunction);
      // TODO: UnboxedBit
      final kindBits =
          (field.isConst ? (1 << vmOffsets.Field_kConstBitPos) : 0) |
          (field.isStatic ? (1 << vmOffsets.Field_kStaticBitPos) : 0) |
          (field.isFinal ? (1 << vmOffsets.Field_kFinalBitPos) : 0) |
          (fields.initializerFunction != null
              ? (1 << vmOffsets.Field_kHasNontrivialInitializerBitPos)
              : 0) |
          (fields.hasPragma ? (1 << vmOffsets.Field_kHasPragmaBitPos) : 0) |
          (field.isCovariantByDeclaration
              ? (1 << vmOffsets.Field_kCovariantBitPos)
              : 0) |
          (field.isCovariantByClass
              ? (1 << vmOffsets.Field_kGenericCovariantImplBitPos)
              : 0) |
          (field.isLate ? (1 << vmOffsets.Field_kIsLateBitPos) : 0) |
          (field.isExtensionMember
              ? (1 << vmOffsets.Field_kIsExtensionMemberBitPos)
              : 0) |
          (field.isExtensionTypeMember
              ? (1 << vmOffsets.Field_kIsExtensionTypeMemberBitPos)
              : 0) |
          (field.initializer != null
              ? (1 << vmOffsets.Field_kHasInitializerBitPos)
              : 0) |
          (field.isShared(coreTypes)
              ? (1 << vmOffsets.Field_kSharedBitPos)
              : 0);
      serializer.writeUint(kindBits);
      serializer.writeUint(
        field.isStatic
            ? 0
            : (objectLayout.getFieldOffset(CField(field)) ~/
                  objectLayout.compressedWordSize),
      );
      serializer.writeUint(field.fileOffset + 1);
      serializer.writeUint(field.fileEndOffset + 1);
    }
  }

  @override
  void writePostLoad(SnapshotSerializer serializer, PostLoadStage stage) {
    if (stage != .canonicalize) return;
    for (var i = 0; i < _objects.length; i++) {
      final field = _objects[i];
      final fields = _fields[i];
      if (field.isStatic) {
        serializer.writeRefId(fields.initialValue);
      }
    }
  }
}

const String anonymousClosureName = '<anonymous closure>';

extension on CFunction {
  FunctionKind get functionKind => switch (this) {
    RegularFunction() =>
      (member as ast.Procedure).isFactory
          ? FunctionKind.Constructor
          : FunctionKind.RegularFunction,
    GenerativeConstructor() => FunctionKind.Constructor,
    ImplicitFieldGetter() =>
      member.isInstanceMember
          ? FunctionKind.ImplicitGetter
          : FunctionKind.ImplicitStaticGetter,
    ImplicitFieldSetter() => FunctionKind.ImplicitSetter,
    FieldInitializerFunction() => FunctionKind.FieldInitializer,
    MethodExtractor() => FunctionKind.MethodExtractor,
    GetterFunction() => FunctionKind.GetterFunction,
    SetterFunction() => FunctionKind.SetterFunction,
    LocalFunction() => FunctionKind.ClosureFunction,
    TearOffFunction() => FunctionKind.ImplicitClosureFunction,
  };

  Name get _mangledConstructorName => Name.constructor(
    member.enclosingClass!.mangledName!,
    member.name.text,
    member.name.library,
  );

  Object get mangledName => switch (this) {
    LocalFunction(:final ast.FunctionDeclaration localFunction) =>
      localFunction.variable.name,
    LocalFunction() => anonymousClosureName,
    TearOffFunction() => Name(
      member.name.text + "#tear-off",
      member.name.library,
    ),
    GetterFunction() => Name(
      "$getterPrefix${member.name.text}",
      member.name.library,
    ),
    SetterFunction() => Name(
      "$setterPrefix${member.name.text}",
      member.name.library,
    ),
    FieldInitializerFunction() => Name(
      member.name.text + "#init",
      member.name.library,
    ),
    GenerativeConstructor() => _mangledConstructorName,
    RegularFunction(:final member)
        when member is ast.Procedure && member.isFactory =>
      _mangledConstructorName,
    _ => member.name,
  };
}

final class FunctionRefSerializationCluster extends SerializationCluster {
  final List<CFunction> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final function = object as CFunction;
    _objects.add(function);
    switch (function) {
      case RegularFunction() ||
          GenerativeConstructor() ||
          GetterFunction() ||
          SetterFunction() ||
          FieldInitializerFunction():
        serializer.push(function.member.getOwner(serializer));
        serializer.push(function.member.name);
        break;
      case ClosureFunction():
        throw 'Unexpected ${function.runtimeType} in FunctionRefSerializationCluster';
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.functionRefs.index);
    serializer.writeUint(_objects.length);
    for (final function in _objects) {
      serializer.assignRef(function);
      serializer.writeUint(function.functionKind.index);
      switch (function) {
        case RegularFunction() ||
            GenerativeConstructor() ||
            GetterFunction() ||
            SetterFunction() ||
            FieldInitializerFunction():
          serializer.writeRefId(function.member.getOwner(serializer));
          serializer.writeRefId(function.member.name);
          break;
        case ClosureFunction():
          throw 'Unexpected ${function.runtimeType} in FunctionRefSerializationCluster';
      }
    }
  }
}

final class ClosureFunctionRefSerializationCluster
    extends SerializationCluster {
  final List<ClosureFunction> _objects = [];

  CFunction _enclosingMemberFunction(
    SnapshotSerializer serializer,
    ClosureFunction function,
  ) {
    final member = function.member;
    return serializer.functionRegistry.getFunction(
      member,
      isGetter: member is ast.Procedure && member.isGetter,
      isSetter: member is ast.Procedure && member.isSetter,
      isInitializer: member is ast.Field,
    );
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final function = object as ClosureFunction;
    _objects.add(function);
    serializer.push(_enclosingMemberFunction(serializer, function));
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.closureFunctionRefs.index);
    serializer.writeUint(_objects.length);
    for (final function in _objects) {
      serializer.assignRef(function);
      serializer.writeRefId(_enclosingMemberFunction(serializer, function));
      switch (function) {
        case TearOffFunction():
          serializer.writeUint(0);
        case LocalFunction():
          final id = function.localFunction.id.toInt();
          assert(id > 0);
          serializer.writeUint(id);
      }
    }
  }
}

final class ClosureRefSerializationCluster extends SerializationCluster {
  final List<ast.TearOffConstant> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final closure = object as ast.TearOffConstant;
    _objects.add(closure);
    serializer.push(
      serializer.functionRegistry.getFunction(closure.target, isTearOff: true),
    );
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.closureRefs.index);
    serializer.writeUint(_objects.length);
    for (final closure in _objects) {
      serializer.assignRef(closure);
      serializer.writeRefId(
        serializer.functionRegistry.getFunction(
          closure.target,
          isTearOff: true,
        ),
      );
    }
  }
}

typedef _ClosureFields = ({TearOffFunction function, ast.Constant? typeArgs});

final class ClosureSerializationCluster extends SerializationCluster {
  final List<ast.Constant> _objects = [];
  final List<_ClosureFields> _fields = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final closure = object as ast.Constant;
    _objects.add(closure);
    final target = switch (closure) {
      ast.TearOffConstant() => closure.target,
      ast.InstantiationConstant() =>
        (closure.tearOffConstant as ast.TearOffConstant).target,
      _ => throw 'Unexpected closure ${closure.runtimeType} $closure',
    };
    final function = serializer.functionRegistry.getFunction(
      target,
      isTearOff: true,
    ) as TearOffFunction;
    final typeArgs = function.hasFunctionTypeParameters
        ? (closure is ast.InstantiationConstant
              ? TypeArgumentsConstant(closure.types)
              : UnsetTypeArgumentsConstant())
        : null;
    _fields.add((function: function, typeArgs: typeArgs));
    serializer.push(function);
    serializer.push(typeArgs);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.closures.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (var i = 0; i < _objects.length; ++i) {
      final closure = _objects[i];
      final function = _fields[i].function;
      serializer.assignRef(closure);
      final hasDelayedTypeArgs = function.hasFunctionTypeParameters;
      final length = hasDelayedTypeArgs ? 1 : 0;
      serializer.writeUint(length);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final fields in _fields) {
      final function = fields.function;
      final hasDelayedTypeArgs = function.hasFunctionTypeParameters;
      final length = hasDelayedTypeArgs ? 1 : 0;
      serializer.writeUint(length);
      serializer.writeUint(
        serializer.objectLayout.vmOffsets.encodeClosureLengthAndFlags(
          length,
          hasDelayedTypeArgs: hasDelayedTypeArgs,
          hasInstantiatorTypeArgs: false,
          hasFunctionTypeArgs: false,
        ),
      );
      serializer.writeRefId(function);
      if (hasDelayedTypeArgs) {
        serializer.writeRefId(fields.typeArgs);
      } else {
        assert(fields.typeArgs == null);
      }
    }
  }
}

final class ArgumentsDescriptorRefSerializationCluster
    extends SerializationCluster {
  final List<ArgumentsShape> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final args = object as ArgumentsShape;
    _objects.add(args);
    for (final name in args.named) {
      serializer.push(name);
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.argumentsDescriptorRefs.index);
    serializer.writeUint(_objects.length);
    for (final args in _objects) {
      serializer.assignRef(args);
      serializer.writeUint(args.types);
      serializer.writeUint(args.positional);
      serializer.writeUint(args.named.length);
      for (final name in args.named) {
        serializer.writeRefId(name);
      }
    }
  }
}

final class RecordShapeRefSerializationCluster extends SerializationCluster {
  final List<RecordShape> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final shape = object as RecordShape;
    _objects.add(shape);
    for (final name in shape.named) {
      serializer.push(name);
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.recordShapeRefs.index);
    serializer.writeUint(_objects.length);
    for (final shape in _objects) {
      serializer.assignRef(shape);
      serializer.writeUint(shape.positional);
      serializer.writeUint(shape.named.length);
      for (final name in shape.named) {
        serializer.writeRefId(name);
      }
    }
  }
}

class ClosureData(
  final CFunction parentFunction,
  // Number of type parameters declared by the enclosing generic functions.
  final int numParentTypeArguments,
);

final class ClosureDataSerializationCluster extends SerializationCluster {
  final List<ClosureData> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final closureData = object as ClosureData;
    _objects.add(closureData);
    serializer.push(closureData.parentFunction);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.closureDatas.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final closureData in _objects) {
      serializer.assignRef(closureData);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final closureData in _objects) {
      serializer.writeRefId(closureData.parentFunction);
      serializer.writeUint(closureData.numParentTypeArguments);
    }
  }
}

/// Signature of a function which differs from a plain FunctionType:
///
/// - It may not have an implicit closure/receiver parameter
///   ([hasImplicitParameter] is false).
///
/// - It may be a signature of a closure nested in generic functions
///   ([numParentTypeArguments] > 0). In such case type parameters of
///   the signature follow type parameters of the enclosing functions
///   in the function type arguments vector.
///
/// Plain FunctionType is used for signatures with implicit parameter and
/// without parent type arguments.
class FunctionSignature(
  super.positionalParameters,
  super.returnType,
  super.declaredNullability, {
  super.namedParameters,
  super.typeParameters,
  super.requiredParameterCount,
  required final bool hasImplicitParameter,
  required final int numParentTypeArguments,
}) extends ast.FunctionType {
  static ast.FunctionType from(
    ast.FunctionType ft, {
    required bool hasImplicitParameter,
    int numParentTypeArguments = 0,
  }) {
    if (hasImplicitParameter && numParentTypeArguments == 0) return ft;
    if (ft.typeParameters.isNotEmpty) {
      final fresh = ast_type_algebra.getFreshStructuralParameters(
        ft.typeParameters,
      );
      return FunctionSignature(
        ast.DartTypeList.generate(
          ft.positionalParameters.length,
          (i) => fresh.substitute(ft.positionalParameters[i]),
        ),
        fresh.substitute(ft.returnType),
        ft.declaredNullability,
        namedParameters: ast.NamedDartTypeList.generate(
          ft.namedParameters.length,
          (i) => fresh.substituteNamed(ft.namedParameters[i]),
        ),
        typeParameters: fresh.freshTypeParameters,
        requiredParameterCount: ft.requiredParameterCount,
        hasImplicitParameter: hasImplicitParameter,
        numParentTypeArguments: numParentTypeArguments,
      );
    }
    return FunctionSignature(
      ft.positionalParameters,
      ft.returnType,
      ft.declaredNullability,
      namedParameters: ft.namedParameters,
      requiredParameterCount: ft.requiredParameterCount,
      hasImplicitParameter: hasImplicitParameter,
      numParentTypeArguments: numParentTypeArguments,
    );
  }

  @override
  int get hashCode =>
      Object.hash(super.hashCode, hasImplicitParameter, numParentTypeArguments);

  @override
  bool operator ==(Object other) =>
      other is FunctionSignature &&
      hasImplicitParameter == other.hasImplicitParameter &&
      numParentTypeArguments == other.numParentTypeArguments &&
      super == (other);
}

typedef _FunctionFields = ({
  Object name,
  ast.Class owner,
  ast.FunctionType signature,
  Object? /*ClosureData|???*/ data,
  ast.ListConstant positionalParameterNames,
  int startFileOffset,
  int endFileOffset,
  int kindTags,
  String? nativeName,
});

final class FunctionSerializationCluster extends SerializationCluster {
  final List<CFunction> _objects = [];
  final List<_FunctionFields> _fields = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final function = object as CFunction;
    _objects.add(function);

    final member = function.member;
    final functionNode = function.functionNode;
    final kind = function.functionKind;
    final name = function.mangledName;
    final owner = member.getOwner(serializer); // TODO: PatchClass
    final signature = switch (function) {
      ImplicitFieldGetter() => FunctionSignature.from(
        ast.FunctionType(
          ast.DartTypeList.empty,
          member.getterType,
          ast.Nullability.nonNullable,
        ),
        hasImplicitParameter: function.hasReceiverParameter,
      ),
      ImplicitFieldSetter() => FunctionSignature.from(
        ast.FunctionType(
          ast.DartTypeList(member.setterType),
          const ast.VoidType(),
          ast.Nullability.nonNullable,
        ),
        hasImplicitParameter: function.hasReceiverParameter,
      ),
      FieldInitializerFunction() => FunctionSignature.from(
        ast.FunctionType(
          ast.DartTypeList.empty,
          member.getterType,
          ast.Nullability.nonNullable,
        ),
        hasImplicitParameter: function.hasReceiverParameter,
      ),
      ClosureFunction() => FunctionSignature.from(
        function.functionType,
        hasImplicitParameter: true,
        numParentTypeArguments:
            function.numberOfEnclosingFunctionTypeParameters,
      ),
      _ => FunctionSignature.from(
        functionNode!.computeThisFunctionType(.nonNullable),
        hasImplicitParameter: function.hasReceiverParameter,
      ),
    };
    final positionalParameterNames = getListConstant([
      if (function.hasReceiverParameter) '#receiver',
      if (function.hasClosureParameter) '#closure',
      if (function is ImplicitFieldSetter) '#value',
      for (final p in functionNode?.positionalParameters ?? []) p.parameterName,
    ]);
    // TODO: source positions for implicit getters and setters
    final startFileOffset = functionNode?.fileOffset ?? 0;
    final endFileOffset = functionNode?.fileEndOffset ?? 0;

    final coreTypes = GlobalContext.instance.coreTypes;
    final String? nativeName =
        (member.isExternal && function is! ClosureFunction)
        ? getExternalName(coreTypes, member)
        : null;

    final data = switch (function) {
      // TODO: implicit_static_closure
      LocalFunction() => ClosureData(
        function.enclosingFunction,
        function.numberOfEnclosingFunctionTypeParameters,
      ),
      TearOffFunction() => ClosureData(
        serializer.functionRegistry.getFunction(function.member),
        0,
      ),
      ImplicitFieldGetter() ||
      ImplicitFieldSetter() ||
      FieldInitializerFunction() => member,
      _ => null,
    };

    var kindTags = 0;
    final vmOffsets = serializer.objectLayout.vmOffsets;
    switch (function) {
      case LocalFunction():
        final localFunction = function.localFunction;
        kindTags |=
            (localFunction is ast.FunctionDeclaration &&
                localFunction.isInvisible(coreTypes))
            ? 0
            : (1 << vmOffsets.Function_kVisibleBitPos);
        break;
      case TearOffFunction():
        // No tag bits.
        break;
      default:
        kindTags |=
            (member.isAbstract
                ? (1 << vmOffsets.Function_kAbstractBitPos)
                : 0) |
            (member.isInvisible(coreTypes)
                ? 0
                : (1 << vmOffsets.Function_kVisibleBitPos)) |
            ((function is ImplicitFieldGetter ||
                    function is ImplicitFieldSetter ||
                    (member is ast.Constructor && member.isSynthetic))
                ? 0
                : (1 << vmOffsets.Function_kDebuggableBitPos)) |
            ((member is ast.Procedure &&
                    (member.isSynthetic || member.isNoSuchMethodForwarder))
                ? (1 << vmOffsets.Function_kIsSyntheticBitPos)
                : 0) |
            (member.isExtensionMember
                ? (1 << vmOffsets.Function_kIsExtensionMemberBitPos)
                : 0) |
            (member.isExtensionTypeMember
                ? (1 << vmOffsets.Function_kIsExtensionTypeMemberBitPos)
                : 0);
        if (member.isExternal) {
          if (nativeName == null) {
            kindTags |=
                (1 << vmOffsets.Function_kExternalBitPos) |
                (member.isFfiNative(coreTypes)
                    ? (1 << vmOffsets.Function_kNativeBitPos)
                    : 0);
          } else {
            kindTags |= (1 << vmOffsets.Function_kNativeBitPos);
          }
        }
    }
    final modifier = switch (function.asyncMarker) {
      .Sync => 0,
      .SyncStar => vmOffsets.UntaggedFunction_kSyncGen,
      .Async => vmOffsets.UntaggedFunction_kAsync,
      .AsyncStar => vmOffsets.UntaggedFunction_kAsyncGen,
    };
    final ast.Annotatable? annotatable = switch (function) {
      LocalFunction(:final ast.FunctionDeclaration localFunction) =>
        localFunction.variable,
      LocalFunction() ||
      TearOffFunction() ||
      ImplicitFieldGetter() ||
      ImplicitFieldSetter() ||
      FieldInitializerFunction() ||
      MethodExtractor() => null,
      RegularFunction() ||
      GenerativeConstructor() ||
      GetterFunction() ||
      SetterFunction() => member,
    };
    final hasPragma =
        annotatable != null && serializer.addPragmas(function, annotatable);
    kindTags |=
        (kind.index << vmOffsets.Function_kKindBitsPos) |
        (modifier << vmOffsets.Function_kModifierBitsPos) |
        (hasPragma ? (1 << vmOffsets.Function_kHasPragmaBitPos) : 0) |
        // Constructor tear-offs are static closures.
        ((member.isInstanceMember ||
                (member is ast.Constructor && function is! TearOffFunction))
            ? 0
            : (1 << vmOffsets.Function_kStaticBitPos));

    serializer.push(name);
    serializer.push(owner);
    serializer.push(signature);
    serializer.push(data);
    serializer.push(positionalParameterNames);
    serializer.push(nativeName);
    _fields.add((
      name: name,
      owner: owner,
      signature: signature,
      data: data,
      positionalParameterNames: positionalParameterNames,
      startFileOffset: startFileOffset,
      endFileOffset: endFileOffset,
      kindTags: kindTags,
      nativeName: nativeName,
    ));

    // Types of covariant parameters are widened to Object? in tear-offs.
    // Runtime cannot do that when creating implicit closure functions
    // as covariance of parameters is not known at run time
    // (see Function::ReadParameterCovariance). So tear-off functions of
    // instance methods with covariant parameters are eagerly included
    // into the snapshot and reused by the runtime.
    if (function is RegularFunction &&
        TearOffFunction.hasCovariantParameters(member) &&
        !member.isAbstract &&
        !member.enclosingClass!.isMixinDeclaration) {
      serializer.push(
        serializer.functionRegistry.getFunction(member, isTearOff: true),
      );
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.functions.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final function in _objects) {
      serializer.assignRef(function);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0; i < _objects.length; i++) {
      final fields = _fields[i];
      serializer.writeRefId(fields.name);
      serializer.writeRefId(fields.owner);
      serializer.writeRefId(fields.signature);
      serializer.writeRefId(fields.data);
      serializer.writeRefId(fields.positionalParameterNames);
      serializer.writeUint(fields.startFileOffset + 1);
      serializer.writeUint(fields.endFileOffset + 1);
      serializer.writeUint(fields.kindTags);
      final nativeName = fields.nativeName;
      if (nativeName != null) {
        serializer.writeRefId(nativeName);
      }
    }
  }

  @override
  void writePostLoad(SnapshotSerializer serializer, PostLoadStage stage) {
    if (stage != .finalize) return;
    for (final function in _objects) {
      if (function is LocalFunction) {
        final localFunctionId = function.localFunction.id.toInt();
        assert(localFunctionId > 0);
        serializer.writeUint(localFunctionId);
      }
    }
  }
}

final class OneByteStringSerializationCluster extends SerializationCluster {
  final List<String> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final string = object as String;
    _objects.add(string);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.oneByteStrings.index);
    serializer.writeUint(_objects.length);
    for (final string in _objects) {
      serializer.assignRef(string);
      serializer.writeUint(string.length);
      serializer.out.writeUint8List(string.codeUnits);
    }
  }

  static bool isOneByteString(String value) {
    const maxLatin1 = 0xff;
    for (var i = 0; i < value.length; ++i) {
      if (value.codeUnitAt(i) > maxLatin1) {
        return false;
      }
    }
    return true;
  }
}

final class TwoByteStringSerializationCluster extends SerializationCluster {
  final List<String> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final string = object as String;
    _objects.add(string);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.twoByteStrings.index);
    serializer.writeUint(_objects.length);
    for (final string in _objects) {
      serializer.assignRef(string);
      serializer.writeUint(string.length);
      serializer.out.align(2);
      serializer.out.writeUtf16String(string);
    }
  }
}

final class PrivateNameSerializationCluster extends SerializationCluster {
  final List<PrivateName> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final name = object as PrivateName;
    _objects.add(name);
    serializer.push(name.library);
    serializer.push(name.text);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.privateNames.index);
    serializer.writeUint(_objects.length);
    for (final name in _objects) {
      serializer.assignRef(name);
      serializer.writeRefId(name.library);
      serializer.writeRefId(name.text);
    }
  }
}

final class QualifiedPrivateNameSerializationCluster
    extends SerializationCluster {
  final List<QualifiedPrivateName> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final name = object as QualifiedPrivateName;
    _objects.add(name);
    serializer.push(name.className);
    serializer.push(name.name);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.qualifiedPrivateNames.index);
    serializer.writeUint(_objects.length);
    for (final name in _objects) {
      serializer.assignRef(name);
      serializer.writeRefId(name.className);
      serializer.writeRefId(name.name);
    }
  }
}

final class IntSerializationCluster extends SerializationCluster {
  final List<int> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final integer = object as int;
    _objects.add(integer);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.ints.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    // Move Smi values to the beginning.
    final objectLayout = serializer.objectLayout;
    var i = 0;
    for (var j = 0; j < _objects.length; ++j) {
      final v = _objects[j];
      if (objectLayout.isSmi(v)) {
        final tmp = _objects[i];
        _objects[i] = v;
        _objects[j] = tmp;
        ++i;
      }
    }
    serializer.writeUint(_objects.length);
    serializer.writeUint(i);
    for (final integer in _objects) {
      serializer.assignRef(integer);
      serializer.writeInt(integer);
    }
  }
}

final class DoubleSerializationCluster extends SerializationCluster {
  final List<ast.DoubleConstant> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final dbl = object as ast.DoubleConstant;
    _objects.add(dbl);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.doubles.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final dbl in _objects) {
      serializer.assignRef(dbl);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final dbl in _objects) {
      serializer.out.writeDouble(dbl.value);
    }
  }
}

/// Serialization cluster for constant lists.
///
/// On the VM, constant lists are represented with dart:core._ImmutableList
/// objects / Array handles with kImmutableArrayCid class id.
final class ListSerializationCluster extends SerializationCluster {
  final List<ast.ListConstant> _objects = [];

  Object? _typeArguments(ast.ListConstant list) {
    final typeArg = list.typeArgument;
    if (typeArg is ast.DynamicType) return null;
    return TypeArgumentsConstant([typeArg]);
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final list = object as ast.ListConstant;
    _objects.add(list);
    serializer.push(_typeArguments(list));
    for (final entry in list.entries) {
      serializer.push(entry);
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.lists.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final list in _objects) {
      serializer.assignRef(list);
      serializer.writeUint(list.entries.length);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final list in _objects) {
      serializer.writeUint(list.entries.length);
      serializer.writeRefId(_typeArguments(list));
      for (final entry in list.entries) {
        serializer.writeRefId(entry);
      }
    }
  }
}

final class MapSerializationCluster extends SerializationCluster {
  final List<ast.MapConstant> _objects = [];
  final List<ast.ListConstant> _dataLists = [];

  Object? _typeArguments(ast.MapConstant map) {
    final keyType = map.keyType;
    final valueType = map.valueType;
    if (keyType is ast.DynamicType && valueType is ast.DynamicType) return null;
    return TypeArgumentsConstant([keyType, valueType]);
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final map = object as ast.MapConstant;
    final data = ast.ListConstant(
      const ast.DynamicType(),
      ast.ConstantList.generate(map.entries.length * 2, (i) {
        final entry = map.entries[i >> 1];
        return i.isEven ? entry.key : entry.value;
      }),
    );
    _objects.add(map);
    _dataLists.add(data);
    serializer.push(_typeArguments(map));
    serializer.push(data);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.maps.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final map in _objects) {
      serializer.assignRef(map);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0; i < _objects.length; ++i) {
      final map = _objects[i];
      final data = _dataLists[i];
      serializer.writeRefId(_typeArguments(map));
      serializer.writeRefId(data);
      serializer.writeUint(map.entries.length << 1);
    }
  }
}

final class SetSerializationCluster extends SerializationCluster {
  final List<ast.SetConstant> _objects = [];
  final List<ast.ListConstant> _dataLists = [];

  Object? _typeArguments(ast.SetConstant obj) {
    final typeArg = obj.typeArgument;
    if (typeArg is ast.DynamicType) return null;
    return TypeArgumentsConstant([typeArg]);
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final obj = object as ast.SetConstant;
    final data = ast.ListConstant(const ast.DynamicType(), obj.entries);
    _objects.add(obj);
    _dataLists.add(data);
    serializer.push(_typeArguments(obj));
    serializer.push(data);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.sets.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final obj in _objects) {
      serializer.assignRef(obj);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0; i < _objects.length; ++i) {
      final obj = _objects[i];
      final data = _dataLists[i];
      serializer.writeRefId(_typeArguments(obj));
      serializer.writeRefId(data);
      serializer.writeUint(obj.entries.length);
    }
  }
}

/// Serialization cluster for constant records.
final class RecordSerializationCluster extends SerializationCluster {
  final List<ast.RecordConstant> _objects = [];
  final List<RecordShape> _shapes = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final record = object as ast.RecordConstant;
    final shape = RecordType(record.recordType).shape;
    _objects.add(record);
    _shapes.add(shape);
    serializer.push(shape);
    for (final e in record.positional) {
      serializer.push(e);
    }
    for (final e in record.named.values) {
      serializer.push(e);
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.records.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final record in _objects) {
      serializer.assignRef(record);
      serializer.writeUint(record.positional.length + record.named.length);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0, n = _objects.length; i < n; ++i) {
      final record = _objects[i];
      final shape = _shapes[i];
      serializer.writeRefId(shape);
      for (final e in record.positional) {
        serializer.writeRefId(e);
      }
      for (final name in shape.named) {
        serializer.writeRefId(record.named[name]!);
      }
    }
  }
}

final class InstanceSerializationCluster extends SerializationCluster {
  final ast.Class _cls;
  final List<ast.InstanceConstant> _objects = [];

  InstanceSerializationCluster(this._cls);

  Object? _typeArguments(ast.InstanceConstant obj) {
    final typeArgs = getInstantiatorTypeArguments(_cls, obj.typeArguments);
    if (typeArgs == null) return null;
    return TypeArgumentsConstant(typeArgs);
  }

  List<ast.Reference?> _computeFieldOrder(
    SnapshotSerializer serializer,
    CField? typeArgumentsField,
  ) {
    final objectLayout = serializer.objectLayout;
    final offsetToField = <int, ast.Field>{};
    for (ast.Class? cls = _cls; cls != null; cls = cls.superclass) {
      for (final field in cls.fields) {
        if (field.isInstanceMember) {
          offsetToField[objectLayout.getFieldOffset(CField(field))] = field;
        }
      }
    }
    final typeArgsOffset = (typeArgumentsField != null)
        ? objectLayout.getFieldOffset(typeArgumentsField)
        : -1;
    final compressedWordSize = objectLayout.compressedWordSize;
    final firstOffset = objectLayout.vmOffsets.Instance_first_field_offset;
    final size = objectLayout.getUnalignedInstanceSize(_cls);
    // TODO: support unboxed fields
    return [
      for (
        int offset = firstOffset;
        offset < size;
        offset += compressedWordSize
      )
        (offset == typeArgsOffset)
            ? null
            : offsetToField[offset]!.fieldReference,
    ];
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final obj = object as ast.InstanceConstant;
    assert(obj.classNode == _cls);
    if (_objects.isEmpty) {
      serializer.push(_cls);
      serializer.markClassAllocated(_cls);
    }
    _objects.add(obj);
    serializer.push(_typeArguments(obj));
    for (final fieldValue in obj.fieldValues.values) {
      serializer.push(fieldValue);
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.instances.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    serializer.writeUint(
      serializer.objectLayout.getUnalignedInstanceSize(_cls),
    );
    serializer.writeUint(serializer.objectLayout.getInstanceSize(_cls));
    for (final obj in _objects) {
      serializer.assignRef(obj);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    serializer.writeRefId(_cls);
    final typeArgumentsField = serializer.objectLayout.getTypeArgumentsField(
      _cls,
    );
    final fields = _computeFieldOrder(serializer, typeArgumentsField);
    for (final obj in _objects) {
      for (final field in fields) {
        if (field == null) {
          serializer.writeRefId(_typeArguments(obj));
        } else {
          serializer.writeRefId(obj.fieldValues[field]!);
        }
      }
    }
  }
}

final class AnnotationsSerializationCluster extends SerializationCluster {
  final List<({Object declaration, ast.ListConstant annotations})> _entries =
      [];

  void add(
    SnapshotSerializer serializer,
    Object declaration,
    ast.ListConstant annotations,
  ) {
    _entries.add((declaration: declaration, annotations: annotations));
    serializer.push(annotations);
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    throw 'Should not be called.';
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.annotations.index);
  }

  @override
  void writePostLoad(SnapshotSerializer serializer, PostLoadStage stage) {
    if (stage != .canonicalize) return;
    serializer.writeUint(_entries.length);
    for (final e in _entries) {
      serializer.writeRefId(e.declaration);
      serializer.writeRefId(e.annotations);
    }
  }
}

final class TypeArgumentsSerializationCluster extends SerializationCluster {
  final List<TypeArgumentsConstant> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final typeArgs = object as TypeArgumentsConstant;
    _objects.add(typeArgs);
    for (final type in typeArgs.types) {
      serializer.push(type);
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.typeArguments.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final typeArgs in _objects) {
      serializer.assignRef(typeArgs);
      serializer.writeUint(typeArgs.types.length);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final typeArgs in _objects) {
      serializer.writeUint(typeArgs.types.length);
      for (final type in typeArgs.types) {
        serializer.writeRefId(type);
      }
    }
  }
}

final class InterfaceTypeSerializationCluster extends SerializationCluster {
  final List<ast.InterfaceType> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final type = object as ast.InterfaceType;
    _objects.add(type);
    serializer.push(type.classNode);
    serializer.push(TypeArgumentsConstant(type.typeArguments));
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.interfaceTypes.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final type in _objects) {
      serializer.assignRef(type);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final type in _objects) {
      serializer.writeRefId(type.classNode);
      serializer.writeUint(
        type.declaredNullability == ast.Nullability.nullable ? 1 : 0,
      );
      serializer.writeRefId(TypeArgumentsConstant(type.typeArguments));
    }
  }
}

/// Declaration of type parameters, corresponds to the VM TypeParameters object.
class TypeParameters._(
  final ast.ListConstant names,
  final TypeArgumentsConstant bounds,
  final TypeArgumentsConstant defaultTypes,
) {
  factory fromTypeParameters(List<ast.TypeParameter> params) {
    final names = getListConstant([for (final p in params) p.name!]);
    final bounds = TypeArgumentsConstant([for (final p in params) p.bound]);
    final defaultTypes = TypeArgumentsConstant([
      for (final p in params) p.defaultType,
    ]);
    return TypeParameters._(names, bounds, defaultTypes);
  }
  factory fromStructuralParameters(List<ast.StructuralParameter> params) {
    final names = getListConstant([for (final p in params) p.name!]);
    final bounds = TypeArgumentsConstant([for (final p in params) p.bound]);
    final defaultTypes = TypeArgumentsConstant([
      for (final p in params) p.defaultType,
    ]);
    return TypeParameters._(names, bounds, defaultTypes);
  }
}

final class TypeParametersSerializationCluster extends SerializationCluster {
  final List<TypeParameters> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final obj = object as TypeParameters;
    _objects.add(obj);
    serializer.push(obj.names);
    serializer.push(obj.bounds);
    serializer.push(obj.defaultTypes);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.typeParameters.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final obj in _objects) {
      serializer.assignRef(obj);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0; i < _objects.length; i++) {
      final obj = _objects[i];
      serializer.writeRefId(obj.names);
      serializer.writeRefId(obj.bounds);
      serializer.writeRefId(obj.defaultTypes);
    }
  }
}

final class FunctionTypeSerializationCluster extends SerializationCluster {
  final List<ast.FunctionType> _objects = [];
  final List<
    ({
      TypeParameters? typeParameters,
      ast.ListConstant parameterTypes,
      ast.ListConstant parameterNames,
    })
  >
  _fields = [];

  static bool _hasImplicitParameter(ast.FunctionType type) =>
      (type is! FunctionSignature) || type.hasImplicitParameter;

  /// Returns flags of named parameters packed into Smis, which follow
  /// parameter names in the FunctionType::named_parameter_names array.
  /// Trailing zero elements are omitted
  /// (see FunctionType::GetRequiredFlagIndex and
  /// FunctionType::FinalizeNameArray in runtime/vm/object.cc).
  static List<int> _namedParameterFlags(
    ast.FunctionType type,
    VMOffsets vmOffsets,
  ) {
    final flagsPerElement =
        vmOffsets.UntaggedFunctionType_kNumParameterFlagsPerElement;
    final numFlags = vmOffsets.UntaggedFunctionType_kNumParameterFlags;
    final requiredFlag =
        1 << vmOffsets.UntaggedFunctionType_kRequiredNamedParameterFlag;
    final namedParameters = type.namedParameters;
    final flags = <int>[];
    for (var i = 0; i < namedParameters.length; ++i) {
      if (namedParameters[i].isRequired) {
        final index = i ~/ flagsPerElement;
        while (flags.length <= index) {
          flags.add(0);
        }
        flags[index] |= requiredFlag << ((i % flagsPerElement) * numFlags);
      }
    }
    return flags;
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final type = object as ast.FunctionType;
    _objects.add(type);
    if (type.typeParameters.isNotEmpty) {
      // Establish StructuralParameter -> owner links.
      final typeParamCluster = serializer.getPredefinedCluster(
        PredefinedClusters.typeParameterTypes,
      ) as TypeParameterTypeSerializationCluster;
      for (final tp in type.typeParameters) {
        typeParamCluster._structuralParameterOwner[tp] = type;
      }
    }
    final typeParameters = type.typeParameters.isNotEmpty
        ? TypeParameters.fromStructuralParameters(type.typeParameters)
        : null;
    final parameterTypes = getListConstant([
      if (_hasImplicitParameter(type))
        const ast.DynamicType(), // implicit receiver/closure parameter
      ...type.positionalParameters,
      for (final np in type.namedParameters) np.type,
    ]);
    final parameterNames = getListConstant([
      for (final np in type.namedParameters) np.name,
      ..._namedParameterFlags(type, serializer.objectLayout.vmOffsets),
    ]);
    serializer.push(typeParameters);
    serializer.push(type.returnType);
    serializer.push(parameterTypes);
    serializer.push(parameterNames);
    _fields.add((
      typeParameters: typeParameters,
      parameterTypes: parameterTypes,
      parameterNames: parameterNames,
    ));
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.functionTypes.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final type in _objects) {
      serializer.assignRef(type);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0; i < _objects.length; i++) {
      final type = _objects[i];
      final fields = _fields[i];
      serializer.writeUint(
        type.declaredNullability == ast.Nullability.nullable ? 1 : 0,
      );
      serializer.writeRefId(fields.typeParameters);
      serializer.writeRefId(type.returnType);
      serializer.writeRefId(fields.parameterTypes);
      serializer.writeRefId(fields.parameterNames);
      final vmOffsets = serializer.objectLayout.vmOffsets;
      final numImplicitParams = _hasImplicitParameter(type) ? 1 : 0;
      final numFixedParams = numImplicitParams + type.requiredParameterCount;
      final numOptionalParams = type.namedParameters.isNotEmpty
          ? type.namedParameters.length
          : (type.positionalParameters.length - type.requiredParameterCount);
      assert(
        numImplicitParams <
            (1 <<
                vmOffsets
                    .UntaggedFunctionType_kPackedNumImplicitParametersSize),
      );
      assert(
        numFixedParams <
            (1 << vmOffsets.UntaggedFunctionType_kPackedNumFixedParametersSize),
      );
      assert(
        numOptionalParams <
            (1 <<
                vmOffsets
                    .UntaggedFunctionType_kPackedNumOptionalParametersSize),
      );
      final packedParamCounts =
          (numImplicitParams <<
              vmOffsets.UntaggedFunctionType_kPackedNumImplicitParametersPos) |
          (type.namedParameters.isNotEmpty
              ? (1 <<
                    vmOffsets
                        .UntaggedFunctionType_kPackedHasNamedOptionalParametersPos)
              : 0) |
          (numFixedParams <<
              vmOffsets.UntaggedFunctionType_kPackedNumFixedParametersPos) |
          (numOptionalParams <<
              vmOffsets.UntaggedFunctionType_kPackedNumOptionalParametersPos);
      serializer.writeUint(packedParamCounts);

      final numTypeParams = type.typeParameters.length;
      assert(
        numTypeParams <
            (1 << vmOffsets.UntaggedFunctionType_kPackedNumTypeParametersSize),
      );
      final packedTypeParamCount =
          (type.typeParameters.length <<
          vmOffsets.UntaggedFunctionType_kPackedNumTypeParametersPos);
      serializer.writeUint(packedTypeParamCount);
    }
  }
}

final class RecordTypeSerializationCluster extends SerializationCluster {
  final List<ast.RecordType> _objects = [];
  final List<RecordShape> _shapes = [];
  final List<ast.ListConstant> _fieldTypes = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final type = object as ast.RecordType;
    final shape = RecordType(type.withDeclaredNullability(.nonNullable)).shape;
    final fieldTypes = getListConstant([
      ...type.positional,
      for (final nt in type.named) nt.type,
    ]);
    _objects.add(type);
    _shapes.add(shape);
    _fieldTypes.add(fieldTypes);
    serializer.push(shape);
    serializer.push(fieldTypes);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.recordTypes.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final type in _objects) {
      serializer.assignRef(type);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0, n = _objects.length; i < n; ++i) {
      final type = _objects[i];
      final shape = _shapes[i];
      final fieldTypes = _fieldTypes[i];
      serializer.writeUint(
        type.declaredNullability == ast.Nullability.nullable ? 1 : 0,
      );
      serializer.writeRefId(shape);
      serializer.writeRefId(fieldTypes);
    }
  }
}

final class TypeParameterTypeSerializationCluster extends SerializationCluster {
  final List<ast.DartType> _objects = [];

  // Filled by FunctionTypeSerializationCluster when tracing corresponding
  // function types, as there is no link in the AST.
  final Map<ast.StructuralParameter, ast.FunctionType>
  _structuralParameterOwner = {};

  Object _getTypeParameterOwner(
    SnapshotSerializer serializer,
    ast.GenericDeclaration declaration,
  ) {
    switch (declaration) {
      case ast.Class():
        return declaration;
      case ast.GenericFunction():
        return declaration.function.computeThisFunctionType(.nonNullable);
      default:
        throw 'Unexpected type parameter declaration ${declaration.runtimeType} $declaration';
    }
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final type = object as ast.DartType;
    _objects.add(type);
    switch (type) {
      case ast.TypeParameterType():
        serializer.push(
          _getTypeParameterOwner(serializer, type.parameter.declaration!),
        );
        break;
      case ast.StructuralParameterType():
        serializer.push(_structuralParameterOwner[type.parameter]!);
        break;
      default:
        throw 'Unexpected type parameter ${type.runtimeType} $type';
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.typeParameterTypes.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final type in _objects) {
      serializer.assignRef(type);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0; i < _objects.length; i++) {
      final type = _objects[i];
      serializer.writeUint(
        type.declaredNullability == ast.Nullability.nullable ? 1 : 0,
      );
      Object owner;
      int indexInOwner;
      int indexInTAV;
      switch (type) {
        case ast.TypeParameterType():
          final declaration = type.parameter.declaration!;
          owner = _getTypeParameterOwner(serializer, declaration);
          indexInOwner = declaration.typeParameters.indexOf(type.parameter);
          indexInTAV = computeIndexOfTypeParameter(type.parameter);
          break;
        case ast.StructuralParameterType():
          final functionType = _structuralParameterOwner[type.parameter]!;
          owner = functionType;
          indexInOwner = functionType.typeParameters.indexOf(type.parameter);
          // Type parameters of closures nested in generic functions
          // follow type parameters of the enclosing functions.
          // Other function types do not have parent type arguments.
          indexInTAV =
              indexInOwner +
              ((functionType is FunctionSignature)
                  ? functionType.numParentTypeArguments
                  : 0);
          break;
        default:
          throw 'Unexpected type parameter ${type.runtimeType} $type';
      }
      assert(indexInOwner >= 0);
      assert(indexInTAV >= indexInOwner);
      serializer.writeRefId(owner);
      serializer.writeUint(indexInOwner);
      serializer.writeUint(indexInTAV);
    }
  }
}

final class CodeSerializationCluster extends SerializationCluster {
  final List<Code> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final code = object as Code;
    assert(
      (_objects.isEmpty && code.instructionsImageOffset == 0) ||
          _objects.last.instructionsImageOffset! +
                  _objects.last.instructions.lengthInBytes ==
              code.instructionsImageOffset,
    );
    _objects.add(code);
    serializer.push(code.function);
    serializer.push(code.objectPool);
    serializer.push(code.exceptionHandlers);
    serializer.push(code.pcDescriptors);
    serializer.push(code.catchEntryMoves);
    serializer.push(code.compressedStackMaps);
    serializer.push(code.codeSourceMap);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.codes.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final obj in _objects) {
      serializer.assignRef(obj);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final code in _objects) {
      serializer.writeRefId(code.objectPool);
      serializer.writeRefId(code.function);
      serializer.writeRefId(code.exceptionHandlers);
      serializer.writeRefId(code.pcDescriptors);
      serializer.writeRefId(code.catchEntryMoves);
      serializer.writeRefId(code.compressedStackMaps);
      serializer.writeRefId(code.codeSourceMap);
      serializer.writeUint(code.instructions.lengthInBytes);
    }
  }
}

class ICData(
  final CFunction owner,
  final ArgumentsShape argumentsShape,
  final Name targetName,
);

final class ICDataSerializationCluster extends SerializationCluster {
  final List<ICData> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final obj = object as ICData;
    _objects.add(obj);
    serializer.push(obj.targetName);
    serializer.push(obj.argumentsShape);
    serializer.push(obj.owner);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.icDatas.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final obj in _objects) {
      serializer.assignRef(obj);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final obj in _objects) {
      serializer.writeRefId(obj.targetName);
      serializer.writeRefId(obj.argumentsShape);
      serializer.writeRefId(obj.owner);
    }
  }
}

final class SubtypeTestCacheSerializationCluster extends SerializationCluster {
  final List<SubtypeTestCache> _objects = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final obj = object as SubtypeTestCache;
    _objects.add(obj);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.subtypeTestCaches.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final obj in _objects) {
      serializer.assignRef(obj);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final obj in _objects) {
      serializer.writeUint(obj.numInputs);
    }
  }
}

final class ObjectPoolSerializationCluster extends SerializationCluster {
  final List<ObjectPool> _objects = [];
  final Map<ICDataCallEntry, ICData> icDatas = {};

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final pool = object as ObjectPool;
    _objects.add(pool);
    for (final entry in pool.entries) {
      if (entry is SpecializedEntry) {
        switch (entry) {
          case NewObjectTags():
            serializer.push(entry.cls);
            serializer.markClassAllocated(entry.cls);
          case StaticFieldOffset():
            serializer.push(entry.field);
          case ICDataCallEntry():
            final icData = icDatas[entry] = ICData(
              entry.owner,
              entry.argumentsShape,
              entry.selector,
            );
            serializer.push(icData);
            serializer.push(entry.dispatcherCode);
          case SubtypeTestCacheWithName():
            serializer.push(entry.stc);
            serializer.push(entry.name);
          case NativeFunction():
          case FfiNativeFunction():
          case ReservedEntry():
            break;
        }
      } else if (entry is! UnboxedConstant) {
        serializer.push(entry);
      }
    }
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.objectPools.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final pool in _objects) {
      serializer.assignRef(pool);
      serializer.writeUint(pool.entries.length);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final pool in _objects) {
      serializer.writeUint(pool.entries.length);
      for (final entry in pool.entries) {
        if (entry is SpecializedEntry) {
          switch (entry) {
            case NewObjectTags():
              serializer.writeUint(ObjectPoolEntryKind.newObjectTags.index);
              serializer.writeRefId(entry.cls);
              serializer.writeUint(
                serializer.objectLayout.getInstanceSize(entry.cls),
              );
            case StaticFieldOffset():
              serializer.writeUint(ObjectPoolEntryKind.staticFieldOffset.index);
              serializer.writeRefId(entry.field);
            case InterfaceCallEntry():
              serializer.writeUint(ObjectPoolEntryKind.interfaceCall.index);
              serializer.writeRefId(icDatas[entry]);
              serializer.writeRefId(entry.dispatcherCode);
            case DynamicCallEntry():
              serializer.writeUint(ObjectPoolEntryKind.dynamicCall.index);
              serializer.writeRefId(icDatas[entry]);
              serializer.writeRefId(entry.dispatcherCode);
            case SubtypeTestCacheWithName():
              serializer.writeUint(ObjectPoolEntryKind.objectRef.index);
              serializer.writeRefId(entry.stc);
              serializer.writeUint(ObjectPoolEntryKind.objectRef.index);
              serializer.writeRefId(entry.name);
            case NativeFunction():
              serializer.writeUint(ObjectPoolEntryKind.nativeFunction.index);
            case FfiNativeFunction():
              // Initially 0, populated when native function is resolved.
              serializer.writeUint(ObjectPoolEntryKind.unboxedInt.index);
              serializer.writeInt(0);
            case ReservedEntry():
          }
        } else if (entry is UnboxedIntConstant) {
          serializer.writeUint(ObjectPoolEntryKind.unboxedInt.index);
          serializer.writeInt(entry.value);
        } else if (entry is UnboxedDoubleConstant) {
          serializer.writeUint(ObjectPoolEntryKind.unboxedDouble.index);
          serializer.out.writeDouble(entry.value);
        } else {
          serializer.writeUint(ObjectPoolEntryKind.objectRef.index);
          serializer.writeRefId(entry);
        }
      }
    }
  }
}

final class ExceptionHandlersSerializationCluster extends SerializationCluster {
  final List<ExceptionHandlers> _objects = [];
  final List<ast.ListConstant> _guardTypes = [];

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final exceptionHandlers = object as ExceptionHandlers;
    _objects.add(exceptionHandlers);
    final guardTypes = getListConstant([
      for (final handler in exceptionHandlers.handlers)
        getListConstant(handler.guardTypes),
    ]);
    _guardTypes.add(guardTypes);
    serializer.push(guardTypes);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.exceptionHandlers.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final eh in _objects) {
      serializer.assignRef(eh);
      serializer.writeUint(eh.handlers.length);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (var i = 0, n = _objects.length; i < n; ++i) {
      final eh = _objects[i];
      final guardTypes = _guardTypes[i];
      serializer.writeUint(eh.handlers.length);
      serializer.writeUint(eh.hasAsyncHandler ? 1 : 0);
      serializer.writeRefId(guardTypes);
      for (final handler in eh.handlers) {
        serializer.writeUint(handler.pcOffset);
        serializer.writeUint(handler.outerIndex + 1);
        serializer.writeUint(handler.needsStackTrace ? 1 : 0);
        serializer.writeUint(handler.hasCatchAll ? 1 : 0);
        serializer.writeUint(handler.isSynthetic ? 1 : 0);
      }
    }
  }
}

final class PcDescriptorsSerializationCluster extends SerializationCluster {
  final List<PcDescriptors> _objects = [];
  final List<SnapshotStreamWriter> _encoded = [];

  SnapshotStreamWriter _encode(
    SnapshotSerializer serializer,
    PcDescriptors pcDescriptors,
  ) {
    final vmOffsets = serializer.objectLayout.vmOffsets;
    final stream = SnapshotStreamWriter(initialSize: 32);
    var previousPcOffset = 0;
    var previousFileOffset = 0;
    for (final cs in pcDescriptors.callSites) {
      final packedFields =
          (PcDescriptorKind.Other.index <<
              vmOffsets.UntaggedPcDescriptors_kKindBitsPos) |
          ((cs.exceptionHandlerIndex + 1) <<
              vmOffsets.UntaggedPcDescriptors_kTryIndexBitsPos);
      stream.writeSLEB128(packedFields);
      final pcOffset = cs.pcOffset;
      stream.writeSLEB128(pcOffset - previousPcOffset);
      previousPcOffset = pcOffset;
      stream.writeSLEB128(0); // Delta-encoded deoptId.
      final fileOffset = cs.sourcePosition.fileOffset;
      stream.writeSLEB128(fileOffset - previousFileOffset);
      previousFileOffset = fileOffset;
    }
    return stream;
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final pcDescriptors = object as PcDescriptors;
    _objects.add(pcDescriptors);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.pcDescriptors.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final pcDescriptors in _objects) {
      serializer.assignRef(pcDescriptors);
      final encoded = _encode(serializer, pcDescriptors);
      _encoded.add(encoded);
      serializer.writeUint(encoded.position);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final encoded in _encoded) {
      serializer.writeUint(encoded.position);
      for (final buf in encoded.getContents()) {
        serializer.out.writeUint8List(buf);
      }
    }
  }
}

final class CatchEntryMovesSerializationCluster extends SerializationCluster {
  final List<CatchEntryMoves> _objects = [];
  final List<SnapshotStreamWriter> _encoded = [];

  SnapshotStreamWriter _encode(
    SnapshotSerializer serializer,
    CatchEntryMoves catchEntryMoves,
  ) {
    final stream = SnapshotStreamWriter(initialSize: 16);
    for (final es in catchEntryMoves.exceptionSites) {
      stream.writeInt(es.pcOffset);
      // TODO: write moves
      stream.writeInt(0); // length
      stream.writeInt(0); // suffix length
      stream.writeInt(0); // suffix offset
    }
    return stream;
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final catchEntryMoves = object as CatchEntryMoves;
    _objects.add(catchEntryMoves);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.catchEntryMoves.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final catchEntryMoves in _objects) {
      serializer.assignRef(catchEntryMoves);
      final encoded = _encode(serializer, catchEntryMoves);
      _encoded.add(encoded);
      serializer.writeUint(encoded.position);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final encoded in _encoded) {
      serializer.writeUint(encoded.position);
      for (final buf in encoded.getContents()) {
        serializer.out.writeUint8List(buf);
      }
    }
  }
}

final class CompressedStackMapsSerializationCluster
    extends SerializationCluster {
  final List<CompressedStackMaps> _objects = [];
  final List<SnapshotStreamWriter> _encoded = [];

  static const int bitsPerByte = 8;

  SnapshotStreamWriter _encode(
    SnapshotSerializer serializer,
    CompressedStackMaps compressedStackMaps,
  ) {
    final stream = SnapshotStreamWriter(initialSize: 16);
    var currentPcOffset = 0;
    for (final map in compressedStackMaps.stackMaps) {
      stream.writeSLEB128(map.pcOffset - currentPcOffset);
      currentPcOffset = map.pcOffset;
      stream.writeSLEB128(map.prefixBits);
      stream.writeSLEB128(map.suffixBits);
      final numBytes =
          (map.prefixBits + map.suffixBits + bitsPerByte - 1) ~/ bitsPerByte;
      stream.writeUint8List(map.bits.buffer.asUint8List(0, numBytes));
    }
    return stream;
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final compressedStackMaps = object as CompressedStackMaps;
    _objects.add(compressedStackMaps);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.compressedStackMaps.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final compressedStackMaps in _objects) {
      serializer.assignRef(compressedStackMaps);
      final encoded = _encode(serializer, compressedStackMaps);
      _encoded.add(encoded);
      serializer.writeUint(encoded.position);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final encoded in _encoded) {
      serializer.writeUint(encoded.position);
      for (final buf in encoded.getContents()) {
        serializer.out.writeUint8List(buf);
      }
    }
  }
}

enum CodeSourceMapOp {
  changePosition,
  advancePC,
  pushFunction,
  popFunction,
  nullCheck,
}

final class CodeSourceMapSerializationCluster extends SerializationCluster {
  final List<CodeSourceMap> _objects = [];
  final List<SnapshotStreamWriter> _encoded = [];

  static const int opBits = 3;
  static const int argMask = (1 << (32 - opBits)) - 1;
  static const int startPosition = -12; // kDartCodePrologue

  SnapshotStreamWriter _encode(
    SnapshotSerializer serializer,
    CodeSourceMap codeSourceMap,
  ) {
    final stream = SnapshotStreamWriter(initialSize: 16);
    var previousPcOffset = 0;
    var previousFileOffset = startPosition;
    for (final sp in codeSourceMap.sourcePositions) {
      // TODO: encode inline stacks
      final fileOffset = sp.sourcePosition.fileOffset;
      stream.writeInt(
        CodeSourceMapOp.changePosition.index |
            ((fileOffset - previousFileOffset) & argMask) << opBits,
      );
      previousFileOffset = fileOffset;
      final pcOffset = sp.pcOffset;
      stream.writeInt(
        CodeSourceMapOp.advancePC.index |
            ((pcOffset - previousPcOffset) & argMask) << opBits,
      );
      previousPcOffset = pcOffset;
    }
    return stream;
  }

  @override
  void trace(SnapshotSerializer serializer, Object object) {
    final codeSourceMap = object as CodeSourceMap;
    _objects.add(codeSourceMap);
  }

  @override
  void writePreLoad(SnapshotSerializer serializer) {
    serializer.writeUint(PredefinedClusters.codeSourceMap.index);
  }

  @override
  void writeAlloc(SnapshotSerializer serializer) {
    serializer.writeUint(_objects.length);
    for (final codeSourceMap in _objects) {
      serializer.assignRef(codeSourceMap);
      final encoded = _encode(serializer, codeSourceMap);
      _encoded.add(encoded);
      serializer.writeUint(encoded.position);
    }
  }

  @override
  void writeFill(SnapshotSerializer serializer) {
    for (final encoded in _encoded) {
      serializer.writeUint(encoded.position);
      for (final buf in encoded.getContents()) {
        serializer.out.writeUint8List(buf);
      }
    }
  }
}

/// Buffers snapshot writing.
class SnapshotStreamWriter {
  // Constants for variable-length encoding used by snapshots.
  static const int dataBitsPerByte = 7;
  static const int byteMask = (1 << dataBitsPerByte) - 1;
  static const int maxUnsignedDataPerByte = byteMask;
  static const int minDataPerByte = -(1 << (dataBitsPerByte - 1));
  static const int maxDataPerByte = (~minDataPerByte) & byteMask;
  static const int endByteMarker = 255 - maxDataPerByte;
  static const int endUnsignedByteMarker = 255 - maxUnsignedDataPerByte;

  // Prefix of the data stored in this writer.
  List<(Uint8List, int length)> _buffers = [];

  // Total length of data in [_buffers].
  int _buffersLength = 0;

  Uint8List _currentBuffer;
  int _currentLength = 0;

  SnapshotStreamWriter({int initialSize = 1024})
    : _currentBuffer = Uint8List(initialSize);

  List<Uint8List> getContents() {
    final list = <Uint8List>[];
    for (var (buf, len) in _buffers) {
      if (len != buf.length) {
        buf = Uint8List.view(buf.buffer, buf.offsetInBytes, len);
      }
      list.add(buf);
    }
    Uint8List buf = _currentBuffer;
    if (_currentLength != buf.length) {
      buf = Uint8List.view(buf.buffer, buf.offsetInBytes, _currentLength);
    }
    list.add(buf);
    return list;
  }

  int get position => _buffersLength + _currentLength;

  @pragma('vm:never-inline')
  void _grow(int minLength) {
    int nextBufferSize = _currentBuffer.length << 1;
    while (nextBufferSize < minLength) {
      nextBufferSize = nextBufferSize << 1;
    }
    _buffers.add((_currentBuffer, _currentLength));
    _buffersLength += _currentLength;
    _currentBuffer = Uint8List(nextBufferSize);
    _currentLength = 0;
  }

  @pragma('vm:prefer-inline')
  void _ensureCapacity(int length) {
    assert(length >= 0);
    if (length > _currentBuffer.length - _currentLength) {
      _grow(length);
    }
  }

  @pragma('vm:prefer-inline')
  void reserve(int length) {
    if (length != 0) {
      _ensureCapacity(length);
      _currentLength += length;
    }
  }

  @pragma('vm:prefer-inline')
  void align(int alignment) {
    final pos = this.position;
    int padding = roundUp(pos, alignment) - pos;
    reserve(padding);
  }

  @pragma('vm:prefer-inline')
  void writeByte(int value) {
    _ensureCapacity(1);
    _currentBuffer[_currentLength++] = value;
  }

  @pragma('vm:prefer-inline')
  void writeUint8List(List<int> src) {
    _ensureCapacity(src.length);
    _currentBuffer.setRange(_currentLength, _currentLength + src.length, src);
    _currentLength += src.length;
  }

  @pragma('vm:prefer-inline')
  void writeUtf16String(String string) {
    _ensureCapacity(string.length << 1);
    for (var i = 0; i < string.length; ++i) {
      int utf16codeUnit = string.codeUnitAt(i);
      _currentBuffer[_currentLength++] = utf16codeUnit & 0xff;
      _currentBuffer[_currentLength++] = utf16codeUnit >> 8;
    }
  }

  @pragma('vm:prefer-inline')
  void writeInt(int value) {
    while (value < minDataPerByte || value > maxDataPerByte) {
      writeByte(value & byteMask);
      value = value >> dataBitsPerByte;
    }
    writeByte(value + endByteMarker);
  }

  @pragma('vm:prefer-inline')
  void writeUint(int value) {
    assert(value >= 0);
    while (value > maxUnsignedDataPerByte) {
      writeByte(value & byteMask);
      value = value >>> dataBitsPerByte;
    }
    writeByte(value + endUnsignedByteMarker);
  }

  void writeRefId(int value) {
    assert((value >>> 28) == 0);
    _ensureCapacity(4);
    if ((value >> 21) != 0) {
      _currentBuffer[_currentLength++] = (value >> 21) & 127;
    }
    if ((value >> 14) != 0) {
      _currentBuffer[_currentLength++] = (value >> 14) & 127;
    }
    if ((value >> 7) != 0) {
      _currentBuffer[_currentLength++] = (value >> 7) & 127;
    }
    _currentBuffer[_currentLength++] = ((value >> 0) & 127) | 128;
  }

  @pragma('vm:prefer-inline')
  void writeSLEB128(int value) {
    var last = false;
    do {
      int part = value & 0x7f;
      value >>= 7;
      if ((value == 0 && (part & 0x40) == 0) ||
          (value == -1 && (part & 0x40) != 0)) {
        last = true;
      } else {
        part |= 0x80;
      }
      writeByte(part);
    } while (!last);
  }

  void writeDouble(double value) {
    writeInt(doubleToIntBits(value));
  }

  ByteData _bufferAt(int offset) {
    if (offset >= _buffersLength) {
      return _currentBuffer.buffer.asByteData(offset - _buffersLength);
    } else {
      for (var (buf, len) in _buffers) {
        if (offset < len) {
          return buf.buffer.asByteData(offset);
        }
        offset -= len;
      }
      throw 'Mismatch between _buffers and _buffersLength';
    }
  }

  /// Write 32-bit value at given offset.
  /// The space for the value should be reserved by a single [reserve].
  void writeInt32At(int offset, int value) {
    _bufferAt(offset).setInt32(0, value, Snapshot.endianness);
  }

  /// Write 64-bit value at given offset.
  /// The space for the value should be reserved by a single [reserve].
  void writeInt64At(int offset, int value) {
    _bufferAt(offset).setInt64(0, value, Snapshot.endianness);
  }
}
