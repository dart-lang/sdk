// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass_checker.dart';
import 'package:_fe_analyzer_shared/src/type_inference/promotion_key_store.dart';
import 'package:test/test.dart';

main() {
  late FlowAnalysisPrePassChecker<String> checker;
  var x = PromotionKey(0);
  var y = PromotionKey(1);
  var z = PromotionKey(2);

  setUp(() {
    checker = FlowAnalysisPrePassChecker<String>();
  });

  /// Creates a closure called [name], whose body is [body].
  void closure(String name, {void Function()? body, int offset = 0}) {
    checker.closureBegin(name, offset: offset);
    body?.call();
    checker.closureEnd();
  }

  /// Returns the variables that the checker considers to be written after each
  /// closure, by checking against an empty `writtenAfter` set. Only closures
  /// with a non-empty set are included.
  Map<String, Set<PromotionKey>> observed() => {
    for (var mismatch in checker.check((_) => {}, requireEquality: false))
      mismatch.info: mismatch.missing.keys.toSet(),
  };

  test('write before closure is not after', () {
    checker.write(x);
    closure('C');
    expect(observed(), isEmpty);
  });

  test('write after closure is after', () {
    closure('C');
    checker.write(x);
    expect(observed(), {
      'C': {x},
    });
  });

  test('write inside closure is not after it, and is ignored', () {
    closure('C', body: () => checker.write(x));
    closure('D');
    checker.write(x);
    expect(observed(), isEmpty);
  });

  test('nested closures', () {
    closure(
      'C',
      body: () {
        closure('D');
        checker.write(x);
      },
    );
    checker.write(y);
    // `x` is written inside a closure, so it's ignored.
    expect(observed(), {
      'C': {y},
      'D': {y},
    });
  });

  group('exclusive groups:', () {
    test('write in later arm is not after', () {
      checker.groupBegin();
      checker.armBegin();
      closure('C');
      checker.armEnd();
      checker.write(x);
      checker.groupEnd();
      expect(observed(), isEmpty);
    });

    test('write after group is after', () {
      checker.groupBegin();
      checker.armBegin();
      closure('C');
      checker.armEnd();
      checker.groupEnd();
      checker.write(x);
      expect(observed(), {
        'C': {x},
      });
    });

    test('write in same arm is after', () {
      checker.groupBegin();
      checker.armBegin();
      closure('C');
      checker.write(x);
      checker.armEnd();
      checker.groupEnd();
      expect(observed(), {
        'C': {x},
      });
    });

    test('closure outside any arm is not paused', () {
      checker.groupBegin();
      closure('C');
      checker.armBegin();
      checker.armEnd();
      checker.write(x);
      checker.groupEnd();
      expect(observed(), {
        'C': {x},
      });
    });

    test('nested groups', () {
      checker.groupBegin();
      checker.armBegin();
      checker.groupBegin();
      checker.armBegin();
      closure('C');
      checker.armEnd();
      checker.write(x); // Later in the inner group: not after.
      checker.groupEnd();
      checker.write(y); // Later in the outer arm: after.
      checker.armEnd();
      checker.write(z); // Later in the outer group: not after.
      checker.groupEnd();
      expect(observed(), {
        'C': {y},
      });
    });
  });

  group('loops:', () {
    test('write earlier in loop is after', () {
      checker.potentialLoopBegin(isLoop: true);
      checker.write(x);
      closure('C');
      checker.potentialLoopEnd();
      expect(observed(), {
        'C': {x},
      });
    });

    test('loop rule overrides pausing', () {
      checker.potentialLoopBegin(isLoop: true);
      checker.groupBegin();
      checker.armBegin();
      closure('C');
      checker.armEnd();
      checker.write(x);
      checker.groupEnd();
      checker.potentialLoopEnd();
      expect(observed(), {
        'C': {x},
      });
    });

    test('loop rule applies to closures still paused at the loop end', () {
      // This is the order in which flow analysis visits a switch statement
      // with labeled cases: the potential loop is inside the group, so it
      // ends while the closures in earlier arms are still paused.
      checker.groupBegin();
      checker.potentialLoopBegin(isLoop: false);
      checker.markLoop();
      checker.armBegin();
      checker.write(x);
      checker.armEnd();
      checker.markLoop();
      checker.armBegin();
      closure('C');
      checker.armEnd();
      checker.potentialLoopEnd();
      checker.groupEnd();
      expect(observed(), {
        'C': {x},
      });
    });

    test('variable declared in loop is excluded from loop rule', () {
      checker.potentialLoopBegin(isLoop: true);
      checker.declare(x);
      checker.write(x);
      closure('C');
      checker.potentialLoopEnd();
      expect(observed(), isEmpty);
    });

    test('variable declared in loop, written after closure, is after', () {
      checker.potentialLoopBegin(isLoop: true);
      checker.declare(x);
      closure('C');
      checker.write(x);
      checker.potentialLoopEnd();
      expect(observed(), {
        'C': {x},
      });
    });

    test('nested loops', () {
      checker.potentialLoopBegin(isLoop: true);
      checker.write(x);
      checker.potentialLoopBegin(isLoop: true);
      checker.declare(z);
      checker.write(z);
      closure('C');
      checker.potentialLoopEnd();
      checker.write(y);
      checker.potentialLoopEnd();
      expect(observed(), {
        'C': {x, y},
      });
    });

    test('closure before loop sees loop writes', () {
      closure('C');
      checker.potentialLoopBegin(isLoop: true);
      checker.write(x);
      checker.potentialLoopEnd();
      expect(observed(), {
        'C': {x},
      });
    });

    test('potential loop that is not a loop', () {
      checker.potentialLoopBegin(isLoop: false);
      checker.write(x);
      closure('C');
      checker.potentialLoopEnd();
      expect(observed(), isEmpty);
    });

    test('potential loop that is a loop', () {
      checker.potentialLoopBegin(isLoop: false);
      checker.write(x);
      closure('C');
      checker.markLoop();
      checker.potentialLoopEnd();
      expect(observed(), {
        'C': {x},
      });
    });
  });

  group('for loop header variables:', () {
    /// Mimics the way flow analysis visits `for (var x = D; E; U) S`, where
    /// the callbacks visit `D`, `E`, `U`, and `S`.
    void forLoop({
      void Function()? initializer,
      void Function()? condition,
      void Function()? body,
      void Function()? updaters,
    }) {
      checker.declare(x);
      initializer?.call();
      checker.potentialLoopBegin(isLoop: true);
      condition?.call();
      body?.call();
      checker.forUpdatersBegin([x]);
      updaters?.call();
      checker.potentialLoopEnd();
    }

    test('closure in initializer, write in condition or body is after', () {
      forLoop(
        initializer: () => closure('C'),
        condition: () => checker.write(x),
        body: () => checker.write(x),
      );
      expect(observed(), {
        'C': {x},
      });
    });

    test('closure in initializer, write in updaters is not after', () {
      forLoop(
        initializer: () => closure('C'),
        updaters: () => checker.write(x),
      );
      expect(observed(), isEmpty);
    });

    test('closure before the loop, write in updaters is not after', () {
      closure('C');
      forLoop(updaters: () => checker.write(x));
      expect(observed(), isEmpty);
    });

    test('closure in condition, earlier write in condition is not after', () {
      forLoop(
        condition: () {
          checker.write(x);
          closure('C');
        },
      );
      expect(observed(), isEmpty);
    });

    test('closure in condition, write in body is after', () {
      forLoop(condition: () => closure('C'), body: () => checker.write(x));
      expect(observed(), {
        'C': {x},
      });
    });

    test('closure in condition, write in updaters is not after', () {
      forLoop(condition: () => closure('C'), updaters: () => checker.write(x));
      expect(observed(), isEmpty);
    });

    test('closure in body, write in condition is not after', () {
      forLoop(condition: () => checker.write(x), body: () => closure('C'));
      expect(observed(), isEmpty);
    });

    test('closure in body, later write in body is after', () {
      forLoop(
        body: () {
          closure('C');
          checker.write(x);
        },
      );
      expect(observed(), {
        'C': {x},
      });
    });

    test('closure in body, write in updaters is not after', () {
      forLoop(body: () => closure('C'), updaters: () => checker.write(x));
      expect(observed(), isEmpty);
    });

    test('closure in updaters, write in condition or body is after', () {
      forLoop(condition: () => checker.write(x), updaters: () => closure('C'));
      forLoop(body: () => checker.write(x), updaters: () => closure('D'));
      expect(observed(), {
        'C': {x},
        'D': {x},
      });
    });

    test('closure in updaters, earlier write in updaters is not after', () {
      forLoop(
        updaters: () {
          checker.write(x);
          closure('C');
        },
      );
      expect(observed(), isEmpty);
    });

    test('closure in updaters, later write in updaters is after', () {
      forLoop(
        updaters: () {
          closure('C');
          checker.write(x);
        },
      );
      expect(observed(), {
        'C': {x},
      });
    });

    test('other variables are unaffected', () {
      forLoop(
        condition: () => checker.write(y),
        body: () => closure('C'),
        updaters: () => checker.write(y),
      );
      expect(observed(), {
        'C': {y},
      });
    });

    test('closure and earlier write in a nested loop in the body', () {
      forLoop(
        body: () {
          checker.potentialLoopBegin(isLoop: true);
          checker.write(x);
          closure('C');
          checker.potentialLoopEnd();
        },
      );
      expect(observed(), {
        'C': {x},
      });
    });

    test('closure in a nested loop in the updaters, write in condition', () {
      forLoop(
        condition: () => checker.write(x),
        updaters: () {
          checker.potentialLoopBegin(isLoop: true);
          closure('C');
          checker.potentialLoopEnd();
        },
      );
      expect(observed(), {
        'C': {x},
      });
    });

    test('closure and earlier write in a nested loop in the updaters', () {
      forLoop(
        updaters: () {
          checker.potentialLoopBegin(isLoop: true);
          checker.write(x);
          closure('C');
          checker.potentialLoopEnd();
        },
      );
      expect(observed(), {
        'C': {x},
      });
    });

    test('write to outer header variable in inner updaters', () {
      // Mimics `for (var x = ...; ...; ...) { for (var y = ...; ...; x++) {
      // () {}; } }`. The inner loop contains both the closure and the write,
      // and `x` is not one of its header variables.
      forLoop(
        body: () {
          checker.declare(y);
          checker.potentialLoopBegin(isLoop: true);
          closure('C');
          checker.forUpdatersBegin([y]);
          checker.write(x);
          checker.potentialLoopEnd();
        },
      );
      expect(observed(), {
        'C': {x},
      });
    });
  });

  group('check:', () {
    test('no mismatch when writtenAfter agrees', () {
      closure('C');
      checker.write(x);
      expect(checker.check((_) => {x}, requireEquality: true), isEmpty);
    });

    test('missing variable', () {
      closure('C', offset: 5);
      checker.write(x, offset: 10);
      var mismatches = checker.check((_) => {}, requireEquality: false);
      expect(mismatches, hasLength(1));
      expect(mismatches.single.info, 'C');
      expect(mismatches.single.missing, {x: 10});
      expect(mismatches.single.extra, isEmpty);
    });

    test('extra variable ignored unless equality is required', () {
      closure('C');
      expect(checker.check((_) => {x}, requireEquality: false), isEmpty);
      var mismatches = checker.check((_) => {x}, requireEquality: true);
      expect(mismatches, hasLength(1));
      expect(mismatches.single.missing, isEmpty);
      expect(mismatches.single.extra, {x});
    });

    test('captured variables are ignored in both directions', () {
      closure('C', body: () => checker.write(y));
      checker.write(x);
      closure('D', body: () => checker.write(x));
      expect(checker.check((_) => {y}, requireEquality: true), isEmpty);
    });

    test('describe', () {
      checker.closureBegin('C', description: 'closure C', offset: 5);
      checker.closureEnd();
      checker.write(x, offset: 10);
      var mismatch = checker.check((_) => {y}, requireEquality: true).single;
      expect(
        mismatch.describe(describeVariable: (key) => 'v${key.index}'),
        'writtenAfter disagrees with the visit order for the closure at '
        'offset 5 (closure C):\n'
        '  missing (unsound): v0 (first write visited after creation: '
        'offset 10)\n'
        '  extra (imprecise): v1',
      );
    });
  });

  group('per-node sets:', () {
    NodeSets emptySets = (
      read: const {},
      written: const {},
      readCaptured: const {},
      captured: const {},
    );

    /// Creates a node called [name], whose body is [body].
    void node(String name, {void Function()? body, int offset = 0}) {
      checker.nodeBegin();
      body?.call();
      checker.nodeEnd(name, offset: offset);
    }

    /// Returns the sets of variables that the checker collected, by checking
    /// against empty sets. The result maps the name of each node (or
    /// `anywhere`, for the code as a whole) to a map from the name of each
    /// non-empty set to its contents.
    Map<String, Map<String, Set<PromotionKey>>> observedSets() {
      var result = <String, Map<String, Set<PromotionKey>>>{};
      for (var mismatch in checker.checkNodes(
        (_) => emptySets,
        expectedAnywhere: emptySets,
      )) {
        expect(mismatch.extra, isEmpty);
        var name = mismatch.info ?? 'anywhere';
        var property = mismatch.property.replaceFirst('anywhere.', '');
        (result[name] ??= {})[property] = mismatch.missing.keys.toSet();
      }
      return result;
    }

    test('events outside any node only affect the code as a whole', () {
      checker.declare(x);
      checker.read(y);
      checker.write(z);
      expect(observedSets(), {
        'anywhere': {
          'read': {y},
          'written': {z},
        },
      });
    });

    test('events in a node', () {
      checker.declare(x);
      checker.declare(y);
      node(
        'N',
        body: () {
          checker.read(x);
          checker.write(y);
        },
      );
      expect(observedSets(), {
        'N': {
          'read': {x},
          'written': {y},
        },
        'anywhere': {
          'read': {x},
          'written': {y},
        },
      });
    });

    test('events in nested nodes are passed along to enclosing nodes', () {
      checker.declare(x);
      checker.declare(y);
      node(
        'N',
        body: () {
          checker.read(x);
          node('M', body: () => checker.write(y));
        },
      );
      expect(observedSets(), {
        'M': {
          'written': {y},
        },
        'N': {
          'read': {x},
          'written': {y},
        },
        'anywhere': {
          'read': {x},
          'written': {y},
        },
      });
    });

    test('variables declared in a node are removed from its sets', () {
      node(
        'N',
        body: () {
          checker.declare(x);
          checker.read(x);
          checker.write(x);
          node(
            'M',
            body: () {
              checker.read(x);
              checker.write(x);
            },
          );
        },
      );
      expect(observedSets(), {
        'M': {
          'read': {x},
          'written': {x},
        },
        'anywhere': {
          'read': {x},
          'written': {x},
        },
      });
    });

    test('declarations are not passed along to enclosing nodes', () {
      node(
        'N',
        body: () {
          node('M', body: () => checker.declare(x));
          checker.read(x);
        },
      );
      // `x` is declared in `M`, not `N`, so the read in `N` isn't removed.
      expect(observedSets(), {
        'N': {
          'read': {x},
        },
        'anywhere': {
          'read': {x},
        },
      });
    });

    test('reads and writes in a closure are captured', () {
      checker.declare(x);
      checker.declare(y);
      node(
        'N',
        body: () {
          closure(
            'C',
            body: () {
              checker.read(x);
              checker.write(y);
            },
          );
        },
      );
      expect(observedSets(), {
        'C': {
          'read': {x},
          'written': {y},
        },
        'N': {
          'read': {x},
          'written': {y},
          'readCaptured': {x},
          'captured': {y},
        },
        'anywhere': {
          'read': {x},
          'written': {y},
          'readCaptured': {x},
          'captured': {y},
        },
      });
    });

    test('captures are passed along to enclosing nodes', () {
      checker.declare(x);
      checker.declare(y);
      node(
        'N',
        body: () => node(
          'M',
          body: () => closure(
            'C',
            body: () {
              checker.read(x);
              checker.write(y);
            },
          ),
        ),
      );
      var expectedSets = {
        'read': {x},
        'written': {y},
        'readCaptured': {x},
        'captured': {y},
      };
      expect(observedSets(), {
        'C': {
          'read': {x},
          'written': {y},
        },
        'M': expectedSets,
        'N': expectedSets,
        'anywhere': expectedSets,
      });
    });

    test('closure outside any node', () {
      checker.declare(x);
      closure('C', body: () => checker.write(x));
      expect(observedSets(), {
        'C': {
          'written': {x},
        },
        'anywhere': {
          'written': {x},
          'captured': {x},
        },
      });
    });

    test('variable declared in a closure and captured by a nested one', () {
      closure(
        'C',
        body: () {
          checker.declare(x);
          closure(
            'D',
            body: () {
              checker.read(x);
              checker.write(x);
            },
          );
        },
      );
      // The variable is removed from all of `C`'s sets, but it's still
      // captured as far as the code as a whole is concerned.
      expect(observedSets(), {
        'D': {
          'read': {x},
          'written': {x},
        },
        'anywhere': {
          'read': {x},
          'written': {x},
          'readCaptured': {x},
          'captured': {x},
        },
      });
    });

    test('variable declared in a closure is not captured by it', () {
      closure(
        'C',
        body: () {
          checker.declare(x);
          checker.read(x);
          checker.write(x);
        },
      );
      expect(observedSets(), {
        'anywhere': {
          'read': {x},
          'written': {x},
        },
      });
    });

    test('node with no events', () {
      node('N');
      expect(observedSets(), isEmpty);
    });

    group('checkNodes:', () {
      test('no mismatch when the sets agree', () {
        checker.declare(x);
        node('N', body: () => checker.write(x));
        expect(
          checker.checkNodes(
            (_) => (
              read: const {},
              written: {x},
              readCaptured: const {},
              captured: const {},
            ),
            expectedAnywhere: (
              read: const {},
              written: {x},
              readCaptured: const {},
              captured: const {},
            ),
          ),
          isEmpty,
        );
      });

      test('missing and extra variables', () {
        node('N', offset: 5, body: () => checker.read(x, offset: 10));
        var mismatches = checker.checkNodes(
          (_) => (
            read: {y},
            written: const {},
            readCaptured: const {},
            captured: const {},
          ),
          expectedAnywhere: (
            read: {x},
            written: const {},
            readCaptured: const {},
            captured: const {},
          ),
        );
        expect(mismatches, hasLength(1));
        var mismatch = mismatches.single;
        expect(mismatch.info, 'N');
        expect(mismatch.offset, 5);
        expect(mismatch.property, 'read');
        expect(mismatch.missing, {x: 10});
        expect(mismatch.extra, {y});
      });

      test('extra variables only', () {
        node('N', offset: 5);
        var mismatches = checker.checkNodes(
          (_) => (
            read: const {},
            written: {x},
            readCaptured: const {},
            captured: const {},
          ),
          expectedAnywhere: emptySets,
        );
        expect(mismatches, hasLength(1));
        var mismatch = mismatches.single;
        expect(mismatch.info, 'N');
        expect(mismatch.offset, 5);
        expect(mismatch.property, 'written');
        expect(mismatch.missing, isEmpty);
        expect(mismatch.extra, {x});
      });

      test('mismatch in each set', () {
        checker.declare(x);
        node(
          'N',
          body: () {
            checker.read(x, offset: 3);
            checker.write(x, offset: 4);
            closure(
              'C',
              offset: 5,
              body: () {
                checker.read(x, offset: 6);
                checker.write(x, offset: 7);
              },
            );
          },
        );
        Map<String, Map<PromotionKey, int>> missing(String name) => {
          for (var mismatch in checker.checkNodes(
            (_) => emptySets,
            expectedAnywhere: emptySets,
          ))
            if ((mismatch.info ?? 'anywhere') == name)
              mismatch.property: mismatch.missing,
        };
        // The offset reported for each variable is that of the first event
        // that caused it to be collected.
        expect(missing('N'), {
          'read': {x: 3},
          'written': {x: 4},
          'readCaptured': {x: 6},
          'captured': {x: 7},
        });
        expect(missing('anywhere'), {
          'anywhere.read': {x: 3},
          'anywhere.written': {x: 4},
          'anywhere.readCaptured': {x: 6},
          'anywhere.captured': {x: 7},
        });
      });

      test('each node is compared with its own expected sets', () {
        checker.declare(x);
        checker.declare(y);
        node('N', body: () => checker.write(x));
        node('M', body: () => checker.write(y));
        expect(
          checker.checkNodes(
            (info) => (
              read: const {},
              written: {info == 'N' ? x : y},
              readCaptured: const {},
              captured: const {},
            ),
            expectedAnywhere: (
              read: const {},
              written: {x, y},
              readCaptured: const {},
              captured: const {},
            ),
          ),
          isEmpty,
        );
      });

      test('node visited more than once', () {
        node('N');
        node('N');
        expect(
          () =>
              checker.checkNodes((_) => emptySets, expectedAnywhere: emptySets),
          throwsStateError,
        );
      });

      test('closure visited more than once', () {
        closure('C');
        closure('C');
        expect(
          () =>
              checker.checkNodes((_) => emptySets, expectedAnywhere: emptySets),
          throwsStateError,
        );
      });

      test('describe', () {
        checker.nodeBegin();
        checker.read(x, offset: 10);
        checker.nodeEnd('N', description: 'node N', offset: 5);
        var mismatches = checker.checkNodes(
          (_) => (
            read: {y},
            written: const {},
            readCaptured: const {},
            captured: const {},
          ),
          expectedAnywhere: (
            read: const {},
            written: {z},
            readCaptured: const {},
            captured: const {},
          ),
        );
        String describe(PrePassMismatch<String> mismatch) =>
            mismatch.describe(describeVariable: (key) => 'v${key.index}');
        expect(mismatches.map(describe), [
          'read disagrees with flow analysis for the node at offset 5 '
              '(node N):\n'
              '  missing (unsound): v0 (first visited at offset 10)\n'
              '  extra (imprecise): v1',
          'anywhere.read disagrees with flow analysis:\n'
              '  missing (unsound): v0 (first visited at offset 10)',
          'anywhere.written disagrees with flow analysis:\n'
              '  extra (imprecise): v2',
        ]);
      });
    });

    group('asserts:', () {
      test('nodeEnd for a closure', () {
        checker.closureBegin('C');
        expect(() => checker.nodeEnd('N'), throwsA(isA<AssertionError>()));
      });

      test('closureEnd for a node', () {
        checker.nodeBegin();
        expect(() => checker.closureEnd(), throwsA(isA<AssertionError>()));
      });

      test('checkNodes with an unterminated node', () {
        checker.nodeBegin();
        expect(
          () =>
              checker.checkNodes((_) => emptySets, expectedAnywhere: emptySets),
          throwsA(isA<AssertionError>()),
        );
      });
    }, skip: _assertionsEnabled ? false : 'Assertions are disabled');
  });
}

bool get _assertionsEnabled {
  bool enabled = false;
  assert(enabled = true);
  return enabled;
}
