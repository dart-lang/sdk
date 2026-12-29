// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/resolver/invocation_inferrer.dart';
import 'package:analyzer/src/dart/resolver/static_extension_resolver.dart';
import 'package:analyzer/src/dart/resolver/static_namespace.dart';
import 'package:analyzer/src/dart/resolver/type_analyzer.dart';
import 'package:analyzer/src/dart/type_instantiation_target.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/listener.dart';

/// A resolver for [TypeQualifiedConstructorInvocation] and
/// [DotShorthandConstructorInvocation2] nodes.
class ConstructorInvocationResolver {
  /// The type analyzer driving this participant.
  final TypeAnalyzer _typeAnalyzer;

  new(this._typeAnalyzer);

  void resolve(
    TypeQualifiedConstructorInvocationImpl node, {
    required TypeImpl contextType,
  }) {
    _resolveConstructorInvocation(node, contextType: contextType);
  }

  /// Resolves a [DotShorthandConstructorInvocation2] node.
  void resolveDotShorthand(
    DotShorthandConstructorInvocation2Impl node, {
    required TypeImpl contextType,
    required DotShorthandContextResolutionImpl shorthandContext,
  }) {
    var declaration = switch (shorthandContext) {
      MissingDotShorthandContextResolutionImpl() => null,
      InvalidDotShorthandContextResolutionImpl() => null,
      ValidDotShorthandContextResolutionImpl(:var declaration) => declaration,
    };

    if (declaration != null) {
      // This branch will be true if we're resolving an explicitly marked
      // const constructor invocation. Other shorthand constructor invocations
      // already have an element selected from the parsed invocation head.
      if (node.element == null) {
        if (declaration.getNamedConstructor(node.name.lexeme)
            case ConstructorElementImpl element?
            when element.isAccessibleIn(_typeAnalyzer.definingLibrary)) {
          node.element = element;
        } else {
          var extensionResult = _typeAnalyzer.staticExtensionResolver
              .lookupConstructor(declaration, node.name.lexeme);
          switch (extensionResult) {
            case FoundStaticExtensionResult(:var element):
              node.element = element;
            case AmbiguousStaticExtensionResult(:var diagnostic):
              _typeAnalyzer.diagnosticReporter.report(diagnostic.at(node.name));
            case NotFoundStaticExtensionResult():
              _typeAnalyzer.diagnosticReporter.report(
                diag.constWithUndefinedConstructor
                    .withArguments(
                      className: declaration.displayName,
                      constructorName: node.name.lexeme,
                    )
                    .at(node.name),
              );
          }
        }
      }

      var typeArguments = node.typeArguments;
      var constructorElement = node.element;
      if (declaration is ClassElementImpl &&
          declaration.isAbstract &&
          constructorElement != null &&
          !constructorElement.isFactory) {
        _typeAnalyzer.diagnosticReporter.report(
          diag.instantiateAbstractClass.at(node),
        );
      } else if (typeArguments != null) {
        _typeAnalyzer.diagnosticReporter.report(
          diag.wrongNumberOfTypeArgumentsDotShorthandConstructor
              .withArguments(
                className: declaration.displayName,
                constructorName: node.name.lexeme,
              )
              .at(typeArguments),
        );
      }
    } else {
      _typeAnalyzer.diagnosticReporter.report(
        diag.dotShorthandMissingContext.at(node),
      );
    }

    _resolveDotShorthandConstructorInvocation(
      node,
      contextType: contextType,
      declaration: declaration,
    );
  }

  void _resolveConstructorInvocation(
    TypeQualifiedConstructorInvocationImpl node, {
    required TypeImpl contextType,
  }) {
    var whyNotPromotedArguments = <WhyNotPromotedGetter>[];
    var constructorReference = node.constructorReference;
    var qualifier = constructorReference.qualifier;
    // `X<T>.name()`, where `X` aliases a type that is not an interface type,
    // has no constructor to call. An invalid type, such as of an alias that
    // expands to a type parameter, is already reported.
    if (constructorReference.selector case var selector?
        when qualifier.type is! InvalidTypeImpl &&
            StaticNamespace.of(qualifier.element) is EmptyStaticNamespace &&
            !selector.name2.isSynthetic) {
      _typeAnalyzer.diagnosticReporter.report(
        diag.newWithUndefinedConstructorNoConstructors
            .withArguments(
              name: selector.name2.lexeme,
              aliasName: qualifier.qualifiedName,
              typeLiteral: qualifier.toSource(),
            )
            .at(selector.name2),
      );
    }
    var inferenceHelper = _typeAnalyzer.inferenceHelper;
    var elementToInfer = inferenceHelper.constructorElementToInfer(
      typeElement: constructorReference.qualifier.element,
      constructorName: constructorReference.selector?.name2,
      definingLibrary: _typeAnalyzer.definingLibrary,
    );

    // If `C` doesn't declare the constructor, an extension on `C` can. Its type
    // arguments are inferred, and the type that it creates is checked later.
    TypeImpl? extendedType;
    if (elementToInfer == null) {
      elementToInfer = inferenceHelper.extensionConstructorToInfer(
        typeElement: qualifier.element,
        constructorName: constructorReference.selector?.name2,
      );
      if (elementToInfer != null) {
        if (inferenceHelper.reportTypeAliasNotInferred(
          constructorReference,
          qualifier: qualifier,
          constructor: elementToInfer.element,
        )) {
          elementToInfer = elementToInfer.withInvalidTypeArguments;
          extendedType = InvalidTypeImpl.instance;
        } else {
          // In `C<num, int>.named()` the type arguments are those of `C`, so
          // `C<num, int>` is the context to infer those of the extension.
          extendedType = inferenceHelper.specifiedType(qualifier);
        }
      }
    }

    constructorReference.element = elementToInfer?.element;
    _typeAnalyzer.elementResolver.visitTypeQualifiedConstructorInvocation(node);
    var target = elementToInfer == null
        ? null
        : InvocationTargetConstructorElement(
            elementToInfer.element,
            // TODO(paulberry): eliminate this cast by changing the type of
            // `ConstructorElementToInfer.asType`.
            elementToInfer.asType as FunctionTypeImpl,
          );
    var inferrer = ConstructorInvocationInferrer(
      typeAnalyzer: _typeAnalyzer,
      node: node,
      argumentList: node.argumentList,
      contextType: extendedType ?? contextType,
      whyNotPromotedArguments: whyNotPromotedArguments,
      target: target,
      extendedType: extendedType,
    );
    inferrer.resolveInvocation();

    // The type of `C.named()` is the created type, so it is not checked.
    if (extendedType != null && !inferrer.hasInferenceErrorReported) {
      inferenceHelper.checkExtensionConstructorReturnType(
        constructorReference,
        constructor: constructorReference.element!,
        extendedType: extendedType,
      );
    }
    // Read after inference, which replaces the type with its inferred type
    // arguments.
    var type = qualifier.type!;
    node.recordStaticType(
      type is InterfaceTypeImpl ? type : InvalidTypeImpl.instance,
      typeAnalyzer: _typeAnalyzer,
    );
    _typeAnalyzer.checkForArgumentTypesNotAssignableInList(
      node.argumentList,
      whyNotPromotedArguments,
    );
  }

  void _resolveDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation2Impl node, {
    required TypeImpl contextType,
    required InterfaceElementImpl? declaration,
  }) {
    var whyNotPromotedArguments = <WhyNotPromotedGetter>[];
    _typeAnalyzer.elementResolver.visitDotShorthandConstructorInvocation2(node);
    var elementToInfer = _typeAnalyzer.inferenceHelper
        .constructorElementToInfer(
          typeElement: declaration,
          constructorName: node.name,
          definingLibrary: _typeAnalyzer.definingLibrary,
        );
    elementToInfer ??= _typeAnalyzer.inferenceHelper
        .extensionConstructorToInfer(
          typeElement: declaration,
          constructorName: node.name,
        );
    var target = elementToInfer == null
        ? null
        : InvocationTargetConstructorElement(
            elementToInfer.element,
            // TODO(paulberry): eliminate this cast by changing the type of
            // `ConstructorElementToInfer.asType`.
            elementToInfer.asType as FunctionTypeImpl,
          );
    var returnType = DotShorthandConstructorInvocationInferrer(
      typeAnalyzer: _typeAnalyzer,
      node: node,
      argumentList: node.argumentList,
      contextType: contextType,
      whyNotPromotedArguments: whyNotPromotedArguments,
      target: target,
    ).resolveInvocation();
    node.recordStaticType(returnType, typeAnalyzer: _typeAnalyzer);
    _typeAnalyzer.checkForArgumentTypesNotAssignableInList(
      node.argumentList,
      whyNotPromotedArguments,
    );
  }
}
