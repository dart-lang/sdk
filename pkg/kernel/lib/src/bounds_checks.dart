// Copyright (c) 2018, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../ast.dart';
import '../type_algebra.dart';
import '../type_environment.dart' show TypeEnvironment;
import '../util/graph.dart' show Graph, computeStrongComponents;
import 'replacement_visitor.dart';

class TypeVariableGraph extends Graph<int> {
  @override
  late List<int> vertices;
  List<TypeParameter> typeParameters;
  List<DartType> bounds;

  // `edges[i]` is the list of indices of type variables that reference the type
  // variable with the index `i` in their bounds.
  late List<List<int>> edges;

  new(this.typeParameters, this.bounds) {
    assert(typeParameters.length == bounds.length);

    vertices = new List<int>.filled(
      typeParameters.length,
      // Dummy value.
      -1,
    );
    Map<TypeParameter, int> typeParameterIndices = <TypeParameter, int>{};
    edges = new List<List<int>>.filled(
      typeParameters.length,
      // Dummy value.
      const [],
    );
    for (int i = 0; i < vertices.length; i++) {
      vertices[i] = i;
      typeParameterIndices[typeParameters[i]] = i;
      edges[i] = <int>[];
    }

    for (int i = 0; i < vertices.length; i++) {
      OccurrenceCollectorVisitor collector = new OccurrenceCollectorVisitor(
        typeParameters.toSet(),
      );
      collector.visit(bounds[i]);
      for (TypeParameter typeParameter in collector.occurred) {
        edges[typeParameterIndices[typeParameter]!].add(i);
      }
    }
  }

  @override
  Iterable<int> neighborsOf(int index) {
    return edges[index];
  }
}

class OccurrenceCollectorVisitor implements DartTypeVisitor<void> {
  final Set<TypeParameter> typeParameters;
  Set<TypeParameter> occurred = new Set<TypeParameter>();

  new(this.typeParameters);

  void visit(DartType node) => node.accept(this);

  @override
  void visitInvalidType(InvalidType node) {}

  @override
  void visitDynamicType(DynamicType node) {}

  @override
  void visitVoidType(VoidType node) {}

  @override
  void visitExtensionType(ExtensionType node) {
    for (DartType argument in node.typeArguments) {
      argument.accept(this);
    }
  }

  @override
  void visitFutureOrType(FutureOrType node) {
    node.typeArgument.accept(this);
  }

  @override
  void visitIntersectionType(IntersectionType node) {
    node.left.accept(this);
    node.right.accept(this);
  }

  @override
  void visitNeverType(NeverType node) {}

  @override
  void visitNullType(NullType node) {}

  @override
  void visitInterfaceType(InterfaceType node) {
    for (DartType argument in node.typeArguments) {
      argument.accept(this);
    }
  }

  @override
  void visitRecordType(RecordType node) {
    for (DartType positional in node.positional) {
      positional.accept(this);
    }
    for (NamedType named in node.named) {
      named.type.accept(this);
    }
  }

  @override
  void visitTypedefType(TypedefType node) {
    for (DartType argument in node.typeArguments) {
      argument.accept(this);
    }
  }

  @override
  void visitFunctionType(FunctionType node) {
    for (StructuralParameter typeParameter in node.typeParameters) {
      typeParameter.bound.accept(this);
      typeParameter.defaultType.accept(this);
    }
    for (DartType parameter in node.positionalParameters) {
      parameter.accept(this);
    }
    for (NamedType namedParameter in node.namedParameters) {
      namedParameter.type.accept(this);
    }
    node.returnType.accept(this);
  }

  @override
  void visitTypeParameterType(TypeParameterType node) {
    if (typeParameters.contains(node.parameter)) {
      occurred.add(node.parameter);
    }
  }

  @override
  void visitClassTypeParameterType(ClassTypeParameterType node) {
    if (typeParameters.contains(node.parameter)) {
      occurred.add(node.parameter);
    }
  }

  @override
  void visitAuxiliaryType(AuxiliaryType node) {
    throw new UnsupportedError(
      "Unsupported auxiliary type ${node} (${node.runtimeType}).",
    );
  }

  @override
  void visitStructuralParameterType(StructuralParameterType node) {
    // TODO(cstefantsova): Should we have an occurrence visitor for
    // [StructuralParameter] objects.
  }

  @override
  void visitFunctionTypeParameterType(FunctionTypeParameterType node) {
    // TODO(cstefantsova): Implement visitFunctionTypeParameterType.
    throw new UnimplementedError(
      "Unimplemented support for ${node} (${node.runtimeType}).",
    );
  }
}

DartType instantiateToBounds(DartType type, Class objectClass) {
  if (type is InterfaceType) {
    if (type.typeArguments.isEmpty) return type;
    for (DartType typeArgument in type.typeArguments) {
      // If at least one of the arguments is not dynamic, we assume that the
      // type is not raw and does not need instantiation of its type parameters
      // to their bounds.
      if (typeArgument is! DynamicType) {
        return type;
      }
    }
    return new InterfaceType.byReference(
      type.classReference,
      type.nullability,
      calculateBounds(type.classNode.typeParameters, objectClass),
    );
  }
  if (type is TypedefType) {
    if (type.typeArguments.isEmpty) return type;
    for (DartType typeArgument in type.typeArguments) {
      if (typeArgument is! DynamicType) {
        return type;
      }
    }
    return new TypedefType.byReference(
      type.typedefReference,
      type.nullability,
      calculateBounds(type.typedefNode.typeParameters, objectClass),
    );
  }
  return type;
}

/// Calculates bounds to be provided as type arguments in place of missing type
/// arguments on raw types with the given type parameters.
///
/// See the [description]
/// (https://github.com/dart-lang/sdk/blob/master/docs/language/informal/instantiate-to-bound.md)
/// of the algorithm for details.
DartTypeList calculateBounds(
  List<TypeParameter> typeParameters,
  Class objectClass,
) {
  DartTypeList bounds = DartTypeList.filled(
    typeParameters.length,
    dummyDartType,
  );
  for (int i = 0; i < typeParameters.length; i++) {
    DartType bound = typeParameters[i].bound;
    bool isContravariant = typeParameters[i].variance == Variance.contravariant;
    if (identical(bound, TypeParameter.unsetBoundSentinel)) {
      bound = isContravariant
          ? const NeverType.nonNullable()
          : const DynamicType();
    } else if (bound is InterfaceType &&
        bound.classReference == objectClass.reference) {
      DartType defaultType = typeParameters[i].defaultType;
      if (!(defaultType is InterfaceType &&
          defaultType.classNode == objectClass)) {
        bound = isContravariant
            ? const NeverType.nonNullable()
            : const DynamicType();
      }
    }
    bounds[i] = bound;
  }

  TypeVariableGraph graph = new TypeVariableGraph(typeParameters, bounds);
  List<List<int>> stronglyConnected = computeStrongComponents(graph);
  final DartType topType = const DynamicType();
  final DartType bottomType = const NeverType.nonNullable();
  for (int scIndex = 0; scIndex < stronglyConnected.length; scIndex++) {
    List<int> component = stronglyConnected[scIndex];
    Map<TypeParameter, DartType> upperBounds = <TypeParameter, DartType>{};
    Map<TypeParameter, DartType> lowerBounds = <TypeParameter, DartType>{};
    for (
      int componentIndex = 0;
      componentIndex < component.length;
      componentIndex++
    ) {
      int typeParameterIndex = component[componentIndex];
      upperBounds[typeParameters[typeParameterIndex]] = topType;
      lowerBounds[typeParameters[typeParameterIndex]] = bottomType;
    }
    Substitution substitution = Substitution.fromUpperAndLowerBounds(
      upperBounds,
      lowerBounds,
    );
    for (
      int componentIndex = 0;
      componentIndex < component.length;
      componentIndex++
    ) {
      int typeParameterIndex = component[componentIndex];
      bounds[typeParameterIndex] = substitution.substituteType(
        bounds[typeParameterIndex],
        contravariant:
            typeParameters[typeParameterIndex].variance ==
            Variance.contravariant,
      );
    }
  }

  for (int i = 0; i < typeParameters.length; i++) {
    Map<TypeParameter, DartType> upperBounds = <TypeParameter, DartType>{};
    Map<TypeParameter, DartType> lowerBounds = <TypeParameter, DartType>{};
    upperBounds[typeParameters[i]] = bounds[i];
    lowerBounds[typeParameters[i]] = bottomType;
    Substitution substitution = Substitution.fromUpperAndLowerBounds(
      upperBounds,
      lowerBounds,
    );
    for (int j = 0; j < typeParameters.length; j++) {
      bounds[j] = substitution.substituteType(
        bounds[j],
        contravariant: typeParameters[j].variance == Variance.contravariant,
      );
    }
  }

  return bounds;
}

class TypeArgumentIssue {
  /// The index for type argument within the passed type arguments.
  final int index;

  /// The type argument that violated the bound.
  final DartType argument;

  /// The type parameter with the bound that was violated.
  final TypeParameter typeParameter;

  /// The enclosing type of the issue, that is, the one with [typeParameter].
  final DartType? enclosingType;

  /// The type computed from [enclosingType] for the super-boundness check.
  ///
  /// This field can be null.  [invertedType] is supposed to enhance error
  /// messages, providing the auxiliary type for super-boundness checks for the
  /// user.  It is set to null if it's not helpful, for example, if
  /// [enclosingType] is well-bounded or is strictly required to be
  /// regular-bounded, so the super-boundness check is skipped.  It is set to
  /// null also if the inversion didn't change the type at all, and it's not
  /// helpful to show the same type to the user.
  DartType? invertedType;

  final bool isGenericTypeAsArgumentIssue;

  new(
    this.index,
    this.argument,
    this.typeParameter,
    this.enclosingType, {
    this.invertedType,
    this.isGenericTypeAsArgumentIssue = false,
  });

  @override
  int get hashCode {
    int hash = 0x3fffffff & index;
    hash = 0x3fffffff & (hash * 31 + (hash ^ argument.hashCode));
    hash = 0x3fffffff & (hash * 31 + (hash ^ typeParameter.hashCode));
    hash = 0x3fffffff & (hash * 31 + (hash ^ enclosingType.hashCode));
    return hash;
  }

  @override
  bool operator ==(Object other) {
    assert(other is TypeArgumentIssue);
    return other is TypeArgumentIssue &&
        index == other.index &&
        argument == other.argument &&
        typeParameter == other.typeParameter &&
        enclosingType == other.enclosingType;
  }

  @override
  String toString() {
    return "TypeArgumentIssue(index=${index}, argument=${argument}, "
        "typeParameter=${typeParameter}, enclosingType=${enclosingType}";
  }
}

// Finds type arguments that don't follow the rules of well-boundedness.
//
// [bottomType] should be either Null or Never, depending on what should be
// taken for the bottom type at the call site.  The bottom type is used in the
// checks for super-boundedness for construction of the auxiliary type.  For
// details see Dart Language Specification, Section 14.3.2 The Instantiation to
// Bound Algorithm.
List<TypeArgumentIssue> findTypeArgumentIssues(
  DartType type,
  TypeEnvironment typeEnvironment, {
  required bool allowSuperBounded,
  required bool areGenericArgumentsAllowed,
}) {
  List<TypeParameter> variables;
  List<DartType> arguments;

  switch (type) {
    case InterfaceType(:var classNode, :var typeArguments):
      variables = classNode.typeParameters;
      arguments = typeArguments;
    case TypedefType(:var typedefNode, :var typeArguments):
      variables = typedefNode.typeParameters;
      arguments = typeArguments;
    case ExtensionType(:var extensionTypeDeclaration, :var typeArguments):
      variables = extensionTypeDeclaration.typeParameters;
      arguments = typeArguments;
      // Extension types are never allowed to be super-bounded.
      allowSuperBounded = false;
    case FunctionType(
      :var positionalParameters,
      :var namedParameters,
      :var returnType,
    ):
      return <TypeArgumentIssue>[
        for (DartType formal in positionalParameters)
          ...findTypeArgumentIssues(
            formal,
            typeEnvironment,
            allowSuperBounded: true,
            areGenericArgumentsAllowed: areGenericArgumentsAllowed,
          ),
        for (NamedType named in namedParameters)
          ...findTypeArgumentIssues(
            named.type,
            typeEnvironment,
            allowSuperBounded: true,
            areGenericArgumentsAllowed: areGenericArgumentsAllowed,
          ),
        ...findTypeArgumentIssues(
          returnType,
          typeEnvironment,
          allowSuperBounded: true,
          areGenericArgumentsAllowed: areGenericArgumentsAllowed,
        ),
      ];
    case FutureOrType(:var typeArgument):
      variables = typeEnvironment.coreTypes.futureClass.typeParameters;
      arguments = <DartType>[typeArgument];
    case DynamicType():
    case VoidType():
    case IntersectionType():
    case TypeParameterType():
    case StructuralParameterType():
    case NeverType():
    case NullType():
    case RecordType():
      return const <TypeArgumentIssue>[];
    case AuxiliaryType():
      throw new StateError("AuxiliaryType");
    case FunctionTypeParameterType():
      throw new StateError("FunctionTypeParameterType");
    case ClassTypeParameterType():
      throw new StateError("ClassTypeParameterType");
    case InvalidType():
      // Assuming the error is reported elsewhere.
      throw const <TypeArgumentIssue>[];
  }

  if (variables.isEmpty) {
    return const <TypeArgumentIssue>[];
  }

  List<TypeArgumentIssue> result = <TypeArgumentIssue>[];

  Substitution substitution = Substitution.fromPairs(variables, arguments);
  for (int i = 0; i < arguments.length; ++i) {
    DartType argument = arguments[i];
    if (!areGenericArgumentsAllowed && isGenericFunctionTypeOrAlias(argument)) {
      // Generic function types aren't allowed as type arguments either.
      result.add(
        new TypeArgumentIssue(
          i,
          argument,
          variables[i],
          type,
          isGenericTypeAsArgumentIssue: true,
        ),
      );
    } else if (variables[i].bound is! InvalidType) {
      DartType bound = substitution.substituteType(variables[i].bound);
      if (!typeEnvironment.isSubtypeOf(argument, bound)) {
        result.add(new TypeArgumentIssue(i, argument, variables[i], type));
      }
    } else {
      // The bound is InvalidType so it's not checked, because an error was
      // reported already at the time of the creation of InvalidType.
    }
  }

  // [type] is regular-bounded.
  if (result.isEmpty) return const <TypeArgumentIssue>[];
  if (!allowSuperBounded) return result;

  bool isCorrectSuperBounded = true;
  DartType? invertedType = convertSuperBoundedToRegularBounded(
    typeEnvironment,
    type,
  );

  // The auxiliary type is the same as [type].  At this point we know that
  // [type] is not regular-bounded, which means that the inverted type is also
  // not regular-bounded.  These two judgments together allow us to conclude
  // that [type] is not well-bounded.
  if (invertedType == null) return result;

  if (invertedType is InterfaceType) {
    variables = invertedType.classNode.typeParameters;
    arguments = invertedType.typeArguments;
  } else if (invertedType is TypedefType) {
    variables = invertedType.typedefNode.typeParameters;
    arguments = invertedType.typeArguments;
  } else if (invertedType is FutureOrType) {
    variables = typeEnvironment.coreTypes.futureClass.typeParameters;
    arguments = <DartType>[invertedType.typeArgument];
  }
  substitution = Substitution.fromPairs(variables, arguments);
  for (int i = 0; i < arguments.length; ++i) {
    DartType argument = arguments[i];
    // TODO(johnniwinther): Should we check this even when generic functions
    // as type arguments is allowed?
    if (isGenericFunctionTypeOrAlias(argument)) {
      // Generic function types aren't allowed as type arguments either.
      isCorrectSuperBounded = false;
    } else if (!typeEnvironment.isSubtypeOf(
      argument,
      substitution.substituteType(variables[i].bound),
    )) {
      isCorrectSuperBounded = false;
    }
  }
  // The inverted type is regular-bounded, which means that [type] is
  // well-bounded.
  if (isCorrectSuperBounded) return const <TypeArgumentIssue>[];

  // The inverted type isn't regular-bounded, but it's different from [type].
  // In this case we'll provide the programmer with the inverted type as a hint,
  // in case they were going for a super-bounded type and will benefit from that
  // information correcting the program.
  for (TypeArgumentIssue issue in result) {
    issue.invertedType = invertedType;
  }
  return result;
}

// Finds type arguments that don't follow the rules of well-boundness.
//
// [bottomType] should be either Null or Never, depending on what should be
// taken for the bottom type at the call site.  The bottom type is used in the
// checks for super-boundness for construction of the auxiliary type.  For
// details see Dart Language Specification, Section 14.3.2 The Instantiation to
// Bound Algorithm.
List<TypeArgumentIssue> findTypeArgumentIssuesForInvocation(
  List<TypeParameter> parameters,
  List<DartType> arguments,
  TypeEnvironment typeEnvironment,
  DartType bottomType, {
  required bool areGenericArgumentsAllowed,
}) {
  assert(arguments.length == parameters.length);
  assert(bottomType == const NeverType.nonNullable() || bottomType is NullType);

  List<TypeArgumentIssue> result = <TypeArgumentIssue>[];
  Substitution substitution = Substitution.fromPairs(parameters, arguments);
  for (int i = 0; i < arguments.length; ++i) {
    DartType argument = arguments[i];
    if (argument is IntersectionType) {
      // TODO(cstefantsova): Consider recognizing this case with a flag on the
      // issue object.
      result.add(new TypeArgumentIssue(i, argument, parameters[i], null));
    } else if (!areGenericArgumentsAllowed &&
        isGenericFunctionTypeOrAlias(argument)) {
      // Generic function types aren't allowed as type arguments either.
      result.add(
        new TypeArgumentIssue(
          i,
          argument,
          parameters[i],
          null,
          isGenericTypeAsArgumentIssue: true,
        ),
      );
    } else if (parameters[i].bound is! InvalidType) {
      DartType bound = substitution.substituteType(parameters[i].bound);
      if (!typeEnvironment.isSubtypeOf(argument, bound)) {
        result.add(new TypeArgumentIssue(i, argument, parameters[i], null));
      }
    }
  }
  return result;
}

String getGenericTypeName(DartType type) {
  if (type is InterfaceType) {
    return type.classNode.name;
  } else if (type is TypedefType) {
    return type.typedefNode.name;
  }
  return type.toString();
}

/// Replaces all covariant occurrences of `dynamic`, `Object`, and `void` with
/// [BottomType] and all contravariant occurrences of `Null` and [BottomType]
/// with `Object`.  Returns null if the converted type is the same as [type].
DartType? convertSuperBoundedToRegularBounded(
  TypeEnvironment typeEnvironment,
  DartType type, {
  Variance variance = Variance.covariant,
}) {
  return type.accept1(new _SuperBoundedTypeInverter(typeEnvironment), variance);
}

class _SuperBoundedTypeInverter extends ReplacementVisitor {
  final TypeEnvironment typeEnvironment;
  bool isOutermost = true;

  new(this.typeEnvironment);

  bool flipTop(Variance variance) {
    return variance != Variance.contravariant;
  }

  bool flipBottom(Variance variance) {
    return variance == Variance.contravariant;
  }

  DartType get topType {
    return typeEnvironment.coreTypes.objectNullableRawType;
  }

  DartType get bottomType {
    return const NeverType.nonNullable();
  }

  bool isTop(DartType node) {
    return typeEnvironment.coreTypes.isTop(node);
  }

  bool isBottom(DartType node) {
    return typeEnvironment.coreTypes.isBottom(node);
  }

  @override
  DartType? visitDynamicType(DynamicType node, Variance variance) {
    // dynamic is always a top type.
    assert(isTop(node));
    if (flipTop(variance)) {
      return bottomType;
    } else {
      return null;
    }
  }

  @override
  DartType? visitVoidType(VoidType node, Variance variance) {
    // void is always a top type.
    assert(isTop(node));
    if (flipTop(variance)) {
      return bottomType;
    } else {
      return null;
    }
  }

  @override
  DartType? visitInterfaceType(InterfaceType node, Variance variance) {
    isOutermost = false;
    // Check for Object-based top types.
    if (isTop(node) && flipTop(variance)) {
      return bottomType;
    } else {
      return super.visitInterfaceType(node, variance);
    }
  }

  @override
  DartType? visitRecordType(RecordType node, Variance variance) {
    isOutermost = false;
    return super.visitRecordType(node, variance);
  }

  @override
  DartType? visitFutureOrType(FutureOrType node, Variance variance) {
    isOutermost = false;
    // Check FutureOr-based top types.
    if (isTop(node) && flipTop(variance)) {
      return bottomType;
    } else {
      return super.visitFutureOrType(node, variance);
    }
  }

  @override
  DartType? visitNullType(NullType node, Variance variance) {
    // Null isn't a bottom type in NNBD.
    if (isBottom(node) && flipBottom(variance)) {
      return topType;
    } else {
      return null;
    }
  }

  @override
  DartType? visitNeverType(NeverType node, Variance variance) {
    // Depending on the variance, Never may not be a bottom type.
    if (isBottom(node) && flipBottom(variance)) {
      return topType;
    } else {
      return null;
    }
  }

  @override
  DartType? visitTypeParameterType(TypeParameterType node, Variance variance) {
    // Types such as X extends Never are bottom types.
    if (isBottom(node) && flipBottom(variance)) {
      return topType;
    } else {
      return null;
    }
  }

  @override
  DartType? visitIntersectionType(IntersectionType node, Variance variance) {
    // Types such as X & Never are bottom types.
    if (isBottom(node) && flipBottom(variance)) {
      return topType;
    } else {
      return null;
    }
  }

  // TypedefTypes receive special treatment because the variance of their
  // arguments' positions depend on the opt-in status of the library.
  @override
  DartType? visitTypedefType(TypedefType node, Variance variance) {
    isOutermost = false;
    Nullability? newNullability = visitNullability(node);
    DartTypeList? newTypeArguments = null;
    for (int i = 0; i < node.typeArguments.length; i++) {
      // The implementation of instantiate-to-bound in legacy mode ignored the
      // variance of type parameters of the typedef.  This behavior is preserved
      // here in passing the 'variance' parameter unchanged in for legacy
      // libraries.
      DartType? newTypeArgument = node.typeArguments[i].accept1(
        this,
        variance.combine(node.typedefNode.typeParameters[i].variance),
      );
      if (newTypeArgument != null) {
        newTypeArguments ??= DartTypeList.from(node.typeArguments);
        newTypeArguments[i] = newTypeArgument;
      }
    }
    return createTypedef(node, newNullability, newTypeArguments);
  }

  @override
  DartType? visitFunctionType(FunctionType node, Variance variance) {
    isOutermost = false;
    return super.visitFunctionType(node, variance);
  }
}

Variance computeVariance(
  TypeParameter typeParameter,
  DartType type, {
  Map<TypeParameter, Map<DartType, VarianceCalculationValue>>?
  computedVariances,
}) {
  computedVariances ??= new Map.identity();
  Map<DartType, VarianceCalculationValue> variancesForTypeParameter =
      computedVariances[typeParameter] ??= new Map.identity();
  // Only completed entries have a variance. Reuse them without allocating
  // a visitor.
  Variance? cachedVariance = variancesForTypeParameter[type]?.variance;
  if (cachedVariance != null) return cachedVariance;
  return new _VarianceCalculator(
    typeParameter,
    computedVariances,
    variancesForTypeParameter,
  )._compute(type, knownCacheMiss: true);
}

enum VarianceCalculationValue {
  pending(null),
  inProgress(null),
  calculatedUnrelated(Variance.unrelated),
  calculatedCovariant(Variance.covariant),
  calculatedContravariant(Variance.contravariant),
  calculatedInvariant(Variance.invariant);

  final Variance? variance;

  new(this.variance);

  factory fromVariance(Variance variance) => switch (variance) {
    Variance.unrelated => VarianceCalculationValue.calculatedUnrelated,
    Variance.covariant => VarianceCalculationValue.calculatedCovariant,
    Variance.contravariant => VarianceCalculationValue.calculatedContravariant,
    Variance.invariant => VarianceCalculationValue.calculatedInvariant,
  };

  bool get isCalculated => variance != null;
}

class _VarianceCalculator implements DartTypeVisitor<Variance> {
  final TypeParameter typeParameter;

  /// Shared across visitors so a typedef body can be checked against its
  /// own type parameters while still detecting cycles.
  final Map<TypeParameter, Map<DartType, VarianceCalculationValue>>
  _computedVariances;

  /// The entry in [_computedVariances] for [typeParameter]. Recursive calls
  /// reuse this map instead of looking up the same parameter for each type.
  final Map<DartType, VarianceCalculationValue> _variancesForTypeParameter;

  new(
    this.typeParameter,
    this._computedVariances,
    this._variancesForTypeParameter,
  );

  Variance _compute(DartType type, {bool knownCacheMiss = false}) {
    // [computeVariance] already checked the root. Only look up nested types.
    if (!knownCacheMiss) {
      Variance? cachedVariance = _variancesForTypeParameter[type]?.variance;
      if (cachedVariance != null) return cachedVariance;
    }
    _variancesForTypeParameter[type] = VarianceCalculationValue.inProgress;
    Variance result = type.accept(this);
    _variancesForTypeParameter[type] =
        new VarianceCalculationValue.fromVariance(result);
    return result;
  }

  @override
  Variance visitAuxiliaryType(AuxiliaryType node) {
    throw new StateError(
      "Unhandled ${node.runtimeType} "
      "when computing variance of a type parameter.",
    );
  }

  @override
  Variance visitTypeParameterType(TypeParameterType node) {
    if (node.parameter == typeParameter) {
      return Variance.covariant;
    } else {
      return Variance.unrelated;
    }
  }

  @override
  Variance visitStructuralParameterType(StructuralParameterType node) {
    // TODO(cstefantsova): Implement this method.
    return Variance.unrelated;
  }

  @override
  Variance visitIntersectionType(IntersectionType node) {
    if (node.left.parameter == typeParameter) {
      return Variance.covariant;
    } else {
      return Variance.unrelated;
    }
  }

  @override
  Variance visitInterfaceType(InterfaceType node) {
    if (node.typeArguments.isEmpty) return Variance.unrelated;
    return _visitTypeArguments(
      node.classNode.typeParameters,
      node.typeArguments,
    );
  }

  @override
  Variance visitExtensionType(ExtensionType node) {
    if (node.typeArguments.isEmpty) return Variance.unrelated;
    return _visitTypeArguments(
      node.extensionTypeDeclaration.typeParameters,
      node.typeArguments,
    );
  }

  Variance _visitTypeArguments(
    TypeParameterList parameters,
    DartTypeList arguments,
  ) {
    Variance result = Variance.unrelated;
    for (int i = 0; i < arguments.length; ++i) {
      result = result.meet(
        parameters[i].variance.combine(_compute(arguments[i])),
      );
    }
    return result;
  }

  @override
  Variance visitFutureOrType(FutureOrType node) {
    return _compute(node.typeArgument);
  }

  @override
  Variance visitTypedefType(TypedefType node) {
    Variance result = Variance.unrelated;
    for (int i = 0; i < node.typeArguments.length; ++i) {
      Typedef typedefNode = node.typedefNode;
      TypeParameter typedefTypeParameter = typedefNode.typeParameters[i];
      if (_computedVariances[typedefTypeParameter]?[typedefNode.type] ==
          VarianceCalculationValue.inProgress) {
        throw new StateError(
          "The typedef '${node.typedefNode.name}' "
          "has a reference to itself.",
        );
      }

      Variance argumentVariance = _compute(node.typeArguments[i]);
      // The alias body is relative to its own parameter, not [typeParameter].
      Variance parameterVariance = computeVariance(
        typedefTypeParameter,
        typedefNode.type!,
        computedVariances: _computedVariances,
      );
      result = result.meet(argumentVariance.combine(parameterVariance));
    }
    return result;
  }

  @override
  Variance visitFunctionType(FunctionType node) {
    Variance result = _compute(node.returnType);
    for (StructuralParameter parameter in node.typeParameters) {
      // Any occurrence in a function type parameter bound is invariant.
      if (_compute(parameter.bound) != Variance.unrelated) {
        result = Variance.invariant;
      }
    }
    for (DartType positional in node.positionalParameters) {
      result = result.meet(
        Variance.contravariant.combine(_compute(positional)),
      );
    }
    for (NamedType named in node.namedParameters) {
      result = result.meet(
        Variance.contravariant.combine(_compute(named.type)),
      );
    }
    return result;
  }

  @override
  Variance visitRecordType(RecordType node) {
    Variance result = Variance.unrelated;
    for (DartType positional in node.positional) {
      result = result.meet(_compute(positional));
    }
    for (NamedType named in node.named) {
      result = result.meet(_compute(named.type));
    }
    return result;
  }

  @override
  Variance visitNeverType(NeverType node) {
    return Variance.unrelated;
  }

  @override
  Variance visitNullType(NullType node) {
    return Variance.unrelated;
  }

  @override
  Variance visitVoidType(VoidType node) {
    return Variance.unrelated;
  }

  @override
  Variance visitDynamicType(DynamicType node) {
    return Variance.unrelated;
  }

  @override
  Variance visitInvalidType(InvalidType node) {
    return Variance.unrelated;
  }

  @override
  Variance visitFunctionTypeParameterType(FunctionTypeParameterType node) {
    // TODO(cstefantsova): Implement visitFunctionTypeParameterType.
    throw UnimplementedError(
      "Unimplemented support for FunctionTypeParameterType "
      "${node} (${node.runtimeType}).",
    );
  }

  @override
  Variance visitClassTypeParameterType(ClassTypeParameterType node) {
    // TODO(cstefantsova): Implement visitClassTypeParameterType.
    throw UnimplementedError(
      "Unimplemented support for ClassTypeParameterType "
      "${node} (${node.runtimeType}).",
    );
  }
}

bool isGenericFunctionTypeOrAlias(DartType type) {
  if (type is TypedefType) type = type.unalias;
  return type is FunctionType && type.typeParameters.isNotEmpty;
}

bool hasGenericFunctionTypeAsTypeArgument(DartType type) {
  return type.accept1(
    const _HasGenericFunctionTypeAsTypeArgumentVisitor(),
    false,
  );
}

class _HasGenericFunctionTypeAsTypeArgumentVisitor
    extends DartTypeVisitor1<bool, bool> {
  const new();

  @override
  bool visitAuxiliaryType(AuxiliaryType node, bool isTypeArgument) {
    throw new UnsupportedError(
      "Unsupported auxiliary type ${node} (${node.runtimeType}).",
    );
  }

  @override
  bool visitFunctionType(FunctionType node, bool isTypeArgument) {
    if (isTypeArgument && node.typeParameters.isNotEmpty) {
      return true;
    }
    if (node.returnType.accept1(this, false)) return true;
    for (DartType parameterType in node.positionalParameters) {
      if (parameterType.accept1(this, false)) return true;
    }
    for (NamedType namedParameterType in node.namedParameters) {
      if (namedParameterType.type.accept1(this, false)) return true;
    }
    for (StructuralParameter typeParameter in node.typeParameters) {
      if (typeParameter.bound.accept1(this, false)) {
        return true;
      }
    }
    return false;
  }

  @override
  bool visitInterfaceType(InterfaceType node, bool isTypeArgument) {
    for (DartType typeArgument in node.typeArguments) {
      if (typeArgument.accept1(this, true)) return true;
    }
    return false;
  }

  @override
  bool visitTypedefType(TypedefType node, bool isTypeArgument) {
    for (DartType typeArgument in node.typeArguments) {
      if (typeArgument.accept1(this, true)) return true;
    }
    return false;
  }

  @override
  bool visitExtensionType(ExtensionType node, bool isTypeArgument) {
    for (DartType typeArgument in node.typeArguments) {
      if (typeArgument.accept1(this, true)) return true;
    }
    return false;
  }

  @override
  bool visitDynamicType(DynamicType node, bool isTypeArgument) => false;

  @override
  bool visitFutureOrType(FutureOrType node, bool isTypeArgument) {
    return node.typeArgument.accept1(this, false);
  }

  @override
  bool visitIntersectionType(IntersectionType node, bool isTypeArgument) {
    return node.left.accept1(this, false) || node.right.accept1(this, false);
  }

  @override
  bool visitInvalidType(InvalidType node, bool isTypeArgument) => false;

  @override
  bool visitNeverType(NeverType node, bool isTypeArgument) => false;

  @override
  bool visitNullType(NullType node, bool isTypeArgument) => false;

  @override
  bool visitRecordType(RecordType node, bool isTypeArgument) {
    for (DartType parameterType in node.positional) {
      if (parameterType.accept1(this, false)) return true;
    }
    for (NamedType namedParameterType in node.named) {
      if (namedParameterType.type.accept1(this, false)) return true;
    }
    return false;
  }

  @override
  bool visitTypeParameterType(TypeParameterType node, bool isTypeArgument) {
    return false;
  }

  @override
  bool visitStructuralParameterType(
    StructuralParameterType node,
    bool isTypeArgument,
  ) {
    return false;
  }

  @override
  bool visitVoidType(VoidType node, bool isTypeArgument) => false;

  @override
  bool visitFunctionTypeParameterType(
    FunctionTypeParameterType node,
    bool isTypeArgument,
  ) {
    // TODO(cstefantsova): Implement visitFunctionTypeParameterType.
    throw new UnimplementedError(
      "Unimplemented support for ${node} (${node.runtimeType}).",
    );
  }

  @override
  bool visitClassTypeParameterType(
    ClassTypeParameterType node,
    bool isTypeArgument,
  ) {
    // TODO(cstefantsova): Implement visitClassTypeParameterType.
    throw new UnimplementedError(
      "Unimplemented support for ${node} (${node.runtimeType}).",
    );
  }
}
