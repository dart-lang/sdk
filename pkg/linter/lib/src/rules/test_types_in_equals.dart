// Copyright (c) 2016, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;

const _desc = r'Test type of argument in `operator ==(Object other)`.';

class TestTypesInEquals extends AnalysisRule {
  new() : super(name: LintNames.test_types_in_equals, description: _desc);

  @override
  DiagnosticCode get diagnosticCode => diag.testTypesInEquals;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);
    registry.addAsExpression(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule) extends SimpleAstVisitor<void> {
  @override
  void visitAsExpression(AsExpression node) {
    var declaration = node.thisOrAncestorOfType<MethodDeclaration>();
    var expression = node.expression;
    if (!_isEqualsOverride(declaration) || expression is! SimpleIdentifier) {
      return;
    }

    var parameters = declaration?.parameters;
    var parameterName = parameters?.parameterFragments.first?.name;
    if (expression.name == parameterName) {
      var typeName = _getTypeName(declaration!);
      rule.reportAtNode(node, arguments: [typeName]);
    }
  }

  String _getTypeName(MethodDeclaration method) {
    // The parent of the method is the body of the declaration, so look for
    // the enclosing declaration.
    var declaration = method.thisOrAncestorOfType<CompilationUnitMember>();
    if (declaration is ClassDeclaration) {
      return declaration.namePart.typeName.lexeme;
    } else if (declaration is EnumDeclaration) {
      return declaration.namePart.typeName.lexeme;
    } else if (declaration is MixinDeclaration) {
      return declaration.name.lexeme;
    } else if (declaration is ExtensionDeclaration) {
      if (declaration.onClause case var onClause?) {
        return onClause.extendedType.toSource();
      }
    }
    return 'unknown';
  }

  bool _isEqualsOverride(MethodDeclaration? declaration) =>
      declaration != null &&
      declaration.isOperator &&
      declaration.name.lexeme == '==' &&
      declaration.parameters?.parameterFragments.length == 1;
}
