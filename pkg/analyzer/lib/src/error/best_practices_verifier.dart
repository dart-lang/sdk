// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/analysis_options.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/constant/value.dart' hide ConstructorInvocation;
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/extensions.dart';
import 'package:analyzer/src/dart/element/inheritance_manager3.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/element/type_provider.dart';
import 'package:analyzer/src/dart/element/type_system.dart';
import 'package:analyzer/src/dart/resolver/scope.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/annotation_verifier.dart';
import 'package:analyzer/src/error/codes.dart';
import 'package:analyzer/src/error/deprecated_functionality_verifier.dart';
import 'package:analyzer/src/error/deprecated_member_use_verifier.dart';
import 'package:analyzer/src/error/do_not_submit_member_use_verifier.dart';
import 'package:analyzer/src/error/doc_comment_verifier.dart';
import 'package:analyzer/src/error/element_usage_detector.dart';
import 'package:analyzer/src/error/element_usage_frontier_detector.dart';
import 'package:analyzer/src/error/error_handler_verifier.dart';
import 'package:analyzer/src/error/experimental_member_use_verifier.dart';
import 'package:analyzer/src/error/immutable_verifier.dart';
import 'package:analyzer/src/error/listener.dart';
import 'package:analyzer/src/error/must_call_super_verifier.dart';
import 'package:analyzer/src/error/null_safe_api_verifier.dart';
import 'package:analyzer/src/error/widget_preview_verifier.dart';
import 'package:analyzer/src/utilities/extensions/ast.dart';
import 'package:analyzer/src/utilities/extensions/element.dart';
import 'package:analyzer/src/utilities/extensions/object.dart';
import 'package:analyzer/src/workspace/workspace.dart';
import 'package:meta/meta.dart';

/// Instances of the class `BestPracticesVerifier` traverse an AST structure
/// looking for violations of Dart best practices.
class BestPracticesVerifier extends UnifyingAstVisitor2<void> {
  /// The class containing the AST nodes being visited, or `null` if we are not
  /// in the scope of a class.
  InterfaceElement? _enclosingClass;

  /// A flag indicating whether a surrounding member is annotated as
  /// `@doNotStore`.
  bool _inDoNotStoreMember = false;

  /// The diagnostic reporter by which diagnostics will be reported.
  final DiagnosticReporter _diagnosticReporter;

  /// The type [Null].
  final InterfaceType _nullType;

  /// The type system primitives.
  final TypeSystemImpl _typeSystem;

  /// The current library.
  final LibraryElementImpl _currentLibrary;

  final AnnotationVerifier _annotationVerifier;

  final DeprecatedFunctionalityVerifier _deprecatedFunctionalityVerifier;

  final ElementUsageFrontierDetectorV2 _elementUsageFrontierDetector;

  final ErrorHandlerVerifier _errorHandlerVerifier;

  late final ImmutableVerifier _immutableVerifier = ImmutableVerifier(
    _diagnosticReporter,
  );

  final _InvalidAccessVerifier _invalidAccessVerifier;

  final MustCallSuperVerifier _mustCallSuperVerifier;

  final NullSafeApiVerifier _nullSafeApiVerifier;

  late final DocCommentVerifier _docCommentVerifier = DocCommentVerifier(
    _diagnosticReporter,
  );

  final WidgetPreviewVerifier _widgetPreviewVerifier;

  /// The [WorkspacePackageImpl] in which [_currentLibrary] is declared.
  final WorkspacePackageImpl? _workspacePackage;

  /// True if inference failures should be reported, otherwise false.
  final bool _strictInference;

  /// Whether [_currentLibrary] is part of its containing package's public API.
  late final bool _inPackagePublicApi =
      _workspacePackage != null &&
      _workspacePackage.sourceIsInPublicApi(_currentLibrary.source);

  late final InheritanceManager3 _inheritanceManager =
      _currentLibrary.internal.inheritanceManager;

  /// Whether we are currently in a primary constructor declaration.
  bool _inPrimaryConstructorDeclaration = false;

  new(
    this._diagnosticReporter,
    TypeProviderImpl typeProvider,
    this._currentLibrary, {
    required TypeSystemImpl typeSystem,
    required AnalysisOptions analysisOptions,
    required WorkspacePackageImpl? workspacePackage,
    required bool inTestDirectory,
  }) : _nullType = typeProvider.nullType,
       _typeSystem = typeSystem,
       _strictInference = analysisOptions.strictInference,
       _annotationVerifier = AnnotationVerifier(
         _diagnosticReporter,
         _currentLibrary,
         workspacePackage,
       ),
       _deprecatedFunctionalityVerifier = DeprecatedFunctionalityVerifier(
         _diagnosticReporter,
         _currentLibrary,
       ),
       _elementUsageFrontierDetector = ElementUsageFrontierDetectorV2(
         workspacePackage: workspacePackage,
         usagesAndReporters: [
           UsageSetAndReporter(
             const DeprecatedElementUsageSet(),
             DeprecatedElementUsageReporter(
               diagnosticReporter: _diagnosticReporter,
             ),
           ),
           UsageSetAndReporter(
             const ExperimentalElementUsageSet(),
             ExperimentalElementUsageReporter(
               diagnosticReporter: _diagnosticReporter,
             ),
           ),
           UsageSetAndReporter(
             const DoNotSubmitElementUsageSet(),
             DoNotSubmitElementUsageReporter(
               diagnosticReporter: _diagnosticReporter,
             ),
           ),
         ],
       ),
       _errorHandlerVerifier = ErrorHandlerVerifier(
         _diagnosticReporter,
         typeProvider,
         typeSystem,
         strictCasts: analysisOptions.strictCasts,
       ),
       _invalidAccessVerifier = _InvalidAccessVerifier(
         _diagnosticReporter,
         _currentLibrary,
         workspacePackage,
         inTestDirectory: inTestDirectory,
       ),
       _mustCallSuperVerifier = MustCallSuperVerifier(_diagnosticReporter),
       _nullSafeApiVerifier = NullSafeApiVerifier(
         _diagnosticReporter,
         typeSystem,
       ),
       _widgetPreviewVerifier = WidgetPreviewVerifier(_diagnosticReporter),
       _workspacePackage = workspacePackage {
    _elementUsageFrontierDetector.pushElement(_currentLibrary);
    _inDoNotStoreMember = _currentLibrary.metadata.hasDoNotStore;
  }

  @override
  void visitAnnotation(Annotation node) {
    _annotationVerifier.checkAnnotation(node);
    _widgetPreviewVerifier.checkAnnotation(node);
    super.visitAnnotation(node);
  }

  @override
  void visitAsExpression(AsExpression node) {
    if (_isUnnecessaryCast(node, _typeSystem)) {
      _diagnosticReporter.report(diag.unnecessaryCast.at(node));
    }
    var type = node.type.type;
    if (type != null &&
        _typeSystem.isNonNullable(type) &&
        node.expression2.typeOrThrow.isDartCoreNull) {
      _diagnosticReporter.report(diag.castFromNullAlwaysFails.at(node));
    }
    super.visitAsExpression(node);
  }

  @override
  void visitBinaryOperatorInvocation(
    covariant BinaryOperatorInvocationImpl node,
  ) {
    _elementUsageFrontierDetector.binaryOperatorInvocation(node);
    _checkForInvariantNanComparison(node);
    _checkForInvariantNullComparison(node);
    _invalidAccessVerifier.verifyBinary(node);
    super.visitBinaryOperatorInvocation(node);
  }

  @override
  void visitCallInvocation(CallInvocation node) {
    _elementUsageFrontierDetector.callInvocation(node);
    super.visitCallInvocation(node);
  }

  @override
  void visitCascadeIndexExpression(CascadeIndexExpression node) {
    _elementUsageFrontierDetector.indexExpression2(node);
    super.visitCascadeIndexExpression(node);
  }

  @override
  void visitCascadeMethodInvocation(
    covariant CascadeMethodInvocationImpl node,
  ) {
    _elementUsageFrontierDetector.namedFunctionInvocation(node);
    _deprecatedFunctionalityVerifier.namedFunctionInvocation(node);
    if (node.parent2 case CascadeSectionImpl(
      parent2: CascadeExpressionImpl(:ExpressionImpl target2),
    )) {
      _errorHandlerVerifier.verifyNamedFunctionInvocation(node, target2);
      _nullSafeApiVerifier.namedFunctionInvocation(node, target2);
    }
    super.visitCascadeMethodInvocation(node);
  }

  @override
  void visitCastPattern(CastPattern node) {
    var type = node.type.type;
    var matchedValueType = node.matchedValueType;
    if (type != null &&
        _typeSystem.isNonNullable(type) &&
        matchedValueType != null &&
        matchedValueType.isDartCoreNull) {
      _diagnosticReporter.report(diag.castFromNullAlwaysFails.at(node));
    }
    super.visitCastPattern(node);
  }

  @override
  void visitCatchClause(CatchClause node) {
    super.visitCatchClause(node);
    _checkForNullableTypeInCatchClause(node);
  }

  @override
  void visitClassDeclaration2(covariant ClassDeclaration2Impl node) {
    var element = node.declaredFragment!.element;

    _enclosingClass = element;
    _invalidAccessVerifier._enclosingClass = element;

    bool wasInDoNotStoreMember = _inDoNotStoreMember;
    _deprecatedFunctionalityVerifier.classDeclaration(node);
    _elementUsageFrontierDetector.pushElement(element);
    if (element.metadata.hasDoNotStore) {
      _inDoNotStoreMember = true;
    }

    try {
      _immutableVerifier.checkDeclaration(
        node,
        nameToken: node.namePart.typeName,
      );
      _checkForInvalidSealedSuperclass(node);
      _checkWithClauseForNonVirtualOverrides(
        node.declaredFragment!,
        node.withClause,
      );
      super.visitClassDeclaration2(node);
    } finally {
      _enclosingClass = null;
      _invalidAccessVerifier._enclosingClass = null;
      _elementUsageFrontierDetector.popElement();
      _inDoNotStoreMember = wasInDoNotStoreMember;
    }
  }

  @override
  void visitClassTypeAlias2(covariant ClassTypeAlias2Impl node) {
    _immutableVerifier.checkDeclaration(node, nameToken: node.name);
    _checkForInvalidSealedSuperclass(node);
    _checkWithClauseForNonVirtualOverrides(
      node.declaredFragment!,
      node.withClause,
    );
    _deprecatedFunctionalityVerifier.classTypeAlias(node);
    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);

    try {
      super.visitClassTypeAlias2(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitCombinatorName(CombinatorName node) {
    _elementUsageFrontierDetector.combinatorName(node);
    _invalidAccessVerifier.verifyCombinatorName(node);
  }

  @override
  void visitComment(Comment node) {
    for (var docImport in node.docImports) {
      _docCommentVerifier.docImport(docImport);
    }
    for (var docDirective in node.docDirectives) {
      _docCommentVerifier.docDirective(docDirective);
    }
    for (var commentReference in node.references) {
      _docCommentVerifier.commentReference(commentReference);
    }
    super.visitComment(node);
  }

  @override
  void visitCompoundAssignment(CompoundAssignment node) {
    _elementUsageFrontierDetector.compoundAssignment(node);
    super.visitCompoundAssignment(node);
  }

  @override
  void visitConstantPattern(ConstantPattern node) {
    if (node.expression2.isDoubleNan) {
      _diagnosticReporter.report(diag.unnecessaryNanComparisonFalse.at(node));
    }
    super.visitConstantPattern(node);
  }

  @override
  void visitConstructorReference2(ConstructorReference2 node) {
    _elementUsageFrontierDetector.constructorReference2(node);
    _deprecatedFunctionalityVerifier.constructorReference2(node);
    _invalidAccessVerifier.verifyConstructorReference2(node);
    super.visitConstructorReference2(node);
  }

  @override
  void visitConstructorTearOff(ConstructorTearOff node) {
    _elementUsageFrontierDetector.constructorTearOff(node);
    _deprecatedFunctionalityVerifier.constructorTearOff(node);
    super.visitConstructorTearOff(node);
  }

  @override
  void visitDirectAssignment(DirectAssignment node) {
    _elementUsageFrontierDetector.directAssignment(node);
    super.visitDirectAssignment(node);
  }

  @override
  void visitDotShorthandConstructorInvocation2(
    covariant DotShorthandConstructorInvocation2Impl node,
  ) {
    _deprecatedFunctionalityVerifier.dotShorthandConstructorInvocation2(node);
    _elementUsageFrontierDetector.dotShorthandConstructorInvocation2(node);
    _checkForLiteralConstructorUseInDotShorthand2(node);
    super.visitDotShorthandConstructorInvocation2(node);
  }

  @override
  void visitDotShorthandMethodInvocation(DotShorthandMethodInvocation node) {
    _elementUsageFrontierDetector.dotShorthandMethodInvocation(node);
    _deprecatedFunctionalityVerifier.namedFunctionInvocation(node);
    _invalidAccessVerifier.verifyNamedFunctionInvocation(node);
    super.visitDotShorthandMethodInvocation(node);
  }

  @override
  void visitEnumDeclaration2(covariant EnumDeclaration2Impl node) {
    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);
    _deprecatedFunctionalityVerifier.enumDeclaration(node);

    try {
      _checkWithClauseForNonVirtualOverrides(
        node.declaredFragment!,
        node.withClause,
      );
      super.visitEnumDeclaration2(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitExportDirective(covariant ExportDirectiveImpl node) {
    _elementUsageFrontierDetector.exportDirective(node);
    _checkForInternalExport(node);
    _checkDeprecatedConfigurations(node);
    super.visitExportDirective(node);
  }

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    if (!_invalidAccessVerifier._inTestDirectory) {
      _checkForReturnOfDoNotStore(node.expression2);
    }
    super.visitExpressionFunctionBody(node);
  }

  @override
  void visitExtensionDeclaration2(ExtensionDeclaration2 node) {
    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);

    try {
      super.visitExtensionDeclaration2(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitExtensionOverride2(ExtensionOverride2 node) {
    _elementUsageFrontierDetector.extensionOverride2(node);
    super.visitExtensionOverride2(node);
  }

  @override
  void visitExtensionTypeDeclaration2(ExtensionTypeDeclaration2 node) {
    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);

    try {
      super.visitExtensionTypeDeclaration2(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    _checkForColonDefaultValue(node);
    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);
    _elementUsageFrontierDetector.formalParameter(node);
    _checkFinalParameter(node);
    try {
      super.visitFieldFormalParameter(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitFieldsDeclaration(FieldsDeclaration node) {
    _elementUsageFrontierDetector.pushElement(node.firstVariableElement);

    try {
      super.visitFieldsDeclaration(node);
      for (var field in node.variables) {
        if (!_invalidAccessVerifier._inTestDirectory) {
          _checkForAssignmentOfDoNotStore(field.initializer);
        }

        var element = field.declaredFragment!.element;
        if (element.isStatic) {
          continue;
        }
        var enclosingElement = element.enclosingElement2;
        if (enclosingElement is! InterfaceElement) {
          continue;
        }

        _checkOverriddenNonVirtualField(
          element,
          enclosingElement: enclosingElement,
          memberName: field.name.lexeme,
          errorEntity: field.name,
        );
      }
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node) {
    _elementUsageFrontierDetector.forEachPartsWithIdentifier(node);
    super.visitForEachPartsWithIdentifier(node);
  }

  @override
  void visitFunctionExpression(covariant FunctionExpressionImpl node) {
    var body = node.body;
    if (!node.wasFunctionTypeSupplied) {
      _checkStrictInferenceInParameters(node.parameters, body: node.body);
    }
    _checkForUnnecessarySetLiteral(body, node);
    super.visitFunctionExpression(node);
  }

  @override
  void visitFunctionTypeAlias2(FunctionTypeAlias2 node) {
    _checkStrictInferenceReturnType(node.returnType, node, node.name.lexeme);
    _checkStrictInferenceInParameters(node.parameters);
    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);

    try {
      super.visitFunctionTypeAlias2(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitGenericFunctionType(GenericFunctionType node) {
    // GenericTypeAlias2 is handled in [visitGenericTypeAlias2], where a proper
    // name can be reported in any message.
    if (node.parent2 is! GenericTypeAlias2) {
      _checkStrictInferenceReturnType(node.returnType, node, node.toString());
    }
    super.visitGenericFunctionType(node);
  }

  @override
  void visitGenericTypeAlias2(covariant GenericTypeAlias2Impl node) {
    if (node.type case GenericFunctionType type) {
      _checkStrictInferenceReturnType(type.returnType, node, node.name.lexeme);
    }
    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);

    try {
      super.visitGenericTypeAlias2(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitGetterDeclaration(covariant GetterDeclarationImpl node) {
    _visitMethodDeclaration(node, () => super.visitGetterDeclaration(node));
  }

  @override
  void visitIfNullAssignment(IfNullAssignment node) {
    _elementUsageFrontierDetector.ifNullAssignment(node);
    super.visitIfNullAssignment(node);
  }

  @override
  void visitImportDirective(ImportDirective node) {
    _elementUsageFrontierDetector.importDirective(node);
    var import = node.libraryImport;
    if (import != null && import.prefix?.isDeferred == true) {
      _checkForLoadLibraryFunction(node, import);
    }
    _invalidAccessVerifier.verifyImport(node);
    _checkDeprecatedConfigurations(node);

    super.visitImportDirective(node);
  }

  @override
  void visitImportPrefixedFunctionInvocation(
    covariant ImportPrefixedFunctionInvocationImpl node,
  ) {
    _elementUsageFrontierDetector.namedFunctionInvocation(node);
    _deprecatedFunctionalityVerifier.namedFunctionInvocation(node);
    _invalidAccessVerifier.verifyNamedFunctionInvocation(node);
    super.visitImportPrefixedFunctionInvocation(node);
  }

  @override
  void visitInBodyConstructorDeclaration(
    covariant InBodyConstructorDeclaration node,
  ) {
    _checkStrictInferenceInParameters(
      node.formalParameters,
      body: node.body,
      initializers: node.initializers,
    );
    var element = node.declaredFragment!.element;
    _elementUsageFrontierDetector.pushElement(element);
    _elementUsageFrontierDetector.constructorDeclaration(node);

    _deprecatedFunctionalityVerifier.constructorDeclaration(node);

    try {
      super.visitInBodyConstructorDeclaration(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitIncrementOrDecrementExpression(
    covariant IncrementOrDecrementExpressionImpl node,
  ) {
    _elementUsageFrontierDetector.incrementOrDecrement(node);
    node.visitChildren2(this);
  }

  @override
  void visitIsExpression(covariant IsExpressionImpl node) {
    _checkAllTypeChecks(node);
    super.visitIsExpression(node);
  }

  @override
  void visitLocalFunctionDeclaration(
    covariant LocalFunctionDeclarationImpl node,
  ) {
    var wasInDoNotStoreMember = _inDoNotStoreMember;
    var element = node.declaredFragment!.element;
    _elementUsageFrontierDetector.pushElement(element);
    if (element.metadata.hasDoNotStore) {
      _inDoNotStoreMember = true;
    }
    try {
      // TODO(srawlins): Check strict-inference return type on recursive
      // local functions.
      _checkStrictInferenceInParameters(node.formalParameters, body: node.body);
      if (node.body case ExpressionFunctionBodyImpl body) {
        _checkForUnnecessarySetLiteralWithReturnType(
          body,
          node.returnType?.type,
        );
      }
      super.visitLocalFunctionDeclaration(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
      _inDoNotStoreMember = wasInDoNotStoreMember;
    }
  }

  @override
  void visitMethodDeclaration2(covariant MethodDeclaration2Impl node) {
    _visitMethodDeclaration(node, () => super.visitMethodDeclaration2(node));
  }

  @override
  void visitMixinDeclaration2(covariant MixinDeclaration2Impl node) {
    var element = node.declaredFragment!.element;

    _enclosingClass = element;
    _invalidAccessVerifier._enclosingClass = _enclosingClass;

    _deprecatedFunctionalityVerifier.mixinDeclaration(node);
    _elementUsageFrontierDetector.pushElement(element);

    try {
      _immutableVerifier.checkDeclaration(node, nameToken: node.name);
      _checkForInvalidSealedSuperclass(node);
      super.visitMixinDeclaration2(node);
    } finally {
      _enclosingClass = null;
      _invalidAccessVerifier._enclosingClass = null;
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    _invalidAccessVerifier.verifyNamedArgument(node);
    super.visitNamedArgument(node);
  }

  @override
  void visitNamedType(NamedType node) {
    _elementUsageFrontierDetector.namedType(node);
    _invalidAccessVerifier.verifyNamedType(node);
    var question = node.question;
    if (question != null) {
      var type = node.typeOrThrow;
      // Only report non-aliased, non-user-defined `Null?` and `dynamic?`. Do
      // not report synthetic `dynamic` in place of an unresolved type.
      if ((type is InterfaceType && type.element == _nullType.element ||
              (type is DynamicType && node.name.lexeme == 'dynamic')) &&
          type.alias == null) {
        _diagnosticReporter.report(
          diag.unnecessaryQuestionMark
              .withArguments(typeName: node.qualifiedName)
              .at(question),
        );
      }
    }
    super.visitNamedType(node);
  }

  @override
  void visitNode(AstNode node) {
    if (node is NameExpression) {
      _elementUsageFrontierDetector.nameExpression(node);
      _invalidAccessVerifier.verifyNameExpression(node);
    } else if (node is NamedAssignmentTarget) {
      _invalidAccessVerifier.verifyNamedAssignmentTarget(node);
    }
    node.visitChildren2(this);
  }

  @override
  void visitNullAssertionExpression(NullAssertionExpression node) {
    if (node.operand.typeOrThrow.isDartCoreNull) {
      _diagnosticReporter.report(diag.nullCheckAlwaysFails.at(node));
    }
    super.visitNullAssertionExpression(node);
  }

  @override
  void visitOperatorDeclaration(covariant OperatorDeclarationImpl node) {
    _visitMethodDeclaration(node, () => super.visitOperatorDeclaration(node));
  }

  @override
  void visitPatternField(covariant PatternFieldImpl node) {
    _elementUsageFrontierDetector.patternField(node);
    _invalidAccessVerifier.verifyPatternField(node);
    super.visitPatternField(node);
  }

  @override
  void visitPrimaryConstructorBody2(PrimaryConstructorBody2 node) {
    var element = node.declaration?.declaredFragment!.element;
    _elementUsageFrontierDetector.pushElement(element);
    // TODO(srawlins): Account for @doNotStore, as in
    // `visitLocalFunctionDeclaration`.
    super.visitPrimaryConstructorBody2(node);
    _elementUsageFrontierDetector.popElement();
  }

  @override
  void visitPrimaryConstructorDeclaration(PrimaryConstructorDeclaration node) {
    _inPrimaryConstructorDeclaration = true;
    _checkStrictInferenceInParameters(node.formalParameters);
    _deprecatedFunctionalityVerifier.primaryConstructorDeclaration(node);
    for (var parameter in node.formalParameters.allFormalParameters) {
      var element = parameter.declaredFragment?.element;
      if (element is! FieldFormalParameterElement || !element.isDeclaring) {
        continue;
      }
      var field = element.field;
      var name = parameter.name;
      if (field == null || name == null) {
        continue;
      }
      var enclosingElement = field.enclosingElement2;
      if (enclosingElement is InterfaceElement) {
        _checkOverriddenNonVirtualField(
          field,
          enclosingElement: enclosingElement,
          memberName: name.lexeme,
          errorEntity: name,
        );
      }
    }
    super.visitPrimaryConstructorDeclaration(node);
    _inPrimaryConstructorDeclaration = false;
  }

  @override
  void visitReceiverIndexExpression(ReceiverIndexExpression node) {
    _elementUsageFrontierDetector.indexExpression2(node);
    super.visitReceiverIndexExpression(node);
  }

  @override
  void visitReceiverMethodInvocation(
    covariant ReceiverMethodInvocationImpl node,
  ) {
    _elementUsageFrontierDetector.namedFunctionInvocation(node);
    _deprecatedFunctionalityVerifier.namedFunctionInvocation(node);
    if (node.receiver case ExpressionImpl receiver) {
      _errorHandlerVerifier.verifyNamedFunctionInvocation(node, receiver);
      _nullSafeApiVerifier.namedFunctionInvocation(node, receiver);
    }
    _invalidAccessVerifier.verifyNamedFunctionInvocation(node);
    super.visitReceiverMethodInvocation(node);
  }

  @override
  void visitRedirectingConstructorInvocation(
    RedirectingConstructorInvocation node,
  ) {
    _elementUsageFrontierDetector.redirectingConstructorInvocation(node);
    super.visitRedirectingConstructorInvocation(node);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    _checkForColonDefaultValue(node);

    if (node.functionTypedSuffix case var functionTypedSuffix?) {
      _checkStrictInferenceReturnType(node.type, node, node.name?.lexeme ?? '');
      _checkStrictInferenceInParameters(functionTypedSuffix.formalParameters);
    }

    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);
    _elementUsageFrontierDetector.formalParameter(node);

    try {
      super.visitRegularFormalParameter(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    if (!_invalidAccessVerifier._inTestDirectory) {
      _checkForReturnOfDoNotStore(node.expression2);
    }
    super.visitReturnStatement(node);
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    _checkForDuplications(node);
    super.visitSetOrMapLiteral(node);
  }

  @override
  void visitSetterDeclaration(covariant SetterDeclarationImpl node) {
    _visitMethodDeclaration(node, () => super.visitSetterDeclaration(node));
  }

  @override
  void visitStaticQualifier(StaticQualifier node) {
    _elementUsageFrontierDetector.staticQualifier(node);
    _invalidAccessVerifier.verifyStaticQualifier(node);
    super.visitStaticQualifier(node);
  }

  @override
  void visitSuperConstructorInvocation(SuperConstructorInvocation node) {
    _elementUsageFrontierDetector.superConstructorInvocation(node);
    _invalidAccessVerifier.verifySuperConstructorInvocation(node);
    super.visitSuperConstructorInvocation(node);
  }

  @override
  void visitSuperFormalParameter(SuperFormalParameter node) {
    _checkForColonDefaultValue(node);
    _elementUsageFrontierDetector.pushElement(node.declaredFragment!.element);
    _elementUsageFrontierDetector.superFormalParameter(node);
    _checkFinalParameter(node);
    try {
      super.visitSuperFormalParameter(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitTopLevelFunctionDeclaration(
    covariant TopLevelFunctionDeclarationImpl node,
  ) {
    var wasInDoNotStoreMember = _inDoNotStoreMember;
    var element = node.declaredFragment!.element;
    _elementUsageFrontierDetector.pushElement(element);
    if (element.metadata.hasDoNotStore) {
      _inDoNotStoreMember = true;
    }
    try {
      _checkStrictInferenceReturnType(node.returnType, node, node.name.lexeme);
      _checkStrictInferenceInParameters(node.formalParameters, body: node.body);
      if (node.body case ExpressionFunctionBodyImpl body) {
        _checkForUnnecessarySetLiteralWithReturnType(
          body,
          node.returnType?.type,
        );
      }
      super.visitTopLevelFunctionDeclaration(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
      _inDoNotStoreMember = wasInDoNotStoreMember;
    }
  }

  @override
  void visitTopLevelGetterDeclaration(
    covariant TopLevelGetterDeclarationImpl node,
  ) {
    var wasInDoNotStoreMember = _inDoNotStoreMember;
    var element = node.declaredFragment!.element;
    _elementUsageFrontierDetector.pushElement(element);
    if (element.metadata.hasDoNotStore) {
      _inDoNotStoreMember = true;
    }
    try {
      _checkStrictInferenceReturnType(node.returnType, node, node.name.lexeme);
      _checkStrictInferenceInParameters(
        node.recoveryFormalParameters,
        body: node.body,
      );
      if (node.body case ExpressionFunctionBodyImpl body) {
        _checkForUnnecessarySetLiteralWithReturnType(
          body,
          node.returnType?.type,
        );
      }
      super.visitTopLevelGetterDeclaration(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
      _inDoNotStoreMember = wasInDoNotStoreMember;
    }
  }

  @override
  void visitTopLevelSetterDeclaration(
    covariant TopLevelSetterDeclarationImpl node,
  ) {
    var wasInDoNotStoreMember = _inDoNotStoreMember;
    var element = node.declaredFragment!.element;
    _elementUsageFrontierDetector.pushElement(element);
    if (element.metadata.hasDoNotStore) {
      _inDoNotStoreMember = true;
    }
    try {
      _checkStrictInferenceInParameters(node.formalParameters, body: node.body);
      if (node.body case ExpressionFunctionBodyImpl body) {
        _checkForUnnecessarySetLiteralWithReturnType(
          body,
          node.returnType?.type,
        );
      }
      super.visitTopLevelSetterDeclaration(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
      _inDoNotStoreMember = wasInDoNotStoreMember;
    }
  }

  @override
  void visitTopLevelVariablesDeclaration(TopLevelVariablesDeclaration node) {
    _elementUsageFrontierDetector.pushElement(node.firstVariableElement);

    if (!_invalidAccessVerifier._inTestDirectory) {
      for (var variable in node.variables) {
        _checkForAssignmentOfDoNotStore(variable.initializer);
      }
    }

    try {
      super.visitTopLevelVariablesDeclaration(node);
    } finally {
      _elementUsageFrontierDetector.popElement();
    }
  }

  @override
  void visitTypeQualifiedConstructorInvocation(
    covariant TypeQualifiedConstructorInvocationImpl node,
  ) {
    _elementUsageFrontierDetector.constructorInvocation(node);
    _deprecatedFunctionalityVerifier.constructorInvocation(node);
    _nullSafeApiVerifier.constructorInvocation(node);
    _checkForLiteralConstructorUse(node);
    super.visitTypeQualifiedConstructorInvocation(node);
  }

  @override
  void visitUnaryOperatorInvocation(UnaryOperatorInvocation node) {
    _elementUsageFrontierDetector.unaryOperatorInvocation(node);
    super.visitUnaryOperatorInvocation(node);
  }

  @override
  void visitUnqualifiedFunctionInvocation(
    covariant UnqualifiedFunctionInvocationImpl node,
  ) {
    _elementUsageFrontierDetector.namedFunctionInvocation(node);
    _deprecatedFunctionalityVerifier.namedFunctionInvocation(node);
    _invalidAccessVerifier.verifyNamedFunctionInvocation(node);
    super.visitUnqualifiedFunctionInvocation(node);
  }

  /// Checks for the passed [IsExpression] for the unnecessary type check
  /// warning codes as well as null checks expressed using an
  /// [IsExpression].
  ///
  /// Returns `true` if a warning code is generated on [node].
  /// See [diag.typeCheckIsNotNull],
  /// [diag.typeCheckIsNull],
  /// [diag.unnecessaryTypeCheckTrue], and
  /// [diag.unnecessaryTypeCheckFalse].
  bool _checkAllTypeChecks(IsExpressionImpl node) {
    var leftNode = node.expression2;
    var leftType = leftNode.typeOrThrow;

    var rightNode = node.type;
    var rightType = rightNode.typeOrThrow;

    void report() {
      _diagnosticReporter.report(
        (node.notOperator == null
                ? diag.unnecessaryTypeCheckTrue
                : diag.unnecessaryTypeCheckFalse)
            .at(node),
      );
    }

    // `cannotResolve is X` or `cannotResolve is! X`
    if (leftType is InvalidType) {
      return false;
    }

    // `is dynamic` or `is! dynamic`
    if (rightType is DynamicType) {
      report();
      return true;
    }

    // `is CannotResolveType` or `is! CannotResolveType`
    if (rightType is InvalidType) {
      return false;
    }

    // `is Null` or `is! Null`
    if (rightType.isDartCoreNull) {
      if (leftNode is NullLiteral) {
        report();
      } else {
        _diagnosticReporter.report(
          (node.notOperator == null
                  ? diag.typeCheckIsNull
                  : diag.typeCheckIsNotNull)
              .at(node),
        );
      }
      return true;
    }

    if (_typeSystem.isSubtypeOf(leftType, rightType)) {
      report();
      return true;
    }

    return false;
  }

  void _checkDeprecatedConfigurations(NamespaceDirective node) {
    const wasmWebLibraries = {'js_interop', 'js_interop_unsafe', 'ui_web'};
    const deprecatedLibraries = {
      'html',
      'indexed_db',
      'js',
      'js_util',
      'svg',
      'web_audio',
      'web_gl',
    };
    for (var configuration in node.configurations) {
      if (configuration.name.tokens case [
        Token(lexeme: 'dart'),
        Token(lexeme: '.'),
        Token(lexeme: 'library'),
        Token(lexeme: '.'),
        Token(lexeme: var libraryName),
      ]) {
        if (wasmWebLibraries.contains(libraryName)) {
          var value = configuration.value;
          if (value == null || value.stringValue == 'true') {
            // Later configurations cannot be selected on SDKs that support
            // this library, so trailing deprecated web fallbacks are
            // unreachable and unaffected by their removal.
            return;
          }
        } else if (deprecatedLibraries.contains(libraryName)) {
          _diagnosticReporter.atNode(
            configuration.name,
            diag.deprecatedWebConfiguration,
            arguments: [libraryName],
          );
        }
      }
    }
  }

  void _checkFinalParameter(FormalParameter node) {
    if (node.finalKeyword case var finalKeyword?) {
      if (!_inPrimaryConstructorDeclaration) {
        // If we have the erroneous case of `class C(final this.x);` we model
        // the as an initializing formal instead of a declaring parameter, but
        // don't want to report the warning here.
        _diagnosticReporter.report(diag.unnecessaryFinal.at(finalKeyword));
      }
    }
  }

  void _checkForAssignmentOfDoNotStore(Expression? expression) {
    var expressionMap = _getSubExpressionsMarkedDoNotStore(expression);
    for (var entry in expressionMap.entries) {
      // All the elements returned by [_getSubExpressionsMarkedDoNotStore] are
      // named elements, so we can safely assume `entry.value.name` is
      // non-`null`.
      _diagnosticReporter.report(
        diag.assignmentOfDoNotStore
            .withArguments(name: entry.value.name!)
            .at(entry.key),
      );
    }
  }

  void _checkForColonDefaultValue(FormalParameter node) {
    if (node.defaultClause case var defaultClause?) {
      var separator = defaultClause.separator;
      if (node.isNamed && separator.type == TokenType.COLON) {
        // This is a warning in code whose language version is < 3.0, but an
        // error in code whose language version is >= 3.0.
        if (_currentLibrary.languageVersion.effective.major < 3) {
          _diagnosticReporter.report(
            diag.deprecatedColonForDefaultValue.at(separator),
          );
        } else {
          _diagnosticReporter.report(
            diag.obsoleteColonForDefaultValue.at(separator),
          );
        }
      }
    }
  }

  /// Generates hints related to duplicate elements (keys) in sets (maps).
  void _checkForDuplications(SetOrMapLiteral node) {
    // This only checks for top-level elements. If, for, and spread elements
    // that contribute duplicate values are not detected.
    if (node.isConst) {
      // This case is covered by the DiagnosticVerifier.
      return;
    }
    var expressions = node.isSet
        ? node.elements2.whereType<Expression>()
        : node.elements2.whereType<MapLiteralEntry>().map(
            (entry) => entry.key2,
          );
    var alreadySeen = <DartObject>{};
    for (var expression in expressions) {
      var constEvaluation = expression.computeConstantValue();
      if (constEvaluation != null && constEvaluation.diagnostics.isEmpty) {
        var value = constEvaluation.value;
        if (value != null && !alreadySeen.add(value)) {
          var diagnosticCode = node.isSet
              ? diag.equalElementsInSet
              : diag.equalKeysInMap;
          _diagnosticReporter.report(diagnosticCode.at(expression));
        }
      }
    }
  }

  /// Check that the namespace exported by [node] does not include any elements
  /// annotated with `@internal`.
  void _checkForInternalExport(ExportDirectiveImpl node) {
    if (!_inPackagePublicApi) return;

    var libraryExport = node.libraryExport;
    if (libraryExport == null) return;

    var libraryElement = libraryExport.exportedLibrary;
    if (libraryElement == null) return;

    if (libraryElement.metadata.hasInternal) {
      _diagnosticReporter.report(
        diag.invalidExportOfInternalElement
            .withArguments(name: libraryElement.displayName)
            .at(node),
      );
    }
    var exportNamespace = NamespaceBuilder().createExportNamespaceForDirective2(
      libraryExport,
    );
    exportNamespace.definedNames2.forEach((name, element) {
      if (element.isInternal) {
        var errorNode =
            node.combinators
                .whereType<ShowCombinator>()
                .expand((c) => c.names)
                .where((n) => n.name.lexeme == name)
                .firstOrNull ??
            node;
        _diagnosticReporter.report(
          diag.invalidExportOfInternalElement
              .withArguments(name: element.displayName)
              .at(errorNode),
        );
        return;
      }
      if (element is ExecutableElement) {
        var signatureTypes = [
          ...element.formalParameters.map((p) => p.type),
          element.returnType2,
          ...element.typeParameters.map((tp) => tp.bound),
        ];
        for (var type in signatureTypes) {
          var aliasElement = type?.alias?.element;
          if (aliasElement != null && aliasElement.metadata.hasInternal) {
            _diagnosticReporter.report(
              diag.invalidExportOfInternalElementIndirectly
                  .withArguments(
                    internalElementName: aliasElement.name!,
                    exportedElementName: element.displayName,
                  )
                  .at(node),
            );
          }
        }
      }
    });
  }

  void _checkForInvalidSealedSuperclass(FragmentDeclaringNode node) {
    bool currentPackageContains(Element element) {
      return _isLibraryInWorkspacePackage(element.library);
    }

    // [NamedCompilationUnitMember.declaredElement] is not necessarily a
    // ClassElement, but [_checkForInvalidSealedSuperclass] should only be
    // called with a [ClassOrMixinDeclaration], or a [ClassTypeAlias2]. The
    // `declaredElement` of these specific classes is a [ClassElement].
    var element = node.declaredFragment!.element as InterfaceElement;
    // TODO(srawlins): Perhaps replace this with a getter on Element, like
    // `Element.hasOrInheritsSealed`?
    for (InterfaceType supertype in element.allSupertypes) {
      var superclass = supertype.element;
      if (superclass.metadata.hasSealed) {
        if (!currentPackageContains(superclass)) {
          if (element is MixinElement &&
              element.superclassConstraints.contains(supertype)) {
            // This is a special violation of the sealed class contract,
            // requiring specific messaging.
            _diagnosticReporter.report(
              diag.mixinOnSealedClass
                  .withArguments(name: superclass.name.toString())
                  .at(node),
            );
          } else {
            // This is a regular violation of the sealed class contract.
            _diagnosticReporter.report(
              diag.subtypeOfSealedClass
                  .withArguments(name: superclass.name.toString())
                  .at(node),
            );
          }
        }
      }
    }
  }

  void _checkForInvariantNanComparison(BinaryOperatorInvocationImpl node) {
    void reportStartEnd(
      LocatableDiagnostic locatableDiagnostic,
      SyntacticEntity startEntity,
      SyntacticEntity endEntity,
    ) {
      var offset = startEntity.offset;
      _diagnosticReporter.report(
        locatableDiagnostic.atOffset(
          offset: offset,
          length: endEntity.end - offset,
        ),
      );
    }

    void checkLeftRight(LocatableDiagnostic locatableDiagnostic) {
      if (node.leftOperand case ExpressionImpl left when left.isDoubleNan) {
        reportStartEnd(locatableDiagnostic, left, node.operator);
      } else if (node.rightOperand.isDoubleNan) {
        reportStartEnd(locatableDiagnostic, node.operator, node.rightOperand);
      }
    }

    if (node.operator.type == TokenType.BANG_EQ) {
      checkLeftRight(diag.unnecessaryNanComparisonTrue);
    } else if (node.operator.type == TokenType.EQ_EQ) {
      checkLeftRight(diag.unnecessaryNanComparisonFalse);
    }
  }

  void _checkForInvariantNullComparison(BinaryOperatorInvocationImpl node) {
    LocatableDiagnostic locatableDiagnostic;
    if (node.operator.type == TokenType.BANG_EQ) {
      locatableDiagnostic = diag.unnecessaryNullComparisonNeverNullTrue;
    } else if (node.operator.type == TokenType.EQ_EQ) {
      locatableDiagnostic = diag.unnecessaryNullComparisonNeverNullFalse;
    } else {
      return;
    }

    if (node.leftOperand is NullLiteral) {
      var rightType = node.rightOperand.typeOrThrow;
      if (_typeSystem.isStrictlyNonNullable(rightType)) {
        var offset = node.leftOperand.offset;
        _diagnosticReporter.report(
          locatableDiagnostic.atOffset(
            offset: offset,
            length: node.operator.end - offset,
          ),
        );
      }
    }

    if (node.rightOperand is NullLiteral) {
      var leftIsNeverNull = switch (node.leftOperand) {
        ExtensionOverride2Impl() => false,
        SuperReferenceImpl() => true,
        ExpressionImpl left => _typeSystem.isStrictlyNonNullable(
          left.typeOrThrow,
        ),
      };
      if (leftIsNeverNull) {
        var offset = node.operator.offset;
        _diagnosticReporter.report(
          locatableDiagnostic.atOffset(
            offset: offset,
            length: node.rightOperand.end - offset,
          ),
        );
      }
    }
  }

  /// Check that the constructor invocation is const if the constructor is
  /// marked with [literal].
  void _checkForLiteralConstructorUse(TypeQualifiedConstructorInvocation node) {
    var constructor = node.constructorReference.element;
    if (constructor == null) {
      return;
    }
    if (!node.isConst && constructor.metadata.hasLiteral && node.canBeConst) {
      var warning = node.keyword?.keyword == Keyword.NEW
          ? diag.nonConstCallToLiteralConstructorUsingNew
          : diag.nonConstCallToLiteralConstructor;
      _diagnosticReporter.report(
        warning
            .withArguments(constructorName: constructor.displayName)
            .at(node),
      );
    }
  }

  void _checkForLiteralConstructorUseInDotShorthand2(
    DotShorthandConstructorInvocation2Impl node,
  ) {
    var constructor = node.element;
    if (constructor == null) return;
    if (!node.isConst && constructor.metadata.hasLiteral && node.canBeConst) {
      _diagnosticReporter.report(
        diag.nonConstCallToLiteralConstructor
            .withArguments(constructorName: constructor.displayName)
            .at(node),
      );
    }
  }

  /// Checks that the imported library does not define a `loadLibrary` function.
  ///
  /// Only call this for a deferred [importElement].
  ///
  /// Returns whether an error code is generated on [node].
  bool _checkForLoadLibraryFunction(
    ImportDirective node,
    LibraryImport importElement,
  ) {
    var importedLibrary = importElement.importedLibrary;
    var prefix = importElement.prefix?.element;
    if (importedLibrary == null || prefix == null) {
      return false;
    }
    var prefixName = prefix.name;
    if (prefixName == null) {
      return false;
    }
    var importNamespace = importElement.namespace;
    var loadLibraryElement = importNamespace.getPrefixed2(
      prefixName,
      TopLevelFunctionElement.LOAD_LIBRARY_NAME,
    );
    if (loadLibraryElement != null) {
      _diagnosticReporter.report(
        diag.importDeferredLibraryWithLoadFunction.at(node),
      );
      return true;
    }
    return false;
  }

  void _checkForNullableEqualsParameterType(
    MethodDeclarationV1OriginImpl node,
  ) {
    if (node.nameToken.type != TokenType.EQ_EQ) {
      return;
    }

    var parameters = node.writtenFormalParameters;
    if (parameters == null) {
      return;
    }

    if (parameters.allFormalParameters.length != 1) {
      return;
    }

    var parameter = parameters.allFormalParameters.first;
    var parameterElement = parameter.declaredFragment!.element;

    var type = parameterElement.type;
    if (!type.isDartCoreObject && type is! DynamicType) {
      // There is no legal way to define a nullable parameter type, which is not
      // `dynamic` or `Object?`, so avoid double reporting here.
      return;
    }

    if (_typeSystem.isNullable(parameterElement.type)) {
      _diagnosticReporter.report(
        diag.nonNullableEqualsParameter.at(node.nameToken),
      );
    }
  }

  void _checkForNullableTypeInCatchClause(CatchClause node) {
    var typeNode = node.exceptionType;
    if (typeNode == null) {
      return;
    }

    var typeObj = typeNode.typeOrThrow;
    if (typeObj is InvalidType) {
      return;
    }

    if (_typeSystem.isPotentiallyNullable(typeObj)) {
      _diagnosticReporter.report(diag.nullableTypeInCatchClause.at(typeNode));
    }
  }

  void _checkForReturnOfDoNotStore(Expression? expression) {
    if (_inDoNotStoreMember) {
      return;
    }
    var expressionMap = _getSubExpressionsMarkedDoNotStore(expression);
    if (expressionMap.isNotEmpty) {
      var parent = expression!.thisOrAncestorMatching2(
        (e) =>
            e is LocalFunctionDeclaration ||
            e is MethodDeclarationV1OriginImpl ||
            e is TopLevelFunctionDeclaration ||
            e is TopLevelGetterDeclaration ||
            e is TopLevelSetterDeclaration,
      );

      var parentElement = parent
          .tryCast<FragmentDeclaringNode>()
          ?.declaredFragment
          ?.element;
      if (parentElement == null) {
        return;
      }
      for (var entry in expressionMap.entries) {
        // All the elements returned by [_getSubExpressionsMarkedDoNotStore] are
        // named elements, so we can safely assume `entry.value.name` is
        // non-`null`.
        _diagnosticReporter.report(
          diag.returnOfDoNotStore
              .withArguments(
                invokedFunction: entry.value.name!,
                returningFunction: parentElement.displayName,
              )
              .at(entry.key),
        );
      }
    }
  }

  /// Generates a warning for `noSuchMethod` methods that do nothing except of
  /// calling another `noSuchMethod` which is not defined by `Object`.
  ///
  /// Returns `true` if a warning code is generated for [node].
  bool _checkForUnnecessaryNoSuchMethod(MethodDeclarationV1OriginImpl node) {
    if (node.nameToken.lexeme != MethodElement.NO_SUCH_METHOD_METHOD_NAME) {
      return false;
    }
    bool isNonObjectNoSuchMethodInvocation(Expression? invocation) {
      if (invocation case ReceiverMethodInvocation(
        receiver: SuperReference(),
        :var name,
        :var argumentList,
        resolution: ExecutableInvocationResolution(:var element),
      )) {
        var classElement = element.enclosingElement2;
        return name.lexeme == MethodElement.NO_SUCH_METHOD_METHOD_NAME &&
            argumentList.arguments2.length == 1 &&
            element is MethodElement &&
            classElement is ClassElement &&
            !classElement.isDartCoreObject;
      }
      return false;
    }

    FunctionBody body = node.body;
    if (body is ExpressionFunctionBody) {
      if (isNonObjectNoSuchMethodInvocation(body.expression2)) {
        _diagnosticReporter.report(
          diag.unnecessaryNoSuchMethod.at(node.nameToken),
        );
        return true;
      }
    } else if (body is BlockFunctionBody) {
      List<Statement> statements = body.block.statements2;
      if (statements.length == 1) {
        Statement returnStatement = statements.first;
        if (returnStatement is ReturnStatement &&
            isNonObjectNoSuchMethodInvocation(returnStatement.expression2)) {
          _diagnosticReporter.report(
            diag.unnecessaryNoSuchMethod.at(node.nameToken),
          );
          return true;
        }
      }
    }
    return false;
  }

  /// Generate hints related to returning a set literal in an
  /// [ExpressionFunctionBody], having a single expression,
  /// for a function of `void` return type.
  void _checkForUnnecessarySetLiteral(
    FunctionBody body,
    FunctionExpression node,
  ) {
    if (body is ExpressionFunctionBodyImpl) {
      var parameterType = node.correspondingParameter?.type;
      if (parameterType is FunctionType) {
        _checkForUnnecessarySetLiteralWithReturnType(
          body,
          parameterType.returnType,
        );
      }
    }
  }

  void _checkForUnnecessarySetLiteralWithReturnType(
    ExpressionFunctionBodyImpl body,
    DartType? returnType,
  ) {
    if (returnType == null) return;

    bool isReturnVoid;
    if (returnType is VoidType) {
      isReturnVoid = true;
    } else if (returnType is ParameterizedType &&
        (returnType.isDartAsyncFuture || returnType.isDartAsyncFutureOr)) {
      var typeArguments = returnType.typeArguments;
      isReturnVoid =
          typeArguments.length == 1 && typeArguments.first is VoidType;
    } else {
      isReturnVoid = false;
    }
    if (isReturnVoid) {
      var expression = body.expression2;
      if (expression is SetOrMapLiteralImpl && expression.isSet) {
        _diagnosticReporter.report(diag.unnecessarySetLiteral.at(expression));
      }
    }
  }

  void _checkOverriddenNonVirtualField(
    FieldElement field, {
    required InterfaceElement enclosingElement,
    required String memberName,
    required SyntacticEntity errorEntity,
  }) {
    if (field.isStatic) {
      return;
    }
    var overriddenElement = switch (field.getter) {
      var getter? => _findOverriddenNonVirtualMember(
        getter,
        enclosingElement: enclosingElement,
      ),
      null => null,
    };
    overriddenElement ??= switch (field.setter) {
      var setter? => _findOverriddenNonVirtualMember(
        setter,
        enclosingElement: enclosingElement,
      ),
      null => null,
    };
    if (overriddenElement != null) {
      _reportInvalidOverrideOfNonVirtualMember(
        memberName: memberName,
        overriddenElement: overriddenElement,
        errorEntity: errorEntity,
      );
    }
  }

  void _checkOverriddenNonVirtualMember(
    ExecutableElement element, {
    required InterfaceElement enclosingElement,
    required String memberName,
    required SyntacticEntity errorEntity,
  }) {
    var overriddenElement = _findOverriddenNonVirtualMember(
      element,
      enclosingElement: enclosingElement,
    );
    if (overriddenElement != null) {
      _reportInvalidOverrideOfNonVirtualMember(
        memberName: memberName,
        overriddenElement: overriddenElement,
        errorEntity: errorEntity,
      );
    }
  }

  /// In "strict-inference" mode, checks that the type of each of parameter in
  /// [parameterList] is specified.
  ///
  /// Only parameters which are referenced in [initializers] or [body] are
  /// reported. If [initializers] and [body] are both `null`, the parameters are
  /// assumed to originate from a typedef, function-typed parameter, or function
  /// which is abstract or external.
  void _checkStrictInferenceInParameters(
    FormalParameterList? parameterList, {
    List<ConstructorInitializer>? initializers,
    FunctionBody? body,
  }) {
    if (!_strictInference || parameterList == null) {
      return;
    }

    var implicitlyTypedParameters = parameterList.allFormalParameters
        .whereType<RegularFormalParameterImpl>()
        .where(
          (p) =>
              p.functionTypedSuffix == null &&
              p.type == null &&
              !p.isDeclaringFieldTypeInferred,
        )
        .toList();

    if (implicitlyTypedParameters.isEmpty) return;

    // Whether the parameters are in a typedef, or function that is abstract,
    // external, etc.
    var parameterReferenceIsUnknown =
        (body == null || body is EmptyFunctionBody) && initializers == null;

    if (!parameterReferenceIsUnknown) {
      var usedVisitor = _UsedParameterVisitor(
        implicitlyTypedParameters
            .map((p) => p.declaredFragment!.element)
            .toSet(),
      );
      body?.accept2(usedVisitor);
      if (initializers != null) {
        for (var initializer in initializers) {
          initializer.accept2(usedVisitor);
        }
      }

      implicitlyTypedParameters.removeWhere(
        (p) => !usedVisitor.isUsed(p.declaredFragment!.element),
      );
    }

    for (var parameter in implicitlyTypedParameters) {
      var element = parameter.declaredFragment!.element;
      _diagnosticReporter.report(
        diag.inferenceFailureOnUntypedParameter
            .withArguments(parameter: element.displayName)
            .at(parameter.name ?? parameter),
      );
    }
  }

  /// In "strict-inference" mode, check that [returnType] is specified.
  void _checkStrictInferenceReturnType(
    AstNode? returnType,
    AstNode reportNode,
    String displayName,
  ) {
    if (!_strictInference || returnType != null) {
      return;
    }

    switch (reportNode) {
      case MethodDeclarationV1OriginImpl(nameToken: var name) ||
          TopLevelFunctionDeclaration(:var name) ||
          TopLevelGetterDeclaration(:var name):
        _diagnosticReporter.report(
          diag.inferenceFailureOnFunctionReturnType
              .withArguments(function: displayName)
              .at(name),
        );
      case _:
        _diagnosticReporter.report(
          diag.inferenceFailureOnFunctionReturnType
              .withArguments(function: displayName)
              .at(reportNode),
        );
    }
  }

  /// Checks whether any mixin in [withClause] overrides a `@nonVirtual` member
  /// inherited from an earlier superclass or mixin of [fragment].
  void _checkWithClauseForNonVirtualOverrides(
    InterfaceFragmentImpl fragment,
    WithClause? withClause,
  ) {
    if (withClause == null) {
      return;
    }

    var element = fragment.element;
    var mixinIndex = fragment.withClauseMixinStartIndex;
    for (var mixinNode in withClause.mixinTypes) {
      var mixinType = mixinNode.type;
      if (mixinType is! InterfaceTypeImpl || !mixinType.isValidSuperinterface) {
        continue;
      }

      var currentMixinIndex = mixinIndex++;
      var mixinElement = mixinType.element;
      var reported = <(String, Element?)>{};

      void checkMember(ExecutableElement member) {
        if (member.isStatic || member.isAbstract) {
          return;
        }
        var memberName = member.name;
        if (memberName == null) {
          return;
        }
        var overriddenElement = _findOverriddenNonVirtualMember(
          member,
          enclosingElement: element,
          forMixinIndex: currentMixinIndex,
        );
        if (overriddenElement == null) {
          return;
        }
        if (!reported.add((memberName, overriddenElement.enclosingElement2))) {
          return;
        }
        _reportInvalidOverrideOfNonVirtualMember(
          memberName: memberName,
          overriddenElement: overriddenElement,
          errorEntity: mixinNode,
        );
      }

      void checkMixin(
        InterfaceElement currentMixin,
        Set<InterfaceElement> visited,
      ) {
        if (!visited.add(currentMixin)) {
          return;
        }
        currentMixin.methods.forEach(checkMember);
        currentMixin.getters.forEach(checkMember);
        currentMixin.setters.forEach(checkMember);
        for (var nestedMixin in currentMixin.mixins) {
          checkMixin(nestedMixin.element, visited);
        }
      }

      checkMixin(mixinElement, {});
    }
  }

  /// Finds a concrete member with the same kind and name as concrete
  /// [element] in [enclosingElement]'s superclass chain that is annotated with
  /// `@nonVirtual`, or `null` if none exists.
  ///
  /// When [forMixinIndex] is non-negative for [enclosingElement], only mixins
  /// before index [forMixinIndex] in `enclosingElement.mixins` are considered.
  ExecutableElement? _findOverriddenNonVirtualMember(
    ExecutableElement element, {
    required InterfaceElement enclosingElement,
    int forMixinIndex = -1,
  }) {
    if (element.isStatic || element.isAbstract) {
      return null;
    }

    var name = Name.forElement(element);
    if (name == null) {
      return null;
    }

    var overriddenMembers = _inheritanceManager
        .getConcreteMembersInSuperclassChain(
          enclosingElement,
          name,
          forMixinIndex: forMixinIndex,
        );
    for (var member in overriddenMembers) {
      if (member != element &&
          member.kind == element.kind &&
          _hasNonVirtualAnnotation(member)) {
        return member;
      }
    }
    return null;
  }

  /// Return subexpressions that are marked `@doNotStore`, as a map so that
  /// corresponding elements can be used in the diagnostic message.
  Map<Expression, Element> _getSubExpressionsMarkedDoNotStore(
    Expression? expression, {
    Map<Expression, Element>? addTo,
  }) {
    var expressions = addTo ?? <Expression, Element>{};

    Element? element;
    if (expression is NamedFunctionInvocation) {
      element = switch (expression.resolution) {
        ExecutableInvocationResolution(:var element) => element,
        InvalidInvocationResolution(
          recovery: ExecutableInvocationResolution(:var element),
        ) =>
          element,
        _ => null,
      };
    } else if (expression is NameExpression) {
      element = expression.resolution?.elementOrRecovery;
      // An executable name expression is a tear-off, not a value read from a
      // declaration carrying `doNotStore`.
      if (element is LocalFunctionElement ||
          element is TopLevelFunctionElement ||
          element is MethodElement) {
        element = null;
      }
    } else if (expression is ConditionalExpression) {
      _getSubExpressionsMarkedDoNotStore(
        expression.elseExpression2,
        addTo: expressions,
      );
      _getSubExpressionsMarkedDoNotStore(
        expression.thenExpression2,
        addTo: expressions,
      );
    } else if (expression is BinaryOperatorInvocation) {
      if (expression.leftOperand case Expression left) {
        _getSubExpressionsMarkedDoNotStore(left, addTo: expressions);
      }
      _getSubExpressionsMarkedDoNotStore(
        expression.rightOperand,
        addTo: expressions,
      );
    } else if (expression is IfNull) {
      _getSubExpressionsMarkedDoNotStore(
        expression.leftOperand,
        addTo: expressions,
      );
      _getSubExpressionsMarkedDoNotStore(
        expression.rightOperand,
        addTo: expressions,
      );
    } else if (expression is FunctionExpression) {
      var body = expression.body;
      if (body is ExpressionFunctionBody) {
        _getSubExpressionsMarkedDoNotStore(
          body.expression2,
          addTo: expressions,
        );
      }
    }
    if (element is PropertyAccessorElement && element.isOriginVariable) {
      element = element.variable;
    }

    if (element != null && element.hasOrInheritsDoNotStore) {
      expressions[expression!] = element;
    }

    return expressions;
  }

  bool _isLibraryInWorkspacePackage(LibraryElement? library) {
    if (_workspacePackage == null || library == null) {
      // Better to not make a big claim that they _are_ in the same package,
      // if we were unable to determine what package [_currentLibrary] is in.
      return false;
    }
    return _workspacePackage.contains(library.firstFragment.source);
  }

  void _reportInvalidOverrideOfNonVirtualMember({
    required String memberName,
    required ExecutableElement overriddenElement,
    required SyntacticEntity errorEntity,
  }) {
    // Overridden members are always inside classes or mixins, which are always
    // named, so we can safely assume `overriddenElement.enclosingElement2` has
    // a non-empty `displayName`.
    _diagnosticReporter.report(
      diag.invalidOverrideOfNonVirtualMember
          .withArguments(
            memberName: memberName,
            definingClass: overriddenElement.enclosingElement2!.displayName,
          )
          .at(errorEntity),
    );
  }

  void _visitMethodDeclaration(
    MethodDeclarationV1OriginImpl node,
    void Function() visitSuper,
  ) {
    bool wasInDoNotStoreMember = _inDoNotStoreMember;
    var nameToken = node.nameToken;
    var element = node.declaredFragment!.element;
    var enclosingElement = element.enclosingElement2;

    _elementUsageFrontierDetector.pushElement(element);
    if (element.metadata.hasDoNotStore) {
      _inDoNotStoreMember = true;
    }
    try {
      _mustCallSuperVerifier.checkMethodDeclaration(node);
      _checkForUnnecessaryNoSuchMethod(node);
      _checkForNullableEqualsParameterType(node);

      var name = Name.forElement(element);
      if (name == null) {
        return;
      }

      var elementIsOverride = false;
      if (enclosingElement is InterfaceElement) {
        if (element is MethodElement || element is PropertyAccessorElement) {
          elementIsOverride = enclosingElement.getOverridden(name) != null;
        }
      }

      if (node is! SetterDeclarationImpl && !elementIsOverride) {
        _checkStrictInferenceReturnType(
          node.returnType,
          node,
          nameToken.lexeme,
        );
      }
      if (!elementIsOverride) {
        _checkStrictInferenceInParameters(
          node.writtenFormalParameters,
          body: node.body,
        );
      }

      if (!element.isStatic && enclosingElement is InterfaceElement) {
        _checkOverriddenNonVirtualMember(
          element,
          enclosingElement: enclosingElement,
          memberName: nameToken.lexeme,
          errorEntity: nameToken,
        );
      }

      // Returns `true` if the first tokens of the method are any of:
      // - factory
      // - external factory
      // - augment factory
      // - augment external factory
      bool isAmbiguousFactoryMethod() {
        if (nameToken.lexeme != Keyword.FACTORY.lexeme) return false;
        var firstToken = node.firstTokenAfterCommentAndMetadata;
        if (firstToken == nameToken) return true;
        var secondToken = firstToken.next!;
        if (firstToken.lexeme == Keyword.EXTERNAL.lexeme) {
          return secondToken == nameToken;
        }
        if (_currentLibrary.featureSet.isEnabled(Feature.augmentations) &&
            firstToken.lexeme == Keyword.AUGMENT.lexeme) {
          return secondToken == nameToken ||
              (secondToken.lexeme == Keyword.EXTERNAL.lexeme &&
                  secondToken.next == nameToken);
        }
        return false;
      }

      if (!_currentLibrary.featureSet.isEnabled(Feature.primary_constructors) &&
          isAmbiguousFactoryMethod()) {
        _diagnosticReporter.report(diag.deprecatedFactoryMethod.at(nameToken));
      }

      visitSuper();
    } finally {
      _elementUsageFrontierDetector.popElement();
      _inDoNotStoreMember = wasInDoNotStoreMember;
    }
  }

  static bool _hasNonVirtualAnnotation(ExecutableElement element) {
    if (element is PropertyAccessorElement && element.isOriginVariable) {
      if (element.variable.metadata.hasNonVirtual) {
        return true;
      }
    }
    return element.metadata.hasNonVirtual;
  }

  /// Checks for the passed as expression for the [diag.unnecessaryCast]
  /// hint code.
  ///
  /// Returns `true` if and only if an unnecessary cast hint should be generated
  /// on [node].  See [diag.unnecessaryCast].
  static bool _isUnnecessaryCast(AsExpression node, TypeSystemImpl typeSystem) {
    var leftType = node.expression2.typeOrThrow;
    var rightType = node.type.typeOrThrow;

    // `cannotResolve is SomeType` is already reported.
    if (leftType is InvalidType) {
      return false;
    }

    // `x as Unresolved` is already reported as an error.
    if (rightType is InvalidType) {
      return false;
    }

    // The cast is necessary.
    if (leftType != rightType) {
      return false;
    }

    // `x as dynamic` is a valid use case. The explicit cast is a recommended
    // way to dynamically call a `Function` when the `avoid_dynamic_calls` lint
    // rule is enabled.
    if (rightType is DynamicType) {
      return false;
    }

    // `x as Function` is a valid use case. The explicit cast is a recommended
    // way to dynamically call a `Function` when the `avoid_dynamic_calls` lint
    // rule is enabled.
    if (rightType.isDartCoreFunction) {
      return false;
    }

    return true;
  }
}

class _InvalidAccessVerifier {
  static final _templateExtension = '.template';

  final DiagnosticReporter _diagnosticReporter;
  final LibraryElement _library;
  final WorkspacePackageImpl? _workspacePackage;

  final bool _inTemplateSource;
  final bool _inTestDirectory;

  InterfaceElement? _enclosingClass;

  new(
    this._diagnosticReporter,
    this._library,
    this._workspacePackage, {
    required this._inTestDirectory,
  }) : _inTemplateSource = _library.firstFragment.source.fullName.contains(
         _templateExtension,
       );

  void verifyBinary(BinaryOperatorInvocation node) {
    var element = node.element;
    if (element != null && _hasVisibleForOverriding(element)) {
      var operator = node.operator;

      if (node.leftOperand is SuperReference) {
        var methodDeclaration = node
            .thisOrAncestorOfType2<MethodDeclarationV1OriginImpl>();
        if (methodDeclaration?.nameToken.lexeme == operator.lexeme) {
          return;
        }
      }

      _diagnosticReporter.report(
        diag.invalidUseOfVisibleForOverridingMember
            .withArguments(name: operator.type.lexeme)
            .at(operator),
      );
    }
  }

  void verifyCombinatorName(CombinatorName node) {
    if (node.parent2 is HideCombinator) {
      return;
    }

    var element = node.element ?? node.setterElement;
    if (element == null || _inCurrentLibrary(element)) {
      return;
    }
    if (element is PropertyAccessorElement) {
      element = element.variable;
    }

    _checkForInvalidInternalAccess(
      parent: node,
      nameToken: node.name,
      element: element,
    );
    _checkForOtherInvalidAccess(node, element);
  }

  void verifyConstructorReference2(ConstructorReference2 node) {
    var element = node.element;
    if (element == null || _inCurrentLibrary(element)) {
      return;
    }

    _checkForInvalidInternalAccess(
      parent: node,
      nameToken: node.typeReference.name,
      element: element,
    );
    _checkForOtherInvalidAccess(node, element);
  }

  void verifyImport(ImportDirective node) {
    var importedLibrary = node.libraryImport?.importedLibrary;
    if (importedLibrary != null &&
        importedLibrary.isInternal &&
        !_isLibraryInWorkspacePackage(importedLibrary)) {
      // The only way for an import directive's URI to have a `null`
      // `stringValue` is if its string contains an interpolation, in which case
      // the element would never have resolved in the first place.  So we can
      // safely assume `node.uri.stringValue` is non-`null`.
      _diagnosticReporter.report(
        diag.invalidUseOfInternalMember
            .withArguments(name: node.uri.stringValue!)
            .at(node),
      );
    }
  }

  void verifyNamedArgument(NamedArgument node) {
    var element = node.correspondingParameter;
    if (element == null) {
      return;
    }

    if (_inCurrentLibrary(element)) {
      return;
    }

    _checkForInvalidInternalAccess(
      parent: node,
      nameToken: node.name,
      element: element,
    );

    _checkForOtherInvalidAccess(node, element);
  }

  void verifyNamedAssignmentTarget(NamedAssignmentTarget node) {
    var readElement = node.read?.elementOrRecovery;
    var writeElement = node.write?.elementOrRecovery;
    for (var element in {readElement, writeElement}) {
      _verify(node: node, nameToken: node.name, element: element);
    }
  }

  void verifyNamedFunctionInvocation(NamedFunctionInvocation node) {
    var element = switch (node.resolution) {
      ExecutableInvocationResolution(:var element) => element,
      InvalidInvocationResolution(:var candidates) when candidates.isNotEmpty =>
        candidates.first,
      _ => null,
    };
    _verify(node: node, nameToken: node.name, element: element?.baseElement);
  }

  void verifyNamedType(NamedType node) {
    var element = node.element;

    if (element == null) {
      return;
    }

    if (_inCurrentLibrary(element)) {
      return;
    }

    _checkForInvalidInternalAccess(
      parent: node,
      nameToken: node.name,
      element: element,
    );

    _checkForOtherInvalidAccess(node, element);
  }

  void verifyNameExpression(NameExpression node) {
    var element = node.resolution?.elementOrRecovery;
    _verify(node: node, nameToken: node.name, element: element);
  }

  void verifyPatternField(PatternFieldImpl node) {
    var element = node.element;
    if (element == null) {
      return;
    }

    if (_inCurrentLibrary(element)) {
      return;
    }

    if (element.isInternal && !_isLibraryInWorkspacePackage(element.library)) {
      var fieldName = node.name;
      if (fieldName == null) {
        return;
      }
      var errorEntity = node.errorEntity;

      _diagnosticReporter.report(
        diag.invalidUseOfInternalMember
            .withArguments(name: element.displayName)
            .at(errorEntity),
      );
    }

    _checkForOtherInvalidAccess(node, element);
  }

  void verifyStaticQualifier(StaticQualifier node) {
    _verify(node: node, nameToken: node.name, element: node.element);
  }

  void verifySuperConstructorInvocation(SuperConstructorInvocation node) {
    var element = node.element;
    if (element == null || _inCurrentLibrary(element)) return;

    var selector = node.constructorSelector;
    if (selector == null) {
      if (element.isInternal &&
          !_isLibraryInWorkspacePackage(element.library)) {
        _diagnosticReporter.report(
          diag.invalidUseOfInternalMember
              .withArguments(name: element.name!)
              .at(node),
        );
      }
      // TODO(scheglov): Uncomment this and remove the compatibility test
      // annotation.
      // _checkForOtherInvalidAccess(node, element);
      return;
    }

    _checkForInvalidInternalAccess(
      parent: selector,
      nameToken: selector.name2,
      element: element,
    );
    _checkForOtherInvalidAccess(selector, element);
  }

  void _checkForInvalidInternalAccess({
    required AstNode? parent,
    required Token nameToken,
    required Element element,
  }) {
    if (element.isInternal && !_isLibraryInWorkspacePackage(element.library)) {
      String name;
      SyntacticEntity node;

      if (parent is ConstructorReference2) {
        name = parent.toSource();
        node = parent;
      } else {
        name = nameToken.lexeme;
        node = nameToken;
      }

      _diagnosticReporter.report(
        diag.invalidUseOfInternalMember.withArguments(name: name).at(node),
      );
    }
  }

  void _checkForOtherInvalidAccess(AstNode node, Element element) {
    var hasProtected = element.isProtected;
    if (hasProtected) {
      var definingClass = element.enclosingElement2 as InterfaceElement;
      if (_hasTypeOrSuperType(_enclosingClass, definingClass)) {
        return;
      }
    }

    var isVisibleForTemplateApplied = _isVisibleForTemplateApplied(element);
    if (isVisibleForTemplateApplied) {
      if (_inTemplateSource || _inExportDirective(node)) {
        return;
      }
    }

    var hasVisibleForTesting = element.isVisibleForTesting;
    if (hasVisibleForTesting) {
      if (_inTestDirectory || _inExportDirective(node)) {
        return;
      }
    }

    var (name, errorEntity) = _getIdentifierNameAndErrorEntity(node, element);

    var hasVisibleForOverriding = _hasVisibleForOverriding(element);
    if (hasVisibleForOverriding) {
      var parent = switch (node) {
        ReceiverMethodInvocation() ||
        ReceiverPropertyExtraction() ||
        ReceiverPropertyAssignmentTarget() => node,
        _ => node.parent2,
      };
      if (parent is ReceiverMethodInvocation &&
              parent.receiver is SuperReference ||
          parent is ReceiverPropertyExtraction &&
              parent.receiver is SuperReference ||
          parent is ReceiverPropertyAssignmentTarget &&
              parent.receiver is SuperReference) {
        var grandparent = parent?.parent2;
        var methodDeclaration = grandparent
            ?.thisOrAncestorOfType2<MethodDeclarationV1OriginImpl>();
        if (methodDeclaration?.nameToken.lexeme == name) {
          return;
        }
      }
    }

    // At this point, [identifier] was not cleared as protected access, nor
    // cleared as access for templates or testing. Report a violation for each
    // annotation present.

    var definingClass = element.enclosingElement2;
    if (definingClass == null) {
      return;
    }

    if (hasProtected) {
      _diagnosticReporter.report(
        diag.invalidUseOfProtectedMember
            .withArguments(
              memberName: name,
              definingClass: definingClass.displayName,
            )
            .at(errorEntity),
      );
    }

    if (isVisibleForTemplateApplied) {
      _diagnosticReporter.report(
        diag.invalidUseOfVisibleForTemplateMember
            .withArguments(memberName: name, uri: definingClass.library!.uri)
            .at(errorEntity),
      );
    }

    if (hasVisibleForTesting) {
      _diagnosticReporter.report(
        diag.invalidUseOfVisibleForTestingMember
            .withArguments(memberName: name, uri: definingClass.library!.uri)
            .at(errorEntity),
      );
    }

    if (hasVisibleForOverriding) {
      _diagnosticReporter.report(
        diag.invalidUseOfVisibleForOverridingMember
            .withArguments(name: name)
            .at(errorEntity),
      );
    }
  }

  bool _hasTypeOrSuperType(
    InterfaceElement? element,
    InterfaceElement superElement,
  ) {
    if (element == null) {
      return false;
    }
    return element.thisType.asInstanceOf(superElement) != null;
  }

  bool _hasVisibleForOverriding(Element element) {
    if (element.metadata.hasVisibleForOverriding) {
      return true;
    }

    if (element is PropertyAccessorElement) {
      return element.variable.metadata.hasVisibleForOverriding;
    }

    return false;
  }

  bool _hasVisibleForTemplate(Element? element) {
    if (element == null) {
      return false;
    }
    if (element.metadata.hasVisibleForTemplate) {
      return true;
    }
    if (element is PropertyAccessorElement) {
      if (element.variable.metadata.hasVisibleForTemplate) {
        return true;
      }
    }
    var enclosingElement = element.enclosingElement2;
    if (_hasVisibleForTemplate(enclosingElement)) {
      return true;
    }
    return false;
  }

  bool _hasVisibleOutsideTemplate(Element element) {
    if (element.metadata.hasVisibleOutsideTemplate) {
      return true;
    }
    if (element is PropertyAccessorElement) {
      if (element.variable.metadata.hasVisibleOutsideTemplate) {
        return true;
      }
    }
    var enclosingElement = element.enclosingElement2;
    if (enclosingElement != null &&
        _hasVisibleOutsideTemplate(enclosingElement)) {
      return true;
    }
    return false;
  }

  bool _inCurrentLibrary(Element element) => element.library == _library;

  bool _inExportDirective(AstNode node) =>
      node.parent2 is Combinator && node.parent2!.parent2 is ExportDirective;

  bool _isLibraryInWorkspacePackage(LibraryElement? library) {
    if (_workspacePackage == null || library == null) {
      // Better to not make a big claim that they _are_ in the same package,
      // if we were unable to determine what package [_currentLibrary] is in.
      return false;
    }
    library as LibraryElementImpl;
    return _workspacePackage.contains(library.internal.firstFragment.source);
  }

  /// Check if @visibleForTemplate is applied to the given [Element].
  ///
  /// [ClassElement], [EnumElement] and [MixinElement] are excluded from the
  /// @visibleForTemplate access checks. Instead, the access restriction is
  /// cascaded to all the corresponding members not annotated by
  /// @visibleOutsideTemplate.
  /// For other types of elements, check if they are annotated based on
  /// `hasVisibleForTemplate` value.
  bool _isVisibleForTemplateApplied(Element element) {
    if (element is ClassElement ||
        element is EnumElement ||
        element is MixinElement) {
      return false;
    } else {
      return _hasVisibleForTemplate(element) &&
          !_hasVisibleOutsideTemplate(element);
    }
  }

  void _verify({
    required AstNode node,
    required Token nameToken,
    required Element? element,
  }) {
    var parent = node.parent2;

    if (element == null) {
      return;
    }

    if (_inCurrentLibrary(element)) {
      return;
    }

    if (parent is HideCombinator) {
      return;
    }

    _checkForInvalidInternalAccess(
      parent: parent,
      nameToken: nameToken,
      element: element,
    );

    _checkForOtherInvalidAccess(node, element);
  }

  static (String, SyntacticEntity) _getIdentifierNameAndErrorEntity(
    AstNode node,
    Element element,
  ) {
    String name;
    SyntacticEntity errorEntity = node;

    if (node is CombinatorName) {
      name = node.name.lexeme;
      errorEntity = node.name;
    } else if (node is NamedAssignmentTarget) {
      name = node.name.lexeme;
      errorEntity = node.name;
    } else if (node is NameExpression) {
      name = node.name.lexeme;
      errorEntity = node.name;
    } else if (node is StaticQualifier) {
      name = node.name.lexeme;
      errorEntity = node.name;
    } else if (node is NamedType) {
      name = node.name.lexeme;
    } else if (node is NamedArgument) {
      name = node.name.lexeme;
      errorEntity = node.name;
    } else if (node is NamedFunctionInvocation) {
      name = node.name.lexeme;
      errorEntity = node.name;
    } else if (node is PatternFieldImpl) {
      name = element.displayName;
      errorEntity = node.errorEntity;
    } else if (node is ConstructorReference2) {
      name = node.toSource();
    } else if (node is ConstructorSelector) {
      name = node.name2.lexeme;
      errorEntity = node.name2;
    } else if (node is SuperConstructorInvocation) {
      name = element.displayName;
    } else {
      throw StateError('Unhandled node type: ${node.runtimeType}');
    }

    return (name, errorEntity);
  }
}

/// A visitor that determines, upon visiting a function body and/or a
/// constructor's initializers, whether a parameter is referenced.
class _UsedParameterVisitor extends RecursiveAstVisitor2<void> {
  final Set<FormalParameterElement> _parameters;

  final Set<FormalParameterElement> _usedParameters = {};

  new(this._parameters);

  bool isUsed(FormalParameterElement parameter) =>
      _usedParameters.contains(parameter);

  @override
  void visitUnqualifiedNameExpression(UnqualifiedNameExpression node) {
    var element = node.resolution?.element?.baseElement;
    if (_parameters.contains(element)) {
      _usedParameters.add(element as FormalParameterElement);
    }
  }
}

extension on Expression {
  /// Whether this is a reference to `double.nan`.
  bool get isDoubleNan {
    if (this case ReceiverPropertyExtraction(
      resolution: GetterInvocationResolution(:var element),
    )) {
      return element.name == 'nan' &&
          element.enclosingElement2.name == 'double' &&
          element.library.isDartCore;
    }
    return false;
  }
}
