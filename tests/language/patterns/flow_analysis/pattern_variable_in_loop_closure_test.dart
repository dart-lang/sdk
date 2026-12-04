// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Exercises variables declared by patterns inside loops, where the variable is
// written and then captured by a closure in the same loop iteration.
//
// Each loop iteration gets a fresh copy of such a variable, so a write in one
// iteration can't affect the closure created in another iteration. This test
// verifies that at runtime, and also exercises the logic flow analysis uses to
// determine which variables might be written after a closure is created.

import 'package:expect/expect.dart';

List<int Function()> patternVariableDeclarationInWhileLoop() {
  var closures = <int Function()>[];
  var i = 0;
  while (i < 3) {
    var [x] = [i];
    x = x * 10;
    closures.add(() => x);
    i++;
  }
  return closures;
}

List<int Function()> ifCaseInForLoop() {
  var closures = <int Function()>[];
  for (var i = 0; i < 3; i++) {
    if (i case var x) {
      x = x * 10;
      closures.add(() => x);
    }
  }
  return closures;
}

List<int Function()> logicalOrPatternInDoLoop() {
  var closures = <int Function()>[];
  var i = 0;
  do {
    Object o = i.isEven ? i : [i];
    switch (o) {
      case int x || [int x]:
        x = x * 10;
        closures.add(() => x);
    }
    i++;
  } while (i < 3);
  return closures;
}

List<int Function()> sharedCaseVariablesInForInLoop() {
  var closures = <int Function()>[];
  for (var i in [0, 1, 2]) {
    Object o = i.isEven ? (i, '') : ('', i);
    switch (o) {
      case (int x, _):
      case (_, int x):
        x = x * 10;
        closures.add(() => x);
    }
  }
  return closures;
}

List<int Function()> patternForInLoop() {
  var closures = <int Function()>[];
  for (var (x, _) in [(0, ''), (1, ''), (2, '')]) {
    x = x * 10;
    closures.add(() => x);
  }
  return closures;
}

List<int Function()> ifCaseElementInForElement() => [
  for (var i = 0; i < 3; i++)
    if (i case var x) (x = x * 10, () => x).$2,
];

void check(List<int Function()> closures) {
  Expect.listEquals([0, 10, 20], [for (var closure in closures) closure()]);
}

main() {
  check(patternVariableDeclarationInWhileLoop());
  check(ifCaseInForLoop());
  check(logicalOrPatternInDoLoop());
  check(sharedCaseVariablesInForInLoop());
  check(patternForInLoop());
  check(ifCaseElementInForElement());
}
