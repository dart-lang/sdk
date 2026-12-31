// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
// ignore: implementation_imports
import 'package:analyzer/src/dart/ast/ast.dart';
// ignore: implementation_imports
import 'package:analyzer/src/dart/element/element.dart';
import 'package:collection/collection.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;
import '../extensions.dart';

const _desc = r'Specify type annotations.';

class StrictTopLevelInference extends MultiAnalysisRule {
  new() : super(name: LintNames.strict_top_level_inference, description: _desc);

  @override
  List<DiagnosticCode> get diagnosticCodes => [
    diag.strictTopLevelInferenceAddType,
    diag.strictTopLevelInferenceReplaceKeyword,
    diag.strictTopLevelInferenceSplitToTypes,
  ];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this, context);
    registry.addConstructorDeclaration(this, visitor);
    registry.addFunctionDeclaration(this, visitor);
    registry.addMethodDeclaration(this, visitor);
    registry.addPrimaryConstructorDeclaration(this, visitor);
    registry.addVariableDeclarationList(this, visitor);
  }
}

class _Visitor(final MultiAnalysisRule rule, final RuleContext context)
    extends SimpleAstVisitor<void> {
  final bool _wildCardVariablesEnabled = context.isFeatureEnabled(
    Feature.wildcard_variables,
  );

  bool isWildcardIdentifier(String lexeme) =>
      _wildCardVariablesEnabled && lexeme == '_';

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    _checkFormalParameters(node.parameters.parameters);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.parent is! CompilationUnit) return;
    if (node.returnType == null &&
        !node.isSetter &&
        node.name.type != TokenType.INDEX_EQ) {
      _report(node.name);
    }

    if (node.functionExpression.formalParameters case var parameters?) {
      _checkFormalParameters(parameters.parameters);
    }
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    var fragment = node.declaredFragment;
    if (fragment is PropertyAccessorFragment) {
      var element = fragment.element;
      if (node.isGetter) {
        _checkGetter(node, element);
      } else {
        _checkSetter(node, element);
      }
    } else if (fragment is MethodFragmentImpl) {
      _checkMethod(node, fragment);
    }
  }

  @override
  void visitPrimaryConstructorDeclaration(PrimaryConstructorDeclaration node) {
    _checkFormalParameters(node.formalParameters.parameters);
  }

  @override
  void visitVariableDeclarationList(VariableDeclarationList node) {
    if (node.type != null) return;
    if (node.parent is! TopLevelVariableDeclaration &&
        node.parent is! FieldDeclaration) {
      return;
    }
    var variablesMissingAnInitializer = node.variables
        .where((v) => v.initializer == null)
        .toList();

    if (variablesMissingAnInitializer.isEmpty) return;

    // At this point, we know that a type was not specified for the declaration
    // list, and at least one of the variables declared does not have an
    // initializer.

    if (node.variables.length == 1) {
      var variable = node.variables.single;
      var overriddenMember =
          variable.declaredFragment?.element.overriddenMember;
      if (overriddenMember == null) {
        _report(variable.name, keyword: node.keyword);
      }
    } else {
      // Handle the multiple-variable case separately so that we can instead
      // report `LinterLintCode.strict_top_level_inference_split_to_types`.
      for (var variable in variablesMissingAnInitializer) {
        var overriddenMember =
            variable.declaredFragment?.element.overriddenMember;
        if (overriddenMember == null) {
          rule.reportAtToken(
            variable.name,
            diagnosticCode: diag.strictTopLevelInferenceSplitToTypes,
          );
        }
      }
    }
  }

  void _checkFormalParameters(
    List<FormalParameter> parameters, {
    ExecutableElement? overriddenMember,
  }) {
    for (var i = 0; i < parameters.length; i++) {
      var parameter = parameters[i];
      var parameterName = parameter.name;
      if (parameterName == null) continue;
      if (isWildcardIdentifier(parameterName.lexeme)) continue;

      if (parameter is! RegularFormalParameterImpl ||
          parameter.functionTypedSuffix != null) {
        // Every type of parameter other than simple formal parameters get a type
        // one way or another:
        // * Field formal parameters have an explicit type or it is derived from
        //   the field type.
        // * Super formal parameters have an explicit type or it is derived from
        //   the super constructor's corresponding parameter's type.
        // * Function-typed formal parameters have a function type, possibly with
        //   implicit return and parameter types.
        return;
      }

      if (parameter.type != null) return;
      if (parameter.isDeclaringFieldTypeInferred) continue;
      if (overriddenMember == null) {
        _report(parameterName, keyword: parameter.constFinalOrVarKeyword);
      } else {
        if (parameter.isPositional) {
          if (overriddenMember.formalParameters.length <= i ||
              overriddenMember.formalParameters[i].isNamed) {
            // The overridden member does not have a corresponding parameter.
            _report(parameterName, keyword: parameter.constFinalOrVarKeyword);
          }
        } else {
          var overriddenParameter = overriddenMember.formalParameters
              .firstWhereOrNull((p) => p.isNamed);
          if (overriddenParameter == null) {
            // The overridden member does not have a corresponding parameter.
            _report(parameterName, keyword: parameter.constFinalOrVarKeyword);
          }
        }
      }
    }
  }

  void _checkGetter(MethodDeclaration node, PropertyAccessorElement element) {
    if (node.returnType != null) return;

    if (!_isOverride(node, element)) {
      rule.reportAtToken(
        node.name,
        diagnosticCode: diag.strictTopLevelInferenceAddType,
      );
    }
  }

  void _checkMethod(MethodDeclaration node, MethodFragmentImpl fragment) {
    var element = fragment.element;
    if (element.typeInferenceError != null) {
      // Inferring the return type and/or one or more parameter types resulted
      // in a type inference error. Do not report lint in this case.
      return;
    }

    var container = fragment.enclosingFragment.element;
    var noOverride =
        node.isStatic ||
        container is ExtensionElement ||
        container is ExtensionTypeElement;

    if (noOverride) {
      if (node.returnType == null && node.name.type != TokenType.INDEX_EQ) {
        rule.reportAtToken(
          node.name,
          diagnosticCode: diag.strictTopLevelInferenceAddType,
        );
      }
      if (node.parameters case var parameters?) {
        _checkFormalParameters(parameters.parameters);
      }
    } else {
      var overriddenMember = node.declaredFragment?.element.overriddenMember;
      if (overriddenMember == null &&
          node.returnType == null &&
          node.name.type != TokenType.INDEX_EQ &&
          (!container.isReflectiveTest ||
              (!node.name.lexeme.startsWith('test_') &&
                  !node.name.lexeme.startsWith('solo_test_')))) {
        _report(node.name);
      }
      if (node.parameters case var parameters?) {
        _checkFormalParameters(
          parameters.parameters,
          overriddenMember: overriddenMember,
        );
      }
    }
  }

  void _checkSetter(MethodDeclaration node, PropertyAccessorElement element) {
    var parameter = node.parameters?.parameters.firstOrNull;
    if (parameter is! RegularFormalParameter) return;
    if (parameter.functionTypedSuffix != null) return;
    if (parameter.type != null) return;

    if (!_isOverride(node, element)) {
      rule.reportAtToken(
        node.name,
        diagnosticCode: diag.strictTopLevelInferenceAddType,
      );
    }
  }

  bool _isOverride(MethodDeclaration node, PropertyAccessorElement element) {
    var container = element.enclosingElement2;
    if (node.isStatic) return false;
    if (container is ExtensionElement) return false;
    if (container is ExtensionTypeElement) return false;
    var overriddenMember = node.declaredFragment?.element.overriddenMember;
    return overriddenMember != null;
  }

  void _report(Token errorToken, {Token? keyword}) {
    if (keyword == null || keyword.type == Keyword.FINAL) {
      rule.reportAtToken(
        errorToken,
        diagnosticCode: diag.strictTopLevelInferenceAddType,
      );
    } else if (keyword.type == Keyword.VAR) {
      rule.reportAtToken(
        errorToken,
        arguments: [keyword.lexeme],
        diagnosticCode: diag.strictTopLevelInferenceReplaceKeyword,
      );
    }
  }
}
