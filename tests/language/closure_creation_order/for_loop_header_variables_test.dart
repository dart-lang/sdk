// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Tests how the `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) treats closures that
// refer to a variable declared in the initializer part of a `for` loop
// (`for (D; E; U) S`).
//
// Each iteration of such a loop has a fresh copy of each variable declared in
// `D`. The copy for the next iteration is created (from the current copy's
// value) just before `U` is executed, so `U` operates on the next iteration's
// copy, while `E` and `S` operate on the current one.
//
// Each test case creates a closure in one part of the loop, and then invokes
// it after some write to the variable. Inside the closure, a runtime check
// confirms whether the closure's copy of the variable was affected by the
// write, and `expectStaticType` confirms the type that flow analysis assigns to
// the variable.

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';
import 'package:expect/static_type_helper.dart';

void Function()? savedClosure;

bool save(void Function() closure) {
  savedClosure = closure;
  return true;
}

/// Invokes [savedClosure] and clears it, so that a test can't accidentally
/// invoke a closure saved by an earlier test.
void runSavedClosure() {
  var closure = savedClosure!;
  savedClosure = null;
  closure();
}

// Cases where the write operates on a different copy of the variable than the
// one the closure refers to.

void closureInBody_writeInUpdater() {
  for (Object x = 0; ; x = 'str') {
    if (x is int) {
      // First iteration.
      savedClosure = () {
        // The write `x = 'str'` acts on the next iteration's copy.
        Expect.equals(0, x);
        x.expectStaticType<Exactly<int>>();
      };
    } else {
      // Second iteration.
      Expect.equals('str', x);
      runSavedClosure();
      break;
    }
  }
}

void closureInBody_writeEarlierInBody() {
  var first = true;
  for (Object x = 0; ;) {
    if (!first) {
      // Second iteration. This write acts on the second iteration's copy.
      x = 'str';
      runSavedClosure();
      break;
    }
    first = false;
    if (x is int) {
      savedClosure = () {
        Expect.equals(0, x);
        x.expectStaticType<Exactly<int>>();
      };
    }
  }
}

void closureInBody_writeInCondition() {
  var i = 0;
  // In the second iteration, the condition writes the second iteration's copy
  // of `x`, and then the loop terminates.
  for (Object x = 0; i++ == 0 || (x = 'str') == 'never';) {
    if (x is int) {
      savedClosure = () {
        Expect.equals(0, x);
        x.expectStaticType<Exactly<int>>();
      };
    }
  }
  runSavedClosure();
}

void closureInCondition_writeInUpdater() {
  var i = 0;
  for (
    Object x = 0;
    i < 1 &&
        x is int &&
        save(() {
          // The write `x = 'str'` acts on the next iteration's copy.
          Expect.equals(0, x);
          x.expectStaticType<Exactly<int>>();
        });
    x = 'str', i++
  ) {}
  runSavedClosure();
}

void closureInCondition_writeEarlierInCondition() {
  var i = 0;
  for (
    Object x = 0;
    (i++ == 0 ? true : (x = 'str') == 'never') &&
        x is int &&
        save(() {
          // The write `x = 'str'` only happens in the second iteration, on the
          // second iteration's copy.
          Expect.equals(0, x);
          x.expectStaticType<Exactly<int>>();
        });
  ) {}
  runSavedClosure();
}

void closureInInitializer_writeInUpdater() {
  var i = 0;
  for (
    Object x = 0,
        y = (
          x as int,
          save(() {
            // The write `x = 'str'` acts on the second iteration's copy.
            Expect.equals(0, x);
            x.expectStaticType<Exactly<int>>();
          }),
        );
    i < 1;
    x = 'str', i++
  ) {
    Expect.isNotNull(y);
  }
  runSavedClosure();
}

void closureInPatternForLoopBody_writeInUpdater() {
  for (var (Object x,) = (0,); ; x = 'str') {
    if (x is int) {
      savedClosure = () {
        Expect.equals(0, x);
        x.expectStaticType<Exactly<int>>();
      };
    } else {
      Expect.equals('str', x);
      runSavedClosure();
      break;
    }
  }
}

void closureInForElementBody_writeInUpdater() {
  var closures = [
    for (Object x = 0; x is int; x = 'str')
      () {
        Expect.equals(0, x);
        x.expectStaticType<Exactly<int>>();
      },
  ];
  closures.single();
}

Future<void> closureInBody_writeInUpdater_async() async {
  // The same as `closureInBody_writeInUpdater`, but in an `async` function,
  // with an `await` in the body, since the fresh copy for each iteration has
  // to survive the function being suspended.
  for (Object x = 0; ; x = 'str') {
    await null;
    if (x is int) {
      // First iteration.
      savedClosure = () {
        // The write `x = 'str'` acts on the next iteration's copy.
        Expect.equals(0, x);
        x.expectStaticType<Exactly<int>>();
      };
    } else {
      // Second iteration.
      Expect.equals('str', x);
      runSavedClosure();
      break;
    }
  }
}

class Node {
  final int value;
  final Node? next;
  Node(this.value, this.next);
}

// The linked list example from the feature specification.
List<int Function()> getters(Node? head) {
  var result = <int Function()>[];
  for (Node? n = head; n != null; n = n.next) {
    result.add(() => n.value);
  }
  return result;
}

List<int Function()> gettersWithStaticTypeCheck(Node? head) {
  var result = <int Function()>[];
  for (Node? n = head; n != null; n = n.next) {
    result.add(() {
      n.expectStaticType<Exactly<Node>>();
      return n.value;
    });
  }
  return result;
}

void closureInUpdater_writeEarlierInUpdater() {
  var i = 0;
  for (
    Object x = 0;
    i < 2;
    // In the first iteration, this creates a closure referring to the second
    // iteration's copy of `x`. In the second iteration, the write acts on the
    // third iteration's copy.
    i == 1 ? x = 'str' : null,
    i == 0 &&
        x is int &&
        save(() {
          Expect.equals(0, x);
          x.expectStaticType<Exactly<int>>();
        }),
    i++
  ) {}
  runSavedClosure();
}

// Cases where the write operates on the copy of the variable that the closure
// refers to.

void closureInBody_writeLaterInBody() {
  for (Object x = 0; ;) {
    if (x is int) {
      savedClosure = () {
        Expect.equals('str', x);
        x.expectStaticType<Exactly<Object>>();
      };
    }
    x = 'str';
    runSavedClosure();
    break;
  }
}

void closureInCondition_writeInBody() {
  var i = 0;
  for (
    Object x = 0;
    i++ < 1 &&
        x is int &&
        save(() {
          Expect.equals('str', x);
          x.expectStaticType<Exactly<Object>>();
        });
  ) {
    x = 'str';
  }
  runSavedClosure();
}

void closureInInitializer_writeInBody() {
  var i = 0;
  for (
    Object x = 0,
        y = (
          x as int,
          save(() {
            // The first iteration's body writes the first iteration's copy.
            Expect.equals('str', x);
            x.expectStaticType<Exactly<Object>>();
          }),
        );
    i < 1;
    i++
  ) {
    Expect.isNotNull(y);
    x = 'str';
  }
  runSavedClosure();
}

void closureInInitializer_writeInCondition() {
  var i = 0;
  for (
    Object x = 0,
        y = (
          x as int,
          save(() {
            // The first iteration's condition writes the first iteration's
            // copy.
            Expect.equals('str', x);
            x.expectStaticType<Exactly<Object>>();
          }),
        );
    i++ == 0 && (x = 'str') == 'str';
  ) {
    Expect.isNotNull(y);
  }
  runSavedClosure();
}

void closureInInitializer_writeLaterInInitializer() {
  var i = 0;
  for (
    Object x = 0,
        y = (
          x as int,
          save(() {
            // The write later in the initializer acts on the same copy.
            Expect.equals('str', x);
            x.expectStaticType<Exactly<Object>>();
          }),
          x = 'str',
        );
    i < 1;
    i++
  ) {
    Expect.isNotNull(y);
  }
  runSavedClosure();
}

void closureInCondition_writeLaterInCondition() {
  var i = 0;
  for (
    Object x = 0;
    i++ == 0 &&
        x is int &&
        save(() {
          // The write later in the same condition acts on the same copy.
          Expect.equals('str', x);
          x.expectStaticType<Exactly<Object>>();
        }) &&
        (x = 'str') == 'str';
  ) {}
  runSavedClosure();
}

void closureInUpdater_writeInCondition() {
  var i = 0;
  for (
    Object x = 0;
    i == 0 ? true : (x = 'str') == 'never';
    x is int &&
        save(() {
          // The closure refers to the copy for the next iteration, which that
          // iteration's condition writes.
          Expect.equals('str', x);
          x.expectStaticType<Exactly<Object>>();
        }),
    i++
  ) {}
  runSavedClosure();
}

// The runtime counterpart of the example of a closure created in `U` from the
// feature specification (see `for_loop_header_variables_error_test.dart`).
void closureInUpdater_writeInBody() {
  for (
    Object x = 0;
    x != 'done';
    x is int &&
        save(() {
          // The closure refers to the copy for the next iteration, which that
          // iteration's body sets to 'done'.
          Expect.equals('done', x);
          x.expectStaticType<Exactly<Object>>();
        })
  ) {
    x = x == 0 ? 1 : 'done';
  }
  runSavedClosure();
}

void closureInNestedLoopInBody_writeInLaterIterationOfNestedLoop() {
  for (Object x = 0; ;) {
    for (var j = 0; j < 2; j++) {
      if (j == 0) {
        if (x is int) {
          savedClosure = () {
            // The nested loop's iterations share a single copy of `x`.
            Expect.equals('str', x);
            x.expectStaticType<Exactly<Object>>();
          };
        }
      } else {
        x = 'str';
      }
    }
    runSavedClosure();
    break;
  }
}

void closureInNestedLoopInBody_writeInUpdaterOfNestedLoop() {
  for (Object x = 0; ;) {
    for (var j = 0; j < 1; j++, x = 'str') {
      if (x is int) {
        savedClosure = () {
          // `x` isn't declared by the nested loop, so the nested loop's
          // updater writes the copy that the closure refers to.
          Expect.equals('str', x);
          x.expectStaticType<Exactly<Object>>();
        };
      }
    }
    runSavedClosure();
    break;
  }
}

void closureInUpdater_writeLaterInUpdater() {
  var i = 0;
  for (
    Object x = 0;
    i < 1;
    x is int &&
        save(() {
          Expect.equals('str', x);
          x.expectStaticType<Exactly<Object>>();
        }),
    x = 'str',
    i++
  ) {}
  runSavedClosure();
}

void closureInNestedForElementInCondition_writeInLaterIterationOfElement() {
  for (
    Object x = 0;
    [
      for (var j = 0; j < 2; j++)
        if (j == 1)
          x = 'str'
        else if (x is int)
          save(() {
            // The collection `for` element's iterations share a single copy
            // of `x`.
            Expect.equals('str', x);
            x.expectStaticType<Exactly<Object>>();
          }),
    ].isEmpty;
  ) {}
  runSavedClosure();
}

main() {
  closureInBody_writeInUpdater();
  closureInBody_writeEarlierInBody();
  closureInBody_writeInCondition();
  closureInCondition_writeInUpdater();
  closureInCondition_writeEarlierInCondition();
  closureInInitializer_writeInUpdater();
  closureInPatternForLoopBody_writeInUpdater();
  closureInForElementBody_writeInUpdater();
  var list = Node(1, Node(2, Node(3, null)));
  Expect.listEquals([1, 2, 3], [for (var g in getters(list)) g()]);
  Expect.listEquals(
    [1, 2, 3],
    [for (var g in gettersWithStaticTypeCheck(list)) g()],
  );
  closureInUpdater_writeEarlierInUpdater();
  closureInBody_writeLaterInBody();
  closureInCondition_writeInBody();
  closureInInitializer_writeInBody();
  closureInInitializer_writeInCondition();
  closureInInitializer_writeLaterInInitializer();
  closureInCondition_writeLaterInCondition();
  closureInUpdater_writeInCondition();
  closureInUpdater_writeInBody();
  closureInNestedLoopInBody_writeInLaterIterationOfNestedLoop();
  closureInNestedLoopInBody_writeInUpdaterOfNestedLoop();
  closureInUpdater_writeLaterInUpdater();
  closureInNestedForElementInCondition_writeInLaterIterationOfElement();
  asyncTest(closureInBody_writeInUpdater_async);
}
