// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/resolver/inference_failure_reporter.dart';
import 'package:analyzer/src/dart/resolver/invocation_inference_helper.dart';
import 'package:analyzer/src/dart/resolver/static_extension_resolver.dart';
import 'package:analyzer/src/dart/resolver/static_namespace.dart';
import 'package:analyzer/src/dart/resolver/type_analyzer.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/listener.dart';

/// A resolver for [ConstructorTearOff] nodes.
class ConstructorTearOffResolver {
  /// The type analyzer driving this participant.
  final TypeAnalyzer _typeAnalyzer;

  new(this._typeAnalyzer);

  void resolve(ConstructorTearOffImpl node, {required DartType contextType}) {
    if (!_typeAnalyzer.isConstructorTearoffsEnabled &&
        node.qualifier.typeArguments == null) {
      // Only report this if [node] has no explicit type arguments; otherwise
      // the parser has already reported an error.
      _typeAnalyzer.diagnosticReporter.report(
        diag.sdkVersionConstructorTearoffs.at(node),
      );
    }
    node.qualifier.typeArguments?.accept2(_typeAnalyzer);
    // The type arguments that are written for the type parameters of the target.
    var typeArguments = node.qualifier.typeArguments;
    var inferenceHelper = _typeAnalyzer.inferenceHelper;
    var target = inferenceHelper.constructorElementToInfer(
      typeElement: node.qualifier.element,
      constructorName: node.selector.name2,
      definingLibrary: _typeAnalyzer.definingLibrary,
    );
    if (target == null) {
      target = inferenceHelper.extensionConstructorToInfer(
        qualifier: node.qualifier,
        constructorName: node.selector.name2,
      );
      if (target != null) {
        if (inferenceHelper.reportTypeAliasNotInferred(
          node,
          qualifier: node.qualifier,
          constructor: target.element,
        )) {
          node.element = target.withInvalidTypeArguments.element;
          node.recordStaticType(
            InvalidTypeImpl.instance,
            typeAnalyzer: _typeAnalyzer,
          );
          return;
        }
        var extendedType = inferenceHelper.specifiedType(node.qualifier);
        if (extendedType != null && extendedType.typeArguments.isNotEmpty) {
          _resolveWithExtendedType(node, target, extendedType: extendedType);
          return;
        }
        // If `C` is not generic, then `X<int>.named` with `typedef X<T> = C` is
        // the same as `C.named`.
        typeArguments = null;
      }
    }
    if (target != null) {
      node.element = _instantiate(target, typeArguments);
      if (node.qualifier.element is ExtensionElementImpl) {
        _setExtensionQualifierType(target, node);
      }
    }
    var element = node.element;
    if (element != null && !element.isFactory) {
      var enclosingElement = element.enclosingElement2;
      if (enclosingElement is ClassElementImpl && enclosingElement.isAbstract) {
        _typeAnalyzer.diagnosticReporter.report(
          diag.tearoffOfGenerativeConstructorOfAbstractClass.at(node),
        );
      }
    }
    var name = node.selector.name2;
    if (element == null && _typeAnalyzer.isConstructorTearoffsEnabled) {
      // The illegal construction, which looks like a type-instantiated
      // constructor tearoff, may be an attempt to reference a member on
      // [enclosingElement]. Try to provide a helpful error, and fall back to
      // "unknown constructor."
      //
      // Only report errors when the constructor tearoff feature is enabled,
      // to avoid reporting redundant errors.
      var qualifier = node.qualifier;
      switch (StaticNamespace.of(qualifier.element)) {
        case InterfaceStaticNamespace(:var interface, :var onDeclaration):
          var result = _typeAnalyzer.staticExtensionResolver.lookupConstructor(
            onDeclaration,
            name.lexeme,
          );
          if (result is AmbiguousStaticExtensionResult) {
            _typeAnalyzer.diagnosticReporter.report(result.diagnostic.at(name));
          } else {
            _reportNotConstructor(node, interface);
          }
        case ExtensionStaticNamespace(:var element):
          _reportNotConstructor(node, element);
        case EmptyStaticNamespace() when qualifier.type is InvalidType:
          // An alias that expands to a type parameter, already reported.
          break;
        case EmptyStaticNamespace() when !name.isSynthetic:
          // With type arguments the selector names a constructor, also when
          // it is assigned, and the aliased type has none.
          _typeAnalyzer.diagnosticReporter.report(
            diag.classInstantiationAccessToMemberNoConstructors
                .withArguments(
                  name: name.lexeme,
                  aliasName: qualifier.qualifiedName,
                  typeLiteral: qualifier.toSource(),
                )
                .at(name),
          );
        case EmptyStaticNamespace():
          break;
        case InvalidStaticNamespace():
        case null:
          break;
      }
    }
    _resolveType(
      node,
      target: target,
      typeArguments: typeArguments,
      contextType: contextType,
    );
  }

  /// Returns the constructor of the [target] with the [typeArgumentList]
  /// applied, if any.
  InternalConstructorElement _instantiate(
    ConstructorElementToInfer target,
    TypeArgumentListImpl? typeArgumentList,
  ) {
    var typeArguments = typeArgumentList?.arguments;
    if (typeArguments == null) return target.element;

    // The wrong number of type arguments is already reported.
    var typeParameterCount = target.typeParameters.length;
    if (typeArguments.length != typeParameterCount) {
      return target.instantiate(
        List.filled(typeParameterCount, InvalidTypeImpl.instance),
      );
    }

    return target.instantiate([
      for (var typeArgument in typeArguments) typeArgument.typeOrThrow,
    ]);
  }

  /// Reports that the [declaration] has no constructor with the name that is
  /// selected in [node], and whether it is the name of another member.
  void _reportNotConstructor(
    ConstructorTearOffImpl node,
    InstanceElementImpl declaration,
  ) {
    var name = node.selector.name2;
    var method =
        declaration.getMethod(name.lexeme) ??
        declaration.getGetter(name.lexeme) ??
        declaration.getSetter(name.lexeme);
    if (method != null) {
      var error = method.isStatic
          ? diag.classInstantiationAccessToStaticMember
          : diag.classInstantiationAccessToInstanceMember;
      _typeAnalyzer.diagnosticReporter.report(
        error.withArguments(name: name.lexeme).at(node),
      );
    } else if (!name.isSynthetic) {
      _typeAnalyzer.diagnosticReporter.report(
        diag.classInstantiationAccessToUnknownMember
            .withArguments(
              className: declaration.name!,
              memberName: name.lexeme,
            )
            .at(node),
      );
    }
  }

  /// Reports, under `strict-inference`, that nothing constrains some of the
  /// type arguments.
  void _reportUnknownTypeArguments(ConstructorTearOffImpl node) {
    if (!_typeAnalyzer.analysisOptions.strictInference) return;
    reportExpressionInferenceFailure(_typeAnalyzer.diagnosticReporter, node);
  }

  void _resolveType(
    ConstructorTearOffImpl node, {
    required ConstructorElementToInfer? target,
    required TypeArgumentListImpl? typeArguments,
    required DartType contextType,
  }) {
    // The type arguments are written, or there is nothing to infer.
    if (target == null ||
        target.typeParameters.isEmpty ||
        typeArguments != null) {
      node.recordStaticType(
        node.element?.type ?? InvalidTypeImpl.instance,
        typeAnalyzer: _typeAnalyzer,
      );
      return;
    }

    var constructorType = target.asType;
    node.recordStaticType(constructorType, typeAnalyzer: _typeAnalyzer);
    var typeArgumentTypes = <TypeImpl>[];
    _typeAnalyzer.inferenceHelper.inferTearOff(
      node,
      constructorType,
      contextType: contextType,
      recordTypeArguments: (types) {
        typeArgumentTypes = types;
      },
    );
    if (typeArgumentTypes.isNotEmpty) {
      _typeAnalyzer.wrapFunctionInstantiation(node, typeArgumentTypes);
    }
  }

  /// Resolves `C<int>.named`, a tear-off through the on-declaration of the
  /// extension that declares the constructor, where [extendedType] is `C<int>`.
  ///
  /// The type arguments of the extension are inferred from the [extendedType],
  /// the context type is not used.
  void _resolveWithExtendedType(
    ConstructorTearOffImpl node,
    ConstructorElementToInfer target, {
    required TypeImpl extendedType,
  }) {
    var inferenceHelper = _typeAnalyzer.inferenceHelper;
    var result = inferenceHelper.inferFromReturnType(
      node,
      typeParameters: target.typeParameters,
      declaredReturnType: target.element.returnType2,
      returnType: extendedType,
    );
    var constructor = target.instantiate(result.typeArguments);
    node.element = constructor;
    node.recordStaticType(
      FunctionTypeImpl(
        typeParameters: const [],
        formalParameters: constructor.formalParameters,
        returnType: extendedType,
        nullabilitySuffix: NullabilitySuffix.none,
      ),
      typeAnalyzer: _typeAnalyzer,
    );

    if (!result.hasErrorReported) {
      inferenceHelper.checkExtensionConstructorReturnType(
        node,
        constructor: constructor,
        extendedType: extendedType,
      );
    }
    if (result.hasUnknownTypeArguments) {
      _reportUnknownTypeArguments(node);
    }
  }

  /// Sets the type that the constructor of the extension creates. Like for a
  /// class, type arguments that are not written are instantiated to bounds.
  void _setExtensionQualifierType(
    ConstructorElementToInfer target,
    ConstructorTearOffImpl node,
  ) {
    var qualifier = node.qualifier;
    if (qualifier.typeArguments != null) {
      qualifier.type = node.element!.returnType2;
      return;
    }

    var constructor = target.instantiate([
      for (var typeParameter in target.typeParameters)
        typeParameter.defaultType!,
    ]);
    qualifier.type = constructor.returnType2;
  }
}
