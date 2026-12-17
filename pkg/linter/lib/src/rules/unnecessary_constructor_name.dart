// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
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
import '../extensions.dart';

const _desc = r'Unnecessary `.new` constructor name.';

class UnnecessaryConstructorName extends AnalysisRule {
  new()
    : super(name: LintNames.unnecessary_constructor_name, description: _desc);

  @override
  DiagnosticCode get diagnosticCode => diag.unnecessaryConstructorName;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);
    registry.addAnnotation(this, visitor);
    registry.addConstructorDeclaration(this, visitor);
    registry.addPrimaryConstructorDeclaration(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule) extends SimpleAstVisitor<void> {
  @override
  void visitAnnotation(Annotation node) {
    _check(node.invokedConstructorName?.token);
  }

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    if (_hasDuplicateUnnamedConstructor(node.declaredFragment!.element)) {
      // Don't report lint in addition to the duplicate constructor error.
      return;
    }
    var parent = node.parent?.parent;
    if (parent is ExtensionTypeDeclaration) {
      var namePart = parent.namePart;
      if (namePart is PrimaryConstructorDeclaration &&
          namePart.constructorName == null) {
        return;
      }
    }

    _check(node.name);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _check(node.constructorName.name?.token);
  }

  @override
  void visitPrimaryConstructorDeclaration(PrimaryConstructorDeclaration node) {
    if (_hasDuplicateUnnamedConstructor(node.declaredFragment!.element)) {
      // Don't report lint in addition to the duplicate constructor error.
      return;
    }
    _check(node.constructorName?.name);
  }

  void _check(Token? name) {
    if (name != null && name.lexeme == 'new') {
      rule.reportAtToken(name);
    }
  }

  bool _hasDuplicateUnnamedConstructor(ConstructorElement element) {
    var enclosingElement = element.enclosingElement2;
    if (enclosingElement is! InterfaceElement) return false;
    return enclosingElement.constructors.where((c) => c.name == 'new').length >
        1;
  }
}
