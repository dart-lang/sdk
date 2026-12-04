// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:collection/collection.dart';

import '../ir/ir.dart' as ir;

/// The available field values that can be used in brand type StructTypes.
const List<ir.StorageType> _brandTypeFieldValues = [
  ir.NumType.i32,
  ir.NumType.i64,
  ir.NumType.f32,
  ir.NumType.f64,
  ir.NumType.v128,
  ir.PackedType.i8,
  ir.PackedType.i16,
  ir.RefType.i31(nullable: false),
  ir.RefType.i31(nullable: true),
  ir.RefType.struct(nullable: false),
  ir.RefType.struct(nullable: true),
  ir.RefType.array(nullable: false),
  ir.RefType.array(nullable: true),
  ir.RefType.extern(nullable: false),
  ir.RefType.extern(nullable: true),
  ir.RefType.any(nullable: false),
  ir.RefType.any(nullable: true),
  ir.RefType.func(nullable: false),
  ir.RefType.func(nullable: true),
  ir.RefType.none(nullable: false),
  ir.RefType.none(nullable: true),
  ir.RefType.noextern(nullable: false),
  ir.RefType.noextern(nullable: true),
  ir.RefType.nofunc(nullable: false),
  ir.RefType.nofunc(nullable: true),
];

/// Encodes [index] as a StructType that will not be a subtype of any other
/// index.
///
/// The produced brand type can be added to rec groups that would otherwise be
/// considered equal by the wasm type system. The brand types break the unwanted
/// equivalence relation between the groups.
ir.StructType _getBrandType(int index) {
  final brandName = 'brand$index';
  final List<ir.FieldType> fields = [];
  final numDigits = _brandTypeFieldValues.length;
  while (index > 0) {
    final useMutable = index & 1 == 1;
    final digitIndex = (index >> 1) % numDigits;
    fields.add(
      ir.FieldType(_brandTypeFieldValues[digitIndex], mutable: useMutable),
    );
    index = index ~/ (numDigits * 2);
  }
  return ir.StructType(name: brandName, fields: fields);
}

/// Creates minimally sized rec groups given the types added to the builder.
///
/// The set of [ir.DefType]s defined in the program create a graph. Edges in
/// this graph are either supertype relationships or usage within the structure
/// of the type (e.g. a field in a struct or an input in a function).
///
/// Given this graph each rec group is a strongly connected component in the
/// graph. That is, two types should be in the same rec group if they are part
/// of a cycle in the graph.
///
/// The strongly connected components then form a DAG which defines the order
/// of our rec groups. The root of the DAG is the top type and all other types
/// follow from there.
///
/// Two Dart classes may map to structurally equivalent [ir.StructType]s. To
/// disambiguate them we assign unique brand types to rec groups that are
/// structually equivalent.
class _RecGroupBuilder {
  late final _RecGroupGraph _recGroupGraph = _createAllRecursiveGroups();
  final List<ir.DefType> _allDefinedTypes = [];
  final Set<ir.StructType> _brandedStructs = {};

  _RecGroupBuilder();

  /// Get the out-edges for [type] in the wasm type graph.
  static Set<ir.DefType> _edgesforType(ir.DefType type) {
    final edges = <ir.DefType>{};
    for (final constituentType in type.constituentTypes) {
      if (constituentType is ir.RefType) {
        final heapType = constituentType.heapType;
        if (heapType is ir.DefType) {
          edges.add(heapType);
        }
      }
    }
    final superType = type.superType;
    if (superType != null) {
      edges.add(superType);
    }
    return edges;
  }

  /// Checks if two groups contain structurally equivalent struct types in the
  /// same order.
  ///
  /// Assumes both groups are the same size.
  static bool _areGroupsStructurallyEqual(
    List<ir.DefType> group1,
    List<ir.DefType> group2,
  ) {
    for (int i = 0; i < group1.length; i++) {
      final type1 = group1[i];
      final type2 = group2[i];
      if (type1.isFinal != type2.isFinal) return false;
      if (type1 is! ir.StructType) {
        if (type2 is ir.StructType) return false;
        if (!type1.isStructuralSubtypeOf(type2) ||
            !type2.isStructuralSubtypeOf(type1)) {
          return false;
        }
        continue;
      }
      if (type2 is! ir.StructType) return false;
      if (!type1.isStructurallyEqualTo(type2)) return false;
    }
    return true;
  }

  /// Assigns brand types to structurally equivalent rec groups.
  ///
  /// If a rec group is in an equivalence class with multiple groups, it will be
  /// assigned an index encoded as a brand type. The brand types allows the wasm
  /// type system to disambiguate members of otherwise equivalent rec groups.
  void _assignBrandTypes(List<List<ir.DefType>> groups) {
    // Collect rec groups joining over:
    // (1) group length
    // (2) length of first struct
    // (3) group structural equality
    final equivalenceGroups = <_RecursionGroupKey, List<List<ir.DefType>>>{};
    for (final group in groups) {
      final structIndex = group.indexWhere((g) => g is ir.StructType);
      // Skip groups with no struct types.
      if (structIndex == -1) continue;
      final structType = group[structIndex] as ir.StructType;
      final key = _RecursionGroupKey(
        group.length,
        structType.fields.length,
        group,
      );
      equivalenceGroups.putIfAbsent(key, () => []).add(group);
    }

    for (final equalGroups in equivalenceGroups.values) {
      // All the groups in `equalGroups` are structurally equivalent.
      final toBrand = <List<ir.DefType>>[];
      final noBrand = <List<ir.DefType>>[];

      for (final group in equalGroups) {
        final hasBrandedStruct = group.any(
          (t) => t is ir.StructType && _brandedStructs.contains(t),
        );
        (hasBrandedStruct ? toBrand : noBrand).add(group);
      }

      final int startIdx = noBrand.isNotEmpty ? 0 : 1;
      for (int i = startIdx; i < toBrand.length; i++) {
        final brandTypeIndex = i - startIdx;
        final brandType = _getBrandType(brandTypeIndex);
        toBrand[i].insert(0, brandType);
      }

      // Rename the types and fields of wasm structs that will not get branded
      // with a union name.
      if (noBrand.length > 1) {
        final groupCount = noBrand.length;
        final dotDotDotLimit = 10;
        final typesCount = noBrand.first.length;

        // Equivalent groups must have the same length.
        assert(noBrand.every((types) => types.length == typesCount));

        for (int typeIndex = 0; typeIndex < typesCount; ++typeIndex) {
          final structType = noBrand[0][typeIndex];
          if (structType is! ir.StructType) {
            continue;
          }

          // Build new struct names & field names by |-ing the ones from the
          // individual groups, adding trailing '|...' if it's more than
          // [dotDotDotLimit].
          final structNameBuilder = StringBuffer();
          final List<StringBuffer?> fieldNameBuilder = List.filled(
            structType.fields.length,
            null,
          );
          for (int group = 0; group < groupCount; ++group) {
            if (group == dotDotDotLimit) {
              structNameBuilder.write('|...');
              for (int field = 0; field < fieldNameBuilder.length; ++field) {
                if (fieldNameBuilder[field] case final StringBuffer buffer?) {
                  buffer.write('|...');
                }
              }
              break;
            }

            final structType = noBrand[group][typeIndex] as ir.StructType;
            if (structType.name case final String? name) {
              if (structNameBuilder.isNotEmpty) structNameBuilder.write('|');
              structNameBuilder.write(name);
            }
            structType.fieldNames.forEach((fieldIndex, name) {
              final buffer = fieldNameBuilder[fieldIndex] ??= StringBuffer();
              if (buffer.isNotEmpty) buffer.write('|');
              buffer.write(structType.name ?? '');
              buffer.write('.');
              buffer.write(name);
            });
          }
          final newStructName = structNameBuilder.toString();
          final List<String?> newFieldNames = fieldNameBuilder
              .map((buffer) => buffer?.toString())
              .toList();
          for (int group = 0; group < groupCount; ++group) {
            final structType = noBrand[group][typeIndex] as ir.StructType;
            structType.name = newStructName;
            for (int field = 0; field < structType.fields.length; ++field) {
              if (newFieldNames[field] case final String name?) {
                structType.fieldNames[field] = name;
              }
            }
          }
        }
      }
    }
  }

  /// Create minimal recursive groups.
  ///
  /// Some groups may contain only unused types. Those groups can be dropped by
  /// callers of this function.
  ///
  /// Adds brand types to groups where necessary so that similar struct types
  /// are not considered equivalent.
  _RecGroupGraph _createAllRecursiveGroups() {
    final typeGraph = Map<ir.DefType, Set<ir.DefType>>.identity();
    for (ir.DefType type in _allDefinedTypes) {
      typeGraph[type] = _edgesforType(type);
    }

    final components = stronglyConnectedComponents(typeGraph);
    final groups = <List<ir.DefType>>[];
    // Make sure to reverse the list since the components are returned with the
    // leaves first.
    for (final component in components.reversed) {
      final group = <ir.DefType>[];
      final added = <ir.DefType>{};
      void addToGroup(ir.DefType type) {
        if (!added.add(type)) return;
        if (component.contains(type.superType)) {
          // Supertypes must be added before their subtypes.
          addToGroup(type.superType!);
        }
        group.add(type);
      }

      for (final type in component) {
        addToGroup(type);
      }
      groups.add(group);
    }

    _assignBrandTypes(groups);

    final typeToGroupIndex = Map<ir.DefType, int>.identity();
    for (int i = 0; i < groups.length; i++) {
      for (final type in groups[i]) {
        typeToGroupIndex[type] = i;
      }
    }

    final groupEdges = List<List<int>>.generate(groups.length, (i) {
      final deps = <int>{};
      for (final type in groups[i]) {
        final edges = typeGraph[type];
        if (edges == null) continue;
        for (final target in edges) {
          final targetGroupIndex = typeToGroupIndex[target]!;
          if (targetGroupIndex != i) {
            deps.add(targetGroupIndex);
          }
        }
      }
      return deps.isEmpty ? const [] : deps.toList(growable: false);
    }, growable: false);

    return _RecGroupGraph(
      [for (final group in groups) ir.RecGroup(group)],
      typeToGroupIndex,
      groupEdges,
    );
  }

  void addDefinedType(ir.DefType type) {
    _allDefinedTypes.add(type);
  }

  /// Create a filtered list of rec groups in type hierarchy order.
  ///
  /// [directlyUsedTypes] should be the list of types used directly in the
  /// module (i.e. types referenced from code, function definitions, etc.).
  /// Indirectly used types are referenced transitively from directly used
  /// types (i.e. fields of structs, function inputs, etc.).
  ///
  /// The returned list includes all rec groups that contain a directly or
  /// indirectly used type.
  List<ir.RecGroup> createGroupsForModule(Set<ir.DefType> directlyUsedTypes) {
    final graph = _recGroupGraph;
    final groups = graph.groups;
    final typeToGroupIndex = graph.typeToGroupIndex;
    final groupEdges = graph.groupEdges;

    final visited = <int>{};
    final worklist = <int>[];

    void enqueueType(ir.DefType type) {
      final groupIndex = typeToGroupIndex[type];
      if (groupIndex != null) {
        if (visited.add(groupIndex)) {
          worklist.add(groupIndex);
        }
      } else {
        for (final edge in _edgesforType(type)) {
          enqueueType(edge);
        }
      }
    }

    for (final type in directlyUsedTypes) {
      enqueueType(type);
    }

    for (int i = 0; i < worklist.length; i++) {
      for (final depGroupIndex in groupEdges[worklist[i]]) {
        if (visited.add(depGroupIndex)) {
          worklist.add(depGroupIndex);
        }
      }
    }

    worklist.sort();
    return [for (final index in worklist) groups[index]];
  }
}

class _RecGroupGraph {
  final List<ir.RecGroup> groups;
  final Map<ir.DefType, int> typeToGroupIndex;
  final List<List<int>> groupEdges;

  _RecGroupGraph(this.groups, this.typeToGroupIndex, this.groupEdges);
}

class TypesBuilder {
  final Map<_FunctionTypeKey, ir.FunctionType> _functionTypeMap = {};
  final _RecGroupBuilder _recGroupBuilder = _RecGroupBuilder();

  TypesBuilder();

  /// Add a new function type to the module.
  ///
  /// All function types are canonicalized, such that identical types become
  /// the same type definition in the module, assuming nominal type identity
  /// of all inputs and outputs.
  ///
  /// Inputs and outputs can't be changed after the function type is created.
  /// This means that recursive function types (without any non-function types
  /// on the recursion path) are not supported.
  ir.FunctionType defineFunction(
    Iterable<ir.ValueType> inputs,
    Iterable<ir.ValueType> outputs, {
    ir.DefType? superType,
    bool isFinal = true,
  }) {
    final List<ir.ValueType> inputList = List.unmodifiable(inputs);
    final List<ir.ValueType> outputList = List.unmodifiable(outputs);
    final _FunctionTypeKey key = _FunctionTypeKey(
      inputList,
      outputList,
      superType,
      isFinal,
    );
    return _functionTypeMap.putIfAbsent(key, () {
      final type = ir.FunctionType(
        inputList,
        outputList,
        superType: superType,
        isFinal: isFinal,
      );
      _recGroupBuilder.addDefinedType(type);
      return type;
    });
  }

  /// Add a new struct type to the module.
  ///
  /// Fields can be added later, by adding to the [fields] list. This enables
  /// struct types to be recursive.
  ir.StructType defineStruct({
    String? name,
    Iterable<ir.FieldType>? fields,
    Map<int, String>? fieldNames,
    ir.DefType? superType,
    bool isFinal = true,
    required bool brand,
  }) {
    final type = ir.StructType(
      name: name,
      fields: fields,
      superType: superType,
      isFinal: isFinal,
    );
    if (fieldNames != null) {
      assert(
        fieldNames.keys.every(
          (index) => index >= 0 && index < type.fields.length,
        ),
      );
      type.fieldNames.addAll(fieldNames);
    }
    _recGroupBuilder.addDefinedType(type);
    if (brand) {
      _recGroupBuilder._brandedStructs.add(type);
    }
    return type;
  }

  /// Add a new array type to the module.
  ///
  /// The element type can be specified later. This enables array types to be
  /// recursive.
  ir.ArrayType defineArray({
    String? name,
    ir.FieldType? elementType,
    ir.DefType? superType,
    bool isFinal = true,
  }) {
    final type = ir.ArrayType(
      name: name,
      elementType: elementType,
      superType: superType,
      isFinal: isFinal,
    );
    _recGroupBuilder.addDefinedType(type);
    return type;
  }

  ir.Types build(
    ir.Functions functions,
    ir.Tables tables,
    ir.Globals globals,
    ir.Tags tags,
    ir.Elements elements,
  ) {
    final usedTypes = Set<ir.DefType>.identity();
    tables.collectUsedTypes(usedTypes);
    functions.collectUsedTypes(usedTypes);
    globals.collectUsedTypes(usedTypes);
    tags.collectUsedTypes(usedTypes);
    elements.collectUsedTypes(usedTypes);
    final groups = _recGroupBuilder.createGroupsForModule(usedTypes);
    return ir.Types(groups);
  }
}

class _FunctionTypeKey {
  final List<ir.ValueType> inputs;
  final List<ir.ValueType> outputs;
  final ir.DefType? superType;
  final bool isFinal;

  _FunctionTypeKey(this.inputs, this.outputs, this.superType, this.isFinal);

  @override
  bool operator ==(Object other) {
    if (other is! _FunctionTypeKey) return false;
    if (isFinal != other.isFinal) return false;
    if (!identical(superType, other.superType)) return false;
    if (inputs.length != other.inputs.length) return false;
    if (outputs.length != other.outputs.length) return false;
    for (int i = 0; i < inputs.length; i++) {
      if (inputs[i] != other.inputs[i]) return false;
    }
    for (int i = 0; i < outputs.length; i++) {
      if (outputs[i] != other.outputs[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode {
    int inputHash = 13;
    for (var input in inputs) {
      inputHash = inputHash * 17 + input.hashCode;
    }
    int outputHash = 23;
    for (var output in outputs) {
      outputHash = outputHash * 29 + output.hashCode;
    }
    return Object.hash(inputHash, outputHash, superType, isFinal);
  }
}

class _RecursionGroupKey {
  final int groupLength;
  final int lengthOfFirstStruct;
  final List<ir.DefType> types;
  @override
  final int hashCode;

  _RecursionGroupKey(this.groupLength, this.lengthOfFirstStruct, this.types)
    : hashCode = _computeHashCode(groupLength, lengthOfFirstStruct, types);

  static int _computeHashCode(
    int groupLength,
    int lengthOfFirstStruct,
    List<ir.DefType> types,
  ) {
    int hash = Object.hash(groupLength, lengthOfFirstStruct);
    for (final type in types) {
      hash = Object.hash(hash, type.isFinal);
      if (type is! ir.StructType) continue;
      hash = Object.hash(hash, type.fields.length);
      for (final field in type.fields) {
        hash = Object.hash(hash, field.mutable, field.type);
      }
    }
    return hash;
  }

  @override
  bool operator ==(Object other) {
    if (other is! _RecursionGroupKey) return false;
    if (groupLength != other.groupLength) return false;
    if (lengthOfFirstStruct != other.lengthOfFirstStruct) return false;
    return _RecGroupBuilder._areGroupsStructurallyEqual(types, other.types);
  }
}
