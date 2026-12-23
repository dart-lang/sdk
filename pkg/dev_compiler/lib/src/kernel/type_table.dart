// Copyright (c) 2015, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:collection';

import 'package:kernel/kernel.dart';

import '../compiler/js_names.dart' as js_ast;
import '../compiler/module_containers.dart'
    show ModuleItemContainer, ModuleItemData;
import '../js_ast/js_ast.dart' as js_ast;
import '../js_ast/js_ast.dart' show js;
import 'kernel_helpers.dart';

/// Returns all non-locally defined type parameters referred to by [t].
Set</* TypeParameter | StructuralParameter */ Object> freeTypeParameters(
  DartType t,
) {
  var result = </* TypeParameter | StructuralParameter */ Object>{};
  void find(DartType t) {
    switch (t) {
      case TypeParameterType():
        result.add(t.parameter);
      case StructuralParameterType():
        result.add(t.parameter);
      case InterfaceType():
        t.typeArguments.forEach(find);
      case FutureOrType():
        find(t.typeArgument);
      case TypedefType():
        t.typeArguments.forEach(find);
      case FunctionType():
        find(t.returnType);
        t.positionalParameters.forEach(find);
        t.namedParameters.forEach((n) => find(n.type));
        t.typeParameters.forEach((p) => find(p.bound));
        t.typeParameters.forEach(result.remove);
      case RecordType():
        t.positional.forEach((p) => find(p));
        t.named.forEach((n) => find(n.type));
      case ExtensionType():
        find(t.extensionTypeErasure);
      // ignore: unreachable_switch_case
      case ExperimentalType():
        throwUnsupportedExperimentalType(t);
      case AuxiliaryType():
        throwUnsupportedAuxiliaryType(t);
      case InvalidType():
        throwUnsupportedInvalidType(t);
      case DynamicType():
      case VoidType():
      case NeverType():
      case NullType():
      case IntersectionType():
      // Nothing to do, intentionally left empty.
      // Cases should be exhaustive, do not change to `default:`.
    }
  }

  find(t);
  return result;
}

/// A name for a type made of JS identifier safe characters.
///
/// 'N' is appended to a type name to represent a nullable flavor of a type.
String _typeString(DartType type, {bool flat = false}) {
  var nullability = type.declaredNullability == Nullability.nullable ? 'N' : '';
  switch (type) {
    case InterfaceType():
      var name = '${type.classNode.name}$nullability';
      var typeArgs = type.typeArguments;
      if (typeArgs.isEmpty) return name;
      if (typeArgs.every((p) => p == const DynamicType())) return name;
      return "${name}Of${typeArgs.map(_typeString).join("\$")}";
    case FutureOrType():
      var name = 'FutureOr$nullability';
      if (type.typeArgument == const DynamicType()) return name;
      return '${name}Of${_typeString(type.typeArgument)}';
    case TypedefType():
      var name = '${type.typedefNode.name}$nullability';
      var typeArgs = type.typeArguments;
      if (typeArgs.isEmpty) return name;
      if (typeArgs.every((p) => p == const DynamicType())) return name;
      return "${name}Of${typeArgs.map(_typeString).join("\$")}";
    case FunctionType():
      if (flat) return 'Fn';
      var rType = _typeString(type.returnType, flat: true);
      var params = type.positionalParameters
          .take(3)
          .map((p) => _typeString(p, flat: true));
      var paramList = params.join('And');
      var count = type.positionalParameters.length;
      if (count > 3 || type.namedParameters.isNotEmpty) {
        paramList = '${paramList}__';
      } else if (count == 0) {
        paramList = 'Void';
      }
      return '${paramList}To$nullability$rType';
    case TypeParameterType():
      return '${type.parameter.name}$nullability';
    case StructuralParameterType():
      return '${type.parameter.name}$nullability';
    case IntersectionType():
      return '${type.left.parameter.name}$nullability';
    case DynamicType():
      return 'dynamic';
    case VoidType():
      return 'void';
    case NeverType():
      return 'Never$nullability';
    case NullType():
      return 'Null';
    case RecordType():
      if (flat) return 'Rec';
      var positional = type.positional
          .take(3)
          .map((p) => _typeString(p, flat: true));
      var elements = positional.join('And');
      if (type.positional.length > 3 || type.named.isNotEmpty) {
        elements = '${elements}__';
      }
      return 'Rec${nullability}Of$elements';
    case ExtensionType():
      return _typeString(type.extensionTypeErasure);
    // ignore: unreachable_switch_case
    case ExperimentalType():
      throwUnsupportedExperimentalType(type);
    case AuxiliaryType():
      throwUnsupportedAuxiliaryType(type);
    case InvalidType():
      throwUnsupportedInvalidType(type);
  }
}

class TypeTable {
  /// Mapping from type parameters to the type recipes which must have their
  /// cache/generator variables discharged at the binding site for the
  /// type variable since the type definition depends on the type
  /// parameter.
  final _scopeDependencies =
      </* TypeParameter | StructuralParameter */ Object, List<String>>{};

  /// Contains type recipes with any free type parameters and maps them to a
  /// unique JS identifier.
  ///
  /// Used to reference types hoisted to the top of a generic class or generic
  /// function (as opposed to the top of the entire module).
  final _unboundTypeIds = HashMap<String, js_ast.Identifier>();

  /// Holds JS type generators keyed by their RTI recipe.
  late final ModuleItemContainer<String> typeContainer;

  /// Maps RTI recipes to the first normalized type recorded for each, used for
  /// readable JS property names.
  final _typesByRecipe = <String, DartType>{};

  final js_ast.Expression Function(String, [List<Object>]) _runtimeCall;

  TypeTable(String name, this._runtimeCall) {
    typeContainer = ModuleItemContainer<String>.asObject(
      name,
      keyToString: (String recipe) =>
          escapeIdentifier(_typeString(_typesByRecipe[recipe]!)),
    );
  }

  /// Returns true if [recipe] is already recorded in the table.
  bool _isNamed(String recipe) =>
      typeContainer.contains(recipe) || _unboundTypeIds.containsKey(recipe);

  /// Emit the initializer statements for the type container, which contains
  /// all named types with fully bound type parameters.
  List<js_ast.Statement> dischargeBoundTypes() {
    js_ast.Expression emitValue(String recipe, ModuleItemData data) {
      var access = js.call('#.#', [data.id, data.jsKey]);
      return js.call('() => ((# = #)())', [
        access,
        _runtimeCall('constFn(#)', [data.jsValue]),
      ]);
    }

    var boundTypes = typeContainer.emit(emitValue: emitValue);
    // Bound types should only be emitted once (even across multiple evals).
    for (var recipe in typeContainer.keys) {
      typeContainer.setNoEmit(recipe);
    }
    return boundTypes;
  }

  js_ast.Statement _dischargeFreeType(String recipe) {
    typeContainer.setNoEmit(recipe);
    var init = typeContainer[recipe]!;
    var id = _unboundTypeIds[recipe]!;
    // TODO(vsm): Change back to `let`.
    // See https://github.com/dart-lang/sdk/issues/40380.
    return js.statement('var # = () => ((# = #)());', [
      id,
      id,
      _runtimeCall('constFn(#)', [init]),
    ]);
  }

  /// Emit a list of statements declaring the cache variables and generator
  /// definitions tracked by the table so far.
  ///
  /// If [formals] is present, only emit the definitions which depend on the
  /// formals.
  List<js_ast.Statement> dischargeFreeTypes([
    Iterable</* TypeParameter | StructuralTypeParameter */ Object>? formals,
  ]) {
    assert(
      formals == null ||
          formals.every(
            (parameter) =>
                parameter is TypeParameter || parameter is StructuralParameter,
          ),
    );
    var decls = <js_ast.Statement>[];
    var types = formals == null
        ? typeContainer.keys.where(
            (r) => freeTypeParameters(_typesByRecipe[r]!).isNotEmpty,
          )
        : formals.expand((p) => _scopeDependencies[p] ?? <String>[]).toSet();

    for (var t in types) {
      var stmt = _dischargeFreeType(t);
      decls.add(stmt);
    }
    return decls;
  }

  /// Emit a JS expression that evaluates to the generator for [recipe].
  ///
  /// If [recipe] does not already have a generator name chosen for it,
  /// assign it one, using [typeRep] as its initializer.
  js_ast.Expression _nameType(String recipe, js_ast.Expression typeRep) {
    if (!typeContainer.contains(recipe)) {
      typeContainer[recipe] = typeRep;
    }
    typeContainer.setEmitIfIncremental(recipe);
    return _unboundTypeIds[recipe] ?? typeContainer.access(recipe);
  }

  /// Record the dependencies of the type on its free variables.
  ///
  /// Returns true if [type] is a free type parameter (but not a bound) and so
  /// is not locally hoisted.
  bool recordScopeDependencies(DartType type, String recipe) {
    if (_isNamed(recipe)) {
      return false;
    }

    var freeVariables = freeTypeParameters(type);
    // TODO(leafp): This is a hack to avoid trying to hoist out of
    // generic functions and generic function types.  This often degrades
    // readability to little or no benefit.  It would be good to do this
    // when we know that we can hoist it to an outer scope, but for
    // now we just disable it.
    if (freeVariables.any(
      (i) =>
          i is TypeParameter && i.declaration is GenericFunction ||
          i is StructuralParameter,
    )) {
      return true;
    }

    // This is only reached when [type] is itself a bound that depends on a
    // free type parameter.
    // TODO(markzipan): Bounds are locally hoisted to their own JS identifiers,
    // but we don't do this for other types that depend on free variables,
    // resulting in some duplicated runtime code. We may get some performance
    // wins if we just locally hoist everything.
    if (freeVariables.isNotEmpty) {
      // TODO(40273) Remove prepended text when we have a better way to hide
      // these names from debug tools.
      _unboundTypeIds[recipe] = js_ast.ScopedId(
        escapeIdentifier('__t\$${_typeString(type)}'),
      );
    }

    for (var free in freeVariables) {
      // If `free` is a promoted type parameter, get the original one so we can
      // find it in our map.
      _scopeDependencies.putIfAbsent(free, () => []).add(recipe);
    }
    return false;
  }

  /// Given a normalized [type], a JS expression [typeRep] which implements it,
  /// and its RTI [recipe], add the recipe and its representation to the table,
  /// returning an expression which implements the type (but which caches the
  /// value).
  ///
  /// Only normalized types should be passed for [type].
  js_ast.Expression nameType(
    DartType type,
    js_ast.Expression typeRep,
    String recipe,
  ) {
    if (!_isNamed(recipe)) {
      if (recordScopeDependencies(type, recipe)) {
        return typeRep;
      }
      _typesByRecipe[recipe] = type;
    }
    var name = _nameType(recipe, typeRep);
    return js.call('#()', [name]);
  }
}
