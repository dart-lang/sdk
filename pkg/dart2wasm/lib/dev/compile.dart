// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data';

import 'package:cfg/front_end/ast_to_ir.dart';
import 'package:cfg/front_end/computed_scopes.dart';
import 'package:cfg/front_end/recognized_methods.dart';
import 'package:cfg/ir/flow_graph.dart';
import 'package:cfg/ir/functions.dart';
import 'package:cfg/ir/global_context.dart';
import 'package:cfg/ir/ssa_computation.dart';
import 'package:cfg/ir/types.dart';
import 'package:cfg/passes/pass.dart';
import 'package:front_end/src/api_unstable/vm.dart'
    show CompilerOptions, kernelForProgram;
import 'package:kernel/ast.dart' as ast;
import 'package:kernel/library_index.dart';
import 'package:kernel/type_environment.dart';
import 'package:wasm_builder/wasm_builder.dart' as w;

import '../cfg/passes/lower_irreducible_control_flow.dart';
import '../target.dart';
import '../util.dart';
import 'cfg/to_wasm.dart';
import 'forwarders.dart';
import 'names.dart';
import 'runtime.dart';

const w.ValueType _jsString = w.RefType.extern(nullable: false);

/// Maps a boxed Wasm type to its boxed class's label.
// TODO(dart2wasm): Remove once dart:core is compiled.
final Map<w.ValueType, String> _boxLabels = {
  w.NumType.i64: 'dart:_boxed_int::BoxedInt',
  w.NumType.f64: 'dart:_boxed_double::BoxedDouble',
  w.NumType.i32: 'dart:_boxed_bool::BoxedBool',
  _jsString: 'dart:_string::JSStringImpl',
};

/// Compiles a Dart file and its imported libraries into Wasm dev modules.
///
/// The first returned module is the main module (exporting `main`), followed by
/// modules for the other imported libraries.
///
/// It assumes that either
/// * [platformPath] is provided and is the path to the
///   `dart2wasm_dev_platform.dill` file or
/// * [librariesSpecPath] is provided and points to a valid `libraries.json`
///   file allowing the compiler to compile the `dart:*` libraries from source
Future<List<Uint8List>> compile(
  Uri mainUri, {
  Uri? platformPath,
  Uri? librariesSpecPath,
}) async {
  final compilerOptions = CompilerOptions()
    ..target = WasmDevTarget()
    ..sdkRoot = Uri.file('.')
    ..librariesSpecificationUri = librariesSpecPath
    ..sdkSummary = platformPath
    ..compileSdk = platformPath == null
    ..environmentDefines = const {};
  final compilerResult = (await kernelForProgram(mainUri, compilerOptions))!;
  final component = compilerResult.component!;
  final mainMethod = component.mainMethod!;

  return GlobalContext.withContext(
    GlobalContext(
      typeEnvironment: TypeEnvironment(
        compilerResult.coreTypes!,
        compilerResult.classHierarchy!,
      ),
      coreLibraries: LibraryIndex.all(component),
    ),
    () {
      int nextModuleId = 0;
      Uint8List compileLibrary(
        ast.Library library, {
        ast.Procedure? mainMethod,
      }) {
        final moduleName = moduleNameFromId(nextModuleId++);
        final module = w.ModuleBuilder(moduleName, null);
        final runtime = DevRuntime(module);
        final compiler = ModuleCompiler(module, runtime);
        compiler.compileLibrary(library, mainMethod: mainMethod);

        final serializer = w.Serializer();
        module.build().serialize(serializer);
        return serializer.data;
      }

      final mainLibrary = mainMethod.enclosingLibrary;
      return [
        compileLibrary(mainLibrary, mainMethod: mainMethod),
        for (final library in component.libraries)
          if (!library.importUri.isScheme('dart') && library != mainLibrary)
            compileLibrary(library),
      ];
    },
  );
}

/// Emits a Wasm dev module's code into [module].
class ModuleCompiler {
  final w.ModuleBuilder module;
  final DevRuntime runtime;
  final FunctionRegistry functionRegistry = FunctionRegistry();
  final RecognizedMethods recognizedMethods = CommonRecognizedMethods(
    requireMethods: false,
  );

  // TODO(dart2wasm): Add support for class fields.
  late final w.StructType objectStruct = module.types.defineStruct(
    name: 'Object',
    fields: [w.FieldType(w.NumType.i32, mutable: false)],
    isFinal: false,
    brand: false,
  );

  /// The Wasm type of parameters and return types.
  late final w.RefType topType = w.RefType.def(objectStruct, nullable: true);

  /// The Wasm type of `this` in instance members and constructors.
  late final w.RefType receiverType = w.RefType.def(
    objectStruct,
    nullable: false,
  );

  static const int sentinelClassId = -1;

  /// A placeholder for omitted optional parameters.
  ///
  /// Replaced on startup with the runtime's shared defaultValueSentinel.
  // TODO(dart2wasm): Replace with a shared object once dart:core is compiled.
  late final w.Global defaultValueSentinel = () {
    final type = w.RefType.def(objectStruct, nullable: false);
    final globalBuilder = module.globals.define(
      w.GlobalType(type, mutable: true),
      'defaultValueSentinel',
    );
    globalBuilder.initializer
      ..i32_const(sentinelClassId)
      ..struct_new(objectStruct)
      ..end();
    final global = globalBuilder.build();
    _start
      ..global_get(global)
      ..call(runtime.defaultValueSentinel)
      ..ref_cast(type)
      ..global_set(global);
    return global;
  }();

  /// Maps a boxed Wasm type to its box struct.
  final Map<w.ValueType, w.StructType> _boxStructs = {};

  /// Maps a static's label to the global holding its ID.
  final Map<String, w.Global> _staticIds = {};

  /// Maps a class's label to the global holding its ID.
  final Map<String, w.Global> _classIds = {};

  /// Maps an instance member name to the global holding its ID.
  final Map<String, w.Global> _instanceMemberIds = {};

  /// Maps a shape's label to the global holding its ID.
  final Map<String, w.Global> _shapeIds = {};

  /// Maps an instance member's label to the global holding its static ID.
  final Map<String, w.Global> _instanceMemberStaticIds = {};

  late final Forwarders _forwarders = Forwarders(
    GlobalContext.instance.typeEnvironment.hierarchy,
  );

  ModuleCompiler(this.module, this.runtime);

  w.InstructionsBuilder get _start => module.startFunction.body;

  void compileLibrary(ast.Library library, {ast.Procedure? mainMethod}) {
    for (final procedure in library.procedures) {
      _compileProcedure(procedure, isMain: procedure == mainMethod);
    }
    for (final cls in library.classes) {
      defineClassSupers(cls);
      for (final constructor in cls.constructors) {
        _compileConstructor(constructor);
      }
      startInstanceMemberDefinitions(cls);
      for (final procedure in cls.procedures) {
        if (procedure.isAbstract) continue; // Not needed at runtime.
        _compileProcedure(procedure, isMain: false);
      }
      for (final forwarder in _forwarders.forwardersOf(cls)) {
        _compileForwarder(forwarder);
      }
      endInstanceMemberDefinitions(cls);
    }
  }

  void _compileProcedure(ast.Procedure procedure, {required bool isMain}) {
    final cFunction = functionRegistry.getFunction(
      procedure,
      isGetter: procedure.isGetter,
      isSetter: procedure.isSetter,
    );
    final function = _compileFunction(cFunction);
    if (procedure.isInstanceMember) {
      defineInstanceMember(
        procedure.enclosingClass!,
        instanceMemberName(cFunction),
        shapeLabel(procedure.function),
        function,
      );
    } else {
      if (isMain) _exportMain(function);
      defineStatic(memberLabel(cFunction), function);
    }
  }

  // TODO(dart2wasm): Remove once dart:core is compiled.
  void _exportMain(w.BaseFunction main) {
    if (main.type.inputs.isNotEmpty) {
      throw UnimplementedError('Unsupported parameters in main');
    }
    module.exports.export('main', main);
  }

  /// Compiles [constructor] as a static that takes the new object.
  void _compileConstructor(ast.Constructor constructor) {
    final cFunction = functionRegistry.getFunction(constructor);
    defineStatic(memberLabel(cFunction), _compileFunction(cFunction));
  }

  /// Compiles [forwarder], filling omitted parameters with
  /// [defaultValueSentinel].
  void _compileForwarder(Forwarder forwarder) {
    final Forwarder(:cls, :callerShape, :target) = forwarder;
    final targetFunction = functionRegistry.getFunction(target);
    final targetType = functionTypeFor(targetFunction);
    final name = instanceMemberName(targetFunction);
    final function = _buildWasmFunction(
      forwarder.functionName,
      _functionType(callerShape.parameterCount, hasReceiver: true),
      (b) {
        // TODO(dart2wasm): Forward type arguments.
        final arguments = ArgumentsShape(
          0,
          1 + callerShape.positional,
          callerShape.named,
        );
        pushArguments(b, targetFunction, targetType, arguments, b.locals);
        callInstanceMemberStatic(b, targetFunction, targetType);
        b.end();
      },
    );
    defineForwarder(cls, name, callerShape.label, function);
  }

  /// Compiles [cFunction] to a Wasm function.
  w.BaseFunction _compileFunction(CFunction cFunction) {
    final graph = _buildCfg(cFunction);
    return _buildWasmFunction(
      memberLabel(cFunction),
      functionTypeFor(cFunction),
      (b) => DevCfgToWasm(this, graph, b).generate(),
    );
  }

  /// Builds [cFunction]'s CFG representation.
  FlowGraph _buildCfg(CFunction cFunction) {
    final graph = AstToIr(
      cFunction,
      functionRegistry,
      recognizedMethods,
      onLocalFunction: (_) {},
      enableAsserts: false,
      typeParametersStyle: .separateFunctionAndClassTypeParameters,
      scopes: ComputedScopes(cFunction.member, enableAsserts: false),
    ).buildFlowGraph();
    Pipeline([SSAComputation(), LowerIrreducibleControlFlow()]).run(graph);
    return graph;
  }

  /// Returns the Wasm type of values of [type].
  w.ValueType translateType(CType type) => switch (type) {
    IntType() => w.NumType.i64,
    DoubleType() => w.NumType.f64,
    BoolType() => w.NumType.i32,
    // TODO(dart2wasm): Lower String to a Dart object (Wasm struct).
    StringType() => _jsString,
    NullType() || NeverType() => const w.RefType.none(nullable: true),
    TopType() || ObjectType() || StaticType(dartType: ast.InterfaceType()) =>
      w.RefType.def(objectStruct, nullable: type.isNullable),
    _ => throw UnimplementedError('Unsupported type: $type'),
  };

  /// Returns [cFunction]'s Wasm type.
  w.FunctionType functionTypeFor(CFunction cFunction) {
    final functionNode = cFunction.functionNode!;
    // TODO(dart2wasm): Support type parameters.
    if (functionNode.typeParameters.isNotEmpty) {
      throw UnimplementedError(
        'Unsupported type parameters in ${cFunction.member}',
      );
    }
    final parameterCount =
        functionNode.positionalParameters.length +
        functionNode.namedParameters.length;
    return _functionType(
      parameterCount,
      hasReceiver: cFunction.hasReceiverParameter,
    );
  }

  /// Returns the Wasm type for a function with [parameterCount] parameters,
  /// including the receiver if it has one.
  w.FunctionType _functionType(
    int parameterCount, {
    required bool hasReceiver,
  }) => module.types.defineFunction(
    [
      if (hasReceiver) receiverType,
      for (var i = 0; i < parameterCount; i++) topType,
    ],
    [topType],
  );

  /// Returns the Wasm parameter index of [cFunction]'s [index]th parameter.
  ///
  /// Wasm functions take named parameters sorted by name, but CFG IR indexes
  /// them in declaration order.
  int wasmParameterIndex(CFunction cFunction, int index) {
    final functionNode = cFunction.functionNode!;
    final namedStart =
        (cFunction.hasReceiverParameter ? 1 : 0) +
        functionNode.positionalParameters.length;
    if (index < namedStart) return index;
    final name = functionNode.namedParameters[index - namedStart].parameterName;
    return namedStart + sortedNamedParameterNames(functionNode).indexOf(name);
  }

  /// Pushes [arguments], ordered by [shape], as [target]'s parameters with
  /// [signature].
  ///
  /// Pushes the receiver (if any), positional parameters (in order), then named
  /// parameters (sorted). Parameters without an argument get
  /// [defaultValueSentinel].
  void pushArguments(
    w.InstructionsBuilder b,
    CFunction target,
    w.FunctionType signature,
    ArgumentsShape shape,
    List<w.Local> arguments,
  ) {
    final functionNode = target.functionNode!;
    final positionalEnd =
        (target.hasReceiverParameter ? 1 : 0) +
        functionNode.positionalParameters.length;
    final sortedNames = sortedNamedParameterNames(functionNode);
    assert(signature.inputs.length == positionalEnd + sortedNames.length);
    // Push the receiver (if any) and positionals.
    for (var index = 0; index < positionalEnd; index++) {
      if (index < shape.positional) {
        _pushLocal(b, arguments[index], signature.inputs[index]);
      } else {
        b.global_get(defaultValueSentinel);
      }
    }
    // Push named parameters.
    final namedIndices = {
      for (var i = 0; i < shape.named.length; i++)
        shape.named[i]: shape.positional + i,
    };
    for (var i = 0; i < sortedNames.length; i++) {
      final index = namedIndices[sortedNames[i]];
      if (index == null) {
        b.global_get(defaultValueSentinel);
      } else {
        _pushLocal(b, arguments[index], signature.inputs[positionalEnd + i]);
      }
    }
  }

  /// Pushes [local] as [type].
  void _pushLocal(w.InstructionsBuilder b, w.Local local, w.ValueType type) {
    b.local_get(local);
    convertType(b, local.type, type);
  }

  /// Converts the value on the stack from [from] to [to].
  ///
  /// ints, doubles, bools, and strings are boxed/unboxed if needed.
  void convertType(w.InstructionsBuilder b, w.ValueType from, w.ValueType to) {
    if (from.isSubtypeOf(to)) return;
    final nonNullFrom = from.withNullability(false);
    final nonNullTo = to.withNullability(false);
    final fromIsUnboxed = _boxLabels.containsKey(nonNullFrom);
    final toIsUnboxed = _boxLabels.containsKey(nonNullTo);
    final onlyNullabilityDiffers = !to.nullable && nonNullFrom.isSubtypeOf(to);
    switch ((fromIsUnboxed, toIsUnboxed)) {
      case (true, true):
        if (!onlyNullabilityDiffers) {
          throw UnimplementedError(
            'Unsupported type conversion from $from to $to',
          );
        }
        b.ref_as_non_null();
      case (true, false):
        if (from.nullable) b.ref_as_non_null();
        _box(b, nonNullFrom);
      case (false, true):
        _unbox(b, nonNullTo);
      case (false, false):
        if (onlyNullabilityDiffers) {
          b.ref_as_non_null();
        } else {
          b.ref_cast(to as w.RefType);
        }
    }
  }

  /// Defines static [label] as [function] in the runtime.
  void defineStatic(String label, w.BaseFunction function) {
    _start.global_get(_staticId(label));
    _start.ref_func(function);
    _start.call(runtime.defineStatic);
  }

  /// Emits a call to static [label] with [type].
  ///
  /// Expects the arguments on the stack.
  void callStatic(w.InstructionsBuilder b, String label, w.FunctionType type) {
    b.global_get(_staticId(label));
    b.call_indirect(type, runtime.staticFunctionsTable);
  }

  /// Defines [cls]'s superclass.
  void defineClassSupers(ast.Class cls) {
    final classId = _classId(classLabel(cls));
    final superclassId = _classId(classLabel(cls.superclass!));
    _start.global_get(classId);
    _start.global_get(superclassId);
    _start.call(runtime.defineClassSupers);
  }

  /// Starts defining [cls]'s instance members.
  void startInstanceMemberDefinitions(ast.Class cls) {
    _start.global_get(_classId(classLabel(cls)));
    _start.call(runtime.startInstanceMemberDefinitions);
  }

  /// Ends defining [cls]'s instance members.
  void endInstanceMemberDefinitions(ast.Class cls) {
    _start.global_get(_classId(classLabel(cls)));
    _start.call(runtime.endInstanceMemberDefinitions);
  }

  /// Defines [function] as [cls]'s instance member [name] with [shape], and as
  /// a static, in the runtime.
  void defineInstanceMember(
    ast.Class cls,
    String name,
    String shape,
    w.BaseFunction function,
  ) {
    _pushInstanceMemberIds(cls, name, shape);
    _start.ref_func(function);
    _start.call(runtime.defineInstanceMember);
    // Keep the returned static ID for [callInstanceMemberStatic].
    final label = instanceMemberLabel(cls, name, shape);
    final staticId = _instanceMemberStaticIds[label] ??= _defineIdGlobal(label);
    _start.global_set(staticId);
  }

  /// Defines [function] as [cls]'s forwarder for calls to instance member
  /// [name] with [shape] in the runtime.
  void defineForwarder(
    ast.Class cls,
    String name,
    String shape,
    w.BaseFunction function,
  ) {
    _pushInstanceMemberIds(cls, name, shape);
    _start.ref_func(function);
    _start.call(runtime.defineForwarder);
  }

  /// Pushes the IDs of [cls], instance member [name], and [shape].
  void _pushInstanceMemberIds(ast.Class cls, String name, String shape) {
    _start.global_get(_classId(classLabel(cls)));
    _start.global_get(_instanceMemberId(name));
    _start.global_get(_shapeId(shape));
  }

  /// Emits a call to instance member [target] with [type] as a static.
  ///
  /// Expects the arguments on the stack (including the receiver).
  void callInstanceMemberStatic(
    w.InstructionsBuilder b,
    CFunction target,
    w.FunctionType type,
  ) {
    final staticId = _instanceMemberStaticId(
      target.member.enclosingClass!,
      instanceMemberName(target),
      shapeLabel(target.functionNode!),
    );
    b.global_get(staticId);
    b.call_indirect(type, runtime.staticFunctionsTable);
  }

  /// Pushes a new instance of [cls].
  void allocateObject(w.InstructionsBuilder b, ast.Class cls) {
    b.global_get(_classId(classLabel(cls)));
    b.struct_new(objectStruct);
  }

  /// Emits a call to [receiver.name] with [shape] and [type].
  ///
  /// Expects the arguments on the stack (including [receiver]).
  void callInstance(
    w.InstructionsBuilder b,
    w.Local receiver,
    String name,
    String shape,
    w.FunctionType type,
  ) {
    b.local_get(receiver);
    b.struct_get(objectStruct, 0);
    b.global_get(_instanceMemberId(name));
    b.global_get(_shapeId(shape));
    b.call(runtime.findTarget);
    b.ref_cast(w.RefType.def(type, nullable: false));
    b.call_ref(type);
  }

  /// Builds Wasm function [name] with [type] and body [emitBody].
  w.BaseFunction _buildWasmFunction(
    String name,
    w.FunctionType type,
    void Function(w.InstructionsBuilder b) emitBody,
  ) {
    final functionBuilder = module.functions.define(type, name);
    emitBody(functionBuilder.body);
    final function = functionBuilder.build();
    // Declare [function] so `ref.func` can reference it.
    module.elements.declarativeSegmentBuilder.declare(function);
    return function;
  }

  /// Boxes the [type] value on the stack.
  void _box(w.InstructionsBuilder b, w.ValueType type) {
    final value = b.addLocal(type);
    b.local_set(value);
    b.global_get(_classId(_boxLabels[type]!));
    b.local_get(value);
    b.struct_new(_boxStructFor(type));
  }

  /// Unboxes the [type] value from the box on the stack.
  void _unbox(w.InstructionsBuilder b, w.ValueType type) {
    final struct = _boxStructFor(type);
    b.ref_cast(w.RefType.def(struct, nullable: false));
    b.struct_get(struct, 1);
  }

  /// Returns [type]'s box struct.
  w.StructType _boxStructFor(w.ValueType type) =>
      _boxStructs[type] ??= module.types.defineStruct(
        name: _boxLabels[type]!.split('::').last,
        fields: [objectStruct.fields.single, w.FieldType(type, mutable: false)],
        superType: objectStruct,
        brand: false,
      );

  /// Returns the global holding static [label]'s ID.
  w.Global _staticId(String label) => _id(_staticIds, label, runtime.staticId);

  /// Returns the global holding class [label]'s ID.
  w.Global _classId(String label) => _id(_classIds, label, runtime.classId);

  /// Returns the global holding instance member [name]'s ID.
  w.Global _instanceMemberId(String name) =>
      _id(_instanceMemberIds, name, runtime.instanceMemberId);

  /// Returns the global holding shape [label]'s ID.
  w.Global _shapeId(String label) => _id(_shapeIds, label, runtime.shapeId);

  /// Returns the global holding the static ID of [cls]'s instance member
  /// [name] with [shape].
  ///
  /// Asks the runtime for the ID on first access.
  w.Global _instanceMemberStaticId(ast.Class cls, String name, String shape) {
    final label = instanceMemberLabel(cls, name, shape);
    return _instanceMemberStaticIds.putIfAbsent(label, () {
      final global = _defineIdGlobal(label);
      _pushInstanceMemberIds(cls, name, shape);
      _start.call(runtime.instanceMemberStaticId);
      _start.global_set(global);
      return global;
    });
  }

  /// Returns the global in [ids[label]].
  ///
  /// Initializes the ID with [idFunction] on first access.
  w.Global _id(
    Map<String, w.Global> ids,
    String label,
    w.BaseFunction idFunction,
  ) => ids.putIfAbsent(label, () {
    final global = _defineIdGlobal(label);
    pushString(_start, label);
    _start.call(idFunction);
    _start.global_set(global);
    return global;
  });

  /// Defines a global to hold [label]'s ID, which the start function sets.
  w.Global _defineIdGlobal(String label) {
    final globalBuilder = module.globals.define(
      w.GlobalType(w.NumType.i32, mutable: true),
      label,
    );
    // 0 is a placeholder until the start function sets the ID.
    globalBuilder.initializer
      ..i32_const(0)
      ..end();
    return globalBuilder.build();
  }
}

/// Pushes [value] as a JS string.
// TODO: Canonicalize strings.
w.ValueType pushString(w.InstructionsBuilder b, String value) {
  b.global_get(
    b.moduleBuilder.globals.import(
      '',
      value,
      w.GlobalType(_jsString, mutable: false),
    ),
  );
  return _jsString;
}
