// Copyright (c) 2017, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;
import '../extensions.dart';

const _desc = r'Avoid annotating types for function expression parameters.';

class AvoidTypesOnClosureParameters extends AnalysisRule {
  new()
    : super(
        name: LintNames.avoid_types_on_closure_parameters,
        description: _desc,
      );

  @override
  DiagnosticCode get diagnosticCode => diag.avoidTypesOnClosureParameters;

  @override
  List<String> get incompatibleRules => const [LintNames.always_specify_types];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);
    registry.addFunctionExpression(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule) extends SimpleAstVisitor<void> {
  @override
  void visitFunctionExpression(FunctionExpression node) {
    var contextType = node.approximateContextType;
    if (contextType is! FunctionType) return;
    var parameterList = node.formalParameters?.parameters;
    if (parameterList == null) return;

    var contextTypeParameters = contextType.typeParameters;
    if (contextTypeParameters.isNotEmpty) {
      var nodeTypeParameters = node.typeParameters?.typeParameters;
      if (nodeTypeParameters == null ||
          nodeTypeParameters.length != contextTypeParameters.length) {
        return;
      }
      var typeArguments = [
        for (var typeParameter in nodeTypeParameters)
          if (typeParameter.declaredFragment?.element case var element?)
            element.instantiate(nullabilitySuffix: NullabilitySuffix.none),
      ];
      if (typeArguments.length != contextTypeParameters.length) return;
      contextType = contextType.instantiate(typeArguments);
    }

    var contextPositionalParameters = [
      for (var parameter in contextType.formalParameters)
        if (parameter.isPositional) parameter,
    ];
    var contextNamedParameters = {
      for (var parameter in contextType.formalParameters)
        if (parameter.isNamed && parameter.name != null)
          parameter.name!: parameter,
    };

    var positionalIndex = 0;
    for (var parameter in parameterList) {
      FormalParameterElement? contextParameter;
      if (parameter.isNamed) {
        var name = parameter.name?.lexeme;
        if (name != null) {
          contextParameter = contextNamedParameters[name];
        }
      } else {
        if (positionalIndex < contextPositionalParameters.length) {
          contextParameter = contextPositionalParameters[positionalIndex];
        }
        positionalIndex++;
      }
      _checkParameter(parameter, contextParameter);
    }
  }

  void _checkParameter(
    FormalParameter node,
    FormalParameterElement? contextParameter,
  ) {
    if (contextParameter == null) return;
    var declaredType = node.declaredFragment?.element.type;
    if (declaredType == null || declaredType != contextParameter.type) {
      return;
    }

    if (node.functionTypedSuffix != null) {
      rule.reportAtNode(node);
      return;
    }

    var type = node.type;
    if (type is NamedType && type.type is! DynamicType) {
      rule.reportAtNode(type);
    }
  }
}
