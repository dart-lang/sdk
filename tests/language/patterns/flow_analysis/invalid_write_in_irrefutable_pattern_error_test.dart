// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Exercises error recovery for writes and closures inside irrefutable
// patterns. The only expressions allowed in an irrefutable pattern are
// constants, so these are all errors.
//
// This is a regression test: flow analysis checks (with asserts enabled) that
// the variables the pre-traversal considers to be written after each closure
// is created match the order in which flow analysis visits the code. But the
// pre-traversals don't always visit an irrefutable pattern at the same time
// as flow analysis does (for example, the CFE's pre-traversal visits the
// pattern of a pattern variable declaration before the initializer), so the
// check used to fail for code like this.

void patternVariableDeclaration(int y) {
  var (== (y = 1)) = () => y;
  //   ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //       ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void patternVariableDeclarationPostfix(int y) {
  var (== y++) = () => y;
  //   ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //      ^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void patternVariableDeclarationClosureInPattern(int y) {
  var (== () => y) = (y = 1);
  //   ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //      ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void patternVariableDeclarationMapKey(int y) {
  var {(y = 1): _} = {1: () => y};
  //    ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_MAP_PATTERN_KEY
  // [cfe] Not a constant expression.
}

void patternAssignment(Object? x, int y) {
  (x && == (y = 1)) = () => y;
  //    ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //        ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void patternForLoop(int y) {
  for (var (== (y = 1)) = () => y; ;) {}
  //        ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //            ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void patternForInClosureBeforeLoop(int y) {
  () => y;
  for (var (== (y = 1)) in [0]) {}
  //        ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //            ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void patternForInClosureInIterable(int y) {
  for (var (== (y = 1)) in [() => y]) {}
  //        ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //            ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void patternForInElementClosureInIterable(int y) {
  [
    for (var (== (y = 1)) in [() => y]) 0,
    //        ^^^^^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
    // [cfe] Refutable patterns can't be used in an irrefutable context.
    //            ^^^^^
    // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
  ];
}

main() {}
