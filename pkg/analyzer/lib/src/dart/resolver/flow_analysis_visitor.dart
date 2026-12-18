// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// @docImport 'package:analyzer/src/dart/resolver/type_analyzer.dart';
library;

import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis.dart';
import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_log.dart';
import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_operations.dart';
import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass.dart';
import 'package:_fe_analyzer_shared/src/type_inference/type_analyzer.dart'
    show TypeAnalyzerOptions;
import 'package:_fe_analyzer_shared/src/type_inference/type_analyzer_operations.dart';
import 'package:_fe_analyzer_shared/src/types/shared_type.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/element/type_algebra.dart';
import 'package:analyzer/src/dart/element/type_constraint_gatherer.dart';
import 'package:analyzer/src/dart/element/type_schema.dart';
import 'package:analyzer/src/dart/element/type_system.dart' show TypeSystemImpl;
import 'package:analyzer/src/generated/inference_log.dart';
import 'package:analyzer/src/generated/variable_type_provider.dart';

export 'package:_fe_analyzer_shared/src/type_inference/nullability_suffix.dart'
    show NullabilitySuffix;

/// Data gathered by flow analysis, retained for testing purposes.
class FlowAnalysisDataForTesting {
  /// The list of nodes, [Expression]s or [Statement]s, that cannot be reached,
  /// for example because a previous statement always exits.
  final List<AstNode> unreachableNodes = [];

  /// The list of [FunctionBody]s that don't complete, for example because
  /// there is a `return` statement at the end of the function body block.
  final List<FunctionBody> functionBodiesThatDontComplete = [];

  /// The list of references to variables, where a variable is read, and
  /// is not definitely assigned.
  final List<AstNode> notDefinitelyAssigned = [];

  /// The list of references to variables, where a variable is read, and
  /// is definitely assigned.
  final List<AstNode> definitelyAssigned = [];

  /// The list of references to variables, where a variable is written, and
  /// is definitely unassigned.
  final List<AstNode> definitelyUnassigned = [];

  /// For each top level or class level declaration, the assigned variables
  /// information that was computed for it.
  final Map<
    AstNode,
    FlowAnalysisPrePassForTesting<AstNode, PromotableElementImpl>
  >
  flowAnalysisPrePass = {};

  /// For each expression that led to an error because it was not promoted, a
  /// string describing the reason it was not promoted.
  Map<SyntacticEntity, String> nonPromotionReasons = {};

  /// For each auxiliary AST node pointed to by a non-promotion reason, a string
  /// describing the non-promotion reason pointing to it.
  Map<AstNode, String> nonPromotionReasonTargets = {};
}

/// The helper for performing flow analysis during resolution.
///
/// It contains related precomputed data, result, and non-trivial pieces of
/// code that are independent from visiting AST during resolution, so can
/// be extracted.
class FlowAnalysisHelper {
  /// The reused instance for creating new [FlowAnalysis] instances.
  final TypeSystemOperations typeOperations;

  /// Precomputed sets of potentially assigned variables.
  FlowAnalysisPrePass<AstNodeImpl, PromotableElementImpl>? flowAnalysisPrePass;

  /// The result for post-resolution stages of analysis, for testing only.
  final FlowAnalysisDataForTesting? dataForTesting;

  final TypeAnalyzerOptions typeAnalyzerOptions;

  /// The current flow, when resolving a function body, or `null` otherwise.
  FlowAnalysis<
    AstNodeImpl,
    StatementImpl,
    ExpressionImpl,
    PromotableElementImpl
  >?
  flow;

  /// The mapping from expressions to their [ExpressionInfo]s.
  final Map<Expression, ExpressionInfo?> _expressionInfoMap = {};

  /// The AST node that acts as the root of the flow analysis that's currently
  /// in progress, or `null` if flow analysis isn't currently in progress.
  ///
  /// This is the node that was passed to [flowAnalysisRoot_enter]; when
  /// [flowAnalysisRoot_exit] is called, the resulting [FlowAnalysisLog] is
  /// stored in this node's [FlowAnalysisRootImpl.flowAnalysisLog].
  FlowAnalysisRootImpl? _flowAnalysisRoot;

  /// Whether flow analysis should be configured with logging enabled.
  ///
  /// Flow analysis logging should be enabled during normal analysis of a source
  /// file; this allows the flow analysis state to later be queried based on
  /// source code offset; this will allow the analysis server to query the type
  /// of `this` when doing code completions.
  ///
  /// Flow analysis logging should be disabled during summary linking; this
  /// avoids unnecessary work, and also avoids triggering assertions that would
  /// otherwise fire based on the fact that summaries don't contain useful
  /// source code offsets.
  final bool enableLog;

  new(
    bool retainDataForTesting, {
    required TypeSystemOperations typeSystemOperations,
    required TypeAnalyzerOptions typeAnalyzerOptions,
    required bool enableLog,
  }) : this._(
         typeSystemOperations,
         retainDataForTesting ? FlowAnalysisDataForTesting() : null,
         typeAnalyzerOptions: typeAnalyzerOptions,
         enableLog: enableLog,
       );

  new _(
    this.typeOperations,
    this.dataForTesting, {
    required this.typeAnalyzerOptions,
    required this.enableLog,
  });

  /// Whether flow analysis is currently available.
  bool get isActive => flow != null;

  LocalVariableTypeProvider get localVariableTypeProvider {
    return _LocalVariableTypeProvider(this);
  }

  void asExpression(AsExpressionImpl node) {
    if (flow == null) return;

    var expression = node.expression2;
    var typeAnnotation = node.type;

    flow!.asExpression_end(
      getExpressionInfo(expression),
      subExpressionType: SharedTypeView(expression.typeOrThrow),
      castType: SharedTypeView(typeAnnotation.typeOrThrow),
      offset: typeAnnotation.endToken.offset,
    );
  }

  void breakStatement(BreakStatement node) {
    var target = getLabelTarget(node, node.label?.element, isBreak: true);
    flow!.handleBreak(target, offset: node.semicolon.offset);
  }

  /// Mark the [node] as unreachable if it is not covered by another node that
  /// is already known to be unreachable.
  void checkUnreachableNode(AstNode node) {
    if (flow == null) return;
    if (flow!.isReachable) return;

    if (dataForTesting != null) {
      dataForTesting!.unreachableNodes.add(node);
    }
  }

  /// This method is called whenever the [TypeAnalyzer] enters a closure (a
  /// function expression or local function declaration) inside a flow
  /// analysis root.
  ///
  /// The closure's [parameters] are declared to flow analysis at [offset].
  void closure_enter(
    AstNodeImpl node,
    List<FormalParameterElementImpl>? parameters, {
    required int offset,
  }) {
    flow!.functionExpression_begin(node, offset: offset);

    if (parameters != null) {
      for (var parameter in parameters) {
        flow!.declare(
          parameter,
          SharedTypeView(parameter.type),
          initialized: true,
          offset: offset,
        );
      }
    }
  }

  /// Computes the [FlowAnalysisPrePass] for the code that [visit] visits.
  FlowAnalysisPrePass<AstNodeImpl, PromotableElementImpl>
  computeFlowAnalysisPrePass(
    List<FormalParameterElementImpl>? parameters, {
    bool retainDataForTesting = false,
    required void Function(AstVisitor2<Object?> visitor) visit,
  }) {
    FlowAnalysisPrePass<AstNodeImpl, PromotableElementImpl>
    flowAnalysisPrePass = retainDataForTesting
        ? FlowAnalysisPrePassForTesting()
        : FlowAnalysisPrePass();
    var flowAnalysisPrePassVisitor = _FlowAnalysisPrePassVisitor(
      flowAnalysisPrePass,
      typeAnalyzerOptions: typeAnalyzerOptions,
    );
    flowAnalysisPrePassVisitor._declareParameters(parameters);
    visit(flowAnalysisPrePassVisitor);
    flowAnalysisPrePass.finish();
    return flowAnalysisPrePass;
  }

  void continueStatement(ContinueStatement node) {
    var target = getLabelTarget(node, node.label?.element, isBreak: false);
    flow!.handleContinue(target, offset: node.semicolon.offset);
  }

  void executableDeclaration_exit(
    FunctionBody body,
    bool isClosure, {
    required int offset,
  }) {
    if (isClosure) {
      flow!.functionExpression_end(offset: offset);
    }
    if (!flow!.isReachable) {
      dataForTesting?.functionBodiesThatDontComplete.add(body);
    }
  }

  /// This method is called whenever the [TypeAnalyzer] enters a *flow
  /// analysis root* (see [FlowAnalysisRootImpl]).
  ///
  /// It causes flow analysis to be initialized.
  ///
  /// [node] is the flow analysis root that is being entered. [parameters] is
  /// the formal parameter list of [node], or `null` if [node] doesn't have a
  /// formal parameter list. The parameters are declared to flow analysis (and
  /// to the pre-traversal), at [offset].
  ///
  /// [visit] is a callback that visits the region of code rooted at [node].
  /// This is used to compute assigned variables information within the
  /// region. It must visit exactly the parts of [node] that are analyzed while
  /// flow analysis is active for [node] (so, for example, not metadata that's
  /// resolved before this method is called). If that's all of [node]'s
  /// children, pass `node.visitChildren2`.
  void flowAnalysisRoot_enter(
    FlowAnalysisRootImpl node,
    List<FormalParameterElementImpl>? parameters, {
    required void Function(AstVisitor2<Object?> visitor) visit,
    required int offset,
  }) {
    inferenceLogWriter?.enterFlowAnalysisRoot(node);
    assert(flow == null);
    assert(_flowAnalysisRoot == null);
    _flowAnalysisRoot = node;
    flowAnalysisPrePass = computeFlowAnalysisPrePass(
      parameters,
      retainDataForTesting: dataForTesting != null,
      visit: visit,
    );
    if (dataForTesting != null) {
      dataForTesting!.flowAnalysisPrePass[node] =
          flowAnalysisPrePass
              as FlowAnalysisPrePassForTesting<
                AstNodeImpl,
                PromotableElementImpl
              >;
    }
    flow =
        FlowAnalysis<
            AstNodeImpl,
            StatementImpl,
            ExpressionImpl,
            PromotableElementImpl
          >(
            typeOperations,
            flowAnalysisPrePass!,
            typeAnalyzerOptions: typeAnalyzerOptions,
            enableLog: enableLog,
          )
          ..checkOffset(offset);
    if (parameters != null) {
      // The pre-traversal declares the parameters (see
      // [computeFlowAnalysisPrePass]), so flow analysis must declare them too.
      for (var parameter in parameters) {
        flow!.declare(
          parameter,
          SharedTypeView(parameter.type),
          initialized: true,
          offset: offset,
        );
      }
    }
  }

  /// This method is called whenever the [TypeAnalyzer] leaves a *flow
  /// analysis root* (see [FlowAnalysisRootImpl]).
  ///
  /// The [FlowAnalysisLog] that was collected by flow analysis during
  /// resolution of the region of code is stored in
  /// [FlowAnalysisRootImpl.flowAnalysisLog] of the node that was passed to
  /// [flowAnalysisRoot_enter]. (If flow analysis logging is not currently
  /// enabled, `null` is stored.)
  void flowAnalysisRoot_exit() {
    inferenceLogWriter?.exitFlowAnalysisRoot();
    // Set this.flow to null before doing any clean-up so that if an exception
    // is raised, the state is already updated correctly, and we don't have
    // cascading failures.
    var flow = this.flow;
    this.flow = null;
    flowAnalysisPrePass = null;
    var flowAnalysisRoot = _flowAnalysisRoot;
    _flowAnalysisRoot = null;

    flow!.finish();
    flowAnalysisRoot!.flowAnalysisLog = flow.getLog();
  }

  void for_bodyBegin(
    AstNode node,
    ExpressionImpl? condition, {
    required int offset,
  }) {
    flow?.for_bodyBegin(
      node is StatementImpl ? node : null,
      switch (condition) {
        null => flow?.booleanLiteral(true),
        var condition => getExpressionInfo(condition),
      },
      offset: offset,
    );
  }

  void for_conditionBegin(AstNodeImpl node, {required int offset}) {
    flow?.for_conditionBegin(node, offset: offset);
  }

  /// Gets the [ExpressionInfo] associated with the [expression].
  ///
  /// If [expression] is `null`, or there is no [ExpressionInfo] associated with
  /// the [expression], then `null` is returned.
  ExpressionInfo? getExpressionInfo(Expression? expression) =>
      _expressionInfoMap[expression];

  bool isDefinitelyAssigned(AstNode node, PromotableElementImpl element) {
    var isAssigned = flow!.isAssigned(element);

    if (dataForTesting != null) {
      if (isAssigned) {
        dataForTesting!.definitelyAssigned.add(node);
      } else {
        dataForTesting!.notDefinitelyAssigned.add(node);
      }
    }

    return isAssigned;
  }

  bool isDefinitelyUnassigned(AstNode node, PromotableElementImpl element) {
    var isUnassigned = flow!.isUnassigned(element);

    if (dataForTesting != null && isUnassigned) {
      dataForTesting!.definitelyUnassigned.add(node);
    }

    return isUnassigned;
  }

  void isExpression(IsExpressionImpl node) {
    if (flow == null) return;

    var expression = node.expression2;
    var typeAnnotation = node.type;

    storeExpressionInfo(
      node,
      flow!.isExpression_end(
        getExpressionInfo(expression),
        node.notOperator != null,
        subExpressionType: SharedTypeView(expression.typeOrThrow),
        checkedType: SharedTypeView(typeAnnotation.typeOrThrow),
      ),
    );
  }

  void labeledStatement_enter(LabeledStatementImpl node) {
    if (flow == null) return;

    flow!.labeledStatement_begin(node, offset: node.offset);
  }

  void labeledStatement_exit(LabeledStatement node) {
    if (flow == null) return;

    flow!.labeledStatement_end(offset: node.statement2.endToken.offset);
  }

  void localVariablesDeclaration(LocalVariablesDeclarationImpl node) {
    if (flow != null) {
      var variables = node.variables;
      for (var i = 0; i < variables.length; ++i) {
        var variable = variables[i];
        var declaredElement = variable.declaredFragment!.element;
        flow!.declare(
          declaredElement,
          SharedTypeView(declaredElement.type),
          initialized: variable.initializer2 != null,
          offset: node.offset,
        );
      }
    }
  }

  /// Associates [expression] with the given [expressionInfo] object, for later
  /// retrieval by [getExpressionInfo].
  void storeExpressionInfo(
    Expression expression,
    ExpressionInfo? expressionInfo,
  ) {
    _expressionInfoMap[expression] = expressionInfo;
  }

  /// Moves flow information when resolution replaces an expression node.
  void transferExpressionInfo(
    Expression oldExpression,
    Expression newExpression,
  ) {
    if (_expressionInfoMap.containsKey(oldExpression)) {
      _expressionInfoMap[newExpression] = _expressionInfoMap[oldExpression];
    }
  }

  /// Transfers any test data that was recorded for [oldNode] so that it is now
  /// associated with [newNode].  We need to do this when doing AST rewriting,
  /// so that test data can be found using the rewritten tree.
  void transferTestData(AstNode oldNode, AstNode newNode) {
    var dataForTesting = this.dataForTesting;
    if (dataForTesting != null) {
      var oldNonPromotionReasons = dataForTesting.nonPromotionReasons[oldNode];
      if (oldNonPromotionReasons != null) {
        dataForTesting.nonPromotionReasons[newNode] = oldNonPromotionReasons;
      }
    }
  }

  /// Runs [operation] with flow analysis available for [node].
  ///
  /// If flow analysis is already active, reuses it. Otherwise this method makes
  /// [node] a flow analysis root, and closes the resulting flow analysis region
  /// after [operation]. In that case, [visit] is passed to
  /// [flowAnalysisRoot_enter].
  T withFlowAnalysis<T>({
    required FlowAnalysisRootImpl node,
    required List<FormalParameterElementImpl>? formalParameters,
    required T Function() operation,
    required void Function(AstVisitor2<Object?> visitor) visit,
    required int offset,
  }) {
    if (isActive) {
      return operation();
    }

    flowAnalysisRoot_enter(
      node,
      formalParameters,
      visit: visit,
      offset: offset,
    );
    flow!.checkOffset(offset);
    var result = operation();
    flowAnalysisRoot_exit();
    return result;
  }

  /// Whether [reference], a read or write of [variable], comes before the
  /// declaration of [variable] is complete, which is a compile-time error
  /// (e.g. `x` in `x; var x = 0;`, `x = 1; var x = 0;`, `var (x,) = (x,);`,
  /// or `if (o case int x || x)`).
  ///
  /// Flow analysis has no state for [variable] at such a read or write, so
  /// this is passed to `FlowAnalysis.variableRead`, `FlowAnalysis.write`, or
  /// `FlowAnalysis.assignedVariablePattern` as `mayBeUndeclared`. Since that
  /// only affects an assertion, clients should call this through
  /// [debugMayBeUndeclared], which only calls it when assertions are enabled.
  ///
  /// [reference] must be attached to the AST. This only looks at the
  /// position of [reference] relative to the declaration of [variable], not
  /// at flow analysis's state, so it doesn't hide bugs where a variable
  /// that's in scope wasn't declared to flow analysis. (A local variable
  /// declared with `var x = ...` is declared to flow analysis before its
  /// initializer is analyzed, so accesses to it in its initializer don't need
  /// this.)
  static bool debugIsAccessBeforeDeclaration(
    AstNode reference,
    PromotableElementImpl variable,
  ) {
    if (variable is! LocalVariableElementImpl) return false;
    var nameOffset = variable.firstFragment.nameOffset;
    if (nameOffset != null && reference.offset < nameOffset) return true;
    // Look for an enclosing construct that declares [variable], and whose
    // variables aren't in scope yet at [reference].
    for (AstNode? node = reference.parent2; node != null; node = node.parent2) {
      switch (node) {
        case GuardedPatternImpl(:var pattern, :var variables):
          if (variables.values.contains(variable)) {
            // The variables are in scope in the guard, but not in the pattern.
            return pattern.offset <= reference.offset &&
                reference.end <= pattern.end;
          }
        case PatternVariableDeclarationImpl(:var elements):
          // The variables aren't in scope anywhere in the declaration (in the
          // pattern or the initializer).
          if (elements.contains(variable)) return true;
        default:
          break;
      }
    }
    return false;
  }

  /// Computes the `mayBeUndeclared` argument to pass to
  /// `FlowAnalysis.variableRead`, `FlowAnalysis.write`, or
  /// `FlowAnalysis.assignedVariablePattern` for [reference], a read or write
  /// of [variable].
  ///
  /// That argument only affects an assertion, so this returns `false` without
  /// doing any work when assertions are disabled. When they're enabled, it
  /// returns the result of [debugIsAccessBeforeDeclaration].
  @pragma('vm:prefer-inline')
  static bool debugMayBeUndeclared(
    AstNode reference,
    PromotableElementImpl variable,
  ) {
    var result = false;
    assert(() {
      result = debugIsAccessBeforeDeclaration(reference, variable);
      return true;
    }());
    return result;
  }

  /// Return the target of the `break` or `continue` statement with the
  /// [element] label. The [element] might be `null` (when the statement does
  /// not specify a label), so the default enclosing target is returned.
  ///
  /// [isBreak] is `true` for `break`, and `false` for `continue`.
  static StatementImpl? getLabelTarget(
    AstNode? node,
    Element? element, {
    required bool isBreak,
  }) {
    for (; node != null; node = node.parent2) {
      if (element == null) {
        switch (node) {
          case DoStatementImpl():
            return node;
          case ForStatementImpl():
            return node;
          case SwitchStatementImpl() when isBreak:
            return node;
          case WhileStatementImpl():
            return node;
        }
      } else {
        if (node is LabeledStatementImpl) {
          if (_hasLabel(node.labels, element)) {
            var statement = node.statement2;
            // The inner statement is returned for labeled loops and
            // switch statements, while the LabeledStatement is returned
            // for the other known targets. This could be possibly changed
            // so that the inner statement is always returned.
            if (statement is ForStatement ||
                statement is SwitchStatement ||
                statement is WhileStatement ||
                statement is DoStatement) {
              return statement;
            } else {
              return node;
            }
          }
        }
        if (node is SwitchStatementImpl) {
          for (var member in node.members) {
            if (_hasLabel(member.labels, element)) {
              return node;
            }
          }
        }
      }
    }
    return null;
  }

  static bool _hasLabel(List<Label> labels, Element element) {
    for (var nodeLabel in labels) {
      if (identical(nodeLabel.declaredFragment!.element, element)) {
        return true;
      }
    }
    return false;
  }
}

class TypeSystemOperations
    with
        TypeAnalyzerOperationsMixin<
          PromotableElementImpl,
          InterfaceTypeImpl,
          InterfaceElementImpl,
          AstNodeImpl
        >
    implements
        TypeAnalyzerOperations<
          PromotableElementImpl,
          InterfaceTypeImpl,
          InterfaceElementImpl,
          AstNodeImpl
        > {
  final bool strictCasts;
  final TypeSystemImpl typeSystem;

  new(this.typeSystem, {required this.strictCasts});

  @override
  SharedTypeView get boolType {
    return SharedTypeView(typeSystem.typeProvider.boolType);
  }

  @override
  SharedTypeView get doubleType {
    throw UnimplementedError('TODO(paulberry)');
  }

  @override
  SharedTypeView get dynamicType {
    return SharedTypeView(typeSystem.typeProvider.dynamicType);
  }

  @override
  SharedTypeView get errorType {
    return SharedTypeView(InvalidTypeImpl.instance);
  }

  @override
  SharedTypeView get intType {
    throw UnimplementedError('TODO(paulberry)');
  }

  @override
  SharedTypeView get neverType {
    return SharedTypeView(typeSystem.typeProvider.neverType);
  }

  @override
  SharedTypeView get nullType {
    return SharedTypeView(typeSystem.typeProvider.nullType);
  }

  @override
  SharedTypeView get objectQuestionType {
    return SharedTypeView(typeSystem.objectQuestion);
  }

  @override
  SharedTypeView get objectType {
    return SharedTypeView(typeSystem.objectNone);
  }

  @override
  SharedTypeSchemaView get unknownType {
    return SharedTypeSchemaView(UnknownInferredType.instance);
  }

  @override
  TypeClassification classifyType(SharedTypeView type) {
    TypeImpl unwrapped = type.unwrapTypeView();
    if (type is InvalidType) {
      return TypeClassification.potentiallyNullable;
    } else if (isSubtypeOfInternal(
      unwrapped,
      typeSystem.typeProvider.objectType,
    )) {
      return TypeClassification.nonNullable;
    } else if (isSubtypeOfInternal(
      unwrapped,
      typeSystem.typeProvider.nullType,
    )) {
      return TypeClassification.nullOrEquivalent;
    } else {
      return TypeClassification.potentiallyNullable;
    }
  }

  @override
  TypeConstraintGenerator<
    PromotableElementImpl,
    InterfaceTypeImpl,
    InterfaceElementImpl,
    AstNodeImpl
  >
  createTypeConstraintGenerator({
    required covariant TypeConstraintGenerationDataForTesting?
    typeConstraintGenerationDataForTesting,
    required List<SharedTypeParameterView> typeParametersToInfer,
    required covariant TypeSystemOperations typeAnalyzerOperations,
    required bool inferenceUsingBoundsIsEnabled,
  }) {
    return TypeConstraintGatherer(
      typeParameters: typeParametersToInfer.cast<TypeParameterElementImpl>(),
      inferenceUsingBoundsIsEnabled: inferenceUsingBoundsIsEnabled,
      typeSystemOperations: typeAnalyzerOperations,
      dataForTesting: typeConstraintGenerationDataForTesting,
    );
  }

  @override
  SharedTypeView extensionTypeErasure(SharedTypeView type) {
    return SharedTypeView(type.unwrapTypeView<TypeImpl>().extensionTypeErasure);
  }

  @override
  SharedTypeView factor(SharedTypeView from, SharedTypeView what) {
    return SharedTypeView(
      typeSystem.factor(
        from.unwrapTypeView<TypeImpl>(),
        what.unwrapTypeView<TypeImpl>(),
      ),
    );
  }

  @override
  SharedTypeView flatten(SharedTypeView type) {
    return typeSystem.flatten(type.unwrapTypeView()).wrapSharedTypeView();
  }

  @override
  SharedType futureOrTypeInternal(TypeImpl argumentType) {
    return typeSystem.typeProvider.futureOrType(argumentType);
  }

  @override
  TypeImpl futureTypeInternal(TypeImpl argumentType) {
    return typeSystem.typeProvider.futureType(argumentType);
  }

  @override
  TypeDeclarationKind? getTypeDeclarationKindInternal(TypeImpl type) {
    if (isInterfaceTypeInternal(type)) {
      return TypeDeclarationKind.interfaceDeclaration;
    } else if (isExtensionTypeInternal(type)) {
      return TypeDeclarationKind.extensionTypeDeclaration;
    } else {
      return null;
    }
  }

  @override
  Variance getTypeParameterVariance(
    InterfaceElementImpl typeDeclaration,
    int parameterIndex,
  ) {
    return typeDeclaration.typeParameters[parameterIndex].variance;
  }

  @override
  TypeImpl glbInternal(TypeImpl type1, TypeImpl type2) {
    return typeSystem.greatestLowerBound(type1, type2);
  }

  @override
  SharedTypeView greatestClosureOfSchema(
    SharedTypeSchemaView schema, {
    SharedTypeView? topType,
  }) {
    return SharedTypeView(
      typeSystem.greatestClosureOfSchema(schema.unwrapTypeSchemaView()),
    );
  }

  @override
  TypeImpl greatestClosureOfTypeInternal(
    TypeImpl type,
    List<SharedTypeParameter> typeParametersToEliminate,
  ) {
    return typeSystem.greatestClosure(
      type,
      typeParametersToEliminate.cast<TypeParameterElementImpl>(),
    );
  }

  @override
  bool isAlwaysExhaustiveType(SharedTypeView type) {
    return typeSystem.isAlwaysExhaustive(type.unwrapTypeView<TypeImpl>());
  }

  @override
  bool isAssignableTo(SharedTypeView fromType, SharedTypeView toType) {
    return typeSystem.isAssignableTo(
      fromType.unwrapTypeView<TypeImpl>(),
      toType.unwrapTypeView<TypeImpl>(),
      strictCasts: strictCasts,
    );
  }

  @override
  bool isBottomType(SharedTypeView type) {
    return type.unwrapTypeView<TypeImpl>().isBottom;
  }

  @override
  bool isBoundOmitted(SharedTypeParameter typeParameter) {
    return typeParameter.boundShared == null;
  }

  @override
  bool isDartCoreFunctionInternal(TypeImpl type) {
    return type.nullabilitySuffix == NullabilitySuffix.none &&
        type.isDartCoreFunction;
  }

  @override
  bool isDartCoreRecordInternal(TypeImpl type) {
    return type.nullabilitySuffix == NullabilitySuffix.none &&
        type.isDartCoreRecord;
  }

  @override
  bool isExtensionTypeInternal(TypeImpl type) {
    return type is InterfaceType && type.element is ExtensionTypeElement;
  }

  @override
  bool isFinal(PromotableElementImpl variable) {
    return variable.isFinal;
  }

  @override
  bool isInterfaceTypeInternal(TypeImpl type) {
    return type is InterfaceType &&
        !type.isDartCoreNull &&
        !type.isDartAsyncFutureOr &&
        type.element is! ExtensionTypeElement;
  }

  @override
  bool isInvalidType(SharedTypeView type) {
    return type.unwrapTypeView<TypeImpl>() is InvalidType;
  }

  @override
  bool isKnownType(SharedTypeSchemaView typeSchema) {
    return UnknownInferredType.isKnown(
      typeSchema.unwrapTypeSchemaView<TypeImpl>(),
    );
  }

  @override
  bool isNonNullableInternal(TypeImpl type) {
    return typeSystem.isNonNullable(type);
  }

  @override
  bool isNullableInternal(TypeImpl type) {
    return typeSystem.isNullable(type);
  }

  @override
  bool isObject(SharedTypeView type) {
    return type.unwrapTypeView<TypeImpl>().isDartCoreObject &&
        !type.isQuestionType;
  }

  @override
  bool isPropertyPromotable(Object property) {
    if (property is! PropertyAccessorElement) return false;
    var field = property.variable;
    if (field is! FieldElement) return false;
    return field.isPromotable;
  }

  @override
  bool isSubtypeOfInternal(TypeImpl leftType, TypeImpl rightType) {
    return typeSystem.isSubtypeOf(leftType, rightType);
  }

  @override
  bool isTypeParameterType(SharedTypeView type) {
    return type.unwrapTypeView<TypeImpl>() is TypeParameterType;
  }

  @override
  bool isTypeSchemaSatisfied({
    required SharedTypeSchemaView typeSchema,
    required SharedTypeView type,
  }) {
    return typeSystem.isSubtypeOf(
      type.unwrapTypeView<TypeImpl>(),
      typeSchema.unwrapTypeSchemaView(),
    );
  }

  @override
  bool isVariableFinal(PromotableElementImpl element) {
    return element.isFinal;
  }

  @override
  SharedTypeSchemaView iterableTypeSchema(
    SharedTypeSchemaView elementTypeSchema,
  ) {
    return SharedTypeSchemaView(
      typeSystem.typeProvider.iterableType(
        elementTypeSchema.unwrapTypeSchemaView<TypeImpl>(),
      ),
    );
  }

  @override
  SharedTypeView leastClosureOfSchema(SharedTypeSchemaView schema) {
    return SharedTypeView(
      typeSystem.leastClosureOfSchema(schema.unwrapTypeSchemaView()),
    );
  }

  @override
  TypeImpl leastClosureOfTypeInternal(
    TypeImpl type,
    List<SharedTypeParameter> typeParametersToEliminate,
  ) {
    return typeSystem.leastClosure(
      type,
      typeParametersToEliminate.cast<TypeParameterElementImpl>(),
    );
  }

  @override
  TypeImpl listTypeInternal(TypeImpl elementType) {
    return typeSystem.typeProvider.listType(elementType);
  }

  @override
  SharedType? lookupMemberTypeInternal(
    covariant SharedType type,
    String lookupName,
  ) {
    // TODO(cstefantsova): Implement lookupMemberTypeInternal.
    throw UnimplementedError();
  }

  @override
  TypeImpl lubInternal(TypeImpl type1, TypeImpl type2) {
    return typeSystem.leastUpperBound(type1, type2);
  }

  @override
  TypeImpl makeNullableInternal(TypeImpl type) {
    return typeSystem.makeNullable(type);
  }

  @override
  TypeImpl mapTypeInternal({
    required TypeImpl keyType,
    required TypeImpl valueType,
  }) {
    return typeSystem.typeProvider.mapType(keyType, valueType);
  }

  @override
  TypeImpl? matchFutureOrInternal(TypeImpl type) {
    if (type is InterfaceTypeImpl && type.isDartAsyncFutureOr) {
      return type.typeArguments[0];
    } else {
      return null;
    }
  }

  @override
  TypeParameterElementImpl? matchInferableParameterInternal(TypeImpl type) {
    if (type is TypeParameterTypeImpl) {
      return type.element;
    } else {
      return null;
    }
  }

  @override
  TypeImpl? matchIterableTypeInternal(TypeImpl type) {
    var iterableElement = typeSystem.typeProvider.iterableElement;
    var listType = type.asInstanceOf(iterableElement);
    return listType?.typeArguments[0];
  }

  @override
  SharedTypeView? matchListType(SharedTypeView type) {
    var listElement = typeSystem.typeProvider.listElement;
    var listType = type.unwrapTypeView<TypeImpl>().asInstanceOf(listElement);
    return listType == null ? null : SharedTypeView(listType.typeArguments[0]);
  }

  @override
  ({SharedTypeView keyType, SharedTypeView valueType})? matchMapType(
    SharedTypeView type,
  ) {
    var mapElement = typeSystem.typeProvider.mapElement;
    var mapType = type.unwrapTypeView<TypeImpl>().asInstanceOf(mapElement);
    if (mapType != null) {
      return (
        keyType: SharedTypeView(mapType.typeArguments[0]),
        valueType: SharedTypeView(mapType.typeArguments[1]),
      );
    }
    return null;
  }

  @override
  SharedTypeView? matchStreamType(SharedTypeView type) {
    var streamElement = typeSystem.typeProvider.streamElement;
    var listType = type.unwrapTypeView<TypeImpl>().asInstanceOf(streamElement);
    return listType == null ? null : SharedTypeView(listType.typeArguments[0]);
  }

  @override
  TypeDeclarationMatchResult<InterfaceTypeImpl, InterfaceElementImpl>?
  matchTypeDeclarationTypeInternal(TypeImpl type) {
    if (isInterfaceTypeInternal(type)) {
      InterfaceTypeImpl interfaceType = type as InterfaceTypeImpl;
      return TypeDeclarationMatchResult(
        typeDeclarationKind: TypeDeclarationKind.interfaceDeclaration,
        typeDeclarationType: interfaceType,
        typeDeclaration: interfaceType.element,
        typeArguments: interfaceType.typeArguments,
      );
    } else if (isExtensionTypeInternal(type)) {
      InterfaceTypeImpl interfaceType = type as InterfaceTypeImpl;
      return TypeDeclarationMatchResult(
        typeDeclarationKind: TypeDeclarationKind.extensionTypeDeclaration,
        typeDeclarationType: interfaceType,
        typeDeclaration: interfaceType.element,
        typeArguments: interfaceType.typeArguments,
      );
    } else {
      return null;
    }
  }

  @override
  TypeImpl? matchTypeParameterBoundInternal(TypeImpl type) {
    if (type is TypeParameterTypeImpl &&
        type.nullabilitySuffix == NullabilitySuffix.none) {
      return type.promotedBound ?? type.element.bound;
    } else {
      return null;
    }
  }

  @override
  SharedTypeView normalize(SharedTypeView type) {
    return SharedTypeView(
      typeSystem.normalize(type.unwrapTypeView<TypeImpl>()),
    );
  }

  @override
  SharedTypeView promoteToNonNull(SharedTypeView type) {
    return SharedTypeView(
      typeSystem.promoteToNonNull(type.unwrapTypeView<TypeImpl>()),
    );
  }

  @override
  TypeImpl recordTypeInternal({
    required List<SharedType> positional,
    required List<(String, SharedType)> named,
  }) {
    return RecordTypeImpl(
      positionalFields: positional.map((type) {
        return RecordTypePositionalFieldImpl(type: type as DartType);
      }).toList(),
      namedFields: named.map((namedType) {
        var (name, type) = namedType;
        return RecordTypeNamedFieldImpl(name: name, type: type as DartType);
      }).toList(),
      nullabilitySuffix: NullabilitySuffix.none,
    );
  }

  @override
  SharedTypeSchemaView streamTypeSchema(
    SharedTypeSchemaView elementTypeSchema,
  ) {
    return SharedTypeSchemaView(
      typeSystem.typeProvider.streamType(
        elementTypeSchema.unwrapTypeSchemaView<TypeImpl>(),
      ),
    );
  }

  @override
  TypeImpl substituteTypeFromIterables(
    covariant TypeImpl typeToSubstitute,
    List<SharedTypeParameter> typeParameters,
    List<SharedType> types,
  ) {
    return Substitution.fromPairs2(
      typeParameters.cast(),
      types.cast(),
    ).substituteType(typeToSubstitute);
  }

  @override
  SharedTypeView? tryPromoteToType(SharedTypeView to, SharedTypeView from) {
    var result = typeSystem.tryPromoteToType(
      to.unwrapTypeView<TypeImpl>(),
      from.unwrapTypeView<TypeImpl>(),
    );
    return result == null ? null : SharedTypeView(result);
  }

  @override
  SharedTypeSchemaView typeToSchema(SharedTypeView type) {
    return SharedTypeSchemaView(type.unwrapTypeView());
  }

  @override
  SharedTypeView variableType(PromotableElementImpl variable) {
    return SharedTypeView(variable.type);
  }

  @override
  PropertyNonPromotabilityReason? whyPropertyIsNotPromotable(
    covariant ExecutableElement property,
  ) {
    if (property.isPublic) return PropertyNonPromotabilityReason.isNotPrivate;
    if (property is! PropertyAccessorElement) {
      return PropertyNonPromotabilityReason.isNotField;
    }
    var field = property.variable;
    if (field is! FieldElement) {
      return PropertyNonPromotabilityReason.isNotField;
    }
    if (field.isOriginGetterSetter) {
      // The field is synthetic but not the property; this means that what was
      // declared by the user was the property (the getter).
      return PropertyNonPromotabilityReason.isNotField;
    }
    if (field.isPromotable) return null;
    if (field.isExternal) return PropertyNonPromotabilityReason.isExternal;
    if (!field.isFinal) return PropertyNonPromotabilityReason.isNotFinal;
    // Non-promotion reason must be due to a conflict with some other
    // declaration, or because field promotion is disabled.
    return null;
  }
}

/// The visitor that gathers local variables that are potentially assigned
/// in corresponding statements, such as loops, `switch` and `try`.
class _FlowAnalysisPrePassVisitor extends RecursiveAstVisitor2<void> {
  final FlowAnalysisPrePass<AstNode, PromotableElementImpl> flowAnalysisPrePass;

  final TypeAnalyzerOptions typeAnalyzerOptions;

  new(this.flowAnalysisPrePass, {required this.typeAnalyzerOptions});

  @override
  void visitAnonymousMethodInvocation(AnonymousMethodInvocation node) {
    node.target2?.accept2(this);
    var parameters = node.parameters;
    if (parameters != null) {
      for (var parameter in parameters.allFormalParameters) {
        var element = parameter.declaredFragment?.element;
        if (element is FormalParameterElementImpl) {
          flowAnalysisPrePass.declare(element);
        }
      }
      parameters.accept2(this);
    }
    node.body.accept2(this);
  }

  @override
  void visitArgumentList(ArgumentList node) {
    super.visitArgumentList(node);
    for (var argument in node.arguments2) {
      var value = argument.argumentExpression2.unParenthesized2;
      if (value is FunctionExpression) {
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(value),
        );
      }
    }
  }

  @override
  void visitAssignedVariablePattern(AssignedVariablePattern node) {
    var element = node.element;
    if (element is PromotableElementImpl) {
      flowAnalysisPrePass.write(element);
    }
  }

  @override
  void visitCatchClause(covariant CatchClauseImpl node) {
    for (var identifier in [
      node.exceptionParameter,
      node.stackTraceParameter,
    ]) {
      if (identifier != null) {
        flowAnalysisPrePass.declare(identifier.declaredFragment!.element);
      }
    }
    super.visitCatchClause(node);
  }

  @override
  void visitCompoundAssignment(CompoundAssignment node) {
    _readAssignmentTarget(node.target);

    super.visitCompoundAssignment(node);

    _writeAssignmentTarget(node.target);
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    node.condition2.accept2(this);
    // The "then" and "else" branches are mutually exclusive (see
    // [FlowAnalysisPrePass.beginExclusiveGroup]). Since the "else" branch is
    // last, it doesn't need to be marked as an arm.
    flowAnalysisPrePass.beginExclusiveGroup();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginArm();
    node.thenExpression2.accept2(this);
    flowAnalysisPrePass.endArm();
    flowAnalysisPrePass.endNode(node);
    node.elseExpression2.accept2(this);
    flowAnalysisPrePass.endExclusiveGroup();
  }

  @override
  void visitDirectAssignment(DirectAssignment node) {
    super.visitDirectAssignment(node);
    _writeAssignmentTarget(node.target);
  }

  @override
  void visitDoStatement(DoStatement node) {
    flowAnalysisPrePass.beginNode();
    super.visitDoStatement(node);
    flowAnalysisPrePass.endNode(node, isLoop: true);
  }

  @override
  void visitField2(Field2 node) {
    throw StateError('Should not visit field declarations');
  }

  @override
  void visitForElement(covariant ForElementImpl node) {
    _handleFor(node, node.forLoopParts, node.body2);
  }

  @override
  void visitForStatement(covariant ForStatementImpl node) {
    _handleFor(node, node.forLoopParts, node.body2);
  }

  @override
  void visitFunctionExpression(covariant FunctionExpressionImpl node) {
    flowAnalysisPrePass.beginNode();
    var element = node.declaredFragment!.element;
    _declareParameters(element.formalParameters);
    super.visitFunctionExpression(node);
    flowAnalysisPrePass.endNode(node, isClosureOrLateVariableInitializer: true);
  }

  @override
  void visitGetterDeclaration(GetterDeclaration node) {
    throw StateError('Should not visit top level declarations');
  }

  @override
  void visitIfElement(covariant IfElementImpl node) {
    _visitIf(node);
  }

  @override
  void visitIfNull(IfNull node) {
    node.leftOperand.accept2(this);
    flowAnalysisPrePass.beginNode();
    node.rightOperand.accept2(this);
    flowAnalysisPrePass.endNode(node);
  }

  @override
  void visitIfNullAssignment(IfNullAssignment node) {
    _readAssignmentTarget(node.target);

    super.visitIfNullAssignment(node);

    _writeAssignmentTarget(node.target);
  }

  @override
  void visitIfStatement(covariant IfStatementImpl node) {
    _visitIf(node);
  }

  @override
  void visitInBodyConstructorDeclaration(InBodyConstructorDeclaration node) {
    throw StateError('Should not visit top level declarations');
  }

  @override
  void visitIncrementOrDecrementExpression(
    IncrementOrDecrementExpression node,
  ) {
    _readAssignmentTarget(node.target);
    node.visitChildren2(this);
    _writeAssignmentTarget(node.target);
  }

  @override
  void visitLocalFunctionDeclaration(
    covariant LocalFunctionDeclarationImpl node,
  ) {
    // The metadata and return type are resolved in the enclosing function,
    // before the local function's own flow analysis begins (see
    // [TypeAnalyzer.visitLocalFunctionDeclaration]). In valid code, they
    // contain only constant expressions, but in invalid code they may contain
    // writes, closures, and suspension points, which need to be visited outside
    // the local function's node.
    node.documentationComment?.accept2(this);
    node.metadata.accept2(this);
    node.returnType?.accept2(this);
    flowAnalysisPrePass.beginNode();
    var element = node.declaredFragment!.element;
    _declareParameters(element.formalParameters);
    node.typeParameters?.accept2(this);
    node.formalParameters.accept2(this);
    node.body.accept2(this);
    flowAnalysisPrePass.endNode(node, isClosureOrLateVariableInitializer: true);
  }

  @override
  void visitLocalVariable(covariant LocalVariableImpl node) {
    var declaredElement = node.declaredFragment!.element;
    flowAnalysisPrePass.declare(declaredElement);
    if (declaredElement.isLate && node.initializer != null) {
      flowAnalysisPrePass.beginNode();
      super.visitLocalVariable(node);
      flowAnalysisPrePass.endNode(
        node,
        isClosureOrLateVariableInitializer: true,
      );
    } else {
      super.visitLocalVariable(node);
    }
  }

  @override
  void visitLogicalAnd(LogicalAnd node) {
    node.leftOperand.accept2(this);
    flowAnalysisPrePass.beginNode();
    node.rightOperand.accept2(this);
    flowAnalysisPrePass.endNode(node);
  }

  @override
  void visitMethodDeclaration2(MethodDeclaration2 node) {
    throw StateError('Should not visit top level declarations');
  }

  @override
  void visitOperatorDeclaration(OperatorDeclaration node) {
    throw StateError('Should not visit top level declarations');
  }

  @override
  void visitPatternAssignment(PatternAssignment node) {
    // The writes performed by the pattern happen after the expression is
    // evaluated, so visit the expression first (see
    // [FlowAnalysisPrePass.writtenAfter]).
    node.expression2.accept2(this);
    node.pattern.accept2(this);
  }

  @override
  void visitPatternVariableDeclaration(
    covariant PatternVariableDeclarationImpl node,
  ) {
    for (var variable in node.elements) {
      flowAnalysisPrePass.declare(variable);
    }
    super.visitPatternVariableDeclaration(node);
  }

  @override
  void visitSetterDeclaration(SetterDeclaration node) {
    throw StateError('Should not visit top level declarations');
  }

  @override
  void visitSwitchExpression(covariant SwitchExpressionImpl node) {
    node.expression2.accept2(this);

    // The case bodies are mutually exclusive (see
    // [FlowAnalysisPrePass.beginExclusiveGroup]).
    flowAnalysisPrePass.beginExclusiveGroup();
    for (var case_ in node.cases) {
      var guardedPattern = case_.guardedPattern;
      var variables = guardedPattern.variables;
      for (var variable in variables.values) {
        flowAnalysisPrePass.declare(variable);
      }
      guardedPattern.accept2(this);
      // The guard is not part of the arm, since it may execute before later
      // cases.
      flowAnalysisPrePass.beginArm();
      case_.expression2.accept2(this);
      flowAnalysisPrePass.endArm();
    }
    flowAnalysisPrePass.endExclusiveGroup();
  }

  @override
  void visitSwitchStatement(covariant SwitchStatementImpl node) {
    node.expression2.accept2(this);

    flowAnalysisPrePass.beginNode();
    // The bodies of the member groups are mutually exclusive (see
    // [FlowAnalysisPrePass.beginExclusiveGroup]).
    flowAnalysisPrePass.beginExclusiveGroup();
    for (var group in node.memberGroups) {
      for (var member in group.members) {
        if (member is SwitchCaseImpl) {
          member.expression2.accept2(this);
        } else if (member is SwitchPatternCaseImpl) {
          var guardedPattern = member.guardedPattern;
          guardedPattern.pattern.accept2(this);
          for (var variable in guardedPattern.variables.values) {
            flowAnalysisPrePass.declare(variable);
          }
          guardedPattern.whenClause?.accept2(this);
        }
      }
      for (var variable in group.variables.values) {
        // We pass `ignoreDuplicates: true` because this variable might be the
        // same as one of the variables declared earlier under a specific switch
        // case.
        flowAnalysisPrePass.declare(variable, ignoreDuplicates: true);
      }
      flowAnalysisPrePass.beginArm();
      group.statements.accept2(this);
      flowAnalysisPrePass.endArm();
    }
    flowAnalysisPrePass.endExclusiveGroup();
    // A labeled case can be the target of a backward `continue`, so the switch
    // statement is treated as a loop. This must match the `hasLabels` argument
    // passed to `FlowAnalysis.switch_endAlternatives`.
    flowAnalysisPrePass.endNode(
      node,
      isLoop: node.memberGroups.any((group) => group.hasLabels),
    );
  }

  @override
  void visitTopLevelVariable2(TopLevelVariable2 node) {
    throw StateError('Should not visit top level declarations');
  }

  @override
  void visitTryStatement(TryStatement node) {
    var finallyBlock = node.finallyBlock;
    // The catch clauses are mutually exclusive (see
    // [FlowAnalysisPrePass.beginExclusiveGroup]). The try body is not an arm,
    // since a catch clause may execute after it.
    flowAnalysisPrePass.beginExclusiveGroup();
    flowAnalysisPrePass.beginNode(); // Begin info for [node].
    flowAnalysisPrePass.beginNode(); // Begin info for [node.body].
    node.body.accept2(this);
    flowAnalysisPrePass.endNode(node.body);

    for (var catchClause in node.catchClauses) {
      flowAnalysisPrePass.beginArm();
      catchClause.accept2(this);
      flowAnalysisPrePass.endArm();
    }
    flowAnalysisPrePass.endNode(node);
    // The finally block is not part of the group, since it may execute after
    // any of the catch clauses.
    flowAnalysisPrePass.endExclusiveGroup();

    finallyBlock?.accept2(this);
  }

  @override
  void visitUnqualifiedFunctionInvocation(
    covariant UnqualifiedFunctionInvocationImpl node,
  ) {
    // Invoking a local variable or formal parameter reads it.
    if (node.scopeLookupResult?.getter case PromotableElementImpl element) {
      flowAnalysisPrePass.read(element);
    }
    super.visitUnqualifiedFunctionInvocation(node);
  }

  @override
  void visitUnqualifiedNameExpression(
    covariant UnqualifiedNameExpressionImpl node,
  ) {
    if (node.scopeLookupResult?.getter case PromotableElementImpl element) {
      flowAnalysisPrePass.read(element);
    }
  }

  @override
  void visitWhileStatement(WhileStatement node) {
    flowAnalysisPrePass.beginNode();
    super.visitWhileStatement(node);
    flowAnalysisPrePass.endNode(node, isLoop: true);
  }

  void _declareParameters(List<FormalParameterElementImpl>? parameters) {
    if (parameters == null) return;
    for (var parameter in parameters) {
      flowAnalysisPrePass.declare(parameter);
    }
  }

  void _handleFor(AstNode node, ForLoopPartsImpl forLoopParts, AstNode body) {
    switch (forLoopParts) {
      case ForPartsImpl():
        switch (forLoopParts) {
          case ForPartsWithExpressionImpl():
            forLoopParts.initialization2?.accept2(this);
          case ForPartsWithDeclarationsImpl():
            forLoopParts.variables2.accept2(this);
          case ForPartsWithPatternImpl():
            forLoopParts.variables.accept2(this);
        }

        flowAnalysisPrePass.beginNode();
        forLoopParts.condition2?.accept2(this);
        body.accept2(this);
        flowAnalysisPrePass.beginForLoopUpdaters();
        forLoopParts.updaters2.accept2(this);
        flowAnalysisPrePass.endForLoopUpdaters();
        flowAnalysisPrePass.endNode(node, isLoop: true);
        flowAnalysisPrePass.recordForLoopHeaderVariables(
          flowAnalysisPrePass.getInfoForNode(node),
          forLoopParts.headerVariables,
        );
      case ForEachPartsImpl():
        var iterable = forLoopParts.iterable2;

        // The loop variable's (or pattern's) metadata and type are resolved
        // before the iterable (see [ForResolver]). In valid code, they contain
        // only constant expressions, but in invalid code they may contain
        // writes, closures, and suspension points, which need to be visited
        // in the same order (see [FlowAnalysisPrePass.writtenAfter]). (The loop
        // variable itself is declared below, inside the loop node.)
        switch (forLoopParts) {
          case ForEachPartsWithDeclarationImpl():
            forLoopParts.loopVariable.accept2(this);
          case ForEachPartsWithPatternImpl():
            forLoopParts.metadata.accept2(this);
          case ForEachPartsWithIdentifierImpl():
            break;
        }

        iterable.accept2(this);

        PromotableElementImpl? implicitlyWrittenElement;
        PromotableElementImpl? loopVariable;
        switch (forLoopParts) {
          case ForEachPartsWithIdentifierImpl():
            // Assigned-variable collection runs before expression resolution
            // fills in the write resolution. [ScopeAnalyzer] has already
            // recorded the scope lookup used by this prepass.
            var element = forLoopParts.target.scopeLookupResult?.getter;
            if (element is PromotableElementImpl) {
              flowAnalysisPrePass.write(element);
              implicitlyWrittenElement = element;
            }
          case ForEachPartsWithDeclarationImpl():
            loopVariable = forLoopParts.loopVariable.declaredFragment!.element;
            // The loop variable is declared here, and then moved into the loop
            // node (see below). This way, if the loop variable's metadata
            // refers to the loop variable (an error, but [ScopeAnalyzer]
            // resolves it to the loop variable anyway), the reference is
            // moved into the loop node too.
            flowAnalysisPrePass.declare(loopVariable);
          case ForEachPartsWithPatternImpl():
            if (!typeAnalyzerOptions.closureCreationOrderEnabled) {
              // Without the "closure-creation-order" feature, the pattern's
              // variables are declared outside the loop node, so the pattern
              // is visited outside it too.
              forLoopParts.pattern.accept2(this);
            }
            // The pattern's variables are declared here. With the
            // "closure-creation-order" feature, they're then moved into the
            // loop node (see below). This way, if the metadata refers to one
            // of them (an error, but [ScopeAnalyzer] resolves it to the
            // pattern variable anyway), the reference is moved into the loop
            // node too.
            for (var variable in forLoopParts.variables) {
              flowAnalysisPrePass.declare(variable);
            }
        }
        flowAnalysisPrePass.beginNode();
        if (loopVariable != null) {
          // The loop variable is declared inside the loop node, since each
          // iteration gets a fresh copy of it.
          flowAnalysisPrePass.moveDeclarationIntoCurrentNode(loopVariable);
        }
        if (typeAnalyzerOptions.closureCreationOrderEnabled &&
            forLoopParts is ForEachPartsWithPatternImpl) {
          // With the "closure-creation-order" feature, the pattern's variables
          // are declared inside the loop node, since each iteration gets fresh
          // copies of them.
          for (var variable in forLoopParts.variables) {
            flowAnalysisPrePass.moveDeclarationIntoCurrentNode(variable);
          }
          forLoopParts.pattern.accept2(this);
        }
        body.accept2(this);
        flowAnalysisPrePass.endNode(node, isLoop: true);
        if (implicitlyWrittenElement != null) {
          flowAnalysisPrePass.recordImplicitLoopWrite(
            flowAnalysisPrePass.getInfoForNode(node),
            implicitlyWrittenElement,
          );
        }
    }
  }

  void _readAssignmentTarget(AssignmentTarget target) {
    if (target is UnqualifiedNameAssignmentTargetImpl) {
      // Assigned-variable collection runs before expression resolution fills
      // in the target's read resolution. [ScopeAnalyzer] has already
      // recorded the scope lookup used by this prepass.
      var element = target.scopeLookupResult?.getter;
      if (element is PromotableElementImpl) {
        flowAnalysisPrePass.read(element);
      }
    }
  }

  void _visitIf(IfElementOrStatementImpl node) {
    node.expression2.accept2(this);

    // The "then" branch and the "else" branch are mutually exclusive (see
    // [FlowAnalysisPrePass.beginExclusiveGroup]). Since the "else" branch is
    // last, it doesn't need to be marked as an arm.
    var caseClause = node.caseClause;
    if (caseClause != null) {
      var guardedPattern = caseClause.guardedPattern;
      flowAnalysisPrePass.beginNode();
      guardedPattern.pattern.accept2(this);
      for (var variable in guardedPattern.variables.values) {
        flowAnalysisPrePass.declare(variable);
      }
      guardedPattern.whenClause?.accept2(this);
      // The guard is not part of the arm, since it may execute before the
      // "else" branch.
      flowAnalysisPrePass.beginExclusiveGroup();
      flowAnalysisPrePass.beginArm();
      node.ifTrue2.accept2(this);
      flowAnalysisPrePass.endArm();
      flowAnalysisPrePass.endNode(node);
      node.ifFalse2?.accept2(this);
      flowAnalysisPrePass.endExclusiveGroup();
    } else {
      flowAnalysisPrePass.beginExclusiveGroup();
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.beginArm();
      node.ifTrue2.accept2(this);
      flowAnalysisPrePass.endArm();
      flowAnalysisPrePass.endNode(node);
      node.ifFalse2?.accept2(this);
      flowAnalysisPrePass.endExclusiveGroup();
    }
  }

  void _writeAssignmentTarget(AssignmentTarget target) {
    if (target is UnqualifiedNameAssignmentTargetImpl) {
      // Assigned-variable collection runs before expression resolution fills
      // in the target's write resolution. [ScopeAnalyzer] has already
      // recorded the scope lookup used by this prepass.
      var element = target.scopeLookupResult?.getter;
      if (element is PromotableElementImpl) {
        flowAnalysisPrePass.write(element);
      }
    }
  }
}

/// The flow analysis based implementation of [LocalVariableTypeProvider].
class _LocalVariableTypeProvider implements LocalVariableTypeProvider {
  final FlowAnalysisHelper _manager;

  new(this._manager);

  @override
  TypeImpl getWriteType(InternalVariableElement element) {
    var flow = _manager.flow;
    if (element is PromotableElementImpl && flow != null) {
      var promotedType = flow.promotedType(element);
      if (promotedType != null) {
        return promotedType.unwrapTypeView<TypeImpl>();
      }
    }
    return element.type;
  }
}
