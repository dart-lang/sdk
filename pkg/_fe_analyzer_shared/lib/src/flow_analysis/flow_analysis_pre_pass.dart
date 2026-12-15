// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../type_inference/promotion_key_store.dart';

/// [FlowAnalysisPrePass] is a helper class capable of computing the set of
/// variables that are potentially written to, and potentially captured by
/// closures, at various locations inside the code being analyzed.  This class
/// should be used prior to running flow analysis, to compute the sets of
/// variables to pass in to flow analysis.
///
/// This class is intended to be used in two phases.  In the first phase, the
/// client should traverse the source code recursively, making calls to
/// [beginNode] and [endNode] to indicate the constructs in which writes should
/// be tracked, and calls to [write] to indicate when a write is encountered.
/// This phase is called the "pre-traversal" because it should happen prior to
/// flow analysis.
///
/// For the most part, the order of visiting is not important provided that
/// nesting is respected. The exception is [writtenAfter], which requires that
/// writes outside of loops (see the `isLoop` parameter of [endNode]) are
/// visited in the same order relative to closures and late variable
/// initializers as the order in which they are executed. It also requires
/// that any code visited after the end of an arm of an exclusive group (see
/// [beginExclusiveGroup]), but before the end of the group, is code that
/// can't execute after that arm during the same execution of the group.
///
/// A client that can't call [write] until after it has visited code that
/// executes after the write may call [reserveWriteCount] at the point of the
/// write, and later pass the result to [write].
///
/// Then, in the second phase, the client may make queries using
/// [FlowAnalysisPrePassForTesting.capturedAnywhere],
/// [FlowAnalysisPrePassForTesting.writtenInNode],
/// [FlowAnalysisPrePassForTesting.capturedInNode], and [writtenAfter].
///
/// We use the term "node" to refer generally to a loop statement, switch
/// statement, try statement, loop collection element, local function, or
/// closure.
class FlowAnalysisPrePass<Node extends Object, Variable extends Object> {
  /// Mapping from a node to the info for that node.
  final Map<Node, FlowAnalysisPrePassNodeInfo> _info =
      new Map<Node, FlowAnalysisPrePassNodeInfo>.identity();

  /// Info for the variables written or captured anywhere in the code being
  /// analyzed.
  final FlowAnalysisPrePassNodeInfo anywhere =
      new FlowAnalysisPrePassNodeInfo();

  /// Stack of info for nodes that have been entered but not yet left.
  final List<FlowAnalysisPrePassNodeInfo> _stack = [
    new FlowAnalysisPrePassNodeInfo(),
  ];

  /// The variables declared with `isThisVariable: true` (see [declare]).
  final Set<PromotionKey> _thisVariables = {};

  /// When assertions are enabled, the set of info objects that have been
  /// retrieved by [deferNode] but not yet sent to [storeInfo].
  final Set<FlowAnalysisPrePassNodeInfo> _deferredInfos =
      new Set<FlowAnalysisPrePassNodeInfo>.identity();

  /// Keeps track of whether [finish] has been called.
  bool _isFinished = false;

  /// Keeps track of whether [markHasErrors] has been called.
  bool _hasErrors = false;

  /// The number of calls to [write] (without a `writeCount` argument) and
  /// [reserveWriteCount] so far.
  ///
  /// This is used to determine the order of writes relative to the ends of
  /// closures, late variable initializers, arms, and exclusive groups (see
  /// [writtenAfter]).
  int _writeCount = 0;

  /// For each variable that has been written, the values of [_writeCount]
  /// associated with each call to [write] for that variable, in increasing
  /// order. (This is not necessarily the order of the calls to [write], since
  /// a reserved write count may be inserted before later ones; see
  /// [reserveWriteCount].)
  final Map<PromotionKey, List<int>> _writeCounts = {};

  /// Stack of exclusive groups that have been begun but not yet ended (see
  /// [beginExclusiveGroup]).
  final List<_ExclusiveGroup> _exclusiveGroupStack = [];

  /// Stack of arms that have been begun but not yet ended (see [beginArm]).
  final List<_Arm> _armStack = [];

  /// The [PromotionKeyStore], which assigns keys to everything in the control
  /// flow that might be promotable.
  final PromotionKeyStore<Variable> promotionKeyStore =
      new PromotionKeyStore<Variable>();

  /// Indicates whether [markHasErrors] has been called.
  bool get hasErrors => _hasErrors;

  /// Indicates whether [finish] has been called.
  bool get isFinished => _isFinished;

  /// The variables representing `this` (those declared with
  /// `isThisVariable: true`; see [declare]).
  ///
  /// Reads of these variables are still recorded (in the `read` and
  /// `readCaptured` sets), since clients may need them, but flow analysis
  /// doesn't visit them as reads of a variable, so the pre-pass checker
  /// disregards them.
  Set<PromotionKey> get thisVariables => _thisVariables;

  /// This method should be called during pre-traversal, to mark the start of
  /// an arm of the exclusive group begun by the most recent unmatched call to
  /// [beginExclusiveGroup]. The end of the arm should be marked by a call to
  /// [endArm].
  ///
  /// See [beginExclusiveGroup] for more details.
  void beginArm() {
    assert(!_isFinished);
    assert(_exclusiveGroupStack.isNotEmpty);
    assert(
      _armStack.isEmpty ||
          !identical(_armStack.last.group, _exclusiveGroupStack.last),
      'Arms of the same exclusive group may not nest',
    );
    _armStack.add(
      new _Arm(group: _exclusiveGroupStack.last, parent: _armStack.lastOrNull),
    );
  }

  /// This method should be called during pre-traversal, to mark the start of
  /// an exclusive group. The end of the group should be marked by a call to
  /// [endExclusiveGroup].
  ///
  /// An exclusive group is a construct containing "arms" (marked by calls to
  /// [beginArm] and [endArm]) with the property that, once an arm has
  /// executed, no code that is visited after it in the group (whether inside
  /// an arm or not) can execute during the same execution of the group. For
  /// example, the "then" and "else" branches of an if statement, or the
  /// bodies of the cases of a switch statement.
  ///
  /// Code within the group but outside of any arm (e.g. the body of a try
  /// statement, or the guard of a switch case) is permitted; closures in such
  /// code are not considered to be in an arm. Code after the last arm (e.g.
  /// an implicit "else" branch) need not be covered by an arm. Code outside
  /// the group must not be visited between [beginExclusiveGroup] and
  /// [endExclusiveGroup]. Visiting the contents of the group in source order
  /// satisfies these requirements for all the constructs that currently use
  /// exclusive groups.
  ///
  /// [writtenAfter] uses this information to exclude writes in later arms of
  /// an exclusive group from the set of variables written after a closure (or
  /// late variable initializer) in an earlier arm of the same group.
  void beginExclusiveGroup() {
    assert(!_isFinished);
    _exclusiveGroupStack.add(new _ExclusiveGroup());
  }

  /// This method should be called during pre-traversal, to mark the start of a
  /// loop statement, switch statement, try statement, loop collection element,
  /// local function, closure, or late variable initializer which might need to
  /// be queried later.
  ///
  /// The span between the call to [beginNode] and [endNode] should cover any
  /// statements and expressions that might be crossed by a backwards jump.  So
  /// for instance, in a "for" loop, the condition, updaters, and body should be
  /// covered, but the initializers should not.  Similarly, in a switch
  /// statement, the body of the switch statement should be covered, but the
  /// switch expression should not.
  void beginNode() {
    assert(!_isFinished);
    _stack.add(new FlowAnalysisPrePassNodeInfo().._parent = _stack.last);
  }

  /// This method should be called after [finish], to record that the function
  /// literal argument described by [info] (previously passed to
  /// [recordFunctionLiteralArgument]) has been deferred by type inference
  /// (i.e., it is type inferred after the other arguments in its argument
  /// list).
  ///
  /// A deferred function literal is created after the other arguments are
  /// evaluated, so writes in the remainder of the argument list are excluded
  /// from [writtenAfter], both for the function literal and for any closures,
  /// local functions, or late variable initializers inside it.
  ///
  /// Must be called before [writtenAfter] is queried for [info] or for
  /// anything nested inside it.
  void confirmDeferredFunctionLiteralArgument(
    FlowAnalysisPrePassNodeInfo info,
  ) {
    assert(_isFinished);
    assert(
      info._writeCountAtArgumentListEnd != null,
      'recordFunctionLiteralArgument was not called',
    );
    assert(
      info._isDeferredFunctionLiteralArgument || info._writtenAfter == null,
      'writtenAfter was already queried',
    );
    info._isDeferredFunctionLiteralArgument = true;
  }

  /// This method should be called during pre-traversal, to indicate that the
  /// declaration of a variable has been found.
  ///
  /// It is not required for the declaration to be seen prior to its use (this
  /// is to allow for error recovery in the analyzer).
  ///
  /// By default, this method contains assertions to make sure the client
  /// doesn't call [declare] more than once on the same variable.  However,
  /// there are some situations where it is difficult for the client to avoid
  /// this, so the check can be disabled by passing `true` for
  /// [ignoreDuplicates].
  ///
  /// [isThisVariable] should be `true` if [variable] represents `this` (e.g.
  /// the CFE's internal `this` variable, used by closure context lowering, or
  /// the `this` parameter of an extension member). Flow analysis doesn't visit
  /// reads of such variables as reads of a variable (it handles them through
  /// `thisExpression`), so they're recorded in [thisVariables], which allows
  /// the pre-pass checker to disregard them. Their reads are otherwise
  /// recorded like those of any other variable, since clients may need them
  /// (e.g. the CFE's closure context lowering uses the `readCaptured` sets
  /// to determine whether a closure captures `this`).
  void declare(
    Variable variable, {
    bool ignoreDuplicates = false,
    bool isThisVariable = false,
  }) {
    assert(!_isFinished);
    PromotionKey variableKey = promotionKeyStore.keyForVariable(variable);
    bool newlyDeclared = _stack.last.declared.add(variableKey);
    assert(ignoreDuplicates || newlyDeclared);
    newlyDeclared = anywhere.declared.add(variableKey);
    assert(ignoreDuplicates || newlyDeclared);
    if (isThisVariable) {
      _thisVariables.add(variableKey);
    }
  }

  /// This method may be called during pre-traversal, to mark the end of a
  /// loop statement, switch statement, try statement, loop collection element,
  /// local function, closure, or late variable initializer which might need to
  /// be queried later.
  ///
  /// [isClosureOrLateVariableInitializer] should be true if the node is a local
  /// function or closure, or a late variable initializer.
  ///
  /// [isLoop] should be true if the node is a loop statement, a loop collection
  /// element, or a switch statement containing a labeled case (i.e. a node
  /// that might contain a backward jump).
  ///
  /// In contrast to [endNode], this method doesn't store the data gathered for
  /// the node for later use; instead it returns it to the caller.  At a later
  /// time, the caller should pass the returned data to [storeInfo].
  ///
  /// See [beginNode] for more details.
  FlowAnalysisPrePassNodeInfo deferNode({
    bool isClosureOrLateVariableInitializer = false,
    bool isLoop = false,
  }) {
    assert(!_isFinished);
    FlowAnalysisPrePassNodeInfo info = _stack.removeLast();
    info.read.removeAll(info.declared);
    info.written.removeAll(info.declared);
    info.readCaptured.removeAll(info.declared);
    info.captured.removeAll(info.declared);
    FlowAnalysisPrePassNodeInfo last = _stack.last;
    last.read.addAll(info.read);
    last.written.addAll(info.written);
    last.readCaptured.addAll(info.readCaptured);
    last.captured.addAll(info.captured);
    if (isClosureOrLateVariableInitializer) {
      last.readCaptured.addAll(info.read);
      anywhere.readCaptured.addAll(info.read);
      last.captured.addAll(info.written);
      anywhere.captured.addAll(info.written);
      info._writeCountAtEnd = _writeCount;
      info._enclosingArm = _armStack.lastOrNull;
    }
    info._isLoop = isLoop;
    // If we have already deferred this info, something has gone horribly wrong.
    assert(_deferredInfos.add(info));
    return info;
  }

  /// This method may be called during pre-traversal, to discard the effects of
  /// the most recent unmatched call to [beginNode].
  ///
  /// This is necessary because try/catch/finally needs to be desugared into
  /// a try/catch nested inside a try/finally, however the pre-traversal phase
  /// of the front end happens during parsing, so when a `try` is encountered,
  /// it is not known whether it will need to be desugared into two nested
  /// `try`s.  To cope with this, the front end may call [beginNode] twice upon
  /// seeing the two `try`s, and later if it turns out that no desugaring was
  /// needed, use [discardNode] to discard the effects of one of the [beginNode]
  /// calls.
  void discardNode() {
    assert(!_isFinished);
    FlowAnalysisPrePassNodeInfo discarded = _stack.removeLast();
    FlowAnalysisPrePassNodeInfo last = _stack.last;
    last.declared.addAll(discarded.declared);
    last.read.addAll(discarded.read);
    last.written.addAll(discarded.written);
    last.readCaptured.addAll(discarded.readCaptured);
    last.captured.addAll(discarded.captured);
  }

  /// This method should be called during pre-traversal, to mark the end of
  /// the arm begun by the most recent unmatched call to [beginArm].
  ///
  /// See [beginExclusiveGroup] for more details.
  void endArm() {
    assert(!_isFinished);
    _Arm arm = _armStack.removeLast();
    assert(identical(arm.group, _exclusiveGroupStack.last));
    arm.end = _writeCount;
  }

  /// This method should be called during pre-traversal, to mark the end of
  /// the exclusive group begun by the most recent unmatched call to
  /// [beginExclusiveGroup].
  ///
  /// See [beginExclusiveGroup] for more details.
  void endExclusiveGroup() {
    assert(!_isFinished);
    _ExclusiveGroup group = _exclusiveGroupStack.removeLast();
    assert(
      _armStack.isEmpty || !identical(_armStack.last.group, group),
      'Arm not ended before ending its exclusive group',
    );
    group.end = _writeCount;
  }

  /// This method should be called during pre-traversal, to mark the end of a
  /// loop statement, switch statement, try statement, loop collection element,
  /// local function, closure, or late variable initializer which might need to
  /// be queried later.
  ///
  /// [isClosureOrLateVariableInitializer] should be true if the node is a local
  /// function or closure, or a late variable initializer.
  ///
  /// [isLoop] should be true if the node is a loop statement, a loop collection
  /// element, or a switch statement containing a labeled case (i.e. a node
  /// that might contain a backward jump).
  ///
  /// This is equivalent to a call to [deferNode] followed immediately by a call
  /// to [storeInfo].
  ///
  /// See [beginNode] for more details.
  void endNode(
    Node node, {
    bool isClosureOrLateVariableInitializer = false,
    bool isLoop = false,
  }) {
    assert(!_isFinished);
    storeInfo(
      node,
      deferNode(
        isClosureOrLateVariableInitializer: isClosureOrLateVariableInitializer,
        isLoop: isLoop,
      ),
    );
  }

  /// Call this after visiting the code to be analyzed, to check invariants.
  void finish() {
    assert(() {
      assert(!_isFinished);
      assert(
        _deferredInfos.isEmpty,
        "Deferred infos not stored: $_deferredInfos",
      );
      assert(_stack.length == 1, "Unexpected stack: $_stack");
      assert(_armStack.isEmpty, "Arms not ended: ${_armStack.length}");
      assert(
        _exclusiveGroupStack.isEmpty,
        "Exclusive groups not ended: ${_exclusiveGroupStack.length}",
      );
      Set<Variable?> vars(Set<PromotionKey> keys) => {
        for (PromotionKey key in keys) promotionKeyStore.variableForKey(key),
      };
      FlowAnalysisPrePassNodeInfo last = _stack.last;
      Set<PromotionKey> undeclaredReads = last.read.difference(last.declared);
      assert(
        undeclaredReads.isEmpty,
        'Variables read from but not declared: ${vars(undeclaredReads)}',
      );
      Set<PromotionKey> undeclaredWrites = last.written.difference(
        last.declared,
      );
      assert(
        undeclaredWrites.isEmpty,
        'Variables written to but not declared: ${vars(undeclaredWrites)}',
      );
      // Note that it's not necessary to check `last.captured` and
      // `last.readCaptured`, because a variable can't be captured (or
      // readCaptured) without writing (or reading) it; thus a variable that's
      // captured (or readCaptured) without being declared will already be
      // caught by the above checks.
      return true;
    }());
    _isFinished = true;
  }

  /// Queries the information stored for the given [node].
  FlowAnalysisPrePassNodeInfo getInfoForNode(Node node) {
    return _info[node] ??
        (throw new StateError(
          'No information for $node (${node.hashCode}) in '
          '{${_info.keys.map((k) => '$k (${k.hashCode})').join(',')}}',
        ));
  }

  /// Records that the code being analyzed contains compile-time errors.
  ///
  /// This may be called at any time (including after [finish]), up until flow
  /// analysis finishes analyzing the code. Error recovery can cause flow
  /// analysis to skip code that the pre-traversal visited, or vice versa, so
  /// once this has been called, flow analysis no longer checks the results of
  /// the pre-traversal (neither [writtenAfter] nor the per-node results)
  /// against the order in which it visits the code (see
  /// `FlowAnalysisPrePassChecker`).
  void markHasErrors() {
    _hasErrors = true;
  }

  /// This method may be called during pre-traversal, right after a call to
  /// [beginNode], to move the declaration of [variable] (see [declare]) from
  /// the enclosing node into the node that was just begun.
  ///
  /// This is for clients whose pre-traversal visits a variable declaration
  /// before beginning the node that should contain it. For example, the CFE
  /// parses the loop variable of `for (var x in xs)` before the iterable
  /// `xs`, but the loop node has to begin after `xs`, since `xs` is only
  /// evaluated once. Declaring the loop variable inside the loop node
  /// reflects the fact that each loop iteration gets a fresh copy of it (see
  /// [writtenAfter]).
  ///
  /// Any reads, writes, and captures of [variable] that were recorded in the
  /// enclosing node (since it was declared) are moved too. These could happen
  /// due to invalid code (e.g. `for (@C(x) var x in xs)`, where the analyzer
  /// resolves `x` in the annotation to the loop variable, or
  /// `for (var (int x && == x) in xs)`). Since flow analysis sees these
  /// accesses outside the node, [markHasErrors] is called if there are any.
  void moveDeclarationIntoCurrentNode(Variable variable) {
    assert(!_isFinished);
    assert(_stack.length >= 2);
    PromotionKey variableKey = promotionKeyStore.keyForVariable(variable);
    FlowAnalysisPrePassNodeInfo enclosing = _stack[_stack.length - 2];
    FlowAnalysisPrePassNodeInfo current = _stack.last;
    bool wasDeclared = enclosing.declared.remove(variableKey);
    assert(wasDeclared, 'Variable not declared in the enclosing node');
    current.declared.add(variableKey);
    bool movedAccess = false;
    if (enclosing.read.remove(variableKey)) {
      current.read.add(variableKey);
      movedAccess = true;
    }
    if (enclosing.written.remove(variableKey)) {
      current.written.add(variableKey);
      movedAccess = true;
    }
    if (enclosing.readCaptured.remove(variableKey)) {
      current.readCaptured.add(variableKey);
      movedAccess = true;
    }
    if (enclosing.captured.remove(variableKey)) {
      current.captured.add(variableKey);
      movedAccess = true;
    }
    if (movedAccess) markHasErrors();
  }

  /// Call this method between calls to [beginNode] and [endNode]/[deferNode],
  /// if it is necessary to temporarily process some code outside the current
  /// node.  Returns a data structure that should be passed to [pushNode].
  ///
  /// This is used by the front end when building for-elements in lists, maps,
  /// and sets; their initializers are partially built after building their
  /// loop conditions but before completely building their bodies.
  FlowAnalysisPrePassNodeInfo popNode() {
    assert(!_isFinished);
    return _stack.removeLast();
  }

  /// Call this method to un-do the effect of [popNode].
  void pushNode(FlowAnalysisPrePassNodeInfo node) {
    assert(!_isFinished);
    _stack.add(node);
  }

  void read(Variable variable) {
    assert(!_isFinished);
    PromotionKey variableKey = promotionKeyStore.keyForVariable(variable);
    _stack.last.read.add(variableKey);
    anywhere.read.add(variableKey);
  }

  /// This method should be called during pre-traversal, at the end of an
  /// argument list, for each argument in the list that is a function literal
  /// (possibly parenthesized and/or named). [info] is the info for the
  /// function literal.
  ///
  /// If type inference later defers the function literal, it should call
  /// [confirmDeferredFunctionLiteralArgument].
  void recordFunctionLiteralArgument(FlowAnalysisPrePassNodeInfo info) {
    assert(!_isFinished);
    assert(
      info._writeCountAtEnd != null,
      'Function literal must be ended as a closure',
    );
    info._writeCountAtArgumentListEnd = _writeCount;
  }

  /// This method should be called during pre-traversal, to record that
  /// [variable] is implicitly written at the start of each iteration of the
  /// loop described by [loopInfo], as happens with the loop variable `x` in
  /// `for (x in ...)`.
  ///
  /// The variable is *not* added to `loopInfo.written`. That set is used by
  /// flow analysis to demote variables at the top of the loop, and flow
  /// analysis performs the implicit write itself right after doing so, so
  /// including the variable would demote it unnecessarily (see
  /// https://github.com/dart-lang/sdk/issues/42653). However, the implicit
  /// write is taken into account by [writtenAfter], so that closures inside
  /// the loop that capture [variable] see it as being written after they are
  /// created.
  ///
  /// The client should also call [write] for [variable], outside of the loop
  /// node, so that it is included in the `written` sets of enclosing nodes.
  // TODO(paulberry): consider replacing this method and the separate call to
  // [write] with a single `implicitLoopWrite` parameter of [endNode] and
  // [deferNode], which would record the write in the enclosing node as well
  // as recording it for [writtenAfter]. That would prevent clients from
  // doing only half of the work.
  void recordImplicitLoopWrite(
    FlowAnalysisPrePassNodeInfo loopInfo,
    Variable variable,
  ) {
    assert(!_isFinished);
    (loopInfo._implicitLoopWrites ??= {}).add(
      promotionKeyStore.keyForVariable(variable),
    );
  }

  /// This method may be called during pre-traversal, at the point where a
  /// write is executed, by a client that can't call [write] until after it
  /// has visited code that executes later. The returned value should later be
  /// passed to [write] as its `writeCount` argument.
  int reserveWriteCount() {
    assert(!_isFinished);
    return ++_writeCount;
  }

  /// This method may be called at any time between a call to [deferNode] and
  /// the call to [finish], to store assigned variable info for the node.
  void storeInfo(Node node, FlowAnalysisPrePassNodeInfo info) {
    assert(!_isFinished);
    // Caller should not try to store the same piece of info more than once.
    assert(_deferredInfos.remove(info));
    _info[node] = info;
  }

  @override
  String toString() {
    StringBuffer sb = new StringBuffer();
    sb.write('FlowAnalysisPrePass(');
    _printOn(sb);
    sb.write(')');
    return sb.toString();
  }

  /// This method should be called during pre-traversal, to mark a write to a
  /// variable.
  ///
  /// If [writeCount] is supplied, it must be a value previously returned by
  /// [reserveWriteCount], and the write is treated (for the purpose of
  /// [writtenAfter]) as having occurred at the time [reserveWriteCount] was
  /// called. Otherwise, the write is treated as occurring now.
  void write(Variable variable, {int? writeCount}) {
    assert(!_isFinished);
    PromotionKey variableKey = promotionKeyStore.keyForVariable(variable);
    _stack.last.written.add(variableKey);
    anywhere.written.add(variableKey);
    List<int> writeCounts = _writeCounts[variableKey] ??= [];
    if (writeCount == null) {
      writeCounts.add(++_writeCount);
    } else {
      assert(0 < writeCount && writeCount <= _writeCount);
      // Insert in sorted position, scanning from the end since the reserved
      // count is usually recent.
      int i = writeCounts.length;
      while (i > 0 && writeCounts[i - 1] > writeCount) {
        i--;
      }
      writeCounts.insert(i, writeCount);
    }
  }

  /// Queries the set of variables that might be written after the closure,
  /// local function, or late variable initializer described by [info] is
  /// created (or, for a late variable initializer, after its declaration is
  /// reached), by code in the same function as the variable's declaration
  /// (where a closure, local function, or late variable initializer counts
  /// as a separate function from the code that encloses it).
  ///
  /// (Writes in other functions don't need to be accounted for, because a
  /// variable that's written in a function other than the one that declares
  /// it is in the [FlowAnalysisPrePassNodeInfo.captured] set of [anywhere].
  /// So this query doesn't need to account for closures being invoked at
  /// arbitrary times. The result may nonetheless include some variables that
  /// are only written after the node in other functions.)
  ///
  /// This consists of:
  /// - variables written after the end of the node, in the order of the
  ///   pre-traversal, except for:
  ///   - writes that occur later in an exclusive group than an arm that
  ///     encloses the node (see [beginExclusiveGroup]), since those writes
  ///     can't execute if the node's arm executed, and
  ///   - writes later in the argument list of a deferred function literal
  ///     that is (or encloses) the node (see
  ///     [confirmDeferredFunctionLiteralArgument]); and
  /// - variables written anywhere in a loop that encloses the node (including
  ///   implicit writes recorded by [recordImplicitLoopWrite]), since a loop
  ///   can execute its contents again after the node is created.
  ///
  /// Variables declared inside a loop that encloses the node are only
  /// included if they are written after the node within the same loop
  /// iteration, since each loop iteration has fresh copies of them.
  ///
  /// May only be called after [finish].
  Set<PromotionKey> writtenAfter(FlowAnalysisPrePassNodeInfo info) {
    assert(_isFinished);
    return info._writtenAfter ??= _computeWrittenAfter(info);
  }

  Set<PromotionKey> _computeWrittenAfter(FlowAnalysisPrePassNodeInfo info) {
    int? writeCountAtEnd = info._writeCountAtEnd;
    assert(
      writeCountAtEnd != null,
      'writtenAfter may only be queried for closures, local functions, and '
      'late variable initializers',
    );
    writeCountAtEnd ??= 0;
    // Gather the ranges of write counts corresponding to writes in later arms
    // of the exclusive groups whose arms contain the node. Each range is
    // represented as a pair of write counts `(start, end)`, and includes write
    // counts `c` satisfying `start < c <= end`.
    List<(int, int)> excludedRanges = [
      for (_Arm? arm = info._enclosingArm; arm != null; arm = arm.parent)
        if ((arm.end, arm.group.end) case (var start?, var end?)) (start, end),
      // Also gather the ranges of write counts corresponding to writes in the
      // remainder of the argument list of each deferred function literal
      // argument containing the node (or the node itself, if it's a deferred
      // function literal argument), since those writes execute before the
      // function literal is created (see
      // [confirmDeferredFunctionLiteralArgument]).
      for (
        FlowAnalysisPrePassNodeInfo? node = info;
        node != null;
        node = node._parent
      )
        if (node._isDeferredFunctionLiteralArgument)
          if ((node._writeCountAtEnd, node._writeCountAtArgumentListEnd) case (
            var start?,
            var end?,
          ))
            (start, end),
    ];
    bool isExcluded(int writeCount) {
      for (var (start, end) in excludedRanges) {
        if (start < writeCount && writeCount <= end) return true;
      }
      return false;
    }

    Set<PromotionKey> result = {};
    for (var MapEntry(key: promotionKey, value: writeCounts)
        in _writeCounts.entries) {
      // Scan the writes backwards, starting with the most recent one.
      for (int i = writeCounts.length - 1; i >= 0; i--) {
        int writeCount = writeCounts[i];
        if (writeCount <= writeCountAtEnd) {
          // This write, and every earlier one, happened before the closure
          // ended.
          break;
        }
        if (!isExcluded(writeCount)) {
          // This write comes after the closure and isn't in an excluded range.
          result.add(promotionKey);
          break;
        }
      }
    }
    // TODO(paulberry): this is conservative for variables declared in the
    // header of a C-style `for` loop. The language spec gives each loop
    // iteration a fresh copy of such variables, so writes to them in later
    // iterations, or in the updaters, can't affect a closure created in the
    // initializer, condition, or body. We could record a loop's header
    // variables and skip them here (and exclude writes to them in the
    // updaters), except for closures in the updaters, since those capture the
    // copy for the next iteration. (The variables of a for-in loop don't need
    // this, since clients declare them inside the loop node; for a pattern
    // for-in loop, only when the "closure-creation-order" feature is enabled.
    // Without that feature, a pattern's variables are declared outside the
    // loop node, so a write to one of them in the loop body counts as being
    // after a closure in the body. That makes the "closure-promotion-soundness"
    // feature imprecise, but still sound, when it's enabled without
    // "closure-creation-order".)
    for (
      FlowAnalysisPrePassNodeInfo? ancestor = info._parent;
      ancestor != null;
      ancestor = ancestor._parent
    ) {
      if (ancestor._isLoop) {
        result.addAll(ancestor.written);
        if (ancestor._implicitLoopWrites case var implicitLoopWrites?) {
          result.addAll(implicitLoopWrites);
        }
      }
    }
    return result;
  }

  void _printOn(StringBuffer sb) {
    sb.write('_info=$_info,');
    sb.write('_stack=$_stack,');
    sb.write('_anywhere=$anywhere');
  }
}

/// Extension of [FlowAnalysisPrePass] intended for use in tests.  This class
/// exposes the results of the analysis so that they can be tested directly.
/// Not intended to be used by clients of flow analysis.
class FlowAnalysisPrePassForTesting<
  Node extends Object,
  Variable extends Object
>
    extends FlowAnalysisPrePass<Node, Variable> {
  Set<PromotionKey> get capturedAnywhere => anywhere.captured;

  Set<PromotionKey> get declaredAtTopLevel => _stack.first.declared;

  Set<PromotionKey> get readAnywhere => anywhere.read;

  Set<PromotionKey> get readCapturedAnywhere => anywhere.readCaptured;

  Set<PromotionKey> get writtenAnywhere => anywhere.written;

  Set<PromotionKey> capturedInNode(Node node) => getInfoForNode(node).captured;

  Set<PromotionKey> declaredInNode(Node node) => getInfoForNode(node).declared;

  bool isTracked(Node node) => _info.containsKey(node);

  PromotionKey keyForVariable(Variable variable) =>
      promotionKeyStore.keyForVariable(variable);

  Set<PromotionKey> readCapturedInNode(Node node) =>
      getInfoForNode(node).readCaptured;

  Set<PromotionKey> readInNode(Node node) => getInfoForNode(node).read;

  @override
  String toString() {
    StringBuffer sb = new StringBuffer();
    sb.write('FlowAnalysisPrePassForTesting(');
    _printOn(sb);
    sb.write(')');
    return sb.toString();
  }

  Variable variableForKey(PromotionKey key) =>
      promotionKeyStore.variableForKey(key)!;

  /// Queries [writtenAfter] for [node], or returns `null` if [node] is not a
  /// closure, local function, or late variable initializer.
  Set<PromotionKey>? writtenAfterNode(Node node) {
    FlowAnalysisPrePassNodeInfo info = getInfoForNode(node);
    if (info._writeCountAtEnd == null) return null;
    return writtenAfter(info);
  }

  Set<PromotionKey> writtenInNode(Node node) => getInfoForNode(node).written;
}

/// Information tracked by [FlowAnalysisPrePass] for a single node.
class FlowAnalysisPrePassNodeInfo {
  /// The set of local variables that are potentially read in the node.
  final Set<PromotionKey> read = {};

  /// The set of local variables that are potentially written in the node.
  final Set<PromotionKey> written = {};

  /// The set of local variables for which a potential read is captured by a
  /// local function or closure inside the node.
  final Set<PromotionKey> readCaptured = {};

  /// The set of local variables for which a potential write is captured by a
  /// local function or closure inside the node.
  final Set<PromotionKey> captured = {};

  /// The set of local variables that are declared in the node.
  final Set<PromotionKey> declared = {};

  /// The info for the node that was on top of the stack when this node was
  /// begun, or `null` for the outermost node.
  FlowAnalysisPrePassNodeInfo? _parent;

  /// Whether this node is a loop (or a switch statement containing a labeled
  /// case). See the `isLoop` parameter of [FlowAnalysisPrePass.endNode].
  bool _isLoop = false;

  /// Variables that are implicitly written at the start of each iteration of
  /// this loop, or `null` if there are none. See
  /// [FlowAnalysisPrePass.recordImplicitLoopWrite].
  Set<PromotionKey>? _implicitLoopWrites;

  /// Variables that are implicitly written at the start of each iteration of
  /// this loop. See [FlowAnalysisPrePass.recordImplicitLoopWrite].
  Set<PromotionKey> get implicitLoopWrites => _implicitLoopWrites ?? const {};

  /// If this node is a closure, local function, or late variable initializer,
  /// the innermost arm (see [FlowAnalysisPrePass.beginArm]) enclosing it, or
  /// `null` if there is no such arm. Note that this arm need not belong to the
  /// innermost exclusive group enclosing the node (e.g. if the node is in a
  /// switch case guard, and the switch is in the "then" branch of an if
  /// statement, this is the arm for the "then" branch).
  _Arm? _enclosingArm;

  /// Whether this node is a function literal argument that has been deferred
  /// by type inference. See
  /// [FlowAnalysisPrePass.confirmDeferredFunctionLiteralArgument].
  bool _isDeferredFunctionLiteralArgument = false;

  /// If this node is a function literal argument, the number of writes that
  /// had been recorded at the end of the enclosing argument list. See
  /// [FlowAnalysisPrePass.recordFunctionLiteralArgument].
  int? _writeCountAtArgumentListEnd;

  /// If this node is a closure, local function, or late variable initializer,
  /// the number of writes that had been recorded at the end of it.
  int? _writeCountAtEnd;

  /// Cached result of [FlowAnalysisPrePass.writtenAfter].
  Set<PromotionKey>? _writtenAfter;

  @override
  String toString() =>
      'FlowAnalysisPrePassNodeInfo(written=$written, captured=$captured, '
      'declared=$declared)';
}

/// Information tracked by [FlowAnalysisPrePass] for a single arm of an
/// exclusive group (see [FlowAnalysisPrePass.beginArm]).
class _Arm {
  /// The exclusive group containing this arm.
  final _ExclusiveGroup group;

  /// The innermost arm enclosing this one, or `null` if there is no such arm.
  final _Arm? parent;

  /// The value of [FlowAnalysisPrePass._writeCount] at the end of this arm, or
  /// `null` if the arm hasn't ended yet.
  int? end;

  new({required this.group, required this.parent});
}

/// Information tracked by [FlowAnalysisPrePass] for a single exclusive group
/// (see [FlowAnalysisPrePass.beginExclusiveGroup]).
class _ExclusiveGroup {
  /// The value of [FlowAnalysisPrePass._writeCount] at the end of this group,
  /// or `null` if the group hasn't ended yet.
  int? end;
}
