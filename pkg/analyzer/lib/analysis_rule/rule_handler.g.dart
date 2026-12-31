// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// THIS FILE IS GENERATED. DO NOT EDIT.
//
// Run 'dart pkg/analyzer/tool/ast/generate.dart' to update.

part of 'rule_handler.dart';

/// The handler of [AdjacentStrings] nodes.
@experimental
abstract interface class AdjacentStringsHandler implements RuleHandler {
  void handleAdjacentStrings(AdjacentStrings node);
}

/// The handler of [Annotation] nodes.
@experimental
abstract interface class AnnotationHandler implements RuleHandler {
  void handleAnnotation(Annotation node);
}

/// The handler of [AnonymousBlockBody] nodes.
@experimental
abstract interface class AnonymousBlockBodyHandler implements RuleHandler {
  void handleAnonymousBlockBody(AnonymousBlockBody node);
}

/// The handler of [AnonymousExpressionBody] nodes.
@experimental
abstract interface class AnonymousExpressionBodyHandler implements RuleHandler {
  void handleAnonymousExpressionBody(AnonymousExpressionBody node);
}

/// The handler of [AnonymousMethodInvocation] nodes.
@experimental
abstract interface class AnonymousMethodInvocationHandler
    implements RuleHandler {
  void handleAnonymousMethodInvocation(AnonymousMethodInvocation node);
}

/// The handler of [ArgumentList] nodes.
@experimental
abstract interface class ArgumentListHandler implements RuleHandler {
  void handleArgumentList(ArgumentList node);
}

/// The handler of [AsExpression] nodes.
@experimental
abstract interface class AsExpressionHandler implements RuleHandler {
  void handleAsExpression(AsExpression node);
}

/// The handler of [AssertInitializer] nodes.
@experimental
abstract interface class AssertInitializerHandler implements RuleHandler {
  void handleAssertInitializer(AssertInitializer node);
}

/// The handler of every node kind that is a [Assertion]:
/// - [AssertInitializer]
/// - [AssertStatement]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class AssertionHandler implements RuleHandler {
  void handleAssertion(Assertion node);
}

/// The handler of [AssertStatement] nodes.
@experimental
abstract interface class AssertStatementHandler implements RuleHandler {
  void handleAssertStatement(AssertStatement node);
}

/// The handler of [AssignedVariablePattern] nodes.
@experimental
abstract interface class AssignedVariablePatternHandler implements RuleHandler {
  void handleAssignedVariablePattern(AssignedVariablePattern node);
}

/// The handler of every node kind that is a [AssignmentExpression2]:
/// - [CompoundAssignment]
/// - [DirectAssignment]
/// - [IfNullAssignment]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class AssignmentExpression2Handler implements RuleHandler {
  void handleAssignmentExpression2(AssignmentExpression2 node);
}

/// The handler of every node kind that is a [AssignmentTarget]:
/// - [CascadeIndexAssignmentTarget]
/// - [CascadePropertyAssignmentTarget]
/// - [ImportPrefixedAssignmentTarget]
/// - [InvalidExpressionAssignmentTarget]
/// - [InvalidExtensionOverrideAssignmentTarget]
/// - [InvalidSuperAssignmentTarget]
/// - [ParsedNameAccessAssignmentTarget]
/// - [ReceiverIndexAssignmentTarget]
/// - [ReceiverPropertyAssignmentTarget]
/// - [UnqualifiedNameAssignmentTarget]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class AssignmentTargetHandler implements RuleHandler {
  void handleAssignmentTarget(AssignmentTarget node);
}

/// The handler of [AwaitExpression] nodes.
@experimental
abstract interface class AwaitExpressionHandler implements RuleHandler {
  void handleAwaitExpression(AwaitExpression node);
}

/// The handler of [BinaryOperatorInvocation] nodes.
@experimental
abstract interface class BinaryOperatorInvocationHandler
    implements RuleHandler {
  void handleBinaryOperatorInvocation(BinaryOperatorInvocation node);
}

/// The handler of [BlockEnumDeclarationBody] nodes.
@experimental
abstract interface class BlockEnumDeclarationBodyHandler
    implements RuleHandler {
  void handleBlockEnumDeclarationBody(BlockEnumDeclarationBody node);
}

/// The handler of [BlockFunctionBody] nodes.
@experimental
abstract interface class BlockFunctionBodyHandler implements RuleHandler {
  void handleBlockFunctionBody(BlockFunctionBody node);
}

/// The handler of [Block] nodes.
@experimental
abstract interface class BlockHandler implements RuleHandler {
  void handleBlock(Block node);
}

/// The handler of [BlockInstanceDeclarationBody] nodes.
@experimental
abstract interface class BlockInstanceDeclarationBodyHandler
    implements RuleHandler {
  void handleBlockInstanceDeclarationBody(BlockInstanceDeclarationBody node);
}

/// The handler of [BooleanLiteral] nodes.
@experimental
abstract interface class BooleanLiteralHandler implements RuleHandler {
  void handleBooleanLiteral(BooleanLiteral node);
}

/// The handler of [BreakStatement] nodes.
@experimental
abstract interface class BreakStatementHandler implements RuleHandler {
  void handleBreakStatement(BreakStatement node);
}

/// The handler of [CallInvocation] nodes.
@experimental
abstract interface class CallInvocationHandler implements RuleHandler {
  void handleCallInvocation(CallInvocation node);
}

/// The handler of [CascadeExpression] nodes.
@experimental
abstract interface class CascadeExpressionHandler implements RuleHandler {
  void handleCascadeExpression(CascadeExpression node);
}

/// The handler of [CascadeIndexAssignmentTarget] nodes.
@experimental
abstract interface class CascadeIndexAssignmentTargetHandler
    implements RuleHandler {
  void handleCascadeIndexAssignmentTarget(CascadeIndexAssignmentTarget node);
}

/// The handler of [CascadeIndexExpression] nodes.
@experimental
abstract interface class CascadeIndexExpressionHandler implements RuleHandler {
  void handleCascadeIndexExpression(CascadeIndexExpression node);
}

/// The handler of [CascadeMethodInvocation] nodes.
@experimental
abstract interface class CascadeMethodInvocationHandler implements RuleHandler {
  void handleCascadeMethodInvocation(CascadeMethodInvocation node);
}

/// The handler of [CascadePropertyAssignmentTarget] nodes.
@experimental
abstract interface class CascadePropertyAssignmentTargetHandler
    implements RuleHandler {
  void handleCascadePropertyAssignmentTarget(
    CascadePropertyAssignmentTarget node,
  );
}

/// The handler of [CascadePropertyExtraction] nodes.
@experimental
abstract interface class CascadePropertyExtractionHandler
    implements RuleHandler {
  void handleCascadePropertyExtraction(CascadePropertyExtraction node);
}

/// The handler of [CascadeSection] nodes.
@experimental
abstract interface class CascadeSectionHandler implements RuleHandler {
  void handleCascadeSection(CascadeSection node);
}

/// The handler of [CaseClause] nodes.
@experimental
abstract interface class CaseClauseHandler implements RuleHandler {
  void handleCaseClause(CaseClause node);
}

/// The handler of [CastPattern] nodes.
@experimental
abstract interface class CastPatternHandler implements RuleHandler {
  void handleCastPattern(CastPattern node);
}

/// The handler of [CatchClause] nodes.
@experimental
abstract interface class CatchClauseHandler implements RuleHandler {
  void handleCatchClause(CatchClause node);
}

/// The handler of [CatchClauseParameter] nodes.
@experimental
abstract interface class CatchClauseParameterHandler implements RuleHandler {
  void handleCatchClauseParameter(CatchClauseParameter node);
}

/// The handler of [ClassDeclaration2] nodes.
@experimental
abstract interface class ClassDeclaration2Handler implements RuleHandler {
  void handleClassDeclaration2(ClassDeclaration2 node);
}

/// The handler of [ClassTypeAlias2] nodes.
@experimental
abstract interface class ClassTypeAlias2Handler implements RuleHandler {
  void handleClassTypeAlias2(ClassTypeAlias2 node);
}

/// The handler of every node kind that is a [Combinator]:
/// - [HideCombinator]
/// - [ShowCombinator]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class CombinatorHandler implements RuleHandler {
  void handleCombinator(Combinator node);
}

/// The handler of [CombinatorName] nodes.
@experimental
abstract interface class CombinatorNameHandler implements RuleHandler {
  void handleCombinatorName(CombinatorName node);
}

/// The handler of [Comment] nodes.
@experimental
abstract interface class CommentHandler implements RuleHandler {
  void handleComment(Comment node);
}

/// The handler of [CommentReferenceComponent] nodes.
@experimental
abstract interface class CommentReferenceComponentHandler
    implements RuleHandler {
  void handleCommentReferenceComponent(CommentReferenceComponent node);
}

/// The handler of [CommentReference] nodes.
@experimental
abstract interface class CommentReferenceHandler implements RuleHandler {
  void handleCommentReference(CommentReference node);
}

/// The handler of [CommentReferenceTypeArgumentList] nodes.
@experimental
abstract interface class CommentReferenceTypeArgumentListHandler
    implements RuleHandler {
  void handleCommentReferenceTypeArgumentList(
    CommentReferenceTypeArgumentList node,
  );
}

/// The handler of [CompilationUnit] nodes.
@experimental
abstract interface class CompilationUnitHandler implements RuleHandler {
  void handleCompilationUnit(CompilationUnit node);
}

/// The handler of [CompoundAssignment] nodes.
@experimental
abstract interface class CompoundAssignmentHandler implements RuleHandler {
  void handleCompoundAssignment(CompoundAssignment node);
}

/// The handler of [ConditionalExpression] nodes.
@experimental
abstract interface class ConditionalExpressionHandler implements RuleHandler {
  void handleConditionalExpression(ConditionalExpression node);
}

/// The handler of [Configuration] nodes.
@experimental
abstract interface class ConfigurationHandler implements RuleHandler {
  void handleConfiguration(Configuration node);
}

/// The handler of [ConstantPattern] nodes.
@experimental
abstract interface class ConstantPatternHandler implements RuleHandler {
  void handleConstantPattern(ConstantPattern node);
}

/// The handler of every node kind that is a [ConstructorDeclaration2]:
/// - [InBodyConstructorDeclaration]
/// - [PrimaryConstructorDeclaration]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class ConstructorDeclaration2Handler implements RuleHandler {
  void handleConstructorDeclaration2(ConstructorDeclaration2 node);
}

/// The handler of [ConstructorFieldInitializer] nodes.
@experimental
abstract interface class ConstructorFieldInitializerHandler
    implements RuleHandler {
  void handleConstructorFieldInitializer(ConstructorFieldInitializer node);
}

/// The handler of every node kind that is a [ConstructorInvocation]:
/// - [DotShorthandConstructorInvocation2]
/// - [TypeQualifiedConstructorInvocation]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class ConstructorInvocationHandler implements RuleHandler {
  void handleConstructorInvocation(ConstructorInvocation node);
}

/// The handler of [ConstructorQualifier] nodes.
@experimental
abstract interface class ConstructorQualifierHandler implements RuleHandler {
  void handleConstructorQualifier(ConstructorQualifier node);
}

/// The handler of [ConstructorReference2] nodes.
@experimental
abstract interface class ConstructorReference2Handler implements RuleHandler {
  void handleConstructorReference2(ConstructorReference2 node);
}

/// The handler of [ConstructorSelector] nodes.
@experimental
abstract interface class ConstructorSelectorHandler implements RuleHandler {
  void handleConstructorSelector(ConstructorSelector node);
}

/// The handler of [ConstructorTearOff] nodes.
@experimental
abstract interface class ConstructorTearOffHandler implements RuleHandler {
  void handleConstructorTearOff(ConstructorTearOff node);
}

/// The handler of [ContinueStatement] nodes.
@experimental
abstract interface class ContinueStatementHandler implements RuleHandler {
  void handleContinueStatement(ContinueStatement node);
}

/// The handler of [DeclaredIdentifier] nodes.
@experimental
abstract interface class DeclaredIdentifierHandler implements RuleHandler {
  void handleDeclaredIdentifier(DeclaredIdentifier node);
}

/// The handler of every node kind that is a [DeclaredVariable]:
/// - [Field2]
/// - [LocalVariable]
/// - [TopLevelVariable2]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class DeclaredVariableHandler implements RuleHandler {
  void handleDeclaredVariable(DeclaredVariable node);
}

/// The handler of [DeclaredVariablePattern] nodes.
@experimental
abstract interface class DeclaredVariablePatternHandler implements RuleHandler {
  void handleDeclaredVariablePattern(DeclaredVariablePattern node);
}

/// The handler of [DelimitedFormalParameters] nodes.
@experimental
abstract interface class DelimitedFormalParametersHandler
    implements RuleHandler {
  void handleDelimitedFormalParameters(DelimitedFormalParameters node);
}

/// The handler of [DirectAssignment] nodes.
@experimental
abstract interface class DirectAssignmentHandler implements RuleHandler {
  void handleDirectAssignment(DirectAssignment node);
}

/// The handler of [DoStatement] nodes.
@experimental
abstract interface class DoStatementHandler implements RuleHandler {
  void handleDoStatement(DoStatement node);
}

/// The handler of [DotShorthandConstructorInvocation2] nodes.
@experimental
abstract interface class DotShorthandConstructorInvocation2Handler
    implements RuleHandler {
  void handleDotShorthandConstructorInvocation2(
    DotShorthandConstructorInvocation2 node,
  );
}

/// The handler of [DotShorthandMethodInvocation] nodes.
@experimental
abstract interface class DotShorthandMethodInvocationHandler
    implements RuleHandler {
  void handleDotShorthandMethodInvocation(DotShorthandMethodInvocation node);
}

/// The handler of [DotShorthandNameExpression] nodes.
@experimental
abstract interface class DotShorthandNameExpressionHandler
    implements RuleHandler {
  void handleDotShorthandNameExpression(DotShorthandNameExpression node);
}

/// The handler of [DottedName] nodes.
@experimental
abstract interface class DottedNameHandler implements RuleHandler {
  void handleDottedName(DottedName node);
}

/// The handler of [DoubleLiteral] nodes.
@experimental
abstract interface class DoubleLiteralHandler implements RuleHandler {
  void handleDoubleLiteral(DoubleLiteral node);
}

/// The handler of [EmptyFunctionBody] nodes.
@experimental
abstract interface class EmptyFunctionBodyHandler implements RuleHandler {
  void handleEmptyFunctionBody(EmptyFunctionBody node);
}

/// The handler of [EmptyStatement] nodes.
@experimental
abstract interface class EmptyStatementHandler implements RuleHandler {
  void handleEmptyStatement(EmptyStatement node);
}

/// The handler of [EnumConstantArguments] nodes.
@experimental
abstract interface class EnumConstantArgumentsHandler implements RuleHandler {
  void handleEnumConstantArguments(EnumConstantArguments node);
}

/// The handler of [EnumConstantDeclaration2] nodes.
@experimental
abstract interface class EnumConstantDeclaration2Handler
    implements RuleHandler {
  void handleEnumConstantDeclaration2(EnumConstantDeclaration2 node);
}

/// The handler of [EnumDeclaration2] nodes.
@experimental
abstract interface class EnumDeclaration2Handler implements RuleHandler {
  void handleEnumDeclaration2(EnumDeclaration2 node);
}

/// The handler of [ExportDirective] nodes.
@experimental
abstract interface class ExportDirectiveHandler implements RuleHandler {
  void handleExportDirective(ExportDirective node);
}

/// The handler of [ExpressionFunctionBody] nodes.
@experimental
abstract interface class ExpressionFunctionBodyHandler implements RuleHandler {
  void handleExpressionFunctionBody(ExpressionFunctionBody node);
}

/// The handler of [ExpressionStatement] nodes.
@experimental
abstract interface class ExpressionStatementHandler implements RuleHandler {
  void handleExpressionStatement(ExpressionStatement node);
}

/// The handler of [ExtendsClause] nodes.
@experimental
abstract interface class ExtendsClauseHandler implements RuleHandler {
  void handleExtendsClause(ExtendsClause node);
}

/// The handler of [ExtensionDeclaration2] nodes.
@experimental
abstract interface class ExtensionDeclaration2Handler implements RuleHandler {
  void handleExtensionDeclaration2(ExtensionDeclaration2 node);
}

/// The handler of [ExtensionOnClause] nodes.
@experimental
abstract interface class ExtensionOnClauseHandler implements RuleHandler {
  void handleExtensionOnClause(ExtensionOnClause node);
}

/// The handler of [ExtensionOverride2] nodes.
@experimental
abstract interface class ExtensionOverride2Handler implements RuleHandler {
  void handleExtensionOverride2(ExtensionOverride2 node);
}

/// The handler of [ExtensionTypeDeclaration2] nodes.
@experimental
abstract interface class ExtensionTypeDeclaration2Handler
    implements RuleHandler {
  void handleExtensionTypeDeclaration2(ExtensionTypeDeclaration2 node);
}

/// The handler of [Field2] nodes.
@experimental
abstract interface class Field2Handler implements RuleHandler {
  void handleField2(Field2 node);
}

/// The handler of [FieldFormalParameter] nodes.
@experimental
abstract interface class FieldFormalParameterHandler implements RuleHandler {
  void handleFieldFormalParameter(FieldFormalParameter node);
}

/// The handler of [FieldsDeclaration] nodes.
@experimental
abstract interface class FieldsDeclarationHandler implements RuleHandler {
  void handleFieldsDeclaration(FieldsDeclaration node);
}

/// The handler of [ForEachPartsWithDeclaration] nodes.
@experimental
abstract interface class ForEachPartsWithDeclarationHandler
    implements RuleHandler {
  void handleForEachPartsWithDeclaration(ForEachPartsWithDeclaration node);
}

/// The handler of [ForEachPartsWithIdentifier] nodes.
@experimental
abstract interface class ForEachPartsWithIdentifierHandler
    implements RuleHandler {
  void handleForEachPartsWithIdentifier(ForEachPartsWithIdentifier node);
}

/// The handler of [ForEachPartsWithPattern] nodes.
@experimental
abstract interface class ForEachPartsWithPatternHandler implements RuleHandler {
  void handleForEachPartsWithPattern(ForEachPartsWithPattern node);
}

/// The handler of [ForElement] nodes.
@experimental
abstract interface class ForElementHandler implements RuleHandler {
  void handleForElement(ForElement node);
}

/// The handler of every node kind that is a [ForLoop]:
/// - [ForElement]
/// - [ForStatement]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class ForLoopHandler implements RuleHandler {
  void handleForLoop(ForLoop node);
}

/// The handler of [FormalParameterDefaultClause] nodes.
@experimental
abstract interface class FormalParameterDefaultClauseHandler
    implements RuleHandler {
  void handleFormalParameterDefaultClause(FormalParameterDefaultClause node);
}

/// The handler of every node kind that is a [FormalParameter]:
/// - [FieldFormalParameter]
/// - [RegularFormalParameter]
/// - [SuperFormalParameter]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class FormalParameterHandler implements RuleHandler {
  void handleFormalParameter(FormalParameter node);
}

/// The handler of [FormalParameterList] nodes.
@experimental
abstract interface class FormalParameterListHandler implements RuleHandler {
  void handleFormalParameterList(FormalParameterList node);
}

/// The handler of [ForPartsWithDeclarations] nodes.
@experimental
abstract interface class ForPartsWithDeclarationsHandler
    implements RuleHandler {
  void handleForPartsWithDeclarations(ForPartsWithDeclarations node);
}

/// The handler of [ForPartsWithExpression] nodes.
@experimental
abstract interface class ForPartsWithExpressionHandler implements RuleHandler {
  void handleForPartsWithExpression(ForPartsWithExpression node);
}

/// The handler of [ForPartsWithPattern] nodes.
@experimental
abstract interface class ForPartsWithPatternHandler implements RuleHandler {
  void handleForPartsWithPattern(ForPartsWithPattern node);
}

/// The handler of [ForStatement] nodes.
@experimental
abstract interface class ForStatementHandler implements RuleHandler {
  void handleForStatement(ForStatement node);
}

/// The handler of [FunctionExpression] nodes.
@experimental
abstract interface class FunctionExpressionHandler implements RuleHandler {
  void handleFunctionExpression(FunctionExpression node);
}

/// The handler of [FunctionInstantiation] nodes.
@experimental
abstract interface class FunctionInstantiationHandler implements RuleHandler {
  void handleFunctionInstantiation(FunctionInstantiation node);
}

/// The handler of every node kind that is a [FunctionInvocation]:
/// - [CallInvocation]
/// - [CascadeMethodInvocation]
/// - [DotShorthandMethodInvocation]
/// - [ImportPrefixedFunctionInvocation]
/// - [ReceiverMethodInvocation]
/// - [UnqualifiedFunctionInvocation]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class FunctionInvocationHandler implements RuleHandler {
  void handleFunctionInvocation(FunctionInvocation node);
}

/// The handler of every node kind that is a [FunctionOrPropertyAccessorDeclaration]:
/// - [GetterDeclaration]
/// - [LocalFunctionDeclaration]
/// - [MethodDeclaration2]
/// - [OperatorDeclaration]
/// - [SetterDeclaration]
/// - [TopLevelFunctionDeclaration]
/// - [TopLevelGetterDeclaration]
/// - [TopLevelSetterDeclaration]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class FunctionOrPropertyAccessorDeclarationHandler
    implements RuleHandler {
  void handleFunctionOrPropertyAccessorDeclaration(
    FunctionOrPropertyAccessorDeclaration node,
  );
}

/// The handler of [FunctionTypeAlias2] nodes.
@experimental
abstract interface class FunctionTypeAlias2Handler implements RuleHandler {
  void handleFunctionTypeAlias2(FunctionTypeAlias2 node);
}

/// The handler of [FunctionTypedFormalParameterSuffix] nodes.
@experimental
abstract interface class FunctionTypedFormalParameterSuffixHandler
    implements RuleHandler {
  void handleFunctionTypedFormalParameterSuffix(
    FunctionTypedFormalParameterSuffix node,
  );
}

/// The handler of [GenericFunctionType] nodes.
@experimental
abstract interface class GenericFunctionTypeHandler implements RuleHandler {
  void handleGenericFunctionType(GenericFunctionType node);
}

/// The handler of [GenericTypeAlias2] nodes.
@experimental
abstract interface class GenericTypeAlias2Handler implements RuleHandler {
  void handleGenericTypeAlias2(GenericTypeAlias2 node);
}

/// The handler of [GetterDeclaration] nodes.
@experimental
abstract interface class GetterDeclarationHandler implements RuleHandler {
  void handleGetterDeclaration(GetterDeclaration node);
}

/// The handler of [GuardedPattern] nodes.
@experimental
abstract interface class GuardedPatternHandler implements RuleHandler {
  void handleGuardedPattern(GuardedPattern node);
}

/// The handler of [HideCombinator] nodes.
@experimental
abstract interface class HideCombinatorHandler implements RuleHandler {
  void handleHideCombinator(HideCombinator node);
}

/// The handler of [IfElement] nodes.
@experimental
abstract interface class IfElementHandler implements RuleHandler {
  void handleIfElement(IfElement node);
}

/// The handler of [IfNullAssignment] nodes.
@experimental
abstract interface class IfNullAssignmentHandler implements RuleHandler {
  void handleIfNullAssignment(IfNullAssignment node);
}

/// The handler of [IfNull] nodes.
@experimental
abstract interface class IfNullHandler implements RuleHandler {
  void handleIfNull(IfNull node);
}

/// The handler of [IfStatement] nodes.
@experimental
abstract interface class IfStatementHandler implements RuleHandler {
  void handleIfStatement(IfStatement node);
}

/// The handler of [ImplementsClause] nodes.
@experimental
abstract interface class ImplementsClauseHandler implements RuleHandler {
  void handleImplementsClause(ImplementsClause node);
}

/// The handler of [ImplicitCallTearOff] nodes.
@experimental
abstract interface class ImplicitCallTearOffHandler implements RuleHandler {
  void handleImplicitCallTearOff(ImplicitCallTearOff node);
}

/// The handler of [ImplicitFunctionInstantiation] nodes.
@experimental
abstract interface class ImplicitFunctionInstantiationHandler
    implements RuleHandler {
  void handleImplicitFunctionInstantiation(ImplicitFunctionInstantiation node);
}

/// The handler of [ImportDirective] nodes.
@experimental
abstract interface class ImportDirectiveHandler implements RuleHandler {
  void handleImportDirective(ImportDirective node);
}

/// The handler of [ImportPrefixedAssignmentTarget] nodes.
@experimental
abstract interface class ImportPrefixedAssignmentTargetHandler
    implements RuleHandler {
  void handleImportPrefixedAssignmentTarget(
    ImportPrefixedAssignmentTarget node,
  );
}

/// The handler of [ImportPrefixedFunctionInvocation] nodes.
@experimental
abstract interface class ImportPrefixedFunctionInvocationHandler
    implements RuleHandler {
  void handleImportPrefixedFunctionInvocation(
    ImportPrefixedFunctionInvocation node,
  );
}

/// The handler of [ImportPrefixedNameExpression] nodes.
@experimental
abstract interface class ImportPrefixedNameExpressionHandler
    implements RuleHandler {
  void handleImportPrefixedNameExpression(ImportPrefixedNameExpression node);
}

/// The handler of [ImportPrefixReference] nodes.
@experimental
abstract interface class ImportPrefixReferenceHandler implements RuleHandler {
  void handleImportPrefixReference(ImportPrefixReference node);
}

/// The handler of [InBodyConstructorDeclaration] nodes.
@experimental
abstract interface class InBodyConstructorDeclarationHandler
    implements RuleHandler {
  void handleInBodyConstructorDeclaration(InBodyConstructorDeclaration node);
}

/// The handler of [IncrementOrDecrementExpression] nodes.
@experimental
abstract interface class IncrementOrDecrementExpressionHandler
    implements RuleHandler {
  void handleIncrementOrDecrementExpression(
    IncrementOrDecrementExpression node,
  );
}

/// The handler of every node kind that is a [IndexAssignmentTarget]:
/// - [CascadeIndexAssignmentTarget]
/// - [ReceiverIndexAssignmentTarget]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class IndexAssignmentTargetHandler implements RuleHandler {
  void handleIndexAssignmentTarget(IndexAssignmentTarget node);
}

/// The handler of every node kind that is a [IndexExpression2]:
/// - [CascadeIndexExpression]
/// - [ReceiverIndexExpression]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class IndexExpression2Handler implements RuleHandler {
  void handleIndexExpression2(IndexExpression2 node);
}

/// The handler of [IntegerLiteral] nodes.
@experimental
abstract interface class IntegerLiteralHandler implements RuleHandler {
  void handleIntegerLiteral(IntegerLiteral node);
}

/// The handler of [InterpolationExpression] nodes.
@experimental
abstract interface class InterpolationExpressionHandler implements RuleHandler {
  void handleInterpolationExpression(InterpolationExpression node);
}

/// The handler of [InterpolationString] nodes.
@experimental
abstract interface class InterpolationStringHandler implements RuleHandler {
  void handleInterpolationString(InterpolationString node);
}

/// The handler of [InvalidExpressionAssignmentTarget] nodes.
@experimental
abstract interface class InvalidExpressionAssignmentTargetHandler
    implements RuleHandler {
  void handleInvalidExpressionAssignmentTarget(
    InvalidExpressionAssignmentTarget node,
  );
}

/// The handler of [InvalidExtensionOverrideAssignmentTarget] nodes.
@experimental
abstract interface class InvalidExtensionOverrideAssignmentTargetHandler
    implements RuleHandler {
  void handleInvalidExtensionOverrideAssignmentTarget(
    InvalidExtensionOverrideAssignmentTarget node,
  );
}

/// The handler of [InvalidExtensionOverrideExpression] nodes.
@experimental
abstract interface class InvalidExtensionOverrideExpressionHandler
    implements RuleHandler {
  void handleInvalidExtensionOverrideExpression(
    InvalidExtensionOverrideExpression node,
  );
}

/// The handler of [InvalidSuperAssignmentTarget] nodes.
@experimental
abstract interface class InvalidSuperAssignmentTargetHandler
    implements RuleHandler {
  void handleInvalidSuperAssignmentTarget(InvalidSuperAssignmentTarget node);
}

/// The handler of [InvalidSuperExpression] nodes.
@experimental
abstract interface class InvalidSuperExpressionHandler implements RuleHandler {
  void handleInvalidSuperExpression(InvalidSuperExpression node);
}

/// The handler of [IsExpression] nodes.
@experimental
abstract interface class IsExpressionHandler implements RuleHandler {
  void handleIsExpression(IsExpression node);
}

/// The handler of [LabeledStatement] nodes.
@experimental
abstract interface class LabeledStatementHandler implements RuleHandler {
  void handleLabeledStatement(LabeledStatement node);
}

/// The handler of [Label] nodes.
@experimental
abstract interface class LabelHandler implements RuleHandler {
  void handleLabel(Label node);
}

/// The handler of [LabelReference] nodes.
@experimental
abstract interface class LabelReferenceHandler implements RuleHandler {
  void handleLabelReference(LabelReference node);
}

/// The handler of [LibraryDirective] nodes.
@experimental
abstract interface class LibraryDirectiveHandler implements RuleHandler {
  void handleLibraryDirective(LibraryDirective node);
}

/// The handler of [ListLiteral] nodes.
@experimental
abstract interface class ListLiteralHandler implements RuleHandler {
  void handleListLiteral(ListLiteral node);
}

/// The handler of [ListPattern] nodes.
@experimental
abstract interface class ListPatternHandler implements RuleHandler {
  void handleListPattern(ListPattern node);
}

/// The handler of [LocalFunctionDeclaration] nodes.
@experimental
abstract interface class LocalFunctionDeclarationHandler
    implements RuleHandler {
  void handleLocalFunctionDeclaration(LocalFunctionDeclaration node);
}

/// The handler of [LocalVariable] nodes.
@experimental
abstract interface class LocalVariableHandler implements RuleHandler {
  void handleLocalVariable(LocalVariable node);
}

/// The handler of [LocalVariablesDeclaration] nodes.
@experimental
abstract interface class LocalVariablesDeclarationHandler
    implements RuleHandler {
  void handleLocalVariablesDeclaration(LocalVariablesDeclaration node);
}

/// The handler of [LocalVariablesDeclarationStatement] nodes.
@experimental
abstract interface class LocalVariablesDeclarationStatementHandler
    implements RuleHandler {
  void handleLocalVariablesDeclarationStatement(
    LocalVariablesDeclarationStatement node,
  );
}

/// The handler of [LogicalAnd] nodes.
@experimental
abstract interface class LogicalAndHandler implements RuleHandler {
  void handleLogicalAnd(LogicalAnd node);
}

/// The handler of [LogicalAndPattern] nodes.
@experimental
abstract interface class LogicalAndPatternHandler implements RuleHandler {
  void handleLogicalAndPattern(LogicalAndPattern node);
}

/// The handler of [LogicalNot] nodes.
@experimental
abstract interface class LogicalNotHandler implements RuleHandler {
  void handleLogicalNot(LogicalNot node);
}

/// The handler of [LogicalOr] nodes.
@experimental
abstract interface class LogicalOrHandler implements RuleHandler {
  void handleLogicalOr(LogicalOr node);
}

/// The handler of [LogicalOrPattern] nodes.
@experimental
abstract interface class LogicalOrPatternHandler implements RuleHandler {
  void handleLogicalOrPattern(LogicalOrPattern node);
}

/// The handler of [MapLiteralEntry] nodes.
@experimental
abstract interface class MapLiteralEntryHandler implements RuleHandler {
  void handleMapLiteralEntry(MapLiteralEntry node);
}

/// The handler of [MapPatternEntry] nodes.
@experimental
abstract interface class MapPatternEntryHandler implements RuleHandler {
  void handleMapPatternEntry(MapPatternEntry node);
}

/// The handler of [MapPattern] nodes.
@experimental
abstract interface class MapPatternHandler implements RuleHandler {
  void handleMapPattern(MapPattern node);
}

/// The handler of every node kind that is a [MemberFunctionOrPropertyAccessorDeclaration]:
/// - [GetterDeclaration]
/// - [MethodDeclaration2]
/// - [OperatorDeclaration]
/// - [SetterDeclaration]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class MemberFunctionOrPropertyAccessorDeclarationHandler
    implements RuleHandler {
  void handleMemberFunctionOrPropertyAccessorDeclaration(
    MemberFunctionOrPropertyAccessorDeclaration node,
  );
}

/// The handler of [MethodDeclaration2] nodes.
@experimental
abstract interface class MethodDeclaration2Handler implements RuleHandler {
  void handleMethodDeclaration2(MethodDeclaration2 node);
}

/// The handler of [MixinDeclaration2] nodes.
@experimental
abstract interface class MixinDeclaration2Handler implements RuleHandler {
  void handleMixinDeclaration2(MixinDeclaration2 node);
}

/// The handler of [MixinOnClause] nodes.
@experimental
abstract interface class MixinOnClauseHandler implements RuleHandler {
  void handleMixinOnClause(MixinOnClause node);
}

/// The handler of [NamedArgument] nodes.
@experimental
abstract interface class NamedArgumentHandler implements RuleHandler {
  void handleNamedArgument(NamedArgument node);
}

/// The handler of every node kind that is a [NamedAssignmentTarget]:
/// - [CascadePropertyAssignmentTarget]
/// - [ImportPrefixedAssignmentTarget]
/// - [ReceiverPropertyAssignmentTarget]
/// - [UnqualifiedNameAssignmentTarget]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class NamedAssignmentTargetHandler implements RuleHandler {
  void handleNamedAssignmentTarget(NamedAssignmentTarget node);
}

/// The handler of every node kind that is a [NamedFunctionInvocation]:
/// - [CascadeMethodInvocation]
/// - [DotShorthandMethodInvocation]
/// - [ImportPrefixedFunctionInvocation]
/// - [ReceiverMethodInvocation]
/// - [UnqualifiedFunctionInvocation]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class NamedFunctionInvocationHandler implements RuleHandler {
  void handleNamedFunctionInvocation(NamedFunctionInvocation node);
}

/// The handler of [NamedType] nodes.
@experimental
abstract interface class NamedTypeHandler implements RuleHandler {
  void handleNamedType(NamedType node);
}

/// The handler of every node kind that is a [NameExpression]:
/// - [CascadePropertyExtraction]
/// - [DotShorthandNameExpression]
/// - [ImportPrefixedNameExpression]
/// - [ReceiverPropertyExtraction]
/// - [UnqualifiedNameExpression]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class NameExpressionHandler implements RuleHandler {
  void handleNameExpression(NameExpression node);
}

/// The handler of every node kind that is a [NamespaceDirective]:
/// - [ExportDirective]
/// - [ImportDirective]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class NamespaceDirectiveHandler implements RuleHandler {
  void handleNamespaceDirective(NamespaceDirective node);
}

/// The handler of [NameWithTypeParameters] nodes.
@experimental
abstract interface class NameWithTypeParametersHandler implements RuleHandler {
  void handleNameWithTypeParameters(NameWithTypeParameters node);
}

/// The handler of [NativeClause] nodes.
@experimental
abstract interface class NativeClauseHandler implements RuleHandler {
  void handleNativeClause(NativeClause node);
}

/// The handler of [NativeFunctionBody] nodes.
@experimental
abstract interface class NativeFunctionBodyHandler implements RuleHandler {
  void handleNativeFunctionBody(NativeFunctionBody node);
}

/// The handler of every node kind that is a [NonLocalVariablesDeclaration]:
/// - [FieldsDeclaration]
/// - [TopLevelVariablesDeclaration]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class NonLocalVariablesDeclarationHandler
    implements RuleHandler {
  void handleNonLocalVariablesDeclaration(NonLocalVariablesDeclaration node);
}

/// The handler of [NullAssertionExpression] nodes.
@experimental
abstract interface class NullAssertionExpressionHandler implements RuleHandler {
  void handleNullAssertionExpression(NullAssertionExpression node);
}

/// The handler of [NullAssertPattern] nodes.
@experimental
abstract interface class NullAssertPatternHandler implements RuleHandler {
  void handleNullAssertPattern(NullAssertPattern node);
}

/// The handler of [NullAwareElement] nodes.
@experimental
abstract interface class NullAwareElementHandler implements RuleHandler {
  void handleNullAwareElement(NullAwareElement node);
}

/// The handler of [NullCheckPattern] nodes.
@experimental
abstract interface class NullCheckPatternHandler implements RuleHandler {
  void handleNullCheckPattern(NullCheckPattern node);
}

/// The handler of [NullLiteral] nodes.
@experimental
abstract interface class NullLiteralHandler implements RuleHandler {
  void handleNullLiteral(NullLiteral node);
}

/// The handler of [ObjectPattern] nodes.
@experimental
abstract interface class ObjectPatternHandler implements RuleHandler {
  void handleObjectPattern(ObjectPattern node);
}

/// The handler of [OperatorDeclaration] nodes.
@experimental
abstract interface class OperatorDeclarationHandler implements RuleHandler {
  void handleOperatorDeclaration(OperatorDeclaration node);
}

/// The handler of [ParenthesizedExpression] nodes.
@experimental
abstract interface class ParenthesizedExpressionHandler implements RuleHandler {
  void handleParenthesizedExpression(ParenthesizedExpression node);
}

/// The handler of [ParenthesizedPattern] nodes.
@experimental
abstract interface class ParenthesizedPatternHandler implements RuleHandler {
  void handleParenthesizedPattern(ParenthesizedPattern node);
}

/// The handler of [ParsedCascadeName] nodes.
@experimental
abstract interface class ParsedCascadeNameHandler implements RuleHandler {
  void handleParsedCascadeName(ParsedCascadeName node);
}

/// The handler of [ParsedDotShorthandExpression] nodes.
@experimental
abstract interface class ParsedDotShorthandExpressionHandler
    implements RuleHandler {
  void handleParsedDotShorthandExpression(ParsedDotShorthandExpression node);
}

/// The handler of [ParsedDotShorthandName] nodes.
@experimental
abstract interface class ParsedDotShorthandNameHandler implements RuleHandler {
  void handleParsedDotShorthandName(ParsedDotShorthandName node);
}

/// The handler of [ParsedNameAccessAssignmentTarget] nodes.
@experimental
abstract interface class ParsedNameAccessAssignmentTargetHandler
    implements RuleHandler {
  void handleParsedNameAccessAssignmentTarget(
    ParsedNameAccessAssignmentTarget node,
  );
}

/// The handler of [ParsedNameAccess] nodes.
@experimental
abstract interface class ParsedNameAccessHandler implements RuleHandler {
  void handleParsedNameAccess(ParsedNameAccess node);
}

/// The handler of [ParsedTypeArguments] nodes.
@experimental
abstract interface class ParsedTypeArgumentsHandler implements RuleHandler {
  void handleParsedTypeArguments(ParsedTypeArguments node);
}

/// The handler of [ParsedUnqualifiedName] nodes.
@experimental
abstract interface class ParsedUnqualifiedNameHandler implements RuleHandler {
  void handleParsedUnqualifiedName(ParsedUnqualifiedName node);
}

/// The handler of [ParsedValueArguments] nodes.
@experimental
abstract interface class ParsedValueArgumentsHandler implements RuleHandler {
  void handleParsedValueArguments(ParsedValueArguments node);
}

/// The handler of [PartDirective] nodes.
@experimental
abstract interface class PartDirectiveHandler implements RuleHandler {
  void handlePartDirective(PartDirective node);
}

/// The handler of [PartOfDirective] nodes.
@experimental
abstract interface class PartOfDirectiveHandler implements RuleHandler {
  void handlePartOfDirective(PartOfDirective node);
}

/// The handler of [PatternAssignment] nodes.
@experimental
abstract interface class PatternAssignmentHandler implements RuleHandler {
  void handlePatternAssignment(PatternAssignment node);
}

/// The handler of [PatternField] nodes.
@experimental
abstract interface class PatternFieldHandler implements RuleHandler {
  void handlePatternField(PatternField node);
}

/// The handler of [PatternFieldName] nodes.
@experimental
abstract interface class PatternFieldNameHandler implements RuleHandler {
  void handlePatternFieldName(PatternFieldName node);
}

/// The handler of [PatternVariableDeclaration] nodes.
@experimental
abstract interface class PatternVariableDeclarationHandler
    implements RuleHandler {
  void handlePatternVariableDeclaration(PatternVariableDeclaration node);
}

/// The handler of [PatternVariableDeclarationStatement] nodes.
@experimental
abstract interface class PatternVariableDeclarationStatementHandler
    implements RuleHandler {
  void handlePatternVariableDeclarationStatement(
    PatternVariableDeclarationStatement node,
  );
}

/// The handler of [PrimaryConstructorBody2] nodes.
@experimental
abstract interface class PrimaryConstructorBody2Handler implements RuleHandler {
  void handlePrimaryConstructorBody2(PrimaryConstructorBody2 node);
}

/// The handler of [PrimaryConstructorDeclaration] nodes.
@experimental
abstract interface class PrimaryConstructorDeclarationHandler
    implements RuleHandler {
  void handlePrimaryConstructorDeclaration(PrimaryConstructorDeclaration node);
}

/// The handler of [PrimaryConstructorName] nodes.
@experimental
abstract interface class PrimaryConstructorNameHandler implements RuleHandler {
  void handlePrimaryConstructorName(PrimaryConstructorName node);
}

/// The handler of every node kind that is a [PropertyAssignmentTarget]:
/// - [CascadePropertyAssignmentTarget]
/// - [ReceiverPropertyAssignmentTarget]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class PropertyAssignmentTargetHandler
    implements RuleHandler {
  void handlePropertyAssignmentTarget(PropertyAssignmentTarget node);
}

/// The handler of every node kind that is a [PropertyExtraction]:
/// - [CascadePropertyExtraction]
/// - [ReceiverPropertyExtraction]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class PropertyExtractionHandler implements RuleHandler {
  void handlePropertyExtraction(PropertyExtraction node);
}

/// The handler of [ReceiverIndexAssignmentTarget] nodes.
@experimental
abstract interface class ReceiverIndexAssignmentTargetHandler
    implements RuleHandler {
  void handleReceiverIndexAssignmentTarget(ReceiverIndexAssignmentTarget node);
}

/// The handler of [ReceiverIndexExpression] nodes.
@experimental
abstract interface class ReceiverIndexExpressionHandler implements RuleHandler {
  void handleReceiverIndexExpression(ReceiverIndexExpression node);
}

/// The handler of [ReceiverMethodInvocation] nodes.
@experimental
abstract interface class ReceiverMethodInvocationHandler
    implements RuleHandler {
  void handleReceiverMethodInvocation(ReceiverMethodInvocation node);
}

/// The handler of [ReceiverPropertyAssignmentTarget] nodes.
@experimental
abstract interface class ReceiverPropertyAssignmentTargetHandler
    implements RuleHandler {
  void handleReceiverPropertyAssignmentTarget(
    ReceiverPropertyAssignmentTarget node,
  );
}

/// The handler of [ReceiverPropertyExtraction] nodes.
@experimental
abstract interface class ReceiverPropertyExtractionHandler
    implements RuleHandler {
  void handleReceiverPropertyExtraction(ReceiverPropertyExtraction node);
}

/// The handler of [RecordLiteral] nodes.
@experimental
abstract interface class RecordLiteralHandler implements RuleHandler {
  void handleRecordLiteral(RecordLiteral node);
}

/// The handler of [RecordLiteralNamedField] nodes.
@experimental
abstract interface class RecordLiteralNamedFieldHandler implements RuleHandler {
  void handleRecordLiteralNamedField(RecordLiteralNamedField node);
}

/// The handler of [RecordPattern] nodes.
@experimental
abstract interface class RecordPatternHandler implements RuleHandler {
  void handleRecordPattern(RecordPattern node);
}

/// The handler of [RecordTypeAnnotation] nodes.
@experimental
abstract interface class RecordTypeAnnotationHandler implements RuleHandler {
  void handleRecordTypeAnnotation(RecordTypeAnnotation node);
}

/// The handler of [RecordTypeAnnotationNamedField] nodes.
@experimental
abstract interface class RecordTypeAnnotationNamedFieldHandler
    implements RuleHandler {
  void handleRecordTypeAnnotationNamedField(
    RecordTypeAnnotationNamedField node,
  );
}

/// The handler of [RecordTypeAnnotationNamedFields] nodes.
@experimental
abstract interface class RecordTypeAnnotationNamedFieldsHandler
    implements RuleHandler {
  void handleRecordTypeAnnotationNamedFields(
    RecordTypeAnnotationNamedFields node,
  );
}

/// The handler of [RecordTypeAnnotationPositionalField] nodes.
@experimental
abstract interface class RecordTypeAnnotationPositionalFieldHandler
    implements RuleHandler {
  void handleRecordTypeAnnotationPositionalField(
    RecordTypeAnnotationPositionalField node,
  );
}

/// The handler of [RedirectingConstructorInvocation] nodes.
@experimental
abstract interface class RedirectingConstructorInvocationHandler
    implements RuleHandler {
  void handleRedirectingConstructorInvocation(
    RedirectingConstructorInvocation node,
  );
}

/// The handler of [RegularFormalParameter] nodes.
@experimental
abstract interface class RegularFormalParameterHandler implements RuleHandler {
  void handleRegularFormalParameter(RegularFormalParameter node);
}

/// The handler of [RelationalPattern] nodes.
@experimental
abstract interface class RelationalPatternHandler implements RuleHandler {
  void handleRelationalPattern(RelationalPattern node);
}

/// The handler of [RestPatternElement] nodes.
@experimental
abstract interface class RestPatternElementHandler implements RuleHandler {
  void handleRestPatternElement(RestPatternElement node);
}

/// The handler of [RethrowExpression] nodes.
@experimental
abstract interface class RethrowExpressionHandler implements RuleHandler {
  void handleRethrowExpression(RethrowExpression node);
}

/// The handler of [ReturnStatement] nodes.
@experimental
abstract interface class ReturnStatementHandler implements RuleHandler {
  void handleReturnStatement(ReturnStatement node);
}

/// The handler of [ScriptTag] nodes.
@experimental
abstract interface class ScriptTagHandler implements RuleHandler {
  void handleScriptTag(ScriptTag node);
}

/// The handler of [SemicolonEnumDeclarationBody] nodes.
@experimental
abstract interface class SemicolonEnumDeclarationBodyHandler
    implements RuleHandler {
  void handleSemicolonEnumDeclarationBody(SemicolonEnumDeclarationBody node);
}

/// The handler of [SemicolonInstanceDeclarationBody] nodes.
@experimental
abstract interface class SemicolonInstanceDeclarationBodyHandler
    implements RuleHandler {
  void handleSemicolonInstanceDeclarationBody(
    SemicolonInstanceDeclarationBody node,
  );
}

/// The handler of [SetOrMapLiteral] nodes.
@experimental
abstract interface class SetOrMapLiteralHandler implements RuleHandler {
  void handleSetOrMapLiteral(SetOrMapLiteral node);
}

/// The handler of [SetterDeclaration] nodes.
@experimental
abstract interface class SetterDeclarationHandler implements RuleHandler {
  void handleSetterDeclaration(SetterDeclaration node);
}

/// The handler of [ShowCombinator] nodes.
@experimental
abstract interface class ShowCombinatorHandler implements RuleHandler {
  void handleShowCombinator(ShowCombinator node);
}

/// The handler of [SimpleStringLiteral] nodes.
@experimental
abstract interface class SimpleStringLiteralHandler implements RuleHandler {
  void handleSimpleStringLiteral(SimpleStringLiteral node);
}

/// The handler of every node kind that is a [SingleStringLiteral]:
/// - [SimpleStringLiteral]
/// - [StringInterpolation]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class SingleStringLiteralHandler implements RuleHandler {
  void handleSingleStringLiteral(SingleStringLiteral node);
}

/// The handler of [SpreadElement] nodes.
@experimental
abstract interface class SpreadElementHandler implements RuleHandler {
  void handleSpreadElement(SpreadElement node);
}

/// The handler of [StaticQualifier] nodes.
@experimental
abstract interface class StaticQualifierHandler implements RuleHandler {
  void handleStaticQualifier(StaticQualifier node);
}

/// The handler of [StringInterpolation] nodes.
@experimental
abstract interface class StringInterpolationHandler implements RuleHandler {
  void handleStringInterpolation(StringInterpolation node);
}

/// The handler of [SuperConstructorInvocation] nodes.
@experimental
abstract interface class SuperConstructorInvocationHandler
    implements RuleHandler {
  void handleSuperConstructorInvocation(SuperConstructorInvocation node);
}

/// The handler of [SuperFormalParameter] nodes.
@experimental
abstract interface class SuperFormalParameterHandler implements RuleHandler {
  void handleSuperFormalParameter(SuperFormalParameter node);
}

/// The handler of [SuperReference] nodes.
@experimental
abstract interface class SuperReferenceHandler implements RuleHandler {
  void handleSuperReference(SuperReference node);
}

/// The handler of [SwitchCase] nodes.
@experimental
abstract interface class SwitchCaseHandler implements RuleHandler {
  void handleSwitchCase(SwitchCase node);
}

/// The handler of [SwitchDefault] nodes.
@experimental
abstract interface class SwitchDefaultHandler implements RuleHandler {
  void handleSwitchDefault(SwitchDefault node);
}

/// The handler of [SwitchExpressionCase] nodes.
@experimental
abstract interface class SwitchExpressionCaseHandler implements RuleHandler {
  void handleSwitchExpressionCase(SwitchExpressionCase node);
}

/// The handler of [SwitchExpression] nodes.
@experimental
abstract interface class SwitchExpressionHandler implements RuleHandler {
  void handleSwitchExpression(SwitchExpression node);
}

/// The handler of [SwitchPatternCase] nodes.
@experimental
abstract interface class SwitchPatternCaseHandler implements RuleHandler {
  void handleSwitchPatternCase(SwitchPatternCase node);
}

/// The handler of [SwitchStatement] nodes.
@experimental
abstract interface class SwitchStatementHandler implements RuleHandler {
  void handleSwitchStatement(SwitchStatement node);
}

/// The handler of [SymbolLiteral] nodes.
@experimental
abstract interface class SymbolLiteralHandler implements RuleHandler {
  void handleSymbolLiteral(SymbolLiteral node);
}

/// The handler of [ThisExpression] nodes.
@experimental
abstract interface class ThisExpressionHandler implements RuleHandler {
  void handleThisExpression(ThisExpression node);
}

/// The handler of [ThrowExpression] nodes.
@experimental
abstract interface class ThrowExpressionHandler implements RuleHandler {
  void handleThrowExpression(ThrowExpression node);
}

/// The handler of [TopLevelFunctionDeclaration] nodes.
@experimental
abstract interface class TopLevelFunctionDeclarationHandler
    implements RuleHandler {
  void handleTopLevelFunctionDeclaration(TopLevelFunctionDeclaration node);
}

/// The handler of every node kind that is a [TopLevelFunctionOrPropertyAccessorDeclaration]:
/// - [TopLevelFunctionDeclaration]
/// - [TopLevelGetterDeclaration]
/// - [TopLevelSetterDeclaration]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class TopLevelFunctionOrPropertyAccessorDeclarationHandler
    implements RuleHandler {
  void handleTopLevelFunctionOrPropertyAccessorDeclaration(
    TopLevelFunctionOrPropertyAccessorDeclaration node,
  );
}

/// The handler of [TopLevelGetterDeclaration] nodes.
@experimental
abstract interface class TopLevelGetterDeclarationHandler
    implements RuleHandler {
  void handleTopLevelGetterDeclaration(TopLevelGetterDeclaration node);
}

/// The handler of [TopLevelSetterDeclaration] nodes.
@experimental
abstract interface class TopLevelSetterDeclarationHandler
    implements RuleHandler {
  void handleTopLevelSetterDeclaration(TopLevelSetterDeclaration node);
}

/// The handler of [TopLevelVariable2] nodes.
@experimental
abstract interface class TopLevelVariable2Handler implements RuleHandler {
  void handleTopLevelVariable2(TopLevelVariable2 node);
}

/// The handler of [TopLevelVariablesDeclaration] nodes.
@experimental
abstract interface class TopLevelVariablesDeclarationHandler
    implements RuleHandler {
  void handleTopLevelVariablesDeclaration(TopLevelVariablesDeclaration node);
}

/// The handler of [TryStatement] nodes.
@experimental
abstract interface class TryStatementHandler implements RuleHandler {
  void handleTryStatement(TryStatement node);
}

/// The handler of [TypeArgumentList] nodes.
@experimental
abstract interface class TypeArgumentListHandler implements RuleHandler {
  void handleTypeArgumentList(TypeArgumentList node);
}

/// The handler of every node kind that is a [TypedLiteral]:
/// - [ListLiteral]
/// - [SetOrMapLiteral]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class TypedLiteralHandler implements RuleHandler {
  void handleTypedLiteral(TypedLiteral node);
}

/// The handler of [TypeLiteral] nodes.
@experimental
abstract interface class TypeLiteralHandler implements RuleHandler {
  void handleTypeLiteral(TypeLiteral node);
}

/// The handler of [TypeParameter] nodes.
@experimental
abstract interface class TypeParameterHandler implements RuleHandler {
  void handleTypeParameter(TypeParameter node);
}

/// The handler of [TypeParameterList] nodes.
@experimental
abstract interface class TypeParameterListHandler implements RuleHandler {
  void handleTypeParameterList(TypeParameterList node);
}

/// The handler of [TypeQualifiedConstructorInvocation] nodes.
@experimental
abstract interface class TypeQualifiedConstructorInvocationHandler
    implements RuleHandler {
  void handleTypeQualifiedConstructorInvocation(
    TypeQualifiedConstructorInvocation node,
  );
}

/// The handler of [UnaryOperatorInvocation] nodes.
@experimental
abstract interface class UnaryOperatorInvocationHandler implements RuleHandler {
  void handleUnaryOperatorInvocation(UnaryOperatorInvocation node);
}

/// The handler of [UnqualifiedFunctionInvocation] nodes.
@experimental
abstract interface class UnqualifiedFunctionInvocationHandler
    implements RuleHandler {
  void handleUnqualifiedFunctionInvocation(UnqualifiedFunctionInvocation node);
}

/// The handler of [UnqualifiedNameAssignmentTarget] nodes.
@experimental
abstract interface class UnqualifiedNameAssignmentTargetHandler
    implements RuleHandler {
  void handleUnqualifiedNameAssignmentTarget(
    UnqualifiedNameAssignmentTarget node,
  );
}

/// The handler of [UnqualifiedNameExpression] nodes.
@experimental
abstract interface class UnqualifiedNameExpressionHandler
    implements RuleHandler {
  void handleUnqualifiedNameExpression(UnqualifiedNameExpression node);
}

/// The handler of every node kind that is a [VariablesDeclaration]:
/// - [FieldsDeclaration]
/// - [LocalVariablesDeclaration]
/// - [TopLevelVariablesDeclaration]
///
/// A handler that also implements the handler interface of one of these node
/// kinds, or of an overlapping category, gets every method called for the same
/// node: first the method of the node kind, then the methods of the categories,
/// each category before its super-categories.
@experimental
abstract interface class VariablesDeclarationHandler implements RuleHandler {
  void handleVariablesDeclaration(VariablesDeclaration node);
}

/// The handler of [WhenClause] nodes.
@experimental
abstract interface class WhenClauseHandler implements RuleHandler {
  void handleWhenClause(WhenClause node);
}

/// The handler of [WhileStatement] nodes.
@experimental
abstract interface class WhileStatementHandler implements RuleHandler {
  void handleWhileStatement(WhileStatement node);
}

/// The handler of [WildcardPattern] nodes.
@experimental
abstract interface class WildcardPatternHandler implements RuleHandler {
  void handleWildcardPattern(WildcardPattern node);
}

/// The handler of [WithClause] nodes.
@experimental
abstract interface class WithClauseHandler implements RuleHandler {
  void handleWithClause(WithClause node);
}

/// The handler of [YieldStatement] nodes.
@experimental
abstract interface class YieldStatementHandler implements RuleHandler {
  void handleYieldStatement(YieldStatement node);
}
