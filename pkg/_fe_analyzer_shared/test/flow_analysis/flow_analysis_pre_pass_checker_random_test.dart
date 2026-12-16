// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Differential test of `FlowAnalysisPrePassChecker` against
// `FlowAnalysisPrePass`.
//
// The checker is supposed to compute the same results as the pre-pass (the
// per-node `read`, `written`, `readCaptured`, and `captured` sets, the same
// sets for the code as a whole, and `writtenAfter` for each closure), using
// the same rules, but independently. Its unit tests check it against
// hand-written expectations; this test checks it against the pre-pass itself,
// by generating random trees of events, sending the same events to both, and
// checking that the checker reports no mismatches.
//
// The trees model the constructs that both classes understand: nodes (plain
// nodes and loops), switch statements (whose cases are the arms of an
// exclusive group, inside a potential loop that turns out to be a loop if
// any case is labeled), `for` loops of the form `for (D; E; U) S` (whose
// header variables, declared in `D`, get special treatment), closures,
// exclusive groups (with arms, and code outside the arms), and variable
// declarations, reads, and writes. Variables are only read and written where
// they're in scope, and each is declared once, as in valid code.
//
// The events are sent to the checker in the order in which flow analysis
// visits the code, which for a `for` loop is `D`, `E`, `S`, `U`. The pre-pass
// allows the updaters `U` to be visited before `S` (as the CFE does), so for
// each `for` loop, the events are sent to the pre-pass in one of the two
// orders, chosen at random.
//
// Pre-pass features that have no direct checker equivalent aren't modeled
// (e.g. `recordImplicitLoopWrite`, which flow analysis accounts for when it
// compares the results; `reserveWriteCount` and deferred function literal
// arguments, which keep the pre-pass's order of events consistent with flow
// analysis's visit order; and `discardNode`, `moveDeclarationIntoCurrentNode`,
// `popNode`, and `pushNode`, which accommodate the order in which clients
// build their pre-pass data).
//
// Each tree is generated from a seed. If the checker disagrees with the
// pre-pass, or either of them throws an exception, the failure message
// includes the seed and the tree. To check only one seed, pass
// `-Dseed=<seed>` to the VM (e.g. `dart -Dseed=42 <this file>`). To check a
// different number of trees, pass `-DnumTrees=<number>`.

import 'dart:math';

import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass.dart';
import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass_checker.dart';
import 'package:_fe_analyzer_shared/src/type_inference/promotion_key_store.dart';
import 'package:test/test.dart';

/// The number of random trees to check (see the comment at the top of the
/// file).
const int _numTrees = int.fromEnvironment('numTrees', defaultValue: 3000);

/// The only seed to check, or `null` to check [_numTrees] seeds (see the
/// comment at the top of the file).
const int? _onlySeed = bool.hasEnvironment('seed')
    ? int.fromEnvironment('seed')
    : null;

/// The results of sending the events for each random tree to the pre-pass
/// and the checker.
///
/// This is computed lazily, and shared by all the tests, so that the trees
/// are only generated and replayed once.
final List<_Run> _runs = [
  if (_onlySeed case int seed)
    new _Run(seed)
  else
    for (int seed = 0; seed < _numTrees; seed++) new _Run(seed),
];

main() {
  test('checker agrees with the pre-pass on random trees', () {
    for (_Run run in _runs) {
      run.expectNoMismatches();
    }
  });

  group('generator sanity checks:', skip: _onlySeed != null, () {
    // These make sure that the generated trees actually exercise the
    // interesting features, so that the differential test isn't vacuous.
    // Runs that threw an exception are reported by the test above.
    Iterable<_Run> successfulRuns() => _runs.where((run) => run.error == null);

    int count(bool Function(_Item) predicate) => successfulRuns()
        .map((run) => run.tree.allItems.where(predicate).length)
        .fold(0, (a, b) => a + b);

    test('plain nodes', () {
      expect(
        count((item) => item is _NodeItem && item.kind == _NodeKind.plain),
        greaterThan(0),
      );
    });

    test('loops', () {
      expect(
        count((item) => item is _NodeItem && item.kind == _NodeKind.loop),
        greaterThan(0),
      );
    });

    test('switch statements that are loops', () {
      expect(
        count((item) => item is _SwitchItem && item.isLoop),
        greaterThan(0),
      );
    });

    test('switch statements that are not loops', () {
      expect(
        count((item) => item is _SwitchItem && !item.isLoop),
        greaterThan(0),
      );
    });

    test('closures paused at the end of a switch statement that is a loop', () {
      // A closure in an arm other than the last is still paused when the
      // potential loop ends (see
      // `FlowAnalysisPrePassChecker.potentialLoopEnd`), since the group ends
      // after it.
      expect(
        count(
          (item) =>
              item is _SwitchItem &&
              item.isLoop &&
              item.cases
                  .take(item.cases.length - 1)
                  .any(
                    (case_) => case_.arm.children.any(
                      (inner) => inner is _ClosureItem,
                    ),
                  ),
        ),
        greaterThan(0),
      );
    });

    test('closures', () {
      expect(count((item) => item is _ClosureItem), greaterThan(0));
    });

    test('closures nested in closures', () {
      expect(
        count(
          (item) =>
              item is _ClosureItem &&
              item.body.allItems.any((inner) => inner is _ClosureItem),
        ),
        greaterThan(0),
      );
    });

    test('exclusive groups with code after an arm, outside the arms', () {
      expect(
        count(
          (item) =>
              item is _GroupItem &&
              item.parts
                  .skipWhile((part) => part is! _ArmItem)
                  .any((part) => part is! _ArmItem),
        ),
        greaterThan(0),
      );
    });

    test('closures in arms', () {
      expect(
        count(
          (item) =>
              item is _ArmItem &&
              item.body.allItems.any((inner) => inner is _ClosureItem),
        ),
        greaterThan(0),
      );
    });

    test('for loops', () {
      expect(count((item) => item is _ForLoopItem), greaterThan(0));
    });

    test('for loops whose updaters the pre-pass visits first', () {
      expect(
        count((item) => item is _ForLoopItem && item.updatersFirst),
        greaterThan(0),
      );
    });

    test('for loops with closures in the updaters', () {
      expect(
        count(
          (item) =>
              item is _ForLoopItem &&
              item.updaters.allItems.any((inner) => inner is _ClosureItem),
        ),
        greaterThan(0),
      );
    });

    test('for loops whose header variables are written', () {
      expect(
        count(
          (item) =>
              item is _ForLoopItem &&
              item.children.any(
                (inner) =>
                    inner is _WriteItem &&
                    item.headerVariables.contains(inner.variable),
              ),
        ),
        greaterThan(0),
      );
    });

    test('non-trivial writtenAfter sets', () {
      // Variables written inside a closure are excluded from the `writtenAfter`
      // comparison (see `FlowAnalysisPrePassChecker.check`), so make sure that
      // plenty of trees have a closure with a `writtenAfter` set that is
      // non-empty even after excluding them. (At the time of writing, about
      // 35% of the trees do.)
      expect(
        successfulRuns().where((run) => run.hasNonTrivialWrittenAfter).length,
        greaterThan(successfulRuns().length ~/ 4),
      );
    });

    test('writtenAfter sets that depend on the loop rule', () {
      // A closure created in a loop has every variable written in the loop
      // (and declared outside it) in its `writtenAfter` set, even if the only
      // writes come before the closure. The checker and the pre-pass
      // implement this rule separately, so make sure that plenty of trees
      // depend on it. (At the time of writing, about 7% of the trees do.)
      expect(
        successfulRuns().where((run) => run.dependsOnLoopRule).length,
        greaterThan(successfulRuns().length ~/ 20),
      );
    });
  });
}

/// An arm of an exclusive group.
class _ArmItem extends _Item {
  final _Block body;

  new(this.body);

  @override
  Iterable<_Item> get children => body.allItems;

  @override
  List<String> toLines() => ['arm {', ...body.indentedLines(), '}'];
}

/// A sequence of items, which forms a scope for variable declarations.
class _Block {
  final List<_Item> items;

  new(this.items);

  /// All the items in the block, including nested ones, in visit order (each
  /// item before the items nested inside it).
  Iterable<_Item> get allItems sync* {
    for (_Item item in items) {
      yield item;
      yield* item.children;
    }
  }

  List<String> indentedLines() => [
    for (_Item item in items)
      for (String line in item.toLines()) '  $line',
  ];

  List<String> toLines() => [for (_Item item in items) ...item.toLines()];
}

/// A closure (e.g. a function expression).
class _ClosureItem extends _Item {
  final int id;

  final _Block body;

  new(this.id, this.body);

  @override
  Iterable<_Item> get children => body.allItems;

  @override
  List<String> toLines() => ['closure $id {', ...body.indentedLines(), '}'];

  @override
  String toString() => 'closure $id';
}

/// The declaration of a variable.
class _DeclareItem extends _Item {
  final String variable;

  new(this.variable);

  @override
  List<String> toLines() => ['var $variable;'];
}

/// A loop of the form `for (D; E; U) S`.
class _ForLoopItem extends _Item {
  final int id;

  /// The items in `D`, which are visited before the loop node begins. The
  /// variables declared directly in `D` are the loop's header variables.
  final List<_Item> header;

  /// The condition `E`.
  final _Block condition;

  /// The body `S`.
  final _Block body;

  /// The updaters `U`.
  final _Block updaters;

  /// Whether the events for the updaters are sent to the pre-pass before
  /// those for the body (as the CFE does), rather than after (as flow
  /// analysis visits them).
  final bool updatersFirst;

  new(
    this.id,
    this.header,
    this.condition,
    this.body,
    this.updaters, {
    required this.updatersFirst,
  });

  @override
  Iterable<_Item> get children sync* {
    for (_Item item in header) {
      yield item;
      yield* item.children;
    }
    yield* condition.allItems;
    yield* body.allItems;
    yield* updaters.allItems;
  }

  /// The variables declared directly in `D`.
  List<String> get headerVariables => [
    for (_Item item in header)
      if (item is _DeclareItem) item.variable,
  ];

  @override
  List<String> toLines() => [
    'for $id${updatersFirst ? ' (pre-pass visits U before S)' : ''} {',
    '  D:',
    for (_Item item in header)
      for (String line in item.toLines()) '    $line',
    '  E:',
    for (String line in condition.indentedLines()) '  $line',
    '  S:',
    for (String line in body.indentedLines()) '  $line',
    '  U:',
    for (String line in updaters.indentedLines()) '  $line',
    '}',
  ];

  @override
  String toString() => 'for $id';
}

/// Generates random trees.
class _Generator {
  final Random _random;

  /// The variables in scope, one list per enclosing block, innermost last.
  final List<List<String>> _scopes = [];

  int _nextVariable = 0;

  int _nextNodeId = 0;

  /// The number of items generated so far, to keep trees from growing too
  /// large.
  int _size = 0;

  /// The index into [_scopes] of the first scope inside the innermost
  /// enclosing closure, or `null` if not inside a closure.
  int? _closureScopeStart;

  /// The maximum number of items in a tree.
  final int _maxSize;

  new(this._random) : _maxSize = 10 + _random.nextInt(70);

  _Block generate() => _block(depth: 0);

  bool get _hasVariables => _scopes.any((scope) => scope.isNotEmpty);

  _Block _block({required int depth}) {
    _scopes.add([]);
    List<_Item> items = [];
    int length = depth == 0 ? 5 + _random.nextInt(15) : _random.nextInt(5);
    for (int i = 0; i < length && _size < _maxSize; i++) {
      items.add(_item(depth: depth));
    }
    _scopes.removeLast();
    return new _Block(items);
  }

  _ClosureItem _closure({required int depth}) {
    int id = _nextNodeId++;
    int? previousClosureScopeStart = _closureScopeStart;
    _closureScopeStart = _scopes.length;
    // Usually start with a local variable declaration, so that writes inside
    // the closure have a local variable to pick (see [_pickWrittenVariable]).
    _scopes.add([]);
    List<_Item> items = [];
    if (_random.nextInt(4) != 0) {
      _size++;
      String variable = 'v${_nextVariable++}';
      _scopes.last.add(variable);
      items.add(new _DeclareItem(variable));
    }
    items.addAll(_block(depth: depth + 1).items);
    _scopes.removeLast();
    _closureScopeStart = previousClosureScopeStart;
    return new _ClosureItem(id, new _Block(items));
  }

  _ForLoopItem _forLoop({required int depth}) {
    int id = _nextNodeId++;
    // The header variables are in scope in the whole loop.
    _scopes.add([]);
    List<_Item> header = [];
    int numHeaderVariables = 1 + _random.nextInt(2);
    for (int i = 0; i < numHeaderVariables; i++) {
      _size++;
      String variable = 'v${_nextVariable++}';
      _scopes.last.add(variable);
      header.add(new _DeclareItem(variable));
    }
    if (_random.nextInt(3) == 0 && _size < _maxSize) {
      // Something else in `D` (e.g. a closure in an initializer).
      header.add(_item(depth: depth + 1));
    }
    _Block condition = _block(depth: depth + 1);
    _Block body = _block(depth: depth + 1);
    _Block updaters = _block(depth: depth + 1);
    _scopes.removeLast();
    return new _ForLoopItem(
      id,
      header,
      condition,
      body,
      updaters,
      updatersFirst: _random.nextBool(),
    );
  }

  _GroupItem _group({required int depth}) {
    // Variables declared in code outside the arms (e.g. the pattern of an
    // if-case statement) are in scope in the rest of the group, but not after
    // it.
    _scopes.add([]);
    List<_Item> parts = [];
    int numParts = 1 + _random.nextInt(4);
    for (int i = 0; i < numParts && _size < _maxSize; i++) {
      if (_random.nextInt(4) == 0) {
        // Code outside any arm (e.g. a switch case guard).
        parts.add(_item(depth: depth + 1));
      } else {
        _size++;
        parts.add(new _ArmItem(_block(depth: depth + 1)));
      }
    }
    _scopes.removeLast();
    return new _GroupItem(parts);
  }

  _Item _item({required int depth}) {
    _size++;
    // Compound items are only allowed up to a limited depth.
    bool allowCompound = depth < 5;
    // A declaration is generated if no variables are in scope; otherwise, one
    // in 12 items (or one in 6, if compound items aren't allowed) is a
    // declaration.
    int choice = _random.nextInt(allowCompound ? 12 : 6);
    if (!_hasVariables || choice == 0) {
      String variable = 'v${_nextVariable++}';
      _scopes.last.add(variable);
      return new _DeclareItem(variable);
    }
    switch (choice) {
      case 1:
      case 2:
        return new _ReadItem(_pickVariable());
      case 3:
      case 4:
      case 5:
        return new _WriteItem(_pickWrittenVariable());
      case 6:
        return _node(depth: depth);
      case 7:
      case 8:
        return _closure(depth: depth);
      case 9:
        return _switch(depth: depth);
      case 10:
        return _forLoop(depth: depth);
      default:
        return _group(depth: depth);
    }
  }

  _NodeItem _node({required int depth}) {
    _NodeKind kind = _NodeKind.values[_random.nextInt(_NodeKind.values.length)];
    int id = _nextNodeId++;
    return new _NodeItem(id, _block(depth: depth + 1), kind: kind);
  }

  String _pickVariable() {
    List<String> candidates = [for (List<String> scope in _scopes) ...scope];
    return candidates[_random.nextInt(candidates.length)];
  }

  /// Picks a variable to write.
  ///
  /// Inside a closure, this usually picks a variable declared inside the
  /// closure (if there is one). A variable that's written inside any closure
  /// is excluded from the `writtenAfter` comparison (see
  /// `FlowAnalysisPrePassChecker.check`), so if writes inside closures picked
  /// from all the variables in scope, most variables would be excluded.
  String _pickWrittenVariable() {
    if (_closureScopeStart case int start when _random.nextInt(4) != 0) {
      List<String> candidates = [
        for (List<String> scope in _scopes.skip(start)) ...scope,
      ];
      if (candidates.isNotEmpty) {
        return candidates[_random.nextInt(candidates.length)];
      }
    }
    return _pickVariable();
  }

  _SwitchItem _switch({required int depth}) {
    int id = _nextNodeId++;
    List<_SwitchCase> cases = [];
    int numCases = 1 + _random.nextInt(3);
    for (int i = 0; i < numCases && _size < _maxSize; i++) {
      // Variables declared in a case's head (e.g. pattern variables) are in
      // scope in its body, but not in later cases.
      _scopes.add([]);
      List<_Item> head = [];
      for (int j = _random.nextInt(3); j > 0 && _size < _maxSize; j--) {
        head.add(_item(depth: depth + 1));
      }
      _size++;
      _ArmItem arm = new _ArmItem(_block(depth: depth + 1));
      _scopes.removeLast();
      cases.add(new _SwitchCase(head, arm, isLabeled: _random.nextInt(4) == 0));
    }
    return new _SwitchItem(id, cases);
  }
}

/// An exclusive group (e.g. an if statement), consisting of arms and code
/// outside of any arm.
class _GroupItem extends _Item {
  final List<_Item> parts;

  new(this.parts);

  @override
  Iterable<_Item> get children sync* {
    for (_Item part in parts) {
      yield part;
      yield* part.children;
    }
  }

  @override
  List<String> toLines() => [
    'group {',
    for (_Item part in parts)
      for (String line in part.toLines()) '  $line',
    '}',
  ];
}

/// An item in a tree of events.
sealed class _Item {
  /// The items nested inside this one, in visit order.
  Iterable<_Item> get children => const [];

  /// Describes the item as pseudo-code.
  List<String> toLines();
}

/// A node other than a closure or a switch statement (e.g. a loop, or the
/// body of a try statement).
class _NodeItem extends _Item {
  final int id;

  final _Block body;

  final _NodeKind kind;

  new(this.id, this.body, {required this.kind});

  @override
  Iterable<_Item> get children => body.allItems;

  @override
  List<String> toLines() => ['$this {', ...body.indentedLines(), '}'];

  @override
  String toString() => '${kind.name} $id';
}

/// The kinds of [_NodeItem].
enum _NodeKind {
  /// A node that isn't a loop (e.g. the body of a try statement).
  plain,

  /// A loop.
  loop,
}

/// A read of a variable.
class _ReadItem extends _Item {
  final String variable;

  new(this.variable);

  @override
  List<String> toLines() => ['read $variable;'];
}

/// Sends the events for a tree to either a [FlowAnalysisPrePass] or a
/// [FlowAnalysisPrePassChecker] (whichever is non-null), the way their clients
/// would.
///
/// The two are sent their events in separate passes, since the order of the
/// events for a `for` loop can differ (see [_ForLoopItem.updatersFirst]).
class _Replayer {
  final FlowAnalysisPrePass<_Item, String>? prePass;

  final FlowAnalysisPrePassChecker<_Item>? checker;

  /// Assigns the keys that identify variables to the checker. This must be
  /// the pre-pass's key store, so that the two use the same keys.
  final PromotionKeyStore<String> keys;

  new checker(FlowAnalysisPrePassChecker<_Item> this.checker, this.keys)
    : prePass = null;

  new prePass(FlowAnalysisPrePass<_Item, String> this.prePass)
    : checker = null,
      keys = prePass.promotionKeyStore;

  void block(_Block block) {
    for (_Item item in block.items) {
      this.item(item);
    }
  }

  void item(_Item item) {
    switch (item) {
      case _DeclareItem(:String variable):
        prePass?.declare(variable);
        checker?.declare(keys.keyForVariable(variable));
      case _ReadItem(:String variable):
        prePass?.read(variable);
        checker?.read(keys.keyForVariable(variable));
      case _WriteItem(:String variable):
        prePass?.write(variable);
        checker?.write(keys.keyForVariable(variable));
      case _NodeItem(:_Block body, :_NodeKind kind):
        prePass?.beginNode();
        checker?.nodeBegin();
        if (kind == _NodeKind.loop) checker?.potentialLoopBegin(isLoop: true);
        block(body);
        if (kind == _NodeKind.loop) checker?.potentialLoopEnd();
        checker?.nodeEnd(item, description: item);
        prePass?.endNode(item, isLoop: kind == _NodeKind.loop);
      case _SwitchItem(:List<_SwitchCase> cases):
        prePass?.beginNode();
        checker?.nodeBegin();
        prePass?.beginExclusiveGroup();
        // Flow analysis begins the potential loop inside the group, and ends
        // it before the group (see `FlowAnalysis.switch_scrutineeEnd` and
        // `FlowAnalysis.switch_end`). Whether it's a loop is only known when
        // a labeled case is reached (see
        // `FlowAnalysis.switch_endAlternatives`).
        checker?.groupBegin();
        checker?.potentialLoopBegin(isLoop: false);
        for (_SwitchCase case_ in cases) {
          for (_Item headItem in case_.head) {
            this.item(headItem);
          }
          if (case_.isLabeled) checker?.markLoop();
          this.item(case_.arm);
        }
        checker?.potentialLoopEnd();
        checker?.groupEnd();
        prePass?.endExclusiveGroup();
        checker?.nodeEnd(item, description: item);
        prePass?.endNode(item, isLoop: item.isLoop);
      case _ForLoopItem(
        :List<_Item> header,
        :_Block condition,
        :_Block body,
        :_Block updaters,
        :bool updatersFirst,
      ):
        for (_Item headerItem in header) {
          this.item(headerItem);
        }
        if (prePass case var prePass?) {
          prePass.beginNode();
          block(condition);
          void visitUpdaters() {
            prePass.beginForLoopUpdaters();
            block(updaters);
            prePass.endForLoopUpdaters();
          }

          if (updatersFirst) visitUpdaters();
          block(body);
          if (!updatersFirst) visitUpdaters();
          prePass.endNode(item, isLoop: true);
          prePass.recordForLoopHeaderVariables(
            prePass.getInfoForNode(item),
            item.headerVariables,
          );
        }
        if (checker case var checker?) {
          // Flow analysis visits the condition, then the body, then the
          // updaters.
          checker.potentialLoopBegin(isLoop: true);
          checker.nodeBegin();
          block(condition);
          block(body);
          checker.forUpdatersBegin([
            for (String variable in item.headerVariables)
              keys.keyForVariable(variable),
          ]);
          block(updaters);
          checker.nodeEnd(item, description: item);
          checker.potentialLoopEnd();
        }
      case _ClosureItem(:_Block body):
        prePass?.beginNode();
        checker?.closureBegin(item, description: item);
        block(body);
        checker?.closureEnd();
        prePass?.endNode(item, isClosureOrLateVariableInitializer: true);
      case _GroupItem(:List<_Item> parts):
        prePass?.beginExclusiveGroup();
        checker?.groupBegin();
        for (_Item part in parts) {
          this.item(part);
        }
        checker?.groupEnd();
        prePass?.endExclusiveGroup();
      case _ArmItem(:_Block body):
        prePass?.beginArm();
        checker?.armBegin();
        block(body);
        checker?.armEnd();
        prePass?.endArm();
    }
  }
}

/// The result of generating the tree for a seed, and sending its events to a
/// [FlowAnalysisPrePass] and a [FlowAnalysisPrePassChecker].
class _Run {
  final int seed;

  /// The generated tree, or `null` if generating it threw an exception.
  _Block? _tree;

  /// The exception thrown while generating the tree or sending its events, if
  /// any.
  Object? error;

  /// The stack trace for [error].
  StackTrace? stackTrace;

  final FlowAnalysisPrePass<_Item, String> prePass =
      new FlowAnalysisPrePass<_Item, String>();

  final FlowAnalysisPrePassChecker<_Item> checker =
      new FlowAnalysisPrePassChecker<_Item>();

  new(this.seed) {
    // Exceptions are caught here, and reported by [expectNoMismatches], so
    // that the seed and the tree can be reported along with them.
    try {
      _Block tree = _tree = new _Generator(new Random(seed)).generate();
      new _Replayer.prePass(prePass).block(tree);
      prePass.finish();
      new _Replayer.checker(checker, prePass.promotionKeyStore).block(tree);
    } catch (e, stackTrace) {
      error = e;
      this.stackTrace = stackTrace;
    }
  }

  /// Whether the `writtenAfter` set of some closure in the tree contains a
  /// variable (other than those ignored by `FlowAnalysisPrePassChecker.check`)
  /// that isn't written anywhere after the closure, so it can only be there
  /// because of the loop rule.
  bool get dependsOnLoopRule {
    Set<PromotionKey> writtenInClosures = _writtenInClosures;
    List<_Item> items = tree.allItems.toList();
    for (var (int i, _Item item) in items.indexed) {
      if (item is! _ClosureItem) continue;
      Set<PromotionKey> writtenLater = {
        for (_Item later in items.skip(i + 1 + item.children.length))
          if (later is _WriteItem)
            prePass.promotionKeyStore.keyForVariable(later.variable),
      };
      if (prePass
          .writtenAfter(prePass.getInfoForNode(item))
          .difference(writtenInClosures)
          .difference(writtenLater)
          .isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  /// Whether some closure in the tree has a `writtenAfter` set that is
  /// non-empty even after excluding the variables written inside any closure
  /// (including variables declared inside the closure that writes them),
  /// since `FlowAnalysisPrePassChecker.check` ignores those.
  bool get hasNonTrivialWrittenAfter {
    Set<PromotionKey> writtenInClosures = _writtenInClosures;
    return tree.allItems.any(
      (item) =>
          item is _ClosureItem &&
          prePass
              .writtenAfter(prePass.getInfoForNode(item))
              .difference(writtenInClosures)
              .isNotEmpty,
    );
  }

  /// The generated tree. Only valid if [error] is `null`.
  _Block get tree => _tree!;

  /// The variables written inside any closure, which
  /// `FlowAnalysisPrePassChecker.check` ignores.
  Set<PromotionKey> get _writtenInClosures => {
    for (_Item item in tree.allItems)
      if (item is _ClosureItem)
        for (_Item inner in item.body.allItems)
          if (inner is _WriteItem)
            prePass.promotionKeyStore.keyForVariable(inner.variable),
  };

  /// Checks that no exception was thrown, and that the checker reports no
  /// mismatches.
  void expectNoMismatches() {
    if (error != null) {
      _fail('an exception was thrown.', 'Exception: $error\n$stackTrace');
    }
    NodeSets nodeSets(FlowAnalysisPrePassNodeInfo info) => (
      read: info.read,
      written: info.written,
      readCaptured: info.readCaptured,
      captured: info.captured,
    );
    String describeVariable(PromotionKey key) =>
        prePass.promotionKeyStore.variableForKey(key)!;
    List<String> mismatches;
    try {
      mismatches = [
        for (WrittenAfterMismatch<_Item> mismatch in checker.check(
          (closure) => prePass.writtenAfter(prePass.getInfoForNode(closure)),
          requireEquality: true,
        ))
          mismatch.describe(describeVariable: describeVariable),
        for (PrePassMismatch<_Item> mismatch in checker.checkNodes(
          (node) => nodeSets(prePass.getInfoForNode(node)),
          expectedAnywhere: nodeSets(prePass.anywhere),
        ))
          mismatch.describe(describeVariable: describeVariable),
      ];
    } catch (e, stackTrace) {
      _fail(
        'an exception was thrown while comparing the results.',
        'Exception: $e\n$stackTrace',
      );
    }
    if (mismatches.isNotEmpty) {
      _fail(
        'the checker disagrees with the pre-pass.',
        'Mismatches:\n${mismatches.join('\n')}',
      );
    }
  }

  /// Fails the test, reporting the seed and the tree, along with [summary]
  /// and [details].
  Never _fail(String summary, String details) {
    String treeText = switch (_tree) {
      _Block tree => tree.toLines().map((line) => '  $line').join('\n'),
      null => '  (not generated)',
    };
    fail('Seed $seed: $summary\nTree:\n$treeText\n$details');
  }
}

/// A case of a [_SwitchItem].
class _SwitchCase {
  /// The code before the case's body (e.g. its pattern and guard). It isn't
  /// part of [arm], since it executes even if the case doesn't match.
  final List<_Item> head;

  /// The case's body.
  final _ArmItem arm;

  /// Whether the case is labeled, which makes the switch statement a loop
  /// (since a `continue` statement can jump to the case).
  final bool isLabeled;

  new(this.head, this.arm, {required this.isLabeled});
}

/// A switch statement.
///
/// Its cases are the arms of an exclusive group, inside a potential loop that
/// turns out to be a loop if any case is labeled.
class _SwitchItem extends _Item {
  final int id;

  final List<_SwitchCase> cases;

  new(this.id, this.cases);

  @override
  Iterable<_Item> get children sync* {
    for (_SwitchCase case_ in cases) {
      for (_Item item in case_.head) {
        yield item;
        yield* item.children;
      }
      yield case_.arm;
      yield* case_.arm.children;
    }
  }

  /// Whether the switch statement is a loop.
  bool get isLoop => cases.any((case_) => case_.isLabeled);

  @override
  List<String> toLines() => [
    '$this {',
    for (_SwitchCase case_ in cases) ...[
      case_.isLabeled ? '  labeled case:' : '  case:',
      for (_Item item in case_.head)
        for (String line in item.toLines()) '    $line',
      for (String line in case_.arm.toLines()) '    $line',
    ],
    '}',
  ];

  @override
  String toString() => 'switch $id';
}

/// A write to a variable.
class _WriteItem extends _Item {
  final String variable;

  new(this.variable);

  @override
  List<String> toLines() => ['write $variable;'];
}
