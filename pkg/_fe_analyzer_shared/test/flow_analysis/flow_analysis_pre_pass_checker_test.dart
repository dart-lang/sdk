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
}
