// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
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
import 'package:analyzer/source/source_range.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;
import '../extensions.dart';

const _desc = r'Use predefined named constants.';

class UseNamedConstants extends AnalysisRule {
  new() : super(name: LintNames.use_named_constants, description: _desc);

  @override
  DiagnosticCode get diagnosticCode => diag.useNamedConstants;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this);
    registry.addAnnotation(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
    registry.addDotShorthandConstructorInvocation(this, visitor);
  }
}

class _Visitor(final AnalysisRule rule) extends SimpleAstVisitor<void> {
  @override
  void visitAnnotation(Annotation node) {
    var element = node.invokedConstructor?.enclosingElement;
    if (element == null) return;
    if (element is! ClassElement && element is! ExtensionTypeElement) {
      return;
    }

    var library =
        (node.root as CompilationUnit).declaredFragment?.element.library;
    if (library == null) return;
    // Keep this lazy so we only evaluate the annotation if there is an
    // accessible static constant to compare it with.
    late var value = node.elementAnnotation?.computeConstantValue();
    for (var field in element.fields.where((e) => e.isStatic && e.isConst)) {
      if (!field.isAccessibleIn(library)) continue;
      // A value that can't be computed, as in invalid code, matches nothing.
      if (value == null) return;
      if (field.computeConstantValue() == value) {
        var offset = node.name.offset;
        rule.reportAtSourceRange(
          SourceRange(offset, node.end - offset),
          arguments: ['${element.name}.${field.name}'],
        );
        return;
      }
    }
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    if (node.isConst) {
      _reportWhenMatchingConstant(node, typeName: '');
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.isConst) {
      var type = node.constructorName.type;
      _reportWhenMatchingConstant(
        node,
        typeName: [?type.importPrefix?.name.lexeme, type.name.lexeme].join('.'),
      );
    }
  }

  /// Reports [node] if its value is the value of a static constant of its
  /// class. The suggested constant is qualified with [typeName], the name of
  /// the class as written, with its import prefix, or a type alias, or empty
  /// for a dot shorthand, so that the suggestion can replace [node].
  void _reportWhenMatchingConstant(
    Expression node, {
    required String typeName,
  }) {
    var type = node.staticType;
    if (type is! InterfaceType) return;
    var element = type.element;
    if (element is! ClassElement && element is! ExtensionTypeElement) {
      return;
    }
    var nodeField = node
        .thisOrAncestorOfType<VariableDeclaration>()
        ?.declaredFragment
        ?.element;

    // avoid diagnostic for fields in the same class having the same value
    // class A {
    //   const A();
    //   static const a = A();
    //   static const b = A();
    // }
    if (nodeField?.enclosingElement == element) return;

    var library =
        (node.root as CompilationUnit).declaredFragment?.element.library;
    if (library == null) return;
    // Keep this lazy so we only evaluate the expression if there is an
    // accessible static constant to compare it with.
    // https://github.com/dart-lang/sdk/issues/64970
    late var value = node.computeConstantValue()?.value;
    for (var field in element.fields.where((e) => e.isStatic && e.isConst)) {
      if (!field.isAccessibleIn(library)) continue;
      // A value that can't be computed, as in invalid code, matches nothing.
      if (value == null) return;
      if (field.computeConstantValue() == value) {
        rule.reportAtNode(node, arguments: ['$typeName.${field.name}']);
        return;
      }
    }
  }
}
