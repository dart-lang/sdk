// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Exercises error recovery for a logical-or pattern in an irrefutable context
// (which is an error), inside a loop, where the variable is written and then
// captured by a closure in the same loop iteration.
//
// This is a regression test: the CFE creates a joint variable for the
// logical-or pattern, and flow analysis didn't used to see its declaration,
// so it crashed (with asserts enabled) when it checked which variables might
// be written after the closure is created.

void patternVariableDeclarationInWhileLoop(bool b) {
  while (b) {
    var (x || x) = 0;
    //   ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
    //     ^
    // [cfe] Refutable patterns can't be used in an irrefutable context.
    x = 1;
    // [error column 5, length 1]
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_WRITE
    () => x;
    //    ^
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_READ
  }
}

void patternForLoop(bool b) {
  for (var (x || x) = 0; b;) {
    //      ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
    //        ^
    // [cfe] Refutable patterns can't be used in an irrefutable context.
    x = 1;
    // [error column 5, length 1]
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_WRITE
    () => x;
    //    ^
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_READ
  }
}

void patternForElement(bool b) {
  [
    for (var (x || x) = 0; b;) [x = 1, () => x],
    //        ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
    //          ^
    // [cfe] Refutable patterns can't be used in an irrefutable context.
    //                          ^
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_WRITE
    //                                       ^
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_READ
  ];
}

void patternForInLoop() {
  for (var (x || x) in [0]) {
    //      ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
    //        ^
    // [cfe] Refutable patterns can't be used in an irrefutable context.
    x = 1;
    // [error column 5, length 1]
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_WRITE
    () => x;
    //    ^
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_READ
  }
}

void patternForInElement() {
  [
    for (var (x || x) in [0]) [x = 1, () => x],
    //        ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
    //          ^
    // [cfe] Refutable patterns can't be used in an irrefutable context.
    //                         ^
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_WRITE
    //                                      ^
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_READ
  ];
}

main() {}
