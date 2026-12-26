// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/resolver/invocation_inference_helper.dart';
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
    var target = _typeAnalyzer.inferenceHelper.constructorElementToInfer(
      typeElement: node.qualifier.element,
      constructorName: node.selector.name2,
      definingLibrary: _typeAnalyzer.definingLibrary,
    );
    if (target != null) {
      node.element = _instantiate(target, node.qualifier);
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
        case InterfaceStaticNamespace(:var interface):
          _reportNotConstructor(node, interface);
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
    _resolveType(node, target: target, contextType: contextType);
  }

  /// Returns the constructor of the [target] with the type arguments that are
  /// written in the [qualifier], if any.
  InternalConstructorElement _instantiate(
    ConstructorElementToInfer target,
    ConstructorQualifierImpl qualifier,
  ) {
    var typeArguments = qualifier.typeArguments?.arguments;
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

  void _resolveType(
    ConstructorTearOffImpl node, {
    required ConstructorElementToInfer? target,
    required DartType contextType,
  }) {
    // The type arguments are written, or there is nothing to infer.
    if (target == null ||
        target.typeParameters.isEmpty ||
        node.qualifier.typeArguments != null) {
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
