// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;
import '../extensions.dart';

const _desc = r"Don't assign to `void`.";

class VoidChecks extends AnalysisRule {
  new() : super(name: LintNames.void_checks, description: _desc);

  @override
  DiagnosticCode get diagnosticCode => diag.voidChecks;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);
    registry.addAnnotation(this, visitor);
    registry.addAssignedVariablePattern(this, visitor);
    registry.addAssignmentExpression(this, visitor);
    registry.addDotShorthandConstructorInvocation(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
    registry.addMethodInvocation(this, visitor);
    registry.addReturnStatement(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule) extends SimpleAstVisitor<void> {
  bool isTypeAcceptableWhenExpectingFutureOrVoid(DartType type) {
    if (type is DynamicType) return true;
    if (isTypeAcceptableWhenExpectingVoid(type)) return true;
    if (type.isDartAsyncFutureOr ||
        type.isDartAsyncFuture &&
            type is InterfaceType &&
            isTypeAcceptableWhenExpectingFutureOrVoid(
              type.typeArguments.first,
            )) {
      return true;
    }

    return false;
  }

  bool isTypeAcceptableWhenExpectingVoid(DartType type) {
    if (type is VoidType) return true;
    if (type.isDartCoreNull) return true;
    if (type is NeverType) return true;
    if (type.isDartAsyncFuture &&
        type is InterfaceType &&
        isTypeAcceptableWhenExpectingVoid(type.typeArguments.first)) {
      return true;
    }
    return false;
  }

  @override
  void visitAnnotation(Annotation node) {
    var arguments = node.arguments;
    var parameters = node.invokedConstructor?.formalParameters;
    if (arguments != null && parameters != null) {
      _checkArgs(arguments.arguments, parameters);
    }
  }

  @override
  void visitAssignedVariablePattern(AssignedVariablePattern node) {
    var valueType = node.matchedValueType;
    var element = node.element;
    if (element is! VariableElement) return;
    _check(element.type, valueType, node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    var type = node.writeType;
    _check(
      type,
      node.rightHandSide.staticType,
      node,
      checkedNode: node.rightHandSide,
    );
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    var parameters = node.element?.formalParameters;
    if (parameters != null) {
      _checkArgs(node.argumentList.arguments, parameters);
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    var args = node.argumentList.arguments;
    var parameters = node.constructorName.element?.formalParameters;
    if (parameters != null) {
      _checkArgs(args, parameters);
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    var type = node.staticInvokeType;
    if (type is FunctionType) {
      var args = node.argumentList.arguments;
      var parameters = type.formalParameters;
      _checkArgs(args, parameters);
    }
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    var parent = node.thisOrAncestorMatching(
      (e) =>
          e is FunctionExpression ||
          e is MethodDeclaration ||
          e is FunctionDeclaration,
    );
    if (parent is FunctionExpression) {
      var type = parent.staticType;
      if (type is FunctionType) {
        _check(
          type.returnType,
          node.expression?.staticType,
          node,
          checkedNode: node.expression,
        );
      }
    } else if (parent is MethodDeclaration) {
      _check(
        parent.declaredFragment?.element.returnType2,
        node.expression?.staticType,
        node,
        checkedNode: node.expression,
      );
    } else if (parent is FunctionDeclaration) {
      var parentElement = parent.declaredFragment?.element;
      _check(
        parentElement?.returnType2,
        node.expression?.staticType,
        node,
        checkedNode: node.expression,
      );
    }
  }

  void _check(
    DartType? expectedType,
    DartType? type,
    AstNode node, {
    AstNode? checkedNode,
  }) {
    checkedNode ??= node;
    if (expectedType == null || type == null) {
      return;
    }
    if (expectedType is VoidType &&
        type is! DynamicType &&
        node is ReturnStatement) {
      return;
    }
    if (expectedType is VoidType && !isTypeAcceptableWhenExpectingVoid(type)) {
      rule.reportAtNode(node);
    } else if (expectedType.isDartAsyncFutureOr &&
        (expectedType as InterfaceType).typeArguments.first is VoidType &&
        !isTypeAcceptableWhenExpectingFutureOrVoid(type)) {
      rule.reportAtNode(node);
    } else if (checkedNode is FunctionExpression &&
        checkedNode.body is! ExpressionFunctionBody &&
        expectedType is FunctionType &&
        type is FunctionType) {
      _check(
        expectedType.returnType,
        type.returnType,
        node,
        checkedNode: checkedNode,
      );
    }
  }

  void _checkArgs(
    NodeList<Argument> args,
    List<FormalParameterElement> parameters,
  ) {
    for (var arg in args) {
      var parameterElement = arg.correspondingParameter;
      if (parameterElement != null) {
        var type = parameterElement.type;
        var expression = arg.argumentExpression;
        _check(type, expression.staticType, expression);
      }
    }
  }
}
