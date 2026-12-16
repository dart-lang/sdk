// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../type_inference/promotion_key_store.dart';

/// Whether flow analysis should check `writtenAfter` against the visit order
/// even when assertions are disabled.
///
/// See [FlowAnalysisPrePassChecker].
const bool forceFlowAnalysisPrePassCheck = const bool.fromEnvironment(
  'fe_analyzer_shared.checkFlowAnalysisPrePass',
);

/// Debugging aid that independently collects, from the order in which flow
/// analysis visits the code, the set of variables that might be written after
/// each closure (as defined in `resources/type-system/flow-analysis.md` of
/// https://github.com/dart-lang/language/pull/4792) is created, so that it can
/// be compared with the set computed by the pre-traversal (see
/// `FlowAnalysisPrePass.writtenAfter`).
///
/// The pre-traversal computes `writtenAfter` from the order in which it visits
/// the code, but the language specification defines it in terms of the order
/// in which flow analysis visits the code. Keeping the two in sync is the
/// responsibility of each client of flow analysis. This class makes it
/// possible to detect places where they're out of sync.
///
/// To make the comparison meaningful, this class only uses the events reported
/// to it by flow analysis (which reflect the order in which flow analysis
/// visits the code); it never consults the data recorded by the pre-traversal.
///
/// The rule implemented by this class is as follows. For each closure `C`, the
/// checker collects a variable `v` as written after `C` if any of the
/// following holds:
///
/// - A write to `v` is visited after the visit of `C` ends (which is the point
///   at which `C` is created), unless collection for `C` is paused. Collection
///   for `C` is paused from the end of each arm of an exclusive group that
///   contains `C` (see [armBegin]) to the end of that group (see [groupEnd]),
///   since code in a later arm of the group can't execute if the arm
///   containing `C` executed. Also, if `v` is declared in `D` of a loop of the
///   form `for (D; E; U) S`, writes in `U` aren't collected unless `C` is in
///   `U` (see [forUpdatersBegin]).
///
/// - A write to `v` is visited anywhere in a loop that contains `C` (see
///   [potentialLoopBegin]), and `v` isn't declared inside that loop, since the
///   loop can execute its contents again after `C` is created. (Variables
///   declared inside the loop are fresh in each iteration.) This doesn't
///   apply if the loop has the form `for (D; E; U) S` and `v` is declared in
///   `D`, since each iteration has a fresh copy of `v` too.
///
/// - `C` is in `U` of a loop of the form `for (D; E; U) S`, `v` is declared in
///   `D`, and a write to `v` is visited in `E` or `S`, since `C` captures the
///   copy of `v` for the next iteration, which `E` and `S` operate on.
///
/// Variables written inside any closure are excluded from this comparison.
/// Such variables are "write captured", so flow analysis never promotes them
/// inside a closure; whether they're written after the closure doesn't matter.
///
/// The checker also independently computes, for each node whose visit is
/// reported to it (see [nodeBegin] and [closureBegin]), the sets of variables
/// that the pre-traversal records for the node in
/// `FlowAnalysisPrePassNodeInfo` (`read`, `written`, `readCaptured`, and
/// `captured`), and the same sets for the code as a whole (see
/// `FlowAnalysisPrePass.anywhere`), using the same rules as the pre-traversal,
/// so that they can be compared with the pre-traversal's results (see
/// [checkNodes]). (The checker also tracks the variables declared in each
/// node, since they're removed from the node's other sets, but it doesn't
/// compare them with the pre-traversal's `declared` sets; any difference that
/// matters shows up in the other sets.) Unlike `writtenAfter`, these sets don't
/// depend on the order in which the code is visited, only on which node each
/// event is inside. So this comparison detects events that the pre-traversal
/// records in the wrong node, or doesn't record at all, rather than ordering
/// problems.
///
/// [Info] is the type of the opaque value that identifies each node (see
/// [nodeEnd] and [closureBegin]). The checker never looks inside it; it only
/// passes it back to the callbacks given to [check] and [checkNodes], and
/// reports it in any mismatches. Flow analysis uses
/// `FlowAnalysisPrePassNodeInfo`, so that the callbacks can look up the
/// pre-traversal's results; unit tests can use something simpler.
///
/// The checker is created by flow analysis when assertions are enabled, or
/// when [forceFlowAnalysisPrePassCheck] is `true`. Flow analysis requires the
/// two sets to be equal (see the `requireEquality` parameter of [check]).
/// This is deliberate: an extra variable (a precision bug) causes an
/// exception just like a missing one (a soundness bug), even when the
/// experiments that use `writtenAfter` (`closure-creation-order` and
/// `closure-promotion-soundness`) are disabled, so that regressions in the
/// pre-traversal are caught by the SDK's tests, most of which run with the
/// experiments disabled.
class FlowAnalysisPrePassChecker<Info extends Object> {
  /// Every closure whose visit has ended, in the order in which their visits
  /// ended.
  final List<_Closure<Info>> _closures = [];

  /// The closures whose visit has begun but not yet ended, innermost last.
  final List<_Closure<Info>> _openClosures = [];

  /// Variables that have been written inside some closure.
  final Set<PromotionKey> _capturedWrites = {};

  /// The potential loops (see [potentialLoopBegin]) currently being visited,
  /// innermost last.
  final List<_PotentialLoop> _potentialLoops = [];

  /// The exclusive groups currently being visited, innermost last.
  final List<_Group<Info>> _groups = [];

  /// The arms of exclusive groups currently being visited, innermost last.
  final List<_Arm> _arms = [];

  /// The number of potential loops in [_potentialLoops] whose updaters are
  /// being visited (see [forUpdatersBegin]).
  int _loopsInUpdaters = 0;

  /// The sets of variables collected for the code as a whole (see
  /// [checkNodes]).
  final _VariableSets _anywhere = new _VariableSets();

  /// Every node (including closures) whose visit has ended, in the order in
  /// which their visits ended.
  final List<_Node<Info>> _endedNodes = [];

  /// The nodes (including closures) whose visit has begun but not yet ended,
  /// innermost last.
  final List<_Node<Info>> _openNodes = [];

  /// Records that flow analysis has begun visiting an arm of the innermost
  /// exclusive group.
  ///
  /// The arms of an exclusive group are pieces of code such that if one of
  /// them executes, none of the arms that follow it in the group can execute
  /// (for example, the "then" branch of an `if` statement, which precludes
  /// execution of the "else" branch).
  void armBegin() {
    assert(_groups.isNotEmpty, 'Arm outside of exclusive group');
    _arms.add(new _Arm(firstClosureIndex: _closures.length));
  }

  /// Records that flow analysis has finished visiting the innermost arm.
  ///
  /// Collection is paused, until the end of the innermost exclusive group (see
  /// [groupEnd]), for every closure whose visit ended inside the arm, since
  /// code in a later arm of the group can't execute if the arm containing the
  /// closure executed.
  void armEnd() {
    _Arm arm = _arms.removeLast();
    _Group<Info> group = _groups.last;
    for (int i = arm.firstClosureIndex; i < _closures.length; i++) {
      _Closure<Info> closure = _closures[i];
      closure.pauseCount++;
      group.pausedClosures.add(closure);
    }
  }

  /// For each closure, compares the set of variables that the checker
  /// collected as written after it with the set returned by [writtenAfter]
  /// (in practice, the pre-traversal's result), and returns a
  /// [WrittenAfterMismatch] for each closure where the two differ.
  ///
  /// A variable that was collected as written after a closure, but that isn't
  /// in the set returned by [writtenAfter], is always a mismatch (see
  /// [WrittenAfterMismatch.missing]). If [requireEquality] is `true`, the
  /// converse is a mismatch too (see [WrittenAfterMismatch.extra]).
  ///
  /// Variables written inside any closure are ignored.
  List<WrittenAfterMismatch<Info>> check(
    Set<PromotionKey> Function(Info) writtenAfter, {
    required bool requireEquality,
  }) {
    assert(_openClosures.isEmpty, 'Unterminated closure');
    assert(_potentialLoops.isEmpty, 'Unterminated potential loop');
    assert(_groups.isEmpty, 'Unterminated exclusive group');
    assert(_arms.isEmpty, 'Unterminated arm');
    List<WrittenAfterMismatch<Info>> result = [];
    for (_Closure<Info> closure in _closures) {
      Set<PromotionKey> expected = writtenAfter(closure.info);
      Map<PromotionKey, int> missing = {
        for (var MapEntry(key: variable, value: offset)
            in closure.writtenAfter.entries)
          if (!expected.contains(variable) &&
              !_capturedWrites.contains(variable))
            variable: offset,
      };
      Set<PromotionKey> extra = requireEquality
          ? {
              for (PromotionKey variable in expected)
                if (!closure.writtenAfter.containsKey(variable) &&
                    !_capturedWrites.contains(variable))
                  variable,
            }
          : const {};
      if (missing.isNotEmpty || extra.isNotEmpty) {
        result.add(
          new WrittenAfterMismatch._(
            info: closure.info,
            description: closure.description,
            offset: closure.offset,
            missing: missing,
            extra: extra,
          ),
        );
      }
    }
    return result;
  }

  /// For each node (including closures) whose visit has ended, and for the
  /// code as a whole, compares the sets of variables collected by the checker
  /// with the sets returned by [expected] (or given by [expectedAnywhere], for
  /// the code as a whole), and returns a [PrePassMismatch] for each set that
  /// differs.
  ///
  /// In practice, [expected] returns the sets recorded by the pre-traversal
  /// in the `FlowAnalysisPrePassNodeInfo` passed to [nodeEnd] or
  /// [closureBegin], and [expectedAnywhere] contains the sets in
  /// `FlowAnalysisPrePass.anywhere`.
  ///
  /// Differences in both directions are reported (see
  /// [PrePassMismatch.missing] and [PrePassMismatch.extra]); it's up to the
  /// caller to decide which of them matter.
  ///
  /// Throws a [StateError] if the visit of any node was reported more than
  /// once, since the results for the node would then be ambiguous.
  List<PrePassMismatch<Info>> checkNodes(
    NodeSets Function(Info) expected, {
    required NodeSets expectedAnywhere,
  }) {
    assert(_openNodes.isEmpty, 'Unterminated node');
    List<PrePassMismatch<Info>> result = [];
    void compare(
      _VariableSets actual,
      NodeSets expected, {
      required Info? info,
      required Object? description,
      required int offset,
      required String prefix,
    }) {
      for (var (property, actualSet, expectedSet) in [
        ('read', actual.read, expected.read),
        ('written', actual.written, expected.written),
        ('readCaptured', actual.readCaptured, expected.readCaptured),
        ('captured', actual.captured, expected.captured),
      ]) {
        Map<PromotionKey, int> missing = {
          for (var MapEntry(key: variable, value: offset) in actualSet.entries)
            if (!expectedSet.contains(variable)) variable: offset,
        };
        Set<PromotionKey> extra = {
          for (PromotionKey variable in expectedSet)
            if (!actualSet.containsKey(variable)) variable,
        };
        if (missing.isNotEmpty || extra.isNotEmpty) {
          result.add(
            new PrePassMismatch._(
              info: info,
              description: description,
              offset: offset,
              property: '$prefix$property',
              missing: missing,
              extra: extra,
            ),
          );
        }
      }
    }

    Set<Info> seen = new Set<Info>.identity();
    for (_Node<Info> node in _endedNodes) {
      if (!seen.add(node.info)) {
        throw new StateError(
          'Node visited more than once: offset ${node.offset} '
          '(${node.description})',
        );
      }
      compare(
        node,
        expected(node.info),
        info: node.info,
        description: node.description,
        offset: node.offset,
        prefix: '',
      );
    }
    compare(
      _anywhere,
      expectedAnywhere,
      info: null,
      description: null,
      offset: 0,
      prefix: 'anywhere.',
    );
    return result;
  }

  /// Records that flow analysis has begun visiting a closure (a function
  /// expression, local function, or late variable initializer).
  ///
  /// [info] identifies the closure when the results are compared (see
  /// [check] and [checkNodes]). [description] and [offset] are only used in
  /// error messages.
  ///
  /// A closure is also a node (see [nodeBegin]), but at the end of its visit,
  /// the variables it reads and writes are also recorded as captured by the
  /// enclosing node and the code as a whole (see [closureEnd]). Unlike other
  /// nodes, a closure is identified when its visit begins, since the
  /// `writtenAfter` check needs to know about it from then on.
  void closureBegin(Info info, {Object? description, int offset = 0}) {
    _openClosures.add(
      new _Closure(info: info, description: description, offset: offset),
    );
    _openNodes.add(
      new _Node(isClosure: true)
        ..identify(info: info, description: description, offset: offset),
    );
  }

  /// Records that flow analysis has finished visiting the innermost closure
  /// (which is the point at which it's considered to be created).
  ///
  /// In addition to what [nodeEnd] does for any node, the variables read by
  /// the closure (except those declared in it) are added to the
  /// `readCaptured` sets of the enclosing node and the code as a whole, and
  /// the variables written by it (except those declared in it) are added to
  /// their `captured` sets.
  void closureEnd() {
    _endNode(isClosure: true);
    _closures.add(_openClosures.removeLast());
  }

  /// Records that flow analysis has visited the declaration of [variable].
  void declare(PromotionKey variable) {
    _potentialLoops.lastOrNull?.declared.add(variable);
    _openNodes.lastOrNull?.declared.add(variable);
  }

  /// Records that flow analysis is about to visit the updaters `U` of a loop
  /// of the form `for (D; E; U) S`, which must be the innermost potential
  /// loop (see [potentialLoopBegin]), after visiting `E` and `S`.
  /// [headerVariables] are the variables declared in `D`.
  ///
  /// The language specification gives each iteration of such a loop a fresh
  /// copy of each variable declared in `D`, and creates the copy for the next
  /// iteration just before executing `U`. So:
  ///
  /// - A write to a header variable in `U` isn't collected for closures
  ///   created before `U` (in `D`, `E`, or `S`, or before the loop), since
  ///   they capture a different copy.
  ///
  /// - When the loop ends, writes to header variables in the loop aren't
  ///   collected for the closures in the loop just because they're in the
  ///   loop (see [potentialLoopEnd]), except that writes in `E` or `S` are
  ///   collected for the closures created in `U`, since those closures
  ///   capture the copy that `E` and `S` operate on in the next iteration.
  ///   (Writes in `U` that are visited after a closure in `U` are collected
  ///   in the usual way.)
  void forUpdatersBegin(Iterable<PromotionKey> headerVariables) {
    _PotentialLoop loop = _potentialLoops.last;
    assert(loop.headerVariables == null, 'forUpdatersBegin called twice');
    Set<PromotionKey> headerVariableSet = headerVariables.toSet();
    loop.headerVariables = headerVariableSet;
    loop.firstUpdaterClosureIndex = _closures.length;
    loop.headerVariablesWrittenBeforeUpdaters = {
      for (PromotionKey variable in headerVariableSet)
        if (loop.writes[variable] case int offset) variable: offset,
    };
    _loopsInUpdaters++;
  }

  /// Records that flow analysis has begun visiting an exclusive group (see
  /// [armBegin]).
  void groupBegin() {
    _groups.add(new _Group<Info>());
  }

  /// Records that flow analysis has finished visiting the innermost exclusive
  /// group, resuming collection for any closures for which it was paused by
  /// the end of one of the group's arms (see [armEnd]).
  void groupEnd() {
    for (_Closure<Info> closure in _groups.removeLast().pausedClosures) {
      closure.pauseCount--;
    }
  }

  /// Records that flow analysis has begun visiting a node other than a
  /// closure (see [closureBegin]), for which the sets of variables recorded
  /// by the pre-traversal should be checked (see [checkNodes]).
  ///
  /// The node is identified when its visit ends (see [nodeEnd]), since flow
  /// analysis doesn't always have access to the node when it begins (e.g. the
  /// body of a try statement).
  ///
  /// Each read, write, and declaration visited between this call and the
  /// matching call to [nodeEnd] (including those in nested nodes, unless the
  /// variable is declared in them) is collected in the node's sets.
  void nodeBegin() {
    _openNodes.add(new _Node(isClosure: false));
  }

  /// Records that flow analysis has finished visiting the innermost node,
  /// which must have been begun by [nodeBegin].
  ///
  /// [info] identifies the node when the results are compared (see
  /// [checkNodes]). [description] and [offset] are only used in error
  /// messages.
  ///
  /// The variables declared in the node are removed from its sets, and the
  /// remaining variables in its `read`, `written`, `readCaptured`, and
  /// `captured` sets are added to the corresponding sets of the enclosing
  /// node. (Declarations aren't passed along to the enclosing node, as in the
  /// pre-traversal.)
  void nodeEnd(Info info, {Object? description, int offset = 0}) {
    _endNode(isClosure: false)
        .identify(info: info, description: description, offset: offset);
  }

  /// Records that flow analysis has begun visiting a potential loop.
  ///
  /// A potential loop is a region of code that might execute more than once
  /// (the repeated part of a loop), or a switch statement. For a switch
  /// statement, it isn't known until the cases are visited whether the switch
  /// statement is actually a loop (it is if any of its cases is labeled, since
  /// a `continue` statement can then jump to the case). So the switch
  /// statement should be begun with [isLoop] set to `false`, and [markLoop]
  /// should be called if it turns out to be a loop.
  void potentialLoopBegin({required bool isLoop}) {
    _potentialLoops.add(
      new _PotentialLoop(firstClosureIndex: _closures.length, isLoop: isLoop),
    );
  }

  /// Records that flow analysis has finished visiting the innermost potential
  /// loop.
  ///
  /// If it's actually a loop (see [potentialLoopBegin]), every variable
  /// written in the loop (except those declared inside it, or in the header
  /// of a `for` loop; see [forUpdatersBegin]) is collected as written after
  /// every closure created in the loop.
  void potentialLoopEnd() {
    _PotentialLoop loop = _potentialLoops.removeLast();
    Set<PromotionKey>? headerVariables = loop.headerVariables;
    if (headerVariables != null) _loopsInUpdaters--;
    if (loop.isLoop) {
      for (int i = loop.firstClosureIndex; i < _closures.length; i++) {
        _Closure<Info> closure = _closures[i];
        for (var MapEntry(key: variable, value: offset)
            in loop.writes.entries) {
          if (!loop.declared.contains(variable) &&
              !(headerVariables?.contains(variable) ?? false)) {
            closure.writtenAfter.putIfAbsent(variable, () => offset);
          }
        }
        if (headerVariables != null && i >= loop.firstUpdaterClosureIndex) {
          // The closure is in the updaters, so it captures the copies of the
          // header variables for the next iteration, which are written by
          // any writes to them in the condition or body (see
          // [forUpdatersBegin]).
          for (var MapEntry(key: variable, value: offset)
              in loop.headerVariablesWrittenBeforeUpdaters.entries) {
            closure.writtenAfter.putIfAbsent(variable, () => offset);
          }
        }
      }
    }
    if (_potentialLoops.lastOrNull case _PotentialLoop enclosingLoop) {
      for (var MapEntry(key: variable, value: offset) in loop.writes.entries) {
        enclosingLoop.writes.putIfAbsent(variable, () => offset);
      }
      enclosingLoop.declared.addAll(loop.declared);
    }
  }

  /// Records that the innermost potential loop (see [potentialLoopBegin]) is
  /// actually a loop.
  void markLoop() {
    _potentialLoops.last.isLoop = true;
  }

  /// Records that flow analysis has visited a read of [variable].
  ///
  /// [offset] is only used in error messages.
  void read(PromotionKey variable, {int offset = 0}) {
    _record((sets) => sets.read, variable, offset);
  }

  /// Records that flow analysis has visited a write to [variable].
  ///
  /// [offset] is only used in error messages.
  void write(PromotionKey variable, {int offset = 0}) {
    _record((sets) => sets.written, variable, offset);
    if (_openClosures.isNotEmpty) {
      _capturedWrites.add(variable);
      // A variable written inside a closure is ignored by [check], so there's
      // no need to collect it as written after any closure. Returning early
      // avoids a cost proportional to the number of closures for every write
      // inside a closure (which would make test files, where most code is
      // inside `test(() { ... })` closures, quadratic).
      return;
    }
    // Only the innermost potential loop needs to record the write, since
    // [potentialLoopEnd] passes each loop's writes along to the enclosing loop.
    _potentialLoops.lastOrNull?.writes.putIfAbsent(variable, () => offset);
    // If the variable is declared in the header of a `for` loop whose updaters
    // are being visited, closures created before the updaters capture a
    // different copy of it (see [forUpdatersBegin]).
    int firstClosureIndex = 0;
    if (_loopsInUpdaters > 0) {
      for (int i = _potentialLoops.length - 1; i >= 0; i--) {
        _PotentialLoop loop = _potentialLoops[i];
        if (loop.headerVariables?.contains(variable) ?? false) {
          firstClosureIndex = loop.firstUpdaterClosureIndex;
          break;
        }
      }
    }
    for (int i = firstClosureIndex; i < _closures.length; i++) {
      _Closure<Info> closure = _closures[i];
      if (closure.pauseCount == 0) {
        closure.writtenAfter.putIfAbsent(variable, () => offset);
      }
    }
  }

  /// Ends the innermost node (see [nodeEnd] and [closureEnd]), and returns
  /// it.
  _Node<Info> _endNode({required bool isClosure}) {
    _Node<Info> node = _openNodes.removeLast();
    assert(
      node.isClosure == isClosure,
      isClosure
          ? 'closureEnd called for a node begun by nodeBegin'
          : 'nodeEnd called for a node begun by closureBegin',
    );
    for (PromotionKey variable in node.declared) {
      node.read.remove(variable);
      node.written.remove(variable);
      node.readCaptured.remove(variable);
      node.captured.remove(variable);
    }
    if (_openNodes.lastOrNull case _Node<Info> enclosing) {
      _addAll(enclosing.read, node.read);
      _addAll(enclosing.written, node.written);
      _addAll(enclosing.readCaptured, node.readCaptured);
      _addAll(enclosing.captured, node.captured);
      if (isClosure) {
        _addAll(enclosing.readCaptured, node.read);
        _addAll(enclosing.captured, node.written);
      }
    }
    if (isClosure) {
      _addAll(_anywhere.readCaptured, node.read);
      _addAll(_anywhere.captured, node.written);
    }
    _endedNodes.add(node);
    return node;
  }

  /// Adds [variable] to the set chosen by [select], in the innermost open
  /// node (if any) and in the sets for the code as a whole.
  ///
  /// [offset] is kept (for error messages) if the variable isn't already in
  /// the set.
  void _record(
    Map<PromotionKey, int> Function(_VariableSets) select,
    PromotionKey variable,
    int offset,
  ) {
    if (_openNodes.lastOrNull case _Node<Info> node) {
      select(node).putIfAbsent(variable, () => offset);
    }
    select(_anywhere).putIfAbsent(variable, () => offset);
  }

  /// Adds the entries of [source] to [target], keeping the existing offsets
  /// for variables that are already in [target].
  static void _addAll(
    Map<PromotionKey, int> target,
    Map<PromotionKey, int> source,
  ) {
    for (var MapEntry(key: variable, value: offset) in source.entries) {
      target.putIfAbsent(variable, () => offset);
    }
  }
}

/// The sets of variables that the pre-traversal records for a node (see
/// `FlowAnalysisPrePassNodeInfo`) or for the code as a whole (see
/// `FlowAnalysisPrePass.anywhere`), as compared by
/// [FlowAnalysisPrePassChecker.checkNodes].
typedef NodeSets = ({
  Set<PromotionKey> read,
  Set<PromotionKey> written,
  Set<PromotionKey> readCaptured,
  Set<PromotionKey> captured,
});

/// A set of variables for which [FlowAnalysisPrePassChecker.checkNodes] found
/// a mismatch.
class PrePassMismatch<Info extends Object> {
  /// The value passed to [FlowAnalysisPrePassChecker.nodeEnd] or
  /// [FlowAnalysisPrePassChecker.closureBegin] to identify the node, or `null`
  /// if the mismatch is in one of the sets for the code as a whole.
  final Info? info;

  /// The description passed to [FlowAnalysisPrePassChecker.nodeEnd] or
  /// [FlowAnalysisPrePassChecker.closureBegin].
  final Object? description;

  /// The offset passed to [FlowAnalysisPrePassChecker.nodeEnd] or
  /// [FlowAnalysisPrePassChecker.closureBegin].
  final int offset;

  /// The set that differs: `read`, `written`, `readCaptured`, or `captured`
  /// (see [NodeSets]), prefixed with `anywhere.` for the sets for the code as
  /// a whole.
  final String property;

  /// Variables that the checker collected in the set, but that the
  /// pre-traversal didn't record in it.
  ///
  /// Clients of the pre-traversal use these sets to decide where a variable
  /// might be read, written, or captured (e.g. to decide which promotions to
  /// discard), so a missing variable can cause an unsound result.
  ///
  /// Each variable is mapped to the offset of the first event that caused the
  /// checker to collect it.
  final Map<PromotionKey, int> missing;

  /// Variables that the pre-traversal recorded in the set, but that the
  /// checker didn't collect. This is a loss of precision.
  final Set<PromotionKey> extra;

  new _({
    required this.info,
    required this.description,
    required this.offset,
    required this.property,
    required this.missing,
    required this.extra,
  });

  /// Describes the mismatch in human-readable form, using [describeVariable]
  /// to describe each variable.
  String describe({required String Function(PromotionKey) describeVariable}) {
    StringBuffer buffer = new StringBuffer(
      info == null
          ? '$property disagrees with flow analysis:'
          : '$property disagrees with flow analysis for the node at offset '
                '$offset ($description):',
    );
    if (missing.isNotEmpty) {
      buffer.write('\n  missing (unsound): ');
      buffer.write(
        [
          for (var MapEntry(key: variable, value: offset) in missing.entries)
            '${describeVariable(variable)} (first visited at offset $offset)',
        ].join(', '),
      );
    }
    if (extra.isNotEmpty) {
      buffer.write('\n  extra (imprecise): ');
      buffer.write(extra.map(describeVariable).join(', '));
    }
    return buffer.toString();
  }
}

/// A closure for which [FlowAnalysisPrePassChecker.check] found a mismatch.
class WrittenAfterMismatch<Info extends Object> {
  /// The value passed to [FlowAnalysisPrePassChecker.closureBegin] to identify
  /// the closure.
  final Info info;

  /// The description passed to [FlowAnalysisPrePassChecker.closureBegin].
  final Object? description;

  /// The offset passed to [FlowAnalysisPrePassChecker.closureBegin].
  final int offset;

  /// Variables that the checker collected as written after the closure, but
  /// that the pre-traversal doesn't consider to be written after it. This is
  /// unsound, since flow analysis might fail to discard a promotion that the
  /// write invalidates.
  ///
  /// Each variable is mapped to the offset of the first write that caused the
  /// checker to collect it.
  final Map<PromotionKey, int> missing;

  /// Variables that the pre-traversal considers to be written after the
  /// closure, but that the checker didn't collect. This is a loss of
  /// precision.
  final Set<PromotionKey> extra;

  new _({
    required this.info,
    required this.description,
    required this.offset,
    required this.missing,
    required this.extra,
  });

  /// Describes the mismatch in human-readable form, using [describeVariable]
  /// to describe each variable.
  String describe({required String Function(PromotionKey) describeVariable}) {
    StringBuffer buffer = new StringBuffer(
      'writtenAfter disagrees with the visit order for the closure at offset '
      '$offset ($description):',
    );
    if (missing.isNotEmpty) {
      buffer.write('\n  missing (unsound): ');
      buffer.write(
        [
          for (var MapEntry(key: variable, value: offset) in missing.entries)
            '${describeVariable(variable)} (first write visited after '
                'creation: offset $offset)',
        ].join(', '),
      );
    }
    if (extra.isNotEmpty) {
      buffer.write('\n  extra (imprecise): ');
      buffer.write(extra.map(describeVariable).join(', '));
    }
    return buffer.toString();
  }
}

/// An arm of an exclusive group, as tracked by [FlowAnalysisPrePassChecker].
class _Arm {
  /// The index into [FlowAnalysisPrePassChecker._closures] of the first closure
  /// that might have been created inside this arm.
  final int firstClosureIndex;

  new({required this.firstClosureIndex});
}

/// A closure, as tracked by [FlowAnalysisPrePassChecker].
class _Closure<Info extends Object> {
  final Info info;

  final Object? description;

  final int offset;

  /// The variables collected so far as written after the closure, each mapped
  /// to the offset of the first write that caused it to be collected.
  final Map<PromotionKey, int> writtenAfter = {};

  /// The number of exclusive groups that currently pause collection for this
  /// closure (see [FlowAnalysisPrePassChecker.armEnd]). While this is nonzero,
  /// writes visited after the closure aren't collected.
  int pauseCount = 0;

  new({required this.info, required this.description, required this.offset});
}

/// An exclusive group, as tracked by [FlowAnalysisPrePassChecker].
class _Group<Info extends Object> {
  /// The closures for which collection was paused by the end of one of the
  /// group's arms.
  final List<_Closure<Info>> pausedClosures = [];
}

/// A node (see [FlowAnalysisPrePassChecker.nodeBegin] and
/// [FlowAnalysisPrePassChecker.closureBegin]), as tracked by
/// [FlowAnalysisPrePassChecker].
class _Node<Info extends Object> extends _VariableSets {
  /// Whether the node is a closure (begun by
  /// [FlowAnalysisPrePassChecker.closureBegin]).
  final bool isClosure;

  /// The variables declared in the node, which are removed from its other
  /// sets when the node ends. This set isn't compared with the pre-traversal's
  /// results (see [FlowAnalysisPrePassChecker.checkNodes]).
  final Set<PromotionKey> declared = {};

  /// The value identifying the node (see [identify]).
  late final Info info;

  /// The description of the node, for error messages (see [identify]).
  late final Object? description;

  /// The offset of the node, for error messages (see [identify]).
  late final int offset;

  new({required this.isClosure});

  /// Records the values identifying the node, which are passed to
  /// [FlowAnalysisPrePassChecker.closureBegin] for a closure, or to
  /// [FlowAnalysisPrePassChecker.nodeEnd] for any other node.
  void identify({
    required Info info,
    required Object? description,
    required int offset,
  }) {
    this.info = info;
    this.description = description;
    this.offset = offset;
  }
}

/// A potential loop (see [FlowAnalysisPrePassChecker.potentialLoopBegin]), as
/// tracked by [FlowAnalysisPrePassChecker].
class _PotentialLoop {
  /// The index into [FlowAnalysisPrePassChecker._closures] of the first closure
  /// that might have been created inside this potential loop.
  final int firstClosureIndex;

  /// The variables written inside the potential loop, each mapped to the
  /// offset of the first such write.
  final Map<PromotionKey, int> writes = {};

  /// The variables declared inside the potential loop.
  final Set<PromotionKey> declared = {};

  /// Whether this potential loop is known to actually be a loop (see
  /// [FlowAnalysisPrePassChecker.potentialLoopBegin]).
  bool isLoop;

  /// If this is a loop of the form `for (D; E; U) S`, and its updaters `U`
  /// are being visited (see [FlowAnalysisPrePassChecker.forUpdatersBegin]),
  /// the variables declared in `D`. Otherwise `null`.
  Set<PromotionKey>? headerVariables;

  /// If [headerVariables] is non-null, the index into
  /// [FlowAnalysisPrePassChecker._closures] of the first closure that might
  /// have been created inside `U`.
  int firstUpdaterClosureIndex = 0;

  /// If [headerVariables] is non-null, the variables in [headerVariables]
  /// that were written in `E` or `S`, each mapped to the offset of the first
  /// such write.
  Map<PromotionKey, int> headerVariablesWrittenBeforeUpdaters = const {};

  new({required this.firstClosureIndex, required this.isLoop});
}

/// The sets of variables collected by [FlowAnalysisPrePassChecker] for a node
/// or for the code as a whole (see [NodeSets]).
///
/// Each variable is mapped to the offset of the first event that caused it to
/// be collected (for error messages).
class _VariableSets {
  final Map<PromotionKey, int> read = {};

  final Map<PromotionKey, int> written = {};

  final Map<PromotionKey, int> readCaptured = {};

  final Map<PromotionKey, int> captured = {};
}
