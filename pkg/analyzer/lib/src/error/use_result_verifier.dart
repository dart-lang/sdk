// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/listener.dart';

class UseResultVerifier {
  final DiagnosticReporter _diagnosticReporter;

  new(this._diagnosticReporter);

  void checkCallInvocation(CallInvocation node) {
    if (node.resolution case ExecutableInvocationResolution(:var element)) {
      _check(node, element);
    }
  }

  void checkConstructorInvocation(TypeQualifiedConstructorInvocation node) {
    var element = node.constructorReference.element;
    if (element == null) {
      return;
    }

    _check(node, element);
  }

  void checkNamedFunctionInvocation(NamedFunctionInvocation node) {
    if (node.resolution case ExecutableInvocationResolution(:var element)) {
      _check(node, element, nameToken: node.name);
    }
  }

  void checkNameExpression(Expression node, NamedReadResolution? resolution) {
    if (node.parent2 is CallInvocation) {
      return;
    }
    if (resolution?.element case var element?) {
      _check(node, element);
    }
  }

  void checkPropertyExtraction(PropertyExtraction node) {
    if (node.resolution?.element case var element?) {
      _check(node, element, nameToken: node.name);
    }
  }

  void _check(AstNode node, Element element, {Token? nameToken}) {
    var parent = node.parent2;
    if (parent is CommentReference) {
      // Don't flag references in comments.
      return;
    }
    if (parent is ShowCombinator || parent is HideCombinator) {
      return;
    }

    var annotation = _getUseResultMetadata(element);
    if (annotation == null) {
      return;
    }

    if (_passesUsingParam(node, annotation)) {
      return;
    }

    if (_isUsed(node)) {
      return;
    }

    var toAnnotate = nameToken ?? node.nodeToAnnotate;
    var displayName = switch (toAnnotate) {
      Token(:var lexeme) => lexeme,
      UnqualifiedNameExpression(:var name) => name.lexeme,
      _ => element.displayName,
    };

    var message = annotation.useResultMessage;
    if (message == null || message.isEmpty) {
      _diagnosticReporter.report(
        diag.unusedResult.withArguments(name: displayName).at(toAnnotate),
      );
    } else {
      _diagnosticReporter.report(
        diag.unusedResultWithMessage
            .withArguments(name: displayName, message: message)
            .at(toAnnotate),
      );
    }
  }

  bool _passesUsingParam(AstNode node, ElementAnnotation annotation) {
    var argumentList = switch (node) {
      ConstructorInvocation(:var argumentList) => argumentList,
      FunctionInvocation(:var argumentList) => argumentList,
      _ => null,
    };
    if (argumentList is! ArgumentListImpl) return false;

    var unlessParam = annotation.useResultUnlessParameter;
    if (unlessParam == null) {
      return false;
    }

    var parameters = argumentList.correspondingStaticParameters;
    if (parameters == null) {
      return false;
    }

    for (var param in parameters) {
      var name = param?.name;
      if (unlessParam == name) {
        return true;
      }
    }

    return false;
  }

  static ElementAnnotation? _getUseResultMetadata(Element element) {
    // Implicit getters/setters, also through combined member signatures.
    if (element is PropertyAccessorElement &&
        element.baseElement.isOriginVariable) {
      element = element.variable;
    }

    var annotations = element.metadata.annotations;
    for (int i = 0; i < annotations.length; i++) {
      var annotation = annotations[i];
      if (annotation.isUseResult) return annotation;
    }
    return null;
  }

  /// Most contexts use the value of [node]. Only handle contexts that discard
  /// it or where the answer depends on how the enclosing expression is used.
  static bool _isUsed(AstNode node) {
    var parent = node.parent2;
    if (parent == null ||
        parent is ExpressionStatement ||
        parent is CascadeSection) {
      return false;
    }

    if (parent is ForParts) {
      // The initializer and updaters are evaluated for their side effects.
      return parent.condition2 == node;
    }

    if (parent is ConditionalExpression) {
      return parent.condition2 == node || _isUsed(parent);
    }

    if (parent is AnonymousExpressionBody || parent is SwitchExpressionCase) {
      // The value is the value of the anonymous method invocation, or of the
      // switch expression.
      var enclosing = parent.parent2;
      if (enclosing == null) return false;
      return _isUsed(enclosing);
    }

    if (parent is AsExpression ||
        parent is AwaitExpression ||
        parent is FunctionInstantiation ||
        parent is LogicalNot ||
        parent is NullAssertionExpression ||
        parent is ParenthesizedExpression ||
        parent is UnaryOperatorInvocation) {
      return _isUsed(parent);
    }

    return true;
  }
}

extension on ElementAnnotation {
  String? get useResultMessage {
    if (element is GetterElement) {
      return null;
    }
    return computeConstantValue()?.getField('message')?.toStringValue();
  }

  String? get useResultUnlessParameter {
    return computeConstantValue()
        ?.getField('parameterDefined')
        ?.toStringValue();
  }
}

extension on AstNode {
  SyntacticEntity get nodeToAnnotate => switch (this) {
    ReceiverMethodInvocation node => node.name,
    CallInvocation(receiver: ReceiverPropertyExtraction(:var name)) => name,
    CallInvocation node => node.receiver.nodeToAnnotate,
    _ => this,
  };
}
