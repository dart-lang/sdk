// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/listener.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/member.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/element/type_algebra.dart';
import 'package:analyzer/src/dart/element/type_constraint_gatherer.dart';
import 'package:analyzer/src/dart/element/type_system.dart';
import 'package:analyzer/src/dart/resolver/static_extension_resolver.dart';
import 'package:analyzer/src/dart/resolver/static_namespace.dart';
import 'package:analyzer/src/dart/resolver/type_analyzer.dart';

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

  /// Returns the [element] with the [typeArguments] applied, which correspond
  /// to the [typeParameters].
  InternalConstructorElement instantiate(List<DartType> typeArguments) {
    return element.substitute(
      Substitution.fromPairs2(typeParameters, typeArguments),
    );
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

  /// Returns the constructor of an extension that is invoked by `C.named()`,
  /// where [qualifier] is `C`, a class, enum, mixin, or extension type, or a
  /// type alias of one, that doesn't declare the constructor [constructorName]
  /// itself.
  ///
  /// The type parameters to infer are those of the extension.
  ConstructorElementToInfer? extensionConstructorToInfer({
    required ConstructorQualifierImpl qualifier,
    required Token? constructorName,
  }) {
    // TODO(scheglov): Support `C<int>.named()`.
    if (_hasTypeArguments(qualifier)) return null;

    var namespace = StaticNamespace.of(qualifier.element);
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

  /// Whether [qualifier] specifies some type arguments of the class, as
  /// `C<int>`, or `X` with `typedef X = C<int>` or `typedef X<T> = C<T, int>`.
  bool _hasTypeArguments(ConstructorQualifierImpl qualifier) {
    if (qualifier.typeArguments != null) return true;

    var element = qualifier.element;
    if (element is TypeAliasElementImpl) {
      var aliasedType = element.aliasedType;
      return aliasedType is InterfaceTypeImpl &&
          aliasedType.typeArguments.isNotEmpty &&
          !element.isProperRename;
    }
    return false;
  }
}
