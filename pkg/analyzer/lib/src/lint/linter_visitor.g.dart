// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// THIS FILE IS GENERATED. DO NOT EDIT.
//
// Run 'dart pkg/analyzer/tool/ast/generate.dart' to update.

part of 'linter_visitor.dart';

/// The AST visitor that runs handlers for nodes from the [_registry].
@V1Ast('The V2 counterpart is AnalysisRuleVisitor2.')
class AnalysisRuleVisitor implements AstVisitor<void> {
  final RuleVisitorRegistryImpl _registry;

  /// Whether exceptions should be propagated (by rethrowing them).
  final bool _shouldPropagateExceptions;

  new(this._registry, {this._shouldPropagateExceptions = false});

  void afterLibrary() {
    _runAfterLibrarySubscriptions(_registry._afterLibrary);
  }

  @override
  void visitAdjacentStrings(AdjacentStrings node) {
    _runSubscriptions(node, _registry._forAdjacentStrings);
    node.visitChildren(this);
  }

  @override
  void visitAnnotation(Annotation node) {
    _runSubscriptions(node, _registry._forAnnotation);
    node.visitChildren(this);
  }

  @experimental
  @override
  void visitAnonymousBlockBody(AnonymousBlockBody node) {
    _runSubscriptions(node, _registry._forAnonymousBlockBody);
    node.visitChildren(this);
  }

  @experimental
  @override
  void visitAnonymousExpressionBody(AnonymousExpressionBody node) {
    _runSubscriptions(node, _registry._forAnonymousExpressionBody);
    node.visitChildren(this);
  }

  @experimental
  @override
  void visitAnonymousMethodInvocation(AnonymousMethodInvocation node) {
    _runSubscriptions(node, _registry._forAnonymousMethodInvocation);
    node.visitChildren(this);
  }

  @override
  void visitArgumentList(ArgumentList node) {
    _runSubscriptions(node, _registry._forArgumentList);
    node.visitChildren(this);
  }

  @override
  void visitAsExpression(AsExpression node) {
    _runSubscriptions(node, _registry._forAsExpression);
    node.visitChildren(this);
  }

  @override
  void visitAssertInitializer(AssertInitializer node) {
    _runSubscriptions(node, _registry._forAssertInitializer);
    node.visitChildren(this);
  }

  @override
  void visitAssertStatement(AssertStatement node) {
    _runSubscriptions(node, _registry._forAssertStatement);
    node.visitChildren(this);
  }

  @override
  void visitAssignedVariablePattern(AssignedVariablePattern node) {
    _runSubscriptions(node, _registry._forAssignedVariablePattern);
    node.visitChildren(this);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    _runSubscriptions(node, _registry._forAssignmentExpression);
    node.visitChildren(this);
  }

  @override
  void visitAwaitExpression(AwaitExpression node) {
    _runSubscriptions(node, _registry._forAwaitExpression);
    node.visitChildren(this);
  }

  @override
  void visitBinaryExpression(BinaryExpression node) {
    _runSubscriptions(node, _registry._forBinaryExpression);
    node.visitChildren(this);
  }

  @override
  void visitBlock(Block node) {
    _runSubscriptions(node, _registry._forBlock);
    node.visitChildren(this);
  }

  @override
  void visitBlockClassBody(BlockClassBody node) {
    _runSubscriptions(node, _registry._forBlockClassBody);
    node.visitChildren(this);
  }

  @override
  void visitBlockEnumBody(BlockEnumBody node) {
    _runSubscriptions(node, _registry._forBlockEnumBody);
    node.visitChildren(this);
  }

  @override
  void visitBlockFunctionBody(BlockFunctionBody node) {
    _runSubscriptions(node, _registry._forBlockFunctionBody);
    node.visitChildren(this);
  }

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    _runSubscriptions(node, _registry._forBooleanLiteral);
    node.visitChildren(this);
  }

  @override
  void visitBreakStatement(BreakStatement node) {
    _runSubscriptions(node, _registry._forBreakStatement);
    node.visitChildren(this);
  }

  @override
  void visitCascadeExpression(CascadeExpression node) {
    _runSubscriptions(node, _registry._forCascadeExpression);
    node.visitChildren(this);
  }

  @override
  void visitCaseClause(CaseClause node) {
    _runSubscriptions(node, _registry._forCaseClause);
    node.visitChildren(this);
  }

  @override
  void visitCastPattern(CastPattern node) {
    _runSubscriptions(node, _registry._forCastPattern);
    node.visitChildren(this);
  }

  @override
  void visitCatchClause(CatchClause node) {
    _runSubscriptions(node, _registry._forCatchClause);
    node.visitChildren(this);
  }

  @override
  void visitCatchClauseParameter(CatchClauseParameter node) {
    _runSubscriptions(node, _registry._forCatchClauseParameter);
    node.visitChildren(this);
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    _runSubscriptions(node, _registry._forClassDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitClassTypeAlias(ClassTypeAlias node) {
    _runSubscriptions(node, _registry._forClassTypeAlias);
    node.visitChildren(this);
  }

  @override
  void visitComment(Comment node) {
    _runSubscriptions(node, _registry._forComment);
    node.visitChildren(this);
  }

  @override
  void visitCommentReference(CommentReference node) {
    _runSubscriptions(node, _registry._forCommentReference);
    node.visitChildren(this);
  }

  @override
  void visitCompilationUnit(CompilationUnit node) {
    _runSubscriptions(node, _registry._forCompilationUnit);
    node.visitChildren(this);
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    _runSubscriptions(node, _registry._forConditionalExpression);
    node.visitChildren(this);
  }

  @override
  void visitConfiguration(Configuration node) {
    _runSubscriptions(node, _registry._forConfiguration);
    node.visitChildren(this);
  }

  @override
  void visitConstantPattern(ConstantPattern node) {
    _runSubscriptions(node, _registry._forConstantPattern);
    node.visitChildren(this);
  }

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    _runSubscriptions(node, _registry._forConstructorDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitConstructorFieldInitializer(ConstructorFieldInitializer node) {
    _runSubscriptions(node, _registry._forConstructorFieldInitializer);
    node.visitChildren(this);
  }

  @override
  void visitConstructorName(ConstructorName node) {
    _runSubscriptions(node, _registry._forConstructorName);
    node.visitChildren(this);
  }

  @override
  void visitConstructorReference(ConstructorReference node) {
    _runSubscriptions(node, _registry._forConstructorReference);
    node.visitChildren(this);
  }

  @override
  void visitConstructorSelector(ConstructorSelector node) {
    _runSubscriptions(node, _registry._forConstructorSelector);
    node.visitChildren(this);
  }

  @override
  void visitContinueStatement(ContinueStatement node) {
    _runSubscriptions(node, _registry._forContinueStatement);
    node.visitChildren(this);
  }

  @override
  void visitDeclaredIdentifier(DeclaredIdentifier node) {
    _runSubscriptions(node, _registry._forDeclaredIdentifier);
    node.visitChildren(this);
  }

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    _runSubscriptions(node, _registry._forDeclaredVariablePattern);
    node.visitChildren(this);
  }

  @override
  void visitDoStatement(DoStatement node) {
    _runSubscriptions(node, _registry._forDoStatement);
    node.visitChildren(this);
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    _runSubscriptions(node, _registry._forDotShorthandConstructorInvocation);
    node.visitChildren(this);
  }

  @override
  void visitDotShorthandInvocation(DotShorthandInvocation node) {
    _runSubscriptions(node, _registry._forDotShorthandInvocation);
    node.visitChildren(this);
  }

  @override
  void visitDotShorthandPropertyAccess(DotShorthandPropertyAccess node) {
    _runSubscriptions(node, _registry._forDotShorthandPropertyAccess);
    node.visitChildren(this);
  }

  @override
  void visitDottedName(DottedName node) {
    _runSubscriptions(node, _registry._forDottedName);
    node.visitChildren(this);
  }

  @override
  void visitDoubleLiteral(DoubleLiteral node) {
    _runSubscriptions(node, _registry._forDoubleLiteral);
    node.visitChildren(this);
  }

  @override
  void visitEmptyClassBody(EmptyClassBody node) {
    _runSubscriptions(node, _registry._forEmptyClassBody);
    node.visitChildren(this);
  }

  @override
  void visitEmptyEnumBody(EmptyEnumBody node) {
    _runSubscriptions(node, _registry._forEmptyEnumBody);
    node.visitChildren(this);
  }

  @override
  void visitEmptyFunctionBody(EmptyFunctionBody node) {
    _runSubscriptions(node, _registry._forEmptyFunctionBody);
    node.visitChildren(this);
  }

  @override
  void visitEmptyStatement(EmptyStatement node) {
    _runSubscriptions(node, _registry._forEmptyStatement);
    node.visitChildren(this);
  }

  @override
  void visitEnumConstantArguments(EnumConstantArguments node) {
    _runSubscriptions(node, _registry._forEnumConstantArguments);
    node.visitChildren(this);
  }

  @override
  void visitEnumConstantDeclaration(EnumConstantDeclaration node) {
    _runSubscriptions(node, _registry._forEnumConstantDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitEnumDeclaration(EnumDeclaration node) {
    _runSubscriptions(node, _registry._forEnumDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitExportDirective(ExportDirective node) {
    _runSubscriptions(node, _registry._forExportDirective);
    node.visitChildren(this);
  }

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    _runSubscriptions(node, _registry._forExpressionFunctionBody);
    node.visitChildren(this);
  }

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    _runSubscriptions(node, _registry._forExpressionStatement);
    node.visitChildren(this);
  }

  @override
  void visitExtendsClause(ExtendsClause node) {
    _runSubscriptions(node, _registry._forExtendsClause);
    node.visitChildren(this);
  }

  @override
  void visitExtensionDeclaration(ExtensionDeclaration node) {
    _runSubscriptions(node, _registry._forExtensionDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitExtensionOnClause(ExtensionOnClause node) {
    _runSubscriptions(node, _registry._forExtensionOnClause);
    node.visitChildren(this);
  }

  @override
  void visitExtensionOverride(ExtensionOverride node) {
    _runSubscriptions(node, _registry._forExtensionOverride);
    node.visitChildren(this);
  }

  @override
  void visitExtensionTypeDeclaration(ExtensionTypeDeclaration node) {
    _runSubscriptions(node, _registry._forExtensionTypeDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    _runSubscriptions(node, _registry._forFieldDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    _runSubscriptions(node, _registry._forFieldFormalParameter);
    node.visitChildren(this);
  }

  @override
  void visitForEachPartsWithDeclaration(ForEachPartsWithDeclaration node) {
    _runSubscriptions(node, _registry._forForEachPartsWithDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node) {
    _runSubscriptions(node, _registry._forForEachPartsWithIdentifier);
    node.visitChildren(this);
  }

  @override
  void visitForEachPartsWithPattern(ForEachPartsWithPattern node) {
    _runSubscriptions(node, _registry._forForEachPartsWithPattern);
    node.visitChildren(this);
  }

  @override
  void visitForElement(ForElement node) {
    _runSubscriptions(node, _registry._forForElement);
    node.visitChildren(this);
  }

  @override
  void visitFormalParameterDefaultClause(FormalParameterDefaultClause node) {
    _runSubscriptions(node, _registry._forFormalParameterDefaultClause);
    node.visitChildren(this);
  }

  @override
  void visitFormalParameterList(FormalParameterList node) {
    _runSubscriptions(node, _registry._forFormalParameterList);
    node.visitChildren(this);
  }

  @override
  void visitForPartsWithDeclarations(ForPartsWithDeclarations node) {
    _runSubscriptions(node, _registry._forForPartsWithDeclarations);
    node.visitChildren(this);
  }

  @override
  void visitForPartsWithExpression(ForPartsWithExpression node) {
    _runSubscriptions(node, _registry._forForPartsWithExpression);
    node.visitChildren(this);
  }

  @override
  void visitForPartsWithPattern(ForPartsWithPattern node) {
    _runSubscriptions(node, _registry._forForPartsWithPattern);
    node.visitChildren(this);
  }

  @override
  void visitForStatement(ForStatement node) {
    _runSubscriptions(node, _registry._forForStatement);
    node.visitChildren(this);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    _runSubscriptions(node, _registry._forFunctionDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitFunctionDeclarationStatement(FunctionDeclarationStatement node) {
    _runSubscriptions(node, _registry._forFunctionDeclarationStatement);
    node.visitChildren(this);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    _runSubscriptions(node, _registry._forFunctionExpression);
    node.visitChildren(this);
  }

  @override
  void visitFunctionExpressionInvocation(FunctionExpressionInvocation node) {
    _runSubscriptions(node, _registry._forFunctionExpressionInvocation);
    node.visitChildren(this);
  }

  @override
  void visitFunctionReference(FunctionReference node) {
    _runSubscriptions(node, _registry._forFunctionReference);
    node.visitChildren(this);
  }

  @override
  void visitFunctionTypeAlias(FunctionTypeAlias node) {
    _runSubscriptions(node, _registry._forFunctionTypeAlias);
    node.visitChildren(this);
  }

  @override
  void visitFunctionTypedFormalParameterSuffix(
    FunctionTypedFormalParameterSuffix node,
  ) {
    _runSubscriptions(node, _registry._forFunctionTypedFormalParameterSuffix);
    node.visitChildren(this);
  }

  @override
  void visitGenericFunctionType(GenericFunctionType node) {
    _runSubscriptions(node, _registry._forGenericFunctionType);
    node.visitChildren(this);
  }

  @override
  void visitGenericTypeAlias(GenericTypeAlias node) {
    _runSubscriptions(node, _registry._forGenericTypeAlias);
    node.visitChildren(this);
  }

  @override
  void visitGuardedPattern(GuardedPattern node) {
    _runSubscriptions(node, _registry._forGuardedPattern);
    node.visitChildren(this);
  }

  @override
  void visitHideCombinator(HideCombinator node) {
    _runSubscriptions(node, _registry._forHideCombinator);
    node.visitChildren(this);
  }

  @override
  void visitIfElement(IfElement node) {
    _runSubscriptions(node, _registry._forIfElement);
    node.visitChildren(this);
  }

  @override
  void visitIfStatement(IfStatement node) {
    _runSubscriptions(node, _registry._forIfStatement);
    node.visitChildren(this);
  }

  @override
  void visitImplementsClause(ImplementsClause node) {
    _runSubscriptions(node, _registry._forImplementsClause);
    node.visitChildren(this);
  }

  @override
  void visitImplicitCallReference(ImplicitCallReference node) {
    _runSubscriptions(node, _registry._forImplicitCallReference);
    node.visitChildren(this);
  }

  @override
  void visitImportDirective(ImportDirective node) {
    _runSubscriptions(node, _registry._forImportDirective);
    node.visitChildren(this);
  }

  @override
  void visitImportPrefixReference(ImportPrefixReference node) {
    _runSubscriptions(node, _registry._forImportPrefixReference);
    node.visitChildren(this);
  }

  @override
  void visitIndexExpression(IndexExpression node) {
    _runSubscriptions(node, _registry._forIndexExpression);
    node.visitChildren(this);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _runSubscriptions(node, _registry._forInstanceCreationExpression);
    node.visitChildren(this);
  }

  @override
  void visitIntegerLiteral(IntegerLiteral node) {
    _runSubscriptions(node, _registry._forIntegerLiteral);
    node.visitChildren(this);
  }

  @override
  void visitInterpolationExpression(InterpolationExpression node) {
    _runSubscriptions(node, _registry._forInterpolationExpression);
    node.visitChildren(this);
  }

  @override
  void visitInterpolationString(InterpolationString node) {
    _runSubscriptions(node, _registry._forInterpolationString);
    node.visitChildren(this);
  }

  @override
  void visitIsExpression(IsExpression node) {
    _runSubscriptions(node, _registry._forIsExpression);
    node.visitChildren(this);
  }

  @override
  void visitLabel(Label node) {
    _runSubscriptions(node, _registry._forLabel);
    node.visitChildren(this);
  }

  @override
  void visitLabeledStatement(LabeledStatement node) {
    _runSubscriptions(node, _registry._forLabeledStatement);
    node.visitChildren(this);
  }

  @override
  void visitLabelReference(LabelReference node) {
    _runSubscriptions(node, _registry._forLabelReference);
    node.visitChildren(this);
  }

  @override
  void visitLibraryDirective(LibraryDirective node) {
    _runSubscriptions(node, _registry._forLibraryDirective);
    node.visitChildren(this);
  }

  @override
  void visitListLiteral(ListLiteral node) {
    _runSubscriptions(node, _registry._forListLiteral);
    node.visitChildren(this);
  }

  @override
  void visitListPattern(ListPattern node) {
    _runSubscriptions(node, _registry._forListPattern);
    node.visitChildren(this);
  }

  @override
  void visitLogicalAndPattern(LogicalAndPattern node) {
    _runSubscriptions(node, _registry._forLogicalAndPattern);
    node.visitChildren(this);
  }

  @override
  void visitLogicalOrPattern(LogicalOrPattern node) {
    _runSubscriptions(node, _registry._forLogicalOrPattern);
    node.visitChildren(this);
  }

  @override
  void visitMapLiteralEntry(MapLiteralEntry node) {
    _runSubscriptions(node, _registry._forMapLiteralEntry);
    node.visitChildren(this);
  }

  @override
  void visitMapPattern(MapPattern node) {
    _runSubscriptions(node, _registry._forMapPattern);
    node.visitChildren(this);
  }

  @override
  void visitMapPatternEntry(MapPatternEntry node) {
    _runSubscriptions(node, _registry._forMapPatternEntry);
    node.visitChildren(this);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    _runSubscriptions(node, _registry._forMethodDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _runSubscriptions(node, _registry._forMethodInvocation);
    node.visitChildren(this);
  }

  @override
  void visitMixinDeclaration(MixinDeclaration node) {
    _runSubscriptions(node, _registry._forMixinDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitMixinOnClause(MixinOnClause node) {
    _runSubscriptions(node, _registry._forMixinOnClause);
    node.visitChildren(this);
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    _runSubscriptions(node, _registry._forNamedArgument);
    node.visitChildren(this);
  }

  @override
  void visitNamedType(NamedType node) {
    _runSubscriptions(node, _registry._forNamedType);
    node.visitChildren(this);
  }

  @override
  void visitNameWithTypeParameters(NameWithTypeParameters node) {
    _runSubscriptions(node, _registry._forNameWithTypeParameters);
    node.visitChildren(this);
  }

  @override
  void visitNativeClause(NativeClause node) {
    _runSubscriptions(node, _registry._forNativeClause);
    node.visitChildren(this);
  }

  @override
  void visitNativeFunctionBody(NativeFunctionBody node) {
    _runSubscriptions(node, _registry._forNativeFunctionBody);
    node.visitChildren(this);
  }

  @override
  void visitNullAssertPattern(NullAssertPattern node) {
    _runSubscriptions(node, _registry._forNullAssertPattern);
    node.visitChildren(this);
  }

  @override
  void visitNullAwareElement(NullAwareElement node) {
    _runSubscriptions(node, _registry._forNullAwareElement);
    node.visitChildren(this);
  }

  @override
  void visitNullCheckPattern(NullCheckPattern node) {
    _runSubscriptions(node, _registry._forNullCheckPattern);
    node.visitChildren(this);
  }

  @override
  void visitNullLiteral(NullLiteral node) {
    _runSubscriptions(node, _registry._forNullLiteral);
    node.visitChildren(this);
  }

  @override
  void visitObjectPattern(ObjectPattern node) {
    _runSubscriptions(node, _registry._forObjectPattern);
    node.visitChildren(this);
  }

  @override
  void visitParenthesizedExpression(ParenthesizedExpression node) {
    _runSubscriptions(node, _registry._forParenthesizedExpression);
    node.visitChildren(this);
  }

  @override
  void visitParenthesizedPattern(ParenthesizedPattern node) {
    _runSubscriptions(node, _registry._forParenthesizedPattern);
    node.visitChildren(this);
  }

  @override
  void visitPartDirective(PartDirective node) {
    _runSubscriptions(node, _registry._forPartDirective);
    node.visitChildren(this);
  }

  @override
  void visitPartOfDirective(PartOfDirective node) {
    _runSubscriptions(node, _registry._forPartOfDirective);
    node.visitChildren(this);
  }

  @override
  void visitPatternAssignment(PatternAssignment node) {
    _runSubscriptions(node, _registry._forPatternAssignment);
    node.visitChildren(this);
  }

  @override
  void visitPatternField(PatternField node) {
    _runSubscriptions(node, _registry._forPatternField);
    node.visitChildren(this);
  }

  @override
  void visitPatternFieldName(PatternFieldName node) {
    _runSubscriptions(node, _registry._forPatternFieldName);
    node.visitChildren(this);
  }

  @override
  void visitPatternVariableDeclaration(PatternVariableDeclaration node) {
    _runSubscriptions(node, _registry._forPatternVariableDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitPatternVariableDeclarationStatement(
    PatternVariableDeclarationStatement node,
  ) {
    _runSubscriptions(node, _registry._forPatternVariableDeclarationStatement);
    node.visitChildren(this);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    _runSubscriptions(node, _registry._forPostfixExpression);
    node.visitChildren(this);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    _runSubscriptions(node, _registry._forPrefixedIdentifier);
    node.visitChildren(this);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    _runSubscriptions(node, _registry._forPrefixExpression);
    node.visitChildren(this);
  }

  @override
  void visitPrimaryConstructorBody(PrimaryConstructorBody node) {
    _runSubscriptions(node, _registry._forPrimaryConstructorBody);
    node.visitChildren(this);
  }

  @override
  void visitPrimaryConstructorDeclaration(PrimaryConstructorDeclaration node) {
    _runSubscriptions(node, _registry._forPrimaryConstructorDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitPrimaryConstructorName(PrimaryConstructorName node) {
    _runSubscriptions(node, _registry._forPrimaryConstructorName);
    node.visitChildren(this);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    _runSubscriptions(node, _registry._forPropertyAccess);
    node.visitChildren(this);
  }

  @override
  void visitRecordLiteral(RecordLiteral node) {
    _runSubscriptions(node, _registry._forRecordLiteral);
    node.visitChildren(this);
  }

  @override
  void visitRecordLiteralNamedField(RecordLiteralNamedField node) {
    _runSubscriptions(node, _registry._forRecordLiteralNamedField);
    node.visitChildren(this);
  }

  @override
  void visitRecordPattern(RecordPattern node) {
    _runSubscriptions(node, _registry._forRecordPattern);
    node.visitChildren(this);
  }

  @override
  void visitRecordTypeAnnotation(RecordTypeAnnotation node) {
    _runSubscriptions(node, _registry._forRecordTypeAnnotation);
    node.visitChildren(this);
  }

  @override
  void visitRecordTypeAnnotationNamedField(
    RecordTypeAnnotationNamedField node,
  ) {
    _runSubscriptions(node, _registry._forRecordTypeAnnotationNamedField);
    node.visitChildren(this);
  }

  @override
  void visitRecordTypeAnnotationNamedFields(
    RecordTypeAnnotationNamedFields node,
  ) {
    _runSubscriptions(node, _registry._forRecordTypeAnnotationNamedFields);
    node.visitChildren(this);
  }

  @override
  void visitRecordTypeAnnotationPositionalField(
    RecordTypeAnnotationPositionalField node,
  ) {
    _runSubscriptions(node, _registry._forRecordTypeAnnotationPositionalField);
    node.visitChildren(this);
  }

  @override
  void visitRedirectingConstructorInvocation(
    RedirectingConstructorInvocation node,
  ) {
    _runSubscriptions(node, _registry._forRedirectingConstructorInvocation);
    node.visitChildren(this);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    _runSubscriptions(node, _registry._forRegularFormalParameter);
    node.visitChildren(this);
  }

  @override
  void visitRelationalPattern(RelationalPattern node) {
    _runSubscriptions(node, _registry._forRelationalPattern);
    node.visitChildren(this);
  }

  @override
  void visitRestPatternElement(RestPatternElement node) {
    _runSubscriptions(node, _registry._forRestPatternElement);
    node.visitChildren(this);
  }

  @override
  void visitRethrowExpression(RethrowExpression node) {
    _runSubscriptions(node, _registry._forRethrowExpression);
    node.visitChildren(this);
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    _runSubscriptions(node, _registry._forReturnStatement);
    node.visitChildren(this);
  }

  @override
  void visitScriptTag(ScriptTag node) {
    _runSubscriptions(node, _registry._forScriptTag);
    node.visitChildren(this);
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    _runSubscriptions(node, _registry._forSetOrMapLiteral);
    node.visitChildren(this);
  }

  @override
  void visitShowCombinator(ShowCombinator node) {
    _runSubscriptions(node, _registry._forShowCombinator);
    node.visitChildren(this);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    _runSubscriptions(node, _registry._forSimpleIdentifier);
    node.visitChildren(this);
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    _runSubscriptions(node, _registry._forSimpleStringLiteral);
    node.visitChildren(this);
  }

  @override
  void visitSpreadElement(SpreadElement node) {
    _runSubscriptions(node, _registry._forSpreadElement);
    node.visitChildren(this);
  }

  @override
  void visitStringInterpolation(StringInterpolation node) {
    _runSubscriptions(node, _registry._forStringInterpolation);
    node.visitChildren(this);
  }

  @override
  void visitSuperConstructorInvocation(SuperConstructorInvocation node) {
    _runSubscriptions(node, _registry._forSuperConstructorInvocation);
    node.visitChildren(this);
  }

  @override
  void visitSuperExpression(SuperExpression node) {
    _runSubscriptions(node, _registry._forSuperExpression);
    node.visitChildren(this);
  }

  @override
  void visitSuperFormalParameter(SuperFormalParameter node) {
    _runSubscriptions(node, _registry._forSuperFormalParameter);
    node.visitChildren(this);
  }

  @override
  void visitSwitchCase(SwitchCase node) {
    _runSubscriptions(node, _registry._forSwitchCase);
    node.visitChildren(this);
  }

  @override
  void visitSwitchDefault(SwitchDefault node) {
    _runSubscriptions(node, _registry._forSwitchDefault);
    node.visitChildren(this);
  }

  @override
  void visitSwitchExpression(SwitchExpression node) {
    _runSubscriptions(node, _registry._forSwitchExpression);
    node.visitChildren(this);
  }

  @override
  void visitSwitchExpressionCase(SwitchExpressionCase node) {
    _runSubscriptions(node, _registry._forSwitchExpressionCase);
    node.visitChildren(this);
  }

  @override
  void visitSwitchPatternCase(SwitchPatternCase node) {
    _runSubscriptions(node, _registry._forSwitchPatternCase);
    node.visitChildren(this);
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    _runSubscriptions(node, _registry._forSwitchStatement);
    node.visitChildren(this);
  }

  @override
  void visitSymbolLiteral(SymbolLiteral node) {
    _runSubscriptions(node, _registry._forSymbolLiteral);
    node.visitChildren(this);
  }

  @override
  void visitThisExpression(ThisExpression node) {
    _runSubscriptions(node, _registry._forThisExpression);
    node.visitChildren(this);
  }

  @override
  void visitThrowExpression(ThrowExpression node) {
    _runSubscriptions(node, _registry._forThrowExpression);
    node.visitChildren(this);
  }

  @override
  void visitTopLevelVariableDeclaration(TopLevelVariableDeclaration node) {
    _runSubscriptions(node, _registry._forTopLevelVariableDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitTryStatement(TryStatement node) {
    _runSubscriptions(node, _registry._forTryStatement);
    node.visitChildren(this);
  }

  @override
  void visitTypeArgumentList(TypeArgumentList node) {
    _runSubscriptions(node, _registry._forTypeArgumentList);
    node.visitChildren(this);
  }

  @override
  void visitTypeLiteral(TypeLiteral node) {
    _runSubscriptions(node, _registry._forTypeLiteral);
    node.visitChildren(this);
  }

  @override
  void visitTypeParameter(TypeParameter node) {
    _runSubscriptions(node, _registry._forTypeParameter);
    node.visitChildren(this);
  }

  @override
  void visitTypeParameterList(TypeParameterList node) {
    _runSubscriptions(node, _registry._forTypeParameterList);
    node.visitChildren(this);
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    _runSubscriptions(node, _registry._forVariableDeclaration);
    node.visitChildren(this);
  }

  @override
  void visitVariableDeclarationList(VariableDeclarationList node) {
    _runSubscriptions(node, _registry._forVariableDeclarationList);
    node.visitChildren(this);
  }

  @override
  void visitVariableDeclarationStatement(VariableDeclarationStatement node) {
    _runSubscriptions(node, _registry._forVariableDeclarationStatement);
    node.visitChildren(this);
  }

  @override
  void visitWhenClause(WhenClause node) {
    _runSubscriptions(node, _registry._forWhenClause);
    node.visitChildren(this);
  }

  @override
  void visitWhileStatement(WhileStatement node) {
    _runSubscriptions(node, _registry._forWhileStatement);
    node.visitChildren(this);
  }

  @override
  void visitWildcardPattern(WildcardPattern node) {
    _runSubscriptions(node, _registry._forWildcardPattern);
    node.visitChildren(this);
  }

  @override
  void visitWithClause(WithClause node) {
    _runSubscriptions(node, _registry._forWithClause);
    node.visitChildren(this);
  }

  @override
  void visitYieldStatement(YieldStatement node) {
    _runSubscriptions(node, _registry._forYieldStatement);
    node.visitChildren(this);
  }

  /// Handles exceptions that occur during the execution of an [AnalysisRule].
  void _logException(
    AstNode node,
    AbstractAnalysisRule visitor,
    Object exception,
    StackTrace stackTrace,
  ) {
    var buffer = StringBuffer();
    buffer.write('Exception while using a ${visitor.runtimeType} to visit a ');
    AstNode? currentNode = node;
    var first = true;
    // AnalysisRuleVisitor uses V1 traversal, so keep this parent walk in V1.
    while (currentNode != null) {
      if (first) {
        first = false;
      } else {
        buffer.write(' in ');
      }
      buffer.write(currentNode.runtimeType);
      currentNode = currentNode.parent;
    }
    // TODO(39284): should this exception be silent?
    AnalysisEngine.instance.instrumentationService.logException(
      SilentException(buffer.toString(), exception, stackTrace),
    );
  }

  void _runAfterLibrarySubscriptions(
    List<_AfterLibrarySubscription> subscriptions,
  ) {
    for (var subscription in subscriptions) {
      var timer = subscription.timer;
      timer?.start();
      subscription.callback();
      timer?.stop();
    }
  }

  void _runSubscriptions<T extends AstNode>(
    T node,
    List<_Subscription<T>> subscriptions,
  ) {
    for (var subscription in subscriptions) {
      var timer = subscription.timer;
      timer?.start();
      try {
        node.accept(subscription.visitor);
      } catch (exception, stackTrace) {
        _logException(node, subscription.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      }
      timer?.stop();
    }
  }
}

/// The AST visitor that runs [AstVisitor2] handlers from the [_registry].
class AnalysisRuleVisitor2 implements AstVisitor2<void> {
  final RuleVisitorRegistryImpl2 _registry;

  /// Whether exceptions should be propagated (by rethrowing them).
  final bool _shouldPropagateExceptions;

  new(this._registry, {this._shouldPropagateExceptions = false});

  void afterLibrary() {
    _runAfterLibrarySubscriptions(_registry._afterLibrary);
  }

  @override
  void visitAdjacentStrings(AdjacentStrings node) {
    _runSubscriptions(node, _registry._forAdjacentStrings);
    var adjacentStringsEntries = _registry._forAdjacentStringsHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < adjacentStringsEntries.length; i++) {
      var entry = adjacentStringsEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAdjacentStrings(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitAnnotation(Annotation node) {
    _runSubscriptions(node, _registry._forAnnotation);
    var annotationEntries = _registry._forAnnotationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < annotationEntries.length; i++) {
      var entry = annotationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAnnotation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitAnonymousBlockBody(AnonymousBlockBody node) {
    _runSubscriptions(node, _registry._forAnonymousBlockBody);
    var anonymousBlockBodyEntries = _registry._forAnonymousBlockBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < anonymousBlockBodyEntries.length; i++) {
      var entry = anonymousBlockBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAnonymousBlockBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitAnonymousExpressionBody(AnonymousExpressionBody node) {
    _runSubscriptions(node, _registry._forAnonymousExpressionBody);
    var anonymousExpressionBodyEntries =
        _registry._forAnonymousExpressionBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < anonymousExpressionBodyEntries.length; i++) {
      var entry = anonymousExpressionBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAnonymousExpressionBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitAnonymousMethodInvocation(AnonymousMethodInvocation node) {
    _runSubscriptions(node, _registry._forAnonymousMethodInvocation);
    var anonymousMethodInvocationEntries =
        _registry._forAnonymousMethodInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < anonymousMethodInvocationEntries.length; i++) {
      var entry = anonymousMethodInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAnonymousMethodInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitArgumentList(ArgumentList node) {
    _runSubscriptions(node, _registry._forArgumentList);
    var argumentListEntries = _registry._forArgumentListHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < argumentListEntries.length; i++) {
      var entry = argumentListEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleArgumentList(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitAsExpression(AsExpression node) {
    _runSubscriptions(node, _registry._forAsExpression);
    var asExpressionEntries = _registry._forAsExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < asExpressionEntries.length; i++) {
      var entry = asExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAsExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitAssertInitializer(AssertInitializer node) {
    _runSubscriptions(node, _registry._forAssertInitializer);
    var assertInitializerEntries = _registry._forAssertInitializerHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assertInitializerEntries.length; i++) {
      var entry = assertInitializerEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssertInitializer(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assertionEntries = _registry._forAssertionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assertionEntries.length; i++) {
      var entry = assertionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssertion(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitAssertStatement(AssertStatement node) {
    _runSubscriptions(node, _registry._forAssertStatement);
    var assertStatementEntries = _registry._forAssertStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assertStatementEntries.length; i++) {
      var entry = assertStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssertStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assertionEntries = _registry._forAssertionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assertionEntries.length; i++) {
      var entry = assertionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssertion(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitAssignedVariablePattern(AssignedVariablePattern node) {
    _runSubscriptions(node, _registry._forAssignedVariablePattern);
    var assignedVariablePatternEntries =
        _registry._forAssignedVariablePatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignedVariablePatternEntries.length; i++) {
      var entry = assignedVariablePatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignedVariablePattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitAwaitExpression(AwaitExpression node) {
    _runSubscriptions(node, _registry._forAwaitExpression);
    var awaitExpressionEntries = _registry._forAwaitExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < awaitExpressionEntries.length; i++) {
      var entry = awaitExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAwaitExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitBinaryOperatorInvocation(BinaryOperatorInvocation node) {
    _runSubscriptions(node, _registry._forBinaryOperatorInvocation);
    var binaryOperatorInvocationEntries =
        _registry._forBinaryOperatorInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < binaryOperatorInvocationEntries.length; i++) {
      var entry = binaryOperatorInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleBinaryOperatorInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitBlock(Block node) {
    _runSubscriptions(node, _registry._forBlock);
    var blockEntries = _registry._forBlockHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < blockEntries.length; i++) {
      var entry = blockEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleBlock(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitBlockEnumDeclarationBody(BlockEnumDeclarationBody node) {
    _runSubscriptions(node, _registry._forBlockEnumDeclarationBody);
    var blockEnumDeclarationBodyEntries =
        _registry._forBlockEnumDeclarationBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < blockEnumDeclarationBodyEntries.length; i++) {
      var entry = blockEnumDeclarationBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleBlockEnumDeclarationBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitBlockFunctionBody(BlockFunctionBody node) {
    _runSubscriptions(node, _registry._forBlockFunctionBody);
    var blockFunctionBodyEntries = _registry._forBlockFunctionBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < blockFunctionBodyEntries.length; i++) {
      var entry = blockFunctionBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleBlockFunctionBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitBlockInstanceDeclarationBody(BlockInstanceDeclarationBody node) {
    _runSubscriptions(node, _registry._forBlockInstanceDeclarationBody);
    var blockInstanceDeclarationBodyEntries =
        _registry._forBlockInstanceDeclarationBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < blockInstanceDeclarationBodyEntries.length; i++) {
      var entry = blockInstanceDeclarationBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleBlockInstanceDeclarationBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    _runSubscriptions(node, _registry._forBooleanLiteral);
    var booleanLiteralEntries = _registry._forBooleanLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < booleanLiteralEntries.length; i++) {
      var entry = booleanLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleBooleanLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitBreakStatement(BreakStatement node) {
    _runSubscriptions(node, _registry._forBreakStatement);
    var breakStatementEntries = _registry._forBreakStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < breakStatementEntries.length; i++) {
      var entry = breakStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleBreakStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCallInvocation(CallInvocation node) {
    _runSubscriptions(node, _registry._forCallInvocation);
    var callInvocationEntries = _registry._forCallInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < callInvocationEntries.length; i++) {
      var entry = callInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCallInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionInvocationEntries = _registry._forFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionInvocationEntries.length; i++) {
      var entry = functionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitCascadeExpression(CascadeExpression node) {
    _runSubscriptions(node, _registry._forCascadeExpression);
    var cascadeExpressionEntries = _registry._forCascadeExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < cascadeExpressionEntries.length; i++) {
      var entry = cascadeExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCascadeExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCascadeIndexAssignmentTarget(CascadeIndexAssignmentTarget node) {
    _runSubscriptions(node, _registry._forCascadeIndexAssignmentTarget);
    var cascadeIndexAssignmentTargetEntries =
        _registry._forCascadeIndexAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < cascadeIndexAssignmentTargetEntries.length; i++) {
      var entry = cascadeIndexAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCascadeIndexAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var indexAssignmentTargetEntries =
        _registry._forIndexAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < indexAssignmentTargetEntries.length; i++) {
      var entry = indexAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIndexAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCascadeIndexExpression(CascadeIndexExpression node) {
    _runSubscriptions(node, _registry._forCascadeIndexExpression);
    var cascadeIndexExpressionEntries =
        _registry._forCascadeIndexExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < cascadeIndexExpressionEntries.length; i++) {
      var entry = cascadeIndexExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCascadeIndexExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var indexExpression2Entries = _registry._forIndexExpression2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < indexExpression2Entries.length; i++) {
      var entry = indexExpression2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIndexExpression2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCascadeMethodInvocation(CascadeMethodInvocation node) {
    _runSubscriptions(node, _registry._forCascadeMethodInvocation);
    var cascadeMethodInvocationEntries =
        _registry._forCascadeMethodInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < cascadeMethodInvocationEntries.length; i++) {
      var entry = cascadeMethodInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCascadeMethodInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedFunctionInvocationEntries =
        _registry._forNamedFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedFunctionInvocationEntries.length; i++) {
      var entry = namedFunctionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionInvocationEntries = _registry._forFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionInvocationEntries.length; i++) {
      var entry = functionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCascadePropertyAssignmentTarget(
    CascadePropertyAssignmentTarget node,
  ) {
    _runSubscriptions(node, _registry._forCascadePropertyAssignmentTarget);
    var cascadePropertyAssignmentTargetEntries =
        _registry._forCascadePropertyAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < cascadePropertyAssignmentTargetEntries.length; i++) {
      var entry = cascadePropertyAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCascadePropertyAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var propertyAssignmentTargetEntries =
        _registry._forPropertyAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < propertyAssignmentTargetEntries.length; i++) {
      var entry = propertyAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePropertyAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedAssignmentTargetEntries =
        _registry._forNamedAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedAssignmentTargetEntries.length; i++) {
      var entry = namedAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCascadePropertyExtraction(CascadePropertyExtraction node) {
    _runSubscriptions(node, _registry._forCascadePropertyExtraction);
    var cascadePropertyExtractionEntries =
        _registry._forCascadePropertyExtractionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < cascadePropertyExtractionEntries.length; i++) {
      var entry = cascadePropertyExtractionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCascadePropertyExtraction(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var propertyExtractionEntries = _registry._forPropertyExtractionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < propertyExtractionEntries.length; i++) {
      var entry = propertyExtractionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePropertyExtraction(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var nameExpressionEntries = _registry._forNameExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nameExpressionEntries.length; i++) {
      var entry = nameExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNameExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCascadeSection(CascadeSection node) {
    _runSubscriptions(node, _registry._forCascadeSection);
    var cascadeSectionEntries = _registry._forCascadeSectionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < cascadeSectionEntries.length; i++) {
      var entry = cascadeSectionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCascadeSection(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitCaseClause(CaseClause node) {
    _runSubscriptions(node, _registry._forCaseClause);
    var caseClauseEntries = _registry._forCaseClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < caseClauseEntries.length; i++) {
      var entry = caseClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCaseClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitCastPattern(CastPattern node) {
    _runSubscriptions(node, _registry._forCastPattern);
    var castPatternEntries = _registry._forCastPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < castPatternEntries.length; i++) {
      var entry = castPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCastPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitCatchClause(CatchClause node) {
    _runSubscriptions(node, _registry._forCatchClause);
    var catchClauseEntries = _registry._forCatchClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < catchClauseEntries.length; i++) {
      var entry = catchClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCatchClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitCatchClauseParameter(CatchClauseParameter node) {
    _runSubscriptions(node, _registry._forCatchClauseParameter);
    var catchClauseParameterEntries = _registry._forCatchClauseParameterHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < catchClauseParameterEntries.length; i++) {
      var entry = catchClauseParameterEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCatchClauseParameter(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitClassDeclaration2(ClassDeclaration2 node) {
    _runSubscriptions(node, _registry._forClassDeclaration2);
    var classDeclaration2Entries = _registry._forClassDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < classDeclaration2Entries.length; i++) {
      var entry = classDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleClassDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitClassTypeAlias2(ClassTypeAlias2 node) {
    _runSubscriptions(node, _registry._forClassTypeAlias2);
    var classTypeAlias2Entries = _registry._forClassTypeAlias2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < classTypeAlias2Entries.length; i++) {
      var entry = classTypeAlias2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleClassTypeAlias2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCombinatorName(CombinatorName node) {
    _runSubscriptions(node, _registry._forCombinatorName);
    var combinatorNameEntries = _registry._forCombinatorNameHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < combinatorNameEntries.length; i++) {
      var entry = combinatorNameEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCombinatorName(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitComment(Comment node) {
    _runSubscriptions(node, _registry._forComment);
    var commentEntries = _registry._forCommentHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < commentEntries.length; i++) {
      var entry = commentEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleComment(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitCommentReference(CommentReference node) {
    _runSubscriptions(node, _registry._forCommentReference);
    var commentReferenceEntries = _registry._forCommentReferenceHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < commentReferenceEntries.length; i++) {
      var entry = commentReferenceEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCommentReference(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCommentReferenceComponent(CommentReferenceComponent node) {
    _runSubscriptions(node, _registry._forCommentReferenceComponent);
    var commentReferenceComponentEntries =
        _registry._forCommentReferenceComponentHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < commentReferenceComponentEntries.length; i++) {
      var entry = commentReferenceComponentEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCommentReferenceComponent(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCommentReferenceTypeArgumentList(
    CommentReferenceTypeArgumentList node,
  ) {
    _runSubscriptions(node, _registry._forCommentReferenceTypeArgumentList);
    var commentReferenceTypeArgumentListEntries =
        _registry._forCommentReferenceTypeArgumentListHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < commentReferenceTypeArgumentListEntries.length; i++) {
      var entry = commentReferenceTypeArgumentListEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCommentReferenceTypeArgumentList(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitCompilationUnit(CompilationUnit node) {
    _runSubscriptions(node, _registry._forCompilationUnit);
    var compilationUnitEntries = _registry._forCompilationUnitHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < compilationUnitEntries.length; i++) {
      var entry = compilationUnitEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCompilationUnit(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitCompoundAssignment(CompoundAssignment node) {
    _runSubscriptions(node, _registry._forCompoundAssignment);
    var compoundAssignmentEntries = _registry._forCompoundAssignmentHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < compoundAssignmentEntries.length; i++) {
      var entry = compoundAssignmentEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCompoundAssignment(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentExpression2Entries =
        _registry._forAssignmentExpression2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentExpression2Entries.length; i++) {
      var entry = assignmentExpression2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentExpression2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    _runSubscriptions(node, _registry._forConditionalExpression);
    var conditionalExpressionEntries =
        _registry._forConditionalExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < conditionalExpressionEntries.length; i++) {
      var entry = conditionalExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConditionalExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitConfiguration(Configuration node) {
    _runSubscriptions(node, _registry._forConfiguration);
    var configurationEntries = _registry._forConfigurationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < configurationEntries.length; i++) {
      var entry = configurationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConfiguration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitConstantPattern(ConstantPattern node) {
    _runSubscriptions(node, _registry._forConstantPattern);
    var constantPatternEntries = _registry._forConstantPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constantPatternEntries.length; i++) {
      var entry = constantPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstantPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitConstructorFieldInitializer(ConstructorFieldInitializer node) {
    _runSubscriptions(node, _registry._forConstructorFieldInitializer);
    var constructorFieldInitializerEntries =
        _registry._forConstructorFieldInitializerHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorFieldInitializerEntries.length; i++) {
      var entry = constructorFieldInitializerEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorFieldInitializer(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitConstructorQualifier(ConstructorQualifier node) {
    _runSubscriptions(node, _registry._forConstructorQualifier);
    var constructorQualifierEntries = _registry._forConstructorQualifierHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorQualifierEntries.length; i++) {
      var entry = constructorQualifierEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorQualifier(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitConstructorReference2(ConstructorReference2 node) {
    _runSubscriptions(node, _registry._forConstructorReference2);
    var constructorReference2Entries =
        _registry._forConstructorReference2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorReference2Entries.length; i++) {
      var entry = constructorReference2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorReference2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitConstructorSelector(ConstructorSelector node) {
    _runSubscriptions(node, _registry._forConstructorSelector);
    var constructorSelectorEntries = _registry._forConstructorSelectorHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorSelectorEntries.length; i++) {
      var entry = constructorSelectorEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorSelector(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitConstructorTearOff(ConstructorTearOff node) {
    _runSubscriptions(node, _registry._forConstructorTearOff);
    var constructorTearOffEntries = _registry._forConstructorTearOffHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorTearOffEntries.length; i++) {
      var entry = constructorTearOffEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorTearOff(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitContinueStatement(ContinueStatement node) {
    _runSubscriptions(node, _registry._forContinueStatement);
    var continueStatementEntries = _registry._forContinueStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < continueStatementEntries.length; i++) {
      var entry = continueStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleContinueStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitDeclaredIdentifier(DeclaredIdentifier node) {
    _runSubscriptions(node, _registry._forDeclaredIdentifier);
    var declaredIdentifierEntries = _registry._forDeclaredIdentifierHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < declaredIdentifierEntries.length; i++) {
      var entry = declaredIdentifierEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDeclaredIdentifier(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    _runSubscriptions(node, _registry._forDeclaredVariablePattern);
    var declaredVariablePatternEntries =
        _registry._forDeclaredVariablePatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < declaredVariablePatternEntries.length; i++) {
      var entry = declaredVariablePatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDeclaredVariablePattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitDelimitedFormalParameters(DelimitedFormalParameters node) {
    _runSubscriptions(node, _registry._forDelimitedFormalParameters);
    var delimitedFormalParametersEntries =
        _registry._forDelimitedFormalParametersHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < delimitedFormalParametersEntries.length; i++) {
      var entry = delimitedFormalParametersEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDelimitedFormalParameters(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitDirectAssignment(DirectAssignment node) {
    _runSubscriptions(node, _registry._forDirectAssignment);
    var directAssignmentEntries = _registry._forDirectAssignmentHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < directAssignmentEntries.length; i++) {
      var entry = directAssignmentEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDirectAssignment(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentExpression2Entries =
        _registry._forAssignmentExpression2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentExpression2Entries.length; i++) {
      var entry = assignmentExpression2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentExpression2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitDoStatement(DoStatement node) {
    _runSubscriptions(node, _registry._forDoStatement);
    var doStatementEntries = _registry._forDoStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < doStatementEntries.length; i++) {
      var entry = doStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDoStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitDotShorthandConstructorInvocation2(
    DotShorthandConstructorInvocation2 node,
  ) {
    _runSubscriptions(node, _registry._forDotShorthandConstructorInvocation2);
    var dotShorthandConstructorInvocation2Entries =
        _registry._forDotShorthandConstructorInvocation2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < dotShorthandConstructorInvocation2Entries.length; i++) {
      var entry = dotShorthandConstructorInvocation2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDotShorthandConstructorInvocation2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var constructorInvocationEntries =
        _registry._forConstructorInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorInvocationEntries.length; i++) {
      var entry = constructorInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitDotShorthandMethodInvocation(DotShorthandMethodInvocation node) {
    _runSubscriptions(node, _registry._forDotShorthandMethodInvocation);
    var dotShorthandMethodInvocationEntries =
        _registry._forDotShorthandMethodInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < dotShorthandMethodInvocationEntries.length; i++) {
      var entry = dotShorthandMethodInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDotShorthandMethodInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedFunctionInvocationEntries =
        _registry._forNamedFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedFunctionInvocationEntries.length; i++) {
      var entry = namedFunctionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionInvocationEntries = _registry._forFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionInvocationEntries.length; i++) {
      var entry = functionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitDotShorthandNameExpression(DotShorthandNameExpression node) {
    _runSubscriptions(node, _registry._forDotShorthandNameExpression);
    var dotShorthandNameExpressionEntries =
        _registry._forDotShorthandNameExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < dotShorthandNameExpressionEntries.length; i++) {
      var entry = dotShorthandNameExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDotShorthandNameExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var nameExpressionEntries = _registry._forNameExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nameExpressionEntries.length; i++) {
      var entry = nameExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNameExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitDottedName(DottedName node) {
    _runSubscriptions(node, _registry._forDottedName);
    var dottedNameEntries = _registry._forDottedNameHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < dottedNameEntries.length; i++) {
      var entry = dottedNameEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDottedName(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitDoubleLiteral(DoubleLiteral node) {
    _runSubscriptions(node, _registry._forDoubleLiteral);
    var doubleLiteralEntries = _registry._forDoubleLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < doubleLiteralEntries.length; i++) {
      var entry = doubleLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDoubleLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitEmptyFunctionBody(EmptyFunctionBody node) {
    _runSubscriptions(node, _registry._forEmptyFunctionBody);
    var emptyFunctionBodyEntries = _registry._forEmptyFunctionBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < emptyFunctionBodyEntries.length; i++) {
      var entry = emptyFunctionBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleEmptyFunctionBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitEmptyStatement(EmptyStatement node) {
    _runSubscriptions(node, _registry._forEmptyStatement);
    var emptyStatementEntries = _registry._forEmptyStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < emptyStatementEntries.length; i++) {
      var entry = emptyStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleEmptyStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitEnumConstantArguments(EnumConstantArguments node) {
    _runSubscriptions(node, _registry._forEnumConstantArguments);
    var enumConstantArgumentsEntries =
        _registry._forEnumConstantArgumentsHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < enumConstantArgumentsEntries.length; i++) {
      var entry = enumConstantArgumentsEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleEnumConstantArguments(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitEnumConstantDeclaration2(EnumConstantDeclaration2 node) {
    _runSubscriptions(node, _registry._forEnumConstantDeclaration2);
    var enumConstantDeclaration2Entries =
        _registry._forEnumConstantDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < enumConstantDeclaration2Entries.length; i++) {
      var entry = enumConstantDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleEnumConstantDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitEnumDeclaration2(EnumDeclaration2 node) {
    _runSubscriptions(node, _registry._forEnumDeclaration2);
    var enumDeclaration2Entries = _registry._forEnumDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < enumDeclaration2Entries.length; i++) {
      var entry = enumDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleEnumDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitExportDirective(ExportDirective node) {
    _runSubscriptions(node, _registry._forExportDirective);
    var exportDirectiveEntries = _registry._forExportDirectiveHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < exportDirectiveEntries.length; i++) {
      var entry = exportDirectiveEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleExportDirective(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namespaceDirectiveEntries = _registry._forNamespaceDirectiveHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namespaceDirectiveEntries.length; i++) {
      var entry = namespaceDirectiveEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamespaceDirective(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    _runSubscriptions(node, _registry._forExpressionFunctionBody);
    var expressionFunctionBodyEntries =
        _registry._forExpressionFunctionBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < expressionFunctionBodyEntries.length; i++) {
      var entry = expressionFunctionBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleExpressionFunctionBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    _runSubscriptions(node, _registry._forExpressionStatement);
    var expressionStatementEntries = _registry._forExpressionStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < expressionStatementEntries.length; i++) {
      var entry = expressionStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleExpressionStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitExtendsClause(ExtendsClause node) {
    _runSubscriptions(node, _registry._forExtendsClause);
    var extendsClauseEntries = _registry._forExtendsClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < extendsClauseEntries.length; i++) {
      var entry = extendsClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleExtendsClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitExtensionDeclaration2(ExtensionDeclaration2 node) {
    _runSubscriptions(node, _registry._forExtensionDeclaration2);
    var extensionDeclaration2Entries =
        _registry._forExtensionDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < extensionDeclaration2Entries.length; i++) {
      var entry = extensionDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleExtensionDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitExtensionOnClause(ExtensionOnClause node) {
    _runSubscriptions(node, _registry._forExtensionOnClause);
    var extensionOnClauseEntries = _registry._forExtensionOnClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < extensionOnClauseEntries.length; i++) {
      var entry = extensionOnClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleExtensionOnClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitExtensionOverride2(ExtensionOverride2 node) {
    _runSubscriptions(node, _registry._forExtensionOverride2);
    var extensionOverride2Entries = _registry._forExtensionOverride2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < extensionOverride2Entries.length; i++) {
      var entry = extensionOverride2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleExtensionOverride2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitExtensionTypeDeclaration2(ExtensionTypeDeclaration2 node) {
    _runSubscriptions(node, _registry._forExtensionTypeDeclaration2);
    var extensionTypeDeclaration2Entries =
        _registry._forExtensionTypeDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < extensionTypeDeclaration2Entries.length; i++) {
      var entry = extensionTypeDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleExtensionTypeDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitField2(Field2 node) {
    _runSubscriptions(node, _registry._forField2);
    var field2Entries = _registry._forField2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < field2Entries.length; i++) {
      var entry = field2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleField2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var declaredVariableEntries = _registry._forDeclaredVariableHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < declaredVariableEntries.length; i++) {
      var entry = declaredVariableEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDeclaredVariable(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    _runSubscriptions(node, _registry._forFieldFormalParameter);
    var fieldFormalParameterEntries = _registry._forFieldFormalParameterHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < fieldFormalParameterEntries.length; i++) {
      var entry = fieldFormalParameterEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFieldFormalParameter(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var formalParameterEntries = _registry._forFormalParameterHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < formalParameterEntries.length; i++) {
      var entry = formalParameterEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFormalParameter(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitFieldsDeclaration(FieldsDeclaration node) {
    _runSubscriptions(node, _registry._forFieldsDeclaration);
    var fieldsDeclarationEntries = _registry._forFieldsDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < fieldsDeclarationEntries.length; i++) {
      var entry = fieldsDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFieldsDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var nonLocalVariablesDeclarationEntries =
        _registry._forNonLocalVariablesDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nonLocalVariablesDeclarationEntries.length; i++) {
      var entry = nonLocalVariablesDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNonLocalVariablesDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var variablesDeclarationEntries = _registry._forVariablesDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < variablesDeclarationEntries.length; i++) {
      var entry = variablesDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleVariablesDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitForEachPartsWithDeclaration(ForEachPartsWithDeclaration node) {
    _runSubscriptions(node, _registry._forForEachPartsWithDeclaration);
    var forEachPartsWithDeclarationEntries =
        _registry._forForEachPartsWithDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forEachPartsWithDeclarationEntries.length; i++) {
      var entry = forEachPartsWithDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForEachPartsWithDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node) {
    _runSubscriptions(node, _registry._forForEachPartsWithIdentifier);
    var forEachPartsWithIdentifierEntries =
        _registry._forForEachPartsWithIdentifierHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forEachPartsWithIdentifierEntries.length; i++) {
      var entry = forEachPartsWithIdentifierEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForEachPartsWithIdentifier(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitForEachPartsWithPattern(ForEachPartsWithPattern node) {
    _runSubscriptions(node, _registry._forForEachPartsWithPattern);
    var forEachPartsWithPatternEntries =
        _registry._forForEachPartsWithPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forEachPartsWithPatternEntries.length; i++) {
      var entry = forEachPartsWithPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForEachPartsWithPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitForElement(ForElement node) {
    _runSubscriptions(node, _registry._forForElement);
    var forElementEntries = _registry._forForElementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forElementEntries.length; i++) {
      var entry = forElementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForElement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var forLoopEntries = _registry._forForLoopHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forLoopEntries.length; i++) {
      var entry = forLoopEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForLoop(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitFormalParameterDefaultClause(FormalParameterDefaultClause node) {
    _runSubscriptions(node, _registry._forFormalParameterDefaultClause);
    var formalParameterDefaultClauseEntries =
        _registry._forFormalParameterDefaultClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < formalParameterDefaultClauseEntries.length; i++) {
      var entry = formalParameterDefaultClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFormalParameterDefaultClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitFormalParameterList(FormalParameterList node) {
    _runSubscriptions(node, _registry._forFormalParameterList);
    var formalParameterListEntries = _registry._forFormalParameterListHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < formalParameterListEntries.length; i++) {
      var entry = formalParameterListEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFormalParameterList(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitForPartsWithDeclarations(ForPartsWithDeclarations node) {
    _runSubscriptions(node, _registry._forForPartsWithDeclarations);
    var forPartsWithDeclarationsEntries =
        _registry._forForPartsWithDeclarationsHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forPartsWithDeclarationsEntries.length; i++) {
      var entry = forPartsWithDeclarationsEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForPartsWithDeclarations(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitForPartsWithExpression(ForPartsWithExpression node) {
    _runSubscriptions(node, _registry._forForPartsWithExpression);
    var forPartsWithExpressionEntries =
        _registry._forForPartsWithExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forPartsWithExpressionEntries.length; i++) {
      var entry = forPartsWithExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForPartsWithExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitForPartsWithPattern(ForPartsWithPattern node) {
    _runSubscriptions(node, _registry._forForPartsWithPattern);
    var forPartsWithPatternEntries = _registry._forForPartsWithPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forPartsWithPatternEntries.length; i++) {
      var entry = forPartsWithPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForPartsWithPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitForStatement(ForStatement node) {
    _runSubscriptions(node, _registry._forForStatement);
    var forStatementEntries = _registry._forForStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forStatementEntries.length; i++) {
      var entry = forStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var forLoopEntries = _registry._forForLoopHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < forLoopEntries.length; i++) {
      var entry = forLoopEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleForLoop(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    _runSubscriptions(node, _registry._forFunctionExpression);
    var functionExpressionEntries = _registry._forFunctionExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionExpressionEntries.length; i++) {
      var entry = functionExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitFunctionInstantiation(FunctionInstantiation node) {
    _runSubscriptions(node, _registry._forFunctionInstantiation);
    var functionInstantiationEntries =
        _registry._forFunctionInstantiationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionInstantiationEntries.length; i++) {
      var entry = functionInstantiationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionInstantiation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitFunctionTypeAlias2(FunctionTypeAlias2 node) {
    _runSubscriptions(node, _registry._forFunctionTypeAlias2);
    var functionTypeAlias2Entries = _registry._forFunctionTypeAlias2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionTypeAlias2Entries.length; i++) {
      var entry = functionTypeAlias2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionTypeAlias2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitFunctionTypedFormalParameterSuffix(
    FunctionTypedFormalParameterSuffix node,
  ) {
    _runSubscriptions(node, _registry._forFunctionTypedFormalParameterSuffix);
    var functionTypedFormalParameterSuffixEntries =
        _registry._forFunctionTypedFormalParameterSuffixHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionTypedFormalParameterSuffixEntries.length; i++) {
      var entry = functionTypedFormalParameterSuffixEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionTypedFormalParameterSuffix(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitGenericFunctionType(GenericFunctionType node) {
    _runSubscriptions(node, _registry._forGenericFunctionType);
    var genericFunctionTypeEntries = _registry._forGenericFunctionTypeHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < genericFunctionTypeEntries.length; i++) {
      var entry = genericFunctionTypeEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleGenericFunctionType(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitGenericTypeAlias2(GenericTypeAlias2 node) {
    _runSubscriptions(node, _registry._forGenericTypeAlias2);
    var genericTypeAlias2Entries = _registry._forGenericTypeAlias2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < genericTypeAlias2Entries.length; i++) {
      var entry = genericTypeAlias2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleGenericTypeAlias2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitGetterDeclaration(GetterDeclaration node) {
    _runSubscriptions(node, _registry._forGetterDeclaration);
    var getterDeclarationEntries = _registry._forGetterDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < getterDeclarationEntries.length; i++) {
      var entry = getterDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleGetterDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var memberFunctionOrPropertyAccessorDeclarationEntries =
        _registry._forMemberFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < memberFunctionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = memberFunctionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMemberFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionOrPropertyAccessorDeclarationEntries =
        _registry._forFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < functionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = functionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitGuardedPattern(GuardedPattern node) {
    _runSubscriptions(node, _registry._forGuardedPattern);
    var guardedPatternEntries = _registry._forGuardedPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < guardedPatternEntries.length; i++) {
      var entry = guardedPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleGuardedPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitHideCombinator(HideCombinator node) {
    _runSubscriptions(node, _registry._forHideCombinator);
    var hideCombinatorEntries = _registry._forHideCombinatorHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < hideCombinatorEntries.length; i++) {
      var entry = hideCombinatorEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleHideCombinator(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var combinatorEntries = _registry._forCombinatorHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < combinatorEntries.length; i++) {
      var entry = combinatorEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCombinator(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitIfElement(IfElement node) {
    _runSubscriptions(node, _registry._forIfElement);
    var ifElementEntries = _registry._forIfElementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < ifElementEntries.length; i++) {
      var entry = ifElementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIfElement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitIfNull(IfNull node) {
    _runSubscriptions(node, _registry._forIfNull);
    var ifNullEntries = _registry._forIfNullHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < ifNullEntries.length; i++) {
      var entry = ifNullEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIfNull(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitIfNullAssignment(IfNullAssignment node) {
    _runSubscriptions(node, _registry._forIfNullAssignment);
    var ifNullAssignmentEntries = _registry._forIfNullAssignmentHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < ifNullAssignmentEntries.length; i++) {
      var entry = ifNullAssignmentEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIfNullAssignment(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentExpression2Entries =
        _registry._forAssignmentExpression2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentExpression2Entries.length; i++) {
      var entry = assignmentExpression2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentExpression2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitIfStatement(IfStatement node) {
    _runSubscriptions(node, _registry._forIfStatement);
    var ifStatementEntries = _registry._forIfStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < ifStatementEntries.length; i++) {
      var entry = ifStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIfStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitImplementsClause(ImplementsClause node) {
    _runSubscriptions(node, _registry._forImplementsClause);
    var implementsClauseEntries = _registry._forImplementsClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < implementsClauseEntries.length; i++) {
      var entry = implementsClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleImplementsClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitImplicitCallTearOff(ImplicitCallTearOff node) {
    _runSubscriptions(node, _registry._forImplicitCallTearOff);
    var implicitCallTearOffEntries = _registry._forImplicitCallTearOffHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < implicitCallTearOffEntries.length; i++) {
      var entry = implicitCallTearOffEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleImplicitCallTearOff(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitImplicitFunctionInstantiation(ImplicitFunctionInstantiation node) {
    _runSubscriptions(node, _registry._forImplicitFunctionInstantiation);
    var implicitFunctionInstantiationEntries =
        _registry._forImplicitFunctionInstantiationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < implicitFunctionInstantiationEntries.length; i++) {
      var entry = implicitFunctionInstantiationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleImplicitFunctionInstantiation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitImportDirective(ImportDirective node) {
    _runSubscriptions(node, _registry._forImportDirective);
    var importDirectiveEntries = _registry._forImportDirectiveHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < importDirectiveEntries.length; i++) {
      var entry = importDirectiveEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleImportDirective(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namespaceDirectiveEntries = _registry._forNamespaceDirectiveHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namespaceDirectiveEntries.length; i++) {
      var entry = namespaceDirectiveEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamespaceDirective(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitImportPrefixedAssignmentTarget(
    ImportPrefixedAssignmentTarget node,
  ) {
    _runSubscriptions(node, _registry._forImportPrefixedAssignmentTarget);
    var importPrefixedAssignmentTargetEntries =
        _registry._forImportPrefixedAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < importPrefixedAssignmentTargetEntries.length; i++) {
      var entry = importPrefixedAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleImportPrefixedAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedAssignmentTargetEntries =
        _registry._forNamedAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedAssignmentTargetEntries.length; i++) {
      var entry = namedAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitImportPrefixedFunctionInvocation(
    ImportPrefixedFunctionInvocation node,
  ) {
    _runSubscriptions(node, _registry._forImportPrefixedFunctionInvocation);
    var importPrefixedFunctionInvocationEntries =
        _registry._forImportPrefixedFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < importPrefixedFunctionInvocationEntries.length; i++) {
      var entry = importPrefixedFunctionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleImportPrefixedFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedFunctionInvocationEntries =
        _registry._forNamedFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedFunctionInvocationEntries.length; i++) {
      var entry = namedFunctionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionInvocationEntries = _registry._forFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionInvocationEntries.length; i++) {
      var entry = functionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitImportPrefixedNameExpression(ImportPrefixedNameExpression node) {
    _runSubscriptions(node, _registry._forImportPrefixedNameExpression);
    var importPrefixedNameExpressionEntries =
        _registry._forImportPrefixedNameExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < importPrefixedNameExpressionEntries.length; i++) {
      var entry = importPrefixedNameExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleImportPrefixedNameExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var nameExpressionEntries = _registry._forNameExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nameExpressionEntries.length; i++) {
      var entry = nameExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNameExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitImportPrefixReference(ImportPrefixReference node) {
    _runSubscriptions(node, _registry._forImportPrefixReference);
    var importPrefixReferenceEntries =
        _registry._forImportPrefixReferenceHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < importPrefixReferenceEntries.length; i++) {
      var entry = importPrefixReferenceEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleImportPrefixReference(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitInBodyConstructorDeclaration(InBodyConstructorDeclaration node) {
    _runSubscriptions(node, _registry._forInBodyConstructorDeclaration);
    var inBodyConstructorDeclarationEntries =
        _registry._forInBodyConstructorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < inBodyConstructorDeclarationEntries.length; i++) {
      var entry = inBodyConstructorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleInBodyConstructorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var constructorDeclaration2Entries =
        _registry._forConstructorDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorDeclaration2Entries.length; i++) {
      var entry = constructorDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitIncrementOrDecrementExpression(
    IncrementOrDecrementExpression node,
  ) {
    _runSubscriptions(node, _registry._forIncrementOrDecrementExpression);
    var incrementOrDecrementExpressionEntries =
        _registry._forIncrementOrDecrementExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < incrementOrDecrementExpressionEntries.length; i++) {
      var entry = incrementOrDecrementExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIncrementOrDecrementExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitIntegerLiteral(IntegerLiteral node) {
    _runSubscriptions(node, _registry._forIntegerLiteral);
    var integerLiteralEntries = _registry._forIntegerLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < integerLiteralEntries.length; i++) {
      var entry = integerLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIntegerLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitInterpolationExpression(InterpolationExpression node) {
    _runSubscriptions(node, _registry._forInterpolationExpression);
    var interpolationExpressionEntries =
        _registry._forInterpolationExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < interpolationExpressionEntries.length; i++) {
      var entry = interpolationExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleInterpolationExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitInterpolationString(InterpolationString node) {
    _runSubscriptions(node, _registry._forInterpolationString);
    var interpolationStringEntries = _registry._forInterpolationStringHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < interpolationStringEntries.length; i++) {
      var entry = interpolationStringEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleInterpolationString(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitInvalidExpressionAssignmentTarget(
    InvalidExpressionAssignmentTarget node,
  ) {
    _runSubscriptions(node, _registry._forInvalidExpressionAssignmentTarget);
    var invalidExpressionAssignmentTargetEntries =
        _registry._forInvalidExpressionAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < invalidExpressionAssignmentTargetEntries.length; i++) {
      var entry = invalidExpressionAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleInvalidExpressionAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitInvalidExtensionOverrideAssignmentTarget(
    InvalidExtensionOverrideAssignmentTarget node,
  ) {
    _runSubscriptions(
      node,
      _registry._forInvalidExtensionOverrideAssignmentTarget,
    );
    var invalidExtensionOverrideAssignmentTargetEntries =
        _registry._forInvalidExtensionOverrideAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < invalidExtensionOverrideAssignmentTargetEntries.length;
      i++
    ) {
      var entry = invalidExtensionOverrideAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleInvalidExtensionOverrideAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitInvalidExtensionOverrideExpression(
    InvalidExtensionOverrideExpression node,
  ) {
    _runSubscriptions(node, _registry._forInvalidExtensionOverrideExpression);
    var invalidExtensionOverrideExpressionEntries =
        _registry._forInvalidExtensionOverrideExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < invalidExtensionOverrideExpressionEntries.length; i++) {
      var entry = invalidExtensionOverrideExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleInvalidExtensionOverrideExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitInvalidSuperAssignmentTarget(InvalidSuperAssignmentTarget node) {
    _runSubscriptions(node, _registry._forInvalidSuperAssignmentTarget);
    var invalidSuperAssignmentTargetEntries =
        _registry._forInvalidSuperAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < invalidSuperAssignmentTargetEntries.length; i++) {
      var entry = invalidSuperAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleInvalidSuperAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitInvalidSuperExpression(InvalidSuperExpression node) {
    _runSubscriptions(node, _registry._forInvalidSuperExpression);
    var invalidSuperExpressionEntries =
        _registry._forInvalidSuperExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < invalidSuperExpressionEntries.length; i++) {
      var entry = invalidSuperExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleInvalidSuperExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitIsExpression(IsExpression node) {
    _runSubscriptions(node, _registry._forIsExpression);
    var isExpressionEntries = _registry._forIsExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < isExpressionEntries.length; i++) {
      var entry = isExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIsExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitLabel(Label node) {
    _runSubscriptions(node, _registry._forLabel);
    var labelEntries = _registry._forLabelHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < labelEntries.length; i++) {
      var entry = labelEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLabel(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitLabeledStatement(LabeledStatement node) {
    _runSubscriptions(node, _registry._forLabeledStatement);
    var labeledStatementEntries = _registry._forLabeledStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < labeledStatementEntries.length; i++) {
      var entry = labeledStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLabeledStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitLabelReference(LabelReference node) {
    _runSubscriptions(node, _registry._forLabelReference);
    var labelReferenceEntries = _registry._forLabelReferenceHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < labelReferenceEntries.length; i++) {
      var entry = labelReferenceEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLabelReference(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitLibraryDirective(LibraryDirective node) {
    _runSubscriptions(node, _registry._forLibraryDirective);
    var libraryDirectiveEntries = _registry._forLibraryDirectiveHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < libraryDirectiveEntries.length; i++) {
      var entry = libraryDirectiveEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLibraryDirective(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitListLiteral(ListLiteral node) {
    _runSubscriptions(node, _registry._forListLiteral);
    var listLiteralEntries = _registry._forListLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < listLiteralEntries.length; i++) {
      var entry = listLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleListLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var typedLiteralEntries = _registry._forTypedLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < typedLiteralEntries.length; i++) {
      var entry = typedLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTypedLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitListPattern(ListPattern node) {
    _runSubscriptions(node, _registry._forListPattern);
    var listPatternEntries = _registry._forListPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < listPatternEntries.length; i++) {
      var entry = listPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleListPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitLocalFunctionDeclaration(LocalFunctionDeclaration node) {
    _runSubscriptions(node, _registry._forLocalFunctionDeclaration);
    var localFunctionDeclarationEntries =
        _registry._forLocalFunctionDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < localFunctionDeclarationEntries.length; i++) {
      var entry = localFunctionDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLocalFunctionDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionOrPropertyAccessorDeclarationEntries =
        _registry._forFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < functionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = functionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitLocalVariable(LocalVariable node) {
    _runSubscriptions(node, _registry._forLocalVariable);
    var localVariableEntries = _registry._forLocalVariableHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < localVariableEntries.length; i++) {
      var entry = localVariableEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLocalVariable(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var declaredVariableEntries = _registry._forDeclaredVariableHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < declaredVariableEntries.length; i++) {
      var entry = declaredVariableEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDeclaredVariable(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitLocalVariablesDeclaration(LocalVariablesDeclaration node) {
    _runSubscriptions(node, _registry._forLocalVariablesDeclaration);
    var localVariablesDeclarationEntries =
        _registry._forLocalVariablesDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < localVariablesDeclarationEntries.length; i++) {
      var entry = localVariablesDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLocalVariablesDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var variablesDeclarationEntries = _registry._forVariablesDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < variablesDeclarationEntries.length; i++) {
      var entry = variablesDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleVariablesDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitLocalVariablesDeclarationStatement(
    LocalVariablesDeclarationStatement node,
  ) {
    _runSubscriptions(node, _registry._forLocalVariablesDeclarationStatement);
    var localVariablesDeclarationStatementEntries =
        _registry._forLocalVariablesDeclarationStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < localVariablesDeclarationStatementEntries.length; i++) {
      var entry = localVariablesDeclarationStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLocalVariablesDeclarationStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitLogicalAnd(LogicalAnd node) {
    _runSubscriptions(node, _registry._forLogicalAnd);
    var logicalAndEntries = _registry._forLogicalAndHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < logicalAndEntries.length; i++) {
      var entry = logicalAndEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLogicalAnd(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitLogicalAndPattern(LogicalAndPattern node) {
    _runSubscriptions(node, _registry._forLogicalAndPattern);
    var logicalAndPatternEntries = _registry._forLogicalAndPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < logicalAndPatternEntries.length; i++) {
      var entry = logicalAndPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLogicalAndPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitLogicalNot(LogicalNot node) {
    _runSubscriptions(node, _registry._forLogicalNot);
    var logicalNotEntries = _registry._forLogicalNotHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < logicalNotEntries.length; i++) {
      var entry = logicalNotEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLogicalNot(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitLogicalOr(LogicalOr node) {
    _runSubscriptions(node, _registry._forLogicalOr);
    var logicalOrEntries = _registry._forLogicalOrHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < logicalOrEntries.length; i++) {
      var entry = logicalOrEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLogicalOr(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitLogicalOrPattern(LogicalOrPattern node) {
    _runSubscriptions(node, _registry._forLogicalOrPattern);
    var logicalOrPatternEntries = _registry._forLogicalOrPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < logicalOrPatternEntries.length; i++) {
      var entry = logicalOrPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleLogicalOrPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitMapLiteralEntry(MapLiteralEntry node) {
    _runSubscriptions(node, _registry._forMapLiteralEntry);
    var mapLiteralEntryEntries = _registry._forMapLiteralEntryHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < mapLiteralEntryEntries.length; i++) {
      var entry = mapLiteralEntryEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMapLiteralEntry(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitMapPattern(MapPattern node) {
    _runSubscriptions(node, _registry._forMapPattern);
    var mapPatternEntries = _registry._forMapPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < mapPatternEntries.length; i++) {
      var entry = mapPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMapPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitMapPatternEntry(MapPatternEntry node) {
    _runSubscriptions(node, _registry._forMapPatternEntry);
    var mapPatternEntryEntries = _registry._forMapPatternEntryHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < mapPatternEntryEntries.length; i++) {
      var entry = mapPatternEntryEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMapPatternEntry(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitMethodDeclaration2(MethodDeclaration2 node) {
    _runSubscriptions(node, _registry._forMethodDeclaration2);
    var methodDeclaration2Entries = _registry._forMethodDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < methodDeclaration2Entries.length; i++) {
      var entry = methodDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMethodDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var memberFunctionOrPropertyAccessorDeclarationEntries =
        _registry._forMemberFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < memberFunctionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = memberFunctionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMemberFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionOrPropertyAccessorDeclarationEntries =
        _registry._forFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < functionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = functionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitMixinDeclaration2(MixinDeclaration2 node) {
    _runSubscriptions(node, _registry._forMixinDeclaration2);
    var mixinDeclaration2Entries = _registry._forMixinDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < mixinDeclaration2Entries.length; i++) {
      var entry = mixinDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMixinDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitMixinOnClause(MixinOnClause node) {
    _runSubscriptions(node, _registry._forMixinOnClause);
    var mixinOnClauseEntries = _registry._forMixinOnClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < mixinOnClauseEntries.length; i++) {
      var entry = mixinOnClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMixinOnClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    _runSubscriptions(node, _registry._forNamedArgument);
    var namedArgumentEntries = _registry._forNamedArgumentHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedArgumentEntries.length; i++) {
      var entry = namedArgumentEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedArgument(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNamedType(NamedType node) {
    _runSubscriptions(node, _registry._forNamedType);
    var namedTypeEntries = _registry._forNamedTypeHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedTypeEntries.length; i++) {
      var entry = namedTypeEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedType(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNameWithTypeParameters(NameWithTypeParameters node) {
    _runSubscriptions(node, _registry._forNameWithTypeParameters);
    var nameWithTypeParametersEntries =
        _registry._forNameWithTypeParametersHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nameWithTypeParametersEntries.length; i++) {
      var entry = nameWithTypeParametersEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNameWithTypeParameters(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNativeClause(NativeClause node) {
    _runSubscriptions(node, _registry._forNativeClause);
    var nativeClauseEntries = _registry._forNativeClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nativeClauseEntries.length; i++) {
      var entry = nativeClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNativeClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNativeFunctionBody(NativeFunctionBody node) {
    _runSubscriptions(node, _registry._forNativeFunctionBody);
    var nativeFunctionBodyEntries = _registry._forNativeFunctionBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nativeFunctionBodyEntries.length; i++) {
      var entry = nativeFunctionBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNativeFunctionBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitNullAssertionExpression(NullAssertionExpression node) {
    _runSubscriptions(node, _registry._forNullAssertionExpression);
    var nullAssertionExpressionEntries =
        _registry._forNullAssertionExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nullAssertionExpressionEntries.length; i++) {
      var entry = nullAssertionExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNullAssertionExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNullAssertPattern(NullAssertPattern node) {
    _runSubscriptions(node, _registry._forNullAssertPattern);
    var nullAssertPatternEntries = _registry._forNullAssertPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nullAssertPatternEntries.length; i++) {
      var entry = nullAssertPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNullAssertPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNullAwareElement(NullAwareElement node) {
    _runSubscriptions(node, _registry._forNullAwareElement);
    var nullAwareElementEntries = _registry._forNullAwareElementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nullAwareElementEntries.length; i++) {
      var entry = nullAwareElementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNullAwareElement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNullCheckPattern(NullCheckPattern node) {
    _runSubscriptions(node, _registry._forNullCheckPattern);
    var nullCheckPatternEntries = _registry._forNullCheckPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nullCheckPatternEntries.length; i++) {
      var entry = nullCheckPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNullCheckPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitNullLiteral(NullLiteral node) {
    _runSubscriptions(node, _registry._forNullLiteral);
    var nullLiteralEntries = _registry._forNullLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nullLiteralEntries.length; i++) {
      var entry = nullLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNullLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitObjectPattern(ObjectPattern node) {
    _runSubscriptions(node, _registry._forObjectPattern);
    var objectPatternEntries = _registry._forObjectPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < objectPatternEntries.length; i++) {
      var entry = objectPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleObjectPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitOperatorDeclaration(OperatorDeclaration node) {
    _runSubscriptions(node, _registry._forOperatorDeclaration);
    var operatorDeclarationEntries = _registry._forOperatorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < operatorDeclarationEntries.length; i++) {
      var entry = operatorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleOperatorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var memberFunctionOrPropertyAccessorDeclarationEntries =
        _registry._forMemberFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < memberFunctionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = memberFunctionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMemberFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionOrPropertyAccessorDeclarationEntries =
        _registry._forFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < functionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = functionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitParenthesizedExpression(ParenthesizedExpression node) {
    _runSubscriptions(node, _registry._forParenthesizedExpression);
    var parenthesizedExpressionEntries =
        _registry._forParenthesizedExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parenthesizedExpressionEntries.length; i++) {
      var entry = parenthesizedExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParenthesizedExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitParenthesizedPattern(ParenthesizedPattern node) {
    _runSubscriptions(node, _registry._forParenthesizedPattern);
    var parenthesizedPatternEntries = _registry._forParenthesizedPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parenthesizedPatternEntries.length; i++) {
      var entry = parenthesizedPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParenthesizedPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitParsedCascadeName(ParsedCascadeName node) {
    _runSubscriptions(node, _registry._forParsedCascadeName);
    var parsedCascadeNameEntries = _registry._forParsedCascadeNameHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parsedCascadeNameEntries.length; i++) {
      var entry = parsedCascadeNameEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParsedCascadeName(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitParsedDotShorthandExpression(ParsedDotShorthandExpression node) {
    _runSubscriptions(node, _registry._forParsedDotShorthandExpression);
    var parsedDotShorthandExpressionEntries =
        _registry._forParsedDotShorthandExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parsedDotShorthandExpressionEntries.length; i++) {
      var entry = parsedDotShorthandExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParsedDotShorthandExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitParsedDotShorthandName(ParsedDotShorthandName node) {
    _runSubscriptions(node, _registry._forParsedDotShorthandName);
    var parsedDotShorthandNameEntries =
        _registry._forParsedDotShorthandNameHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parsedDotShorthandNameEntries.length; i++) {
      var entry = parsedDotShorthandNameEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParsedDotShorthandName(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitParsedNameAccess(ParsedNameAccess node) {
    _runSubscriptions(node, _registry._forParsedNameAccess);
    var parsedNameAccessEntries = _registry._forParsedNameAccessHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parsedNameAccessEntries.length; i++) {
      var entry = parsedNameAccessEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParsedNameAccess(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitParsedNameAccessAssignmentTarget(
    ParsedNameAccessAssignmentTarget node,
  ) {
    _runSubscriptions(node, _registry._forParsedNameAccessAssignmentTarget);
    var parsedNameAccessAssignmentTargetEntries =
        _registry._forParsedNameAccessAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parsedNameAccessAssignmentTargetEntries.length; i++) {
      var entry = parsedNameAccessAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParsedNameAccessAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitParsedTypeArguments(ParsedTypeArguments node) {
    _runSubscriptions(node, _registry._forParsedTypeArguments);
    var parsedTypeArgumentsEntries = _registry._forParsedTypeArgumentsHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parsedTypeArgumentsEntries.length; i++) {
      var entry = parsedTypeArgumentsEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParsedTypeArguments(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitParsedUnqualifiedName(ParsedUnqualifiedName node) {
    _runSubscriptions(node, _registry._forParsedUnqualifiedName);
    var parsedUnqualifiedNameEntries =
        _registry._forParsedUnqualifiedNameHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parsedUnqualifiedNameEntries.length; i++) {
      var entry = parsedUnqualifiedNameEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParsedUnqualifiedName(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitParsedValueArguments(ParsedValueArguments node) {
    _runSubscriptions(node, _registry._forParsedValueArguments);
    var parsedValueArgumentsEntries = _registry._forParsedValueArgumentsHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < parsedValueArgumentsEntries.length; i++) {
      var entry = parsedValueArgumentsEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleParsedValueArguments(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPartDirective(PartDirective node) {
    _runSubscriptions(node, _registry._forPartDirective);
    var partDirectiveEntries = _registry._forPartDirectiveHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < partDirectiveEntries.length; i++) {
      var entry = partDirectiveEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePartDirective(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPartOfDirective(PartOfDirective node) {
    _runSubscriptions(node, _registry._forPartOfDirective);
    var partOfDirectiveEntries = _registry._forPartOfDirectiveHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < partOfDirectiveEntries.length; i++) {
      var entry = partOfDirectiveEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePartOfDirective(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPatternAssignment(PatternAssignment node) {
    _runSubscriptions(node, _registry._forPatternAssignment);
    var patternAssignmentEntries = _registry._forPatternAssignmentHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < patternAssignmentEntries.length; i++) {
      var entry = patternAssignmentEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePatternAssignment(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPatternField(PatternField node) {
    _runSubscriptions(node, _registry._forPatternField);
    var patternFieldEntries = _registry._forPatternFieldHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < patternFieldEntries.length; i++) {
      var entry = patternFieldEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePatternField(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPatternFieldName(PatternFieldName node) {
    _runSubscriptions(node, _registry._forPatternFieldName);
    var patternFieldNameEntries = _registry._forPatternFieldNameHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < patternFieldNameEntries.length; i++) {
      var entry = patternFieldNameEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePatternFieldName(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPatternVariableDeclaration(PatternVariableDeclaration node) {
    _runSubscriptions(node, _registry._forPatternVariableDeclaration);
    var patternVariableDeclarationEntries =
        _registry._forPatternVariableDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < patternVariableDeclarationEntries.length; i++) {
      var entry = patternVariableDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePatternVariableDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPatternVariableDeclarationStatement(
    PatternVariableDeclarationStatement node,
  ) {
    _runSubscriptions(node, _registry._forPatternVariableDeclarationStatement);
    var patternVariableDeclarationStatementEntries =
        _registry._forPatternVariableDeclarationStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < patternVariableDeclarationStatementEntries.length;
      i++
    ) {
      var entry = patternVariableDeclarationStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePatternVariableDeclarationStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitPrimaryConstructorBody2(PrimaryConstructorBody2 node) {
    _runSubscriptions(node, _registry._forPrimaryConstructorBody2);
    var primaryConstructorBody2Entries =
        _registry._forPrimaryConstructorBody2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < primaryConstructorBody2Entries.length; i++) {
      var entry = primaryConstructorBody2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePrimaryConstructorBody2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPrimaryConstructorDeclaration(PrimaryConstructorDeclaration node) {
    _runSubscriptions(node, _registry._forPrimaryConstructorDeclaration);
    var primaryConstructorDeclarationEntries =
        _registry._forPrimaryConstructorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < primaryConstructorDeclarationEntries.length; i++) {
      var entry = primaryConstructorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePrimaryConstructorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var constructorDeclaration2Entries =
        _registry._forConstructorDeclaration2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorDeclaration2Entries.length; i++) {
      var entry = constructorDeclaration2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorDeclaration2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitPrimaryConstructorName(PrimaryConstructorName node) {
    _runSubscriptions(node, _registry._forPrimaryConstructorName);
    var primaryConstructorNameEntries =
        _registry._forPrimaryConstructorNameHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < primaryConstructorNameEntries.length; i++) {
      var entry = primaryConstructorNameEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePrimaryConstructorName(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitReceiverIndexAssignmentTarget(ReceiverIndexAssignmentTarget node) {
    _runSubscriptions(node, _registry._forReceiverIndexAssignmentTarget);
    var receiverIndexAssignmentTargetEntries =
        _registry._forReceiverIndexAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < receiverIndexAssignmentTargetEntries.length; i++) {
      var entry = receiverIndexAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleReceiverIndexAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var indexAssignmentTargetEntries =
        _registry._forIndexAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < indexAssignmentTargetEntries.length; i++) {
      var entry = indexAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIndexAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitReceiverIndexExpression(ReceiverIndexExpression node) {
    _runSubscriptions(node, _registry._forReceiverIndexExpression);
    var receiverIndexExpressionEntries =
        _registry._forReceiverIndexExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < receiverIndexExpressionEntries.length; i++) {
      var entry = receiverIndexExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleReceiverIndexExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var indexExpression2Entries = _registry._forIndexExpression2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < indexExpression2Entries.length; i++) {
      var entry = indexExpression2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleIndexExpression2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitReceiverMethodInvocation(ReceiverMethodInvocation node) {
    _runSubscriptions(node, _registry._forReceiverMethodInvocation);
    var receiverMethodInvocationEntries =
        _registry._forReceiverMethodInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < receiverMethodInvocationEntries.length; i++) {
      var entry = receiverMethodInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleReceiverMethodInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedFunctionInvocationEntries =
        _registry._forNamedFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedFunctionInvocationEntries.length; i++) {
      var entry = namedFunctionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionInvocationEntries = _registry._forFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionInvocationEntries.length; i++) {
      var entry = functionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitReceiverPropertyAssignmentTarget(
    ReceiverPropertyAssignmentTarget node,
  ) {
    _runSubscriptions(node, _registry._forReceiverPropertyAssignmentTarget);
    var receiverPropertyAssignmentTargetEntries =
        _registry._forReceiverPropertyAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < receiverPropertyAssignmentTargetEntries.length; i++) {
      var entry = receiverPropertyAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleReceiverPropertyAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var propertyAssignmentTargetEntries =
        _registry._forPropertyAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < propertyAssignmentTargetEntries.length; i++) {
      var entry = propertyAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePropertyAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedAssignmentTargetEntries =
        _registry._forNamedAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedAssignmentTargetEntries.length; i++) {
      var entry = namedAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitReceiverPropertyExtraction(ReceiverPropertyExtraction node) {
    _runSubscriptions(node, _registry._forReceiverPropertyExtraction);
    var receiverPropertyExtractionEntries =
        _registry._forReceiverPropertyExtractionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < receiverPropertyExtractionEntries.length; i++) {
      var entry = receiverPropertyExtractionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleReceiverPropertyExtraction(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var propertyExtractionEntries = _registry._forPropertyExtractionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < propertyExtractionEntries.length; i++) {
      var entry = propertyExtractionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handlePropertyExtraction(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var nameExpressionEntries = _registry._forNameExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nameExpressionEntries.length; i++) {
      var entry = nameExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNameExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRecordLiteral(RecordLiteral node) {
    _runSubscriptions(node, _registry._forRecordLiteral);
    var recordLiteralEntries = _registry._forRecordLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < recordLiteralEntries.length; i++) {
      var entry = recordLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRecordLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRecordLiteralNamedField(RecordLiteralNamedField node) {
    _runSubscriptions(node, _registry._forRecordLiteralNamedField);
    var recordLiteralNamedFieldEntries =
        _registry._forRecordLiteralNamedFieldHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < recordLiteralNamedFieldEntries.length; i++) {
      var entry = recordLiteralNamedFieldEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRecordLiteralNamedField(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRecordPattern(RecordPattern node) {
    _runSubscriptions(node, _registry._forRecordPattern);
    var recordPatternEntries = _registry._forRecordPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < recordPatternEntries.length; i++) {
      var entry = recordPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRecordPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRecordTypeAnnotation(RecordTypeAnnotation node) {
    _runSubscriptions(node, _registry._forRecordTypeAnnotation);
    var recordTypeAnnotationEntries = _registry._forRecordTypeAnnotationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < recordTypeAnnotationEntries.length; i++) {
      var entry = recordTypeAnnotationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRecordTypeAnnotation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRecordTypeAnnotationNamedField(
    RecordTypeAnnotationNamedField node,
  ) {
    _runSubscriptions(node, _registry._forRecordTypeAnnotationNamedField);
    var recordTypeAnnotationNamedFieldEntries =
        _registry._forRecordTypeAnnotationNamedFieldHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < recordTypeAnnotationNamedFieldEntries.length; i++) {
      var entry = recordTypeAnnotationNamedFieldEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRecordTypeAnnotationNamedField(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRecordTypeAnnotationNamedFields(
    RecordTypeAnnotationNamedFields node,
  ) {
    _runSubscriptions(node, _registry._forRecordTypeAnnotationNamedFields);
    var recordTypeAnnotationNamedFieldsEntries =
        _registry._forRecordTypeAnnotationNamedFieldsHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < recordTypeAnnotationNamedFieldsEntries.length; i++) {
      var entry = recordTypeAnnotationNamedFieldsEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRecordTypeAnnotationNamedFields(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRecordTypeAnnotationPositionalField(
    RecordTypeAnnotationPositionalField node,
  ) {
    _runSubscriptions(node, _registry._forRecordTypeAnnotationPositionalField);
    var recordTypeAnnotationPositionalFieldEntries =
        _registry._forRecordTypeAnnotationPositionalFieldHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < recordTypeAnnotationPositionalFieldEntries.length;
      i++
    ) {
      var entry = recordTypeAnnotationPositionalFieldEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRecordTypeAnnotationPositionalField(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRedirectingConstructorInvocation(
    RedirectingConstructorInvocation node,
  ) {
    _runSubscriptions(node, _registry._forRedirectingConstructorInvocation);
    var redirectingConstructorInvocationEntries =
        _registry._forRedirectingConstructorInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < redirectingConstructorInvocationEntries.length; i++) {
      var entry = redirectingConstructorInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRedirectingConstructorInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    _runSubscriptions(node, _registry._forRegularFormalParameter);
    var regularFormalParameterEntries =
        _registry._forRegularFormalParameterHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < regularFormalParameterEntries.length; i++) {
      var entry = regularFormalParameterEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRegularFormalParameter(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var formalParameterEntries = _registry._forFormalParameterHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < formalParameterEntries.length; i++) {
      var entry = formalParameterEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFormalParameter(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRelationalPattern(RelationalPattern node) {
    _runSubscriptions(node, _registry._forRelationalPattern);
    var relationalPatternEntries = _registry._forRelationalPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < relationalPatternEntries.length; i++) {
      var entry = relationalPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRelationalPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRestPatternElement(RestPatternElement node) {
    _runSubscriptions(node, _registry._forRestPatternElement);
    var restPatternElementEntries = _registry._forRestPatternElementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < restPatternElementEntries.length; i++) {
      var entry = restPatternElementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRestPatternElement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitRethrowExpression(RethrowExpression node) {
    _runSubscriptions(node, _registry._forRethrowExpression);
    var rethrowExpressionEntries = _registry._forRethrowExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < rethrowExpressionEntries.length; i++) {
      var entry = rethrowExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleRethrowExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    _runSubscriptions(node, _registry._forReturnStatement);
    var returnStatementEntries = _registry._forReturnStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < returnStatementEntries.length; i++) {
      var entry = returnStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleReturnStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitScriptTag(ScriptTag node) {
    _runSubscriptions(node, _registry._forScriptTag);
    var scriptTagEntries = _registry._forScriptTagHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < scriptTagEntries.length; i++) {
      var entry = scriptTagEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleScriptTag(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitSemicolonEnumDeclarationBody(SemicolonEnumDeclarationBody node) {
    _runSubscriptions(node, _registry._forSemicolonEnumDeclarationBody);
    var semicolonEnumDeclarationBodyEntries =
        _registry._forSemicolonEnumDeclarationBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < semicolonEnumDeclarationBodyEntries.length; i++) {
      var entry = semicolonEnumDeclarationBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSemicolonEnumDeclarationBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitSemicolonInstanceDeclarationBody(
    SemicolonInstanceDeclarationBody node,
  ) {
    _runSubscriptions(node, _registry._forSemicolonInstanceDeclarationBody);
    var semicolonInstanceDeclarationBodyEntries =
        _registry._forSemicolonInstanceDeclarationBodyHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < semicolonInstanceDeclarationBodyEntries.length; i++) {
      var entry = semicolonInstanceDeclarationBodyEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSemicolonInstanceDeclarationBody(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    _runSubscriptions(node, _registry._forSetOrMapLiteral);
    var setOrMapLiteralEntries = _registry._forSetOrMapLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < setOrMapLiteralEntries.length; i++) {
      var entry = setOrMapLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSetOrMapLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var typedLiteralEntries = _registry._forTypedLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < typedLiteralEntries.length; i++) {
      var entry = typedLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTypedLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitSetterDeclaration(SetterDeclaration node) {
    _runSubscriptions(node, _registry._forSetterDeclaration);
    var setterDeclarationEntries = _registry._forSetterDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < setterDeclarationEntries.length; i++) {
      var entry = setterDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSetterDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var memberFunctionOrPropertyAccessorDeclarationEntries =
        _registry._forMemberFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < memberFunctionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = memberFunctionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleMemberFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionOrPropertyAccessorDeclarationEntries =
        _registry._forFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < functionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = functionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitShowCombinator(ShowCombinator node) {
    _runSubscriptions(node, _registry._forShowCombinator);
    var showCombinatorEntries = _registry._forShowCombinatorHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < showCombinatorEntries.length; i++) {
      var entry = showCombinatorEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleShowCombinator(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var combinatorEntries = _registry._forCombinatorHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < combinatorEntries.length; i++) {
      var entry = combinatorEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleCombinator(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    _runSubscriptions(node, _registry._forSimpleStringLiteral);
    var simpleStringLiteralEntries = _registry._forSimpleStringLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < simpleStringLiteralEntries.length; i++) {
      var entry = simpleStringLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSimpleStringLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var singleStringLiteralEntries = _registry._forSingleStringLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < singleStringLiteralEntries.length; i++) {
      var entry = singleStringLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSingleStringLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSpreadElement(SpreadElement node) {
    _runSubscriptions(node, _registry._forSpreadElement);
    var spreadElementEntries = _registry._forSpreadElementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < spreadElementEntries.length; i++) {
      var entry = spreadElementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSpreadElement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitStaticQualifier(StaticQualifier node) {
    _runSubscriptions(node, _registry._forStaticQualifier);
    var staticQualifierEntries = _registry._forStaticQualifierHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < staticQualifierEntries.length; i++) {
      var entry = staticQualifierEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleStaticQualifier(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitStringInterpolation(StringInterpolation node) {
    _runSubscriptions(node, _registry._forStringInterpolation);
    var stringInterpolationEntries = _registry._forStringInterpolationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < stringInterpolationEntries.length; i++) {
      var entry = stringInterpolationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleStringInterpolation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var singleStringLiteralEntries = _registry._forSingleStringLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < singleStringLiteralEntries.length; i++) {
      var entry = singleStringLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSingleStringLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSuperConstructorInvocation(SuperConstructorInvocation node) {
    _runSubscriptions(node, _registry._forSuperConstructorInvocation);
    var superConstructorInvocationEntries =
        _registry._forSuperConstructorInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < superConstructorInvocationEntries.length; i++) {
      var entry = superConstructorInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSuperConstructorInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSuperFormalParameter(SuperFormalParameter node) {
    _runSubscriptions(node, _registry._forSuperFormalParameter);
    var superFormalParameterEntries = _registry._forSuperFormalParameterHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < superFormalParameterEntries.length; i++) {
      var entry = superFormalParameterEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSuperFormalParameter(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var formalParameterEntries = _registry._forFormalParameterHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < formalParameterEntries.length; i++) {
      var entry = formalParameterEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFormalParameter(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitSuperReference(SuperReference node) {
    _runSubscriptions(node, _registry._forSuperReference);
    var superReferenceEntries = _registry._forSuperReferenceHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < superReferenceEntries.length; i++) {
      var entry = superReferenceEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSuperReference(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSwitchCase(SwitchCase node) {
    _runSubscriptions(node, _registry._forSwitchCase);
    var switchCaseEntries = _registry._forSwitchCaseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < switchCaseEntries.length; i++) {
      var entry = switchCaseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSwitchCase(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSwitchDefault(SwitchDefault node) {
    _runSubscriptions(node, _registry._forSwitchDefault);
    var switchDefaultEntries = _registry._forSwitchDefaultHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < switchDefaultEntries.length; i++) {
      var entry = switchDefaultEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSwitchDefault(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSwitchExpression(SwitchExpression node) {
    _runSubscriptions(node, _registry._forSwitchExpression);
    var switchExpressionEntries = _registry._forSwitchExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < switchExpressionEntries.length; i++) {
      var entry = switchExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSwitchExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSwitchExpressionCase(SwitchExpressionCase node) {
    _runSubscriptions(node, _registry._forSwitchExpressionCase);
    var switchExpressionCaseEntries = _registry._forSwitchExpressionCaseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < switchExpressionCaseEntries.length; i++) {
      var entry = switchExpressionCaseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSwitchExpressionCase(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSwitchPatternCase(SwitchPatternCase node) {
    _runSubscriptions(node, _registry._forSwitchPatternCase);
    var switchPatternCaseEntries = _registry._forSwitchPatternCaseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < switchPatternCaseEntries.length; i++) {
      var entry = switchPatternCaseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSwitchPatternCase(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    _runSubscriptions(node, _registry._forSwitchStatement);
    var switchStatementEntries = _registry._forSwitchStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < switchStatementEntries.length; i++) {
      var entry = switchStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSwitchStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitSymbolLiteral(SymbolLiteral node) {
    _runSubscriptions(node, _registry._forSymbolLiteral);
    var symbolLiteralEntries = _registry._forSymbolLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < symbolLiteralEntries.length; i++) {
      var entry = symbolLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleSymbolLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitThisExpression(ThisExpression node) {
    _runSubscriptions(node, _registry._forThisExpression);
    var thisExpressionEntries = _registry._forThisExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < thisExpressionEntries.length; i++) {
      var entry = thisExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleThisExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitThrowExpression(ThrowExpression node) {
    _runSubscriptions(node, _registry._forThrowExpression);
    var throwExpressionEntries = _registry._forThrowExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < throwExpressionEntries.length; i++) {
      var entry = throwExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleThrowExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitTopLevelFunctionDeclaration(TopLevelFunctionDeclaration node) {
    _runSubscriptions(node, _registry._forTopLevelFunctionDeclaration);
    var topLevelFunctionDeclarationEntries =
        _registry._forTopLevelFunctionDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < topLevelFunctionDeclarationEntries.length; i++) {
      var entry = topLevelFunctionDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTopLevelFunctionDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var topLevelFunctionOrPropertyAccessorDeclarationEntries =
        _registry._forTopLevelFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < topLevelFunctionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = topLevelFunctionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTopLevelFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionOrPropertyAccessorDeclarationEntries =
        _registry._forFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < functionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = functionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitTopLevelGetterDeclaration(TopLevelGetterDeclaration node) {
    _runSubscriptions(node, _registry._forTopLevelGetterDeclaration);
    var topLevelGetterDeclarationEntries =
        _registry._forTopLevelGetterDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < topLevelGetterDeclarationEntries.length; i++) {
      var entry = topLevelGetterDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTopLevelGetterDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var topLevelFunctionOrPropertyAccessorDeclarationEntries =
        _registry._forTopLevelFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < topLevelFunctionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = topLevelFunctionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTopLevelFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionOrPropertyAccessorDeclarationEntries =
        _registry._forFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < functionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = functionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitTopLevelSetterDeclaration(TopLevelSetterDeclaration node) {
    _runSubscriptions(node, _registry._forTopLevelSetterDeclaration);
    var topLevelSetterDeclarationEntries =
        _registry._forTopLevelSetterDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < topLevelSetterDeclarationEntries.length; i++) {
      var entry = topLevelSetterDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTopLevelSetterDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var topLevelFunctionOrPropertyAccessorDeclarationEntries =
        _registry._forTopLevelFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < topLevelFunctionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = topLevelFunctionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTopLevelFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionOrPropertyAccessorDeclarationEntries =
        _registry._forFunctionOrPropertyAccessorDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (
      var i = 0;
      i < functionOrPropertyAccessorDeclarationEntries.length;
      i++
    ) {
      var entry = functionOrPropertyAccessorDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionOrPropertyAccessorDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitTopLevelVariable2(TopLevelVariable2 node) {
    _runSubscriptions(node, _registry._forTopLevelVariable2);
    var topLevelVariable2Entries = _registry._forTopLevelVariable2Handler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < topLevelVariable2Entries.length; i++) {
      var entry = topLevelVariable2Entries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTopLevelVariable2(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var declaredVariableEntries = _registry._forDeclaredVariableHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < declaredVariableEntries.length; i++) {
      var entry = declaredVariableEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleDeclaredVariable(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitTopLevelVariablesDeclaration(TopLevelVariablesDeclaration node) {
    _runSubscriptions(node, _registry._forTopLevelVariablesDeclaration);
    var topLevelVariablesDeclarationEntries =
        _registry._forTopLevelVariablesDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < topLevelVariablesDeclarationEntries.length; i++) {
      var entry = topLevelVariablesDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTopLevelVariablesDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var nonLocalVariablesDeclarationEntries =
        _registry._forNonLocalVariablesDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nonLocalVariablesDeclarationEntries.length; i++) {
      var entry = nonLocalVariablesDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNonLocalVariablesDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var variablesDeclarationEntries = _registry._forVariablesDeclarationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < variablesDeclarationEntries.length; i++) {
      var entry = variablesDeclarationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleVariablesDeclaration(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitTryStatement(TryStatement node) {
    _runSubscriptions(node, _registry._forTryStatement);
    var tryStatementEntries = _registry._forTryStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < tryStatementEntries.length; i++) {
      var entry = tryStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTryStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitTypeArgumentList(TypeArgumentList node) {
    _runSubscriptions(node, _registry._forTypeArgumentList);
    var typeArgumentListEntries = _registry._forTypeArgumentListHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < typeArgumentListEntries.length; i++) {
      var entry = typeArgumentListEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTypeArgumentList(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitTypeLiteral(TypeLiteral node) {
    _runSubscriptions(node, _registry._forTypeLiteral);
    var typeLiteralEntries = _registry._forTypeLiteralHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < typeLiteralEntries.length; i++) {
      var entry = typeLiteralEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTypeLiteral(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitTypeParameter(TypeParameter node) {
    _runSubscriptions(node, _registry._forTypeParameter);
    var typeParameterEntries = _registry._forTypeParameterHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < typeParameterEntries.length; i++) {
      var entry = typeParameterEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTypeParameter(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitTypeParameterList(TypeParameterList node) {
    _runSubscriptions(node, _registry._forTypeParameterList);
    var typeParameterListEntries = _registry._forTypeParameterListHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < typeParameterListEntries.length; i++) {
      var entry = typeParameterListEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTypeParameterList(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitTypeQualifiedConstructorInvocation(
    TypeQualifiedConstructorInvocation node,
  ) {
    _runSubscriptions(node, _registry._forTypeQualifiedConstructorInvocation);
    var typeQualifiedConstructorInvocationEntries =
        _registry._forTypeQualifiedConstructorInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < typeQualifiedConstructorInvocationEntries.length; i++) {
      var entry = typeQualifiedConstructorInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleTypeQualifiedConstructorInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var constructorInvocationEntries =
        _registry._forConstructorInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < constructorInvocationEntries.length; i++) {
      var entry = constructorInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleConstructorInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitUnaryOperatorInvocation(UnaryOperatorInvocation node) {
    _runSubscriptions(node, _registry._forUnaryOperatorInvocation);
    var unaryOperatorInvocationEntries =
        _registry._forUnaryOperatorInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < unaryOperatorInvocationEntries.length; i++) {
      var entry = unaryOperatorInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleUnaryOperatorInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitUnqualifiedFunctionInvocation(UnqualifiedFunctionInvocation node) {
    _runSubscriptions(node, _registry._forUnqualifiedFunctionInvocation);
    var unqualifiedFunctionInvocationEntries =
        _registry._forUnqualifiedFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < unqualifiedFunctionInvocationEntries.length; i++) {
      var entry = unqualifiedFunctionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleUnqualifiedFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedFunctionInvocationEntries =
        _registry._forNamedFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedFunctionInvocationEntries.length; i++) {
      var entry = namedFunctionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var functionInvocationEntries = _registry._forFunctionInvocationHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < functionInvocationEntries.length; i++) {
      var entry = functionInvocationEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleFunctionInvocation(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitUnqualifiedNameAssignmentTarget(
    UnqualifiedNameAssignmentTarget node,
  ) {
    _runSubscriptions(node, _registry._forUnqualifiedNameAssignmentTarget);
    var unqualifiedNameAssignmentTargetEntries =
        _registry._forUnqualifiedNameAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < unqualifiedNameAssignmentTargetEntries.length; i++) {
      var entry = unqualifiedNameAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleUnqualifiedNameAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var namedAssignmentTargetEntries =
        _registry._forNamedAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < namedAssignmentTargetEntries.length; i++) {
      var entry = namedAssignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNamedAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var assignmentTargetEntries = _registry._forAssignmentTargetHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < assignmentTargetEntries.length; i++) {
      var entry = assignmentTargetEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleAssignmentTarget(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @experimental
  @override
  void visitUnqualifiedNameExpression(UnqualifiedNameExpression node) {
    _runSubscriptions(node, _registry._forUnqualifiedNameExpression);
    var unqualifiedNameExpressionEntries =
        _registry._forUnqualifiedNameExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < unqualifiedNameExpressionEntries.length; i++) {
      var entry = unqualifiedNameExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleUnqualifiedNameExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    var nameExpressionEntries = _registry._forNameExpressionHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < nameExpressionEntries.length; i++) {
      var entry = nameExpressionEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleNameExpression(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitWhenClause(WhenClause node) {
    _runSubscriptions(node, _registry._forWhenClause);
    var whenClauseEntries = _registry._forWhenClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < whenClauseEntries.length; i++) {
      var entry = whenClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleWhenClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitWhileStatement(WhileStatement node) {
    _runSubscriptions(node, _registry._forWhileStatement);
    var whileStatementEntries = _registry._forWhileStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < whileStatementEntries.length; i++) {
      var entry = whileStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleWhileStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitWildcardPattern(WildcardPattern node) {
    _runSubscriptions(node, _registry._forWildcardPattern);
    var wildcardPatternEntries = _registry._forWildcardPatternHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < wildcardPatternEntries.length; i++) {
      var entry = wildcardPatternEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleWildcardPattern(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitWithClause(WithClause node) {
    _runSubscriptions(node, _registry._forWithClause);
    var withClauseEntries = _registry._forWithClauseHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < withClauseEntries.length; i++) {
      var entry = withClauseEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleWithClause(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  @override
  void visitYieldStatement(YieldStatement node) {
    _runSubscriptions(node, _registry._forYieldStatement);
    var yieldStatementEntries = _registry._forYieldStatementHandler;
    // Not `for-in`: it allocates an iterator for every node.
    for (var i = 0; i < yieldStatementEntries.length; i++) {
      var entry = yieldStatementEntries[i];
      var timer = entry.timer;
      timer?.start();
      try {
        entry.handler.handleYieldStatement(node);
      } catch (exception, stackTrace) {
        _logException(node, entry.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
    node.visitChildren2(this);
  }

  void _logAfterLibraryException(
    AbstractAnalysisRule rule,
    Object exception,
    StackTrace stackTrace,
  ) {
    AnalysisEngine.instance.instrumentationService.logException(
      SilentException(
        'Exception while using a ${rule.runtimeType} at the end of a library',
        exception,
        stackTrace,
      ),
    );
  }

  /// Handles exceptions that occur during the execution of an [AnalysisRule].
  void _logException(
    AstNode node,
    AbstractAnalysisRule visitor,
    Object exception,
    StackTrace stackTrace,
  ) {
    var buffer = StringBuffer();
    buffer.write('Exception while using a ${visitor.runtimeType} to visit a ');
    AstNode? currentNode = node;
    var first = true;
    while (currentNode != null) {
      if (first) {
        first = false;
      } else {
        buffer.write(' in ');
      }
      buffer.write(currentNode.runtimeType);
      currentNode = currentNode.parent2;
    }
    // TODO(39284): should this exception be silent?
    AnalysisEngine.instance.instrumentationService.logException(
      SilentException(buffer.toString(), exception, stackTrace),
    );
  }

  void _runAfterLibrarySubscriptions(
    List<_AfterLibrarySubscription> subscriptions,
  ) {
    for (var subscription in subscriptions) {
      var timer = subscription.timer;
      timer?.start();
      try {
        subscription.callback();
      } catch (exception, stackTrace) {
        _logAfterLibraryException(subscription.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
  }

  void _runSubscriptions<T extends AstNode>(
    T node,
    List<_Subscription2<T>> subscriptions,
  ) {
    for (var subscription in subscriptions) {
      var timer = subscription.timer;
      timer?.start();
      try {
        node.accept2(subscription.visitor);
      } catch (exception, stackTrace) {
        _logException(node, subscription.rule, exception, stackTrace);
        if (_shouldPropagateExceptions) {
          rethrow;
        }
      } finally {
        timer?.stop();
      }
    }
  }
}

@V1Ast('The V2 counterpart is RuleVisitorRegistryImpl2.')
class RuleVisitorRegistryImpl implements RuleVisitorRegistry {
  final bool _enableTiming;
  final List<_AfterLibrarySubscription> _afterLibrary = [];
  bool _hasNodeProcessors = false;

  final List<_Subscription<AdjacentStrings>> _forAdjacentStrings = [];

  final List<_Subscription<Annotation>> _forAnnotation = [];

  final List<_Subscription<AnonymousBlockBody>> _forAnonymousBlockBody = [];

  final List<_Subscription<AnonymousExpressionBody>>
  _forAnonymousExpressionBody = [];

  final List<_Subscription<AnonymousMethodInvocation>>
  _forAnonymousMethodInvocation = [];

  final List<_Subscription<ArgumentList>> _forArgumentList = [];

  final List<_Subscription<AsExpression>> _forAsExpression = [];

  final List<_Subscription<AssertInitializer>> _forAssertInitializer = [];

  final List<_Subscription<AssertStatement>> _forAssertStatement = [];

  final List<_Subscription<AssignedVariablePattern>>
  _forAssignedVariablePattern = [];

  final List<_Subscription<AssignmentExpression>> _forAssignmentExpression = [];

  final List<_Subscription<AwaitExpression>> _forAwaitExpression = [];

  final List<_Subscription<BinaryExpression>> _forBinaryExpression = [];

  final List<_Subscription<BlockClassBody>> _forBlockClassBody = [];

  final List<_Subscription<BlockEnumBody>> _forBlockEnumBody = [];

  final List<_Subscription<BlockFunctionBody>> _forBlockFunctionBody = [];

  final List<_Subscription<Block>> _forBlock = [];

  final List<_Subscription<BooleanLiteral>> _forBooleanLiteral = [];

  final List<_Subscription<BreakStatement>> _forBreakStatement = [];

  final List<_Subscription<CascadeExpression>> _forCascadeExpression = [];

  final List<_Subscription<CaseClause>> _forCaseClause = [];

  final List<_Subscription<CastPattern>> _forCastPattern = [];

  final List<_Subscription<CatchClause>> _forCatchClause = [];

  final List<_Subscription<CatchClauseParameter>> _forCatchClauseParameter = [];

  final List<_Subscription<ClassDeclaration>> _forClassDeclaration = [];

  final List<_Subscription<ClassTypeAlias>> _forClassTypeAlias = [];

  final List<_Subscription<Comment>> _forComment = [];

  final List<_Subscription<CommentReference>> _forCommentReference = [];

  final List<_Subscription<CompilationUnit>> _forCompilationUnit = [];

  final List<_Subscription<ConditionalExpression>> _forConditionalExpression =
      [];

  final List<_Subscription<Configuration>> _forConfiguration = [];

  final List<_Subscription<ConstantPattern>> _forConstantPattern = [];

  final List<_Subscription<ConstructorDeclaration>> _forConstructorDeclaration =
      [];

  final List<_Subscription<ConstructorFieldInitializer>>
  _forConstructorFieldInitializer = [];

  final List<_Subscription<ConstructorName>> _forConstructorName = [];

  final List<_Subscription<ConstructorReference>> _forConstructorReference = [];

  final List<_Subscription<ConstructorSelector>> _forConstructorSelector = [];

  final List<_Subscription<ContinueStatement>> _forContinueStatement = [];

  final List<_Subscription<DeclaredIdentifier>> _forDeclaredIdentifier = [];

  final List<_Subscription<DeclaredVariablePattern>>
  _forDeclaredVariablePattern = [];

  final List<_Subscription<DoStatement>> _forDoStatement = [];

  final List<_Subscription<DotShorthandConstructorInvocation>>
  _forDotShorthandConstructorInvocation = [];

  final List<_Subscription<DotShorthandInvocation>> _forDotShorthandInvocation =
      [];

  final List<_Subscription<DotShorthandPropertyAccess>>
  _forDotShorthandPropertyAccess = [];

  final List<_Subscription<DottedName>> _forDottedName = [];

  final List<_Subscription<DoubleLiteral>> _forDoubleLiteral = [];

  final List<_Subscription<EmptyClassBody>> _forEmptyClassBody = [];

  final List<_Subscription<EmptyEnumBody>> _forEmptyEnumBody = [];

  final List<_Subscription<EmptyFunctionBody>> _forEmptyFunctionBody = [];

  final List<_Subscription<EmptyStatement>> _forEmptyStatement = [];

  final List<_Subscription<EnumConstantArguments>> _forEnumConstantArguments =
      [];

  final List<_Subscription<EnumConstantDeclaration>>
  _forEnumConstantDeclaration = [];

  final List<_Subscription<EnumDeclaration>> _forEnumDeclaration = [];

  final List<_Subscription<ExportDirective>> _forExportDirective = [];

  final List<_Subscription<ExpressionFunctionBody>> _forExpressionFunctionBody =
      [];

  final List<_Subscription<ExpressionStatement>> _forExpressionStatement = [];

  final List<_Subscription<ExtendsClause>> _forExtendsClause = [];

  final List<_Subscription<ExtensionDeclaration>> _forExtensionDeclaration = [];

  final List<_Subscription<ExtensionOnClause>> _forExtensionOnClause = [];

  final List<_Subscription<ExtensionOverride>> _forExtensionOverride = [];

  final List<_Subscription<ExtensionTypeDeclaration>>
  _forExtensionTypeDeclaration = [];

  final List<_Subscription<FieldDeclaration>> _forFieldDeclaration = [];

  final List<_Subscription<FieldFormalParameter>> _forFieldFormalParameter = [];

  final List<_Subscription<ForEachPartsWithDeclaration>>
  _forForEachPartsWithDeclaration = [];

  final List<_Subscription<ForEachPartsWithIdentifier>>
  _forForEachPartsWithIdentifier = [];

  final List<_Subscription<ForEachPartsWithPattern>>
  _forForEachPartsWithPattern = [];

  final List<_Subscription<ForElement>> _forForElement = [];

  final List<_Subscription<FormalParameterDefaultClause>>
  _forFormalParameterDefaultClause = [];

  final List<_Subscription<FormalParameterList>> _forFormalParameterList = [];

  final List<_Subscription<ForPartsWithDeclarations>>
  _forForPartsWithDeclarations = [];

  final List<_Subscription<ForPartsWithExpression>> _forForPartsWithExpression =
      [];

  final List<_Subscription<ForPartsWithPattern>> _forForPartsWithPattern = [];

  final List<_Subscription<ForStatement>> _forForStatement = [];

  final List<_Subscription<FunctionDeclaration>> _forFunctionDeclaration = [];

  final List<_Subscription<FunctionDeclarationStatement>>
  _forFunctionDeclarationStatement = [];

  final List<_Subscription<FunctionExpression>> _forFunctionExpression = [];

  final List<_Subscription<FunctionExpressionInvocation>>
  _forFunctionExpressionInvocation = [];

  final List<_Subscription<FunctionReference>> _forFunctionReference = [];

  final List<_Subscription<FunctionTypeAlias>> _forFunctionTypeAlias = [];

  final List<_Subscription<FunctionTypedFormalParameterSuffix>>
  _forFunctionTypedFormalParameterSuffix = [];

  final List<_Subscription<GenericFunctionType>> _forGenericFunctionType = [];

  final List<_Subscription<GenericTypeAlias>> _forGenericTypeAlias = [];

  final List<_Subscription<GuardedPattern>> _forGuardedPattern = [];

  final List<_Subscription<HideCombinator>> _forHideCombinator = [];

  final List<_Subscription<IfElement>> _forIfElement = [];

  final List<_Subscription<IfStatement>> _forIfStatement = [];

  final List<_Subscription<ImplementsClause>> _forImplementsClause = [];

  final List<_Subscription<ImplicitCallReference>> _forImplicitCallReference =
      [];

  final List<_Subscription<ImportDirective>> _forImportDirective = [];

  final List<_Subscription<ImportPrefixReference>> _forImportPrefixReference =
      [];

  final List<_Subscription<IndexExpression>> _forIndexExpression = [];

  final List<_Subscription<InstanceCreationExpression>>
  _forInstanceCreationExpression = [];

  final List<_Subscription<IntegerLiteral>> _forIntegerLiteral = [];

  final List<_Subscription<InterpolationExpression>>
  _forInterpolationExpression = [];

  final List<_Subscription<InterpolationString>> _forInterpolationString = [];

  final List<_Subscription<IsExpression>> _forIsExpression = [];

  final List<_Subscription<LabeledStatement>> _forLabeledStatement = [];

  final List<_Subscription<Label>> _forLabel = [];

  final List<_Subscription<LabelReference>> _forLabelReference = [];

  final List<_Subscription<LibraryDirective>> _forLibraryDirective = [];

  final List<_Subscription<ListLiteral>> _forListLiteral = [];

  final List<_Subscription<ListPattern>> _forListPattern = [];

  final List<_Subscription<LogicalAndPattern>> _forLogicalAndPattern = [];

  final List<_Subscription<LogicalOrPattern>> _forLogicalOrPattern = [];

  final List<_Subscription<MapLiteralEntry>> _forMapLiteralEntry = [];

  final List<_Subscription<MapPatternEntry>> _forMapPatternEntry = [];

  final List<_Subscription<MapPattern>> _forMapPattern = [];

  final List<_Subscription<MethodDeclaration>> _forMethodDeclaration = [];

  final List<_Subscription<MethodInvocation>> _forMethodInvocation = [];

  final List<_Subscription<MixinDeclaration>> _forMixinDeclaration = [];

  final List<_Subscription<MixinOnClause>> _forMixinOnClause = [];

  final List<_Subscription<NamedArgument>> _forNamedArgument = [];

  final List<_Subscription<NamedType>> _forNamedType = [];

  final List<_Subscription<NameWithTypeParameters>> _forNameWithTypeParameters =
      [];

  final List<_Subscription<NativeClause>> _forNativeClause = [];

  final List<_Subscription<NativeFunctionBody>> _forNativeFunctionBody = [];

  final List<_Subscription<NullAssertPattern>> _forNullAssertPattern = [];

  final List<_Subscription<NullAwareElement>> _forNullAwareElement = [];

  final List<_Subscription<NullCheckPattern>> _forNullCheckPattern = [];

  final List<_Subscription<NullLiteral>> _forNullLiteral = [];

  final List<_Subscription<ObjectPattern>> _forObjectPattern = [];

  final List<_Subscription<ParenthesizedExpression>>
  _forParenthesizedExpression = [];

  final List<_Subscription<ParenthesizedPattern>> _forParenthesizedPattern = [];

  final List<_Subscription<PartDirective>> _forPartDirective = [];

  final List<_Subscription<PartOfDirective>> _forPartOfDirective = [];

  final List<_Subscription<PatternAssignment>> _forPatternAssignment = [];

  final List<_Subscription<PatternField>> _forPatternField = [];

  final List<_Subscription<PatternFieldName>> _forPatternFieldName = [];

  final List<_Subscription<PatternVariableDeclaration>>
  _forPatternVariableDeclaration = [];

  final List<_Subscription<PatternVariableDeclarationStatement>>
  _forPatternVariableDeclarationStatement = [];

  final List<_Subscription<PostfixExpression>> _forPostfixExpression = [];

  final List<_Subscription<PrefixedIdentifier>> _forPrefixedIdentifier = [];

  final List<_Subscription<PrefixExpression>> _forPrefixExpression = [];

  final List<_Subscription<PrimaryConstructorBody>> _forPrimaryConstructorBody =
      [];

  final List<_Subscription<PrimaryConstructorDeclaration>>
  _forPrimaryConstructorDeclaration = [];

  final List<_Subscription<PrimaryConstructorName>> _forPrimaryConstructorName =
      [];

  final List<_Subscription<PropertyAccess>> _forPropertyAccess = [];

  final List<_Subscription<RecordLiteral>> _forRecordLiteral = [];

  final List<_Subscription<RecordLiteralNamedField>>
  _forRecordLiteralNamedField = [];

  final List<_Subscription<RecordPattern>> _forRecordPattern = [];

  final List<_Subscription<RecordTypeAnnotation>> _forRecordTypeAnnotation = [];

  final List<_Subscription<RecordTypeAnnotationNamedField>>
  _forRecordTypeAnnotationNamedField = [];

  final List<_Subscription<RecordTypeAnnotationNamedFields>>
  _forRecordTypeAnnotationNamedFields = [];

  final List<_Subscription<RecordTypeAnnotationPositionalField>>
  _forRecordTypeAnnotationPositionalField = [];

  final List<_Subscription<RedirectingConstructorInvocation>>
  _forRedirectingConstructorInvocation = [];

  final List<_Subscription<RegularFormalParameter>> _forRegularFormalParameter =
      [];

  final List<_Subscription<RelationalPattern>> _forRelationalPattern = [];

  final List<_Subscription<RestPatternElement>> _forRestPatternElement = [];

  final List<_Subscription<RethrowExpression>> _forRethrowExpression = [];

  final List<_Subscription<ReturnStatement>> _forReturnStatement = [];

  final List<_Subscription<ScriptTag>> _forScriptTag = [];

  final List<_Subscription<SetOrMapLiteral>> _forSetOrMapLiteral = [];

  final List<_Subscription<ShowCombinator>> _forShowCombinator = [];

  final List<_Subscription<SimpleIdentifier>> _forSimpleIdentifier = [];

  final List<_Subscription<SimpleStringLiteral>> _forSimpleStringLiteral = [];

  final List<_Subscription<SpreadElement>> _forSpreadElement = [];

  final List<_Subscription<StringInterpolation>> _forStringInterpolation = [];

  final List<_Subscription<SuperConstructorInvocation>>
  _forSuperConstructorInvocation = [];

  final List<_Subscription<SuperExpression>> _forSuperExpression = [];

  final List<_Subscription<SuperFormalParameter>> _forSuperFormalParameter = [];

  final List<_Subscription<SwitchCase>> _forSwitchCase = [];

  final List<_Subscription<SwitchDefault>> _forSwitchDefault = [];

  final List<_Subscription<SwitchExpressionCase>> _forSwitchExpressionCase = [];

  final List<_Subscription<SwitchExpression>> _forSwitchExpression = [];

  final List<_Subscription<SwitchPatternCase>> _forSwitchPatternCase = [];

  final List<_Subscription<SwitchStatement>> _forSwitchStatement = [];

  final List<_Subscription<SymbolLiteral>> _forSymbolLiteral = [];

  final List<_Subscription<ThisExpression>> _forThisExpression = [];

  final List<_Subscription<ThrowExpression>> _forThrowExpression = [];

  final List<_Subscription<TopLevelVariableDeclaration>>
  _forTopLevelVariableDeclaration = [];

  final List<_Subscription<TryStatement>> _forTryStatement = [];

  final List<_Subscription<TypeArgumentList>> _forTypeArgumentList = [];

  final List<_Subscription<TypeLiteral>> _forTypeLiteral = [];

  final List<_Subscription<TypeParameter>> _forTypeParameter = [];

  final List<_Subscription<TypeParameterList>> _forTypeParameterList = [];

  final List<_Subscription<VariableDeclaration>> _forVariableDeclaration = [];

  final List<_Subscription<VariableDeclarationList>>
  _forVariableDeclarationList = [];

  final List<_Subscription<VariableDeclarationStatement>>
  _forVariableDeclarationStatement = [];

  final List<_Subscription<WhenClause>> _forWhenClause = [];

  final List<_Subscription<WhileStatement>> _forWhileStatement = [];

  final List<_Subscription<WildcardPattern>> _forWildcardPattern = [];

  final List<_Subscription<WithClause>> _forWithClause = [];

  final List<_Subscription<YieldStatement>> _forYieldStatement = [];

  new({required this._enableTiming});

  bool get hasNodeProcessors => _hasNodeProcessors;

  @override
  void addAdjacentStrings(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forAdjacentStrings.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAnnotation(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forAnnotation.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAnonymousBlockBody(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forAnonymousBlockBody.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAnonymousExpressionBody(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forAnonymousExpressionBody.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addAnonymousMethodInvocation(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forAnonymousMethodInvocation.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addArgumentList(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forArgumentList.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAsExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forAsExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAssertInitializer(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forAssertInitializer.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAssertStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forAssertStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAssignedVariablePattern(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forAssignedVariablePattern.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addAssignmentExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forAssignmentExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAwaitExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forAwaitExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBinaryExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forBinaryExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBlock(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forBlock.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBlockClassBody(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forBlockClassBody.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBlockEnumBody(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forBlockEnumBody.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBlockFunctionBody(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forBlockFunctionBody.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBooleanLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forBooleanLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBreakStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forBreakStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCascadeExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forCascadeExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCaseClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forCaseClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCastPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forCastPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCatchClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forCatchClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCatchClauseParameter(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forCatchClauseParameter.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addClassDeclaration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forClassDeclaration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addClassTypeAlias(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forClassTypeAlias.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addComment(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forComment.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCommentReference(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forCommentReference.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCompilationUnit(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forCompilationUnit.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConditionalExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forConditionalExpression.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addConfiguration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forConfiguration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConstantPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forConstantPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConstructorDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forConstructorDeclaration.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addConstructorFieldInitializer(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forConstructorFieldInitializer.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addConstructorName(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forConstructorName.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConstructorReference(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forConstructorReference.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConstructorSelector(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forConstructorSelector.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addContinueStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forContinueStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDeclaredIdentifier(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forDeclaredIdentifier.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDeclaredVariablePattern(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forDeclaredVariablePattern.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDoStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forDoStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDotShorthandConstructorInvocation(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forDotShorthandConstructorInvocation.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDotShorthandInvocation(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forDotShorthandInvocation.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDotShorthandPropertyAccess(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forDotShorthandPropertyAccess.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDottedName(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forDottedName.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDoubleLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forDoubleLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addEmptyClassBody(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forEmptyClassBody.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addEmptyEnumBody(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forEmptyEnumBody.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addEmptyFunctionBody(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forEmptyFunctionBody.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addEmptyStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forEmptyStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addEnumConstantArguments(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forEnumConstantArguments.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addEnumConstantDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forEnumConstantDeclaration.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addEnumDeclaration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forEnumDeclaration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExportDirective(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forExportDirective.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExpressionFunctionBody(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forExpressionFunctionBody.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addExpressionStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forExpressionStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtendsClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forExtendsClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtensionDeclaration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forExtensionDeclaration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtensionOnClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forExtensionOnClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtensionOverride(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forExtensionOverride.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtensionTypeDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forExtensionTypeDeclaration.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addFieldDeclaration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forFieldDeclaration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFieldFormalParameter(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forFieldFormalParameter.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addForEachPartsWithDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forForEachPartsWithDeclaration.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForEachPartsWithIdentifier(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forForEachPartsWithIdentifier.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForEachPartsWithPattern(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forForEachPartsWithPattern.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForElement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forForElement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFormalParameterDefaultClause(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forFormalParameterDefaultClause.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addFormalParameterList(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forFormalParameterList.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addForPartsWithDeclarations(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forForPartsWithDeclarations.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForPartsWithExpression(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forForPartsWithExpression.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForPartsWithPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forForPartsWithPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addForStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forForStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFunctionDeclaration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forFunctionDeclaration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFunctionDeclarationStatement(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forFunctionDeclarationStatement.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addFunctionExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forFunctionExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFunctionExpressionInvocation(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forFunctionExpressionInvocation.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addFunctionReference(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forFunctionReference.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFunctionTypeAlias(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forFunctionTypeAlias.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFunctionTypedFormalParameterSuffix(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forFunctionTypedFormalParameterSuffix.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addGenericFunctionType(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forGenericFunctionType.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addGenericTypeAlias(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forGenericTypeAlias.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addGuardedPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forGuardedPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addHideCombinator(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forHideCombinator.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addIfElement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forIfElement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addIfStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forIfStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addImplementsClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forImplementsClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addImplicitCallReference(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forImplicitCallReference.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addImportDirective(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forImportDirective.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addImportPrefixReference(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forImportPrefixReference.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addIndexExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forIndexExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addInstanceCreationExpression(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forInstanceCreationExpression.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addIntegerLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forIntegerLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addInterpolationExpression(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forInterpolationExpression.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addInterpolationString(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forInterpolationString.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addIsExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forIsExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLabel(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forLabel.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLabeledStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forLabeledStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLabelReference(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forLabelReference.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLibraryDirective(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forLibraryDirective.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addListLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forListLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addListPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forListPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLogicalAndPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forLogicalAndPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLogicalOrPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forLogicalOrPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMapLiteralEntry(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forMapLiteralEntry.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMapPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forMapPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMapPatternEntry(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forMapPatternEntry.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMethodDeclaration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forMethodDeclaration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMethodInvocation(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forMethodInvocation.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMixinDeclaration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forMixinDeclaration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMixinOnClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forMixinOnClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNamedArgument(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forNamedArgument.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNamedType(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forNamedType.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNameWithTypeParameters(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forNameWithTypeParameters.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addNativeClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forNativeClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNativeFunctionBody(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forNativeFunctionBody.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNullAssertPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forNullAssertPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNullAwareElement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forNullAwareElement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNullCheckPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forNullCheckPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNullLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forNullLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addObjectPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forObjectPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addParenthesizedExpression(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forParenthesizedExpression.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addParenthesizedPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forParenthesizedPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPartDirective(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPartDirective.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPartOfDirective(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPartOfDirective.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPatternAssignment(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPatternAssignment.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPatternField(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPatternField.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPatternFieldName(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPatternFieldName.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPatternVariableDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forPatternVariableDeclaration.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPatternVariableDeclarationStatement(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forPatternVariableDeclarationStatement.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPostfixExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPostfixExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPrefixedIdentifier(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPrefixedIdentifier.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPrefixExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPrefixExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPrimaryConstructorBody(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forPrimaryConstructorBody.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPrimaryConstructorDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forPrimaryConstructorDeclaration.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPrimaryConstructorName(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forPrimaryConstructorName.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPropertyAccess(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forPropertyAccess.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRecordLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forRecordLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRecordLiteralNamedField(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forRecordLiteralNamedField.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRecordPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forRecordPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRecordTypeAnnotation(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forRecordTypeAnnotation.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRecordTypeAnnotationNamedField(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forRecordTypeAnnotationNamedField.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRecordTypeAnnotationNamedFields(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forRecordTypeAnnotationNamedFields.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRecordTypeAnnotationPositionalField(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forRecordTypeAnnotationPositionalField.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRedirectingConstructorInvocation(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forRedirectingConstructorInvocation.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRegularFormalParameter(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forRegularFormalParameter.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRelationalPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forRelationalPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRestPatternElement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forRestPatternElement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRethrowExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forRethrowExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addReturnStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forReturnStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addScriptTag(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forScriptTag.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSetOrMapLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSetOrMapLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addShowCombinator(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forShowCombinator.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSimpleIdentifier(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSimpleIdentifier.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSimpleStringLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSimpleStringLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSpreadElement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSpreadElement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addStringInterpolation(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forStringInterpolation.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSuperConstructorInvocation(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forSuperConstructorInvocation.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addSuperExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSuperExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSuperFormalParameter(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSuperFormalParameter.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchCase(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSwitchCase.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchDefault(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSwitchDefault.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSwitchExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchExpressionCase(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSwitchExpressionCase.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchPatternCase(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSwitchPatternCase.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSwitchStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSymbolLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forSymbolLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addThisExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forThisExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addThrowExpression(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forThrowExpression.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTopLevelVariableDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forTopLevelVariableDeclaration.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addTryStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forTryStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeArgumentList(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forTypeArgumentList.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeLiteral(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forTypeLiteral.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeParameter(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forTypeParameter.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeParameterList(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forTypeParameterList.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addVariableDeclaration(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forVariableDeclaration.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addVariableDeclarationList(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forVariableDeclarationList.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addVariableDeclarationStatement(
    AbstractAnalysisRule rule,
    AstVisitor visitor,
  ) {
    _hasNodeProcessors = true;
    _forVariableDeclarationStatement.add(
      _Subscription(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addWhenClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forWhenClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addWhileStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forWhileStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addWildcardPattern(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forWildcardPattern.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addWithClause(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forWithClause.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void addYieldStatement(AbstractAnalysisRule rule, AstVisitor visitor) {
    _hasNodeProcessors = true;
    _forYieldStatement.add(_Subscription(rule, visitor, _getTimer(rule)));
  }

  @override
  void afterLibrary(AbstractAnalysisRule rule, void Function() callback) {
    _afterLibrary.add(
      _AfterLibrarySubscription(rule, callback, _getTimer(rule)),
    );
  }

  /// Get the timer associated with the given [rule].
  Stopwatch? _getTimer(AbstractAnalysisRule rule) {
    if (_enableTiming) {
      return analysisRuleTimers.getTimer(rule);
    } else {
      return null;
    }
  }
}

class RuleVisitorRegistryImpl2 implements RuleVisitorRegistry2 {
  /// The indexes of the handler interfaces that each class of handlers
  /// implements, see [_computeHandlerIndexes].
  static final Map<Type, List<int>> _handlerIndexes = {};
  final bool _enableTiming;
  final List<_AfterLibrarySubscription> _afterLibrary = [];

  bool _hasNodeProcessors = false;

  final List<_Subscription2<AdjacentStrings>> _forAdjacentStrings = [];

  final List<_Subscription2<Annotation>> _forAnnotation = [];

  final List<_Subscription2<AnonymousBlockBody>> _forAnonymousBlockBody = [];

  final List<_Subscription2<AnonymousExpressionBody>>
  _forAnonymousExpressionBody = [];

  final List<_Subscription2<AnonymousMethodInvocation>>
  _forAnonymousMethodInvocation = [];

  final List<_Subscription2<ArgumentList>> _forArgumentList = [];

  final List<_Subscription2<AsExpression>> _forAsExpression = [];

  final List<_Subscription2<AssertInitializer>> _forAssertInitializer = [];

  final List<_Subscription2<AssertStatement>> _forAssertStatement = [];

  final List<_Subscription2<AssignedVariablePattern>>
  _forAssignedVariablePattern = [];

  final List<_Subscription2<AwaitExpression>> _forAwaitExpression = [];

  final List<_Subscription2<BinaryOperatorInvocation>>
  _forBinaryOperatorInvocation = [];

  final List<_Subscription2<BlockEnumDeclarationBody>>
  _forBlockEnumDeclarationBody = [];

  final List<_Subscription2<BlockFunctionBody>> _forBlockFunctionBody = [];

  final List<_Subscription2<Block>> _forBlock = [];

  final List<_Subscription2<BlockInstanceDeclarationBody>>
  _forBlockInstanceDeclarationBody = [];

  final List<_Subscription2<BooleanLiteral>> _forBooleanLiteral = [];

  final List<_Subscription2<BreakStatement>> _forBreakStatement = [];

  final List<_Subscription2<CallInvocation>> _forCallInvocation = [];

  final List<_Subscription2<CascadeExpression>> _forCascadeExpression = [];

  final List<_Subscription2<CascadeIndexAssignmentTarget>>
  _forCascadeIndexAssignmentTarget = [];

  final List<_Subscription2<CascadeIndexExpression>>
  _forCascadeIndexExpression = [];

  final List<_Subscription2<CascadeMethodInvocation>>
  _forCascadeMethodInvocation = [];

  final List<_Subscription2<CascadePropertyAssignmentTarget>>
  _forCascadePropertyAssignmentTarget = [];

  final List<_Subscription2<CascadePropertyExtraction>>
  _forCascadePropertyExtraction = [];

  final List<_Subscription2<CascadeSection>> _forCascadeSection = [];

  final List<_Subscription2<CaseClause>> _forCaseClause = [];

  final List<_Subscription2<CastPattern>> _forCastPattern = [];

  final List<_Subscription2<CatchClause>> _forCatchClause = [];

  final List<_Subscription2<CatchClauseParameter>> _forCatchClauseParameter =
      [];

  final List<_Subscription2<ClassDeclaration2>> _forClassDeclaration2 = [];

  final List<_Subscription2<ClassTypeAlias2>> _forClassTypeAlias2 = [];

  final List<_Subscription2<CombinatorName>> _forCombinatorName = [];

  final List<_Subscription2<Comment>> _forComment = [];

  final List<_Subscription2<CommentReferenceComponent>>
  _forCommentReferenceComponent = [];

  final List<_Subscription2<CommentReference>> _forCommentReference = [];

  final List<_Subscription2<CommentReferenceTypeArgumentList>>
  _forCommentReferenceTypeArgumentList = [];

  final List<_Subscription2<CompilationUnit>> _forCompilationUnit = [];

  final List<_Subscription2<CompoundAssignment>> _forCompoundAssignment = [];

  final List<_Subscription2<ConditionalExpression>> _forConditionalExpression =
      [];

  final List<_Subscription2<Configuration>> _forConfiguration = [];

  final List<_Subscription2<ConstantPattern>> _forConstantPattern = [];

  final List<_Subscription2<ConstructorFieldInitializer>>
  _forConstructorFieldInitializer = [];

  final List<_Subscription2<ConstructorQualifier>> _forConstructorQualifier =
      [];

  final List<_Subscription2<ConstructorReference2>> _forConstructorReference2 =
      [];

  final List<_Subscription2<ConstructorSelector>> _forConstructorSelector = [];

  final List<_Subscription2<ConstructorTearOff>> _forConstructorTearOff = [];

  final List<_Subscription2<ContinueStatement>> _forContinueStatement = [];

  final List<_Subscription2<DeclaredIdentifier>> _forDeclaredIdentifier = [];

  final List<_Subscription2<DeclaredVariablePattern>>
  _forDeclaredVariablePattern = [];

  final List<_Subscription2<DelimitedFormalParameters>>
  _forDelimitedFormalParameters = [];

  final List<_Subscription2<DirectAssignment>> _forDirectAssignment = [];

  final List<_Subscription2<DoStatement>> _forDoStatement = [];

  final List<_Subscription2<DotShorthandConstructorInvocation2>>
  _forDotShorthandConstructorInvocation2 = [];

  final List<_Subscription2<DotShorthandMethodInvocation>>
  _forDotShorthandMethodInvocation = [];

  final List<_Subscription2<DotShorthandNameExpression>>
  _forDotShorthandNameExpression = [];

  final List<_Subscription2<DottedName>> _forDottedName = [];

  final List<_Subscription2<DoubleLiteral>> _forDoubleLiteral = [];

  final List<_Subscription2<EmptyFunctionBody>> _forEmptyFunctionBody = [];

  final List<_Subscription2<EmptyStatement>> _forEmptyStatement = [];

  final List<_Subscription2<EnumConstantArguments>> _forEnumConstantArguments =
      [];

  final List<_Subscription2<EnumConstantDeclaration2>>
  _forEnumConstantDeclaration2 = [];

  final List<_Subscription2<EnumDeclaration2>> _forEnumDeclaration2 = [];

  final List<_Subscription2<ExportDirective>> _forExportDirective = [];

  final List<_Subscription2<ExpressionFunctionBody>>
  _forExpressionFunctionBody = [];

  final List<_Subscription2<ExpressionStatement>> _forExpressionStatement = [];

  final List<_Subscription2<ExtendsClause>> _forExtendsClause = [];

  final List<_Subscription2<ExtensionDeclaration2>> _forExtensionDeclaration2 =
      [];

  final List<_Subscription2<ExtensionOnClause>> _forExtensionOnClause = [];

  final List<_Subscription2<ExtensionOverride2>> _forExtensionOverride2 = [];

  final List<_Subscription2<ExtensionTypeDeclaration2>>
  _forExtensionTypeDeclaration2 = [];

  final List<_Subscription2<Field2>> _forField2 = [];

  final List<_Subscription2<FieldFormalParameter>> _forFieldFormalParameter =
      [];

  final List<_Subscription2<FieldsDeclaration>> _forFieldsDeclaration = [];

  final List<_Subscription2<ForEachPartsWithDeclaration>>
  _forForEachPartsWithDeclaration = [];

  final List<_Subscription2<ForEachPartsWithIdentifier>>
  _forForEachPartsWithIdentifier = [];

  final List<_Subscription2<ForEachPartsWithPattern>>
  _forForEachPartsWithPattern = [];

  final List<_Subscription2<ForElement>> _forForElement = [];

  final List<_Subscription2<FormalParameterDefaultClause>>
  _forFormalParameterDefaultClause = [];

  final List<_Subscription2<FormalParameterList>> _forFormalParameterList = [];

  final List<_Subscription2<ForPartsWithDeclarations>>
  _forForPartsWithDeclarations = [];

  final List<_Subscription2<ForPartsWithExpression>>
  _forForPartsWithExpression = [];

  final List<_Subscription2<ForPartsWithPattern>> _forForPartsWithPattern = [];

  final List<_Subscription2<ForStatement>> _forForStatement = [];

  final List<_Subscription2<FunctionExpression>> _forFunctionExpression = [];

  final List<_Subscription2<FunctionInstantiation>> _forFunctionInstantiation =
      [];

  final List<_Subscription2<FunctionTypeAlias2>> _forFunctionTypeAlias2 = [];

  final List<_Subscription2<FunctionTypedFormalParameterSuffix>>
  _forFunctionTypedFormalParameterSuffix = [];

  final List<_Subscription2<GenericFunctionType>> _forGenericFunctionType = [];

  final List<_Subscription2<GenericTypeAlias2>> _forGenericTypeAlias2 = [];

  final List<_Subscription2<GetterDeclaration>> _forGetterDeclaration = [];

  final List<_Subscription2<GuardedPattern>> _forGuardedPattern = [];

  final List<_Subscription2<HideCombinator>> _forHideCombinator = [];

  final List<_Subscription2<IfElement>> _forIfElement = [];

  final List<_Subscription2<IfNullAssignment>> _forIfNullAssignment = [];

  final List<_Subscription2<IfNull>> _forIfNull = [];

  final List<_Subscription2<IfStatement>> _forIfStatement = [];

  final List<_Subscription2<ImplementsClause>> _forImplementsClause = [];

  final List<_Subscription2<ImplicitCallTearOff>> _forImplicitCallTearOff = [];

  final List<_Subscription2<ImplicitFunctionInstantiation>>
  _forImplicitFunctionInstantiation = [];

  final List<_Subscription2<ImportDirective>> _forImportDirective = [];

  final List<_Subscription2<ImportPrefixedAssignmentTarget>>
  _forImportPrefixedAssignmentTarget = [];

  final List<_Subscription2<ImportPrefixedFunctionInvocation>>
  _forImportPrefixedFunctionInvocation = [];

  final List<_Subscription2<ImportPrefixedNameExpression>>
  _forImportPrefixedNameExpression = [];

  final List<_Subscription2<ImportPrefixReference>> _forImportPrefixReference =
      [];

  final List<_Subscription2<InBodyConstructorDeclaration>>
  _forInBodyConstructorDeclaration = [];

  final List<_Subscription2<IncrementOrDecrementExpression>>
  _forIncrementOrDecrementExpression = [];

  final List<_Subscription2<IntegerLiteral>> _forIntegerLiteral = [];

  final List<_Subscription2<InterpolationExpression>>
  _forInterpolationExpression = [];

  final List<_Subscription2<InterpolationString>> _forInterpolationString = [];

  final List<_Subscription2<InvalidExpressionAssignmentTarget>>
  _forInvalidExpressionAssignmentTarget = [];

  final List<_Subscription2<InvalidExtensionOverrideAssignmentTarget>>
  _forInvalidExtensionOverrideAssignmentTarget = [];

  final List<_Subscription2<InvalidExtensionOverrideExpression>>
  _forInvalidExtensionOverrideExpression = [];

  final List<_Subscription2<InvalidSuperAssignmentTarget>>
  _forInvalidSuperAssignmentTarget = [];

  final List<_Subscription2<InvalidSuperExpression>>
  _forInvalidSuperExpression = [];

  final List<_Subscription2<IsExpression>> _forIsExpression = [];

  final List<_Subscription2<LabeledStatement>> _forLabeledStatement = [];

  final List<_Subscription2<Label>> _forLabel = [];

  final List<_Subscription2<LabelReference>> _forLabelReference = [];

  final List<_Subscription2<LibraryDirective>> _forLibraryDirective = [];

  final List<_Subscription2<ListLiteral>> _forListLiteral = [];

  final List<_Subscription2<ListPattern>> _forListPattern = [];

  final List<_Subscription2<LocalFunctionDeclaration>>
  _forLocalFunctionDeclaration = [];

  final List<_Subscription2<LocalVariable>> _forLocalVariable = [];

  final List<_Subscription2<LocalVariablesDeclaration>>
  _forLocalVariablesDeclaration = [];

  final List<_Subscription2<LocalVariablesDeclarationStatement>>
  _forLocalVariablesDeclarationStatement = [];

  final List<_Subscription2<LogicalAnd>> _forLogicalAnd = [];

  final List<_Subscription2<LogicalAndPattern>> _forLogicalAndPattern = [];

  final List<_Subscription2<LogicalNot>> _forLogicalNot = [];

  final List<_Subscription2<LogicalOr>> _forLogicalOr = [];

  final List<_Subscription2<LogicalOrPattern>> _forLogicalOrPattern = [];

  final List<_Subscription2<MapLiteralEntry>> _forMapLiteralEntry = [];

  final List<_Subscription2<MapPatternEntry>> _forMapPatternEntry = [];

  final List<_Subscription2<MapPattern>> _forMapPattern = [];

  final List<_Subscription2<MethodDeclaration2>> _forMethodDeclaration2 = [];

  final List<_Subscription2<MixinDeclaration2>> _forMixinDeclaration2 = [];

  final List<_Subscription2<MixinOnClause>> _forMixinOnClause = [];

  final List<_Subscription2<NamedArgument>> _forNamedArgument = [];

  final List<_Subscription2<NamedType>> _forNamedType = [];

  final List<_Subscription2<NameWithTypeParameters>>
  _forNameWithTypeParameters = [];

  final List<_Subscription2<NativeClause>> _forNativeClause = [];

  final List<_Subscription2<NativeFunctionBody>> _forNativeFunctionBody = [];

  final List<_Subscription2<NullAssertionExpression>>
  _forNullAssertionExpression = [];

  final List<_Subscription2<NullAssertPattern>> _forNullAssertPattern = [];

  final List<_Subscription2<NullAwareElement>> _forNullAwareElement = [];

  final List<_Subscription2<NullCheckPattern>> _forNullCheckPattern = [];

  final List<_Subscription2<NullLiteral>> _forNullLiteral = [];

  final List<_Subscription2<ObjectPattern>> _forObjectPattern = [];

  final List<_Subscription2<OperatorDeclaration>> _forOperatorDeclaration = [];

  final List<_Subscription2<ParenthesizedExpression>>
  _forParenthesizedExpression = [];

  final List<_Subscription2<ParenthesizedPattern>> _forParenthesizedPattern =
      [];

  final List<_Subscription2<ParsedCascadeName>> _forParsedCascadeName = [];

  final List<_Subscription2<ParsedDotShorthandExpression>>
  _forParsedDotShorthandExpression = [];

  final List<_Subscription2<ParsedDotShorthandName>>
  _forParsedDotShorthandName = [];

  final List<_Subscription2<ParsedNameAccessAssignmentTarget>>
  _forParsedNameAccessAssignmentTarget = [];

  final List<_Subscription2<ParsedNameAccess>> _forParsedNameAccess = [];

  final List<_Subscription2<ParsedTypeArguments>> _forParsedTypeArguments = [];

  final List<_Subscription2<ParsedUnqualifiedName>> _forParsedUnqualifiedName =
      [];

  final List<_Subscription2<ParsedValueArguments>> _forParsedValueArguments =
      [];

  final List<_Subscription2<PartDirective>> _forPartDirective = [];

  final List<_Subscription2<PartOfDirective>> _forPartOfDirective = [];

  final List<_Subscription2<PatternAssignment>> _forPatternAssignment = [];

  final List<_Subscription2<PatternField>> _forPatternField = [];

  final List<_Subscription2<PatternFieldName>> _forPatternFieldName = [];

  final List<_Subscription2<PatternVariableDeclaration>>
  _forPatternVariableDeclaration = [];

  final List<_Subscription2<PatternVariableDeclarationStatement>>
  _forPatternVariableDeclarationStatement = [];

  final List<_Subscription2<PrimaryConstructorBody2>>
  _forPrimaryConstructorBody2 = [];

  final List<_Subscription2<PrimaryConstructorDeclaration>>
  _forPrimaryConstructorDeclaration = [];

  final List<_Subscription2<PrimaryConstructorName>>
  _forPrimaryConstructorName = [];

  final List<_Subscription2<ReceiverIndexAssignmentTarget>>
  _forReceiverIndexAssignmentTarget = [];

  final List<_Subscription2<ReceiverIndexExpression>>
  _forReceiverIndexExpression = [];

  final List<_Subscription2<ReceiverMethodInvocation>>
  _forReceiverMethodInvocation = [];

  final List<_Subscription2<ReceiverPropertyAssignmentTarget>>
  _forReceiverPropertyAssignmentTarget = [];

  final List<_Subscription2<ReceiverPropertyExtraction>>
  _forReceiverPropertyExtraction = [];

  final List<_Subscription2<RecordLiteral>> _forRecordLiteral = [];

  final List<_Subscription2<RecordLiteralNamedField>>
  _forRecordLiteralNamedField = [];

  final List<_Subscription2<RecordPattern>> _forRecordPattern = [];

  final List<_Subscription2<RecordTypeAnnotation>> _forRecordTypeAnnotation =
      [];

  final List<_Subscription2<RecordTypeAnnotationNamedField>>
  _forRecordTypeAnnotationNamedField = [];

  final List<_Subscription2<RecordTypeAnnotationNamedFields>>
  _forRecordTypeAnnotationNamedFields = [];

  final List<_Subscription2<RecordTypeAnnotationPositionalField>>
  _forRecordTypeAnnotationPositionalField = [];

  final List<_Subscription2<RedirectingConstructorInvocation>>
  _forRedirectingConstructorInvocation = [];

  final List<_Subscription2<RegularFormalParameter>>
  _forRegularFormalParameter = [];

  final List<_Subscription2<RelationalPattern>> _forRelationalPattern = [];

  final List<_Subscription2<RestPatternElement>> _forRestPatternElement = [];

  final List<_Subscription2<RethrowExpression>> _forRethrowExpression = [];

  final List<_Subscription2<ReturnStatement>> _forReturnStatement = [];

  final List<_Subscription2<ScriptTag>> _forScriptTag = [];

  final List<_Subscription2<SemicolonEnumDeclarationBody>>
  _forSemicolonEnumDeclarationBody = [];

  final List<_Subscription2<SemicolonInstanceDeclarationBody>>
  _forSemicolonInstanceDeclarationBody = [];

  final List<_Subscription2<SetOrMapLiteral>> _forSetOrMapLiteral = [];

  final List<_Subscription2<SetterDeclaration>> _forSetterDeclaration = [];

  final List<_Subscription2<ShowCombinator>> _forShowCombinator = [];

  final List<_Subscription2<SimpleStringLiteral>> _forSimpleStringLiteral = [];

  final List<_Subscription2<SpreadElement>> _forSpreadElement = [];

  final List<_Subscription2<StaticQualifier>> _forStaticQualifier = [];

  final List<_Subscription2<StringInterpolation>> _forStringInterpolation = [];

  final List<_Subscription2<SuperConstructorInvocation>>
  _forSuperConstructorInvocation = [];

  final List<_Subscription2<SuperFormalParameter>> _forSuperFormalParameter =
      [];

  final List<_Subscription2<SuperReference>> _forSuperReference = [];

  final List<_Subscription2<SwitchCase>> _forSwitchCase = [];

  final List<_Subscription2<SwitchDefault>> _forSwitchDefault = [];

  final List<_Subscription2<SwitchExpressionCase>> _forSwitchExpressionCase =
      [];

  final List<_Subscription2<SwitchExpression>> _forSwitchExpression = [];

  final List<_Subscription2<SwitchPatternCase>> _forSwitchPatternCase = [];

  final List<_Subscription2<SwitchStatement>> _forSwitchStatement = [];

  final List<_Subscription2<SymbolLiteral>> _forSymbolLiteral = [];

  final List<_Subscription2<ThisExpression>> _forThisExpression = [];

  final List<_Subscription2<ThrowExpression>> _forThrowExpression = [];

  final List<_Subscription2<TopLevelFunctionDeclaration>>
  _forTopLevelFunctionDeclaration = [];

  final List<_Subscription2<TopLevelGetterDeclaration>>
  _forTopLevelGetterDeclaration = [];

  final List<_Subscription2<TopLevelSetterDeclaration>>
  _forTopLevelSetterDeclaration = [];

  final List<_Subscription2<TopLevelVariable2>> _forTopLevelVariable2 = [];

  final List<_Subscription2<TopLevelVariablesDeclaration>>
  _forTopLevelVariablesDeclaration = [];

  final List<_Subscription2<TryStatement>> _forTryStatement = [];

  final List<_Subscription2<TypeArgumentList>> _forTypeArgumentList = [];

  final List<_Subscription2<TypeLiteral>> _forTypeLiteral = [];

  final List<_Subscription2<TypeParameter>> _forTypeParameter = [];

  final List<_Subscription2<TypeParameterList>> _forTypeParameterList = [];

  final List<_Subscription2<TypeQualifiedConstructorInvocation>>
  _forTypeQualifiedConstructorInvocation = [];

  final List<_Subscription2<UnaryOperatorInvocation>>
  _forUnaryOperatorInvocation = [];

  final List<_Subscription2<UnqualifiedFunctionInvocation>>
  _forUnqualifiedFunctionInvocation = [];

  final List<_Subscription2<UnqualifiedNameAssignmentTarget>>
  _forUnqualifiedNameAssignmentTarget = [];

  final List<_Subscription2<UnqualifiedNameExpression>>
  _forUnqualifiedNameExpression = [];

  final List<_Subscription2<WhenClause>> _forWhenClause = [];

  final List<_Subscription2<WhileStatement>> _forWhileStatement = [];

  final List<_Subscription2<WildcardPattern>> _forWildcardPattern = [];

  final List<_Subscription2<WithClause>> _forWithClause = [];

  final List<_Subscription2<YieldStatement>> _forYieldStatement = [];

  final List<_HandlerEntry<AdjacentStringsHandler>> _forAdjacentStringsHandler =
      [];

  final List<_HandlerEntry<AnnotationHandler>> _forAnnotationHandler = [];

  final List<_HandlerEntry<AnonymousBlockBodyHandler>>
  _forAnonymousBlockBodyHandler = [];

  final List<_HandlerEntry<AnonymousExpressionBodyHandler>>
  _forAnonymousExpressionBodyHandler = [];

  final List<_HandlerEntry<AnonymousMethodInvocationHandler>>
  _forAnonymousMethodInvocationHandler = [];

  final List<_HandlerEntry<ArgumentListHandler>> _forArgumentListHandler = [];

  final List<_HandlerEntry<AsExpressionHandler>> _forAsExpressionHandler = [];

  final List<_HandlerEntry<AssertInitializerHandler>>
  _forAssertInitializerHandler = [];

  final List<_HandlerEntry<AssertStatementHandler>> _forAssertStatementHandler =
      [];

  final List<_HandlerEntry<AssignedVariablePatternHandler>>
  _forAssignedVariablePatternHandler = [];

  final List<_HandlerEntry<AwaitExpressionHandler>> _forAwaitExpressionHandler =
      [];

  final List<_HandlerEntry<BinaryOperatorInvocationHandler>>
  _forBinaryOperatorInvocationHandler = [];

  final List<_HandlerEntry<BlockEnumDeclarationBodyHandler>>
  _forBlockEnumDeclarationBodyHandler = [];

  final List<_HandlerEntry<BlockFunctionBodyHandler>>
  _forBlockFunctionBodyHandler = [];

  final List<_HandlerEntry<BlockHandler>> _forBlockHandler = [];

  final List<_HandlerEntry<BlockInstanceDeclarationBodyHandler>>
  _forBlockInstanceDeclarationBodyHandler = [];

  final List<_HandlerEntry<BooleanLiteralHandler>> _forBooleanLiteralHandler =
      [];

  final List<_HandlerEntry<BreakStatementHandler>> _forBreakStatementHandler =
      [];

  final List<_HandlerEntry<CallInvocationHandler>> _forCallInvocationHandler =
      [];

  final List<_HandlerEntry<CascadeExpressionHandler>>
  _forCascadeExpressionHandler = [];

  final List<_HandlerEntry<CascadeIndexAssignmentTargetHandler>>
  _forCascadeIndexAssignmentTargetHandler = [];

  final List<_HandlerEntry<CascadeIndexExpressionHandler>>
  _forCascadeIndexExpressionHandler = [];

  final List<_HandlerEntry<CascadeMethodInvocationHandler>>
  _forCascadeMethodInvocationHandler = [];

  final List<_HandlerEntry<CascadePropertyAssignmentTargetHandler>>
  _forCascadePropertyAssignmentTargetHandler = [];

  final List<_HandlerEntry<CascadePropertyExtractionHandler>>
  _forCascadePropertyExtractionHandler = [];

  final List<_HandlerEntry<CascadeSectionHandler>> _forCascadeSectionHandler =
      [];

  final List<_HandlerEntry<CaseClauseHandler>> _forCaseClauseHandler = [];

  final List<_HandlerEntry<CastPatternHandler>> _forCastPatternHandler = [];

  final List<_HandlerEntry<CatchClauseHandler>> _forCatchClauseHandler = [];

  final List<_HandlerEntry<CatchClauseParameterHandler>>
  _forCatchClauseParameterHandler = [];

  final List<_HandlerEntry<ClassDeclaration2Handler>>
  _forClassDeclaration2Handler = [];

  final List<_HandlerEntry<ClassTypeAlias2Handler>> _forClassTypeAlias2Handler =
      [];

  final List<_HandlerEntry<CombinatorNameHandler>> _forCombinatorNameHandler =
      [];

  final List<_HandlerEntry<CommentHandler>> _forCommentHandler = [];

  final List<_HandlerEntry<CommentReferenceComponentHandler>>
  _forCommentReferenceComponentHandler = [];

  final List<_HandlerEntry<CommentReferenceHandler>>
  _forCommentReferenceHandler = [];

  final List<_HandlerEntry<CommentReferenceTypeArgumentListHandler>>
  _forCommentReferenceTypeArgumentListHandler = [];

  final List<_HandlerEntry<CompilationUnitHandler>> _forCompilationUnitHandler =
      [];

  final List<_HandlerEntry<CompoundAssignmentHandler>>
  _forCompoundAssignmentHandler = [];

  final List<_HandlerEntry<ConditionalExpressionHandler>>
  _forConditionalExpressionHandler = [];

  final List<_HandlerEntry<ConfigurationHandler>> _forConfigurationHandler = [];

  final List<_HandlerEntry<ConstantPatternHandler>> _forConstantPatternHandler =
      [];

  final List<_HandlerEntry<ConstructorFieldInitializerHandler>>
  _forConstructorFieldInitializerHandler = [];

  final List<_HandlerEntry<ConstructorQualifierHandler>>
  _forConstructorQualifierHandler = [];

  final List<_HandlerEntry<ConstructorReference2Handler>>
  _forConstructorReference2Handler = [];

  final List<_HandlerEntry<ConstructorSelectorHandler>>
  _forConstructorSelectorHandler = [];

  final List<_HandlerEntry<ConstructorTearOffHandler>>
  _forConstructorTearOffHandler = [];

  final List<_HandlerEntry<ContinueStatementHandler>>
  _forContinueStatementHandler = [];

  final List<_HandlerEntry<DeclaredIdentifierHandler>>
  _forDeclaredIdentifierHandler = [];

  final List<_HandlerEntry<DeclaredVariablePatternHandler>>
  _forDeclaredVariablePatternHandler = [];

  final List<_HandlerEntry<DelimitedFormalParametersHandler>>
  _forDelimitedFormalParametersHandler = [];

  final List<_HandlerEntry<DirectAssignmentHandler>>
  _forDirectAssignmentHandler = [];

  final List<_HandlerEntry<DoStatementHandler>> _forDoStatementHandler = [];

  final List<_HandlerEntry<DotShorthandConstructorInvocation2Handler>>
  _forDotShorthandConstructorInvocation2Handler = [];

  final List<_HandlerEntry<DotShorthandMethodInvocationHandler>>
  _forDotShorthandMethodInvocationHandler = [];

  final List<_HandlerEntry<DotShorthandNameExpressionHandler>>
  _forDotShorthandNameExpressionHandler = [];

  final List<_HandlerEntry<DottedNameHandler>> _forDottedNameHandler = [];

  final List<_HandlerEntry<DoubleLiteralHandler>> _forDoubleLiteralHandler = [];

  final List<_HandlerEntry<EmptyFunctionBodyHandler>>
  _forEmptyFunctionBodyHandler = [];

  final List<_HandlerEntry<EmptyStatementHandler>> _forEmptyStatementHandler =
      [];

  final List<_HandlerEntry<EnumConstantArgumentsHandler>>
  _forEnumConstantArgumentsHandler = [];

  final List<_HandlerEntry<EnumConstantDeclaration2Handler>>
  _forEnumConstantDeclaration2Handler = [];

  final List<_HandlerEntry<EnumDeclaration2Handler>>
  _forEnumDeclaration2Handler = [];

  final List<_HandlerEntry<ExportDirectiveHandler>> _forExportDirectiveHandler =
      [];

  final List<_HandlerEntry<ExpressionFunctionBodyHandler>>
  _forExpressionFunctionBodyHandler = [];

  final List<_HandlerEntry<ExpressionStatementHandler>>
  _forExpressionStatementHandler = [];

  final List<_HandlerEntry<ExtendsClauseHandler>> _forExtendsClauseHandler = [];

  final List<_HandlerEntry<ExtensionDeclaration2Handler>>
  _forExtensionDeclaration2Handler = [];

  final List<_HandlerEntry<ExtensionOnClauseHandler>>
  _forExtensionOnClauseHandler = [];

  final List<_HandlerEntry<ExtensionOverride2Handler>>
  _forExtensionOverride2Handler = [];

  final List<_HandlerEntry<ExtensionTypeDeclaration2Handler>>
  _forExtensionTypeDeclaration2Handler = [];

  final List<_HandlerEntry<Field2Handler>> _forField2Handler = [];

  final List<_HandlerEntry<FieldFormalParameterHandler>>
  _forFieldFormalParameterHandler = [];

  final List<_HandlerEntry<FieldsDeclarationHandler>>
  _forFieldsDeclarationHandler = [];

  final List<_HandlerEntry<ForEachPartsWithDeclarationHandler>>
  _forForEachPartsWithDeclarationHandler = [];

  final List<_HandlerEntry<ForEachPartsWithIdentifierHandler>>
  _forForEachPartsWithIdentifierHandler = [];

  final List<_HandlerEntry<ForEachPartsWithPatternHandler>>
  _forForEachPartsWithPatternHandler = [];

  final List<_HandlerEntry<ForElementHandler>> _forForElementHandler = [];

  final List<_HandlerEntry<FormalParameterDefaultClauseHandler>>
  _forFormalParameterDefaultClauseHandler = [];

  final List<_HandlerEntry<FormalParameterListHandler>>
  _forFormalParameterListHandler = [];

  final List<_HandlerEntry<ForPartsWithDeclarationsHandler>>
  _forForPartsWithDeclarationsHandler = [];

  final List<_HandlerEntry<ForPartsWithExpressionHandler>>
  _forForPartsWithExpressionHandler = [];

  final List<_HandlerEntry<ForPartsWithPatternHandler>>
  _forForPartsWithPatternHandler = [];

  final List<_HandlerEntry<ForStatementHandler>> _forForStatementHandler = [];

  final List<_HandlerEntry<FunctionExpressionHandler>>
  _forFunctionExpressionHandler = [];

  final List<_HandlerEntry<FunctionInstantiationHandler>>
  _forFunctionInstantiationHandler = [];

  final List<_HandlerEntry<FunctionTypeAlias2Handler>>
  _forFunctionTypeAlias2Handler = [];

  final List<_HandlerEntry<FunctionTypedFormalParameterSuffixHandler>>
  _forFunctionTypedFormalParameterSuffixHandler = [];

  final List<_HandlerEntry<GenericFunctionTypeHandler>>
  _forGenericFunctionTypeHandler = [];

  final List<_HandlerEntry<GenericTypeAlias2Handler>>
  _forGenericTypeAlias2Handler = [];

  final List<_HandlerEntry<GetterDeclarationHandler>>
  _forGetterDeclarationHandler = [];

  final List<_HandlerEntry<GuardedPatternHandler>> _forGuardedPatternHandler =
      [];

  final List<_HandlerEntry<HideCombinatorHandler>> _forHideCombinatorHandler =
      [];

  final List<_HandlerEntry<IfElementHandler>> _forIfElementHandler = [];

  final List<_HandlerEntry<IfNullAssignmentHandler>>
  _forIfNullAssignmentHandler = [];

  final List<_HandlerEntry<IfNullHandler>> _forIfNullHandler = [];

  final List<_HandlerEntry<IfStatementHandler>> _forIfStatementHandler = [];

  final List<_HandlerEntry<ImplementsClauseHandler>>
  _forImplementsClauseHandler = [];

  final List<_HandlerEntry<ImplicitCallTearOffHandler>>
  _forImplicitCallTearOffHandler = [];

  final List<_HandlerEntry<ImplicitFunctionInstantiationHandler>>
  _forImplicitFunctionInstantiationHandler = [];

  final List<_HandlerEntry<ImportDirectiveHandler>> _forImportDirectiveHandler =
      [];

  final List<_HandlerEntry<ImportPrefixedAssignmentTargetHandler>>
  _forImportPrefixedAssignmentTargetHandler = [];

  final List<_HandlerEntry<ImportPrefixedFunctionInvocationHandler>>
  _forImportPrefixedFunctionInvocationHandler = [];

  final List<_HandlerEntry<ImportPrefixedNameExpressionHandler>>
  _forImportPrefixedNameExpressionHandler = [];

  final List<_HandlerEntry<ImportPrefixReferenceHandler>>
  _forImportPrefixReferenceHandler = [];

  final List<_HandlerEntry<InBodyConstructorDeclarationHandler>>
  _forInBodyConstructorDeclarationHandler = [];

  final List<_HandlerEntry<IncrementOrDecrementExpressionHandler>>
  _forIncrementOrDecrementExpressionHandler = [];

  final List<_HandlerEntry<IntegerLiteralHandler>> _forIntegerLiteralHandler =
      [];

  final List<_HandlerEntry<InterpolationExpressionHandler>>
  _forInterpolationExpressionHandler = [];

  final List<_HandlerEntry<InterpolationStringHandler>>
  _forInterpolationStringHandler = [];

  final List<_HandlerEntry<InvalidExpressionAssignmentTargetHandler>>
  _forInvalidExpressionAssignmentTargetHandler = [];

  final List<_HandlerEntry<InvalidExtensionOverrideAssignmentTargetHandler>>
  _forInvalidExtensionOverrideAssignmentTargetHandler = [];

  final List<_HandlerEntry<InvalidExtensionOverrideExpressionHandler>>
  _forInvalidExtensionOverrideExpressionHandler = [];

  final List<_HandlerEntry<InvalidSuperAssignmentTargetHandler>>
  _forInvalidSuperAssignmentTargetHandler = [];

  final List<_HandlerEntry<InvalidSuperExpressionHandler>>
  _forInvalidSuperExpressionHandler = [];

  final List<_HandlerEntry<IsExpressionHandler>> _forIsExpressionHandler = [];

  final List<_HandlerEntry<LabeledStatementHandler>>
  _forLabeledStatementHandler = [];

  final List<_HandlerEntry<LabelHandler>> _forLabelHandler = [];

  final List<_HandlerEntry<LabelReferenceHandler>> _forLabelReferenceHandler =
      [];

  final List<_HandlerEntry<LibraryDirectiveHandler>>
  _forLibraryDirectiveHandler = [];

  final List<_HandlerEntry<ListLiteralHandler>> _forListLiteralHandler = [];

  final List<_HandlerEntry<ListPatternHandler>> _forListPatternHandler = [];

  final List<_HandlerEntry<LocalFunctionDeclarationHandler>>
  _forLocalFunctionDeclarationHandler = [];

  final List<_HandlerEntry<LocalVariableHandler>> _forLocalVariableHandler = [];

  final List<_HandlerEntry<LocalVariablesDeclarationHandler>>
  _forLocalVariablesDeclarationHandler = [];

  final List<_HandlerEntry<LocalVariablesDeclarationStatementHandler>>
  _forLocalVariablesDeclarationStatementHandler = [];

  final List<_HandlerEntry<LogicalAndHandler>> _forLogicalAndHandler = [];

  final List<_HandlerEntry<LogicalAndPatternHandler>>
  _forLogicalAndPatternHandler = [];

  final List<_HandlerEntry<LogicalNotHandler>> _forLogicalNotHandler = [];

  final List<_HandlerEntry<LogicalOrHandler>> _forLogicalOrHandler = [];

  final List<_HandlerEntry<LogicalOrPatternHandler>>
  _forLogicalOrPatternHandler = [];

  final List<_HandlerEntry<MapLiteralEntryHandler>> _forMapLiteralEntryHandler =
      [];

  final List<_HandlerEntry<MapPatternEntryHandler>> _forMapPatternEntryHandler =
      [];

  final List<_HandlerEntry<MapPatternHandler>> _forMapPatternHandler = [];

  final List<_HandlerEntry<MethodDeclaration2Handler>>
  _forMethodDeclaration2Handler = [];

  final List<_HandlerEntry<MixinDeclaration2Handler>>
  _forMixinDeclaration2Handler = [];

  final List<_HandlerEntry<MixinOnClauseHandler>> _forMixinOnClauseHandler = [];

  final List<_HandlerEntry<NamedArgumentHandler>> _forNamedArgumentHandler = [];

  final List<_HandlerEntry<NamedTypeHandler>> _forNamedTypeHandler = [];

  final List<_HandlerEntry<NameWithTypeParametersHandler>>
  _forNameWithTypeParametersHandler = [];

  final List<_HandlerEntry<NativeClauseHandler>> _forNativeClauseHandler = [];

  final List<_HandlerEntry<NativeFunctionBodyHandler>>
  _forNativeFunctionBodyHandler = [];

  final List<_HandlerEntry<NullAssertionExpressionHandler>>
  _forNullAssertionExpressionHandler = [];

  final List<_HandlerEntry<NullAssertPatternHandler>>
  _forNullAssertPatternHandler = [];

  final List<_HandlerEntry<NullAwareElementHandler>>
  _forNullAwareElementHandler = [];

  final List<_HandlerEntry<NullCheckPatternHandler>>
  _forNullCheckPatternHandler = [];

  final List<_HandlerEntry<NullLiteralHandler>> _forNullLiteralHandler = [];

  final List<_HandlerEntry<ObjectPatternHandler>> _forObjectPatternHandler = [];

  final List<_HandlerEntry<OperatorDeclarationHandler>>
  _forOperatorDeclarationHandler = [];

  final List<_HandlerEntry<ParenthesizedExpressionHandler>>
  _forParenthesizedExpressionHandler = [];

  final List<_HandlerEntry<ParenthesizedPatternHandler>>
  _forParenthesizedPatternHandler = [];

  final List<_HandlerEntry<ParsedCascadeNameHandler>>
  _forParsedCascadeNameHandler = [];

  final List<_HandlerEntry<ParsedDotShorthandExpressionHandler>>
  _forParsedDotShorthandExpressionHandler = [];

  final List<_HandlerEntry<ParsedDotShorthandNameHandler>>
  _forParsedDotShorthandNameHandler = [];

  final List<_HandlerEntry<ParsedNameAccessAssignmentTargetHandler>>
  _forParsedNameAccessAssignmentTargetHandler = [];

  final List<_HandlerEntry<ParsedNameAccessHandler>>
  _forParsedNameAccessHandler = [];

  final List<_HandlerEntry<ParsedTypeArgumentsHandler>>
  _forParsedTypeArgumentsHandler = [];

  final List<_HandlerEntry<ParsedUnqualifiedNameHandler>>
  _forParsedUnqualifiedNameHandler = [];

  final List<_HandlerEntry<ParsedValueArgumentsHandler>>
  _forParsedValueArgumentsHandler = [];

  final List<_HandlerEntry<PartDirectiveHandler>> _forPartDirectiveHandler = [];

  final List<_HandlerEntry<PartOfDirectiveHandler>> _forPartOfDirectiveHandler =
      [];

  final List<_HandlerEntry<PatternAssignmentHandler>>
  _forPatternAssignmentHandler = [];

  final List<_HandlerEntry<PatternFieldHandler>> _forPatternFieldHandler = [];

  final List<_HandlerEntry<PatternFieldNameHandler>>
  _forPatternFieldNameHandler = [];

  final List<_HandlerEntry<PatternVariableDeclarationHandler>>
  _forPatternVariableDeclarationHandler = [];

  final List<_HandlerEntry<PatternVariableDeclarationStatementHandler>>
  _forPatternVariableDeclarationStatementHandler = [];

  final List<_HandlerEntry<PrimaryConstructorBody2Handler>>
  _forPrimaryConstructorBody2Handler = [];

  final List<_HandlerEntry<PrimaryConstructorDeclarationHandler>>
  _forPrimaryConstructorDeclarationHandler = [];

  final List<_HandlerEntry<PrimaryConstructorNameHandler>>
  _forPrimaryConstructorNameHandler = [];

  final List<_HandlerEntry<ReceiverIndexAssignmentTargetHandler>>
  _forReceiverIndexAssignmentTargetHandler = [];

  final List<_HandlerEntry<ReceiverIndexExpressionHandler>>
  _forReceiverIndexExpressionHandler = [];

  final List<_HandlerEntry<ReceiverMethodInvocationHandler>>
  _forReceiverMethodInvocationHandler = [];

  final List<_HandlerEntry<ReceiverPropertyAssignmentTargetHandler>>
  _forReceiverPropertyAssignmentTargetHandler = [];

  final List<_HandlerEntry<ReceiverPropertyExtractionHandler>>
  _forReceiverPropertyExtractionHandler = [];

  final List<_HandlerEntry<RecordLiteralHandler>> _forRecordLiteralHandler = [];

  final List<_HandlerEntry<RecordLiteralNamedFieldHandler>>
  _forRecordLiteralNamedFieldHandler = [];

  final List<_HandlerEntry<RecordPatternHandler>> _forRecordPatternHandler = [];

  final List<_HandlerEntry<RecordTypeAnnotationHandler>>
  _forRecordTypeAnnotationHandler = [];

  final List<_HandlerEntry<RecordTypeAnnotationNamedFieldHandler>>
  _forRecordTypeAnnotationNamedFieldHandler = [];

  final List<_HandlerEntry<RecordTypeAnnotationNamedFieldsHandler>>
  _forRecordTypeAnnotationNamedFieldsHandler = [];

  final List<_HandlerEntry<RecordTypeAnnotationPositionalFieldHandler>>
  _forRecordTypeAnnotationPositionalFieldHandler = [];

  final List<_HandlerEntry<RedirectingConstructorInvocationHandler>>
  _forRedirectingConstructorInvocationHandler = [];

  final List<_HandlerEntry<RegularFormalParameterHandler>>
  _forRegularFormalParameterHandler = [];

  final List<_HandlerEntry<RelationalPatternHandler>>
  _forRelationalPatternHandler = [];

  final List<_HandlerEntry<RestPatternElementHandler>>
  _forRestPatternElementHandler = [];

  final List<_HandlerEntry<RethrowExpressionHandler>>
  _forRethrowExpressionHandler = [];

  final List<_HandlerEntry<ReturnStatementHandler>> _forReturnStatementHandler =
      [];

  final List<_HandlerEntry<ScriptTagHandler>> _forScriptTagHandler = [];

  final List<_HandlerEntry<SemicolonEnumDeclarationBodyHandler>>
  _forSemicolonEnumDeclarationBodyHandler = [];

  final List<_HandlerEntry<SemicolonInstanceDeclarationBodyHandler>>
  _forSemicolonInstanceDeclarationBodyHandler = [];

  final List<_HandlerEntry<SetOrMapLiteralHandler>> _forSetOrMapLiteralHandler =
      [];

  final List<_HandlerEntry<SetterDeclarationHandler>>
  _forSetterDeclarationHandler = [];

  final List<_HandlerEntry<ShowCombinatorHandler>> _forShowCombinatorHandler =
      [];

  final List<_HandlerEntry<SimpleStringLiteralHandler>>
  _forSimpleStringLiteralHandler = [];

  final List<_HandlerEntry<SpreadElementHandler>> _forSpreadElementHandler = [];

  final List<_HandlerEntry<StaticQualifierHandler>> _forStaticQualifierHandler =
      [];

  final List<_HandlerEntry<StringInterpolationHandler>>
  _forStringInterpolationHandler = [];

  final List<_HandlerEntry<SuperConstructorInvocationHandler>>
  _forSuperConstructorInvocationHandler = [];

  final List<_HandlerEntry<SuperFormalParameterHandler>>
  _forSuperFormalParameterHandler = [];

  final List<_HandlerEntry<SuperReferenceHandler>> _forSuperReferenceHandler =
      [];

  final List<_HandlerEntry<SwitchCaseHandler>> _forSwitchCaseHandler = [];

  final List<_HandlerEntry<SwitchDefaultHandler>> _forSwitchDefaultHandler = [];

  final List<_HandlerEntry<SwitchExpressionCaseHandler>>
  _forSwitchExpressionCaseHandler = [];

  final List<_HandlerEntry<SwitchExpressionHandler>>
  _forSwitchExpressionHandler = [];

  final List<_HandlerEntry<SwitchPatternCaseHandler>>
  _forSwitchPatternCaseHandler = [];

  final List<_HandlerEntry<SwitchStatementHandler>> _forSwitchStatementHandler =
      [];

  final List<_HandlerEntry<SymbolLiteralHandler>> _forSymbolLiteralHandler = [];

  final List<_HandlerEntry<ThisExpressionHandler>> _forThisExpressionHandler =
      [];

  final List<_HandlerEntry<ThrowExpressionHandler>> _forThrowExpressionHandler =
      [];

  final List<_HandlerEntry<TopLevelFunctionDeclarationHandler>>
  _forTopLevelFunctionDeclarationHandler = [];

  final List<_HandlerEntry<TopLevelGetterDeclarationHandler>>
  _forTopLevelGetterDeclarationHandler = [];

  final List<_HandlerEntry<TopLevelSetterDeclarationHandler>>
  _forTopLevelSetterDeclarationHandler = [];

  final List<_HandlerEntry<TopLevelVariable2Handler>>
  _forTopLevelVariable2Handler = [];

  final List<_HandlerEntry<TopLevelVariablesDeclarationHandler>>
  _forTopLevelVariablesDeclarationHandler = [];

  final List<_HandlerEntry<TryStatementHandler>> _forTryStatementHandler = [];

  final List<_HandlerEntry<TypeArgumentListHandler>>
  _forTypeArgumentListHandler = [];

  final List<_HandlerEntry<TypeLiteralHandler>> _forTypeLiteralHandler = [];

  final List<_HandlerEntry<TypeParameterHandler>> _forTypeParameterHandler = [];

  final List<_HandlerEntry<TypeParameterListHandler>>
  _forTypeParameterListHandler = [];

  final List<_HandlerEntry<TypeQualifiedConstructorInvocationHandler>>
  _forTypeQualifiedConstructorInvocationHandler = [];

  final List<_HandlerEntry<UnaryOperatorInvocationHandler>>
  _forUnaryOperatorInvocationHandler = [];

  final List<_HandlerEntry<UnqualifiedFunctionInvocationHandler>>
  _forUnqualifiedFunctionInvocationHandler = [];

  final List<_HandlerEntry<UnqualifiedNameAssignmentTargetHandler>>
  _forUnqualifiedNameAssignmentTargetHandler = [];

  final List<_HandlerEntry<UnqualifiedNameExpressionHandler>>
  _forUnqualifiedNameExpressionHandler = [];

  final List<_HandlerEntry<WhenClauseHandler>> _forWhenClauseHandler = [];

  final List<_HandlerEntry<WhileStatementHandler>> _forWhileStatementHandler =
      [];

  final List<_HandlerEntry<WildcardPatternHandler>> _forWildcardPatternHandler =
      [];

  final List<_HandlerEntry<WithClauseHandler>> _forWithClauseHandler = [];

  final List<_HandlerEntry<YieldStatementHandler>> _forYieldStatementHandler =
      [];

  final List<_HandlerEntry<AssertionHandler>> _forAssertionHandler = [];

  final List<_HandlerEntry<AssignmentExpression2Handler>>
  _forAssignmentExpression2Handler = [];

  final List<_HandlerEntry<AssignmentTargetHandler>>
  _forAssignmentTargetHandler = [];

  final List<_HandlerEntry<CombinatorHandler>> _forCombinatorHandler = [];
  final List<_HandlerEntry<ConstructorDeclaration2Handler>>
  _forConstructorDeclaration2Handler = [];
  final List<_HandlerEntry<ConstructorInvocationHandler>>
  _forConstructorInvocationHandler = [];
  final List<_HandlerEntry<DeclaredVariableHandler>>
  _forDeclaredVariableHandler = [];
  final List<_HandlerEntry<ForLoopHandler>> _forForLoopHandler = [];
  final List<_HandlerEntry<FormalParameterHandler>> _forFormalParameterHandler =
      [];
  final List<_HandlerEntry<FunctionInvocationHandler>>
  _forFunctionInvocationHandler = [];
  final List<_HandlerEntry<FunctionOrPropertyAccessorDeclarationHandler>>
  _forFunctionOrPropertyAccessorDeclarationHandler = [];
  final List<_HandlerEntry<IndexAssignmentTargetHandler>>
  _forIndexAssignmentTargetHandler = [];
  final List<_HandlerEntry<IndexExpression2Handler>>
  _forIndexExpression2Handler = [];
  final List<_HandlerEntry<MemberFunctionOrPropertyAccessorDeclarationHandler>>
  _forMemberFunctionOrPropertyAccessorDeclarationHandler = [];
  final List<_HandlerEntry<NameExpressionHandler>> _forNameExpressionHandler =
      [];
  final List<_HandlerEntry<NamedAssignmentTargetHandler>>
  _forNamedAssignmentTargetHandler = [];
  final List<_HandlerEntry<NamedFunctionInvocationHandler>>
  _forNamedFunctionInvocationHandler = [];
  final List<_HandlerEntry<NamespaceDirectiveHandler>>
  _forNamespaceDirectiveHandler = [];
  final List<_HandlerEntry<NonLocalVariablesDeclarationHandler>>
  _forNonLocalVariablesDeclarationHandler = [];
  final List<_HandlerEntry<PropertyAssignmentTargetHandler>>
  _forPropertyAssignmentTargetHandler = [];
  final List<_HandlerEntry<PropertyExtractionHandler>>
  _forPropertyExtractionHandler = [];
  final List<_HandlerEntry<SingleStringLiteralHandler>>
  _forSingleStringLiteralHandler = [];
  final List<
    _HandlerEntry<TopLevelFunctionOrPropertyAccessorDeclarationHandler>
  >
  _forTopLevelFunctionOrPropertyAccessorDeclarationHandler = [];
  final List<_HandlerEntry<TypedLiteralHandler>> _forTypedLiteralHandler = [];
  final List<_HandlerEntry<VariablesDeclarationHandler>>
  _forVariablesDeclarationHandler = [];
  new({required this._enableTiming});
  bool get hasNodeProcessors => _hasNodeProcessors;
  @override
  void addAdjacentStrings(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forAdjacentStrings.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAnnotation(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forAnnotation.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAnonymousBlockBody(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forAnonymousBlockBody.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAnonymousExpressionBody(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forAnonymousExpressionBody.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addAnonymousMethodInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forAnonymousMethodInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addArgumentList(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forArgumentList.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAsExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forAsExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAssertInitializer(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forAssertInitializer.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAssertStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forAssertStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addAssignedVariablePattern(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forAssignedVariablePattern.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addAwaitExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forAwaitExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBinaryOperatorInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forBinaryOperatorInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addBlock(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forBlock.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBlockEnumDeclarationBody(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forBlockEnumDeclarationBody.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addBlockFunctionBody(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forBlockFunctionBody.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBlockInstanceDeclarationBody(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forBlockInstanceDeclarationBody.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addBooleanLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forBooleanLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addBreakStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forBreakStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCallInvocation(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCallInvocation.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCascadeExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCascadeExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCascadeIndexAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forCascadeIndexAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addCascadeIndexExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forCascadeIndexExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addCascadeMethodInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forCascadeMethodInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addCascadePropertyAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forCascadePropertyAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addCascadePropertyExtraction(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forCascadePropertyExtraction.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addCascadeSection(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCascadeSection.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCaseClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCaseClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCastPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCastPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCatchClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCatchClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCatchClauseParameter(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCatchClauseParameter.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addClassDeclaration2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forClassDeclaration2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addClassTypeAlias2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forClassTypeAlias2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCombinatorName(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCombinatorName.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addComment(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forComment.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCommentReference(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCommentReference.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCommentReferenceComponent(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forCommentReferenceComponent.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addCommentReferenceTypeArgumentList(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forCommentReferenceTypeArgumentList.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addCompilationUnit(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCompilationUnit.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addCompoundAssignment(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forCompoundAssignment.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConditionalExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forConditionalExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addConfiguration(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forConfiguration.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConstantPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forConstantPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConstructorFieldInitializer(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forConstructorFieldInitializer.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addConstructorQualifier(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forConstructorQualifier.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addConstructorReference2(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forConstructorReference2.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addConstructorSelector(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forConstructorSelector.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addConstructorTearOff(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forConstructorTearOff.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addContinueStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forContinueStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDeclaredIdentifier(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forDeclaredIdentifier.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDeclaredVariablePattern(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forDeclaredVariablePattern.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDelimitedFormalParameters(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forDelimitedFormalParameters.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDirectAssignment(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forDirectAssignment.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDoStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forDoStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDotShorthandConstructorInvocation2(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forDotShorthandConstructorInvocation2.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDotShorthandMethodInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forDotShorthandMethodInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDotShorthandNameExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forDotShorthandNameExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addDottedName(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forDottedName.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addDoubleLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forDoubleLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addEmptyFunctionBody(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forEmptyFunctionBody.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addEmptyStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forEmptyStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addEnumConstantArguments(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forEnumConstantArguments.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addEnumConstantDeclaration2(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forEnumConstantDeclaration2.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addEnumDeclaration2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forEnumDeclaration2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExportDirective(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forExportDirective.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExpressionFunctionBody(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forExpressionFunctionBody.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addExpressionStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forExpressionStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtendsClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forExtendsClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtensionDeclaration2(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forExtensionDeclaration2.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addExtensionOnClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forExtensionOnClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtensionOverride2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forExtensionOverride2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addExtensionTypeDeclaration2(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forExtensionTypeDeclaration2.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addField2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forField2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFieldFormalParameter(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forFieldFormalParameter.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addFieldsDeclaration(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forFieldsDeclaration.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addForEachPartsWithDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forForEachPartsWithDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForEachPartsWithIdentifier(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forForEachPartsWithIdentifier.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForEachPartsWithPattern(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forForEachPartsWithPattern.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForElement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forForElement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFormalParameterDefaultClause(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forFormalParameterDefaultClause.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addFormalParameterList(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forFormalParameterList.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addForPartsWithDeclarations(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forForPartsWithDeclarations.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForPartsWithExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forForPartsWithExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addForPartsWithPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forForPartsWithPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addForStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forForStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFunctionExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forFunctionExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFunctionInstantiation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forFunctionInstantiation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addFunctionTypeAlias2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forFunctionTypeAlias2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addFunctionTypedFormalParameterSuffix(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forFunctionTypedFormalParameterSuffix.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addGenericFunctionType(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forGenericFunctionType.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addGenericTypeAlias2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forGenericTypeAlias2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addGetterDeclaration(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forGetterDeclaration.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addGuardedPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forGuardedPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  /// Subscribes [handler], created by [rule], to the nodes and events of the
  /// handler interfaces that it implements.
  void addHandler(AbstractAnalysisRule rule, RuleHandler handler) {
    var indexes = _handlerIndexes[handler.runtimeType] ??=
        _computeHandlerIndexes(handler);
    var timer = _getTimer(rule);
    // Not `for-in`: it allocates an iterator for every handler.
    for (var i = 0; i < indexes.length; i++) {
      switch (indexes[i]) {
        case 0:
          _hasNodeProcessors = true;
          _forAdjacentStringsHandler.add(
            _HandlerEntry(rule, timer, handler as AdjacentStringsHandler),
          );
        case 1:
          _hasNodeProcessors = true;
          _forAnnotationHandler.add(
            _HandlerEntry(rule, timer, handler as AnnotationHandler),
          );
        case 2:
          _hasNodeProcessors = true;
          _forAnonymousBlockBodyHandler.add(
            _HandlerEntry(rule, timer, handler as AnonymousBlockBodyHandler),
          );
        case 3:
          _hasNodeProcessors = true;
          _forAnonymousExpressionBodyHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as AnonymousExpressionBodyHandler,
            ),
          );
        case 4:
          _hasNodeProcessors = true;
          _forAnonymousMethodInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as AnonymousMethodInvocationHandler,
            ),
          );
        case 5:
          _hasNodeProcessors = true;
          _forArgumentListHandler.add(
            _HandlerEntry(rule, timer, handler as ArgumentListHandler),
          );
        case 6:
          _hasNodeProcessors = true;
          _forAsExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as AsExpressionHandler),
          );
        case 7:
          _hasNodeProcessors = true;
          _forAssertInitializerHandler.add(
            _HandlerEntry(rule, timer, handler as AssertInitializerHandler),
          );
        case 8:
          _hasNodeProcessors = true;
          _forAssertStatementHandler.add(
            _HandlerEntry(rule, timer, handler as AssertStatementHandler),
          );
        case 9:
          _hasNodeProcessors = true;
          _forAssignedVariablePatternHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as AssignedVariablePatternHandler,
            ),
          );
        case 10:
          _hasNodeProcessors = true;
          _forAwaitExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as AwaitExpressionHandler),
          );
        case 11:
          _hasNodeProcessors = true;
          _forBinaryOperatorInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as BinaryOperatorInvocationHandler,
            ),
          );
        case 12:
          _hasNodeProcessors = true;
          _forBlockEnumDeclarationBodyHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as BlockEnumDeclarationBodyHandler,
            ),
          );
        case 13:
          _hasNodeProcessors = true;
          _forBlockFunctionBodyHandler.add(
            _HandlerEntry(rule, timer, handler as BlockFunctionBodyHandler),
          );
        case 14:
          _hasNodeProcessors = true;
          _forBlockHandler.add(
            _HandlerEntry(rule, timer, handler as BlockHandler),
          );
        case 15:
          _hasNodeProcessors = true;
          _forBlockInstanceDeclarationBodyHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as BlockInstanceDeclarationBodyHandler,
            ),
          );
        case 16:
          _hasNodeProcessors = true;
          _forBooleanLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as BooleanLiteralHandler),
          );
        case 17:
          _hasNodeProcessors = true;
          _forBreakStatementHandler.add(
            _HandlerEntry(rule, timer, handler as BreakStatementHandler),
          );
        case 18:
          _hasNodeProcessors = true;
          _forCallInvocationHandler.add(
            _HandlerEntry(rule, timer, handler as CallInvocationHandler),
          );
        case 19:
          _hasNodeProcessors = true;
          _forCascadeExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as CascadeExpressionHandler),
          );
        case 20:
          _hasNodeProcessors = true;
          _forCascadeIndexAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as CascadeIndexAssignmentTargetHandler,
            ),
          );
        case 21:
          _hasNodeProcessors = true;
          _forCascadeIndexExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as CascadeIndexExpressionHandler,
            ),
          );
        case 22:
          _hasNodeProcessors = true;
          _forCascadeMethodInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as CascadeMethodInvocationHandler,
            ),
          );
        case 23:
          _hasNodeProcessors = true;
          _forCascadePropertyAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as CascadePropertyAssignmentTargetHandler,
            ),
          );
        case 24:
          _hasNodeProcessors = true;
          _forCascadePropertyExtractionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as CascadePropertyExtractionHandler,
            ),
          );
        case 25:
          _hasNodeProcessors = true;
          _forCascadeSectionHandler.add(
            _HandlerEntry(rule, timer, handler as CascadeSectionHandler),
          );
        case 26:
          _hasNodeProcessors = true;
          _forCaseClauseHandler.add(
            _HandlerEntry(rule, timer, handler as CaseClauseHandler),
          );
        case 27:
          _hasNodeProcessors = true;
          _forCastPatternHandler.add(
            _HandlerEntry(rule, timer, handler as CastPatternHandler),
          );
        case 28:
          _hasNodeProcessors = true;
          _forCatchClauseHandler.add(
            _HandlerEntry(rule, timer, handler as CatchClauseHandler),
          );
        case 29:
          _hasNodeProcessors = true;
          _forCatchClauseParameterHandler.add(
            _HandlerEntry(rule, timer, handler as CatchClauseParameterHandler),
          );
        case 30:
          _hasNodeProcessors = true;
          _forClassDeclaration2Handler.add(
            _HandlerEntry(rule, timer, handler as ClassDeclaration2Handler),
          );
        case 31:
          _hasNodeProcessors = true;
          _forClassTypeAlias2Handler.add(
            _HandlerEntry(rule, timer, handler as ClassTypeAlias2Handler),
          );
        case 32:
          _hasNodeProcessors = true;
          _forCombinatorNameHandler.add(
            _HandlerEntry(rule, timer, handler as CombinatorNameHandler),
          );
        case 33:
          _hasNodeProcessors = true;
          _forCommentHandler.add(
            _HandlerEntry(rule, timer, handler as CommentHandler),
          );
        case 34:
          _hasNodeProcessors = true;
          _forCommentReferenceComponentHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as CommentReferenceComponentHandler,
            ),
          );
        case 35:
          _hasNodeProcessors = true;
          _forCommentReferenceHandler.add(
            _HandlerEntry(rule, timer, handler as CommentReferenceHandler),
          );
        case 36:
          _hasNodeProcessors = true;
          _forCommentReferenceTypeArgumentListHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as CommentReferenceTypeArgumentListHandler,
            ),
          );
        case 37:
          _hasNodeProcessors = true;
          _forCompilationUnitHandler.add(
            _HandlerEntry(rule, timer, handler as CompilationUnitHandler),
          );
        case 38:
          _hasNodeProcessors = true;
          _forCompoundAssignmentHandler.add(
            _HandlerEntry(rule, timer, handler as CompoundAssignmentHandler),
          );
        case 39:
          _hasNodeProcessors = true;
          _forConditionalExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as ConditionalExpressionHandler),
          );
        case 40:
          _hasNodeProcessors = true;
          _forConfigurationHandler.add(
            _HandlerEntry(rule, timer, handler as ConfigurationHandler),
          );
        case 41:
          _hasNodeProcessors = true;
          _forConstantPatternHandler.add(
            _HandlerEntry(rule, timer, handler as ConstantPatternHandler),
          );
        case 42:
          _hasNodeProcessors = true;
          _forConstructorFieldInitializerHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ConstructorFieldInitializerHandler,
            ),
          );
        case 43:
          _hasNodeProcessors = true;
          _forConstructorQualifierHandler.add(
            _HandlerEntry(rule, timer, handler as ConstructorQualifierHandler),
          );
        case 44:
          _hasNodeProcessors = true;
          _forConstructorReference2Handler.add(
            _HandlerEntry(rule, timer, handler as ConstructorReference2Handler),
          );
        case 45:
          _hasNodeProcessors = true;
          _forConstructorSelectorHandler.add(
            _HandlerEntry(rule, timer, handler as ConstructorSelectorHandler),
          );
        case 46:
          _hasNodeProcessors = true;
          _forConstructorTearOffHandler.add(
            _HandlerEntry(rule, timer, handler as ConstructorTearOffHandler),
          );
        case 47:
          _hasNodeProcessors = true;
          _forContinueStatementHandler.add(
            _HandlerEntry(rule, timer, handler as ContinueStatementHandler),
          );
        case 48:
          _hasNodeProcessors = true;
          _forDeclaredIdentifierHandler.add(
            _HandlerEntry(rule, timer, handler as DeclaredIdentifierHandler),
          );
        case 49:
          _hasNodeProcessors = true;
          _forDeclaredVariablePatternHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as DeclaredVariablePatternHandler,
            ),
          );
        case 50:
          _hasNodeProcessors = true;
          _forDelimitedFormalParametersHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as DelimitedFormalParametersHandler,
            ),
          );
        case 51:
          _hasNodeProcessors = true;
          _forDirectAssignmentHandler.add(
            _HandlerEntry(rule, timer, handler as DirectAssignmentHandler),
          );
        case 52:
          _hasNodeProcessors = true;
          _forDoStatementHandler.add(
            _HandlerEntry(rule, timer, handler as DoStatementHandler),
          );
        case 53:
          _hasNodeProcessors = true;
          _forDotShorthandConstructorInvocation2Handler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as DotShorthandConstructorInvocation2Handler,
            ),
          );
        case 54:
          _hasNodeProcessors = true;
          _forDotShorthandMethodInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as DotShorthandMethodInvocationHandler,
            ),
          );
        case 55:
          _hasNodeProcessors = true;
          _forDotShorthandNameExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as DotShorthandNameExpressionHandler,
            ),
          );
        case 56:
          _hasNodeProcessors = true;
          _forDottedNameHandler.add(
            _HandlerEntry(rule, timer, handler as DottedNameHandler),
          );
        case 57:
          _hasNodeProcessors = true;
          _forDoubleLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as DoubleLiteralHandler),
          );
        case 58:
          _hasNodeProcessors = true;
          _forEmptyFunctionBodyHandler.add(
            _HandlerEntry(rule, timer, handler as EmptyFunctionBodyHandler),
          );
        case 59:
          _hasNodeProcessors = true;
          _forEmptyStatementHandler.add(
            _HandlerEntry(rule, timer, handler as EmptyStatementHandler),
          );
        case 60:
          _hasNodeProcessors = true;
          _forEnumConstantArgumentsHandler.add(
            _HandlerEntry(rule, timer, handler as EnumConstantArgumentsHandler),
          );
        case 61:
          _hasNodeProcessors = true;
          _forEnumConstantDeclaration2Handler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as EnumConstantDeclaration2Handler,
            ),
          );
        case 62:
          _hasNodeProcessors = true;
          _forEnumDeclaration2Handler.add(
            _HandlerEntry(rule, timer, handler as EnumDeclaration2Handler),
          );
        case 63:
          _hasNodeProcessors = true;
          _forExportDirectiveHandler.add(
            _HandlerEntry(rule, timer, handler as ExportDirectiveHandler),
          );
        case 64:
          _hasNodeProcessors = true;
          _forExpressionFunctionBodyHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ExpressionFunctionBodyHandler,
            ),
          );
        case 65:
          _hasNodeProcessors = true;
          _forExpressionStatementHandler.add(
            _HandlerEntry(rule, timer, handler as ExpressionStatementHandler),
          );
        case 66:
          _hasNodeProcessors = true;
          _forExtendsClauseHandler.add(
            _HandlerEntry(rule, timer, handler as ExtendsClauseHandler),
          );
        case 67:
          _hasNodeProcessors = true;
          _forExtensionDeclaration2Handler.add(
            _HandlerEntry(rule, timer, handler as ExtensionDeclaration2Handler),
          );
        case 68:
          _hasNodeProcessors = true;
          _forExtensionOnClauseHandler.add(
            _HandlerEntry(rule, timer, handler as ExtensionOnClauseHandler),
          );
        case 69:
          _hasNodeProcessors = true;
          _forExtensionOverride2Handler.add(
            _HandlerEntry(rule, timer, handler as ExtensionOverride2Handler),
          );
        case 70:
          _hasNodeProcessors = true;
          _forExtensionTypeDeclaration2Handler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ExtensionTypeDeclaration2Handler,
            ),
          );
        case 71:
          _hasNodeProcessors = true;
          _forField2Handler.add(
            _HandlerEntry(rule, timer, handler as Field2Handler),
          );
        case 72:
          _hasNodeProcessors = true;
          _forFieldFormalParameterHandler.add(
            _HandlerEntry(rule, timer, handler as FieldFormalParameterHandler),
          );
        case 73:
          _hasNodeProcessors = true;
          _forFieldsDeclarationHandler.add(
            _HandlerEntry(rule, timer, handler as FieldsDeclarationHandler),
          );
        case 74:
          _hasNodeProcessors = true;
          _forForEachPartsWithDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ForEachPartsWithDeclarationHandler,
            ),
          );
        case 75:
          _hasNodeProcessors = true;
          _forForEachPartsWithIdentifierHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ForEachPartsWithIdentifierHandler,
            ),
          );
        case 76:
          _hasNodeProcessors = true;
          _forForEachPartsWithPatternHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ForEachPartsWithPatternHandler,
            ),
          );
        case 77:
          _hasNodeProcessors = true;
          _forForElementHandler.add(
            _HandlerEntry(rule, timer, handler as ForElementHandler),
          );
        case 78:
          _hasNodeProcessors = true;
          _forFormalParameterDefaultClauseHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as FormalParameterDefaultClauseHandler,
            ),
          );
        case 79:
          _hasNodeProcessors = true;
          _forFormalParameterListHandler.add(
            _HandlerEntry(rule, timer, handler as FormalParameterListHandler),
          );
        case 80:
          _hasNodeProcessors = true;
          _forForPartsWithDeclarationsHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ForPartsWithDeclarationsHandler,
            ),
          );
        case 81:
          _hasNodeProcessors = true;
          _forForPartsWithExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ForPartsWithExpressionHandler,
            ),
          );
        case 82:
          _hasNodeProcessors = true;
          _forForPartsWithPatternHandler.add(
            _HandlerEntry(rule, timer, handler as ForPartsWithPatternHandler),
          );
        case 83:
          _hasNodeProcessors = true;
          _forForStatementHandler.add(
            _HandlerEntry(rule, timer, handler as ForStatementHandler),
          );
        case 84:
          _hasNodeProcessors = true;
          _forFunctionExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as FunctionExpressionHandler),
          );
        case 85:
          _hasNodeProcessors = true;
          _forFunctionInstantiationHandler.add(
            _HandlerEntry(rule, timer, handler as FunctionInstantiationHandler),
          );
        case 86:
          _hasNodeProcessors = true;
          _forFunctionTypeAlias2Handler.add(
            _HandlerEntry(rule, timer, handler as FunctionTypeAlias2Handler),
          );
        case 87:
          _hasNodeProcessors = true;
          _forFunctionTypedFormalParameterSuffixHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as FunctionTypedFormalParameterSuffixHandler,
            ),
          );
        case 88:
          _hasNodeProcessors = true;
          _forGenericFunctionTypeHandler.add(
            _HandlerEntry(rule, timer, handler as GenericFunctionTypeHandler),
          );
        case 89:
          _hasNodeProcessors = true;
          _forGenericTypeAlias2Handler.add(
            _HandlerEntry(rule, timer, handler as GenericTypeAlias2Handler),
          );
        case 90:
          _hasNodeProcessors = true;
          _forGetterDeclarationHandler.add(
            _HandlerEntry(rule, timer, handler as GetterDeclarationHandler),
          );
        case 91:
          _hasNodeProcessors = true;
          _forGuardedPatternHandler.add(
            _HandlerEntry(rule, timer, handler as GuardedPatternHandler),
          );
        case 92:
          _hasNodeProcessors = true;
          _forHideCombinatorHandler.add(
            _HandlerEntry(rule, timer, handler as HideCombinatorHandler),
          );
        case 93:
          _hasNodeProcessors = true;
          _forIfElementHandler.add(
            _HandlerEntry(rule, timer, handler as IfElementHandler),
          );
        case 94:
          _hasNodeProcessors = true;
          _forIfNullAssignmentHandler.add(
            _HandlerEntry(rule, timer, handler as IfNullAssignmentHandler),
          );
        case 95:
          _hasNodeProcessors = true;
          _forIfNullHandler.add(
            _HandlerEntry(rule, timer, handler as IfNullHandler),
          );
        case 96:
          _hasNodeProcessors = true;
          _forIfStatementHandler.add(
            _HandlerEntry(rule, timer, handler as IfStatementHandler),
          );
        case 97:
          _hasNodeProcessors = true;
          _forImplementsClauseHandler.add(
            _HandlerEntry(rule, timer, handler as ImplementsClauseHandler),
          );
        case 98:
          _hasNodeProcessors = true;
          _forImplicitCallTearOffHandler.add(
            _HandlerEntry(rule, timer, handler as ImplicitCallTearOffHandler),
          );
        case 99:
          _hasNodeProcessors = true;
          _forImplicitFunctionInstantiationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ImplicitFunctionInstantiationHandler,
            ),
          );
        case 100:
          _hasNodeProcessors = true;
          _forImportDirectiveHandler.add(
            _HandlerEntry(rule, timer, handler as ImportDirectiveHandler),
          );
        case 101:
          _hasNodeProcessors = true;
          _forImportPrefixedAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ImportPrefixedAssignmentTargetHandler,
            ),
          );
        case 102:
          _hasNodeProcessors = true;
          _forImportPrefixedFunctionInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ImportPrefixedFunctionInvocationHandler,
            ),
          );
        case 103:
          _hasNodeProcessors = true;
          _forImportPrefixedNameExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ImportPrefixedNameExpressionHandler,
            ),
          );
        case 104:
          _hasNodeProcessors = true;
          _forImportPrefixReferenceHandler.add(
            _HandlerEntry(rule, timer, handler as ImportPrefixReferenceHandler),
          );
        case 105:
          _hasNodeProcessors = true;
          _forInBodyConstructorDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as InBodyConstructorDeclarationHandler,
            ),
          );
        case 106:
          _hasNodeProcessors = true;
          _forIncrementOrDecrementExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as IncrementOrDecrementExpressionHandler,
            ),
          );
        case 107:
          _hasNodeProcessors = true;
          _forIntegerLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as IntegerLiteralHandler),
          );
        case 108:
          _hasNodeProcessors = true;
          _forInterpolationExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as InterpolationExpressionHandler,
            ),
          );
        case 109:
          _hasNodeProcessors = true;
          _forInterpolationStringHandler.add(
            _HandlerEntry(rule, timer, handler as InterpolationStringHandler),
          );
        case 110:
          _hasNodeProcessors = true;
          _forInvalidExpressionAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as InvalidExpressionAssignmentTargetHandler,
            ),
          );
        case 111:
          _hasNodeProcessors = true;
          _forInvalidExtensionOverrideAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as InvalidExtensionOverrideAssignmentTargetHandler,
            ),
          );
        case 112:
          _hasNodeProcessors = true;
          _forInvalidExtensionOverrideExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as InvalidExtensionOverrideExpressionHandler,
            ),
          );
        case 113:
          _hasNodeProcessors = true;
          _forInvalidSuperAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as InvalidSuperAssignmentTargetHandler,
            ),
          );
        case 114:
          _hasNodeProcessors = true;
          _forInvalidSuperExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as InvalidSuperExpressionHandler,
            ),
          );
        case 115:
          _hasNodeProcessors = true;
          _forIsExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as IsExpressionHandler),
          );
        case 116:
          _hasNodeProcessors = true;
          _forLabeledStatementHandler.add(
            _HandlerEntry(rule, timer, handler as LabeledStatementHandler),
          );
        case 117:
          _hasNodeProcessors = true;
          _forLabelHandler.add(
            _HandlerEntry(rule, timer, handler as LabelHandler),
          );
        case 118:
          _hasNodeProcessors = true;
          _forLabelReferenceHandler.add(
            _HandlerEntry(rule, timer, handler as LabelReferenceHandler),
          );
        case 119:
          _hasNodeProcessors = true;
          _forLibraryDirectiveHandler.add(
            _HandlerEntry(rule, timer, handler as LibraryDirectiveHandler),
          );
        case 120:
          _hasNodeProcessors = true;
          _forListLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as ListLiteralHandler),
          );
        case 121:
          _hasNodeProcessors = true;
          _forListPatternHandler.add(
            _HandlerEntry(rule, timer, handler as ListPatternHandler),
          );
        case 122:
          _hasNodeProcessors = true;
          _forLocalFunctionDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as LocalFunctionDeclarationHandler,
            ),
          );
        case 123:
          _hasNodeProcessors = true;
          _forLocalVariableHandler.add(
            _HandlerEntry(rule, timer, handler as LocalVariableHandler),
          );
        case 124:
          _hasNodeProcessors = true;
          _forLocalVariablesDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as LocalVariablesDeclarationHandler,
            ),
          );
        case 125:
          _hasNodeProcessors = true;
          _forLocalVariablesDeclarationStatementHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as LocalVariablesDeclarationStatementHandler,
            ),
          );
        case 126:
          _hasNodeProcessors = true;
          _forLogicalAndHandler.add(
            _HandlerEntry(rule, timer, handler as LogicalAndHandler),
          );
        case 127:
          _hasNodeProcessors = true;
          _forLogicalAndPatternHandler.add(
            _HandlerEntry(rule, timer, handler as LogicalAndPatternHandler),
          );
        case 128:
          _hasNodeProcessors = true;
          _forLogicalNotHandler.add(
            _HandlerEntry(rule, timer, handler as LogicalNotHandler),
          );
        case 129:
          _hasNodeProcessors = true;
          _forLogicalOrHandler.add(
            _HandlerEntry(rule, timer, handler as LogicalOrHandler),
          );
        case 130:
          _hasNodeProcessors = true;
          _forLogicalOrPatternHandler.add(
            _HandlerEntry(rule, timer, handler as LogicalOrPatternHandler),
          );
        case 131:
          _hasNodeProcessors = true;
          _forMapLiteralEntryHandler.add(
            _HandlerEntry(rule, timer, handler as MapLiteralEntryHandler),
          );
        case 132:
          _hasNodeProcessors = true;
          _forMapPatternEntryHandler.add(
            _HandlerEntry(rule, timer, handler as MapPatternEntryHandler),
          );
        case 133:
          _hasNodeProcessors = true;
          _forMapPatternHandler.add(
            _HandlerEntry(rule, timer, handler as MapPatternHandler),
          );
        case 134:
          _hasNodeProcessors = true;
          _forMethodDeclaration2Handler.add(
            _HandlerEntry(rule, timer, handler as MethodDeclaration2Handler),
          );
        case 135:
          _hasNodeProcessors = true;
          _forMixinDeclaration2Handler.add(
            _HandlerEntry(rule, timer, handler as MixinDeclaration2Handler),
          );
        case 136:
          _hasNodeProcessors = true;
          _forMixinOnClauseHandler.add(
            _HandlerEntry(rule, timer, handler as MixinOnClauseHandler),
          );
        case 137:
          _hasNodeProcessors = true;
          _forNamedArgumentHandler.add(
            _HandlerEntry(rule, timer, handler as NamedArgumentHandler),
          );
        case 138:
          _hasNodeProcessors = true;
          _forNamedTypeHandler.add(
            _HandlerEntry(rule, timer, handler as NamedTypeHandler),
          );
        case 139:
          _hasNodeProcessors = true;
          _forNameWithTypeParametersHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as NameWithTypeParametersHandler,
            ),
          );
        case 140:
          _hasNodeProcessors = true;
          _forNativeClauseHandler.add(
            _HandlerEntry(rule, timer, handler as NativeClauseHandler),
          );
        case 141:
          _hasNodeProcessors = true;
          _forNativeFunctionBodyHandler.add(
            _HandlerEntry(rule, timer, handler as NativeFunctionBodyHandler),
          );
        case 142:
          _hasNodeProcessors = true;
          _forNullAssertionExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as NullAssertionExpressionHandler,
            ),
          );
        case 143:
          _hasNodeProcessors = true;
          _forNullAssertPatternHandler.add(
            _HandlerEntry(rule, timer, handler as NullAssertPatternHandler),
          );
        case 144:
          _hasNodeProcessors = true;
          _forNullAwareElementHandler.add(
            _HandlerEntry(rule, timer, handler as NullAwareElementHandler),
          );
        case 145:
          _hasNodeProcessors = true;
          _forNullCheckPatternHandler.add(
            _HandlerEntry(rule, timer, handler as NullCheckPatternHandler),
          );
        case 146:
          _hasNodeProcessors = true;
          _forNullLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as NullLiteralHandler),
          );
        case 147:
          _hasNodeProcessors = true;
          _forObjectPatternHandler.add(
            _HandlerEntry(rule, timer, handler as ObjectPatternHandler),
          );
        case 148:
          _hasNodeProcessors = true;
          _forOperatorDeclarationHandler.add(
            _HandlerEntry(rule, timer, handler as OperatorDeclarationHandler),
          );
        case 149:
          _hasNodeProcessors = true;
          _forParenthesizedExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ParenthesizedExpressionHandler,
            ),
          );
        case 150:
          _hasNodeProcessors = true;
          _forParenthesizedPatternHandler.add(
            _HandlerEntry(rule, timer, handler as ParenthesizedPatternHandler),
          );
        case 151:
          _hasNodeProcessors = true;
          _forParsedCascadeNameHandler.add(
            _HandlerEntry(rule, timer, handler as ParsedCascadeNameHandler),
          );
        case 152:
          _hasNodeProcessors = true;
          _forParsedDotShorthandExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ParsedDotShorthandExpressionHandler,
            ),
          );
        case 153:
          _hasNodeProcessors = true;
          _forParsedDotShorthandNameHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ParsedDotShorthandNameHandler,
            ),
          );
        case 154:
          _hasNodeProcessors = true;
          _forParsedNameAccessAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ParsedNameAccessAssignmentTargetHandler,
            ),
          );
        case 155:
          _hasNodeProcessors = true;
          _forParsedNameAccessHandler.add(
            _HandlerEntry(rule, timer, handler as ParsedNameAccessHandler),
          );
        case 156:
          _hasNodeProcessors = true;
          _forParsedTypeArgumentsHandler.add(
            _HandlerEntry(rule, timer, handler as ParsedTypeArgumentsHandler),
          );
        case 157:
          _hasNodeProcessors = true;
          _forParsedUnqualifiedNameHandler.add(
            _HandlerEntry(rule, timer, handler as ParsedUnqualifiedNameHandler),
          );
        case 158:
          _hasNodeProcessors = true;
          _forParsedValueArgumentsHandler.add(
            _HandlerEntry(rule, timer, handler as ParsedValueArgumentsHandler),
          );
        case 159:
          _hasNodeProcessors = true;
          _forPartDirectiveHandler.add(
            _HandlerEntry(rule, timer, handler as PartDirectiveHandler),
          );
        case 160:
          _hasNodeProcessors = true;
          _forPartOfDirectiveHandler.add(
            _HandlerEntry(rule, timer, handler as PartOfDirectiveHandler),
          );
        case 161:
          _hasNodeProcessors = true;
          _forPatternAssignmentHandler.add(
            _HandlerEntry(rule, timer, handler as PatternAssignmentHandler),
          );
        case 162:
          _hasNodeProcessors = true;
          _forPatternFieldHandler.add(
            _HandlerEntry(rule, timer, handler as PatternFieldHandler),
          );
        case 163:
          _hasNodeProcessors = true;
          _forPatternFieldNameHandler.add(
            _HandlerEntry(rule, timer, handler as PatternFieldNameHandler),
          );
        case 164:
          _hasNodeProcessors = true;
          _forPatternVariableDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as PatternVariableDeclarationHandler,
            ),
          );
        case 165:
          _hasNodeProcessors = true;
          _forPatternVariableDeclarationStatementHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as PatternVariableDeclarationStatementHandler,
            ),
          );
        case 166:
          _hasNodeProcessors = true;
          _forPrimaryConstructorBody2Handler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as PrimaryConstructorBody2Handler,
            ),
          );
        case 167:
          _hasNodeProcessors = true;
          _forPrimaryConstructorDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as PrimaryConstructorDeclarationHandler,
            ),
          );
        case 168:
          _hasNodeProcessors = true;
          _forPrimaryConstructorNameHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as PrimaryConstructorNameHandler,
            ),
          );
        case 169:
          _hasNodeProcessors = true;
          _forReceiverIndexAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ReceiverIndexAssignmentTargetHandler,
            ),
          );
        case 170:
          _hasNodeProcessors = true;
          _forReceiverIndexExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ReceiverIndexExpressionHandler,
            ),
          );
        case 171:
          _hasNodeProcessors = true;
          _forReceiverMethodInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ReceiverMethodInvocationHandler,
            ),
          );
        case 172:
          _hasNodeProcessors = true;
          _forReceiverPropertyAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ReceiverPropertyAssignmentTargetHandler,
            ),
          );
        case 173:
          _hasNodeProcessors = true;
          _forReceiverPropertyExtractionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ReceiverPropertyExtractionHandler,
            ),
          );
        case 174:
          _hasNodeProcessors = true;
          _forRecordLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as RecordLiteralHandler),
          );
        case 175:
          _hasNodeProcessors = true;
          _forRecordLiteralNamedFieldHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as RecordLiteralNamedFieldHandler,
            ),
          );
        case 176:
          _hasNodeProcessors = true;
          _forRecordPatternHandler.add(
            _HandlerEntry(rule, timer, handler as RecordPatternHandler),
          );
        case 177:
          _hasNodeProcessors = true;
          _forRecordTypeAnnotationHandler.add(
            _HandlerEntry(rule, timer, handler as RecordTypeAnnotationHandler),
          );
        case 178:
          _hasNodeProcessors = true;
          _forRecordTypeAnnotationNamedFieldHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as RecordTypeAnnotationNamedFieldHandler,
            ),
          );
        case 179:
          _hasNodeProcessors = true;
          _forRecordTypeAnnotationNamedFieldsHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as RecordTypeAnnotationNamedFieldsHandler,
            ),
          );
        case 180:
          _hasNodeProcessors = true;
          _forRecordTypeAnnotationPositionalFieldHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as RecordTypeAnnotationPositionalFieldHandler,
            ),
          );
        case 181:
          _hasNodeProcessors = true;
          _forRedirectingConstructorInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as RedirectingConstructorInvocationHandler,
            ),
          );
        case 182:
          _hasNodeProcessors = true;
          _forRegularFormalParameterHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as RegularFormalParameterHandler,
            ),
          );
        case 183:
          _hasNodeProcessors = true;
          _forRelationalPatternHandler.add(
            _HandlerEntry(rule, timer, handler as RelationalPatternHandler),
          );
        case 184:
          _hasNodeProcessors = true;
          _forRestPatternElementHandler.add(
            _HandlerEntry(rule, timer, handler as RestPatternElementHandler),
          );
        case 185:
          _hasNodeProcessors = true;
          _forRethrowExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as RethrowExpressionHandler),
          );
        case 186:
          _hasNodeProcessors = true;
          _forReturnStatementHandler.add(
            _HandlerEntry(rule, timer, handler as ReturnStatementHandler),
          );
        case 187:
          _hasNodeProcessors = true;
          _forScriptTagHandler.add(
            _HandlerEntry(rule, timer, handler as ScriptTagHandler),
          );
        case 188:
          _hasNodeProcessors = true;
          _forSemicolonEnumDeclarationBodyHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as SemicolonEnumDeclarationBodyHandler,
            ),
          );
        case 189:
          _hasNodeProcessors = true;
          _forSemicolonInstanceDeclarationBodyHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as SemicolonInstanceDeclarationBodyHandler,
            ),
          );
        case 190:
          _hasNodeProcessors = true;
          _forSetOrMapLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as SetOrMapLiteralHandler),
          );
        case 191:
          _hasNodeProcessors = true;
          _forSetterDeclarationHandler.add(
            _HandlerEntry(rule, timer, handler as SetterDeclarationHandler),
          );
        case 192:
          _hasNodeProcessors = true;
          _forShowCombinatorHandler.add(
            _HandlerEntry(rule, timer, handler as ShowCombinatorHandler),
          );
        case 193:
          _hasNodeProcessors = true;
          _forSimpleStringLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as SimpleStringLiteralHandler),
          );
        case 194:
          _hasNodeProcessors = true;
          _forSpreadElementHandler.add(
            _HandlerEntry(rule, timer, handler as SpreadElementHandler),
          );
        case 195:
          _hasNodeProcessors = true;
          _forStaticQualifierHandler.add(
            _HandlerEntry(rule, timer, handler as StaticQualifierHandler),
          );
        case 196:
          _hasNodeProcessors = true;
          _forStringInterpolationHandler.add(
            _HandlerEntry(rule, timer, handler as StringInterpolationHandler),
          );
        case 197:
          _hasNodeProcessors = true;
          _forSuperConstructorInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as SuperConstructorInvocationHandler,
            ),
          );
        case 198:
          _hasNodeProcessors = true;
          _forSuperFormalParameterHandler.add(
            _HandlerEntry(rule, timer, handler as SuperFormalParameterHandler),
          );
        case 199:
          _hasNodeProcessors = true;
          _forSuperReferenceHandler.add(
            _HandlerEntry(rule, timer, handler as SuperReferenceHandler),
          );
        case 200:
          _hasNodeProcessors = true;
          _forSwitchCaseHandler.add(
            _HandlerEntry(rule, timer, handler as SwitchCaseHandler),
          );
        case 201:
          _hasNodeProcessors = true;
          _forSwitchDefaultHandler.add(
            _HandlerEntry(rule, timer, handler as SwitchDefaultHandler),
          );
        case 202:
          _hasNodeProcessors = true;
          _forSwitchExpressionCaseHandler.add(
            _HandlerEntry(rule, timer, handler as SwitchExpressionCaseHandler),
          );
        case 203:
          _hasNodeProcessors = true;
          _forSwitchExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as SwitchExpressionHandler),
          );
        case 204:
          _hasNodeProcessors = true;
          _forSwitchPatternCaseHandler.add(
            _HandlerEntry(rule, timer, handler as SwitchPatternCaseHandler),
          );
        case 205:
          _hasNodeProcessors = true;
          _forSwitchStatementHandler.add(
            _HandlerEntry(rule, timer, handler as SwitchStatementHandler),
          );
        case 206:
          _hasNodeProcessors = true;
          _forSymbolLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as SymbolLiteralHandler),
          );
        case 207:
          _hasNodeProcessors = true;
          _forThisExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as ThisExpressionHandler),
          );
        case 208:
          _hasNodeProcessors = true;
          _forThrowExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as ThrowExpressionHandler),
          );
        case 209:
          _hasNodeProcessors = true;
          _forTopLevelFunctionDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as TopLevelFunctionDeclarationHandler,
            ),
          );
        case 210:
          _hasNodeProcessors = true;
          _forTopLevelGetterDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as TopLevelGetterDeclarationHandler,
            ),
          );
        case 211:
          _hasNodeProcessors = true;
          _forTopLevelSetterDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as TopLevelSetterDeclarationHandler,
            ),
          );
        case 212:
          _hasNodeProcessors = true;
          _forTopLevelVariable2Handler.add(
            _HandlerEntry(rule, timer, handler as TopLevelVariable2Handler),
          );
        case 213:
          _hasNodeProcessors = true;
          _forTopLevelVariablesDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as TopLevelVariablesDeclarationHandler,
            ),
          );
        case 214:
          _hasNodeProcessors = true;
          _forTryStatementHandler.add(
            _HandlerEntry(rule, timer, handler as TryStatementHandler),
          );
        case 215:
          _hasNodeProcessors = true;
          _forTypeArgumentListHandler.add(
            _HandlerEntry(rule, timer, handler as TypeArgumentListHandler),
          );
        case 216:
          _hasNodeProcessors = true;
          _forTypeLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as TypeLiteralHandler),
          );
        case 217:
          _hasNodeProcessors = true;
          _forTypeParameterHandler.add(
            _HandlerEntry(rule, timer, handler as TypeParameterHandler),
          );
        case 218:
          _hasNodeProcessors = true;
          _forTypeParameterListHandler.add(
            _HandlerEntry(rule, timer, handler as TypeParameterListHandler),
          );
        case 219:
          _hasNodeProcessors = true;
          _forTypeQualifiedConstructorInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as TypeQualifiedConstructorInvocationHandler,
            ),
          );
        case 220:
          _hasNodeProcessors = true;
          _forUnaryOperatorInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as UnaryOperatorInvocationHandler,
            ),
          );
        case 221:
          _hasNodeProcessors = true;
          _forUnqualifiedFunctionInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as UnqualifiedFunctionInvocationHandler,
            ),
          );
        case 222:
          _hasNodeProcessors = true;
          _forUnqualifiedNameAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as UnqualifiedNameAssignmentTargetHandler,
            ),
          );
        case 223:
          _hasNodeProcessors = true;
          _forUnqualifiedNameExpressionHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as UnqualifiedNameExpressionHandler,
            ),
          );
        case 224:
          _hasNodeProcessors = true;
          _forWhenClauseHandler.add(
            _HandlerEntry(rule, timer, handler as WhenClauseHandler),
          );
        case 225:
          _hasNodeProcessors = true;
          _forWhileStatementHandler.add(
            _HandlerEntry(rule, timer, handler as WhileStatementHandler),
          );
        case 226:
          _hasNodeProcessors = true;
          _forWildcardPatternHandler.add(
            _HandlerEntry(rule, timer, handler as WildcardPatternHandler),
          );
        case 227:
          _hasNodeProcessors = true;
          _forWithClauseHandler.add(
            _HandlerEntry(rule, timer, handler as WithClauseHandler),
          );
        case 228:
          _hasNodeProcessors = true;
          _forYieldStatementHandler.add(
            _HandlerEntry(rule, timer, handler as YieldStatementHandler),
          );
        case 229:
          _hasNodeProcessors = true;
          _forAssertionHandler.add(
            _HandlerEntry(rule, timer, handler as AssertionHandler),
          );
        case 230:
          _hasNodeProcessors = true;
          _forAssignmentExpression2Handler.add(
            _HandlerEntry(rule, timer, handler as AssignmentExpression2Handler),
          );
        case 231:
          _hasNodeProcessors = true;
          _forAssignmentTargetHandler.add(
            _HandlerEntry(rule, timer, handler as AssignmentTargetHandler),
          );
        case 232:
          _hasNodeProcessors = true;
          _forCombinatorHandler.add(
            _HandlerEntry(rule, timer, handler as CombinatorHandler),
          );
        case 233:
          _hasNodeProcessors = true;
          _forConstructorDeclaration2Handler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as ConstructorDeclaration2Handler,
            ),
          );
        case 234:
          _hasNodeProcessors = true;
          _forConstructorInvocationHandler.add(
            _HandlerEntry(rule, timer, handler as ConstructorInvocationHandler),
          );
        case 235:
          _hasNodeProcessors = true;
          _forDeclaredVariableHandler.add(
            _HandlerEntry(rule, timer, handler as DeclaredVariableHandler),
          );
        case 236:
          _hasNodeProcessors = true;
          _forForLoopHandler.add(
            _HandlerEntry(rule, timer, handler as ForLoopHandler),
          );
        case 237:
          _hasNodeProcessors = true;
          _forFormalParameterHandler.add(
            _HandlerEntry(rule, timer, handler as FormalParameterHandler),
          );
        case 238:
          _hasNodeProcessors = true;
          _forFunctionInvocationHandler.add(
            _HandlerEntry(rule, timer, handler as FunctionInvocationHandler),
          );
        case 239:
          _hasNodeProcessors = true;
          _forFunctionOrPropertyAccessorDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as FunctionOrPropertyAccessorDeclarationHandler,
            ),
          );
        case 240:
          _hasNodeProcessors = true;
          _forIndexAssignmentTargetHandler.add(
            _HandlerEntry(rule, timer, handler as IndexAssignmentTargetHandler),
          );
        case 241:
          _hasNodeProcessors = true;
          _forIndexExpression2Handler.add(
            _HandlerEntry(rule, timer, handler as IndexExpression2Handler),
          );
        case 242:
          _hasNodeProcessors = true;
          _forMemberFunctionOrPropertyAccessorDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as MemberFunctionOrPropertyAccessorDeclarationHandler,
            ),
          );
        case 243:
          _hasNodeProcessors = true;
          _forNameExpressionHandler.add(
            _HandlerEntry(rule, timer, handler as NameExpressionHandler),
          );
        case 244:
          _hasNodeProcessors = true;
          _forNamedAssignmentTargetHandler.add(
            _HandlerEntry(rule, timer, handler as NamedAssignmentTargetHandler),
          );
        case 245:
          _hasNodeProcessors = true;
          _forNamedFunctionInvocationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as NamedFunctionInvocationHandler,
            ),
          );
        case 246:
          _hasNodeProcessors = true;
          _forNamespaceDirectiveHandler.add(
            _HandlerEntry(rule, timer, handler as NamespaceDirectiveHandler),
          );
        case 247:
          _hasNodeProcessors = true;
          _forNonLocalVariablesDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as NonLocalVariablesDeclarationHandler,
            ),
          );
        case 248:
          _hasNodeProcessors = true;
          _forPropertyAssignmentTargetHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as PropertyAssignmentTargetHandler,
            ),
          );
        case 249:
          _hasNodeProcessors = true;
          _forPropertyExtractionHandler.add(
            _HandlerEntry(rule, timer, handler as PropertyExtractionHandler),
          );
        case 250:
          _hasNodeProcessors = true;
          _forSingleStringLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as SingleStringLiteralHandler),
          );
        case 251:
          _hasNodeProcessors = true;
          _forTopLevelFunctionOrPropertyAccessorDeclarationHandler.add(
            _HandlerEntry(
              rule,
              timer,
              handler as TopLevelFunctionOrPropertyAccessorDeclarationHandler,
            ),
          );
        case 252:
          _hasNodeProcessors = true;
          _forTypedLiteralHandler.add(
            _HandlerEntry(rule, timer, handler as TypedLiteralHandler),
          );
        case 253:
          _hasNodeProcessors = true;
          _forVariablesDeclarationHandler.add(
            _HandlerEntry(rule, timer, handler as VariablesDeclarationHandler),
          );
        case 254:
          _afterLibrary.add(
            _AfterLibrarySubscription(
              rule,
              (handler as LibraryEndHandler).handleLibraryEnd,
              timer,
            ),
          );
      }
    }
  }

  @override
  void addHideCombinator(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forHideCombinator.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addIfElement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forIfElement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addIfNull(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forIfNull.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addIfNullAssignment(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forIfNullAssignment.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addIfStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forIfStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addImplementsClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forImplementsClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addImplicitCallTearOff(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forImplicitCallTearOff.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addImplicitFunctionInstantiation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forImplicitFunctionInstantiation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addImportDirective(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forImportDirective.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addImportPrefixedAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forImportPrefixedAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addImportPrefixedFunctionInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forImportPrefixedFunctionInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addImportPrefixedNameExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forImportPrefixedNameExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addImportPrefixReference(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forImportPrefixReference.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addInBodyConstructorDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forInBodyConstructorDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addIncrementOrDecrementExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forIncrementOrDecrementExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addIntegerLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forIntegerLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addInterpolationExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forInterpolationExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addInterpolationString(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forInterpolationString.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addInvalidExpressionAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forInvalidExpressionAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addInvalidExtensionOverrideAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forInvalidExtensionOverrideAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addInvalidExtensionOverrideExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forInvalidExtensionOverrideExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addInvalidSuperAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forInvalidSuperAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addInvalidSuperExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forInvalidSuperExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addIsExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forIsExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLabel(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLabel.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLabeledStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLabeledStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLabelReference(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLabelReference.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLibraryDirective(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLibraryDirective.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addListLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forListLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addListPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forListPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLocalFunctionDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forLocalFunctionDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addLocalVariable(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLocalVariable.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLocalVariablesDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forLocalVariablesDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addLocalVariablesDeclarationStatement(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forLocalVariablesDeclarationStatement.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addLogicalAnd(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLogicalAnd.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLogicalAndPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLogicalAndPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLogicalNot(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLogicalNot.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLogicalOr(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLogicalOr.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addLogicalOrPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forLogicalOrPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMapLiteralEntry(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forMapLiteralEntry.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMapPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forMapPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMapPatternEntry(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forMapPatternEntry.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMethodDeclaration2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forMethodDeclaration2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMixinDeclaration2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forMixinDeclaration2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addMixinOnClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forMixinOnClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNamedArgument(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forNamedArgument.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNamedType(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forNamedType.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNameWithTypeParameters(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forNameWithTypeParameters.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addNativeClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forNativeClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNativeFunctionBody(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forNativeFunctionBody.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNullAssertionExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forNullAssertionExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addNullAssertPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forNullAssertPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNullAwareElement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forNullAwareElement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNullCheckPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forNullCheckPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addNullLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forNullLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addObjectPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forObjectPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addOperatorDeclaration(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forOperatorDeclaration.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addParenthesizedExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forParenthesizedExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addParenthesizedPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forParenthesizedPattern.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addParsedCascadeName(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forParsedCascadeName.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addParsedDotShorthandExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forParsedDotShorthandExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addParsedDotShorthandName(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forParsedDotShorthandName.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addParsedNameAccess(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forParsedNameAccess.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addParsedNameAccessAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forParsedNameAccessAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addParsedTypeArguments(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forParsedTypeArguments.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addParsedUnqualifiedName(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forParsedUnqualifiedName.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addParsedValueArguments(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forParsedValueArguments.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPartDirective(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forPartDirective.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPartOfDirective(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forPartOfDirective.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPatternAssignment(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forPatternAssignment.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPatternField(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forPatternField.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPatternFieldName(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forPatternFieldName.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addPatternVariableDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forPatternVariableDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPatternVariableDeclarationStatement(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forPatternVariableDeclarationStatement.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPrimaryConstructorBody2(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forPrimaryConstructorBody2.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPrimaryConstructorDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forPrimaryConstructorDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addPrimaryConstructorName(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forPrimaryConstructorName.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addReceiverIndexAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forReceiverIndexAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addReceiverIndexExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forReceiverIndexExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addReceiverMethodInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forReceiverMethodInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addReceiverPropertyAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forReceiverPropertyAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addReceiverPropertyExtraction(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forReceiverPropertyExtraction.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRecordLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forRecordLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRecordLiteralNamedField(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forRecordLiteralNamedField.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRecordPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forRecordPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRecordTypeAnnotation(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forRecordTypeAnnotation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRecordTypeAnnotationNamedField(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forRecordTypeAnnotationNamedField.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRecordTypeAnnotationNamedFields(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forRecordTypeAnnotationNamedFields.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRecordTypeAnnotationPositionalField(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forRecordTypeAnnotationPositionalField.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRedirectingConstructorInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forRedirectingConstructorInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRegularFormalParameter(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forRegularFormalParameter.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addRelationalPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forRelationalPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRestPatternElement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forRestPatternElement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addRethrowExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forRethrowExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addReturnStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forReturnStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addScriptTag(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forScriptTag.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSemicolonEnumDeclarationBody(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forSemicolonEnumDeclarationBody.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addSemicolonInstanceDeclarationBody(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forSemicolonInstanceDeclarationBody.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addSetOrMapLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSetOrMapLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSetterDeclaration(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSetterDeclaration.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addShowCombinator(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forShowCombinator.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSimpleStringLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSimpleStringLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSpreadElement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSpreadElement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addStaticQualifier(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forStaticQualifier.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addStringInterpolation(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forStringInterpolation.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSuperConstructorInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forSuperConstructorInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addSuperFormalParameter(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSuperFormalParameter.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addSuperReference(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSuperReference.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchCase(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSwitchCase.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchDefault(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSwitchDefault.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSwitchExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchExpressionCase(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSwitchExpressionCase.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addSwitchPatternCase(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSwitchPatternCase.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSwitchStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSwitchStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addSymbolLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forSymbolLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addThisExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forThisExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addThrowExpression(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forThrowExpression.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTopLevelFunctionDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forTopLevelFunctionDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addTopLevelGetterDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forTopLevelGetterDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addTopLevelSetterDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forTopLevelSetterDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addTopLevelVariable2(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forTopLevelVariable2.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTopLevelVariablesDeclaration(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forTopLevelVariablesDeclaration.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addTryStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forTryStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeArgumentList(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forTypeArgumentList.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeLiteral(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forTypeLiteral.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeParameter(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forTypeParameter.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeParameterList(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forTypeParameterList.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addTypeQualifiedConstructorInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forTypeQualifiedConstructorInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addUnaryOperatorInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forUnaryOperatorInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addUnqualifiedFunctionInvocation(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forUnqualifiedFunctionInvocation.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addUnqualifiedNameAssignmentTarget(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forUnqualifiedNameAssignmentTarget.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addUnqualifiedNameExpression(
    AbstractAnalysisRule rule,
    AstVisitor2 visitor,
  ) {
    _hasNodeProcessors = true;
    _forUnqualifiedNameExpression.add(
      _Subscription2(rule, visitor, _getTimer(rule)),
    );
  }

  @override
  void addWhenClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forWhenClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addWhileStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forWhileStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addWildcardPattern(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forWildcardPattern.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addWithClause(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forWithClause.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void addYieldStatement(AbstractAnalysisRule rule, AstVisitor2 visitor) {
    _hasNodeProcessors = true;
    _forYieldStatement.add(_Subscription2(rule, visitor, _getTimer(rule)));
  }

  @override
  void afterLibrary(AbstractAnalysisRule rule, void Function() callback) {
    _afterLibrary.add(
      _AfterLibrarySubscription(rule, callback, _getTimer(rule)),
    );
  }

  /// Get the timer associated with the given [rule].
  Stopwatch? _getTimer(AbstractAnalysisRule rule) {
    if (_enableTiming) {
      return analysisRuleTimers.getTimer(rule);
    } else {
      return null;
    }
  }

  /// Returns the indexes of the handler interfaces that [handler] implements.
  ///
  /// The interfaces of a class do not change, so [addHandler] calls this once
  /// for each class of handlers.
  static List<int> _computeHandlerIndexes(RuleHandler handler) => [
    if (handler is AdjacentStringsHandler) 0,
    if (handler is AnnotationHandler) 1,
    if (handler is AnonymousBlockBodyHandler) 2,
    if (handler is AnonymousExpressionBodyHandler) 3,
    if (handler is AnonymousMethodInvocationHandler) 4,
    if (handler is ArgumentListHandler) 5,
    if (handler is AsExpressionHandler) 6,
    if (handler is AssertInitializerHandler) 7,
    if (handler is AssertStatementHandler) 8,
    if (handler is AssignedVariablePatternHandler) 9,
    if (handler is AwaitExpressionHandler) 10,
    if (handler is BinaryOperatorInvocationHandler) 11,
    if (handler is BlockEnumDeclarationBodyHandler) 12,
    if (handler is BlockFunctionBodyHandler) 13,
    if (handler is BlockHandler) 14,
    if (handler is BlockInstanceDeclarationBodyHandler) 15,
    if (handler is BooleanLiteralHandler) 16,
    if (handler is BreakStatementHandler) 17,
    if (handler is CallInvocationHandler) 18,
    if (handler is CascadeExpressionHandler) 19,
    if (handler is CascadeIndexAssignmentTargetHandler) 20,
    if (handler is CascadeIndexExpressionHandler) 21,
    if (handler is CascadeMethodInvocationHandler) 22,
    if (handler is CascadePropertyAssignmentTargetHandler) 23,
    if (handler is CascadePropertyExtractionHandler) 24,
    if (handler is CascadeSectionHandler) 25,
    if (handler is CaseClauseHandler) 26,
    if (handler is CastPatternHandler) 27,
    if (handler is CatchClauseHandler) 28,
    if (handler is CatchClauseParameterHandler) 29,
    if (handler is ClassDeclaration2Handler) 30,
    if (handler is ClassTypeAlias2Handler) 31,
    if (handler is CombinatorNameHandler) 32,
    if (handler is CommentHandler) 33,
    if (handler is CommentReferenceComponentHandler) 34,
    if (handler is CommentReferenceHandler) 35,
    if (handler is CommentReferenceTypeArgumentListHandler) 36,
    if (handler is CompilationUnitHandler) 37,
    if (handler is CompoundAssignmentHandler) 38,
    if (handler is ConditionalExpressionHandler) 39,
    if (handler is ConfigurationHandler) 40,
    if (handler is ConstantPatternHandler) 41,
    if (handler is ConstructorFieldInitializerHandler) 42,
    if (handler is ConstructorQualifierHandler) 43,
    if (handler is ConstructorReference2Handler) 44,
    if (handler is ConstructorSelectorHandler) 45,
    if (handler is ConstructorTearOffHandler) 46,
    if (handler is ContinueStatementHandler) 47,
    if (handler is DeclaredIdentifierHandler) 48,
    if (handler is DeclaredVariablePatternHandler) 49,
    if (handler is DelimitedFormalParametersHandler) 50,
    if (handler is DirectAssignmentHandler) 51,
    if (handler is DoStatementHandler) 52,
    if (handler is DotShorthandConstructorInvocation2Handler) 53,
    if (handler is DotShorthandMethodInvocationHandler) 54,
    if (handler is DotShorthandNameExpressionHandler) 55,
    if (handler is DottedNameHandler) 56,
    if (handler is DoubleLiteralHandler) 57,
    if (handler is EmptyFunctionBodyHandler) 58,
    if (handler is EmptyStatementHandler) 59,
    if (handler is EnumConstantArgumentsHandler) 60,
    if (handler is EnumConstantDeclaration2Handler) 61,
    if (handler is EnumDeclaration2Handler) 62,
    if (handler is ExportDirectiveHandler) 63,
    if (handler is ExpressionFunctionBodyHandler) 64,
    if (handler is ExpressionStatementHandler) 65,
    if (handler is ExtendsClauseHandler) 66,
    if (handler is ExtensionDeclaration2Handler) 67,
    if (handler is ExtensionOnClauseHandler) 68,
    if (handler is ExtensionOverride2Handler) 69,
    if (handler is ExtensionTypeDeclaration2Handler) 70,
    if (handler is Field2Handler) 71,
    if (handler is FieldFormalParameterHandler) 72,
    if (handler is FieldsDeclarationHandler) 73,
    if (handler is ForEachPartsWithDeclarationHandler) 74,
    if (handler is ForEachPartsWithIdentifierHandler) 75,
    if (handler is ForEachPartsWithPatternHandler) 76,
    if (handler is ForElementHandler) 77,
    if (handler is FormalParameterDefaultClauseHandler) 78,
    if (handler is FormalParameterListHandler) 79,
    if (handler is ForPartsWithDeclarationsHandler) 80,
    if (handler is ForPartsWithExpressionHandler) 81,
    if (handler is ForPartsWithPatternHandler) 82,
    if (handler is ForStatementHandler) 83,
    if (handler is FunctionExpressionHandler) 84,
    if (handler is FunctionInstantiationHandler) 85,
    if (handler is FunctionTypeAlias2Handler) 86,
    if (handler is FunctionTypedFormalParameterSuffixHandler) 87,
    if (handler is GenericFunctionTypeHandler) 88,
    if (handler is GenericTypeAlias2Handler) 89,
    if (handler is GetterDeclarationHandler) 90,
    if (handler is GuardedPatternHandler) 91,
    if (handler is HideCombinatorHandler) 92,
    if (handler is IfElementHandler) 93,
    if (handler is IfNullAssignmentHandler) 94,
    if (handler is IfNullHandler) 95,
    if (handler is IfStatementHandler) 96,
    if (handler is ImplementsClauseHandler) 97,
    if (handler is ImplicitCallTearOffHandler) 98,
    if (handler is ImplicitFunctionInstantiationHandler) 99,
    if (handler is ImportDirectiveHandler) 100,
    if (handler is ImportPrefixedAssignmentTargetHandler) 101,
    if (handler is ImportPrefixedFunctionInvocationHandler) 102,
    if (handler is ImportPrefixedNameExpressionHandler) 103,
    if (handler is ImportPrefixReferenceHandler) 104,
    if (handler is InBodyConstructorDeclarationHandler) 105,
    if (handler is IncrementOrDecrementExpressionHandler) 106,
    if (handler is IntegerLiteralHandler) 107,
    if (handler is InterpolationExpressionHandler) 108,
    if (handler is InterpolationStringHandler) 109,
    if (handler is InvalidExpressionAssignmentTargetHandler) 110,
    if (handler is InvalidExtensionOverrideAssignmentTargetHandler) 111,
    if (handler is InvalidExtensionOverrideExpressionHandler) 112,
    if (handler is InvalidSuperAssignmentTargetHandler) 113,
    if (handler is InvalidSuperExpressionHandler) 114,
    if (handler is IsExpressionHandler) 115,
    if (handler is LabeledStatementHandler) 116,
    if (handler is LabelHandler) 117,
    if (handler is LabelReferenceHandler) 118,
    if (handler is LibraryDirectiveHandler) 119,
    if (handler is ListLiteralHandler) 120,
    if (handler is ListPatternHandler) 121,
    if (handler is LocalFunctionDeclarationHandler) 122,
    if (handler is LocalVariableHandler) 123,
    if (handler is LocalVariablesDeclarationHandler) 124,
    if (handler is LocalVariablesDeclarationStatementHandler) 125,
    if (handler is LogicalAndHandler) 126,
    if (handler is LogicalAndPatternHandler) 127,
    if (handler is LogicalNotHandler) 128,
    if (handler is LogicalOrHandler) 129,
    if (handler is LogicalOrPatternHandler) 130,
    if (handler is MapLiteralEntryHandler) 131,
    if (handler is MapPatternEntryHandler) 132,
    if (handler is MapPatternHandler) 133,
    if (handler is MethodDeclaration2Handler) 134,
    if (handler is MixinDeclaration2Handler) 135,
    if (handler is MixinOnClauseHandler) 136,
    if (handler is NamedArgumentHandler) 137,
    if (handler is NamedTypeHandler) 138,
    if (handler is NameWithTypeParametersHandler) 139,
    if (handler is NativeClauseHandler) 140,
    if (handler is NativeFunctionBodyHandler) 141,
    if (handler is NullAssertionExpressionHandler) 142,
    if (handler is NullAssertPatternHandler) 143,
    if (handler is NullAwareElementHandler) 144,
    if (handler is NullCheckPatternHandler) 145,
    if (handler is NullLiteralHandler) 146,
    if (handler is ObjectPatternHandler) 147,
    if (handler is OperatorDeclarationHandler) 148,
    if (handler is ParenthesizedExpressionHandler) 149,
    if (handler is ParenthesizedPatternHandler) 150,
    if (handler is ParsedCascadeNameHandler) 151,
    if (handler is ParsedDotShorthandExpressionHandler) 152,
    if (handler is ParsedDotShorthandNameHandler) 153,
    if (handler is ParsedNameAccessAssignmentTargetHandler) 154,
    if (handler is ParsedNameAccessHandler) 155,
    if (handler is ParsedTypeArgumentsHandler) 156,
    if (handler is ParsedUnqualifiedNameHandler) 157,
    if (handler is ParsedValueArgumentsHandler) 158,
    if (handler is PartDirectiveHandler) 159,
    if (handler is PartOfDirectiveHandler) 160,
    if (handler is PatternAssignmentHandler) 161,
    if (handler is PatternFieldHandler) 162,
    if (handler is PatternFieldNameHandler) 163,
    if (handler is PatternVariableDeclarationHandler) 164,
    if (handler is PatternVariableDeclarationStatementHandler) 165,
    if (handler is PrimaryConstructorBody2Handler) 166,
    if (handler is PrimaryConstructorDeclarationHandler) 167,
    if (handler is PrimaryConstructorNameHandler) 168,
    if (handler is ReceiverIndexAssignmentTargetHandler) 169,
    if (handler is ReceiverIndexExpressionHandler) 170,
    if (handler is ReceiverMethodInvocationHandler) 171,
    if (handler is ReceiverPropertyAssignmentTargetHandler) 172,
    if (handler is ReceiverPropertyExtractionHandler) 173,
    if (handler is RecordLiteralHandler) 174,
    if (handler is RecordLiteralNamedFieldHandler) 175,
    if (handler is RecordPatternHandler) 176,
    if (handler is RecordTypeAnnotationHandler) 177,
    if (handler is RecordTypeAnnotationNamedFieldHandler) 178,
    if (handler is RecordTypeAnnotationNamedFieldsHandler) 179,
    if (handler is RecordTypeAnnotationPositionalFieldHandler) 180,
    if (handler is RedirectingConstructorInvocationHandler) 181,
    if (handler is RegularFormalParameterHandler) 182,
    if (handler is RelationalPatternHandler) 183,
    if (handler is RestPatternElementHandler) 184,
    if (handler is RethrowExpressionHandler) 185,
    if (handler is ReturnStatementHandler) 186,
    if (handler is ScriptTagHandler) 187,
    if (handler is SemicolonEnumDeclarationBodyHandler) 188,
    if (handler is SemicolonInstanceDeclarationBodyHandler) 189,
    if (handler is SetOrMapLiteralHandler) 190,
    if (handler is SetterDeclarationHandler) 191,
    if (handler is ShowCombinatorHandler) 192,
    if (handler is SimpleStringLiteralHandler) 193,
    if (handler is SpreadElementHandler) 194,
    if (handler is StaticQualifierHandler) 195,
    if (handler is StringInterpolationHandler) 196,
    if (handler is SuperConstructorInvocationHandler) 197,
    if (handler is SuperFormalParameterHandler) 198,
    if (handler is SuperReferenceHandler) 199,
    if (handler is SwitchCaseHandler) 200,
    if (handler is SwitchDefaultHandler) 201,
    if (handler is SwitchExpressionCaseHandler) 202,
    if (handler is SwitchExpressionHandler) 203,
    if (handler is SwitchPatternCaseHandler) 204,
    if (handler is SwitchStatementHandler) 205,
    if (handler is SymbolLiteralHandler) 206,
    if (handler is ThisExpressionHandler) 207,
    if (handler is ThrowExpressionHandler) 208,
    if (handler is TopLevelFunctionDeclarationHandler) 209,
    if (handler is TopLevelGetterDeclarationHandler) 210,
    if (handler is TopLevelSetterDeclarationHandler) 211,
    if (handler is TopLevelVariable2Handler) 212,
    if (handler is TopLevelVariablesDeclarationHandler) 213,
    if (handler is TryStatementHandler) 214,
    if (handler is TypeArgumentListHandler) 215,
    if (handler is TypeLiteralHandler) 216,
    if (handler is TypeParameterHandler) 217,
    if (handler is TypeParameterListHandler) 218,
    if (handler is TypeQualifiedConstructorInvocationHandler) 219,
    if (handler is UnaryOperatorInvocationHandler) 220,
    if (handler is UnqualifiedFunctionInvocationHandler) 221,
    if (handler is UnqualifiedNameAssignmentTargetHandler) 222,
    if (handler is UnqualifiedNameExpressionHandler) 223,
    if (handler is WhenClauseHandler) 224,
    if (handler is WhileStatementHandler) 225,
    if (handler is WildcardPatternHandler) 226,
    if (handler is WithClauseHandler) 227,
    if (handler is YieldStatementHandler) 228,
    if (handler is AssertionHandler) 229,
    if (handler is AssignmentExpression2Handler) 230,
    if (handler is AssignmentTargetHandler) 231,
    if (handler is CombinatorHandler) 232,
    if (handler is ConstructorDeclaration2Handler) 233,
    if (handler is ConstructorInvocationHandler) 234,
    if (handler is DeclaredVariableHandler) 235,
    if (handler is ForLoopHandler) 236,
    if (handler is FormalParameterHandler) 237,
    if (handler is FunctionInvocationHandler) 238,
    if (handler is FunctionOrPropertyAccessorDeclarationHandler) 239,
    if (handler is IndexAssignmentTargetHandler) 240,
    if (handler is IndexExpression2Handler) 241,
    if (handler is MemberFunctionOrPropertyAccessorDeclarationHandler) 242,
    if (handler is NameExpressionHandler) 243,
    if (handler is NamedAssignmentTargetHandler) 244,
    if (handler is NamedFunctionInvocationHandler) 245,
    if (handler is NamespaceDirectiveHandler) 246,
    if (handler is NonLocalVariablesDeclarationHandler) 247,
    if (handler is PropertyAssignmentTargetHandler) 248,
    if (handler is PropertyExtractionHandler) 249,
    if (handler is SingleStringLiteralHandler) 250,
    if (handler is TopLevelFunctionOrPropertyAccessorDeclarationHandler) 251,
    if (handler is TypedLiteralHandler) 252,
    if (handler is VariablesDeclarationHandler) 253,
    if (handler is LibraryEndHandler) 254,
  ];
}
