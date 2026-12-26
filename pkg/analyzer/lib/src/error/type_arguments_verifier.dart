// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import "dart:math" as math;

import 'package:analyzer/dart/analysis/analysis_options.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/element/type_algebra.dart';
import 'package:analyzer/src/dart/element/type_system.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart'
    show DiagnosticMessage, DiagnosticMessageImpl;
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/codes.dart';
import 'package:analyzer/src/error/listener.dart';

typedef ExpectedTypeArgumentsDiagnosticCode =
    DiagnosticWithArguments<LocatableDiagnostic Function({required int count})>;

typedef InvalidTypeArgumentDiagnosticCode =
    DiagnosticWithArguments<
      LocatableDiagnostic Function({required String typeParameter})
    >;

class TypeArgumentsVerifier {
  final AnalysisOptions _options;
  final LibraryElement _libraryElement;
  final DiagnosticReporter _diagnosticReporter;

  new(this._options, this._libraryElement, this._diagnosticReporter);

  TypeSystemImpl get _typeSystem =>
      _libraryElement.typeSystem as TypeSystemImpl;

  void checkCallInvocation(CallInvocation node) {
    var functionType = switch (node.resolution) {
      ExecutableInvocationResolution(:var element) => element.type,
      _ => switch (node.receiver) {
        Expression(:var staticType) => staticType,
        _ => null,
      },
    };
    _checkInvocationTypeArguments(
      node.typeArguments?.arguments,
      functionType,
      switch (node.resolution) {
        StaticInvocationResolution(:var invokeType) => invokeType,
        _ => null,
      },
    );
  }

  /// Checks the type arguments written in [node], such as `A<int>` in
  /// `A<int>.named()`, against the bounds of the type parameters of `A`.
  ///
  /// This doesn't use the constructed type. If `A` is a type alias or an
  /// extension, the type arguments of the constructed type are for the aliased
  /// or the extended class.
  ///
  /// Inferred type arguments are not checked here: the inference reports when
  /// it can't satisfy the bounds.
  ///
  /// If `A` is a type alias, its declaration can also have type arguments that
  /// don't satisfy the bounds, see [_checkAliasedTypeOfConstructor].
  void checkConstructorQualifier(ConstructorQualifierImpl node) {
    _checkAliasedTypeOfConstructor(node);

    var typeArgumentList = node.typeArguments;
    if (typeArgumentList == null) return;

    List<TypeParameterElementImpl> typeParameters;
    switch (node.element) {
      case InterfaceElementImpl element:
        typeParameters = element.typeParameters;
      case ExtensionElementImpl element:
        if (!_libraryElement.featureSet.isEnabled(Feature.static_extensions)) {
          return;
        }
        typeParameters = element.typeParameters;
      case TypeAliasElementImpl element:
        typeParameters = element.typeParameters;
      default:
        return;
    }

    // The wrong number of type arguments is already reported.
    var arguments = typeArgumentList.arguments;
    if (arguments.length != typeParameters.length) return;

    var typeArguments = [for (var argument in arguments) argument.typeOrThrow];
    var substitution = Substitution.fromPairs2(typeParameters, typeArguments);
    for (var i = 0; i < typeArguments.length; i++) {
      var typeArgument = typeArguments[i];

      if (typeArgument is FunctionTypeImpl &&
          typeArgument.typeParameters.isNotEmpty &&
          !_libraryElement.featureSet.isEnabled(Feature.generic_metadata)) {
        _diagnosticReporter.report(
          diag.genericFunctionTypeCannotBeTypeArgument.at(arguments[i]),
        );
        continue;
      }

      var typeParameterName = typeParameters[i].name;
      var bound = typeParameters[i].bound;
      if (typeParameterName == null || bound == null) continue;

      bound = substitution.substituteType(bound);
      if (!_typeSystem.isSubtypeOf(typeArgument, bound)) {
        _diagnosticReporter.report(
          diag.typeArgumentNotMatchingBounds
              .withArguments(
                nonConformingType: typeArgument,
                typeParameterName: typeParameterName,
                bound: bound,
              )
              .at(arguments[i]),
        );
      }
    }
  }

  void checkEnumConstantDeclaration(EnumConstantDeclaration2Impl node) {
    var constructorElement = node.constructorElement;
    if (constructorElement == null) {
      return;
    }

    var enumElement = constructorElement.enclosingElement2;
    var typeParameters = enumElement.typeParameters;

    for (var typeParameter in typeParameters) {
      if (typeParameter.name == null) {
        return;
      }
    }

    var typeArgumentList = node.arguments?.typeArguments;
    var typeArgumentNodes = typeArgumentList?.arguments;
    if (typeArgumentList != null &&
        typeArgumentNodes != null &&
        typeArgumentNodes.length != typeParameters.length) {
      _diagnosticReporter.report(
        diag.wrongNumberOfTypeArgumentsEnum
            .withArguments(
              typeParameterCount: typeParameters.length,
              typeArgumentCount: typeArgumentNodes.length,
            )
            .at(typeArgumentList),
      );
    }

    if (typeParameters.isEmpty) {
      return;
    }

    var enumType = constructorElement.returnType2;
    if (enumType is! InterfaceTypeImpl) {
      return;
    }

    // Check that type arguments are regular-bounded.
    var typeArguments = enumType.typeArguments;
    var substitution = Substitution.fromPairs2(typeParameters, typeArguments);
    for (var i = 0; i < typeArguments.length; i++) {
      var typeParameter = typeParameters[i];
      var typeArgument = typeArguments[i];

      var bound = typeParameter.bound;
      if (bound == null) {
        continue;
      }

      bound = substitution.substituteType(bound);

      if (!_typeSystem.isSubtypeOf(typeArgument, bound)) {
        var errorTarget = typeArgumentNodes?[i] ?? node.name;
        _diagnosticReporter.report(
          diag.typeArgumentNotMatchingBounds
              .withArguments(
                nonConformingType: typeArgument,
                typeParameterName: typeParameter.name!,
                bound: bound,
              )
              .at(errorTarget),
        );
      }
    }
  }

  void checkFunctionInstantiation(FunctionInstantiation node) {
    _checkInvocationTypeArguments(
      node.typeArguments.arguments,
      node.operand.staticType,
      node.staticType,
    );
  }

  void checkFunctionInvocation(FunctionInvocation node) {
    var functionType = switch (node.resolution) {
      ExecutableInvocationResolution(:var element) => element.type,
      InvalidInvocationResolution(
        recovery: ExecutableInvocationResolution(:var element),
      ) =>
        element.type,
      _ => null,
    };
    var invokeType = switch (node.resolution) {
      StaticInvocationResolution(:var invokeType) => invokeType,
      InvalidInvocationResolution(
        recovery: StaticInvocationResolution(:var invokeType),
      ) =>
        invokeType,
      _ => null,
    };
    _checkInvocationTypeArguments(
      node.typeArguments?.arguments,
      functionType,
      invokeType,
    );
  }

  void checkListLiteral(ListLiteral node) {
    var typeArguments = node.typeArguments;
    if (typeArguments != null) {
      if (node.isConst) {
        for (var argument in typeArguments.arguments) {
          _checkTypeArgumentConst(
            argument,
            diag.invalidTypeArgumentInConstList,
          );
        }
      }
      _checkTypeArgumentCount(
        typeArguments,
        1,
        diag.expectedOneListTypeArguments,
      );
    }
  }

  void checkMapLiteral(SetOrMapLiteral node) {
    var typeArguments = node.typeArguments;
    if (typeArguments != null) {
      if (node.isConst) {
        for (var argument in typeArguments.arguments) {
          _checkTypeArgumentConst(argument, diag.invalidTypeArgumentInConstMap);
        }
      }
      _checkTypeArgumentCount(
        typeArguments,
        2,
        diag.expectedTwoMapTypeArguments,
      );
    }
  }

  void checkNamedType(NamedTypeImpl node) {
    _checkForTypeArgumentNotMatchingBounds(
      node: node,
      type: node.type,
      explicitTypeArguments: node.typeArguments,
      allowSuperBoundedTypes: _shouldAllowSuperBoundedTypes(node),
    );
    _checkForRawTypeName(node);
  }

  void checkSetLiteral(SetOrMapLiteral node) {
    var typeArguments = node.typeArguments;
    if (typeArguments != null) {
      if (node.isConst) {
        for (var argument in typeArguments.arguments) {
          _checkTypeArgumentConst(argument, diag.invalidTypeArgumentInConstSet);
        }
      }
      _checkTypeArgumentCount(
        typeArguments,
        1,
        diag.expectedOneSetTypeArguments,
      );
    }
  }

  /// Checks the type that the type alias named by [node] declares.
  ///
  /// With `typedef Id<T> = T`, the declaration `typedef X = Id<A<dynamic>>` is
  /// valid when `A<dynamic>` is super-bounded. But a constructor can't create
  /// an instance of such a type, so `X()` is an error.
  void _checkAliasedTypeOfConstructor(ConstructorQualifierImpl node) {
    var element = node.element;
    if (element is! TypeAliasElementImpl || element.hasSelfReference) return;

    var aliasedType = element.aliasedType;
    if (aliasedType is! InterfaceTypeImpl) return;

    var typeParameters = aliasedType.element.typeParameters;
    var typeArguments = aliasedType.typeArguments;
    var substitution = Substitution.fromPairs2(typeParameters, typeArguments);
    for (var i = 0; i < typeArguments.length; i++) {
      var typeParameterName = typeParameters[i].name;
      var bound = typeParameters[i].bound;
      if (typeParameterName == null || bound == null) continue;

      bound = substitution.substituteType(bound);
      if (!_typeSystem.isSubtypeOf(typeArguments[i], bound)) {
        _diagnosticReporter.report(
          diag.typeArgumentNotMatchingBounds
              .withArguments(
                nonConformingType: typeArguments[i],
                typeParameterName: typeParameterName,
                bound: bound,
              )
              .at(node),
        );
      }
    }
  }

  /// Checks a type annotation for a raw generic type, and reports the
  /// appropriate diagnostic if [AnalysisOptions.strictRawTypes] is set.
  ///
  /// This checks if [node] refers to a generic type and does not have explicit
  /// or inferred type arguments. When that happens, it reports diagnostic code
  /// [diag.strictRawType].
  void _checkForRawTypeName(NamedType node) {
    AstNode parentEscapingTypeArguments(NamedType node) {
      var parent = node.parent2!;
      while (parent is TypeArgumentList || parent is NamedType) {
        var grandparent = parent.parent2;
        if (grandparent == null) {
          return parent;
        }
        parent = grandparent;
      }
      return parent;
    }

    if (!_options.strictRawTypes) return;
    if (node.typeArguments != null) {
      // Type has explicit type arguments.
      return;
    }
    var type = node.typeOrThrow;
    if (_isMissingTypeArguments(node, type, node.element)) {
      AstNode unwrappedParent = parentEscapingTypeArguments(node);
      if (unwrappedParent is AsExpression ||
          unwrappedParent is CastPattern ||
          unwrappedParent is IsExpression ||
          unwrappedParent is ObjectPattern ||
          unwrappedParent is TypeLiteral) {
        // Do not report a "Strict raw type" warning in this case; too noisy.
        // See https://github.com/dart-lang/language/blob/master/resources/type-system/strict-raw-types.md#conditions-for-a-raw-type-hint
      } else {
        _diagnosticReporter.report(
          diag.strictRawType.withArguments(type: type).at(node),
        );
      }
    }
  }

  /// Verify that the type arguments in the type reference are all within
  /// their bounds.
  void _checkForTypeArgumentNotMatchingBounds({
    required AstNode node,
    required TypeImpl? type,
    required TypeArgumentList? explicitTypeArguments,
    required bool allowSuperBoundedTypes,
  }) {
    if (type == null) {
      return;
    }

    List<TypeParameterElementImpl> typeParameters;
    String? elementName;
    List<TypeImpl> typeArguments;
    var alias = type.alias;
    if (alias != null) {
      elementName = alias.element.name;
      typeParameters = alias.element.typeParameters;
      typeArguments = alias.typeArguments;
    } else if (type is InterfaceTypeImpl) {
      elementName = type.element.name;
      typeParameters = type.element.typeParameters;
      typeArguments = type.typeArguments;
    } else {
      return;
    }

    if (elementName == null) {
      return;
    }

    if (typeParameters.isEmpty) {
      return;
    }

    // Check for regular-bounded.
    List<_TypeArgumentIssue>? issues;
    var substitution = Substitution.fromPairs2(typeParameters, typeArguments);
    for (var i = 0; i < typeArguments.length; i++) {
      var typeParameter = typeParameters[i];
      var typeParameterName = typeParameter.name;
      if (typeParameterName == null) {
        return;
      }

      var typeArgument = typeArguments[i];

      if (typeArgument is FunctionTypeImpl &&
          typeArgument.typeParameters.isNotEmpty) {
        if (!_libraryElement.featureSet.isEnabled(Feature.generic_metadata)) {
          _diagnosticReporter.report(
            diag.genericFunctionTypeCannotBeTypeArgument.at(
              _typeArgumentErrorNode(node, explicitTypeArguments, i),
            ),
          );
          continue;
        }
      }

      var bound = typeParameter.bound;
      if (bound == null) {
        continue;
      }

      bound = substitution.substituteType(bound);

      if (!_typeSystem.isSubtypeOf(typeArgument, bound)) {
        issues ??= <_TypeArgumentIssue>[];
        issues.add(
          _TypeArgumentIssue(
            i,
            typeParameter,
            typeParameterName,
            bound,
            typeArgument,
          ),
        );
      }
    }

    // If regular-bounded, we are done.
    if (issues == null) {
      return;
    }

    List<DiagnosticMessage> buildContextMessages({
      List<DartType>? invertedTypeArguments,
    }) {
      var messages = <DiagnosticMessage>[];

      void addMessage(String message) {
        messages.add(
          DiagnosticMessageImpl(
            filePath: _diagnosticReporter.source.fullName,
            length: node.length,
            message: message,
            offset: node.offset,
            url: null,
          ),
        );
      }

      String typeArgumentsToString(List<DartType> typeArguments) {
        return typeArguments.map((e) => e.getDisplayString()).join(', ');
      }

      if (explicitTypeArguments == null) {
        var typeStr = '$elementName<${typeArgumentsToString(typeArguments)}>';
        addMessage(
          "The raw type was instantiated as '$typeStr', "
          "and is not regular-bounded.",
        );
      }

      if (invertedTypeArguments != null) {
        var invertedTypeStr =
            '$elementName<${typeArgumentsToString(invertedTypeArguments)}>';
        addMessage(
          "The inverted type '$invertedTypeStr' is also not regular-bounded, "
          "so the type is not well-bounded.",
        );
      }

      return messages;
    }

    // If not allowed to be super-bounded, report issues.
    if (!allowSuperBoundedTypes) {
      for (var issue in issues) {
        _diagnosticReporter.report(
          diag.typeArgumentNotMatchingBounds
              .withArguments(
                nonConformingType: issue.argument,
                typeParameterName: issue.parameterName,
                bound: issue.parameterBound,
              )
              .withContextMessages(buildContextMessages())
              .at(
                _typeArgumentErrorNode(
                  node,
                  explicitTypeArguments,
                  issue.index,
                ),
              ),
        );
      }
      return;
    }

    // Prepare type arguments for checking for super-bounded.
    var invertedType = _typeSystem.replaceTopAndBottom(type);
    List<TypeImpl> invertedTypeArguments;
    var invertedAlias = invertedType.alias;
    if (invertedAlias != null) {
      invertedTypeArguments = invertedAlias.typeArguments;
    } else if (invertedType is InterfaceTypeImpl) {
      invertedTypeArguments = invertedType.typeArguments;
    } else {
      return;
    }

    // Check for super-bounded.
    var invertedSubstitution = Substitution.fromPairs2(
      typeParameters,
      invertedTypeArguments,
    );
    for (var i = 0; i < invertedTypeArguments.length; i++) {
      var typeParameter = typeParameters[i];
      var typeParameterName = typeParameter.name;
      if (typeParameterName == null) {
        return;
      }

      var typeArgument = invertedTypeArguments[i];

      var bound = typeParameter.bound;
      if (bound == null) {
        continue;
      }

      bound = invertedSubstitution.substituteType(bound);

      if (!_typeSystem.isSubtypeOf(typeArgument, bound)) {
        _diagnosticReporter.report(
          diag.typeArgumentNotMatchingBounds
              .withArguments(
                nonConformingType: typeArgument,
                typeParameterName: typeParameterName,
                bound: bound,
              )
              .withContextMessages(
                buildContextMessages(
                  invertedTypeArguments: invertedTypeArguments,
                ),
              )
              .at(_typeArgumentErrorNode(node, explicitTypeArguments, i)),
        );
      }
    }
  }

  /// Verify that each type argument in [typeArgumentList] is within its bounds,
  /// as defined by [genericType].
  void _checkInvocationTypeArguments(
    List<TypeAnnotation>? typeArgumentList,
    DartType? genericType,
    DartType? instantiatedType,
  ) {
    if (typeArgumentList == null) {
      return;
    }

    if (genericType is! FunctionType || instantiatedType is! FunctionType) {
      return;
    }

    var fnTypeParams = genericType.typeParameters;
    var typeArgs = typeArgumentList.map((t) => t.typeOrThrow).toList();

    // If the amount mismatches, clean up the lists to be substitutable. The
    // mismatch in size is reported elsewhere, but we must successfully
    // perform substitution to validate bounds on mismatched lists.
    var providedLength = math.min(typeArgs.length, fnTypeParams.length);
    fnTypeParams = fnTypeParams.sublist(0, providedLength);
    typeArgs = typeArgs.sublist(0, providedLength);

    for (int i = 0; i < providedLength; i++) {
      // Check the `extends` clause for the type parameter, if any.
      //
      // Also substitute to handle cases like this:
      //
      //     <TFrom, TTo extends TFrom>
      //     <TFrom, TTo extends Iterable<TFrom>>
      //     <T extends Cloneable<T>>
      //
      var argType = typeArgs[i];

      if (argType is FunctionTypeImpl && argType.typeParameters.isNotEmpty) {
        if (!_libraryElement.featureSet.isEnabled(Feature.generic_metadata)) {
          _diagnosticReporter.report(
            diag.genericFunctionTypeCannotBeTypeArgument.at(
              typeArgumentList[i],
            ),
          );
          continue;
        }
      }

      var fnTypeParam = fnTypeParams[i];
      var fnTypeParamName = fnTypeParam.name;
      if (fnTypeParamName == null) {
        continue;
      }

      var rawBound = fnTypeParam.bound;
      if (rawBound == null) {
        continue;
      }

      var substitution = Substitution.fromPairs2(fnTypeParams, typeArgs);
      var bound = substitution.substituteType(rawBound);
      if (!_typeSystem.isSubtypeOf(argType, bound)) {
        _diagnosticReporter.report(
          diag.typeArgumentNotMatchingBounds
              .withArguments(
                nonConformingType: argType,
                typeParameterName: fnTypeParamName,
                bound: bound,
              )
              .at(typeArgumentList[i]),
        );
      }
    }
  }

  /// Checks whether the given [typeAnnotation] contains a type parameter.
  ///
  /// The [diagnosticCode] is either
  /// [diag.invalidTypeArgumentInConstList],
  /// [diag.invalidTypeArgumentInConstMap], or
  /// [diag.invalidTypeArgumentInConstSet].
  void _checkTypeArgumentConst(
    TypeAnnotation typeAnnotation,
    InvalidTypeArgumentDiagnosticCode diagnosticCode,
  ) {
    switch (typeAnnotation) {
      case NamedType(:var type, :var typeArguments):
        if (type is TypeParameterType) {
          _diagnosticReporter.report(
            diagnosticCode
                .withArguments(typeParameter: typeAnnotation.name.lexeme)
                .at(typeAnnotation),
          );
        } else if (typeArguments != null) {
          for (var argument in typeArguments.arguments) {
            _checkTypeArgumentConst(argument, diagnosticCode);
          }
        }
      case GenericFunctionType(:var returnType, :var parameters):
        for (var parameter in parameters.allFormalParameters) {
          if (parameter case RegularFormalParameter(
            functionTypedSuffix: null,
            type: var typeAnnotation?,
          )) {
            if (typeAnnotation case TypeAnnotation(:TypeParameterType type)) {
              _diagnosticReporter.report(
                diagnosticCode
                    .withArguments(typeParameter: type.getDisplayString())
                    .at(typeAnnotation),
              );
            } else {
              _checkTypeArgumentConst(typeAnnotation, diagnosticCode);
            }
          }
          // `parameter` cannot legally be a function-typed, field, or super
          // formal parameter.
        }
        if (returnType case TypeAnnotation(:var type)) {
          if (type is TypeParameterType) {
            _diagnosticReporter.report(
              diagnosticCode
                  .withArguments(typeParameter: type.getDisplayString())
                  .at(returnType),
            );
          } else {
            _checkTypeArgumentConst(returnType, diagnosticCode);
          }
        }
      case RecordTypeAnnotation(:var fields):
        for (var field in fields) {
          var typeAnnotation = field.type;
          if (typeAnnotation case TypeAnnotation(:TypeParameterType type)) {
            _diagnosticReporter.report(
              diagnosticCode
                  .withArguments(typeParameter: type.getDisplayString())
                  .at(typeAnnotation),
            );
          } else {
            _checkTypeArgumentConst(typeAnnotation, diagnosticCode);
          }
        }
    }
  }

  /// Verifies that the given list of [typeArguments] contains exactly the
  /// [expectedCount] of elements, reporting an error with the [code] if not.
  void _checkTypeArgumentCount(
    TypeArgumentList typeArguments,
    int expectedCount,
    ExpectedTypeArgumentsDiagnosticCode code,
  ) {
    int actualCount = typeArguments.arguments.length;
    if (actualCount != expectedCount) {
      _diagnosticReporter.report(
        code.withArguments(count: actualCount).at(typeArguments),
      );
    }
  }

  /// Given a [node] without type arguments that refers to [element], issues
  /// an error if [type] is a generic type, and the type arguments were not
  /// supplied from inference or a non-dynamic default instantiation.
  ///
  /// This function is used by other node-specific type checking functions, and
  /// should only be called when [node] has no explicit `typeArguments`.
  ///
  /// This function will return false if either of the following are true:
  ///
  /// - [type] does not have any `dynamic` type arguments.
  /// - the element is marked with `@optionalTypeArgs` from "package:meta".
  bool _isMissingTypeArguments(AstNode node, DartType type, Element? element) {
    if (element == null) {
      return false;
    }

    List<DartType> typeArguments;
    var alias = type.alias;
    if (alias != null) {
      typeArguments = alias.typeArguments;
    } else if (type is InterfaceType) {
      typeArguments = type.typeArguments;
    } else {
      return false;
    }

    // Check if this type has type arguments and at least one is dynamic.
    // If so, we may need to issue a strict-raw-types warning.
    if (typeArguments.any((t) => t is DynamicType)) {
      if (element.metadata.hasOptionalTypeArgs) {
        return false;
      }
      return true;
    }
    return false;
  }

  /// Determines if the given [namedType] occurs in a context where
  /// super-bounded types are allowed.
  bool _shouldAllowSuperBoundedTypes(NamedType namedType) {
    switch (namedType.parent2) {
      case ClassTypeAlias2 _:
      case ExtendsClause _:
      case GenericTypeAlias2 _:
      case ImplementsClause _:
      case MixinOnClause _:
      case WithClause _:
        return false;
    }

    if (namedType.type?.element is ExtensionTypeElement) {
      return false;
    }

    return true;
  }

  /// Return the type arguments at [index] from [node], or the [node] itself.
  static AstNode _typeArgumentErrorNode(
    AstNode node,
    TypeArgumentList? typeArgumentList,
    int index,
  ) {
    var typeArguments = typeArgumentList?.arguments;
    if (typeArguments != null && index < typeArguments.length) {
      return typeArguments[index];
    }
    return node;
  }
}

class _TypeArgumentIssue {
  /// The index for type argument within the passed type arguments.
  final int index;

  /// The type parameter with the bound that was violated.
  final TypeParameterElement parameter;

  /// The non-null name of the [parameter].
  final String parameterName;

  /// The substituted bound of the [parameter].
  final DartType parameterBound;

  /// The type argument that violated the [parameterBound].
  final DartType argument;

  new(
    this.index,
    this.parameter,
    this.parameterName,
    this.parameterBound,
    this.argument,
  );

  @override
  String toString() {
    return 'TypeArgumentIssue(index=$index, parameter=$parameter, '
        'parameterBound=$parameterBound, argument=$argument)';
  }
}
