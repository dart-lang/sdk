// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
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
import '../extensions.dart';

const _desc = r'Do not use environment declared variables.';

class DoNotUseEnvironment extends AnalysisRule {
  new() : super(name: LintNames.do_not_use_environment, description: _desc);

  @override
  DiagnosticCode get diagnosticCode => diag.doNotUseEnvironment;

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
  bool isUsingEnvironment(String constructorName, DartType staticType) =>
      ((staticType.isDartCoreBool ||
              staticType.isDartCoreInt ||
              staticType.isDartCoreString) &&
          constructorName == 'fromEnvironment') ||
      (staticType.isDartCoreBool && constructorName == 'hasEnvironment');

  void reportIfUsingEnvironment(
    AstNode node,
    String constructorName,
    DartType staticType,
  ) {
    if (isUsingEnvironment(constructorName, staticType)) {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitAnnotation(Annotation node) {
    var constructor = node.invokedConstructor;
    if (constructor == null) return;
    if (!constructor.isFactory) return;

    var constructorName = node.invokedConstructorName;
    if (constructorName == null) return;

    if (isUsingEnvironment(constructorName.name, constructor.returnType2)) {
      rule.reportAtSourceRange(node.invokedConstructorRange);
    }
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    var nameNode = node.constructorName;
    var staticType = node.staticType;
    if (staticType == null) {
      return;
    }
    reportIfUsingEnvironment(nameNode, nameNode.name, staticType);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    var constructorNameNode = node.constructorName;
    if (constructorNameNode.element?.isFactory != true) {
      return;
    }
    var staticType = node.staticType;
    if (staticType == null) {
      return;
    }
    var constructorName = constructorNameNode.name?.name;
    if (constructorName == null) {
      return;
    }
    reportIfUsingEnvironment(constructorNameNode, constructorName, staticType);
  }
}
