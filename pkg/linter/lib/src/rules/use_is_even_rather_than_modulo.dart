// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;

const _desc =
    r'Prefer intValue.isOdd/isEven instead of checking the result of % 2.';

class UseIsEvenRatherThanModulo extends AnalysisRule {
  new()
    : super(name: LintNames.use_is_even_rather_than_modulo, description: _desc);

  @override
  DiagnosticCode get diagnosticCode => diag.useIsEvenRatherThanModulo;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);
    registry.addBinaryExpression(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule) extends SimpleAstVisitor<void> {
  @override
  void visitBinaryExpression(BinaryExpression node) {
    // This lint error only happens when the operator is equality.
    if (node.operator.type != TokenType.EQ_EQ) return;
    if (node.inConstantContext) return;

    var left = node.leftOperand;
    var leftType = left.staticType;
    var right = node.rightOperand;
    var rightType = right.staticType;
    // Both sides have to have static type of int
    if (!(right is IntegerLiteral &&
        (leftType?.isDartCoreInt ?? false) &&
        (rightType?.isDartCoreInt ?? false))) {
      return;
    }
    // The left side expression has to be modulo by 2 type.
    if (left is! BinaryExpression) return;
    if (left.operator.type != TokenType.PERCENT) return;

    var rightChild = left.rightOperand;

    if (rightChild is! IntegerLiteral) return;
    if (rightChild.value != 2) return;

    // Now we have `x % 2 == y`.
    var rightChildType = rightChild.staticType;
    if (rightChildType == null) return;
    if (!rightChildType.isDartCoreInt) return;

    var value = right.value;
    if (value != 0 && value != 1) return;
    // `isEven` and `isOdd` are not constant expressions.
    if (_requiresConstant(node)) return;

    rule.reportAtNode(node, arguments: [value == 0 ? 'isEven' : 'isOdd']);
  }

  /// The constructor whose initializers contain [node].
  ///
  /// Uses the element, and not the `const` keyword, because generative enum
  /// constructors are const without it.
  static ConstructorElement? _constructorOf(ConstructorInitializer node) {
    var parent = node.parent;
    if (parent is ConstructorDeclaration) {
      return parent.declaredFragment?.element;
    }
    if (parent is PrimaryConstructorBody) {
      return parent.declaration?.declaredFragment?.element;
    }
    return null;
  }

  /// Whether [element] has a generative const constructor, so that its
  /// instance field initializers must be constant expressions.
  static bool _hasGenerativeConstConstructor(InterfaceElement element) {
    for (var constructor in element.constructors) {
      if (constructor.isConst && constructor.isGenerative) {
        return true;
      }
    }
    return false;
  }

  /// Whether [node] is in a position that requires a constant expression.
  ///
  /// These positions are not constant contexts, so
  /// [Expression.inConstantContext] is `false` for them.
  static bool _requiresConstant(Expression node) {
    for (AstNode? current = node; current != null; current = current.parent) {
      switch (current) {
        case ConstructorInitializer():
          var constructor = _constructorOf(current);
          return constructor != null && constructor.isConst;
        case FormalParameterDefaultClause():
        case MapPatternEntry():
        case RelationalPattern():
          return true;
        case FieldDeclaration():
          if (current.isStatic) return false;
          var field = current.fields.variables.first.declaredFragment?.element;
          var enclosing = field?.enclosingElement2;
          if (enclosing is! InterfaceElement) return false;
          return _hasGenerativeConstConstructor(enclosing);
      }
    }
    return false;
  }
}
