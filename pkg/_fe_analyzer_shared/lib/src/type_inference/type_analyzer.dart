// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../flow_analysis/flow_analysis.dart';
import '../types/shared_type.dart';
import 'body_inference_context.dart';
import 'null_shorting.dart';
import 'promotion_key_store.dart';
import 'type_analysis_result.dart';
import 'type_analyzer_operations.dart';

/// Information supplied by the client to [TypeAnalyzer.analyzeSwitchStatement]
/// about a default clause.
///
/// The client is free to `implement` or `extend` this class.
class CaseDefaultInfo<
  Node extends Object,
  Expression extends Node,
  Variable extends Object
>
    extends CaseHeadOrDefaultInfo<Node, Expression, Variable> {
  @override
  final int beginAlternativeOffset;

  @override
  final int endAlternativeOffset;

  new({this.beginAlternativeOffset = 0, this.endAlternativeOffset = 0});

  @override
  Null get guard => null;

  @override
  Null get pattern => null;

  @override
  Map<String, Variable> get variables => const {};
}

/// Information supplied by the client to [TypeAnalyzer.analyzeSwitchExpression]
/// or [TypeAnalyzer.analyzeSwitchStatement] about a single case head.
///
/// The client is free to `implement` or `extend` this class.
class CaseHeadInfo<
  Node extends Object,
  Expression extends Node,
  Variable extends Object
>
    extends CaseHeadOrDefaultInfo<Node, Expression, Variable> {
  @override
  final Node pattern;

  @override
  final Map<String, Variable> variables;

  @override
  final Expression? guard;

  @override
  final int beginAlternativeOffset;

  /// The source offset that flow analysis should associate with any state
  /// changes caused by joining repeated variables that occur in [pattern].
  final int finishJoinedPatternVariablesOffset;

  @override
  final int endAlternativeOffset;

  new({
    required this.pattern,
    required this.variables,
    this.guard,
    this.beginAlternativeOffset = 0,
    this.finishJoinedPatternVariablesOffset = 0,
    this.endAlternativeOffset = 0,
  });
}

/// Common base class for [CaseHeadInfo] and [CaseDefaultInfo].
sealed class CaseHeadOrDefaultInfo<
  Node extends Object,
  Expression extends Node,
  Variable extends Object
> {
  /// Last source offset that should be considered prior to the `case` or
  /// `default` clause. The offset of `case` keyword, `default` keyword, or
  /// label is probably the best choice.
  int get beginAlternativeOffset;

  /// Last source offset that should be considered part of the `case` or
  /// `default` clause (but not its body). The offset of the `:` token is
  /// probably the best choice.
  int get endAlternativeOffset;

  /// For a `case` clause that has a guard clause, the expression following
  /// `when`.  Otherwise `null`.
  Expression? get guard;

  /// For a `case` clause, the case pattern.  For a `default` clause, `null`.
  Node? get pattern;

  /// The pattern variables declared in [pattern]. Some of them are joins of
  /// individual pattern variable declarations. We don't know their types
  /// until we do type analysis. So, some of these variables might become
  /// not consistent.
  Map<String, Variable> get variables;
}

/// The kind of inconsistency identified for a variable.
enum JoinedPatternVariableInconsistency {
  /// No inconsistency.
  none(0),

  /// Only one branch of a logical-or pattern has the variable.
  logicalOr(4),

  /// Not every case of a shared case scope has the variable.
  sharedCaseAbsent(3),

  /// The shared case scope has a label or `default` case.
  sharedCaseHasLabel(2),

  /// The finality or type of the variable components is not the same.
  /// This is reported for both logical-or and shared cases.
  differentFinalityOrType(1);

  final int _severity;

  new(this._severity);

  /// Returns the most serious inconsistency for `this` or [other].
  JoinedPatternVariableInconsistency maxWith(
    JoinedPatternVariableInconsistency other,
  ) {
    return _severity > other._severity ? this : other;
  }

  /// Returns the most serious inconsistency for `this` or [others].
  JoinedPatternVariableInconsistency maxWithAll(
    Iterable<JoinedPatternVariableInconsistency> others,
  ) {
    JoinedPatternVariableInconsistency result = this;
    for (JoinedPatternVariableInconsistency other in others) {
      result = result.maxWith(other);
    }
    return result;
  }
}

/// The location where the join of a pattern variable happens.
enum JoinedPatternVariableLocation {
  /// A single pattern, from `logical-or` patterns.
  singlePattern,

  /// A shared `case` scope, when multiple `case`s share the same body.
  sharedCaseScope,
}

class MapPatternEntry<Expression extends Object, Pattern extends Object> {
  final Expression key;
  final Pattern value;

  new({required this.key, required this.value});
}

/// Information supplied by the client to [TypeAnalyzer.analyzeObjectPattern],
/// [TypeAnalyzer.analyzeRecordPattern], or
/// [TypeAnalyzer.analyzeRecordPatternSchema] about a single field in a record
/// or object pattern.
///
/// The client is free to `implement` or `extend` this class.
class RecordPatternField<Node extends Object, Pattern extends Object> {
  /// The client specific node from which this object was created.  It can be
  /// used for error reporting.
  final Node node;

  /// If not `null` then the field is named, otherwise it is positional.
  final String? name;
  final Pattern pattern;

  new({required this.node, required this.name, required this.pattern});
}

/// Kinds of relational pattern operators that shared analysis needs to
/// distinguish.
enum RelationalOperatorKind {
  /// The operator `==`
  equals,

  /// The operator `!=`
  notEquals,

  /// Any relational pattern operator other than `==` or `!=`
  other,
}

/// Information about a relational operator.
class RelationalOperatorResolution {
  final RelationalOperatorKind kind;
  final SharedTypeView parameterType;
  final SharedTypeView returnType;

  new({
    required this.kind,
    required this.parameterType,
    required this.returnType,
  });
}

/// Information supplied by the client to [TypeAnalyzer.analyzeSwitchExpression]
/// about an individual `case` or `default` clause.
///
/// The client is free to `implement` or `extend` this class.
class SwitchExpressionMemberInfo<
  Node extends Object,
  Expression extends Node,
  Variable extends Object
> {
  /// The [CaseHeadInfo] associated with this clause.
  final CaseHeadInfo<Node, Expression, Variable> head;

  /// The body of the `case` or `default` clause.
  final Expression expression;

  /// Last source offset that should be considered prior to entry to the switch
  /// member. The start offset of the pattern is probably the best choice.
  final int beginAlternativeOffset;

  /// Last source offset that should be considered part of the switch member's
  /// pattern, but not its body. The offset of the `=>` token is probably the
  /// best choice.
  final int endAlternativeOffset;

  new({
    required this.head,
    required this.expression,
    this.beginAlternativeOffset = 0,
    this.endAlternativeOffset = 0,
  });
}

/// Information supplied by the client to [TypeAnalyzer.analyzeSwitchStatement]
/// about an individual `case` or `default` clause.
///
/// The client is free to `implement` or `extend` this class.
class SwitchStatementMemberInfo<
  Node extends Object,
  Statement extends Node,
  Expression extends Node,
  Variable extends Object
> {
  /// The list of case heads for this case.
  ///
  /// The reason this is a list rather than a single head is because the front
  /// end merges together cases that share a body at parse time.
  final List<CaseHeadOrDefaultInfo<Node, Expression, Variable>> heads;

  /// Is `true` if the group of `case` and `default` clauses has a label.
  final bool hasLabels;

  /// The statements following this `case` or `default` clause.  If this list is
  /// empty, and this is not the last `case` or `default` clause, this clause
  /// will be considered to share a body with the `case` or `default` clause
  /// that follows.
  final List<Statement> body;

  /// The merged set of pattern variables from [heads]. If there is more than
  /// one element in [heads], these variables are joins of individual pattern
  /// variable declarations. Some of these variables might be already not
  /// consistent, because they are present not in every head. We don't know
  /// their types until we do type analysis. So, some of these variables
  /// might become not consistent.
  final Map<String, Variable> variables;

  /// Last source offset that should be considered to be part of this case
  /// branch (including its body). The offset of the next `case` keyword,
  /// `default` keyword, or label is probably the best choice (or the `}` token,
  /// if there are no more branches).
  final int endOffset;

  new({
    required this.heads,
    required this.body,
    required this.variables,
    required this.hasLabels,
    this.endOffset = 0,
  });
}

/// Type analysis logic to be shared between the analyzer and front end.  The
/// intention is that the client's main type inference visitor class can include
/// this mix-in and call shared analysis logic as needed.
///
/// Concrete methods in this mixin, typically named `analyzeX` for some `X`,
/// are intended to be called by the client in order to analyze an AST node (or
/// equivalent) of type `X`; a client's `visit` method shouldn't have to do much
/// than call the corresponding `analyze` method, passing in AST node's children
/// and other properties, possibly take some client-specific actions with the
/// returned value (such as storing intermediate inference results), and then
/// return the returned value up the call stack.
///
/// Abstract methods in this mixin are intended to be implemented by the client;
/// these are called by the `analyzeX` methods to report analysis results, to
/// query the client-specific information (e.g. to obtain the client's
/// representation of core types), and to trigger recursive analysis of child
/// AST nodes.
///
/// Note that calling an `analyzeX` method is guaranteed to call `dispatch` on
/// all its subexpressions.  However, we don't specify the precise order in
/// which this will happen, nor do we always specify which callbacks will be
/// invoked during analysis, because these details are considered part of the
/// implementation of type analysis, not its API.  Instead, we specify the
/// effect that each method has on a conceptual "stack" of entities.
///
/// In documentation, the entities in the stack are listed in low-to-high order.
/// So, for example, if the documentation says the stack contains "(K, L)", then
/// an entity of kind L is on the top of the stack, with an entity of kind K
/// under it.  This low-to-high order is used when describing pushes and pops
/// too, so, for example a method documented with "pushes (K, L)" pushes K
/// first, then L, whereas a method documented with "pops (K, L)" pops L first,
/// then K.
///
/// In the paragraph above, "K" and "L" are just variables for illustrating the
/// conventions.  The actual kinds used by the analyzer are concepts from the
/// language itself such as "Statement", "Expression", "Pattern", etc.  See the
/// `Kind` enum in `test/mini_ir.dart` for a discussion of all possible kinds of
/// stack entries.
///
/// If multiple stack entries share a kind, we will sometimes add a name to
/// clarify which stack entry is which, e.g. analyzeIfStatement pushes
/// "(Expression condition, Statement ifTrue, Statement ifFalse)".
///
/// We'll also use the convention that "n * K" represents n consecutive entities
/// in the stack, each with kind K.
///
/// The kind associated with all pushes and pops is statically known (and
/// documented, and unit tested), and entities never change from one kind to
/// another.  This fact gives the client considerable freedom in how to actually
/// represent the stack in practice; for example, they might choose to ignore
/// some kinds entirely, or represent certain kinds with a block of multiple
/// stack entries instead of just one.  Or they might choose to multiple stacks,
/// one for each kind.  It's also possible that some clients won't need to keep
/// a stack at all.
///
/// Reasons a client might want to actually have a stack include:
/// - Constructing a lowered intermediate representation of the code as a side
///   effect of analysis,
/// - Building up a symbolic representation of the program's runtime behavior,
/// - Or keeping track of AST nodes that need to be replaced (e.g. replacing an
///   `integer literal` node with a `double literal` node when int->double
///   conversion happens).
///
/// The unit tests in the `_fe_analyzer_shared` package associate a simple
/// intermediate representation with each stack entry, and also record the kind
/// of each entry in order to verify that when an entity is popped, it has the
/// expected kind.
mixin TypeAnalyzer<
  Node extends Object,
  Statement extends Node,
  Expression extends Node,
  Variable extends Object,
  Pattern extends Node,
  Error,
  TypeDeclarationType extends Object,
  TypeDeclaration extends Object
>
    implements TypeAnalysisNullShortingInterface<Expression, Variable> {
  /// Cached context types and their respective dot shorthand nodes.
  ///
  /// The [SharedTypeSchemaView] is used to resolve dot shorthand heads. We
  /// save the corresponding dot shorthand [Node] to make sure we aren't caching
  /// two context types for the same node.
  final _dotShorthands = <(Node, SharedTypeSchemaView)>[];

  /// Inference context information for the current function body, if the
  /// current node is inside a function body.
  SharedBodyInferenceContext? get bodyContext;

  TypeAnalyzerErrors<Node, Statement, Expression, Variable, Pattern, Error>
  get errors;

  @override
  FlowAnalysis<Node, Statement, Expression, Variable> get flow;

  /// Queries whether the [_dotShorthands] stack is empty, meaning that we have
  /// no cached context types.
  bool get isDotShorthandContextEmpty => _dotShorthands.isEmpty;

  @override
  TypeAnalyzerOperations<Variable, TypeDeclarationType, TypeDeclaration, Node>
  get operations;

  /// Options affecting the behavior of [TypeAnalyzer].
  TypeAnalyzerOptions get typeAnalyzerOptions;

  /// Analyzes a non-wildcard variable pattern appearing in an assignment
  /// context.  [node] is the pattern itself, and [variable] is the variable
  /// being referenced.
  ///
  /// Returns an [AssignedVariablePatternResult] with information about reported
  /// errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// For wildcard patterns in an assignment context,
  /// [analyzeDeclaredVariablePattern] should be used instead.
  ///
  /// [mayBeUndeclared] is passed to [FlowAnalysis.assignedVariablePattern].
  ///
  /// Stack effect: none.
  AssignedVariablePatternResult<Error> analyzeAssignedVariablePattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node,
    Variable variable, {
    bool mayBeUndeclared = false,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    Error? duplicateAssignmentPatternVariableError;
    Map<Variable, Pattern>? assignedVariables = context.assignedVariables;
    if (assignedVariables != null) {
      Pattern? original = assignedVariables[variable];
      if (original == null) {
        assignedVariables[variable] = node;
      } else {
        duplicateAssignmentPatternVariableError = errors
            .duplicateAssignmentPatternVariable(
              variable: variable,
              original: original,
              duplicate: node,
            );
      }
    }

    SharedTypeView variableDeclaredType = operations.variableType(variable);
    Node? irrefutableContext = context.irrefutableContext;
    Error? patternTypeMismatchInIrrefutableContextError;
    if (irrefutableContext == null) {
      // Assigned variables only appear in pattern assignments, which are
      // irrefutable contexts. But if a refutable pattern (such as a logical-or
      // pattern) appears in a pattern assignment, an error is reported and the
      // context is made refutable (see [MatchContext.makeRefutable]), to avoid
      // cascading errors.
      errors.assertInErrorRecovery();
    } else if (matchedValueType is! SharedDynamicType &&
        matchedValueType is! SharedInvalidType &&
        !operations.isSubtypeOf(matchedValueType, variableDeclaredType)) {
      patternTypeMismatchInIrrefutableContextError = errors
          .patternTypeMismatchInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
            matchedType: matchedValueType,
            requiredType: variableDeclaredType,
          );
    }
    int startOffset = patternStartOffset(node);
    flow.promoteForPattern(
      matchedType: matchedValueType,
      knownType: variableDeclaredType,
      offset: startOffset,
    );
    flow.assignedVariablePattern(
      node,
      variable,
      matchedValueType,
      offset: startOffset,
      mayBeUndeclared: mayBeUndeclared,
    );
    return new AssignedVariablePatternResult(
      duplicateAssignmentPatternVariableError:
          duplicateAssignmentPatternVariableError,
      patternTypeMismatchInIrrefutableContextError:
          patternTypeMismatchInIrrefutableContextError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a variable pattern appearing in an assignment
  /// context.  [variable] is the variable being referenced.
  SharedTypeSchemaView analyzeAssignedVariablePatternSchema(
    Variable variable,
  ) => operations.typeToSchema(
    flow.promotedType(variable) ?? operations.variableType(variable),
  );

  /// Analyzes an expression of the form `await operand`.
  ///
  /// Returns an [AwaitExpressionResult] containing the static type of the await
  /// expression and its operand.
  ///
  /// Stack effect: pushes the operand expression.
  AwaitExpressionResult analyzeAwaitExpression(
    Expression node,
    Expression operand,
    SharedTypeSchemaView schema,
  ) {
    // Stack: ()

    // (Note: comments pulled from
    // https://github.com/dart-lang/language/blob/main/resources/type-system/inference.md)

    // Expression inference of an await expression await e_1, in context K,
    // produces an elaborated expression m with static type T, where m and T are
    // determined as follows:
    SharedTypeSchemaView k = schema;

    // Define K_1 as follows:
    // - If K is FutureOr<S> or FutureOr<S>? for some type schema S, then let
    //   K_1 be K.
    // - Otherwise, if K is dynamic, then let K_1 be FutureOr<_>.
    // - Otherwise, let K_1 be FutureOr<K>.
    assert(
      schema is! SharedDynamicTypeSchemaView,
      'Caller should convert dynamic context to _',
    );
    SharedTypeSchemaView k1 = operations.matchTypeSchemaFutureOr(k) != null
        ? k
        : operations.futureOrTypeSchema(k);

    // Let m_1 be the result of performing expression inference on e_1, in
    // context K_1.
    ExpressionTypeAnalysisResult m1 = analyzeExpression(
      operand,
      k1,
      isVoidAllowed: false,
    );
    // Stack: (operand)

    flow.suspension(node, offset: expressionEndOffset(node));

    // Let T_1 be the static type of m_1.
    SharedTypeView t1 = m1.type;

    // If T_1 is incompatible with await (as defined in the extension types
    // specification), then there is a compile-time error.
    // (Currently this error is detected by the analyzer and front_end clients,
    // not by shared code. TODO(paulberry): share this logic.)

    // Let T_2 be flatten(T_1).
    SharedTypeView t2 = operations.flatten(t1);

    // Let m_2 be @AWAIT_WITH_TYPE_CHECK(m_1), with static type Future<T_2>.

    // Let T be T_2, and let m be `await m_2`.
    return new AwaitExpressionResult(type: t2, operandType: t1);
  }

  /// Analyzes a cast pattern.  [innerPattern] is the sub-pattern] and
  /// [requiredType] is the type to cast to.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// Stack effect: pushes (Pattern innerPattern).
  PatternResult analyzeCastPattern({
    required MatchContext<Node, Expression, Pattern, Variable> context,
    required Pattern pattern,
    required Pattern innerPattern,
    required SharedTypeView requiredType,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    int startOffset = patternStartOffset(innerPattern);
    flow.promoteForPattern(
      matchedType: matchedValueType,
      knownType: requiredType,
      matchFailsIfWrongType: false,
      offset: startOffset,
    );
    if (operations.isSubtypeOf(matchedValueType, requiredType) &&
        requiredType is! SharedInvalidType) {
      errors.matchedTypeIsSubtypeOfRequired(
        pattern: pattern,
        matchedType: matchedValueType,
        requiredType: requiredType,
      );
    }
    // Note: although technically the inner pattern match of a cast-pattern
    // operates on the same value as the cast pattern does, we analyze it as
    // though it's a different value; this ensures that (a) the matched value
    // type when matching the inner pattern is precisely the cast type, and (b)
    // promotions triggered by the inner pattern have no effect outside the
    // cast.
    flow.pushSubpattern(requiredType, offset: startOffset);
    dispatchPattern(context.withUnnecessaryWildcardKind(null), innerPattern);
    // Stack: (Pattern)
    flow.popSubpattern();
    return new PatternResult(matchedValueType: matchedValueType);
  }

  /// Computes the type schema for a cast pattern.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeCastPatternSchema() => operations.unknownType;

  /// Analyzes a constant pattern.  [node] is the pattern itself, and
  /// [expression] is the constant expression. `null` may be passed for [node]
  /// in the event that the pattern being analyzed is part of an old-style
  /// switch statement (and hence there is no pattern AST node).
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// Returns a [ConstantPatternResult] with the static type of [expression]
  /// and information about reported errors.
  ///
  /// Stack effect: pushes (Expression).
  ConstantPatternResult<Error> analyzeConstantPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern? node,
    Expression expression,
  ) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    // Stack: ()
    Node? irrefutableContext = context.irrefutableContext;
    Error? refutablePatternInIrrefutableContextError;
    if (irrefutableContext != null) {
      refutablePatternInIrrefutableContextError = errors
          .refutablePatternInIrrefutableContext(
            pattern: node ?? expression,
            context: irrefutableContext,
          );
    }
    ExpressionTypeAnalysisResult expressionAnalysisResult = analyzeExpression(
      expression,
      operations.typeToSchema(matchedValueType),
      isVoidAllowed: true,
    );
    SharedTypeView expressionType = expressionAnalysisResult.type;
    flow.constantPattern_end(
      expressionAnalysisResult.flowAnalysisInfo,
      expressionType,
      patternsEnabled: typeAnalyzerOptions.patternsEnabled,
      matchedValueType: matchedValueType,
      offset: node != null
          ? patternEndOffset(node)
          : expressionEndOffset(expression),
    );
    // Stack: (Expression)
    Error? caseExpressionTypeMismatchError;
    if (!typeAnalyzerOptions.patternsEnabled) {
      Expression? switchScrutinee = context.switchScrutinee;
      if (switchScrutinee != null) {
        bool matches = operations.isSubtypeOf(expressionType, matchedValueType);
        if (!matches) {
          caseExpressionTypeMismatchError = errors.caseExpressionTypeMismatch(
            caseExpression: expression,
            scrutinee: switchScrutinee,
            caseExpressionType: expressionType,
            scrutineeType: matchedValueType,
          );
        }
      }
    }
    return new ConstantPatternResult(
      expressionType: expressionType,
      refutablePatternInIrrefutableContextError:
          refutablePatternInIrrefutableContextError,
      caseExpressionTypeMismatchError: caseExpressionTypeMismatchError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a constant pattern.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeConstantPatternSchema() {
    // Constant patterns are only allowed in refutable contexts, and refutable
    // contexts don't propagate a type schema into the scrutinee.  So this
    // code path is only reachable if the user's code contains errors.
    errors.assertInErrorRecovery();
    return operations.unknownType;
  }

  /// Analyzes a variable pattern in a non-assignment context.  [node] is the
  /// pattern itself, [variable] is the variable, [declaredType] is the
  /// explicitly declared type (if present).  [variableName] is the name of the
  /// variable; this is used to match up corresponding variables in the
  /// different branches of logical-or patterns, as well as different switch
  /// cases that share a body.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// Returns a [DeclaredVariablePatternResult] with the static type of the
  /// variable (possibly inferred) and information about reported errors.
  ///
  /// Stack effect: none.
  DeclaredVariablePatternResult<Error> analyzeDeclaredVariablePattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node,
    Variable variable,
    String variableName,
    SharedTypeView? declaredType,
  ) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    SharedTypeView staticType =
        declaredType ?? variableTypeFromInitializerType(matchedValueType);
    Node? irrefutableContext = context.irrefutableContext;
    Error? patternTypeMismatchInIrrefutableContextError;
    if (irrefutableContext != null &&
        matchedValueType is! SharedDynamicType &&
        matchedValueType is! SharedInvalidType &&
        !operations.isSubtypeOf(matchedValueType, staticType)) {
      patternTypeMismatchInIrrefutableContextError = errors
          .patternTypeMismatchInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
            matchedType: matchedValueType,
            requiredType: staticType,
          );
    }
    // The flow analysis calls below use the end offset of the pattern, since
    // they happen after the declared type (which may contain expressions, in
    // annotations) is visited.
    int offset = patternEndOffset(node);
    flow.promoteForPattern(
      matchedType: matchedValueType,
      knownType: staticType,
      offset: offset,
    );
    // The promotion may have made the matched type even more specific than
    // either `matchedType` or `staticType`, so fetch it again and use that
    // in the call to `declaredVariablePattern` below.
    SharedTypeView promotedValueType = flow.getMatchedValueType();
    bool isImplicitlyTyped = declaredType == null;
    // TODO(paulberry): are we handling _isFinal correctly?
    PromotionKey promotionKey =
        context.patternVariablePromotionKeys[variableName] = flow
            .declaredVariablePattern(
              matchedType: promotedValueType,
              staticType: staticType,
              isFinal: context.isFinal || operations.isVariableFinal(variable),
              isLate: false,
              isImplicitlyTyped: isImplicitlyTyped,
              offset: offset,
            );
    setVariableType(variable, staticType);
    (context.componentVariables[variableName] ??= []).add(variable);
    flow.assignMatchedPatternVariable(variable, promotionKey, offset: offset);
    return new DeclaredVariablePatternResult(
      staticType: staticType,
      patternTypeMismatchInIrrefutableContextError:
          patternTypeMismatchInIrrefutableContextError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a variable pattern in a non-assignment
  /// context (or a wildcard pattern).  [declaredType] is the explicitly
  /// declared type (if present).
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeDeclaredVariablePatternSchema(
    SharedTypeView? declaredType,
  ) {
    return declaredType == null
        ? operations.unknownType
        : operations.typeToSchema(declaredType);
  }

  /// Analyzes a dot shorthand.
  /// Saves the [context] for when we resolve the dot shorthand head.
  SharedTypeView analyzeDotShorthand(
    Expression node,
    SharedTypeSchemaView context,
  ) {
    pushDotShorthandContext(node, context);
    ExpressionTypeAnalysisResult analysisResult = dispatchExpression(
      node,
      context,
      isVoidAllowed: true,
    );
    popDotShorthandContext();
    return analysisResult.type;
  }

  /// Analyzes an expression.  [node] is the expression to analyze, and
  /// [schema] is the type schema which should be used for type inference.
  ///
  /// If [continueNullShorting] is `false` (the default), then any null shorting
  /// that starts inside [node] will be terminated, and the returned type will
  /// be nullable, to reflect the fact that null-aware expressions might
  /// evaluate to `null`.
  ///
  /// If [continueNullShorting] is `true`, then null shorting that starts inside
  /// [node] will be allowed to continue into the containing expression.
  ///
  /// If [isVoidAllowed] is `false` (the default), and the static type of the
  /// expression is void, an error will be reported.
  ///
  /// If [needsCoercion] is `true`, the expression is coerced on assignment.
  /// This is used by the CFE which performs expression coercion in the process
  /// of type inference of the nodes where an assignment is executed.
  ///
  /// Stack effect: pushes (Expression).
  ExpressionTypeAnalysisResult analyzeExpression(
    Expression node,
    SharedTypeSchemaView schema, {
    bool continueNullShorting = false,
    bool isVoidAllowed = false,
    bool needsCoercion = false,
  }) {
    int? nullShortingTargetDepth;
    if (!continueNullShorting) nullShortingTargetDepth = nullShortingDepth;
    // Stack: ()
    if (schema is SharedDynamicTypeSchemaView) {
      schema = operations.unknownType;
    }
    ExpressionTypeAnalysisResult result = dispatchExpression(
      node,
      schema,
      isVoidAllowed: isVoidAllowed,
      needsCoercion: needsCoercion,
    );
    // Stack: (Expression)
    if (operations.isBottomType(result.type)) {
      flow.handleExit(offset: expressionEndOffset(node));
    }
    if (nullShortingTargetDepth != null &&
        nullShortingDepth > nullShortingTargetDepth) {
      result = finishNullShorting(
        nullShortingTargetDepth,
        result,
        wholeExpression: node,
      );
    }
    return result;
  }

  /// Analyzes a collection element of the form
  /// `if (expression case pattern) ifTrue` or
  /// `if (expression case pattern) ifTrue else ifFalse`.
  ///
  /// [node] should be the AST node for the entire element, [expression] for
  /// the expression, [pattern] for the pattern to match, [ifTrue] for the
  /// "then" branch, and [ifFalse] for the "else" branch (if present).
  ///
  /// [variables] should be a map from variable name to the variable the client
  /// wishes to use to represent that variable.  This is used to join together
  /// variables that appear in different branches of logical-or patterns.
  ///
  /// Returns a [IfCaseStatementResult] with the static type of [expression] and
  /// information about reported errors.
  ///
  /// [afterExpressionOffset] is the last source offset that should be
  /// considered to be prior to entry to the pattern. The offset of any
  /// character in the `case` keyword should work, since no expressions can
  /// appear in this range, but the first character of the keyword is probably
  /// the best choice.
  ///
  /// [thenBeginOffset] is the last source offset that should be considered to
  /// be part of the pattern part of the if-case element. The offset of the `)`
  /// is probably the best choice.
  ///
  /// [elseBeginOffset] is the last source offset that should be considered to
  /// be part of the "then" part of the if-case element. The offset any
  /// character in the `else` keyword should work, since no expressions can
  /// appear in this range, but the first character of the keyword is probably
  /// the best choice. Caller may only pass `null` if [ifFalse] is also `null`.
  ///
  /// [endOffset] is the last source offset that should be considered to be part
  /// of the "else" part of the if-case element (or the "then" part, if no
  /// "else" part is present). The end offset of the if-case element is probably
  /// the best choice.
  ///
  /// Stack effect: pushes (Expression scrutinee, Pattern, Expression guard,
  /// CollectionElement ifTrue, CollectionElement ifFalse).  If there is no
  /// `else` clause, the representation for `ifFalse` will be pushed by
  /// [handleNoCollectionElement].  If there is no guard, the representation
  /// for `guard` will be pushed by [handleNoGuard].
  IfCaseStatementResult<Error> analyzeIfCaseElement({
    required Node node,
    required Expression expression,
    required Pattern pattern,
    required Map<String, Variable> variables,
    required Expression? guard,
    required Node ifTrue,
    required Node? ifFalse,
    required Object? context,
    int afterExpressionOffset = 0,
    int thenBeginOffset = 0,
    int? elseBeginOffset = 0,
    int endOffset = 0,
  }) {
    // Stack: ()
    flow.ifCaseStatement_begin(offset: expressionStartOffset(expression));
    ExpressionTypeAnalysisResult expressionAnalysisResult = analyzeExpression(
      expression,
      operations.unknownType,
      isVoidAllowed: true,
    );
    SharedTypeView expressionType = expressionAnalysisResult.type;
    flow.ifCaseStatement_afterExpression(
      expressionAnalysisResult.flowAnalysisInfo,
      expressionType,
      offset: afterExpressionOffset,
    );
    // Stack: (Expression)
    Map<String, List<Variable>> componentVariables = {};
    Map<String, PromotionKey> patternVariablePromotionKeys = {};
    // TODO(paulberry): rework handling of isFinal
    dispatchPattern(
      new MatchContext<Node, Expression, Pattern, Variable>(
        isFinal: false,
        componentVariables: componentVariables,
        patternVariablePromotionKeys: patternVariablePromotionKeys,
      ),
      pattern,
    );
    // Stack: (Expression, Pattern)
    _finishJoinedPatternVariables(
      variables,
      componentVariables,
      patternVariablePromotionKeys,
      location: JoinedPatternVariableLocation.singlePattern,
      offset: patternEndOffset(pattern),
    );
    handle_ifCaseElement_afterPattern(node);
    Error? nonBooleanGuardError;
    SharedTypeView? guardType;
    ExpressionInfo? guardInfo;
    if (guard != null) {
      ExpressionTypeAnalysisResult guardAnalysisResult = analyzeExpression(
        guard,
        operations.typeToSchema(operations.boolType),
        isVoidAllowed: true,
      );
      guardType = guardAnalysisResult.type;
      nonBooleanGuardError = _checkGuardType(guard, guardType);
      guardInfo = guardAnalysisResult.flowAnalysisInfo;
    } else {
      handleNoGuard(node, 0);
      guardInfo = flow.booleanLiteral(true);
    }
    // Stack: (Expression, Pattern, Guard)
    flow.ifCaseStatement_thenBegin(guardInfo, offset: thenBeginOffset);
    _analyzeIfElementCommon(
      node,
      ifTrue,
      ifFalse,
      context,
      elseBeginOffset: elseBeginOffset,
      endOffset: endOffset,
    );
    return new IfCaseStatementResult(
      matchedExpressionType: expressionType,
      nonBooleanGuardError: nonBooleanGuardError,
      guardType: guardType,
    );
  }

  /// Analyzes a statement of the form `if (expression case pattern) ifTrue` or
  /// `if (expression case pattern) ifTrue else ifFalse`.
  ///
  /// [node] should be the AST node for the entire statement, [expression] for
  /// the expression, [pattern] for the pattern to match, [ifTrue] for the
  /// "then" branch, and [ifFalse] for the "else" branch (if present).
  ///
  /// Returns a [IfCaseStatementResult] with the static type of [expression] and
  /// information about reported errors.
  ///
  /// [afterExpressionOffset] is the last source offset that should be
  /// considered to be prior to entry to the pattern. The offset of any
  /// character in the `case` keyword should work, since no expressions can
  /// appear in this range, but the first character of the keyword is probably
  /// the best choice.
  ///
  /// [thenBeginOffset] is the last source offset that should be considered to
  /// be part of the pattern part of the if-case statement. The offset of the
  /// `)` is probably the best choice.
  ///
  /// [elseBeginOffset] is the last source offset that should be considered to
  /// be part of the "then" part of the if-case statement. The offset any
  /// character in the `else` keyword should work, since no expressions can
  /// appear in this range, but the first character of the keyword is probably
  /// the best choice. Caller may only pass `null` if [ifFalse] is also `null`.
  ///
  /// Stack effect: pushes (Expression scrutinee, Pattern, Expression guard,
  /// Statement ifTrue, Statement ifFalse).  If there is no `else` clause, the
  /// representation for `ifFalse` will be pushed by [handleNoStatement].  If
  /// there is no guard, the representation for `guard` will be pushed by
  /// [handleNoGuard].
  IfCaseStatementResult<Error> analyzeIfCaseStatement(
    Statement node,
    Expression expression,
    Pattern pattern,
    Expression? guard,
    Statement ifTrue,
    Statement? ifFalse,
    Map<String, Variable> variables, {
    int afterExpressionOffset = 0,
    int thenBeginOffset = 0,
    int? elseBeginOffset = 0,
  }) {
    // Stack: ()
    flow.ifCaseStatement_begin(offset: expressionStartOffset(expression));
    ExpressionTypeAnalysisResult expressionAnalysisResult = analyzeExpression(
      expression,
      operations.unknownType,
      isVoidAllowed: true,
    );
    SharedTypeView expressionType = expressionAnalysisResult.type;
    flow.ifCaseStatement_afterExpression(
      expressionAnalysisResult.flowAnalysisInfo,
      expressionType,
      offset: afterExpressionOffset,
    );
    // Stack: (Expression)
    Map<String, List<Variable>> componentVariables = {};
    Map<String, PromotionKey> patternVariablePromotionKeys = {};
    // TODO(paulberry): rework handling of isFinal
    dispatchPattern(
      new MatchContext<Node, Expression, Pattern, Variable>(
        isFinal: false,
        componentVariables: componentVariables,
        patternVariablePromotionKeys: patternVariablePromotionKeys,
      ),
      pattern,
    );

    _finishJoinedPatternVariables(
      variables,
      componentVariables,
      patternVariablePromotionKeys,
      location: JoinedPatternVariableLocation.singlePattern,
      offset: patternEndOffset(pattern),
    );

    handle_ifCaseStatement_afterPattern(node: node);
    // Stack: (Expression, Pattern)
    Error? nonBooleanGuardError;
    SharedTypeView? guardType;
    ExpressionInfo? guardInfo;
    if (guard != null) {
      ExpressionTypeAnalysisResult guardAnalysisResult = analyzeExpression(
        guard,
        operations.typeToSchema(operations.boolType),
        isVoidAllowed: true,
      );
      guardType = guardAnalysisResult.type;
      nonBooleanGuardError = _checkGuardType(guard, guardType);
      guardInfo = guardAnalysisResult.flowAnalysisInfo;
    } else {
      handleNoGuard(node, 0);
      guardInfo = flow.booleanLiteral(true);
    }
    // Stack: (Expression, Pattern, Guard)
    flow.ifCaseStatement_thenBegin(guardInfo, offset: thenBeginOffset);
    _analyzeIfCommon(node, ifTrue, ifFalse, elseBeginOffset: elseBeginOffset);
    return new IfCaseStatementResult(
      matchedExpressionType: expressionType,
      nonBooleanGuardError: nonBooleanGuardError,
      guardType: guardType,
    );
  }

  /// Analyzes a collection element of the form `if (condition) ifTrue` or
  /// `if (condition) ifTrue else ifFalse`.
  ///
  /// [node] should be the AST node for the entire element, [condition] for
  /// the condition expression, [ifTrue] for the "then" branch, and [ifFalse]
  /// for the "else" branch (if present).
  ///
  /// [thenBeginOffset] is the last source offset that should be considered to
  /// be part of the condition part of the if element. The offset of the `)` is
  /// probably the best choice.
  ///
  /// [elseBeginOffset] is the last source offset that should be considered to
  /// be part of the "then" part of the if element. The offset any character in
  /// the `else` keyword should work, since no expressions can appear in this
  /// range, but the first character of the keyword is probably the best choice.
  /// Caller may only pass `null` if [ifFalse] is also `null`.
  ///
  /// [endOffset] is the last source offset that should be considered to be part
  /// of the "else" part of the if element (or the "then" part, if no "else"
  /// part is present). The end offset of the if element is probably the best
  /// choice.
  ///
  /// Stack effect: pushes (Expression condition, CollectionElement ifTrue,
  /// CollectionElement ifFalse).  Note that if there is no `else` clause, the
  /// representation for `ifFalse` will be pushed by
  /// [handleNoCollectionElement].
  void analyzeIfElement({
    required Node node,
    required Expression condition,
    required Node ifTrue,
    required Node? ifFalse,
    required Object? context,
    int thenBeginOffset = 0,
    int? elseBeginOffset = 0,
    int endOffset = 0,
  }) {
    // Stack: ()
    flow.ifStatement_conditionBegin(offset: expressionStartOffset(condition));
    ExpressionTypeAnalysisResult conditionAnalysisResult = analyzeExpression(
      condition,
      operations.typeToSchema(operations.boolType),
      isVoidAllowed: true,
    );
    handle_ifElement_conditionEnd(node);
    // Stack: (Expression condition)
    flow.ifStatement_thenBegin(
      conditionAnalysisResult.flowAnalysisInfo,
      node,
      offset: thenBeginOffset,
    );
    _analyzeIfElementCommon(
      node,
      ifTrue,
      ifFalse,
      context,
      elseBeginOffset: elseBeginOffset,
      endOffset: endOffset,
    );
  }

  /// Analyzes a statement of the form `if (condition) ifTrue` or
  /// `if (condition) ifTrue else ifFalse`.
  ///
  /// [node] should be the AST node for the entire statement, [condition] for
  /// the condition expression, [ifTrue] for the "then" branch, and [ifFalse]
  /// for the "else" branch (if present).
  ///
  /// [thenBeginOffset] is the last source offset that should be considered to
  /// be part of the condition part of the if statement. The offset of the `)`
  /// is probably the best choice.
  ///
  /// [elseBeginOffset] is the last source offset that should be considered to
  /// be part of the "then" part of the if statement. The offset any character
  /// in the `else` keyword should work, since no expressions can appear in this
  /// range, but the first character of the keyword is probably the best choice.
  /// Caller may only pass `null` if [ifFalse] is also `null`.
  ///
  /// Stack effect: pushes (Expression condition, Statement ifTrue, Statement
  /// ifFalse).  Note that if there is no `else` clause, the representation for
  /// `ifFalse` will be pushed by [handleNoStatement].
  void analyzeIfStatement(
    Statement node,
    Expression condition,
    Statement ifTrue,
    Statement? ifFalse, {
    int thenBeginOffset = 0,
    int? elseBeginOffset = 0,
  }) {
    // Stack: ()
    flow.ifStatement_conditionBegin(offset: expressionStartOffset(condition));
    ExpressionTypeAnalysisResult conditionAnalysisResult = analyzeExpression(
      condition,
      operations.typeToSchema(operations.boolType),
      isVoidAllowed: true,
    );
    handle_ifStatement_conditionEnd(node);
    // Stack: (Expression condition)
    flow.ifStatement_thenBegin(
      conditionAnalysisResult.flowAnalysisInfo,
      node,
      offset: thenBeginOffset,
    );
    _analyzeIfCommon(node, ifTrue, ifFalse, elseBeginOffset: elseBeginOffset);
  }

  /// Analyzes an integer literal, given the type schema [schema].
  ///
  /// Stack effect: none.
  IntTypeAnalysisResult analyzeIntLiteral(SharedTypeSchemaView schema) {
    bool convertToDouble =
        !operations.isTypeSchemaSatisfied(
          type: operations.intType,
          typeSchema: schema,
        ) &&
        operations.isTypeSchemaSatisfied(
          type: operations.doubleType,
          typeSchema: schema,
        );
    SharedTypeView type = convertToDouble
        ? operations.doubleType
        : operations.intType;
    return new IntTypeAnalysisResult(
      type: type,
      convertedToDouble: convertToDouble,
    );
  }

  /// Analyzes a list pattern.  [node] is the pattern itself, [elementType] is
  /// the list element type (if explicitly supplied), and [elements] is the
  /// list of subpatterns.
  ///
  /// Returns a [ListPatternResult] with the required type and information about
  /// reported errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// [promoteForPatternOffset] is the last source offset that should be
  /// considered to be prior to the promotion to `List<...>` taking place. The
  /// offset of the `[` token is probably the best choice.
  ///
  /// Stack effect: pushes (n * Pattern) where n = elements.length.
  ListPatternResult<Error> analyzeListPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node, {
    SharedTypeView? elementType,
    required List<Node> elements,
    int promoteForPatternOffset = 0,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    SharedTypeView valueType;
    if (elementType != null) {
      valueType = elementType;
    } else {
      SharedTypeView? listElementType = operations.matchListType(
        matchedValueType,
      );
      if (listElementType != null) {
        valueType = listElementType;
      } else if (matchedValueType is SharedDynamicType) {
        valueType = operations.dynamicType;
      } else if (matchedValueType is SharedInvalidType) {
        valueType = operations.errorType;
      } else {
        valueType = operations.objectQuestionType;
      }
    }
    SharedTypeView requiredType = operations.listType(valueType);
    flow.promoteForPattern(
      matchedType: matchedValueType,
      knownType: requiredType,
      matchMayFailEvenIfCorrectType:
          !(elements.length == 1 && isRestPatternElement(elements[0])),
      offset: promoteForPatternOffset,
    );
    // Stack: ()
    Node? previousRestPattern;
    Map<int, Error>? duplicateRestPatternErrors;
    for (int i = 0; i < elements.length; i++) {
      Node element = elements[i];
      if (isRestPatternElement(element)) {
        if (previousRestPattern != null) {
          (duplicateRestPatternErrors ??= {})[i] = errors.duplicateRestPattern(
            mapOrListPattern: node,
            original: previousRestPattern,
            duplicate: element,
          );
        }
        previousRestPattern = element;
        Pattern? subPattern = getRestPatternElementPattern(element);
        if (subPattern != null) {
          SharedTypeView subPatternMatchedType = requiredType;
          flow.pushSubpattern(
            subPatternMatchedType,
            offset: patternStartOffset(subPattern),
          );
          dispatchPattern(
            context.withUnnecessaryWildcardKind(null),
            subPattern,
          );
          flow.popSubpattern();
        }
        handleListPatternRestElement(node, element);
      } else {
        flow.pushSubpattern(
          valueType,
          offset: patternStartOffset(element as Pattern),
        );
        dispatchPattern(context.withUnnecessaryWildcardKind(null), element);
        flow.popSubpattern();
      }
    }
    // Stack: (n * Pattern) where n = elements.length
    Node? irrefutableContext = context.irrefutableContext;
    Error? patternTypeMismatchInIrrefutableContextError;
    if (irrefutableContext != null &&
        !operations.isAssignableTo(matchedValueType, requiredType)) {
      patternTypeMismatchInIrrefutableContextError = errors
          .patternTypeMismatchInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
            matchedType: matchedValueType,
            requiredType: requiredType,
          );
    }
    return new ListPatternResult(
      requiredType: requiredType,
      duplicateRestPatternErrors: duplicateRestPatternErrors,
      patternTypeMismatchInIrrefutableContextError:
          patternTypeMismatchInIrrefutableContextError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a list pattern.  [elementType] is the list
  /// element type (if explicitly supplied), and [elements] is the list of
  /// subpatterns.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeListPatternSchema({
    required SharedTypeView? elementType,
    required List<Node> elements,
  }) {
    if (elementType != null) {
      return operations.listTypeSchema(operations.typeToSchema(elementType));
    }

    if (elements.isEmpty) {
      return operations.listTypeSchema(operations.unknownType);
    }

    SharedTypeSchemaView? currentGLB;
    for (Node element in elements) {
      SharedTypeSchemaView? typeToAdd;
      if (isRestPatternElement(element)) {
        Pattern? subPattern = getRestPatternElementPattern(element);
        if (subPattern != null) {
          SharedTypeSchemaView subPatternType = dispatchPatternSchema(
            subPattern,
          );
          typeToAdd = operations.matchIterableTypeSchema(subPatternType);
        }
      } else {
        typeToAdd = dispatchPatternSchema(element);
      }
      if (typeToAdd != null) {
        if (currentGLB == null) {
          currentGLB = typeToAdd;
        } else {
          currentGLB = operations.typeSchemaGlb(currentGLB, typeToAdd);
        }
      }
    }
    currentGLB ??= operations.unknownType;
    return operations.listTypeSchema(currentGLB);
  }

  /// Analyzes a logical-and pattern.  [node] is the pattern itself, and [lhs]
  /// and [rhs] are the left and right sides of the `&&` operator.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// Stack effect: pushes (Pattern left, Pattern right)
  PatternResult analyzeLogicalAndPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node,
    Node lhs,
    Node rhs,
  ) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    // Stack: ()
    dispatchPattern(
      context.withUnnecessaryWildcardKind(
        UnnecessaryWildcardKind.logicalAndPatternOperand,
      ),
      lhs,
    );
    // Stack: (Pattern left)
    dispatchPattern(
      context.withUnnecessaryWildcardKind(
        UnnecessaryWildcardKind.logicalAndPatternOperand,
      ),
      rhs,
    );
    // Stack: (Pattern left, Pattern right)
    return new PatternResult(matchedValueType: matchedValueType);
  }

  /// Computes the type schema for a logical-and pattern.  [lhs] and [rhs] are
  /// the left and right sides of the `&&` operator.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeLogicalAndPatternSchema(Node lhs, Node rhs) {
    return operations.typeSchemaGlb(
      dispatchPatternSchema(lhs),
      dispatchPatternSchema(rhs),
    );
  }

  /// Analyzes a logical-or pattern.  [node] is the pattern itself, and [lhs]
  /// and [rhs] are the left and right sides of the `||` operator.
  ///
  /// Returns a [LogicalOrPatternResult] with information about reported errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// [afterLhsOffset] is the last source offset that should be considered to be
  /// part of the LHS of the logical-or pattern. The offset of either character
  /// in the `&&` or `||` token should work, since no expressions can appear in
  /// this range, but the first character of the token is probably the best
  /// choice.
  ///
  /// Stack effect: pushes (Pattern left, Pattern right)
  LogicalOrPatternResult<Error> analyzeLogicalOrPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node,
    Node lhs,
    Node rhs, {
    int afterLhsOffset = 0,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    Node? irrefutableContext = context.irrefutableContext;
    Error? refutablePatternInIrrefutableContextError;
    if (irrefutableContext != null) {
      refutablePatternInIrrefutableContextError = errors
          .refutablePatternInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
          );
      // Avoid cascading errors
      context = context.makeRefutable();
    }
    // Stack: ()
    flow.logicalOrPattern_begin();
    Map<String, PromotionKey> leftPromotionKeys = {};
    dispatchPattern(
      context
          .withPromotionKeys(leftPromotionKeys)
          .withUnnecessaryWildcardKind(null),
      lhs,
    );
    // Stack: (Pattern left)
    // We'll use the promotion keys allocated during processing of the LHS as
    // the merged keys.
    for (MapEntry<String, PromotionKey> entry in leftPromotionKeys.entries) {
      String variableName = entry.key;
      PromotionKey promotionKey = entry.value;
      assert(!context.patternVariablePromotionKeys.containsKey(variableName));
      context.patternVariablePromotionKeys[variableName] = promotionKey;
    }
    flow.logicalOrPattern_afterLhs(offset: afterLhsOffset);
    handle_logicalOrPattern_afterLhs(node);
    Map<String, PromotionKey> rightPromotionKeys = {};
    dispatchPattern(
      context
          .withPromotionKeys(rightPromotionKeys)
          .withUnnecessaryWildcardKind(null),
      rhs,
    );
    // Stack: (Pattern left, Pattern right)
    int endOffset = patternEndOffset(node);
    for (MapEntry<String, PromotionKey> entry in rightPromotionKeys.entries) {
      String variableName = entry.key;
      PromotionKey rightPromotionKey = entry.value;
      PromotionKey? mergedPromotionKey = leftPromotionKeys[variableName];
      if (mergedPromotionKey == null) {
        // No matching variable on the LHS.  This is an error condition (which
        // has already been reported by VariableBinder).  For error recovery,
        // we still need to add the variable to
        // context.patternVariablePromotionKeys so that later analysis still
        // accounts for the presence of this variable.  So we just use the
        // promotion key from the RHS as the merged key.
        mergedPromotionKey = rightPromotionKey;
        assert(!context.patternVariablePromotionKeys.containsKey(variableName));
        context.patternVariablePromotionKeys[variableName] = mergedPromotionKey;
      } else {
        // Copy the promotion data over to the merged key.
        flow.copyPromotionData(
          sourceKey: rightPromotionKey,
          destinationKey: mergedPromotionKey,
          offset: endOffset,
        );
      }
    }
    // Since the promotion data is now all stored in the merged keys in both
    // flow control branches, the normal join process will combine promotions
    // accordingly.
    flow.logicalOrPattern_end(offset: endOffset);
    return new LogicalOrPatternResult(
      refutablePatternInIrrefutableContextError:
          refutablePatternInIrrefutableContextError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a logical-or pattern.  [lhs] and [rhs] are
  /// the left and right sides of the `|` or `&` operator.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeLogicalOrPatternSchema(Node lhs, Node rhs) {
    // Logical-or patterns are only allowed in refutable contexts, and
    // refutable contexts don't propagate a type schema into the scrutinee.
    // So this code path is only reachable if the user's code contains errors.
    errors.assertInErrorRecovery();
    return operations.unknownType;
  }

  /// Analyzes a map pattern.  [node] is the pattern itself, [typeArguments]
  /// contain explicit type arguments (if specified), and [elements] is the
  /// list of subpatterns.
  ///
  /// Returns a [MapPatternResult] with the required type and information about
  /// reported errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// [promoteForPatternOffset] is the last source offset that should be
  /// considered to be prior to the promotion to `Map<...>` taking place. The
  /// offset of the `{` token is probably the best choice.
  ///
  /// Stack effect: pushes (n * MapPatternElement) where n = elements.length.
  MapPatternResult<Error> analyzeMapPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node, {
    required ({SharedTypeView keyType, SharedTypeView valueType})?
    typeArguments,
    required List<Node> elements,
    int promoteForPatternOffset = 0,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    SharedTypeView keyType;
    SharedTypeView valueType;
    SharedTypeSchemaView keySchema;
    if (typeArguments != null) {
      keyType = typeArguments.keyType;
      valueType = typeArguments.valueType;
      keySchema = operations.typeToSchema(keyType);
    } else {
      typeArguments = operations.matchMapType(matchedValueType);
      if (typeArguments != null) {
        keyType = typeArguments.keyType;
        valueType = typeArguments.valueType;
        keySchema = operations.typeToSchema(keyType);
      } else if (matchedValueType is SharedDynamicType) {
        keyType = operations.dynamicType;
        valueType = operations.dynamicType;
        keySchema = operations.unknownType;
      } else if (matchedValueType is SharedInvalidType) {
        keyType = operations.errorType;
        valueType = operations.errorType;
        keySchema = operations.unknownType;
      } else {
        keyType = operations.objectQuestionType;
        valueType = operations.objectQuestionType;
        keySchema = operations.unknownType;
      }
    }
    SharedTypeView requiredType = operations.mapType(
      keyType: keyType,
      valueType: valueType,
    );
    bool matchMayFailEvenIfCorrectType = true;
    if (typeAnalyzerOptions.soundFlowAnalysisEnabled && elements.isEmpty) {
      // With sound null safety, an empty map pattern can only fail to match if
      // the types don't match.
      matchMayFailEvenIfCorrectType = false;
    }
    flow.promoteForPattern(
      matchedType: matchedValueType,
      knownType: requiredType,
      matchMayFailEvenIfCorrectType: matchMayFailEvenIfCorrectType,
      offset: promoteForPatternOffset,
    );
    // Stack: ()

    Map<int, Error>? restPatternErrors;
    for (int i = 0; i < elements.length; i++) {
      Node element = elements[i];
      if (isRestPatternElement(element)) {
        (restPatternErrors ??= {})[i] = errors.restPatternInMap(
          node: node,
          element: element,
        );
      }
    }

    for (int i = 0; i < elements.length; i++) {
      Node element = elements[i];
      MapPatternEntry<Expression, Pattern>? entry = getMapPatternEntry(element);
      if (entry != null) {
        SharedTypeView keyType = analyzeExpression(
          entry.key,
          keySchema,
          isVoidAllowed: true,
        ).type;
        flow.pushSubpattern(valueType, offset: patternStartOffset(entry.value));
        dispatchPattern(context.withUnnecessaryWildcardKind(null), entry.value);
        handleMapPatternEntry(node, element, keyType);
        flow.popSubpattern();
      } else {
        assert(isRestPatternElement(element));
        Pattern? subPattern = getRestPatternElementPattern(element);
        if (subPattern != null) {
          flow.pushSubpattern(
            operations.dynamicType,
            offset: patternStartOffset(subPattern),
          );
          dispatchPattern(
            context.withUnnecessaryWildcardKind(null),
            subPattern,
          );
          flow.popSubpattern();
        }
        handleMapPatternRestElement(node, element);
      }
    }
    // Stack: (n * MapPatternElement) where n = elements.length
    Node? irrefutableContext = context.irrefutableContext;
    Error? patternTypeMismatchInIrrefutableContextError;
    if (irrefutableContext != null &&
        !operations.isAssignableTo(matchedValueType, requiredType)) {
      patternTypeMismatchInIrrefutableContextError = errors
          .patternTypeMismatchInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
            matchedType: matchedValueType,
            requiredType: requiredType,
          );
    }
    Error? emptyMapPatternError;
    if (elements.isEmpty) {
      emptyMapPatternError = errors.emptyMapPattern(pattern: node);
    }
    return new MapPatternResult(
      requiredType: requiredType,
      patternTypeMismatchInIrrefutableContextError:
          patternTypeMismatchInIrrefutableContextError,
      emptyMapPatternError: emptyMapPatternError,
      restPatternErrors: restPatternErrors,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a map pattern.  [typeArguments] contain
  /// explicit type arguments (if specified), and [elements] is the list of
  /// subpatterns.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeMapPatternSchema({
    required ({SharedTypeView keyType, SharedTypeView valueType})?
    typeArguments,
    required List<Node> elements,
  }) {
    if (typeArguments != null) {
      return operations.typeToSchema(
        operations.mapType(
          keyType: typeArguments.keyType,
          valueType: typeArguments.valueType,
        ),
      );
    }

    SharedTypeSchemaView? valueType;
    for (Node element in elements) {
      MapPatternEntry<Expression, Pattern>? entry = getMapPatternEntry(element);
      if (entry != null) {
        SharedTypeSchemaView entryValueType = dispatchPatternSchema(
          entry.value,
        );
        if (valueType == null) {
          valueType = entryValueType;
        } else {
          valueType = operations.typeSchemaGlb(valueType, entryValueType);
        }
      }
    }
    return operations.mapTypeSchema(
      keyTypeSchema: operations.unknownType,
      valueTypeSchema: valueType ?? operations.unknownType,
    );
  }

  /// Analyzes a null-check or null-assert pattern.  [node] is the pattern
  /// itself, [innerPattern] is the sub-pattern, and [isAssert] indicates
  /// whether this is a null-check or a null-assert pattern.
  ///
  /// Returns a [NullCheckOrAssertPatternResult] with information about
  /// reported errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// Stack effect: pushes (Pattern innerPattern).
  NullCheckOrAssertPatternResult<Error> analyzeNullCheckOrAssertPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node,
    Pattern innerPattern, {
    required bool isAssert,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    // Stack: ()
    Error? refutablePatternInIrrefutableContextError;
    Error? matchedTypeIsStrictlyNonNullableError;
    Node? irrefutableContext = context.irrefutableContext;
    bool matchedTypeIsStrictlyNonNullable = flow.nullCheckOrAssertPattern_begin(
      isAssert: isAssert,
      matchedValueType: matchedValueType,
      offset: patternStartOffset(innerPattern),
    );
    if (irrefutableContext != null && !isAssert) {
      refutablePatternInIrrefutableContextError = errors
          .refutablePatternInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
          );
      // Avoid cascading errors
      context = context.makeRefutable();
    } else if (matchedTypeIsStrictlyNonNullable) {
      matchedTypeIsStrictlyNonNullableError = errors
          .matchedTypeIsStrictlyNonNullable(
            pattern: node,
            matchedType: matchedValueType,
          );
    }
    dispatchPattern(context.withUnnecessaryWildcardKind(null), innerPattern);
    // Stack: (Pattern)
    flow.nullCheckOrAssertPattern_end();

    return new NullCheckOrAssertPatternResult(
      refutablePatternInIrrefutableContextError:
          refutablePatternInIrrefutableContextError,
      matchedTypeIsStrictlyNonNullableError:
          matchedTypeIsStrictlyNonNullableError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a null-check or null-assert pattern.
  /// [innerPattern] is the sub-pattern and [isAssert] indicates whether this is
  /// a null-check or a null-assert pattern.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeNullCheckOrAssertPatternSchema(
    Pattern innerPattern, {
    required bool isAssert,
  }) {
    if (isAssert) {
      return operations.makeTypeSchemaNullable(
        dispatchPatternSchema(innerPattern),
      );
    } else {
      // Null-check patterns are only allowed in refutable contexts, and
      // refutable contexts don't propagate a type schema into the scrutinee.
      // So this code path is only reachable if the user's code contains errors.
      errors.assertInErrorRecovery();
      return operations.unknownType;
    }
  }

  /// Analyzes an object pattern.  [node] is the pattern itself, and [fields]
  /// is the list of subpatterns.
  ///
  /// Returns a [ObjectPatternResult] with the required type and information
  /// about reported errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// [promoteForPatternOffset] is the last source offset that should be
  /// considered to be prior to the promotion (to the type returned by
  /// [downwardInferObjectPatternRequiredType]) taking place. The offset of the
  /// `(` token is probably the best choice.
  ///
  /// Stack effect: pushes (n * Pattern) where n = fields.length.
  ObjectPatternResult<Error> analyzeObjectPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node, {
    required List<RecordPatternField<Node, Pattern>> fields,
    int promoteForPatternOffset = 0,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    Map<int, Error>? duplicateRecordPatternFieldErrors =
        _reportDuplicateRecordPatternFields(node, fields);

    SharedTypeView requiredType = downwardInferObjectPatternRequiredType(
      matchedType: matchedValueType,
      pattern: node,
    );
    flow.promoteForPattern(
      matchedType: matchedValueType,
      knownType: requiredType,
      offset: promoteForPatternOffset,
    );

    // If the required type is `dynamic` or `Never`, then every getter is
    // treated as having the same type.
    (Object?, SharedTypeView)? overridePropertyGetType;
    if (requiredType is SharedDynamicType ||
        requiredType is SharedInvalidType ||
        operations.isBottomType(requiredType)) {
      overridePropertyGetType = (null, requiredType);
    }

    Node? irrefutableContext = context.irrefutableContext;
    Error? patternTypeMismatchInIrrefutableContextError;
    if (irrefutableContext != null &&
        !operations.isAssignableTo(matchedValueType, requiredType)) {
      patternTypeMismatchInIrrefutableContextError = errors
          .patternTypeMismatchInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
            matchedType: matchedValueType,
            requiredType: requiredType,
          );
    }

    // Stack: ()
    for (RecordPatternField<Node, Pattern> field in fields) {
      var (Object? propertyMember, SharedTypeView unpromotedPropertyType) =
          overridePropertyGetType ??
          resolveObjectPatternPropertyGet(
            objectPattern: node,
            receiverType: requiredType,
            field: field,
          );
      // Note: an object pattern field must always have a property name, but in
      // error recovery circumstances, one may be absent; when this happens, use
      // the empty string as a the property name to prevent a crash.
      String propertyName = field.name ?? '';
      int startOffset = patternStartOffset(field.pattern);
      SharedTypeView promotedPropertyType =
          flow.pushPropertySubpattern(
            propertyName,
            propertyMember,
            unpromotedPropertyType,
            offset: startOffset,
          ) ??
          unpromotedPropertyType;
      if (operations.isBottomType(promotedPropertyType)) {
        flow.handleExit(offset: startOffset);
      }
      dispatchPattern(context.withUnnecessaryWildcardKind(null), field.pattern);
      flow.popPropertySubpattern();
    }
    // Stack: (n * Pattern) where n = fields.length

    return new ObjectPatternResult(
      requiredType: requiredType,
      duplicateRecordPatternFieldErrors: duplicateRecordPatternFieldErrors,
      patternTypeMismatchInIrrefutableContextError:
          patternTypeMismatchInIrrefutableContextError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for an object pattern.  [type] is the type
  /// specified with the object name, and with the type arguments applied.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeObjectPatternSchema(SharedTypeView type) {
    return operations.typeToSchema(type);
  }

  /// Analyzes a patternAssignment expression of the form `pattern = rhs`.
  ///
  /// [node] should be the AST node for the entire expression, [pattern] for
  /// the pattern, and [rhs] for the right hand side.
  ///
  /// [beforeRhsOffset] is the last source offset that should be considered to
  /// be part of the pattern. The offset of the `=` token is probably the best
  /// choice.
  ///
  /// Stack effect: pushes (Expression, Pattern).
  PatternAssignmentAnalysisResult analyzePatternAssignment(
    Expression node,
    Pattern pattern,
    Expression rhs, {
    int beforeRhsOffset = 0,
  }) {
    // Stack: ()
    SharedTypeSchemaView patternSchema = dispatchPatternSchema(pattern);
    flow.patternAssignment_beforeRhs(offset: beforeRhsOffset);
    ExpressionTypeAnalysisResult rhsAnalysisResult = analyzeExpression(
      rhs,
      patternSchema,
      isVoidAllowed: true,
      // The expression is assigned to the pattern, and so the coercion needs to
      // be performed.
      needsCoercion: true,
    );
    SharedTypeView rhsType = rhsAnalysisResult.type;
    // Stack: (Expression)
    flow.patternAssignment_beforePattern(
      rhsAnalysisResult.flowAnalysisInfo,
      rhsType,
      offset: patternStartOffset(pattern),
    );
    Map<String, List<Variable>> componentVariables = {};
    Map<String, PromotionKey> patternVariablePromotionKeys = {};
    dispatchPattern(
      new MatchContext<Node, Expression, Pattern, Variable>(
        isFinal: false,
        irrefutableContext: node,
        assignedVariables: <Variable, Pattern>{},
        componentVariables: componentVariables,
        patternVariablePromotionKeys: patternVariablePromotionKeys,
      ),
      pattern,
    );
    if (componentVariables.isNotEmpty) {
      // Declared pattern variables should never appear in a pattern assignment
      // so this should never happen.
      errors.assertInErrorRecovery();
    }
    flow.patternAssignment_end(offset: expressionEndOffset(node));
    // Stack: (Expression, Pattern)
    return new PatternAssignmentAnalysisResult(
      patternSchema: patternSchema,
      type: rhsType,
    );
  }

  /// Analyzes a `pattern-for-in` statement or element.
  ///
  /// Statement:
  /// `for (<keyword> <pattern> in <expression>) <statement>`
  ///
  /// Element:
  /// `for (<keyword> <pattern> in <expression>) <body>`
  ///
  /// [beforePatternOffset] is the last source offset that should be considered
  /// to be prior to entry into the pattern. The offset of any character in
  /// `<keyword>` should work, since no expressions can appear in this range,
  /// but the first character of the keyword is probably the best choice.
  /// An offset in the metadata preceding `<keyword>` doesn't work, because the
  /// metadata may contain expressions, which are visited in source order,
  /// before the iterable.
  ///
  /// [beforeExpressionOffset] is the last source offset that should be
  /// considered to be part of the pattern. The offset of the `in` token is
  /// probably the best choice.
  ///
  /// [bodyBeginOffset] is the last source offset that should be considered
  /// prior to entry into the loop body. The offset of the `)` is probably the
  /// best choice.
  ///
  /// [endOffset] is the last source offset that should be considered to be
  /// inside the body of the `for`. The end offset of the body is probably the
  /// best choice.
  ///
  /// Stack effect: pushes (Expression, Pattern).
  ///
  /// Returns a [PatternForInResult] containing information on reported errors.
  ///
  /// Note, however, that the caller is responsible for reporting an error if
  /// the static type of [expression] is potentially nullable. It should do so
  /// in [handle_patternForIn_afterExpression].
  ///
  /// [variables] maps the name of each variable declared by [pattern] to the
  /// variable itself; see [analyzePatternVariableDeclaration].
  PatternForInResult<Error> analyzePatternForIn({
    required Node node,
    required bool hasAwait,
    required Pattern pattern,
    required Expression expression,
    required void Function() dispatchBody,
    required Map<String, Variable> variables,
    int beforePatternOffset = 0,
    int beforeExpressionOffset = 0,
    int bodyBeginOffset = 0,
    int endOffset = 0,
  }) {
    // Stack: ()
    SharedTypeSchemaView patternTypeSchema = dispatchPatternSchema(pattern);
    SharedTypeSchemaView expressionTypeSchema = hasAwait
        ? operations.streamTypeSchema(patternTypeSchema)
        : operations.iterableTypeSchema(patternTypeSchema);
    flow.patternForIn_beforeExpression(offset: beforeExpressionOffset);
    SharedTypeView expressionType = analyzeExpression(
      expression,
      expressionTypeSchema,
      isVoidAllowed: true,
    ).type;
    // Stack: (Expression)

    Error? patternForInExpressionIsNotIterableError;
    SharedTypeView? elementType = hasAwait
        ? operations.matchStreamType(expressionType)
        : operations.matchIterableType(expressionType);
    if (elementType == null) {
      if (expressionType is SharedDynamicType) {
        elementType = operations.dynamicType;
      } else if (expressionType is SharedInvalidType) {
        elementType = operations.errorType;
      } else {
        patternForInExpressionIsNotIterableError = errors
            .patternForInExpressionIsNotIterable(
              node: node,
              expression: expression,
              expressionType: expressionType,
            );
        elementType = operations.errorType;
      }
    }
    handle_patternForIn_afterExpression(
      node,
      expression,
      hasAwait: hasAwait,
      expressionType: expressionType,
      elementType: elementType,
    );
    flow.patternForIn_beforePattern(
      node,
      elementType,
      offset: beforePatternOffset,
    );

    Map<String, List<Variable>> componentVariables = {};
    Map<String, PromotionKey> patternVariablePromotionKeys = {};
    dispatchPattern(
      new MatchContext<Node, Expression, Pattern, Variable>(
        isFinal: false,
        irrefutableContext: node,
        componentVariables: componentVariables,
        patternVariablePromotionKeys: patternVariablePromotionKeys,
      ),
      pattern,
    );
    _finishJoinedPatternVariables(
      variables,
      componentVariables,
      patternVariablePromotionKeys,
      location: JoinedPatternVariableLocation.singlePattern,
      offset: patternEndOffset(pattern),
    );
    // Stack: (Expression, Pattern)

    flow.patternForIn_bodyBegin(node, offset: bodyBeginOffset);
    dispatchBody();
    flow.forEach_end(offset: endOffset);
    flow.patternForIn_end(offset: endOffset);

    return new PatternForInResult(
      elementType: elementType,
      expressionType: expressionType,
      patternForInExpressionIsNotIterableError:
          patternForInExpressionIsNotIterableError,
    );
  }

  /// Analyzes a patternVariableDeclaration node of the form
  /// `var pattern = initializer` or `final pattern = initializer`.
  ///
  /// [node] should be the AST node for the entire declaration, [pattern] for
  /// the pattern, and [initializer] for the initializer.  [isFinal] indicates
  /// whether this is a final declaration.
  ///
  /// Returns a [PatternVariableDeclarationAnalysisResult] holding the static
  /// type of the initializer and the type schema of the [pattern].
  ///
  /// [beforePatternOffset] is the last source offset that should be considered
  /// to be prior to entry into the pattern. The offset of any character in the
  /// `var` or `final` keyword should work, since no expressions can appear in
  /// this range, but the first character of the keyword is probably the best
  /// choice.
  ///
  /// [beforeInitializerOffset] is the last source offset that should be
  /// considered to be part of the pattern. The offset of the `=` token is
  /// probably the best choice.
  ///
  /// [endOffset] is the last source offset that should be considered prior to
  /// the variables in the pattern being considered "assigned". The offset of
  /// the `;` that ends the pattern variable declaration is probably the best
  /// choice.
  ///
  /// Stack effect: pushes (Expression, Pattern).
  ///
  /// [variables] maps the name of each variable declared by [pattern] to the
  /// variable itself; see [_finishJoinedPatternVariables]. In valid code,
  /// every such variable is a component variable (a variable declared by a
  /// variable pattern), so the map's contents don't matter. They only matter
  /// in error recovery, for a client (such as the CFE) that creates a joint
  /// variable for an invalid logical-or pattern.
  PatternVariableDeclarationAnalysisResult analyzePatternVariableDeclaration(
    Node node,
    Pattern pattern,
    Expression initializer, {
    required bool isFinal,
    required Map<String, Variable> variables,
    int beforePatternOffset = 0,
    int beforeInitializerOffset = 0,
    int endOffset = 0,
  }) {
    // Stack: ()
    SharedTypeSchemaView patternSchema = dispatchPatternSchema(pattern);
    flow.patternVariableDeclaration_beforeInitializer(
      offset: beforeInitializerOffset,
    );
    ExpressionTypeAnalysisResult initializerAnalysisResult = analyzeExpression(
      initializer,
      patternSchema,
      isVoidAllowed: true,
      // The initializer expression is assigned to the pattern, and so the
      // coercion needs to be performed.
      needsCoercion: true,
    );
    SharedTypeView initializerType = initializerAnalysisResult.type;
    // Stack: (Expression)
    flow.patternVariableDeclaration_beforePattern(
      initializerAnalysisResult.flowAnalysisInfo,
      initializerType,
      offset: beforePatternOffset,
    );
    Map<String, List<Variable>> componentVariables = {};
    Map<String, PromotionKey> patternVariablePromotionKeys = {};
    dispatchPattern(
      new MatchContext<Node, Expression, Pattern, Variable>(
        isFinal: isFinal,
        irrefutableContext: node,
        componentVariables: componentVariables,
        patternVariablePromotionKeys: patternVariablePromotionKeys,
      ),
      pattern,
    );
    _finishJoinedPatternVariables(
      variables,
      componentVariables,
      patternVariablePromotionKeys,
      location: JoinedPatternVariableLocation.singlePattern,
      offset: patternEndOffset(pattern),
    );
    flow.patternVariableDeclaration_end(offset: endOffset);
    // Stack: (Expression, Pattern)
    return new PatternVariableDeclarationAnalysisResult(
      initializerType: initializerType,
      patternSchema: patternSchema,
    );
  }

  /// Analyzes a record pattern.  [node] is the pattern itself, and [fields]
  /// is the list of subpatterns.
  ///
  /// Returns a [RecordPatternResult] with the required type and information
  /// about reported errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// Stack effect: pushes (n * Pattern) where n = fields.length.
  RecordPatternResult<Error> analyzeRecordPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node, {
    required List<RecordPatternField<Node, Pattern>> fields,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    List<SharedTypeView> demonstratedPositionalTypes = [];
    List<(String, SharedTypeView)> demonstratedNamedTypes = [];

    Map<int, Error>? duplicateRecordPatternFieldErrors =
        _reportDuplicateRecordPatternFields(node, fields);

    void dispatchField(int i, SharedTypeView matchedType) {
      RecordPatternField<Node, Pattern> field = fields[i];
      flow.pushSubpattern(
        matchedType,
        offset: patternStartOffset(field.pattern),
      );
      dispatchPattern(context.withUnnecessaryWildcardKind(null), field.pattern);
      SharedTypeView demonstratedType = flow.getMatchedValueType();
      String? name = field.name;
      if (name == null) {
        demonstratedPositionalTypes.add(demonstratedType);
      } else if (duplicateRecordPatternFieldErrors == null ||
          !duplicateRecordPatternFieldErrors.containsKey(i)) {
        demonstratedNamedTypes.add((name, demonstratedType));
      }
      flow.popSubpattern();
    }

    void dispatchFields(SharedTypeView matchedType) {
      for (int i = 0; i < fields.length; i++) {
        dispatchField(i, matchedType);
      }
    }

    // Build the required type.
    int requiredTypePositionalCount = 0;
    List<(String, SharedTypeView)> requiredTypeNamedTypes = [];
    for (int i = 0; i < fields.length; i++) {
      RecordPatternField<Node, Pattern> field = fields[i];
      String? name = field.name;
      if (name == null) {
        requiredTypePositionalCount++;
      } else if (duplicateRecordPatternFieldErrors == null ||
          !duplicateRecordPatternFieldErrors.containsKey(i)) {
        requiredTypeNamedTypes.add((name, operations.objectQuestionType));
      }
    }
    SharedTypeView requiredType = operations.recordType(
      positional: new List.filled(
        requiredTypePositionalCount,
        operations.objectQuestionType,
      ),
      named: requiredTypeNamedTypes,
    );
    flow.promoteForPattern(
      matchedType: matchedValueType,
      knownType: requiredType,
      offset: patternStartOffset(node),
    );

    // Stack: ()
    if (matchedValueType is SharedRecordTypeView) {
      List<SharedTypeView>? fieldTypes = _matchRecordTypeShape(
        fields,
        matchedValueType,
      );
      if (fieldTypes != null) {
        assert(fieldTypes.length == fields.length);
        for (int i = 0; i < fields.length; i++) {
          dispatchField(i, fieldTypes[i]);
        }
      } else {
        dispatchFields(operations.objectQuestionType);
      }
    } else if (matchedValueType is SharedDynamicType) {
      dispatchFields(operations.dynamicType);
    } else if (matchedValueType is SharedInvalidType) {
      dispatchFields(operations.errorType);
    } else {
      dispatchFields(operations.objectQuestionType);
    }
    // Stack: (n * Pattern) where n = fields.length

    Node? irrefutableContext = context.irrefutableContext;
    Error? patternTypeMismatchInIrrefutableContextError;
    if (irrefutableContext != null &&
        !operations.isAssignableTo(matchedValueType, requiredType)) {
      patternTypeMismatchInIrrefutableContextError = errors
          .patternTypeMismatchInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
            matchedType: matchedValueType,
            requiredType: requiredType,
          );
    }

    SharedTypeView demonstratedType = operations.recordType(
      positional: demonstratedPositionalTypes,
      named: demonstratedNamedTypes,
    );
    flow.promoteForPattern(
      matchedType: matchedValueType,
      knownType: demonstratedType,
      matchFailsIfWrongType: false,
      offset: patternEndOffset(node),
    );
    return new RecordPatternResult(
      requiredType: requiredType,
      duplicateRecordPatternFieldErrors: duplicateRecordPatternFieldErrors,
      patternTypeMismatchInIrrefutableContextError:
          patternTypeMismatchInIrrefutableContextError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a record pattern.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeRecordPatternSchema({
    required List<RecordPatternField<Node, Pattern>> fields,
  }) {
    List<SharedTypeSchemaView> positional = [];
    List<(String, SharedTypeSchemaView)> named = [];
    for (RecordPatternField<Node, Pattern> field in fields) {
      SharedTypeSchemaView fieldType = dispatchPatternSchema(field.pattern);
      String? name = field.name;
      if (name != null) {
        named.add((name, fieldType));
      } else {
        positional.add(fieldType);
      }
    }
    return operations.recordTypeSchema(positional: positional, named: named);
  }

  /// Analyzes a relational pattern.  [node] is the pattern itself, and
  /// [operand] is a constant expression that will be passed to the relational
  /// operator.
  ///
  /// This method will invoke [resolveRelationalPatternOperator] to obtain
  /// information about the operator.
  ///
  /// Returns a [RelationalPatternResult] with the type of the [operand] and
  /// information about reported errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// Stack effect: pushes (Expression).
  RelationalPatternResult<Error> analyzeRelationalPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Pattern node,
    Expression operand,
  ) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    // Stack: ()
    Error? refutablePatternInIrrefutableContextError;
    Node? irrefutableContext = context.irrefutableContext;
    if (irrefutableContext != null) {
      refutablePatternInIrrefutableContextError = errors
          .refutablePatternInIrrefutableContext(
            pattern: node,
            context: irrefutableContext,
          );
    }
    RelationalOperatorResolution? operator = resolveRelationalPatternOperator(
      node,
      matchedValueType,
    );
    SharedTypeView? parameterType = operator?.parameterType;
    bool isEquality = switch (operator?.kind) {
      RelationalOperatorKind.equals => true,
      RelationalOperatorKind.notEquals => true,
      _ => false,
    };
    if (isEquality && parameterType != null) {
      parameterType = operations.makeNullable(parameterType);
    }

    SharedTypeSchemaView operandSchema;
    if (isDotShorthand(operand)) {
      operandSchema = operations.typeToSchema(matchedValueType);
    } else if (parameterType != null) {
      operandSchema = operations.typeToSchema(parameterType);
    } else {
      operandSchema = operations.unknownType;
    }
    ExpressionTypeAnalysisResult operandAnalysisResult = analyzeExpression(
      operand,
      operandSchema,
      isVoidAllowed: true,
      // The constant expressions in relational patterns are considered to be
      // passed into the corresponding operator, and so the coercion needs to be
      // performed.
      needsCoercion: true,
    );
    SharedTypeView operandType = operandAnalysisResult.type;
    if (isEquality) {
      flow.equalityRelationalPattern_end(
        operandAnalysisResult.flowAnalysisInfo,
        operandType,
        notEqual: operator?.kind == RelationalOperatorKind.notEquals,
        matchedValueType: matchedValueType,
        offset: patternEndOffset(node),
      );
    } else {
      flow.nonEqualityRelationalPattern_end();
    }
    // Stack: (Expression)
    Error? argumentTypeNotAssignableError;
    Error? operatorReturnTypeNotAssignableToBoolError;
    if (operator != null) {
      if (parameterType != null &&
          !operations.isAssignableTo(operandType, parameterType)) {
        argumentTypeNotAssignableError = errors
            .relationalPatternOperandTypeNotAssignable(
              pattern: node,
              operandType: operandType,
              parameterType: operator.parameterType,
            );
      }
      if (!operations.isAssignableTo(
        operator.returnType,
        operations.boolType,
      )) {
        operatorReturnTypeNotAssignableToBoolError = errors
            .relationalPatternOperatorReturnTypeNotAssignableToBool(
              pattern: node,
              returnType: operator.returnType,
            );
      }
    }
    return new RelationalPatternResult(
      operandType: operandType,
      refutablePatternInIrrefutableContextError:
          refutablePatternInIrrefutableContextError,
      operatorReturnTypeNotAssignableToBoolError:
          operatorReturnTypeNotAssignableToBoolError,
      argumentTypeNotAssignableError: argumentTypeNotAssignableError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a relational pattern.
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeRelationalPatternSchema() {
    // Relational patterns are only allowed in refutable contexts, and refutable
    // contexts don't propagate a type schema into the scrutinee.  So this
    // code path is only reachable if the user's code contains errors.
    errors.assertInErrorRecovery();
    return operations.unknownType;
  }

  /// Analyzes an expression of the form `switch (expression) { cases }`.
  ///
  /// Returns a [SwitchExpressionResult] with the static type of the switch
  /// expression and information about reported errors.
  ///
  /// [scrutineeEndOffset] is the last source offset that should be considered
  /// to be part of the scrutinee expression. The offset of the `)` is probably
  /// the best choice.
  ///
  /// Stack effect: pushes (Expression, n * ExpressionCase), where n is the
  /// number of cases.
  SwitchExpressionResult<Error> analyzeSwitchExpression(
    Expression node,
    Expression scrutinee,
    int numCases,
    SharedTypeSchemaView schema, {
    int scrutineeEndOffset = 0,
  }) {
    // Stack: ()

    // The static type of a switch expression `E` of the form `switch (e0) { p1
    // => e1, p2 => e2, ... pn => en }` with context type `K` is computed as
    // follows:
    //
    // - The scrutinee (`e0`) is first analyzed with context type `_`.
    ExpressionTypeAnalysisResult scrutineeAnalysisResult = analyzeExpression(
      scrutinee,
      operations.unknownType,
      isVoidAllowed: true,
    );
    SharedTypeView expressionType = scrutineeAnalysisResult.type;
    // Stack: (Expression)
    handleSwitchScrutinee(expressionType);
    flow.switch_scrutineeEnd(
      null,
      scrutineeAnalysisResult.flowAnalysisInfo,
      expressionType,
      offset: scrutineeEndOffset,
    );

    // - If the switch expression has no cases, its static type is `Never`.
    Map<int, Error>? nonBooleanGuardErrors;
    Map<int, SharedTypeView>? guardTypes;
    SharedTypeView staticType;
    if (numCases == 0) {
      staticType = operations.neverType;
    } else {
      // - Otherwise, for each case `pi => ei`, let `Ti` be the type of `ei`
      //   inferred with context type `K`.
      // - Let `T` be the least upper bound of the static types of all the case
      //   expressions.
      // - Let `S` be the greatest closure of `K`.
      SharedTypeView? t;
      // Note that the `topType` named parameter below is a work-around for the
      // discrepancy between the Analyzer and the CFE and should be removed when
      // the discrepancy is resolved. For details, see
      // https://github.com/dart-lang/language/issues/4466.
      SharedTypeView s = operations.greatestClosureOfSchema(
        schema,
        topType: operations.dynamicType,
      );
      bool allCasesSatisfyContext = true;
      for (int i = 0; i < numCases; i++) {
        // Stack: (Expression, i * ExpressionCase)
        SwitchExpressionMemberInfo<Node, Expression, Variable> memberInfo =
            getSwitchExpressionMemberInfo(node, i);
        flow.switch_beginAlternatives();
        flow.switch_beginAlternative(offset: memberInfo.beginAlternativeOffset);
        handleSwitchBeforeAlternative(node, caseIndex: i, subIndex: 0);
        Node? pattern = memberInfo.head.pattern;
        ExpressionInfo? guardInfo;
        Map<String, List<Variable>> componentVariables = {};
        Map<String, PromotionKey> patternVariablePromotionKeys = {};
        dispatchPattern(
          new MatchContext<Node, Expression, Pattern, Variable>(
            isFinal: false,
            switchScrutinee: scrutinee,
            componentVariables: componentVariables,
            patternVariablePromotionKeys: patternVariablePromotionKeys,
          ),
          pattern,
        );
        _finishJoinedPatternVariables(
          memberInfo.head.variables,
          componentVariables,
          patternVariablePromotionKeys,
          location: JoinedPatternVariableLocation.singlePattern,
          offset: memberInfo.head.finishJoinedPatternVariablesOffset,
        );
        // Stack: (Expression, i * ExpressionCase, Pattern)
        Expression? guard = memberInfo.head.guard;
        if (guard != null) {
          ExpressionTypeAnalysisResult guardAnalysisResult = analyzeExpression(
            guard,
            operations.typeToSchema(operations.boolType),
            isVoidAllowed: true,
          );
          SharedTypeView guardType = guardAnalysisResult.type;
          Error? nonBooleanGuardError = _checkGuardType(guard, guardType);
          (guardTypes ??= {})[i] = guardType;
          if (nonBooleanGuardError != null) {
            (nonBooleanGuardErrors ??= {})[i] = nonBooleanGuardError;
          }
          guardInfo = guardAnalysisResult.flowAnalysisInfo;
          // Stack: (Expression, i * ExpressionCase, Pattern, Expression)
        } else {
          handleNoGuard(node, i);
          guardInfo = flow.booleanLiteral(true);
          // Stack: (Expression, i * ExpressionCase, Pattern, Expression)
        }
        handleCaseHead(node, caseIndex: i, subIndex: 0);
        flow.switch_endAlternative(
          guardInfo,
          {},
          offset: memberInfo.endAlternativeOffset,
        );
        flow.switch_endAlternatives(
          null,
          hasLabels: false,
          offset: memberInfo.endAlternativeOffset,
        );
        // Stack: (Expression, i * ExpressionCase, CaseHead)
        SharedTypeView ti = analyzeExpression(
          memberInfo.expression,
          schema,
          isVoidAllowed: true,
        ).type;
        if (allCasesSatisfyContext && !operations.isSubtypeOf(ti, s)) {
          allCasesSatisfyContext = false;
        }
        flow.switch_afterCase(
          offset: expressionEndOffset(memberInfo.expression),
        );
        // Stack: (Expression, i * ExpressionCase, CaseHead, Expression)
        if (t == null) {
          t = ti;
        } else {
          t = operations.lub(t, ti);
        }
        finishExpressionCase(node, i);
        // Stack: (Expression, (i + 1) * ExpressionCase)
      }
      // If `inferenceUpdate3` is not enabled, then the type of `E` is `T`.
      if (!typeAnalyzerOptions.inferenceUpdate3Enabled) {
        staticType = t!;
      } else
      // - If `T <: S`, then the type of `E` is `T`.
      if (operations.isSubtypeOf(t!, s)) {
        staticType = t;
      } else
      // - Otherwise, if `Ti <: S` for all `i`, then the type of `E` is `S`.
      if (allCasesSatisfyContext) {
        staticType = s;
      } else
      // - Otherwise, the type of `E` is `T`.
      {
        staticType = t;
      }
    }
    // Stack: (Expression, numCases * ExpressionCase)
    flow.switch_end(true, offset: expressionEndOffset(node));
    return new SwitchExpressionResult(
      type: staticType,
      nonBooleanGuardErrors: nonBooleanGuardErrors,
      guardTypes: guardTypes,
    );
  }

  /// Analyzes a statement of the form `switch (expression) { cases }`.
  ///
  /// [scrutineeEndOffset] is the last source offset that should be considered
  /// to be part of the scrutinee expression. The offset of the `)` is probably
  /// the best choice.
  ///
  /// Stack effect: pushes (Expression, n * StatementCase), where n is the
  /// number of cases after merging together cases that share a body.
  SwitchStatementTypeAnalysisResult<Error> analyzeSwitchStatement(
    Statement node,
    Expression scrutinee,
    int numCases, {
    int scrutineeEndOffset = 0,
  }) {
    // Stack: ()
    ExpressionTypeAnalysisResult scrutineeAnalysisResult = analyzeExpression(
      scrutinee,
      operations.unknownType,
      isVoidAllowed: true,
    );
    SharedTypeView scrutineeType = scrutineeAnalysisResult.type;
    // Stack: (Expression)
    handleSwitchScrutinee(scrutineeType);
    flow.switch_scrutineeEnd(
      node,
      scrutineeAnalysisResult.flowAnalysisInfo,
      scrutineeType,
      offset: scrutineeEndOffset,
    );
    bool hasDefault = false;
    bool lastCaseTerminates = true;
    Map<int, Error>? switchCaseCompletesNormallyErrors;
    Map<int, Map<int, Error>>? nonBooleanGuardErrors;
    Map<int, Map<int, SharedTypeView>>? guardTypes;
    int lastOffset = scrutineeEndOffset;
    for (int caseIndex = 0; caseIndex < numCases; caseIndex++) {
      // Stack: (Expression, numExecutionPaths * StatementCase)
      flow.switch_beginAlternatives();
      // Stack: (Expression, numExecutionPaths * StatementCase,
      //         numHeads * CaseHead)
      SwitchStatementMemberInfo<Node, Statement, Expression, Variable>
      memberInfo = getSwitchStatementMemberInfo(node, caseIndex);
      List<CaseHeadOrDefaultInfo<Node, Expression, Variable>> heads =
          memberInfo.heads;
      for (int headIndex = 0; headIndex < heads.length; headIndex++) {
        CaseHeadOrDefaultInfo<Node, Expression, Variable> head =
            heads[headIndex];
        flow.switch_beginAlternative(offset: head.beginAlternativeOffset);
        handleSwitchBeforeAlternative(
          node,
          caseIndex: caseIndex,
          subIndex: headIndex,
        );
        ExpressionInfo? guardInfo;
        if (head is CaseHeadInfo<Node, Expression, Variable>) {
          Node pattern = head.pattern;
          Map<String, List<Variable>> componentVariables = {};
          Map<String, PromotionKey> patternVariablePromotionKeys = {};
          dispatchPattern(
            new MatchContext<Node, Expression, Pattern, Variable>(
              isFinal: false,
              switchScrutinee: scrutinee,
              componentVariables: componentVariables,
              patternVariablePromotionKeys: patternVariablePromotionKeys,
            ),
            pattern,
          );
          _finishJoinedPatternVariables(
            head.variables,
            componentVariables,
            patternVariablePromotionKeys,
            location: JoinedPatternVariableLocation.singlePattern,
            offset: head.finishJoinedPatternVariablesOffset,
          );
          // Stack: (Expression, numExecutionPaths * StatementCase,
          //         numHeads * CaseHead, Pattern),
          Expression? guard = head.guard;
          if (guard != null) {
            ExpressionTypeAnalysisResult guardAnalysisResult =
                analyzeExpression(
                  guard,
                  operations.typeToSchema(operations.boolType),
                  isVoidAllowed: true,
                );
            SharedTypeView guardType = guardAnalysisResult.type;
            Error? nonBooleanGuardError = _checkGuardType(guard, guardType);
            ((guardTypes ??= {})[caseIndex] ??= {})[headIndex] = guardType;
            if (nonBooleanGuardError != null) {
              ((nonBooleanGuardErrors ??= {})[caseIndex] ??= {})[headIndex] =
                  nonBooleanGuardError;
            }
            guardInfo = guardAnalysisResult.flowAnalysisInfo;
            // Stack: (Expression, numExecutionPaths * StatementCase,
            //         numHeads * CaseHead, Pattern, Expression),
          } else {
            handleNoGuard(node, caseIndex);
            guardInfo = flow.booleanLiteral(true);
          }
          handleCaseHead(node, caseIndex: caseIndex, subIndex: headIndex);
        } else {
          hasDefault = true;
          handleDefault(node, caseIndex: caseIndex, subIndex: headIndex);
          guardInfo = flow.booleanLiteral(true);
        }
        // Stack: (Expression, numExecutionPaths * StatementCase,
        //         numHeads * CaseHead),
        flow.switch_endAlternative(
          guardInfo,
          head.variables,
          offset: lastOffset = head.endAlternativeOffset,
        );
      }
      // Stack: (Expression, numExecutionPaths * StatementCase,
      //         numHeads * CaseHead)
      PatternVariableInfo<Variable> patternVariableInfo = flow
          .switch_endAlternatives(
            node,
            hasLabels: memberInfo.hasLabels,
            offset: lastOffset,
          );
      Map<String, Variable> variables = memberInfo.variables;
      if (memberInfo.hasLabels || heads.length > 1) {
        _finishJoinedPatternVariables(
          variables,
          patternVariableInfo.componentVariables,
          patternVariableInfo.patternVariablePromotionKeys,
          location: JoinedPatternVariableLocation.sharedCaseScope,
          offset: lastOffset,
        );
      }
      handleCase_afterCaseHeads(node, caseIndex, variables.values);
      // Stack: (Expression, numExecutionPaths * StatementCase, CaseHeads)
      // If there are joined variables, declare them.
      for (Statement statement in memberInfo.body) {
        dispatchStatement(statement);
      }
      // Stack: (Expression, numExecutionPaths * StatementCase, CaseHeads,
      //         n * Statement), where n = body.length
      lastCaseTerminates = !flow.switch_afterCase(offset: memberInfo.endOffset);
      if (caseIndex < numCases - 1 &&
          !typeAnalyzerOptions.patternsEnabled &&
          !lastCaseTerminates) {
        (switchCaseCompletesNormallyErrors ??= {})[caseIndex] = errors
            .switchCaseCompletesNormally(node: node, caseIndex: caseIndex);
      }
      handleMergedStatementCase(
        node,
        caseIndex: caseIndex,
        isTerminating: lastCaseTerminates,
      );
      lastOffset = memberInfo.endOffset;
      // Stack: (Expression, (numExecutionPaths + 1) * StatementCase)
    }
    // Stack: (Expression, numExecutionPaths * StatementCase)
    bool isExhaustive;
    bool requiresExhaustivenessValidation;
    if (hasDefault) {
      isExhaustive = true;
      requiresExhaustivenessValidation = false;
    } else if (typeAnalyzerOptions.patternsEnabled) {
      requiresExhaustivenessValidation = isExhaustive = operations
          .isAlwaysExhaustiveType(scrutineeType);
    } else {
      isExhaustive = isLegacySwitchExhaustive(node, scrutineeType);
      requiresExhaustivenessValidation = false;
    }
    flow.switch_end(isExhaustive, offset: statementEndOffset(node));
    return new SwitchStatementTypeAnalysisResult(
      hasDefault: hasDefault,
      isExhaustive: isExhaustive,
      lastCaseTerminates: lastCaseTerminates,
      requiresExhaustivenessValidation: requiresExhaustivenessValidation,
      scrutineeType: scrutineeType,
      switchCaseCompletesNormallyErrors: switchCaseCompletesNormallyErrors,
      nonBooleanGuardErrors: nonBooleanGuardErrors,
      guardTypes: guardTypes,
    );
  }

  /// Analyzes a wildcard pattern.  [node] is the pattern.
  ///
  /// Returns a [WildcardPatternResult] with information about reported errors.
  ///
  /// See [dispatchPattern] for the meaning of [context].
  ///
  /// Stack effect: none.
  WildcardPatternResult<Error> analyzeWildcardPattern({
    required MatchContext<Node, Expression, Pattern, Variable> context,
    required Pattern node,
    required SharedTypeView? declaredType,
  }) {
    SharedTypeView matchedValueType = flow.getMatchedValueType();
    Node? irrefutableContext = context.irrefutableContext;
    Error? patternTypeMismatchInIrrefutableContextError;
    if (irrefutableContext != null && declaredType != null) {
      if (!operations.isAssignableTo(matchedValueType, declaredType)) {
        patternTypeMismatchInIrrefutableContextError = errors
            .patternTypeMismatchInIrrefutableContext(
              pattern: node,
              context: irrefutableContext,
              matchedType: matchedValueType,
              requiredType: declaredType,
            );
      }
    }

    bool isAlwaysMatching;
    if (declaredType != null) {
      isAlwaysMatching = flow.promoteForPattern(
        matchedType: matchedValueType,
        knownType: declaredType,
        offset: patternEndOffset(node),
      );
    } else {
      isAlwaysMatching = true;
    }

    UnnecessaryWildcardKind? unnecessaryWildcardKind =
        context.unnecessaryWildcardKind;
    if (isAlwaysMatching && unnecessaryWildcardKind != null) {
      errors.unnecessaryWildcardPattern(
        pattern: node,
        kind: unnecessaryWildcardKind,
      );
    }
    return new WildcardPatternResult(
      patternTypeMismatchInIrrefutableContextError:
          patternTypeMismatchInIrrefutableContextError,
      matchedValueType: matchedValueType,
    );
  }

  /// Computes the type schema for a wildcard pattern.  [declaredType] is the
  /// explicitly declared type (if present).
  ///
  /// Stack effect: none.
  SharedTypeSchemaView analyzeWildcardPatternSchema({
    required SharedTypeView? declaredType,
  }) {
    return declaredType == null
        ? operations.unknownType
        : operations.typeToSchema(declaredType);
  }

  /// Analyzes a statement of the form `yield operand;` or `yield* operand;`.
  ///
  /// Returns an [YieldStatementResult] containing the static type of the
  /// operand.
  ///
  /// [suspensionOffset] is the last source offset that should be considered to
  /// be prior to the suspension taking place. The offset of the `;` is probably
  /// the best choice.
  ///
  /// Stack effect: pushes the operand expression.
  YieldStatementResult analyzeYieldStatement(
    Statement node,
    Expression operand, {
    required bool isYieldStar,
    int suspensionOffset = 0,
  }) {
    // Stack: ()

    SharedBodyInferenceContext bodyContext = this.bodyContext!;
    SharedTypeSchemaView operandContext;
    if (bodyContext.sharedYieldContext
        case SharedUnknownTypeSchemaView context) {
      operandContext = context;
    } else if (isYieldStar) {
      if (bodyContext.isAsync) {
        operandContext = operations.streamTypeSchema(
          bodyContext.sharedYieldContext,
        );
      } else {
        operandContext = operations.iterableTypeSchema(
          bodyContext.sharedYieldContext,
        );
      }
    } else {
      operandContext = bodyContext.sharedYieldContext;
    }

    ExpressionTypeAnalysisResult operandResult = analyzeExpression(
      operand,
      operandContext,
      isVoidAllowed: true,
    );
    // Stack: (operand)

    flow.suspension(node, offset: suspensionOffset);
    return new YieldStatementResult(operandType: operandResult.type);
  }

  /// Calls the appropriate `analyze` method according to the form of
  /// collection [element], and then adjusts the stack as needed to combine
  /// any sub-structures into a single collection element.
  ///
  /// For example, if [element] is an `if` element, calls [analyzeIfElement].
  ///
  /// Stack effect: pushes (CollectionElement).
  void dispatchCollectionElement(Node element, Object? context);

  /// Calls the appropriate `analyze` method according to the form of
  /// [node], and then adjusts the stack as needed to combine any
  /// sub-structures into a single expression.
  ///
  /// For example, if [node] is a switch expression, calls
  /// [analyzeSwitchExpression].
  ///
  /// If [isVoidAllowed] is `false` (the default), and the static type of the
  /// expression is void, an error will be reported.
  ///
  /// If [needsCoercion] is `true`, the expression is coerced on assignment.
  /// This is used by the CFE which performs expression coercion in the process
  /// of type inference of the nodes where an assignment is executed.
  ///
  /// Stack effect: pushes (Expression).
  ExpressionTypeAnalysisResult dispatchExpression(
    Expression node,
    SharedTypeSchemaView schema, {
    bool isVoidAllowed = false,
    bool needsCoercion = false,
  });

  /// Calls the appropriate `analyze` method according to the form of [pattern].
  ///
  /// [context] keeps track of other contextual information pertinent to the
  /// matching of the [pattern], such as the context of the top-level pattern,
  /// and the information accumulated while matching previous patterns.
  ///
  /// Stack effect: pushes (Pattern).
  PatternResult dispatchPattern(
    MatchContext<Node, Expression, Pattern, Variable> context,
    Node pattern,
  );

  /// Calls the appropriate `analyze...Schema` method according to the form of
  /// [pattern].
  ///
  /// Stack effect: none.
  SharedTypeSchemaView dispatchPatternSchema(Node pattern);

  /// Calls the appropriate `analyze` method according to the form of
  /// [statement], and then adjusts the stack as needed to combine any
  /// sub-structures into a single statement.
  ///
  /// For example, if [statement] is a switch statement, calls
  /// [analyzeSwitchStatement].
  ///
  /// Stack effect: pushes (Statement).
  void dispatchStatement(Statement statement);

  /// Infers the type for the [pattern], should be a subtype of [matchedType].
  SharedTypeView downwardInferObjectPatternRequiredType({
    required SharedTypeView matchedType,
    required Pattern pattern,
  });

  /// Gets the offset of the start of an expression.
  int expressionStartOffset(Expression expression);

  /// Called after visiting an expression case.
  ///
  /// [node] is the enclosing switch expression, and [caseIndex] is the index of
  /// this code path within the switch expression's cases.
  ///
  /// Stack effect: pops (CaseHead, Expression) and pushes (ExpressionCase).
  void finishExpressionCase(Expression node, int caseIndex);

  void finishJoinedPatternVariable(
    Variable variable, {
    required JoinedPatternVariableLocation location,
    required JoinedPatternVariableInconsistency inconsistency,
    required bool isFinal,
    required SharedTypeView type,
  });

  /// Returns the most recently cached dot shorthand context type.
  SharedTypeSchemaView getDotShorthandContext() => _dotShorthands.last.$2;

  /// If the [element] is a map pattern entry, returns it.
  MapPatternEntry<Expression, Pattern>? getMapPatternEntry(Node element);

  /// If [node] is [isRestPatternElement], returns its optional pattern.
  Pattern? getRestPatternElementPattern(Node node);

  /// Returns an [SwitchExpressionMemberInfo] object describing the [index]th
  /// `case` or `default` clause in the switch expression [node].
  ///
  /// Note: it is allowed for the client's AST nodes for `case` and `default`
  /// clauses to implement [SwitchExpressionMemberInfo], in which case this
  /// method can simply return the [index]th `case` or `default` clause.
  ///
  /// See [analyzeSwitchExpression].
  SwitchExpressionMemberInfo<Node, Expression, Variable>
  getSwitchExpressionMemberInfo(Expression node, int index);

  /// Returns a [SwitchStatementMemberInfo] object describing the [caseIndex]th
  /// `case` or `default` clause in the switch statement [node].
  ///
  /// Note: it is allowed for the client's AST nodes for `case` and `default`
  /// clauses to implement [SwitchStatementMemberInfo], in which case this
  /// method can simply return the [caseIndex]th `case` or `default` clause.
  ///
  /// See [analyzeSwitchStatement].
  SwitchStatementMemberInfo<Node, Statement, Expression, Variable>
  getSwitchStatementMemberInfo(Statement node, int caseIndex);

  /// Called after visiting the pattern in `if-case` element.
  void handle_ifCaseElement_afterPattern(Node node) {}

  /// Called after visiting the pattern in `if-case` statement.
  void handle_ifCaseStatement_afterPattern({required Statement node}) {}

  /// Called after visiting the expression of an `if` element.
  void handle_ifElement_conditionEnd(Node node) {}

  /// Called after visiting the `else` element of an `if` element.
  void handle_ifElement_elseEnd(Node node, Node ifFalse) {}

  /// Called after visiting the `then` element of an `if` element.
  void handle_ifElement_thenEnd(Node node, Node ifTrue) {}

  /// Called after visiting the expression of an `if` statement.
  void handle_ifStatement_conditionEnd(Statement node) {}

  /// Called after visiting the `else` statement of an `if` statement.
  void handle_ifStatement_elseEnd(Statement node, Statement ifFalse) {}

  /// Called after visiting the `then` statement of an `if` statement.
  void handle_ifStatement_thenEnd(Statement node, Statement ifTrue) {}

  /// Called after visiting the left hand side of a logical-or (`||`) pattern.
  void handle_logicalOrPattern_afterLhs(Pattern node) {}

  /// Called by [analyzePatternForIn] right after the iterable [expression] of
  /// the pattern for-in loop [node] has been analyzed, before the pattern and
  /// the body.
  ///
  /// [hasAwait] indicates whether the loop is an `await for` loop,
  /// [expressionType] is the static type of [expression], and [elementType] is
  /// the type of the elements produced by the loop.
  ///
  /// Note that [expression] is the expression as it was before it was
  /// analyzed. If the client rewrote it during analysis, the rewritten
  /// expression is the one on top of the stack.
  ///
  /// The client should report an error here if [expressionType] is
  /// potentially nullable. That way, the error is reported before any errors
  /// in the pattern or body, and any "why not promoted" information is
  /// computed from the flow analysis state right after [expression], which the
  /// pattern and the body might change.
  ///
  /// Stack effect: none. On entry, the top of the stack is (Expression).
  void handle_patternForIn_afterExpression(
    Node node,
    Expression expression, {
    required bool hasAwait,
    required SharedTypeView expressionType,
    required SharedTypeView elementType,
  });

  /// Called after visiting a merged set of `case` / `default` clauses.
  ///
  /// [node] is the enclosing switch statement, [caseIndex] is the index of the
  /// merged `case` or `default` group.
  ///
  /// Stack effect: pops (numHeads * CaseHead) and pushes (CaseHeads).
  void handleCase_afterCaseHeads(
    Statement node,
    int caseIndex,
    Iterable<Variable> variables,
  );

  /// Called after visiting a single `case` clause, consisting of a pattern and
  /// an optional guard.
  ///
  /// [node] is the enclosing switch statement or switch expression,
  /// [caseIndex] is the index of the `case` clause, and [subIndex] is the index
  /// of the case head.
  ///
  /// Stack effect: pops (Pattern, Expression) and pushes (CaseHead).
  void handleCaseHead(
    Node node, {
    required int caseIndex,
    required int subIndex,
  });

  /// Called after visiting a `default` clause.
  ///
  /// [node] is the enclosing switch statement or switch expression and
  /// [caseIndex] is the index of the `default` clause.
  /// [subIndex] is the index of the case head.
  ///
  /// Stack effect: pushes (CaseHead).
  void handleDefault(
    Node node, {
    required int caseIndex,
    required int subIndex,
  });

  /// Called after visiting a rest element in a list pattern.
  ///
  /// Stack effect: pushes (Pattern).
  void handleListPatternRestElement(Pattern container, Node restElement);

  /// Called after visiting an entry element in a map pattern.
  ///
  /// Stack effect: pushes (MapPatternElement).
  void handleMapPatternEntry(
    Pattern container,
    Node entryElement,
    SharedTypeView keyType,
  );

  /// Called after visiting a rest element in a map pattern.
  ///
  /// Stack effect: pushes (MapPatternElement).
  void handleMapPatternRestElement(Pattern container, Node restElement);

  /// Called after visiting a merged statement case.
  ///
  /// [node] is enclosing switch statement, [caseIndex] is the index of the
  /// merged `case` or `default` group.
  ///
  /// If [isTerminating] is `true`, then flow analysis has determined that the
  /// case ends in a construct that doesn't complete normally (e.g. a `break`,
  /// `return`, `continue`, `throw`, or infinite loop); the client can use this
  /// to determine whether a jump is needed to the end of the switch statement.
  ///
  /// Stack effect: pops (CaseHeads, numStatements * Statement) and pushes
  /// (StatementCase).
  void handleMergedStatementCase(
    Statement node, {
    required int caseIndex,
    required bool isTerminating,
  });

  /// Called when visiting a syntactic construct where there is an implicit
  /// no-op collection element.  For example, this is called in place of the
  /// missing `else` part of an `if` element that lacks an `else` clause.
  ///
  /// Stack effect: pushes (CollectionElement).
  void handleNoCollectionElement(Node node);

  /// Called when visiting a `case` that lacks a guard clause.  Since the lack
  /// of a guard clause is semantically equivalent to `when true`, this method
  /// should behave similarly to visiting the boolean literal `true`.
  ///
  /// [node] is the enclosing switch statement, switch expression, or `if`, and
  /// [caseIndex] is the index of the `case` within [node].
  ///
  /// Stack effect: pushes (Expression).
  void handleNoGuard(Node node, int caseIndex);

  /// Called when visiting a syntactic construct where there is an implicit
  /// no-op statement.  For example, this is called in place of the missing
  /// `else` part of an `if` statement that lacks an `else` clause.
  ///
  /// Stack effect: pushes (Statement).
  void handleNoStatement(Statement node);

  /// Called before visiting a single `case` or `default` clause.
  ///
  /// [node] is the enclosing switch statement or switch expression and
  /// [caseIndex] is the index of the `case` or `default` clause.
  /// [subIndex] is the index of the case head.
  void handleSwitchBeforeAlternative(
    Node node, {
    required int caseIndex,
    required int subIndex,
  });

  /// Called after visiting the scrutinee part of a switch statement or switch
  /// expression.  This is a hook to allow the client to start exhaustiveness
  /// analysis.
  ///
  /// [type] is the static type of the scrutinee expression.
  ///
  /// TODO(paulberry): move exhaustiveness analysis into the shared code and
  /// eliminate this method.
  ///
  /// Stack effect: none.
  void handleSwitchScrutinee(SharedTypeView type);

  /// Queries whether [node] is a dot shorthand.
  bool isDotShorthand(Expression node);

  /// Queries whether the switch statement or expression represented by [node]
  /// was exhaustive.  [expressionType] is the static type of the scrutinee.
  ///
  /// Will only be called if the switch statement or expression lacks a
  /// `default` clause, and patterns support is disabled.
  bool isLegacySwitchExhaustive(Node node, SharedTypeView expressionType);

  /// Returns whether [node] is a rest element in a list or map pattern.
  bool isRestPatternElement(Node node);

  /// Queries whether [pattern] is a variable pattern.
  bool isVariablePattern(Node pattern);

  /// Gets the offset of the end of a pattern.
  int patternEndOffset(Pattern pattern);

  /// Gets the offset of the start of a pattern.
  int patternStartOffset(Pattern pattern);

  /// Pops the top of the [_dotShorthands] stack when we're finished resolving
  /// the dot shorthand head that requires the recent-most context.
  void popDotShorthandContext() {
    _dotShorthands.removeLast();
  }

  /// Pushes the [node] and [context] onto the stack to use when we resolve the
  /// dot shorthand head.
  void pushDotShorthandContext(Node node, SharedTypeSchemaView context) {
    if (_dotShorthands.isEmpty || _dotShorthands.last.$1 != node) {
      _dotShorthands.add((node, context));
    }
  }

  /// Returns the type of the property in [receiverType] that corresponds to
  /// the name of the [field].  If the property cannot be resolved, the client
  /// should report an error, and return `dynamic` for recovery.
  (Object?, SharedTypeView) resolveObjectPatternPropertyGet({
    required Pattern objectPattern,
    required SharedTypeView receiverType,
    required RecordPatternField<Node, Pattern> field,
  });

  /// Resolves the relational operator for [node] assuming that the value being
  /// matched has static type [matchedValueType].
  ///
  /// If no operator is found, `null` should be returned.  (This could happen
  /// either because the code is invalid, or because [matchedValueType] is
  /// `dynamic`).
  RelationalOperatorResolution? resolveRelationalPatternOperator(
    Pattern node,
    SharedTypeView matchedValueType,
  );

  /// Records that type inference has assigned a [type] to a [variable].  This
  /// is called once per variable, regardless of whether the variable's type is
  /// explicit or inferred.
  void setVariableType(Variable variable, SharedTypeView type);

  /// Gets the offset of the end of a statement.
  ///
  /// Typically, this is the offset of the statement's terminating token (e.g.
  /// `;` or `}`), so that positions immediately following the statement are
  /// considered to be outside of it.
  int statementEndOffset(Statement statement);

  /// Computes the type that should be inferred for an implicitly typed variable
  /// whose initializer expression has static type [type].
  SharedTypeView variableTypeFromInitializerType(SharedTypeView type);

  /// Common functionality shared by [analyzeIfStatement] and
  /// [analyzeIfCaseStatement].
  ///
  /// [elseBeginOffset] is the last source offset that should be considered to
  /// be part of the "then" part of the if statement. The offset any character
  /// in the `else` keyword should work, since no expressions can appear in this
  /// range, but the first character of the keyword is probably the best choice.
  /// Caller may only pass `null` if [ifFalse] is also `null`.
  ///
  /// Stack effect: pushes (Statement ifTrue, Statement ifFalse).
  void _analyzeIfCommon(
    Statement node,
    Statement ifTrue,
    Statement? ifFalse, {
    required int? elseBeginOffset,
  }) {
    // Stack: ()
    dispatchStatement(ifTrue);
    handle_ifStatement_thenEnd(node, ifTrue);
    // Stack: (Statement ifTrue)
    if (ifFalse == null) {
      handleNoStatement(node);
      flow.ifStatement_end(false, offset: statementEndOffset(node));
    } else {
      flow.ifStatement_elseBegin(offset: elseBeginOffset!);
      dispatchStatement(ifFalse);
      flow.ifStatement_end(true, offset: statementEndOffset(node));
      handle_ifStatement_elseEnd(node, ifFalse);
    }
    // Stack: (Statement ifTrue, Statement ifFalse)
  }

  /// Common functionality shared by [analyzeIfElement] and
  /// [analyzeIfCaseElement].
  ///
  /// [elseBeginOffset] is the last source offset that should be considered to
  /// be part of the "then" part of the if element. The offset any character in
  /// the `else` keyword should work, since no expressions can appear in this
  /// range, but the first character of the keyword is probably the best choice.
  /// Caller may only pass `null` if [ifFalse] is also `null`.
  ///
  /// [endOffset] is the last source offset that should be considered to be part
  /// of the "else" part of the if element (or the "then" part, if no "else"
  /// part is present). The end offset of the if element is probably the best
  /// choice.
  ///
  /// Stack effect: pushes (CollectionElement ifTrue,
  /// CollectionElement ifFalse).
  void _analyzeIfElementCommon(
    Node node,
    Node ifTrue,
    Node? ifFalse,
    Object? context, {
    required int? elseBeginOffset,
    required int endOffset,
  }) {
    // Stack: ()
    dispatchCollectionElement(ifTrue, context);
    handle_ifElement_thenEnd(node, ifTrue);
    // Stack: (CollectionElement ifTrue)
    if (ifFalse == null) {
      handleNoCollectionElement(node);
      flow.ifStatement_end(false, offset: endOffset);
    } else {
      flow.ifStatement_elseBegin(offset: elseBeginOffset!);
      dispatchCollectionElement(ifFalse, context);
      flow.ifStatement_end(true, offset: endOffset);
      handle_ifElement_elseEnd(node, ifFalse);
    }
    // Stack: (CollectionElement ifTrue, CollectionElement ifFalse)
  }

  Error? _checkGuardType(Expression expression, SharedTypeView type) {
    // TODO(paulberry): harmonize this with analyzer's checkForNonBoolExpression
    // TODO(paulberry): spec says the type must be `bool` or `dynamic`.  This
    // logic permits `T extends bool`, `T promoted to bool`, or `Never`.  What
    // do we want?
    if (!operations.isAssignableTo(type, operations.boolType)) {
      return errors.nonBooleanCondition(node: expression);
    }
    return null;
  }

  void _finishJoinedPatternVariables(
    Map<String, Variable> variables,
    Map<String, List<Variable>> componentVariables,
    Map<String, PromotionKey> patternVariablePromotionKeys, {
    required JoinedPatternVariableLocation location,
    required int offset,
  }) {
    assert(() {
      // Every entry in `variables` should match a variable we know about.
      for (String variableName in variables.keys) {
        assert(patternVariablePromotionKeys.containsKey(variableName));
      }
      return true;
    }());
    for (MapEntry<String, PromotionKey> entry
        in patternVariablePromotionKeys.entries) {
      String variableName = entry.key;
      PromotionKey promotionKey = entry.value;
      Variable? variable = variables[variableName];
      List<Variable> components = componentVariables[variableName] ?? [];
      bool isFirst = true;
      SharedTypeView? typeIfConsistent;
      bool? isFinalIfConsistent;
      bool isIdenticalToComponent = false;
      for (Variable component in components) {
        if (identical(variable, component)) {
          isIdenticalToComponent = true;
        }
        SharedTypeView componentType = operations.variableType(component);
        bool isComponentFinal = operations.isVariableFinal(component);
        if (isFirst) {
          typeIfConsistent = componentType;
          isFinalIfConsistent = isComponentFinal;
          isFirst = false;
        } else {
          bool inconsistencyFound = false;
          if (typeIfConsistent != null &&
              !_structurallyEqualAfterNormTypes(
                typeIfConsistent,
                componentType,
              )) {
            typeIfConsistent = null;
            inconsistencyFound = true;
          }
          if (isFinalIfConsistent != null &&
              isFinalIfConsistent != isComponentFinal) {
            isFinalIfConsistent = null;
            inconsistencyFound = true;
          }
          if (inconsistencyFound &&
              location == JoinedPatternVariableLocation.singlePattern &&
              variable != null) {
            errors.inconsistentJoinedPatternVariable(
              variable: variable,
              component: component,
            );
          }
        }
      }
      if (variable != null) {
        if (!isIdenticalToComponent) {
          finishJoinedPatternVariable(
            variable,
            location: location,
            inconsistency:
                typeIfConsistent != null && isFinalIfConsistent != null
                ? JoinedPatternVariableInconsistency.none
                : JoinedPatternVariableInconsistency.differentFinalityOrType,
            isFinal: isFinalIfConsistent ?? false,
            type: typeIfConsistent ?? operations.errorType,
          );
          flow.assignMatchedPatternVariable(
            variable,
            promotionKey,
            offset: offset,
          );
        }
      }
    }
  }

  /// If the shape described by [fields] is the same as the shape of the
  /// [matchedType], returns matched types for each field in [fields].
  /// Otherwise returns `null`.
  List<SharedTypeView>? _matchRecordTypeShape(
    List<RecordPatternField<Node, Pattern>> fields,
    SharedRecordTypeView matchedType,
  ) {
    Map<String, SharedTypeView> matchedTypeNamed = {};
    for (var SharedNamedTypeView(:name, :type) in matchedType.namedTypes) {
      matchedTypeNamed[name] = type;
    }

    List<SharedTypeView> result = [];
    int namedCount = 0;
    Iterator<SharedTypeView> positionalIterator =
        matchedType.positionalTypes.iterator;
    for (RecordPatternField<Node, Pattern> field in fields) {
      SharedTypeView? fieldType;
      String? name = field.name;
      if (name != null) {
        fieldType = matchedTypeNamed[name];
        if (fieldType == null) {
          return null;
        }
        namedCount++;
      } else {
        if (!positionalIterator.moveNext()) {
          return null;
        }
        fieldType = positionalIterator.current;
      }
      result.add(fieldType);
    }
    if (positionalIterator.moveNext()) {
      return null;
    }
    if (namedCount != matchedTypeNamed.length) {
      return null;
    }

    assert(result.length == fields.length);
    return result;
  }

  /// Reports errors for duplicate named record fields.
  Map<int, Error>? _reportDuplicateRecordPatternFields(
    Pattern pattern,
    List<RecordPatternField<Node, Pattern>> fields,
  ) {
    Map<int, Error>? errorResults;
    Map<String, RecordPatternField<Node, Pattern>> nameToField = {};
    for (int i = 0; i < fields.length; i++) {
      RecordPatternField<Node, Pattern> field = fields[i];
      String? name = field.name;
      if (name != null) {
        RecordPatternField<Node, Pattern>? original = nameToField[name];
        if (original != null) {
          (errorResults ??= {})[i] = errors.duplicateRecordPatternField(
            objectOrRecordPattern: pattern,
            name: name,
            original: original,
            duplicate: field,
          );
        } else {
          nameToField[name] = field;
        }
      }
    }
    return errorResults;
  }

  bool _structurallyEqualAfterNormTypes(
    SharedTypeView type1,
    SharedTypeView type2,
  ) {
    SharedTypeView norm1 = operations.normalize(type1);
    SharedTypeView norm2 = operations.normalize(type2);
    return norm1.unwrapTypeView().isStructurallyEqualTo(norm2.unwrapTypeView());
  }
}

/// Interface used by the shared [TypeAnalyzer] logic to report error conditions
/// up to the client during the "visit" phase of type analysis.
abstract class TypeAnalyzerErrors<
  Node extends Object,
  Statement extends Node,
  Expression extends Node,
  Variable extends Object,
  Pattern extends Node,
  Error
>
    implements TypeAnalyzerErrorsBase {
  /// Called if pattern support is disabled and a case constant's static type
  /// doesn't properly match the scrutinee's static type.
  Error caseExpressionTypeMismatch({
    required Expression scrutinee,
    required Expression caseExpression,
    required SharedTypeView scrutineeType,
    required SharedTypeView caseExpressionType,
  });

  /// Called for variable that is assigned more than once.
  ///
  /// Returns an error object that is passed on to the caller.
  Error duplicateAssignmentPatternVariable({
    required Variable variable,
    required Pattern original,
    required Pattern duplicate,
  });

  /// Called for a pair of named fields have the same name.
  Error duplicateRecordPatternField({
    required Pattern objectOrRecordPattern,
    required String name,
    required RecordPatternField<Node, Pattern> original,
    required RecordPatternField<Node, Pattern> duplicate,
  });

  /// Called for a duplicate rest pattern found in a list or map pattern.
  Error duplicateRestPattern({
    required Pattern mapOrListPattern,
    required Node original,
    required Node duplicate,
  });

  /// Called if a map pattern does not have elements.
  ///
  /// [pattern] is the map pattern.
  Error emptyMapPattern({required Pattern pattern});

  /// Called when both branches have variables with the same name, but these
  /// variables either don't have the same finality, or their `NORM` types
  /// are not structurally equal.
  void inconsistentJoinedPatternVariable({
    required Variable variable,
    required Variable component,
  });

  /// Called when a null-assert or null-check pattern is used with the matched
  /// type that is strictly non-nullable, so the null check is not necessary.
  Error? matchedTypeIsStrictlyNonNullable({
    required Pattern pattern,
    required SharedTypeView matchedType,
  });

  /// Called when the matched type of a cast pattern is a subtype of the
  /// required type, so the cast is not necessary.
  void matchedTypeIsSubtypeOfRequired({
    required Pattern pattern,
    required SharedTypeView matchedType,
    required SharedTypeView requiredType,
  });

  /// Called if the static type of a condition is not assignable to `bool`.
  Error nonBooleanCondition({required Expression node});

  /// Called if in a pattern `for-in` statement or element, the [expression]
  /// that should be an `Iterable` (or dynamic) is actually not.
  ///
  /// [expressionType] is the actual type of the [expression].
  Error patternForInExpressionIsNotIterable({
    required Node node,
    required Expression expression,
    required SharedTypeView expressionType,
  });

  /// Called if, for a pattern in an irrefutable context, the matched type of
  /// the pattern is not assignable to the required type.
  ///
  /// [pattern] is the AST node of the pattern with the type error, [context] is
  /// the containing AST node that established an irrefutable context,
  /// [matchedType] is the matched type, and [requiredType] is the required
  /// type.
  Error patternTypeMismatchInIrrefutableContext({
    required Pattern pattern,
    required Node context,
    required SharedTypeView matchedType,
    required SharedTypeView requiredType,
  });

  /// Called if a refutable pattern is illegally used in an irrefutable context.
  ///
  /// [pattern] is the AST node of the refutable pattern, and [context] is the
  /// containing AST node that established an irrefutable context.
  ///
  /// TODO(paulberry): move this error reporting to the parser.
  Error refutablePatternInIrrefutableContext({
    required Node pattern,
    required Node context,
  });

  /// Called if the operand of the [pattern] has the type [operandType], which
  /// is not assignable to [parameterType] of the invoked relational operator.
  Error relationalPatternOperandTypeNotAssignable({
    required Pattern pattern,
    required SharedTypeView operandType,
    required SharedTypeView parameterType,
  });

  /// Called if the [returnType] of the invoked relational operator is not
  /// assignable to `bool`.
  Error relationalPatternOperatorReturnTypeNotAssignableToBool({
    required Pattern pattern,
    required SharedTypeView returnType,
  });

  /// Called if a rest pattern found inside a map pattern.
  ///
  /// [node] is the map pattern.  [element] is the rest pattern.
  Error restPatternInMap({required Pattern node, required Node element});

  /// Called if one of the case bodies of a switch statement completes normally
  /// (other than the last case body), and the "patterns" feature is not
  /// enabled.
  ///
  /// [node] is the AST node of the switch statement.  [caseIndex] is the index
  /// of the merged case with the erroneous case body.
  Error switchCaseCompletesNormally({
    required Statement node,
    required int caseIndex,
  });

  /// Called when a wildcard pattern appears in the context where it is not
  /// necessary, e.g. `0 && var _` vs. `[var _]`, and does not add anything
  /// to type promotion, e.g. `final x = 0; if (x case int _ && > 0) {}`.
  void unnecessaryWildcardPattern({
    required Pattern pattern,
    required UnnecessaryWildcardKind kind,
  });
}

/// Base class for error reporting callbacks that might be reported either in
/// the "pre-visit" or the "visit" phase of type analysis.
abstract class TypeAnalyzerErrorsBase {
  /// Called when the [TypeAnalyzer] encounters a condition which should be
  /// impossible if the user's code is free from static errors, but which might
  /// arise as a result of error recovery.  To verify this invariant, the client
  /// should double check (preferably using an assertion) that at least one
  /// error is reported.
  ///
  /// Note that the error might be reported after this method is called.
  void assertInErrorRecovery();
}

/// Options affecting the behavior of [TypeAnalyzer].
///
/// The client is free to `implement` or `extend` this class.
class TypeAnalyzerOptions {
  final bool patternsEnabled;

  final bool inferenceUpdate3Enabled;

  /// Indicates whether initializers of implicitly typed variables should be
  /// accounted for by value version tracking.  (In an ideal world, they always
  /// would be, but due to
  /// https://github.com/dart-lang/language/issues/1785, they weren't
  /// always, and we need to be able to replicate the old behavior when
  /// analyzing old language versions).
  final bool respectImplicitlyTypedVarInitializers;

  final bool fieldPromotionEnabled;

  final bool inferenceUpdate4Enabled;

  final bool thisPromotionEnabled;

  final bool soundFlowAnalysisEnabled;

  final bool promotionChainIntersectionJoinEnabled;

  /// Indicates whether the `closure-creation-order` experiment is enabled
  /// (https://github.com/dart-lang/language/issues/1536). When enabled, entry
  /// to a closure, local function, or late variable initializer only demotes
  /// variables that might be written after it is created, rather than all
  /// variables written anywhere in the enclosing function. The same applies
  /// at suspension points (`await` or `yield`) inside a closure or local
  /// function.
  final bool closureCreationOrderEnabled;

  /// Indicates whether the `closure-promotion-soundness` experiment is enabled
  /// (https://github.com/dart-lang/language/issues/4778). When enabled, entry
  /// to a closure, local function, or late variable initializer marks every
  /// non-final variable that might be written after it is created as write
  /// captured, so that it can't be promoted inside it.
  final bool closurePromotionSoundnessEnabled;

  new({
    required this.patternsEnabled,
    required this.inferenceUpdate3Enabled,
    required this.respectImplicitlyTypedVarInitializers,
    required this.fieldPromotionEnabled,
    required this.inferenceUpdate4Enabled,
    required this.thisPromotionEnabled,
    required this.soundFlowAnalysisEnabled,
    required this.promotionChainIntersectionJoinEnabled,
    required this.closureCreationOrderEnabled,
    required this.closurePromotionSoundnessEnabled,
  });
}
