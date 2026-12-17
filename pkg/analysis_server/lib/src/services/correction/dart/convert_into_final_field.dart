// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/assist.dart';
import 'package:analysis_server/src/utilities/extensions/ast.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/src/utilities/extensions/ast.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

class ConvertIntoFinalField extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      // TODO(applicability): comment on why.
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => DartAssistKind.convertIntoFinalField;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    // Find the enclosing getter.
    MethodDeclaration? getter;
    for (var n in node.withAncestors) {
      if (n is MethodDeclaration) {
        getter = n;
        break;
      }
      if (n is SimpleIdentifier ||
          n is TypeAnnotation ||
          n is TypeArgumentList) {
        continue;
      }
      break;
    }
    if (getter == null) {
      return;
    }

    var propertyKeywordGet = getter.propertyKeywordGet;
    if (propertyKeywordGet == null) {
      return;
    }

    var getterElement = getter.declaredFragment?.element;
    if (getterElement is! GetterElement) {
      return;
    }

    // The getter must not be in an extension or extension type unless it is
    // static.
    if (!getterElement.isStatic) {
      switch (getterElement.enclosingElement2) {
        case ExtensionElement() || ExtensionTypeElement():
          return;
      }
    }

    // Check that there is no corresponding setter.
    var variable = getterElement.variable;
    if (variable.setter != null) {
      return;
    }

    // Try to find the returned expression.
    Expression expression;

    var body = getter.body;
    switch (body) {
      case ExpressionFunctionBody():
        expression = body.expression;
      case BlockFunctionBody():
        if (body.block.statements case [
          ReturnStatement(expression: var returnExpression?),
        ]) {
          expression = returnExpression;
        } else {
          return;
        }
      case EmptyFunctionBody():
        if (!getterElement.isAbstract || getterElement.isStatic) return;

        var returnType = getter.returnType;
        var code = 'abstract final';
        if (returnType != null) {
          code += ' ${utils.getNodeText(returnType)}';
        }
        code += ' ${getter.name.lexeme};';
        var replacementRange = range.startEnd(
          getter.modifierKeyword ?? returnType ?? propertyKeywordGet,
          getter,
        );
        await builder.addDartFileEdit(file, (builder) {
          builder.addSimpleReplacement(replacementRange, code.toString());
        });
        return;
      case NativeFunctionBody():
        return;
    }

    // Use the returned expression as the field initializer.
    var returnType = getter.returnType;
    var code = 'final';
    if (returnType != null) {
      code += ' ${utils.getNodeText(returnType)}';
    }
    code += ' ${getter.name.lexeme}';
    if (expression is! NullLiteral) {
      code += ' = ${utils.getNodeText(expression)}';
    }
    code += ';';
    var replacementRange = range.startEnd(
      returnType ?? propertyKeywordGet,
      getter,
    );
    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(replacementRange, code);
    });
  }
}
