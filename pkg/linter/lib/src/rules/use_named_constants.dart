// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/constant/value.dart';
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
    var writtenType = node.invokedType;
    if (writtenType == null) return;
    var type = node.invokedConstructor?.returnType2;
    if (type is! InterfaceType) return;

    var offset = node.name.offset;
    _reportIfMatchingConstant(
      node,
      type: type,
      computeValue: () => node.elementAnnotation?.computeConstantValue(),
      range: SourceRange(offset, node.end - offset),
      typeName: writtenType.name,
    );
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    if (node.isConst) {
      _reportIfMatchingConstantExpression(node, typeName: '');
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.isConst) {
      var type = node.constructorName.type;
      _reportIfMatchingConstantExpression(
        node,
        typeName: [?type.importPrefix?.name.lexeme, type.name.lexeme].join('.'),
      );
    }
  }

  /// Reports [range], the range of the constructor invocation [node] of the
  /// static [type], if its value, computed lazily by [computeValue], is the
  /// value of an accessible static constant of the class of [type], which is
  /// declared with the same type.
  ///
  /// The suggested constant is qualified with [typeName], the name of the
  /// class as written, with its import prefix, or a type alias, or empty for
  /// a dot shorthand, so that the suggestion can replace [range].
  void _reportIfMatchingConstant(
    AstNode node, {
    required InterfaceType type,
    required DartObject? Function() computeValue,
    required SourceRange range,
    required String typeName,
  }) {
    var element = type.element;
    if (element is! ClassElement && element is! ExtensionTypeElement) {
      return;
    }

    // avoid diagnostic for fields in the same class having the same value
    // class A {
    //   const A();
    //   static const a = A();
    //   static const b = A();
    // }
    var nodeField = node
        .thisOrAncestorOfType<VariableDeclaration>()
        ?.declaredFragment
        ?.element;
    if (nodeField?.enclosingElement2 == element) return;

    var library =
        (node.root as CompilationUnit).declaredFragment?.element.library;
    if (library == null) return;
    // Keep this lazy so we only evaluate the invocation if there is an
    // accessible static constant to compare it with.
    // https://github.com/dart-lang/sdk/issues/64970
    late var value = computeValue();
    for (var field in element.fields.where((e) => e.isStatic && e.isConst)) {
      if (!field.isAccessibleIn(library)) continue;
      // A value that can't be computed, as in invalid code, matches nothing.
      if (value == null) return;
      var fieldValue = field.computeConstantValue();
      if (fieldValue == null) continue;
      if (fieldValue != value) continue;
      // Neither do equal values that aren't fully known, as from
      // `bool.fromEnvironment('dart.library.js_interop')`: an unknown value is
      // equal to any other unknown value of the same type, and an unknown list,
      // set, map, or object is also equal to an empty one.
      // Such a constant also stops the search, because the evaluator doesn't
      // mark every value that it doesn't know: `A([...items])` is a known
      // `A([])` when `items` isn't known, and an earlier equal `A(items)` is
      // the only hint of that.
      if (!value.hasFullyKnownValue) return;
      if (!fieldValue.hasFullyKnownValue) return;
      // Neither does an equal constant of another type: the value of
      // `static const Object a = A()` is equal to `A()`, and an extension type
      // value is equal to its representation value. A subtype can't replace
      // the invocation either: it can change inference, as `[A.a]` is a list
      // of the subtype, and member lookup, and in an annotation the type
      // selects the declarations that it can be applied to. Types are not
      // normalized, so an equivalent type, such as `A<FutureOr<Object>>` for
      // `A<Object>`, doesn't match.
      // Such a constant also stops the search, so that only the first equal
      // constant can be suggested: a later one can differ in what equality
      // doesn't see, such as the order of map entries.
      if (field.type != type) return;
      rule.reportAtSourceRange(range, arguments: ['$typeName.${field.name}']);
      return;
    }
  }

  void _reportIfMatchingConstantExpression(
    Expression node, {
    required String typeName,
  }) {
    var type = node.staticType;
    if (type is! InterfaceType) return;

    _reportIfMatchingConstant(
      node,
      type: type,
      computeValue: () => node.computeConstantValue()?.value,
      range: SourceRange(node.offset, node.length),
      typeName: typeName,
    );
  }
}
