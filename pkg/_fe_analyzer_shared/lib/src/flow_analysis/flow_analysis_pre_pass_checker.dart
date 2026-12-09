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
/// checker collects a variable `v` as written after `C` if either:
///
/// - A write to `v` is visited after the visit of `C` ends (which is the point
///   at which `C` is created), unless collection for `C` is paused. Collection
///   for `C` is paused from the end of each arm of an exclusive group that
///   contains `C` (see [armBegin]) to the end of that group (see [groupEnd]),
///   since code in a later arm of the group can't execute if the arm
///   containing `C` executed.
///
/// - A write to `v` is visited anywhere in a loop that contains `C` (see
///   [potentialLoopBegin]), and `v` isn't declared inside that loop, since the
///   loop can execute its contents again after `C` is created. (Variables
///   declared inside the loop are fresh in each iteration.)
///
/// Variables written inside any closure are excluded from the comparison. Such
/// variables are "write captured", so flow analysis never promotes them inside
/// a closure; whether they're written after the closure doesn't matter.
///
/// [Info] is the type of the opaque value that identifies each closure (see
/// [closureBegin]). The checker never looks inside it; it only passes it back
/// to the callback given to [check], and reports it in any mismatches. Flow
/// analysis uses `FlowAnalysisPrePassNodeInfo`, so that the callback can look
/// up the pre-traversal's results; unit tests can use something simpler.
///
/// The checker is created by flow analysis when assertions are enabled, or
/// when [forceFlowAnalysisPrePassCheck] is `true`. Flow analysis requires the
/// two sets to be equal (see the `requireEquality` parameter of [check]).
/// This is deliberate: an extra variable (a precision bug) causes an
/// exception just like a missing one (a soundness bug), even when the
/// `closure-creation-order` experiment is disabled (and so `writtenAfter` is
/// unused), so that regressions in the pre-traversal are caught by the
/// SDK's tests, most of which run with the experiment disabled.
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

  /// Records that flow analysis has begun visiting a closure.
  ///
  /// [info] identifies the closure when the results are compared (see
  /// [check]). [description] and [offset] are only used in error messages.
  void closureBegin(Info info, {Object? description, int offset = 0}) {
    _openClosures.add(
      new _Closure(info: info, description: description, offset: offset),
    );
  }

  /// Records that flow analysis has finished visiting the innermost closure
  /// (which is the point at which it's considered to be created).
  void closureEnd() {
    _closures.add(_openClosures.removeLast());
  }

  /// Records that flow analysis has visited the declaration of [variable].
  void declare(PromotionKey variable) {
    _potentialLoops.lastOrNull?.declared.add(variable);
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
  /// written in the loop (except those declared inside it) is collected as
  /// written after every closure created in the loop.
  void potentialLoopEnd() {
    _PotentialLoop loop = _potentialLoops.removeLast();
    if (loop.isLoop) {
      for (int i = loop.firstClosureIndex; i < _closures.length; i++) {
        _Closure<Info> closure = _closures[i];
        for (var MapEntry(key: variable, value: offset)
            in loop.writes.entries) {
          if (!loop.declared.contains(variable)) {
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

  /// Records that flow analysis has visited a write to [variable].
  ///
  /// [offset] is only used in error messages.
  void write(PromotionKey variable, {int offset = 0}) {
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
    for (_Closure<Info> closure in _closures) {
      if (closure.pauseCount == 0) {
        closure.writtenAfter.putIfAbsent(variable, () => offset);
      }
    }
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

  new({required this.firstClosureIndex, required this.isLoop});
}
