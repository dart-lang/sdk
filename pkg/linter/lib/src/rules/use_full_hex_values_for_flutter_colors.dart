// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;
import '../extensions.dart';

const _desc =
    r'Prefer an 8-digit hexadecimal integer (for example, 0xFFFFFFFF) to '
    'instantiate a Color.';

class UseFullHexValuesForFlutterColors extends AnalysisRule {
  new()
    : super(
        name: LintNames.use_full_hex_values_for_flutter_colors,
        description: _desc,
      );

  @override
  DiagnosticCode get diagnosticCode => diag.useFullHexValuesForFlutterColors;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);
    registry.addAnnotation(this, visitor);
    registry.addDotShorthandConstructorInvocation(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule) extends SimpleAstVisitor<void> {
  static final _underscoresPattern = RegExp('_+');

  @override
  void visitAnnotation(Annotation node) {
    var arguments = node.arguments;
    if (arguments == null) return;

    _check(node.invokedConstructor, arguments);
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    _check(node.element, node.argumentList);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _check(node.constructorName.element, node.argumentList);
  }

  void _check(ConstructorElement? element, ArgumentList argumentList) {
    if (element != null &&
        element.isSameAs(
          uri: 'dart.ui',
          className: 'Color',
          constructorName: 'new',
        )) {
      var arguments = argumentList.arguments;
      if (arguments.isNotEmpty) {
        var argument = arguments.first;
        if (argument is IntegerLiteral) {
          var value = argument.literal.lexeme.toLowerCase();
          value = value.replaceAll(_underscoresPattern, '');
          if (!value.startsWith('0x') || value.length != 10) {
            rule.reportAtNode(argument);
          }
        }
      }
    }
  }
}
