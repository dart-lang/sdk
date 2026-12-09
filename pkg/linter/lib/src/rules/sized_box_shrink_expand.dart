// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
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
import '../util/flutter_utils.dart';

class SizedBoxShrinkExpand extends AnalysisRule {
  new()
    : super(
        name: LintNames.sized_box_shrink_expand,
        description: 'Use SizedBox shrink and expand named constructors.',
      );

  @override
  DiagnosticCode get diagnosticCode => diag.sizedBoxShrinkExpand;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);

    registry.addDotShorthandConstructorInvocation(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
  }
}

class _Visitor(final SizedBoxShrinkExpand rule) extends SimpleAstVisitor<void> {
  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    var constructorName = node.constructorName;
    _check(node, constructorName.name, node.argumentList, constructorName);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    var constructorName = node.constructorName;
    _check(
      node,
      constructorName.name?.name ?? 'new',
      node.argumentList,
      constructorName,
    );
  }

  /// Reports [constructorName] if [node] invokes the unnamed `SizedBox`
  /// constructor, named [name], with arguments that `shrink` or `expand`
  /// replace.
  void _check(
    Expression node,
    String name,
    ArgumentList argumentList,
    AstNode constructorName,
  ) {
    // Only interested in the default constructor for the SizedBox widget
    if (!node.isWidgetTypeSizedBox || name != 'new') {
      return;
    }

    var data = _analyzeArguments(argumentList);
    if (data == null) {
      return;
    }

    if (data.width == 0 && data.height == 0) {
      rule.reportAtNode(constructorName, arguments: ['shrink']);
    } else if (data.width == double.infinity &&
        data.height == double.infinity) {
      rule.reportAtNode(constructorName, arguments: ['expand']);
    }
  }

  /// Determine the value of the arguments specified in the [argumentList],
  /// and return `null` if there are unsupported arguments.
  static ({double? height, double? width})? _analyzeArguments(
    ArgumentList argumentList,
  ) {
    double? height;
    double? width;

    for (var argument in argumentList.arguments) {
      if (argument is! NamedArgument) {
        // Positional arguments are not supported.
        return null;
      }

      switch (argument.name.lexeme) {
        case 'width':
          width = argument.argumentExpression.argumentValue;
        case 'height':
          height = argument.argumentExpression.argumentValue;
      }
    }

    return (height: height, width: width);
  }
}

extension on Expression {
  double? get argumentValue => switch (this) {
    IntegerLiteral() => value?.toDouble(),
    DoubleLiteral() => value,
    PrefixedIdentifier(:var identifier, :var prefix)
        when identifier.name == 'infinity' && prefix.name == 'double' =>
      double.infinity,
    _ => null,
  };
}
