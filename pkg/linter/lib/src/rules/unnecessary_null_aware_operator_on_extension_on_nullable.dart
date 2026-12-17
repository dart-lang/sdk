// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;

const _desc =
    r'Unnecessary null aware operator on extension on a nullable type.';

class UnnecessaryNullAwareOperatorOnExtensionOnNullable extends AnalysisRule {
  new()
    : super(
        name:
            LintNames.unnecessary_null_aware_operator_on_extension_on_nullable,
        description: _desc,
      );

  @override
  DiagnosticCode get diagnosticCode =>
      diag.unnecessaryNullAwareOperatorOnExtensionOnNullable;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this, context);
    registry.addCascadeExpression(this, visitor);
    registry.addIndexExpression(this, visitor);
    registry.addMethodInvocation(this, visitor);
    registry.addPropertyAccess(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule, final RuleContext context)
    extends SimpleAstVisitor<void> {
  @override
  void visitCascadeExpression(CascadeExpression node) {
    if (!node.isNullAware) return;
    if (!node.target.isExtensionOverrideOrStaticTypeIsNullable) return;

    // The `?..` is unnecessary only if every section uses an extension on the
    // nullable type. A section that needs a non-null target needs it.
    var heads = <Expression>[];
    for (var section in node.cascadeSections) {
      var head = _sectionHead(section);
      if (head == null) return;
      if (!_isExtensionOnNullableType(_usedElement(head)?.enclosingElement2)) {
        return;
      }
      heads.add(head);
    }

    // Only the first section has the `?..`, later ones have `..`.
    var operator = switch (heads.firstOrNull) {
      IndexExpression head => head.period,
      MethodInvocation head => head.operator,
      PropertyAccess head => head.operator,
      _ => null,
    };
    if (operator != null) {
      rule.reportAtToken(operator);
    }
  }

  @override
  void visitIndexExpression(IndexExpression node) {
    var question = node.question;
    if (question == null) return;
    _check(node.target, node, question);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    var operator = node.operator;
    if (operator == null) return;
    if (operator.type != TokenType.QUESTION_PERIOD) return;
    _check(node.target, node, operator);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    var operator = node.operator;
    if (operator.type != TokenType.QUESTION_PERIOD) return;
    _check(node.target, node, operator);
  }

  void _check(Expression? target, Expression node, Token operator) {
    if (target.isExtensionOverrideOrStaticTypeIsNullable &&
        _isExtensionOnNullableType(_usedElement(node)?.enclosingElement2)) {
      rule.reportAtToken(operator);
    }
  }

  bool _isExtensionOnNullableType(Element? enclosingElement) =>
      enclosingElement is ExtensionElement &&
      context.typeSystem.isNullable(enclosingElement.extendedType);

  /// Returns [element] if it is not a setter, so the read was resolved.
  ///
  /// When the read is not resolved, the element can be another element for
  /// recovery, such as the setter when there is no getter.
  static Element? _resolvedRead(Element? element) => switch (element) {
    SetterElement() => null,
    _ => element,
  };

  /// Returns [element] if it is a setter or `[]=`, so the write was resolved.
  ///
  /// When the write is not resolved, `writeElement` can be another element
  /// for recovery, such as the getter when there is no setter.
  static Element? _resolvedWrite(Element? element) => switch (element) {
    SetterElement() => element,
    MethodElement(name: '[]=') => element,
    _ => null,
  };

  /// Returns the part of the cascade [section] that is applied to the target
  /// of the cascade, such as `foo` in `..foo!.bar()`, or `null` if this part
  /// is not a member access, as in an anonymous method `..{ ... }`, or in
  /// invalid code.
  static Expression? _sectionHead(Expression section) {
    // This part is the leftmost node of the section.
    AstNode? node = section;
    while (node != null) {
      switch (node) {
        case IndexExpression(isCascaded: true):
          return node;
        case MethodInvocation(isCascaded: true):
          return node;
        case PropertyAccess(isCascaded: true):
          return node;
      }
      node = node.childEntities.whereType<AstNode>().firstOrNull;
    }
    return null;
  }

  /// Returns the element that [node] uses: the setter or `[]=` when [node] is
  /// written, as in `a?.foo = 0` or `a?[0]++`, otherwise the getter, method,
  /// or `[]`.
  static Element? _usedElement(Expression node) {
    var parent = node.parent;
    if (parent is AssignmentExpression && parent.leftHandSide == node) {
      return _resolvedWrite(parent.writeElement);
    }
    if (parent is PostfixExpression &&
        parent.operand == node &&
        parent.operator.type.isIncrementOperator) {
      return _resolvedWrite(parent.writeElement);
    }
    if (parent is PrefixExpression &&
        parent.operand == node &&
        parent.operator.type.isIncrementOperator) {
      return _resolvedWrite(parent.writeElement);
    }
    return _resolvedRead(switch (node) {
      IndexExpression() => node.element,
      MethodInvocation() => node.methodName.element,
      PropertyAccess() => node.propertyName.element,
      _ => null,
    });
  }
}

extension on Expression? {
  /// If we have an extension override or the static type of the target is
  /// nullable, then the null-aware operator is unnecessary and we will report.
  ///
  /// It is also unnecessary if the type is non-nullable and we access it
  /// similarly, but we already have `invalidNullAwareOperator` for that case.
  bool get isExtensionOverrideOrStaticTypeIsNullable =>
      this is ExtensionOverride || (this?.staticType).isNullable;
}

extension on DartType? {
  bool get isNullable {
    if (this == null) return false;
    return nullabilitySuffix == NullabilitySuffix.question;
  }
}
