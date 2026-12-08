// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;

const desc =
    'Prefer const literals as parameters of constructors on @immutable classes.';

class PreferConstLiteralsToCreateImmutables extends AnalysisRule {
  new()
    : super(
        name: LintNames.prefer_const_literals_to_create_immutables,
        description: desc,
      );

  @override
  DiagnosticCode get diagnosticCode =>
      diag.preferConstLiteralsToCreateImmutables;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);
    registry.addListLiteral(this, visitor);
    registry.addSetOrMapLiteral(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule) extends SimpleAstVisitor<void> {
  @override
  void visitListLiteral(ListLiteral node) => _visitTypedLiteral(node);

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    _visitTypedLiteral(node);
  }

  void _visitTypedLiteral(TypedLiteral literal) {
    if (literal.isConst) return;

    // looking for parent instance creation to check if class is immutable
    AstNode? node = literal;
    while (node is! InstanceCreationExpression &&
        node is! DotShorthandConstructorInvocation &&
        (node is ParenthesizedExpression ||
            node is ArgumentList ||
            node is ListLiteral ||
            node is SetOrMapLiteral ||
            node is MapLiteralEntry ||
            node is NamedArgument)) {
      node = node?.parent;
    }
    var type = switch (node) {
      DotShorthandConstructorInvocation() => node.staticType,
      InstanceCreationExpression() => node.staticType,
      _ => null,
    };
    if (!_hasImmutableAnnotation(type)) {
      return;
    }

    if (literal.canBeConst) {
      rule.reportAtNode(literal);
    }
  }

  // TODO(pq): consider making this a utility and sharing w/ `avoid_equals_and_hash_code_on_mutable_classes`
  static bool _hasImmutableAnnotation(DartType? type) {
    if (type is! InterfaceType) {
      // This happens when we find an instance creation expression for a class
      // that cannot be resolved.
      return false;
    }

    InterfaceType? current = type;
    while (current != null) {
      if (current.element.metadata.hasImmutable) return true;
      current = current.superclass;
    }

    return false;
  }
}
