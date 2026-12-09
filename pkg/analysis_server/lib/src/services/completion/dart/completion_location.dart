// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/src/utilities/extensions/flutter.dart';

/// The locations at which completions can be requested.
enum CompletionLocation {
  annotationName,
  argumentListAnnotationNamed,
  argumentListAnnotationUnnamed,
  argumentListConstructorNamed,
  argumentListConstructorRedirectNamed,
  argumentListConstructorRedirectUnnamed,
  argumentListConstructorUnnamed,
  argumentListEnumConstantArgumentsNamed,
  argumentListEnumConstantArgumentsUnnamed,
  argumentListExtensionOverrideNamed,
  argumentListExtensionOverrideUnnamed,
  argumentListFunctionNamed,
  argumentListFunctionUnnamed,
  argumentListMethodNamed,
  argumentListMethodUnnamed,
  argumentListWidgetConstructorNamed,
  argumentListWidgetConstructorUnnamed,
  asExpressionType,
  assertInitializerCondition,
  assertInitializerMessage,
  assertStatementCondition,
  assertStatementMessage,
  // TODO(dantup): This is only used in the table generator.
  assignedVariablePatternIdentifier,
  assignmentExpressionRightHandSide,
  awaitExpressionExpression,
  binaryExpressionAmpersandAmpersandRightOperand,
  binaryExpressionAmpersandRightOperand,
  binaryExpressionBangEqRightOperand,
  binaryExpressionBarBarRightOperand,
  binaryExpressionBarRightOperand,
  binaryExpressionCaretRightOperand,
  binaryExpressionEqEqRightOperand,
  binaryExpressionGtEqRightOperand,
  binaryExpressionGtGtGtRightOperand,
  binaryExpressionGtGtRightOperand,
  binaryExpressionGtRightOperand,
  binaryExpressionLtEqRightOperand,
  binaryExpressionLtLtRightOperand,
  binaryExpressionLtRightOperand,
  binaryExpressionMinusRightOperand,
  binaryExpressionPercentRightOperand,
  binaryExpressionPlusRightOperand,
  binaryExpressionQuestionQuestionRightOperand,
  binaryExpressionSlashRightOperand,
  binaryExpressionStarRightOperand,
  binaryExpressionTildeSlashRightOperand,
  // TODO(dantup): This is only used in the table generator.
  blockFunctionBodyStart,
  blockStatement,
  // TODO(dantup): This is only used in the table generator.
  booleanLiteralStart,
  cascadeExpressionCascadeSection,
  caseClausePattern,
  castPatternType,
  catchClauseExceptionType,
  classDeclarationExtends,
  classDeclarationMember,
  classDeclarationName,
  classDeclarationWith,
  // TODO(dantup): This is only used in the table generator.
  classTypeAliasSuperclass,
  // TODO(dantup): This is only used in the table generator.
  classTypeAliasWith,
  commentReferenceIdentifier,
  compilationUnitDeclaration,

  /// The location after at least one directive and before the first
  /// declaration in a file.
  compilationUnitDirective,

  /// The location at the start of a file, before any directives or
  /// declarations.
  compilationUnitStart,

  conditionalExpressionElseExpression,
  conditionalExpressionThenExpression,
  constantPatternExpression,
  constructorDeclarationInitializer,
  // TODO(dantup): This is only used in the table generator.
  constructorDeclarationReturnType,
  constructorFieldInitializerExpression,
  // This is only used in the completion code (no relevance data).
  constructorSelectorName,
  declaredVariablePatternType,
  defaultFormalParameterDefaultValue,
  doStatementBody,
  doStatementCondition,
  dotShorthandConstructorInvocationConstructorName,
  dotShorthandInvocationMemberName,
  dotShorthandPropertyAccessPropertyName,
  enumDeclarationMember,
  enumDeclarationName,
  // TODO(dantup): This is only used in the table generator.
  expression,
  expressionFunctionBodyExpression,
  // TODO(dantup): This is only used in the table generator.
  expressionFunctionBodyStart,
  expressionStatementExpression,
  extendsClauseSuperclass,
  extensionDeclarationMember,
  extensionOnClauseExtendedType,
  extensionTypeDeclarationMember,
  fieldDeclarationFields,
  forEachPartsIterable,
  forEachPartsWithDeclarationLoopVariable,
  forEachPartsWithIdentifierIdentifier,
  forEachPartsWithPatternIterable,
  // TODO(dantup): This is only used in the table generator.
  forEachPartsWithPatternPattern,
  forElementBody,
  // TODO(dantup): This is only used in the table generator.
  forElementForLoopParts,
  forPartsCondition,
  forPartsUpdater,
  forStatementBody,
  forStatementForLoopParts,
  formalParameterListParameter,
  functionDeclarationReturnType,
  genericTypeAliasType,
  hideCombinatorHiddenName,

  /// The location immediately after the `then` element of an `if` element
  /// that does not yet have an `else` clause (`[if (c) a ^]`).
  ifElementAfterThen,

  ifElementCondition,
  ifElementElseElement,
  ifElementThenElement,

  /// The location immediately after the `then` statement of an `if` statement
  /// that does not yet have an `else` clause (`if (c) {} ^`), where either
  /// `else` or the next statement can appear.
  ifStatementAfterThen,

  ifStatementCondition,
  ifStatementElseStatement,
  ifStatementThenStatement,
  implementsClauseInterface,
  // TODO(dantup): This is only used in the table generator.
  importDirectiveCombinator,
  importDirectiveConfigurations,
  importDirectiveDeferred,
  importDirectivePrefix,
  importDirectiveUri,
  indexExpressionIndex,
  instanceCreationExpressionConstructorName,
  interpolationExpressionExpression,
  isExpressionType,
  labeledStatementStatement,
  listLiteralElement,
  listPatternElement,
  logicalAndPatternRightOperand,
  logicalOrPatternRightOperand,
  mapLiteralEntryValue,
  mapPatternEntryKey,
  mapPatternEntryValue,
  // TODO(dantup): This is only used in the table generator.
  methodDeclarationReturnType,
  mixinDeclarationMember,
  mixinDeclarationName,
  mixinDeclarationOn,
  nullAwareElementValue,
  // This is only used in the completion code (no relevance data).
  objectPatternFieldName,
  objectPatternType,
  onClauseSuperclassConstraint,
  parenthesizedExpressionExpression,
  parenthesizedPatternPattern,
  patternAssignmentExpression,
  patternFieldPattern,
  patternVariableDeclarationExpression,
  // TODO(dantup): This is only used in the table generator.
  patternVariableDeclarationPattern,
  prefixExpressionBangOperand,
  prefixExpressionMinusMinusOperand,
  prefixExpressionMinusOperand,
  prefixExpressionPlusPlusOperand,
  prefixExpressionTildeOperand,
  // This is only used in the completion code (no relevance data).
  primaryConstructorDeclarationFieldName,
  primaryConstructorDeclarationFieldType,
  propertyAccessPropertyName,
  recordLiteralFields,
  recordTypeAnnotationFields,
  // This is only used in the completion code (no relevance data).
  recordTypeAnnotationNamedFieldName,
  relationalPatternBangEqOperand,
  relationalPatternEqEqOperand,
  relationalPatternGtEqOperand,
  relationalPatternGtOperand,
  relationalPatternLtEqOperand,
  relationalPatternLtOperand,
  restPatternElementPattern,
  returnStatementExpression,
  setOrMapLiteralElement,
  showCombinatorShownName,
  // TODO(dantup): This is only used in the table generator.
  simpleFormalParameterType,
  spreadElementExpression,
  // TODO(dantup): This is only used in the table generator.
  statement,
  // TODO(dantup): This is only used in the table generator.
  switchCaseExpression,

  /// The expression of a `switch` expression case whose pattern does not
  /// declare any pattern variables.
  switchExpressionCaseExpression,

  /// The expression of a `switch` expression case whose pattern declares at
  /// least one pattern variable.
  switchExpressionCaseExpressionWithPatternVariables,

  switchExpressionExpression,
  switchExpressionPattern,
  switchMemberStatement,
  switchPatternCasePattern,
  switchStatementExpression,
  throwExpressionExpression,

  /// The location after at least one `on` or `catch` clause of a `try`
  /// statement (before any `finally` clause, e.g. `try {} catch (e) {} ^`),
  /// where another `on`/`catch`, `finally`, or the next statement can appear.
  tryStatementCatch,

  /// The location immediately after the `try` block before any `on`, `catch`,
  /// or `finally` clause (`try {} ^`), where a clause keyword is required.
  tryStatementTry,

  typeArgumentListArgument,
  typeParameterBound,
  variableDeclarationInitializer,
  variableDeclarationListType,
  whenClauseExpression,
  whileStatementBody,
  whileStatementCondition,
  wildcardPatternType,
  withClauseMixinType,
  yieldStatementExpression;

  /// Returns the location of an argument in [node].
  ///
  /// The location encodes whether the argument [isNamed].
  static CompletionLocation? argumentList(
    ArgumentList node, {
    required bool isNamed,
  }) {
    return switch (node.parent) {
      Annotation() => .argumentListAnnotation(isNamed: isNamed),
      DotShorthandConstructorInvocation(:var staticType) ||
      InstanceCreationExpression(:var staticType) =>
        staticType.isWidgetType
            ? .argumentListWidgetConstructor(isNamed: isNamed)
            : .argumentListConstructor(isNamed: isNamed),
      DotShorthandInvocation() ||
      MethodInvocation() => .argumentListMethod(isNamed: isNamed),
      EnumConstantArguments() => .argumentListEnumConstantArguments(
        isNamed: isNamed,
      ),
      ExtensionOverride() => .argumentListExtensionOverride(isNamed: isNamed),
      FunctionExpressionInvocation() => .argumentListFunction(isNamed: isNamed),
      RedirectingConstructorInvocation() || SuperConstructorInvocation() =>
        .argumentListConstructorRedirect(isNamed: isNamed),
      _ => null,
    };
  }

  static CompletionLocation argumentListAnnotation({required bool isNamed}) =>
      isNamed
      ? CompletionLocation.argumentListAnnotationNamed
      : CompletionLocation.argumentListAnnotationUnnamed;

  static CompletionLocation argumentListConstructor({required bool isNamed}) =>
      isNamed
      ? CompletionLocation.argumentListConstructorNamed
      : CompletionLocation.argumentListConstructorUnnamed;

  static CompletionLocation argumentListConstructorRedirect({
    required bool isNamed,
  }) => isNamed
      ? CompletionLocation.argumentListConstructorRedirectNamed
      : CompletionLocation.argumentListConstructorRedirectUnnamed;

  static CompletionLocation argumentListEnumConstantArguments({
    required bool isNamed,
  }) => isNamed
      ? CompletionLocation.argumentListEnumConstantArgumentsNamed
      : CompletionLocation.argumentListEnumConstantArgumentsUnnamed;

  static CompletionLocation argumentListExtensionOverride({
    required bool isNamed,
  }) => isNamed
      ? CompletionLocation.argumentListExtensionOverrideNamed
      : CompletionLocation.argumentListExtensionOverrideUnnamed;

  static CompletionLocation argumentListFunction({required bool isNamed}) =>
      isNamed
      ? CompletionLocation.argumentListFunctionNamed
      : CompletionLocation.argumentListFunctionUnnamed;

  static CompletionLocation argumentListMethod({required bool isNamed}) =>
      isNamed
      ? CompletionLocation.argumentListMethodNamed
      : CompletionLocation.argumentListMethodUnnamed;

  static CompletionLocation argumentListWidgetConstructor({
    required bool isNamed,
  }) => isNamed
      ? CompletionLocation.argumentListWidgetConstructorNamed
      : CompletionLocation.argumentListWidgetConstructorUnnamed;

  /// Returns the location of the right operand of a binary expression whose
  /// operator is [operator], or `null` if [operator] does not have a location.
  static CompletionLocation? binaryExpressionRightOperand(TokenType operator) {
    return switch (operator) {
      TokenType.AMPERSAND =>
        CompletionLocation.binaryExpressionAmpersandRightOperand,
      TokenType.AMPERSAND_AMPERSAND =>
        CompletionLocation.binaryExpressionAmpersandAmpersandRightOperand,
      TokenType.BANG_EQ =>
        CompletionLocation.binaryExpressionBangEqRightOperand,
      TokenType.BAR => CompletionLocation.binaryExpressionBarRightOperand,
      TokenType.BAR_BAR =>
        CompletionLocation.binaryExpressionBarBarRightOperand,
      TokenType.CARET => CompletionLocation.binaryExpressionCaretRightOperand,
      TokenType.EQ_EQ => CompletionLocation.binaryExpressionEqEqRightOperand,
      TokenType.GT => CompletionLocation.binaryExpressionGtRightOperand,
      TokenType.GT_EQ => CompletionLocation.binaryExpressionGtEqRightOperand,
      TokenType.GT_GT => CompletionLocation.binaryExpressionGtGtRightOperand,
      TokenType.GT_GT_GT =>
        CompletionLocation.binaryExpressionGtGtGtRightOperand,
      TokenType.LT => CompletionLocation.binaryExpressionLtRightOperand,
      TokenType.LT_EQ => CompletionLocation.binaryExpressionLtEqRightOperand,
      TokenType.LT_LT => CompletionLocation.binaryExpressionLtLtRightOperand,
      TokenType.MINUS => CompletionLocation.binaryExpressionMinusRightOperand,
      TokenType.PERCENT =>
        CompletionLocation.binaryExpressionPercentRightOperand,
      TokenType.PLUS => CompletionLocation.binaryExpressionPlusRightOperand,
      TokenType.QUESTION_QUESTION =>
        CompletionLocation.binaryExpressionQuestionQuestionRightOperand,
      TokenType.SLASH => CompletionLocation.binaryExpressionSlashRightOperand,
      TokenType.STAR => CompletionLocation.binaryExpressionStarRightOperand,
      TokenType.TILDE_SLASH =>
        CompletionLocation.binaryExpressionTildeSlashRightOperand,
      _ => null,
    };
  }

  /// Returns the location of the operand of a prefix expression whose operator
  /// is [operator], or `null` if [operator] does not have a location.
  static CompletionLocation? prefixExpressionOperand(TokenType operator) {
    return switch (operator) {
      TokenType.BANG => CompletionLocation.prefixExpressionBangOperand,
      TokenType.MINUS => CompletionLocation.prefixExpressionMinusOperand,
      TokenType.MINUS_MINUS =>
        CompletionLocation.prefixExpressionMinusMinusOperand,
      TokenType.PLUS_PLUS => CompletionLocation.prefixExpressionPlusPlusOperand,
      TokenType.TILDE => CompletionLocation.prefixExpressionTildeOperand,
      _ => null,
    };
  }

  /// Returns the location of the operand of a relational pattern whose operator
  /// is [operator], or `null` if [operator] does not have a location.
  static CompletionLocation? relationalPatternOperatorOperand(
    TokenType operator,
  ) {
    return switch (operator) {
      TokenType.BANG_EQ => CompletionLocation.relationalPatternBangEqOperand,
      TokenType.EQ_EQ => CompletionLocation.relationalPatternEqEqOperand,
      TokenType.GT => CompletionLocation.relationalPatternGtOperand,
      TokenType.GT_EQ => CompletionLocation.relationalPatternGtEqOperand,
      TokenType.LT => CompletionLocation.relationalPatternLtOperand,
      TokenType.LT_EQ => CompletionLocation.relationalPatternLtEqOperand,
      _ => null,
    };
  }
}
