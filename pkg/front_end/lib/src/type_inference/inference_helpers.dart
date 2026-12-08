// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

part of 'inference_visitor_base.dart';

/// Given an [InternalFunctionExpression], computes a set whose elements consist
/// of (a) an integer corresponding to the zero-based index of each positional
/// parameter of the function expression that has an explicit type annotation,
/// and (b) a string corresponding to the name of each named parameter of the
/// function expression that has an explicit type annotation.
Set<Object> _computeExplicitlyTypedParameterSet(
  InternalFunctionExpression functionExpression,
) {
  Set<Object> result = {};
  int unnamedParameterIndex = 0;
  for (InternalVariable positionalParameter
      in functionExpression.function.positionalParameters) {
    int key = unnamedParameterIndex++;
    if (!positionalParameter.isImplicitlyTyped) {
      result.add(key);
    }
  }
  for (InternalVariable namedParameter
      in functionExpression.function.namedParameters) {
    String key = namedParameter.cosmeticName!;
    if (!namedParameter.isImplicitlyTyped) {
      result.add(key);
    }
  }
  return result;
}

/// Given an function type, computes a map based on the parameters whose keys
/// are either the parameter name (for named parameters) or the zero-based
/// integer index (for unnamed parameters), and whose values are the parameter
/// types.
Map<Object, DartType> _computeParameterMap(FunctionType functionType) => {
  for (int i = 0; i < functionType.positionalParameters.length; i++)
    i: functionType.positionalParameters[i],
  for (NamedType namedType in functionType.namedParameters)
    namedType.name: namedType.type,
};

/// Enum denoting the kinds of contravariance check that might need to be
/// inserted for a method call.
enum MethodContravarianceCheckKind {
  /// No contravariance check is needed.
  none,

  /// The return value from the method call needs to be checked.
  checkMethodReturn,

  /// The method call needs to be desugared into a getter call, followed by an
  /// "as" check, followed by an invocation of the resulting function object.
  checkGetterReturn,
}

Expression _hoist(
  Expression expression,
  DartType type,
  List<CachedExpression>? hoistedExpressions,
) {
  if (hoistedExpressions != null &&
      !isThisExpression(expression) &&
      expression is! FunctionExpression) {
    CachedExpression hoistedExpression = extern.createCachedExpression(
      expression: expression,
      type: type,
    );
    hoistedExpressions.add(hoistedExpression);
    return extern.createVariableGet(hoistedExpression.variable);
  }
  return expression;
}

/// Describes assignability kind of one type to another.
enum AssignabilityKind {
  /// Unconditionally assignable.
  assignable,

  /// Assignable, but needs an implicit downcast.
  assignableCast,

  /// Unconditionally unassignable.
  unassignable,

  /// Trying to use void in an inappropriate context.
  unassignableVoid,

  /// Unassignable because the tear-off can't be done on the nullable receiver.
  unassignableCantTearoff,

  /// Unassignable only because of nullability modifiers.
  unassignableNullability,
}

class AssignabilityResult {
  final AssignabilityKind kind;
  final DartType? subtype; // Can be null.
  final DartType? supertype; // Can be null.
  final bool needsTearOff;
  final ImplicitInstantiation? implicitInstantiation;

  const new(this.kind, {required this.needsTearOff, this.implicitInstantiation})
    : subtype = null,
      supertype = null;

  new withTypes(
    this.kind,
    this.subtype,
    this.supertype, {
    required this.needsTearOff,
    this.implicitInstantiation,
  });
}

/// Convenient way to return both a tear-off expression and its type.
class TypedTearoff {
  final DartType tearoffType;
  final Expression tearoff;

  new(this.tearoffType, this.tearoff);
}

FunctionType replaceReturnType(FunctionType functionType, DartType returnType) {
  return new FunctionType(
    functionType.positionalParameters,
    returnType,
    functionType.declaredNullability,
    requiredParameterCount: functionType.requiredParameterCount,
    namedParameters: functionType.namedParameters,
    typeParameters: functionType.typeParameters,
  );
}

class ImplicitInstantiation {
  /// The type arguments for the instantiation.
  final DartTypeList typeArguments;

  /// The function type before the instantiation.
  final FunctionType functionType;

  /// The function type after the instantiation.
  final DartType instantiatedType;

  new(this.typeArguments, this.functionType, this.instantiatedType);
}

/// Information about an invocation argument that needs to be resolved later due
/// to the fact that it's a function literal and the `inference-update-1`
/// feature is enabled.
class _DeferredArgumentInfo extends _ArgumentInfo {
  /// The unparenthesized argument expression.
  final InternalFunctionExpression unparenthesizedExpression;

  new({
    required super.argument,
    required super.formalType,
    required this.unparenthesizedExpression,
  });
}

/// Extension of the shared [FunctionLiteralDependencies] logic used by the
/// front end.
class _FunctionLiteralDependencies
    extends
        FunctionLiteralDependencies<
          StructuralParameter,
          _ArgumentInfo,
          _DeferredArgumentInfo
        > {
  new(
    Iterable<_DeferredArgumentInfo> deferredParamInfo,
    Iterable<StructuralParameter> typeParameters,
    List<_ArgumentInfo> undeferredParamInfo,
  ) : super(deferredParamInfo, typeParameters, undeferredParamInfo);

  @override
  Iterable<StructuralParameter> typeVarsFreeInParamParams(
    _DeferredArgumentInfo param,
  ) {
    DartType type = param.formalType;
    if (type is FunctionType) {
      Map<Object, DartType> parameterMap = _computeParameterMap(type);
      Set<Object> explicitlyTypedParameters =
          _computeExplicitlyTypedParameterSet(param.unparenthesizedExpression);
      Set<StructuralParameter> result = {};
      for (MapEntry<Object, DartType> entry in parameterMap.entries) {
        if (explicitlyTypedParameters.contains(entry.key)) continue;
        result.addAll(allFreeTypeParameters(entry.value));
      }
      return result;
    } else {
      return const [];
    }
  }

  @override
  Iterable<StructuralParameter> typeVarsFreeInParamReturns(
    _ArgumentInfo param,
  ) {
    DartType type = param.formalType;
    if (type is FunctionType) {
      return allFreeTypeParameters(type.returnType);
    } else {
      return allFreeTypeParameters(type);
    }
  }
}

/// Information about an invocation argument that may or may not have already
/// been resolved.
class _ArgumentInfo {
  /// The actual argument.
  final Argument argument;

  /// The (unsubstituted) type of the formal parameter corresponding to this
  /// argument.
  final DartType formalType;

  /// The actual type of the argument.
  ///
  /// Initially we don't have an inferred type, so we fill it in with
  /// [UnknownType].  Later, when we infer a type, we'll replace it.
  DartType actualType = const UnknownType();

  /// The (substituted) type of the formal parameter corresponding to this
  /// argument.
  DartType computeInferredFormalType(FunctionTypeInstantiator? instantiator) =>
      instantiator != null ? instantiator.substitute(formalType) : formalType;

  /// If this is an argument to a call to `identical`, this will hold the
  /// flow analysis information computed during inference.
  ExpressionInfo? identicalInfo;

  /// The holds the possibly coerced result of the inference.
  ///
  /// This is used to check the argument for assignability.
  ExpressionInferenceResult? argumentInferenceResult;

  /// Set to `true` if this argument is a duplicate named argument.
  ///
  /// If `true`, the argument is not included in the output AST.
  bool isDuplicateNamed = false;

  new({required this.argument, required this.formalType});

  /// Indicates whether this is a named argument.
  bool get isNamed => argument is NamedArgument;

  /// Returns `true` if the argument expression should be coerced.
  bool get coerceExpression => !argument.isSuperParameter;

  /// Whether the argument has been coerced.
  ///
  /// This is needed because arguments are coerced both during and after
  /// type argument inference, so we can avoid duplicate implicit casts in the
  /// lowered code.
  bool hasBeenCoerced = false;

  /// The inferred expression.
  late Expression inferredExpression;
}

extension on List<_ArgumentInfo> {
  (ExpressionList positional, NamedExpressionList named) computeArguments({
    required List<CachedExpression>? hoistedExpressions,
    required int hoistingEndIndex,
  }) {
    int positionalCount = 0;
    int namedCount = 0;
    for (int index = 0; index < length; index++) {
      _ArgumentInfo argumentInfo = this[index];
      if (argumentInfo.isDuplicateNamed) {
        continue;
      }
      switch (argumentInfo.argument) {
        case PositionalArgument():
          positionalCount++;
        case NamedArgument():
          namedCount++;
      }
    }
    ExpressionList positional = new ExpressionList.filled(
      positionalCount,
      dummyExpression,
    );
    NamedExpressionList named = new NamedExpressionList.filled(
      namedCount,
      dummyNamedExpression,
    );
    int positionalIndex = 0;
    int namedIndex = 0;
    for (int index = 0; index < length; index++) {
      _ArgumentInfo argumentInfo = this[index];
      if (argumentInfo.isDuplicateNamed) {
        continue;
      }
      Argument argument = argumentInfo.argument;
      if (index < hoistingEndIndex) {
        ExpressionInferenceResult inferenceResult =
            argumentInfo.argumentInferenceResult!;
        argumentInfo.inferredExpression = _hoist(
          inferenceResult.expression,
          inferenceResult.inferredType,
          hoistedExpressions,
        );
      }
      switch (argument) {
        case PositionalArgument():
          positional[positionalIndex++] = argumentInfo.inferredExpression;
        case NamedArgument():
          named[namedIndex++] = extern.createNamedExpression(
            argument.name,
            argumentInfo.inferredExpression,
            fileOffset: argument.namedExpression.fileOffset,
          );
      }
    }
    return (positional, named);
  }
}

class _ObjectAccessDescriptor {
  final DartType receiverType;
  final Name name;
  final DartType receiverBound;
  final Class classNode;
  final bool hasNonObjectMemberAccess;
  final bool isSetter;
  final int fileOffset;

  new({
    required this.receiverType,
    required this.name,
    required this.receiverBound,
    required this.classNode,
    required this.hasNonObjectMemberAccess,
    required this.isSetter,
    required this.fileOffset,
  });

  /// Returns the [ObjectAccessTarget] corresponding to this descriptor.
  ObjectAccessTarget findNonExtensionTarget(InferenceVisitorBase visitor) {
    return _findNonExtensionTargetInternal(visitor, name, isSetter: isSetter);
  }

  ObjectAccessTarget _findNonExtensionTargetInternal(
    InferenceVisitorBase visitor,
    Name name, {
    required bool isSetter,
  }) {
    final DartType receiverBound = this.receiverBound;

    if (receiverBound is InterfaceType) {
      // This is what happens most often: Skip the other `if`s.
    } else if (receiverBound is FunctionType && name == callName && !isSetter) {
      return hasNonObjectMemberAccess
          ? new ObjectAccessTarget.callFunction(receiverType)
          : new ObjectAccessTarget.nullableCallFunction(receiverType);
    } else if (receiverBound is NeverType) {
      switch (receiverBound.nullability) {
        case Nullability.nonNullable:
          Member? interfaceMember = visitor._getInterfaceMember(
            classNode,
            name,
            isSetter,
          );
          FunctionType? functionType;
          if (interfaceMember is Procedure) {
            // The member exists on `Object` but has a special function type
            // that we compute here.
            FunctionNode function = interfaceMember.function;
            assert(
              function.namedParameters.isEmpty,
              "Unexpected named parameters on $classNode member "
              "$interfaceMember.",
            );
            assert(
              function.typeParameters.isEmpty,
              "Unexpected type parameters on $classNode member "
              "$interfaceMember.",
            );
            functionType = new FunctionType(
              new DartTypeList.filledWithDynamic(
                function.positionalParameters.length,
              ),
              const NeverType.nonNullable(),
              Nullability.nonNullable,
            );
          }
          return new ObjectAccessTarget.never(
            member: interfaceMember,
            functionType: functionType,
          );
        case Nullability.nullable:
          // Never? is equivalent to Null.
          return visitor.findInterfaceMember(
            const NullType(),
            name,
            fileOffset,
            isSetter: isSetter,
          );
        // Coverage-ignore(suite): Not run.
        case Nullability.undetermined:
          return internalProblem(
            diag.internalProblemUnsupportedNullability.withArguments(
              nullability: "${receiverBound.nullability}",
              type: receiverBound,
            ),
            fileOffset,
            visitor.libraryBuilder.fileUri,
          );
      }
    } else if (receiverBound is RecordType && !isSetter) {
      String text = name.text;
      int? index = tryParseRecordPositionalGetterName(
        text,
        receiverBound.positional.length,
      );
      if (index != null) {
        DartType fieldType = receiverBound.positional[index];
        return hasNonObjectMemberAccess
            ? new RecordIndexTarget.nonNullable(receiverBound, fieldType, index)
            : new RecordIndexTarget.nullable(receiverBound, fieldType, index);
      }
      for (NamedType field in receiverBound.named) {
        if (field.name == text) {
          return hasNonObjectMemberAccess
              ? new RecordNameTarget.nonNullable(
                  receiverBound,
                  field.type,
                  field.name,
                )
              : new RecordNameTarget.nullable(
                  receiverBound,
                  field.type,
                  field.name,
                );
        }
      }
    } else if (receiverBound is ExtensionType) {
      ObjectAccessTarget? target = visitor._findExtensionTypeMember(
        receiverType,
        receiverBound,
        name,
        fileOffset,
        isSetter: isSetter,
        hasNonObjectMemberAccess: hasNonObjectMemberAccess,
      );
      if (target != null) {
        return target;
      }
    }

    ObjectAccessTarget? target;
    Member? interfaceMember = visitor._getInterfaceMember(
      classNode,
      name,
      isSetter,
    );
    if (interfaceMember != null) {
      target = new ObjectAccessTarget.interfaceMember(
        receiverType,
        interfaceMember,
        hasNonObjectMemberAccess: hasNonObjectMemberAccess,
      );
    } else if (receiverBound is DynamicType) {
      target = const ObjectAccessTarget.dynamic();
    } else if (receiverBound is InvalidType) {
      target = const ObjectAccessTarget.invalid();
    } else if (receiverBound is InterfaceType &&
        receiverBound.classNode == visitor.coreTypes.functionClass &&
        name == callName &&
        !isSetter) {
      target = hasNonObjectMemberAccess
          ? new ObjectAccessTarget.callFunction(receiverType)
          : new ObjectAccessTarget.nullableCallFunction(receiverType);
    } else {
      target = const ObjectAccessTarget.missing();
    }
    return target;
  }

  Name? _complementaryName;

  bool? _complementaryIsSetter;

  void _computeComplementaryNameAndKind() {
    if (_complementaryName == null) {
      Name otherName = name;
      bool otherIsSetter;
      if (name == indexGetName) {
        // [] must be checked against []=.
        otherName = indexSetName;
        otherIsSetter = false;
      } else if (name == indexSetName) {
        // []= must be checked against [].
        otherName = indexGetName;
        otherIsSetter = false;
      } else {
        otherName = name;
        otherIsSetter = !isSetter;
      }
      _complementaryName = otherName;
      _complementaryIsSetter = otherIsSetter;
    }
  }

  /// Returns `true` if this descriptor has a valid target for the complementary
  /// getter/setter access corresponding to this descriptor.
  bool hasComplementaryTarget(InferenceVisitorBase visitor) {
    _computeComplementaryNameAndKind();
    Name otherName = _complementaryName!;
    bool otherIsSetter = _complementaryIsSetter!;
    ObjectAccessTarget other = _findNonExtensionTargetInternal(
      visitor,
      otherName,
      isSetter: otherIsSetter,
    );
    switch (other.kind) {
      case ObjectAccessTargetKind.instanceMember:
      case ObjectAccessTargetKind.objectMember:
      case ObjectAccessTargetKind.superMember:
      case ObjectAccessTargetKind.callFunction:
      case ObjectAccessTargetKind.dynamic:
      case ObjectAccessTargetKind.never:
      case ObjectAccessTargetKind.invalid:
      case ObjectAccessTargetKind.ambiguous:
      case ObjectAccessTargetKind.recordIndexed:
      case ObjectAccessTargetKind.recordNamed:
      case ObjectAccessTargetKind.extensionTypeMember:
      case ObjectAccessTargetKind.extensionTypeRepresentation:
        return true;
      case ObjectAccessTargetKind.nullableInstanceMember:
      case ObjectAccessTargetKind.nullableCallFunction:
      case ObjectAccessTargetKind.extensionMember:
      case ObjectAccessTargetKind.nullableExtensionMember:
      case ObjectAccessTargetKind.missing:
      case ObjectAccessTargetKind.nullableRecordIndexed:
      case ObjectAccessTargetKind.nullableRecordNamed:
      case ObjectAccessTargetKind.nullableExtensionTypeMember:
      // Coverage-ignore(suite): Not run.
      case ObjectAccessTargetKind.nullableExtensionTypeRepresentation:
      // Coverage-ignore(suite): Not run.
      case ObjectAccessTargetKind.expressionEvaluationParameter:
        return false;
    }
  }
}

/// Data needed for the inference of a write to an instance property.
class PropertySetData {
  final Expression receiver;
  final DartType receiverType;
  final DartType writeContext;
  final ObjectAccessTarget target;

  new({
    required this.receiver,
    required this.receiverType,
    required this.writeContext,
    required this.target,
  });
}

/// Data needed for the inference of a write to an extension setter.
class ExtensionSetData {
  final Expression receiver;
  final DartType inferredReceiverType;
  final DartType valueType;
  final InternalNode valueNode;
  final DartTypeList extensionTypeArguments;
  final Procedure setter;

  new({
    required this.receiver,
    required this.inferredReceiverType,
    required this.valueType,
    required this.valueNode,
    required this.extensionTypeArguments,
    required this.setter,
  });
}

/// Data resulting from the inference of a regular for-in element.
class ForInData {
  final DeclaredVariable loopVariable;
  final Expression iterable;
  final ForInEncoding encoding;

  new({
    required this.loopVariable,
    required this.iterable,
    required this.encoding,
  });
}

/// Data resulting from the inference of a pattern in a for-in element.
class PatternForInData {
  final DeclaredVariable loopVariable;
  final Expression iterable;
  final PatternVariableDeclaration patternVariableDeclaration;

  new({
    required this.loopVariable,
    required this.iterable,
    required this.patternVariableDeclaration,
  });
}

class LocalFunctionResult {
  final DartType returnType;
  final List<PositionalParameter> positionalParameters;
  final List<NamedParameter> namedParameters;
  final Statement? body;
  final DartType? emittedValueType;

  new({
    required this.returnType,
    required this.positionalParameters,
    required this.namedParameters,
    required this.body,
    required this.emittedValueType,
  });

  FunctionType computeInferredType(InternalFunctionNode function) {
    return FunctionNode.computeFunctionTypeFromData(
      returnType: returnType,
      typeParameters: function.typeParameters,
      positionalParameters: positionalParameters,
      namedParameters: namedParameters,
      nullability: Nullability.nonNullable,
      requiredParameterCount: function.requiredParameterCount,
    );
  }

  FunctionNode computeFunctionNode({
    required InternalFunctionNode function,
    required Scope? scope,
    required List<VariableContext>? capturedContexts,
  }) {
    return extern.createFunctionNode(
      body,
      returnType: returnType,
      typeParameters: function.typeParameters,
      positionalParameters: positionalParameters,
      namedParameters: namedParameters,
      requiredParameterCount: function.requiredParameterCount,
      fileOffset: function.fileOffset,
      fileEndOffset: function.fileEndOffset,
      asyncMarker: function.asyncMarker,
      emittedValueType: emittedValueType,
      scope: scope,
      capturedContexts: capturedContexts,
    );
  }
}

abstract class ReturnContext {}

class StandardReturnContext implements ReturnContext {
  const new();
}

class AnonymousMethodReturnContext extends ReturnContext {
  final Variable resultVariable;
  final InternalLabeledStatement internalLabel;
  final LabeledStatement label;
  final List<DartType> returnTypes = [];
  final DartType typeContext;

  new({
    required this.resultVariable,
    required this.internalLabel,
    required this.label,
    required this.typeContext,
  });
}

class RedirectionTarget {
  final Member target;
  final List<DartType> typeArguments;

  new(this.target, this.typeArguments);
}

class NamedRecordResult({
  required final NamedExpression expression,
  required final DartType type,
});

class PatternForVariablesResult({
  required final List<VariableDeclaration> variables,
  required final List<VariableDeclaration> intermediateVariables,
  required final PatternVariableDeclaration patternVariableDeclaration,
});

typedef AssignabilityErrorTemplates =
    Template<
      Message Function({
        required DartType actualType,
        required DartType expectedType,
      })
    >;

/// Error templates used for reporting assignability errors of an expression
/// type against a context type.
class const AssignabilityErrors(
  /// The default template used for reporting an assignability error.
  final AssignabilityErrorTemplates regular, [

  /// If provided, [nullability] is used instead of [regular] when the
  /// expression type would be assignable if context type were nullable, unless
  /// the expression type is `Null` (or `Never?`, or a type parameter type
  /// bounded by one of these).
  final AssignabilityErrorTemplates? nullability,
]);

/// Error templates used for invalid assignments, like
///
///     m(String s) {
///       int i = s; // error
///     }
const AssignabilityErrors invalidAssignment = const AssignabilityErrors(
  diag.invalidAssignmentError,
);

/// Error templates used for invalid for in loop element types, like
///
///     m(List<String> list) {
///       for (int i in list) { // error }
///     }
const AssignabilityErrors forInLoopElementType = const AssignabilityErrors(
  diag.forInLoopElementTypeNotAssignable,
);

/// Error templates used for invalid for in loop iterable types, like
///
///     m(String s) {
///       for (var e in s) { // error }
///     }
const AssignabilityErrors forInLoopTypeNotIterable = const AssignabilityErrors(
  diag.forInLoopTypeNotIterable,
  diag.forInLoopTypeNotIterableNullability,
);

/// Error templates used for invalid return type, like
///
///     int m(String s) {
///       return s; // error
///     }
const AssignabilityErrors invalidReturn = const AssignabilityErrors(
  diag.invalidReturn,
);

/// Error templates used for invalid return type in async methods, like
///
///     Future<int> m(String s) async {
///       return s; // error
///     }
const AssignabilityErrors invalidReturnAsync = const AssignabilityErrors(
  diag.invalidReturnAsync,
);

/// Error templates used for argument types, like
///
///     m(String s) {
///       m(0); // error
///     }
const AssignabilityErrors argumentTypeNotAssignable = const AssignabilityErrors(
  diag.argumentTypeNotAssignable,
);
