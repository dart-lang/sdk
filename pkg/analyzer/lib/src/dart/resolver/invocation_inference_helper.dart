// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/base/syntactic_entity.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/member.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/element/type_algebra.dart';
import 'package:analyzer/src/dart/element/type_constraint_gatherer.dart';
import 'package:analyzer/src/dart/element/type_system.dart';
import 'package:analyzer/src/dart/resolver/static_extension_resolver.dart';
import 'package:analyzer/src/dart/resolver/static_namespace.dart';
import 'package:analyzer/src/dart/resolver/type_analyzer.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/listener.dart';
import 'package:analyzer/src/generated/inference_log.dart';

/// Information about a constructor element to instantiate.
///
/// If the target is a [ClassElement], the [element] is a raw
/// [ConstructorElement] from the class, and [typeParameters] are the
/// type parameters of the class.
///
/// If the target is a [TypeAliasElement] with an [InterfaceType] as the
/// aliased type, the [element] is a [SubstitutedConstructorElementImpl] created from the
/// [ConstructorElement] of the corresponding class, and substituting
/// the class type parameters with the type arguments specified in the alias,
/// explicit types or the type parameters of the alias. The [typeParameters]
/// are the type parameters of the alias.
class ConstructorElementToInfer {
  /// The type parameters used in [element].
  final List<TypeParameterElementImpl> typeParameters;

  /// The element, might be [SubstitutedConstructorElementImpl].
  final InternalConstructorElement element;

  new(this.typeParameters, this.element);

  /// Return the equivalent generic function type that we could use to
  /// forward to the constructor, or for a non-generic type simply returns
  /// the constructor type.
  ///
  /// For example given the type `class C<T> { C(T arg); }`, the generic
  /// function type is `<T>(T) -> C<T>`.
  FunctionType get asType {
    return typeParameters.isEmpty
        ? element.type
        : FunctionTypeImpl(
            typeParameters: typeParameters,
            formalParameters: element.formalParameters,
            returnType: element.returnType2,
            nullabilitySuffix: NullabilitySuffix.none,
          );
  }

  /// The same constructor, with nothing to infer, because an error was already
  /// reported for it.
  ConstructorElementToInfer get withInvalidTypeArguments {
    return ConstructorElementToInfer(
      const [],
      instantiate(List.filled(typeParameters.length, InvalidTypeImpl.instance)),
    );
  }

  /// Returns the [element] with the [typeArguments] applied, which correspond
  /// to the [typeParameters].
  InternalConstructorElement instantiate(List<DartType> typeArguments) {
    return element.substitute(
      Substitution.fromPairs2(typeParameters, typeArguments),
    );
  }

  /// Returns the [element] with the type arguments that are written as
  /// [typeArguments].
  InternalConstructorElement instantiateWithWritten(
    TypeArgumentListImpl typeArguments,
  ) {
    // The wrong number of type arguments is already reported.
    if (typeArguments.arguments.length != typeParameters.length) {
      return withInvalidTypeArguments.element;
    }

    return instantiate([
      for (var typeArgument in typeArguments.arguments)
        typeArgument.typeOrThrow,
    ]);
  }
}

class InvocationInferenceHelper {
  final TypeAnalyzer _typeAnalyzer;
  final DiagnosticReporter _diagnosticReporter;
  final TypeSystemImpl _typeSystem;
  final bool _genericMetadataIsEnabled;
  final TypeConstraintGenerationDataForTesting? dataForTesting;

  new({
    required TypeAnalyzer typeAnalyzer,
    required this._diagnosticReporter,
    required this._typeSystem,
    required this.dataForTesting,
  }) : _typeAnalyzer = typeAnalyzer,
       _genericMetadataIsEnabled = typeAnalyzer.definingLibrary.featureSet
           .isEnabled(Feature.generic_metadata);

  /// Checks that the [constructor] of an extension, with the type arguments
  /// that were inferred for `C<int>.named`, creates a subtype of `C<int>`,
  /// which is the [extendedType]. Returns whether it does.
  bool checkExtensionConstructorReturnType(
    SyntacticEntity errorEntity, {
    required InternalConstructorElement constructor,
    required TypeImpl extendedType,
  }) {
    var returnType = constructor.returnType2;
    if (_typeSystem.isSubtypeOf(returnType, extendedType)) return true;

    _diagnosticReporter.report(
      diag.extensionConstructorInvalidReturnType
          .withArguments(actualType: returnType, expectedType: extendedType)
          .at(errorEntity),
    );
    return false;
  }

  /// If the constructor referenced by the [constructorName] is generic,
  /// and the [constructorName] does not have explicit type arguments,
  /// return the element and type parameters to infer. Otherwise return `null`.
  ConstructorElementToInfer? constructorElementToInfer({
    required Element? typeElement,
    required Token? constructorName,
    required LibraryElementImpl definingLibrary,
  }) {
    List<TypeParameterElementImpl> typeParameters;
    InternalConstructorElement? rawElement;

    switch (typeElement) {
      case InterfaceElementImpl():
        typeParameters = typeElement.typeParameters;
        if (constructorName == null) {
          rawElement = typeElement.unnamedConstructor;
        } else {
          rawElement = typeElement.getNamedConstructor(constructorName.lexeme);
        }
      case ExtensionElementImpl():
        if (!definingLibrary.featureSet.isEnabled(Feature.static_extensions)) {
          return null;
        }
        // `E()` is not a constructor invocation.
        if (constructorName == null) return null;
        typeParameters = typeElement.typeParameters;
        rawElement = typeElement.getNamedConstructor(constructorName.lexeme);
      case TypeAliasElementImpl():
        typeParameters = typeElement.typeParameters;
        var aliasedType = typeElement.aliasedType;
        if (aliasedType is InterfaceTypeImpl) {
          rawElement = aliasedType.lookUpConstructor(
            constructorName?.lexeme,
            definingLibrary,
          );
        }
      default:
        return null;
    }

    if (rawElement == null) return null;
    if (!rawElement.isAccessibleIn(definingLibrary)) return null;

    return ConstructorElementToInfer(typeParameters, rawElement);
  }

  /// Returns the constructor of an extension that is denoted by `C.named`,
  /// where [typeElement] is `C`, a class, enum, mixin, or extension type, or a
  /// type alias of one, that doesn't declare the constructor [constructorName]
  /// itself.
  ///
  /// The type parameters to infer are those of the extension.
  ConstructorElementToInfer? extensionConstructorToInfer({
    required Element? typeElement,
    required Token? constructorName,
  }) {
    var namespace = StaticNamespace.of(typeElement);
    if (namespace is! InterfaceStaticNamespace) return null;

    var result = _typeAnalyzer.staticExtensionResolver.lookupConstructor(
      namespace.onDeclaration,
      constructorName?.lexeme ?? 'new',
    );
    if (result case FoundStaticExtensionResult(element: var constructor)) {
      return ConstructorElementToInfer(
        constructor.enclosingElement2.typeParameters,
        constructor,
      );
    }
    return null;
  }

  /// Infers type arguments for the [typeParameters] of an extension, so that its
  /// constructor, which creates the [declaredReturnType], creates a subtype of
  /// the [returnType].
  ({
    List<TypeImpl> typeArguments,
    bool hasErrorReported,
    bool hasUnknownTypeArguments,
  })
  inferFromReturnType(
    AstNodeImpl node, {
    required List<TypeParameterElementImpl> typeParameters,
    required TypeImpl declaredReturnType,
    required TypeImpl returnType,
  }) {
    var fresh = getFreshTypeParameters(typeParameters);
    declaredReturnType = fresh.substitute(declaredReturnType);
    inferenceLogWriter?.enterGenericInference(
      fresh.freshTypeParameters,
      declaredReturnType,
    );
    var inferrer = _typeSystem.setupGenericTypeInference(
      typeParameters: fresh.freshTypeParameters,
      declaredReturnType: declaredReturnType,
      contextReturnType: returnType,
      diagnosticReporter: _diagnosticReporter,
      errorEntity: node,
      genericMetadataIsEnabled: _genericMetadataIsEnabled,
      inferenceUsingBoundsIsEnabled:
          _typeAnalyzer.inferenceUsingBoundsIsEnabled,
      strictCasts: _typeAnalyzer.analysisOptions.strictCasts,
      typeSystemOperations: _typeAnalyzer.flowAnalysis.typeOperations,
      dataForTesting: dataForTesting,
      nodeForTesting: node,
    );
    return (
      typeArguments: inferrer.chooseFinalTypes(),
      hasErrorReported: inferrer.hasErrorReported,
      hasUnknownTypeArguments: inferrer.hasUnknownTypeArguments,
    );
  }

  /// Given an uninstantiated generic function type [tearOffType] of the
  /// tear-off [expression], try to infer the instantiated generic function
  /// type from the surrounding context.
  ///
  /// The inferred type arguments are passed to [recordTypeArguments].
  DartType inferTearOff(
    ExpressionImpl expression,
    DartType tearOffType, {
    required DartType contextType,
    void Function(List<TypeImpl>)? recordTypeArguments,
  }) {
    if (contextType is FunctionTypeImpl && tearOffType is FunctionTypeImpl) {
      var typeArguments = _typeSystem.inferFunctionTypeInstantiation(
        contextType,
        tearOffType,
        diagnosticReporter: _diagnosticReporter,
        expression: expression,
        genericMetadataIsEnabled: _genericMetadataIsEnabled,
        inferenceUsingBoundsIsEnabled:
            _typeAnalyzer.inferenceUsingBoundsIsEnabled,
        strictInference: _typeAnalyzer.analysisOptions.strictInference,
        strictCasts: _typeAnalyzer.analysisOptions.strictCasts,
        typeSystemOperations: _typeAnalyzer.flowAnalysis.typeOperations,
        dataForTesting: dataForTesting,
        nodeForTesting: expression,
      );
      recordTypeArguments?.call(typeArguments);
      if (typeArguments.isNotEmpty) {
        return tearOffType.instantiate(typeArguments);
      }
    }
    return tearOffType;
  }

  /// Reports `X.named`, where [qualifier] is a generic type alias without type
  /// arguments, and an extension declares the [constructor]. Returns whether
  /// this is the case.
  ///
  /// With `typedef X<T> = C<T, int>` the specification doesn't say how to infer
  /// `T`, see https://github.com/dart-lang/language/issues/4853 for invocations
  /// and redirections, and https://github.com/dart-lang/language/issues/4885
  /// for tear-offs. A proper rename is the same as `C`, so it is not reported.
  bool reportTypeAliasNotInferred(
    SyntacticEntity errorEntity, {
    required ConstructorQualifierImpl qualifier,
    required InternalConstructorElement constructor,
  }) {
    var typeAlias = qualifier.element;
    if (typeAlias is! TypeAliasElementImpl) return false;
    if (typeAlias.typeParameters.isEmpty) return false;
    if (typeAlias.isProperRename) return false;
    if (qualifier.typeArguments != null) return false;

    _diagnosticReporter.report(
      diag.extensionConstructorTypeAliasNotInferred
          .withArguments(
            typeAliasName: typeAlias.displayName,
            constructorName: constructor.name!,
          )
          .at(errorEntity),
    );
    return true;
  }

  /// Returns the type that [qualifier] specifies with its type arguments, as
  /// `C<int>`, or `X` with `typedef X = C<int>`, or `null` if it is raw.
  ///
  /// The caller must first check [reportTypeAliasNotInferred].
  InterfaceTypeImpl? specifiedType(ConstructorQualifierImpl qualifier) {
    var element = qualifier.element;
    if (qualifier.typeArguments == null) {
      if (element is! TypeAliasElementImpl) return null;
      // A proper rename, as `typedef X<T> = C<T>`, is the same as `C`.
      if (element.isProperRename) return null;
    }

    var type = qualifier.type;
    if (type is! InterfaceTypeImpl) return null;
    // The type of `X.named()` is `C<int>`, without the type alias.
    return type.element.instantiateImpl(
      typeArguments: type.typeArguments,
      nullabilitySuffix: NullabilitySuffix.none,
    );
  }

  /// Moves inference instrumentation when resolution replaces an AST node.
  void transferTestData(AstNodeImpl from, AstNodeImpl to) {
    var dataForTesting = this.dataForTesting;
    if (dataForTesting == null) {
      return;
    }
    var constraints = dataForTesting.generatedTypeConstraints.remove(from);
    if (constraints != null) {
      dataForTesting.generatedTypeConstraints[to] = constraints;
    }
  }
}
