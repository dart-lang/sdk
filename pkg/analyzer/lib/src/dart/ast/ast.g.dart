// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// THIS FILE IS GENERATED. DO NOT EDIT.
//
// Run 'dart pkg/analyzer/tool/ast/generate.dart' to update.

part of 'ast.dart';

/// An object that can be used to visit an AST structure.
///
/// Clients may not extend, implement or mix-in this class. There are classes
/// that implement this interface that provide useful default behaviors in
/// `package:analyzer/dart/ast/visitor.dart`. A couple of the most useful
/// include
/// - SimpleAstVisitor which implements every visit method by doing nothing,
/// - RecursiveAstVisitor which causes every node in a structure to be visited,
///   and
/// - ThrowingAstVisitor which implements every visit method by throwing an
///   exception.
@AnalyzerPublicApi(message: 'exported by lib/dart/ast/ast.dart')
@V1Ast('The V2 counterpart is AstVisitor2.')
abstract class AstVisitor<R> {
  R? visitAdjacentStrings(AdjacentStrings node);

  R? visitAnnotation(Annotation node);

  @experimental
  R? visitAnonymousBlockBody(AnonymousBlockBody node);

  @experimental
  R? visitAnonymousExpressionBody(AnonymousExpressionBody node);

  @experimental
  R? visitAnonymousMethodInvocation(AnonymousMethodInvocation node);

  R? visitArgumentList(ArgumentList node);

  R? visitAsExpression(AsExpression node);

  R? visitAssertInitializer(AssertInitializer node);

  R? visitAssertStatement(AssertStatement node);

  R? visitAssignedVariablePattern(AssignedVariablePattern node);

  R? visitAssignmentExpression(AssignmentExpression node);

  R? visitAwaitExpression(AwaitExpression node);

  R? visitBinaryExpression(BinaryExpression node);

  R? visitBlock(Block node);

  R? visitBlockClassBody(BlockClassBody node);

  R? visitBlockEnumBody(BlockEnumBody node);

  R? visitBlockFunctionBody(BlockFunctionBody node);

  R? visitBooleanLiteral(BooleanLiteral node);

  R? visitBreakStatement(BreakStatement node);

  R? visitCascadeExpression(CascadeExpression node);

  R? visitCaseClause(CaseClause node);

  R? visitCastPattern(CastPattern node);

  R? visitCatchClause(CatchClause node);

  R? visitCatchClauseParameter(CatchClauseParameter node);

  R? visitClassDeclaration(ClassDeclaration node);

  R? visitClassTypeAlias(ClassTypeAlias node);

  R? visitComment(Comment node);

  R? visitCommentReference(CommentReference node);

  R? visitCompilationUnit(CompilationUnit node);

  R? visitConditionalExpression(ConditionalExpression node);

  R? visitConfiguration(Configuration node);

  R? visitConstantPattern(ConstantPattern node);

  R? visitConstructorDeclaration(ConstructorDeclaration node);

  R? visitConstructorFieldInitializer(ConstructorFieldInitializer node);

  R? visitConstructorName(ConstructorName node);

  R? visitConstructorReference(ConstructorReference node);

  R? visitConstructorSelector(ConstructorSelector node);

  R? visitContinueStatement(ContinueStatement node);

  R? visitDeclaredIdentifier(DeclaredIdentifier node);

  R? visitDeclaredVariablePattern(DeclaredVariablePattern node);

  R? visitDoStatement(DoStatement node);

  R? visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  );

  R? visitDotShorthandInvocation(DotShorthandInvocation node);

  R? visitDotShorthandPropertyAccess(DotShorthandPropertyAccess node);

  R? visitDottedName(DottedName node);

  R? visitDoubleLiteral(DoubleLiteral node);

  R? visitEmptyClassBody(EmptyClassBody node);

  R? visitEmptyEnumBody(EmptyEnumBody node);

  R? visitEmptyFunctionBody(EmptyFunctionBody node);

  R? visitEmptyStatement(EmptyStatement node);

  R? visitEnumConstantArguments(EnumConstantArguments node);

  R? visitEnumConstantDeclaration(EnumConstantDeclaration node);

  R? visitEnumDeclaration(EnumDeclaration node);

  R? visitExportDirective(ExportDirective node);

  R? visitExpressionFunctionBody(ExpressionFunctionBody node);

  R? visitExpressionStatement(ExpressionStatement node);

  R? visitExtendsClause(ExtendsClause node);

  R? visitExtensionDeclaration(ExtensionDeclaration node);

  R? visitExtensionOnClause(ExtensionOnClause node);

  R? visitExtensionOverride(ExtensionOverride node);

  R? visitExtensionTypeDeclaration(ExtensionTypeDeclaration node);

  R? visitFieldDeclaration(FieldDeclaration node);

  R? visitFieldFormalParameter(FieldFormalParameter node);

  R? visitForEachPartsWithDeclaration(ForEachPartsWithDeclaration node);

  R? visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node);

  R? visitForEachPartsWithPattern(ForEachPartsWithPattern node);

  R? visitForElement(ForElement node);

  R? visitFormalParameterDefaultClause(FormalParameterDefaultClause node);

  R? visitFormalParameterList(FormalParameterList node);

  R? visitForPartsWithDeclarations(ForPartsWithDeclarations node);

  R? visitForPartsWithExpression(ForPartsWithExpression node);

  R? visitForPartsWithPattern(ForPartsWithPattern node);

  R? visitForStatement(ForStatement node);

  R? visitFunctionDeclaration(FunctionDeclaration node);

  R? visitFunctionDeclarationStatement(FunctionDeclarationStatement node);

  R? visitFunctionExpression(FunctionExpression node);

  R? visitFunctionExpressionInvocation(FunctionExpressionInvocation node);

  R? visitFunctionReference(FunctionReference node);

  R? visitFunctionTypeAlias(FunctionTypeAlias node);

  R? visitFunctionTypedFormalParameterSuffix(
    FunctionTypedFormalParameterSuffix node,
  );

  R? visitGenericFunctionType(GenericFunctionType node);

  R? visitGenericTypeAlias(GenericTypeAlias node);

  R? visitGuardedPattern(GuardedPattern node);

  R? visitHideCombinator(HideCombinator node);

  R? visitIfElement(IfElement node);

  R? visitIfStatement(IfStatement node);

  R? visitImplementsClause(ImplementsClause node);

  R? visitImplicitCallReference(ImplicitCallReference node);

  R? visitImportDirective(ImportDirective node);

  R? visitImportPrefixReference(ImportPrefixReference node);

  R? visitIndexExpression(IndexExpression node);

  R? visitInstanceCreationExpression(InstanceCreationExpression node);

  R? visitIntegerLiteral(IntegerLiteral node);

  R? visitInterpolationExpression(InterpolationExpression node);

  R? visitInterpolationString(InterpolationString node);

  R? visitIsExpression(IsExpression node);

  R? visitLabel(Label node);

  R? visitLabeledStatement(LabeledStatement node);

  R? visitLabelReference(LabelReference node);

  R? visitLibraryDirective(LibraryDirective node);

  R? visitListLiteral(ListLiteral node);

  R? visitListPattern(ListPattern node);

  R? visitLogicalAndPattern(LogicalAndPattern node);

  R? visitLogicalOrPattern(LogicalOrPattern node);

  R? visitMapLiteralEntry(MapLiteralEntry node);

  R? visitMapPattern(MapPattern node);

  R? visitMapPatternEntry(MapPatternEntry node);

  R? visitMethodDeclaration(MethodDeclaration node);

  R? visitMethodInvocation(MethodInvocation node);

  R? visitMixinDeclaration(MixinDeclaration node);

  R? visitMixinOnClause(MixinOnClause node);

  R? visitNamedArgument(NamedArgument node);

  R? visitNamedType(NamedType node);

  R? visitNameWithTypeParameters(NameWithTypeParameters node);

  R? visitNativeClause(NativeClause node);

  R? visitNativeFunctionBody(NativeFunctionBody node);

  R? visitNullAssertPattern(NullAssertPattern node);

  R? visitNullAwareElement(NullAwareElement node);

  R? visitNullCheckPattern(NullCheckPattern node);

  R? visitNullLiteral(NullLiteral node);

  R? visitObjectPattern(ObjectPattern node);

  R? visitParenthesizedExpression(ParenthesizedExpression node);

  R? visitParenthesizedPattern(ParenthesizedPattern node);

  R? visitPartDirective(PartDirective node);

  R? visitPartOfDirective(PartOfDirective node);

  R? visitPatternAssignment(PatternAssignment node);

  R? visitPatternField(PatternField node);

  R? visitPatternFieldName(PatternFieldName node);

  R? visitPatternVariableDeclaration(PatternVariableDeclaration node);

  R? visitPatternVariableDeclarationStatement(
    PatternVariableDeclarationStatement node,
  );

  R? visitPostfixExpression(PostfixExpression node);

  R? visitPrefixedIdentifier(PrefixedIdentifier node);

  R? visitPrefixExpression(PrefixExpression node);

  R? visitPrimaryConstructorBody(PrimaryConstructorBody node);

  R? visitPrimaryConstructorDeclaration(PrimaryConstructorDeclaration node);

  R? visitPrimaryConstructorName(PrimaryConstructorName node);

  R? visitPropertyAccess(PropertyAccess node);

  R? visitRecordLiteral(RecordLiteral node);

  R? visitRecordLiteralNamedField(RecordLiteralNamedField node);

  R? visitRecordPattern(RecordPattern node);

  R? visitRecordTypeAnnotation(RecordTypeAnnotation node);

  R? visitRecordTypeAnnotationNamedField(RecordTypeAnnotationNamedField node);

  R? visitRecordTypeAnnotationNamedFields(RecordTypeAnnotationNamedFields node);

  R? visitRecordTypeAnnotationPositionalField(
    RecordTypeAnnotationPositionalField node,
  );

  R? visitRedirectingConstructorInvocation(
    RedirectingConstructorInvocation node,
  );

  R? visitRegularFormalParameter(RegularFormalParameter node);

  R? visitRelationalPattern(RelationalPattern node);

  R? visitRestPatternElement(RestPatternElement node);

  R? visitRethrowExpression(RethrowExpression node);

  R? visitReturnStatement(ReturnStatement node);

  R? visitScriptTag(ScriptTag node);

  R? visitSetOrMapLiteral(SetOrMapLiteral node);

  R? visitShowCombinator(ShowCombinator node);

  R? visitSimpleIdentifier(SimpleIdentifier node);

  R? visitSimpleStringLiteral(SimpleStringLiteral node);

  R? visitSpreadElement(SpreadElement node);

  R? visitStringInterpolation(StringInterpolation node);

  R? visitSuperConstructorInvocation(SuperConstructorInvocation node);

  R? visitSuperExpression(SuperExpression node);

  R? visitSuperFormalParameter(SuperFormalParameter node);

  R? visitSwitchCase(SwitchCase node);

  R? visitSwitchDefault(SwitchDefault node);

  R? visitSwitchExpression(SwitchExpression node);

  R? visitSwitchExpressionCase(SwitchExpressionCase node);

  R? visitSwitchPatternCase(SwitchPatternCase node);

  R? visitSwitchStatement(SwitchStatement node);

  R? visitSymbolLiteral(SymbolLiteral node);

  R? visitThisExpression(ThisExpression node);

  R? visitThrowExpression(ThrowExpression node);

  R? visitTopLevelVariableDeclaration(TopLevelVariableDeclaration node);

  R? visitTryStatement(TryStatement node);

  R? visitTypeArgumentList(TypeArgumentList node);

  R? visitTypeLiteral(TypeLiteral node);

  R? visitTypeParameter(TypeParameter node);

  R? visitTypeParameterList(TypeParameterList node);

  R? visitVariableDeclaration(VariableDeclaration node);

  R? visitVariableDeclarationList(VariableDeclarationList node);

  R? visitVariableDeclarationStatement(VariableDeclarationStatement node);

  R? visitWhenClause(WhenClause node);

  R? visitWhileStatement(WhileStatement node);

  R? visitWildcardPattern(WildcardPattern node);

  R? visitWithClause(WithClause node);

  R? visitYieldStatement(YieldStatement node);
}

/// An object that can be used to visit an AST structure.
///
/// Clients may not extend, implement or mix-in this class. There are classes
/// that implement this interface that provide useful default behaviors in
/// `package:analyzer/dart/ast/visitor.dart`. A couple of the most useful
/// include
/// - SimpleAstVisitor2 which implements every visit method by doing nothing,
/// - RecursiveAstVisitor2 which causes every node in a structure to be visited,
///   and
/// - ThrowingAstVisitor2 which implements every visit method by throwing an
///   exception.
@experimental
@AnalyzerPublicApi(message: 'exported by lib/dart/ast/ast.dart')
abstract class AstVisitor2<R> {
  R? visitAdjacentStrings(AdjacentStrings node);

  R? visitAnnotation(Annotation node);

  @experimental
  R? visitAnonymousBlockBody(AnonymousBlockBody node);

  @experimental
  R? visitAnonymousExpressionBody(AnonymousExpressionBody node);

  @experimental
  R? visitAnonymousMethodInvocation(AnonymousMethodInvocation node);

  R? visitArgumentList(ArgumentList node);

  R? visitAsExpression(AsExpression node);

  R? visitAssertInitializer(AssertInitializer node);

  R? visitAssertStatement(AssertStatement node);

  R? visitAssignedVariablePattern(AssignedVariablePattern node);

  R? visitAwaitExpression(AwaitExpression node);

  @experimental
  R? visitBinaryOperatorInvocation(BinaryOperatorInvocation node);

  R? visitBlock(Block node);

  @experimental
  R? visitBlockEnumDeclarationBody(BlockEnumDeclarationBody node);

  R? visitBlockFunctionBody(BlockFunctionBody node);

  @experimental
  R? visitBlockInstanceDeclarationBody(BlockInstanceDeclarationBody node);

  R? visitBooleanLiteral(BooleanLiteral node);

  R? visitBreakStatement(BreakStatement node);

  @experimental
  R? visitCallInvocation(CallInvocation node);

  R? visitCascadeExpression(CascadeExpression node);

  @experimental
  R? visitCascadeIndexAssignmentTarget(CascadeIndexAssignmentTarget node);

  @experimental
  R? visitCascadeIndexExpression(CascadeIndexExpression node);

  @experimental
  R? visitCascadeMethodInvocation(CascadeMethodInvocation node);

  @experimental
  R? visitCascadePropertyAssignmentTarget(CascadePropertyAssignmentTarget node);

  @experimental
  R? visitCascadePropertyExtraction(CascadePropertyExtraction node);

  @experimental
  R? visitCascadeSection(CascadeSection node);

  R? visitCaseClause(CaseClause node);

  R? visitCastPattern(CastPattern node);

  R? visitCatchClause(CatchClause node);

  R? visitCatchClauseParameter(CatchClauseParameter node);

  @experimental
  R? visitClassDeclaration2(ClassDeclaration2 node);

  @experimental
  R? visitClassTypeAlias2(ClassTypeAlias2 node);

  @experimental
  R? visitCombinatorName(CombinatorName node);

  R? visitComment(Comment node);

  R? visitCommentReference(CommentReference node);

  @experimental
  R? visitCommentReferenceComponent(CommentReferenceComponent node);

  @experimental
  R? visitCommentReferenceTypeArgumentList(
    CommentReferenceTypeArgumentList node,
  );

  R? visitCompilationUnit(CompilationUnit node);

  @experimental
  R? visitCompoundAssignment(CompoundAssignment node);

  R? visitConditionalExpression(ConditionalExpression node);

  R? visitConfiguration(Configuration node);

  R? visitConstantPattern(ConstantPattern node);

  R? visitConstructorFieldInitializer(ConstructorFieldInitializer node);

  @experimental
  R? visitConstructorReference2(ConstructorReference2 node);

  R? visitConstructorSelector(ConstructorSelector node);

  @experimental
  R? visitConstructorTearOff(ConstructorTearOff node);

  @experimental
  R? visitConstructorTypeReference(ConstructorTypeReference node);

  R? visitContinueStatement(ContinueStatement node);

  R? visitDeclaredIdentifier(DeclaredIdentifier node);

  R? visitDeclaredVariablePattern(DeclaredVariablePattern node);

  @experimental
  R? visitDelimitedFormalParameters(DelimitedFormalParameters node);

  @experimental
  R? visitDirectAssignment(DirectAssignment node);

  R? visitDoStatement(DoStatement node);

  @experimental
  R? visitDotShorthandConstructorInvocation2(
    DotShorthandConstructorInvocation2 node,
  );

  @experimental
  R? visitDotShorthandMethodInvocation(DotShorthandMethodInvocation node);

  @experimental
  R? visitDotShorthandNameExpression(DotShorthandNameExpression node);

  R? visitDottedName(DottedName node);

  R? visitDoubleLiteral(DoubleLiteral node);

  R? visitEmptyFunctionBody(EmptyFunctionBody node);

  R? visitEmptyStatement(EmptyStatement node);

  R? visitEnumConstantArguments(EnumConstantArguments node);

  @experimental
  R? visitEnumConstantDeclaration2(EnumConstantDeclaration2 node);

  @experimental
  R? visitEnumDeclaration2(EnumDeclaration2 node);

  R? visitExportDirective(ExportDirective node);

  R? visitExpressionFunctionBody(ExpressionFunctionBody node);

  R? visitExpressionStatement(ExpressionStatement node);

  R? visitExtendsClause(ExtendsClause node);

  @experimental
  R? visitExtensionDeclaration2(ExtensionDeclaration2 node);

  R? visitExtensionOnClause(ExtensionOnClause node);

  @experimental
  R? visitExtensionOverride2(ExtensionOverride2 node);

  @experimental
  R? visitExtensionTypeDeclaration2(ExtensionTypeDeclaration2 node);

  @experimental
  R? visitField2(Field2 node);

  R? visitFieldFormalParameter(FieldFormalParameter node);

  @experimental
  R? visitFieldsDeclaration(FieldsDeclaration node);

  R? visitForEachPartsWithDeclaration(ForEachPartsWithDeclaration node);

  R? visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node);

  R? visitForEachPartsWithPattern(ForEachPartsWithPattern node);

  R? visitForElement(ForElement node);

  R? visitFormalParameterDefaultClause(FormalParameterDefaultClause node);

  R? visitFormalParameterList(FormalParameterList node);

  R? visitForPartsWithDeclarations(ForPartsWithDeclarations node);

  R? visitForPartsWithExpression(ForPartsWithExpression node);

  R? visitForPartsWithPattern(ForPartsWithPattern node);

  R? visitForStatement(ForStatement node);

  R? visitFunctionExpression(FunctionExpression node);

  @experimental
  R? visitFunctionInstantiation(FunctionInstantiation node);

  @experimental
  R? visitFunctionTypeAlias2(FunctionTypeAlias2 node);

  R? visitFunctionTypedFormalParameterSuffix(
    FunctionTypedFormalParameterSuffix node,
  );

  R? visitGenericFunctionType(GenericFunctionType node);

  @experimental
  R? visitGenericTypeAlias2(GenericTypeAlias2 node);

  @experimental
  R? visitGetterDeclaration(GetterDeclaration node);

  R? visitGuardedPattern(GuardedPattern node);

  R? visitHideCombinator(HideCombinator node);

  R? visitIfElement(IfElement node);

  @experimental
  R? visitIfNull(IfNull node);

  @experimental
  R? visitIfNullAssignment(IfNullAssignment node);

  R? visitIfStatement(IfStatement node);

  R? visitImplementsClause(ImplementsClause node);

  @experimental
  R? visitImplicitCallTearOff(ImplicitCallTearOff node);

  @experimental
  R? visitImplicitFunctionInstantiation(ImplicitFunctionInstantiation node);

  R? visitImportDirective(ImportDirective node);

  @experimental
  R? visitImportPrefixedAssignmentTarget(ImportPrefixedAssignmentTarget node);

  @experimental
  R? visitImportPrefixedFunctionInvocation(
    ImportPrefixedFunctionInvocation node,
  );

  @experimental
  R? visitImportPrefixedNameExpression(ImportPrefixedNameExpression node);

  R? visitImportPrefixReference(ImportPrefixReference node);

  @experimental
  R? visitInBodyConstructorDeclaration(InBodyConstructorDeclaration node);

  @experimental
  R? visitIncrementOrDecrementExpression(IncrementOrDecrementExpression node);

  R? visitIntegerLiteral(IntegerLiteral node);

  R? visitInterpolationExpression(InterpolationExpression node);

  R? visitInterpolationString(InterpolationString node);

  @experimental
  R? visitInvalidExpressionAssignmentTarget(
    InvalidExpressionAssignmentTarget node,
  );

  @experimental
  R? visitInvalidExtensionOverrideAssignmentTarget(
    InvalidExtensionOverrideAssignmentTarget node,
  );

  @experimental
  R? visitInvalidExtensionOverrideExpression(
    InvalidExtensionOverrideExpression node,
  );

  @experimental
  R? visitInvalidSuperAssignmentTarget(InvalidSuperAssignmentTarget node);

  @experimental
  R? visitInvalidSuperExpression(InvalidSuperExpression node);

  R? visitIsExpression(IsExpression node);

  R? visitLabel(Label node);

  R? visitLabeledStatement(LabeledStatement node);

  R? visitLabelReference(LabelReference node);

  R? visitLibraryDirective(LibraryDirective node);

  R? visitListLiteral(ListLiteral node);

  R? visitListPattern(ListPattern node);

  @experimental
  R? visitLocalFunctionDeclaration(LocalFunctionDeclaration node);

  @experimental
  R? visitLocalVariable(LocalVariable node);

  @experimental
  R? visitLocalVariablesDeclaration(LocalVariablesDeclaration node);

  @experimental
  R? visitLocalVariablesDeclarationStatement(
    LocalVariablesDeclarationStatement node,
  );

  @experimental
  R? visitLogicalAnd(LogicalAnd node);

  R? visitLogicalAndPattern(LogicalAndPattern node);

  @experimental
  R? visitLogicalNot(LogicalNot node);

  @experimental
  R? visitLogicalOr(LogicalOr node);

  R? visitLogicalOrPattern(LogicalOrPattern node);

  R? visitMapLiteralEntry(MapLiteralEntry node);

  R? visitMapPattern(MapPattern node);

  R? visitMapPatternEntry(MapPatternEntry node);

  @experimental
  R? visitMethodDeclaration2(MethodDeclaration2 node);

  @experimental
  R? visitMixinDeclaration2(MixinDeclaration2 node);

  R? visitMixinOnClause(MixinOnClause node);

  R? visitNamedArgument(NamedArgument node);

  R? visitNamedType(NamedType node);

  R? visitNameWithTypeParameters(NameWithTypeParameters node);

  R? visitNativeClause(NativeClause node);

  R? visitNativeFunctionBody(NativeFunctionBody node);

  @experimental
  R? visitNullAssertionExpression(NullAssertionExpression node);

  R? visitNullAssertPattern(NullAssertPattern node);

  R? visitNullAwareElement(NullAwareElement node);

  R? visitNullCheckPattern(NullCheckPattern node);

  R? visitNullLiteral(NullLiteral node);

  R? visitObjectPattern(ObjectPattern node);

  @experimental
  R? visitOperatorDeclaration(OperatorDeclaration node);

  R? visitParenthesizedExpression(ParenthesizedExpression node);

  R? visitParenthesizedPattern(ParenthesizedPattern node);

  @experimental
  R? visitParsedCascadeName(ParsedCascadeName node);

  @experimental
  R? visitParsedDotShorthandExpression(ParsedDotShorthandExpression node);

  @experimental
  R? visitParsedDotShorthandName(ParsedDotShorthandName node);

  @experimental
  R? visitParsedNameAccess(ParsedNameAccess node);

  @experimental
  R? visitParsedNameAccessAssignmentTarget(
    ParsedNameAccessAssignmentTarget node,
  );

  @experimental
  R? visitParsedTypeArguments(ParsedTypeArguments node);

  @experimental
  R? visitParsedUnqualifiedName(ParsedUnqualifiedName node);

  @experimental
  R? visitParsedValueArguments(ParsedValueArguments node);

  R? visitPartDirective(PartDirective node);

  R? visitPartOfDirective(PartOfDirective node);

  R? visitPatternAssignment(PatternAssignment node);

  R? visitPatternField(PatternField node);

  R? visitPatternFieldName(PatternFieldName node);

  R? visitPatternVariableDeclaration(PatternVariableDeclaration node);

  R? visitPatternVariableDeclarationStatement(
    PatternVariableDeclarationStatement node,
  );

  @experimental
  R? visitPrimaryConstructorBody2(PrimaryConstructorBody2 node);

  R? visitPrimaryConstructorDeclaration(PrimaryConstructorDeclaration node);

  R? visitPrimaryConstructorName(PrimaryConstructorName node);

  @experimental
  R? visitReceiverIndexAssignmentTarget(ReceiverIndexAssignmentTarget node);

  @experimental
  R? visitReceiverIndexExpression(ReceiverIndexExpression node);

  @experimental
  R? visitReceiverMethodInvocation(ReceiverMethodInvocation node);

  @experimental
  R? visitReceiverPropertyAssignmentTarget(
    ReceiverPropertyAssignmentTarget node,
  );

  @experimental
  R? visitReceiverPropertyExtraction(ReceiverPropertyExtraction node);

  R? visitRecordLiteral(RecordLiteral node);

  R? visitRecordLiteralNamedField(RecordLiteralNamedField node);

  R? visitRecordPattern(RecordPattern node);

  R? visitRecordTypeAnnotation(RecordTypeAnnotation node);

  R? visitRecordTypeAnnotationNamedField(RecordTypeAnnotationNamedField node);

  R? visitRecordTypeAnnotationNamedFields(RecordTypeAnnotationNamedFields node);

  R? visitRecordTypeAnnotationPositionalField(
    RecordTypeAnnotationPositionalField node,
  );

  R? visitRedirectingConstructorInvocation(
    RedirectingConstructorInvocation node,
  );

  R? visitRegularFormalParameter(RegularFormalParameter node);

  R? visitRelationalPattern(RelationalPattern node);

  R? visitRestPatternElement(RestPatternElement node);

  R? visitRethrowExpression(RethrowExpression node);

  R? visitReturnStatement(ReturnStatement node);

  R? visitScriptTag(ScriptTag node);

  @experimental
  R? visitSemicolonEnumDeclarationBody(SemicolonEnumDeclarationBody node);

  @experimental
  R? visitSemicolonInstanceDeclarationBody(
    SemicolonInstanceDeclarationBody node,
  );

  R? visitSetOrMapLiteral(SetOrMapLiteral node);

  @experimental
  R? visitSetterDeclaration(SetterDeclaration node);

  R? visitShowCombinator(ShowCombinator node);

  R? visitSimpleStringLiteral(SimpleStringLiteral node);

  R? visitSpreadElement(SpreadElement node);

  @experimental
  R? visitStaticQualifier(StaticQualifier node);

  R? visitStringInterpolation(StringInterpolation node);

  R? visitSuperConstructorInvocation(SuperConstructorInvocation node);

  R? visitSuperFormalParameter(SuperFormalParameter node);

  @experimental
  R? visitSuperReference(SuperReference node);

  R? visitSwitchCase(SwitchCase node);

  R? visitSwitchDefault(SwitchDefault node);

  R? visitSwitchExpression(SwitchExpression node);

  R? visitSwitchExpressionCase(SwitchExpressionCase node);

  R? visitSwitchPatternCase(SwitchPatternCase node);

  R? visitSwitchStatement(SwitchStatement node);

  R? visitSymbolLiteral(SymbolLiteral node);

  R? visitThisExpression(ThisExpression node);

  R? visitThrowExpression(ThrowExpression node);

  @experimental
  R? visitTopLevelFunctionDeclaration(TopLevelFunctionDeclaration node);

  @experimental
  R? visitTopLevelGetterDeclaration(TopLevelGetterDeclaration node);

  @experimental
  R? visitTopLevelSetterDeclaration(TopLevelSetterDeclaration node);

  @experimental
  R? visitTopLevelVariable2(TopLevelVariable2 node);

  @experimental
  R? visitTopLevelVariablesDeclaration(TopLevelVariablesDeclaration node);

  R? visitTryStatement(TryStatement node);

  R? visitTypeArgumentList(TypeArgumentList node);

  R? visitTypeLiteral(TypeLiteral node);

  R? visitTypeParameter(TypeParameter node);

  R? visitTypeParameterList(TypeParameterList node);

  @experimental
  R? visitTypeQualifiedConstructorInvocation(
    TypeQualifiedConstructorInvocation node,
  );

  @experimental
  R? visitUnaryOperatorInvocation(UnaryOperatorInvocation node);

  @experimental
  R? visitUnqualifiedFunctionInvocation(UnqualifiedFunctionInvocation node);

  @experimental
  R? visitUnqualifiedNameAssignmentTarget(UnqualifiedNameAssignmentTarget node);

  @experimental
  R? visitUnqualifiedNameExpression(UnqualifiedNameExpression node);

  R? visitWhenClause(WhenClause node);

  R? visitWhileStatement(WhileStatement node);

  R? visitWildcardPattern(WildcardPattern node);

  R? visitWithClause(WithClause node);

  R? visitYieldStatement(YieldStatement node);
}
