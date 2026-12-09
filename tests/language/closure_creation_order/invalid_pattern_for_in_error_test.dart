// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Exercises error recovery for invalid pattern for-in loops when the
// `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) is enabled. With the
// experiment, the pattern's variables are declared inside the loop (see
// https://github.com/dart-lang/language/issues/4821). See
// `invalid_pattern_for_in_disabled_error_test.dart` for the same tests with
// the experiment disabled.
//
// These tests exercise the moving of references to the pattern's variables
// (recorded by invalid code in the pattern or the metadata) into the loop node,
// in the flow analysis pre-traversals; without it, the pre-traversals fail an
// assertion (with asserts enabled).

void readVariableLaterInPattern(List<int> list) {
  for (var (int x && == x) in list) {}
  //                 ^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //                    ^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void writeVariableLaterInPattern(List<int> list) {
  for (var (int x && == (x = 1)) in list) {}
  //                 ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //                     ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void captureVariableLaterInPattern(List<int> list) {
  for (var (int x && == () => x) in list) {}
  //                 ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //                    ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void readVariableLaterInPatternElement(List<int> list) {
  [for (var (int x && == x) in list) 0];
  //                  ^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //                     ^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void writeOuterVariableInPatternClosureInBody(List<int> list, int y) {
  for (var (int x && == (y = 1)) in list) {
    //               ^^^^^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
    // [cfe] Refutable patterns can't be used in an irrefutable context.
    //                   ^^^^^
    // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
    () => y;
  }
}

void writeOuterVariableInPatternClosureInIterable(int y) {
  for (var (Object x && == (y = 1)) in [() => y]) {}
  //                    ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //                        ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

void writeCaptureVariableLaterInPattern(List<int> list) {
  for (var (int x && == () => x = 1) in list) {}
  //                 ^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.REFUTABLE_PATTERN_IN_IRREFUTABLE_CONTEXT
  // [cfe] Refutable patterns can't be used in an irrefutable context.
  //                    ^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
}

class C {
  const C(Object? o);
}

void readVariableInMetadata(List<List<int>> list) {
  for (@C(x) var [x] in list) {}
  //      ^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Undefined name 'x'.
  // [cfe] Local variable 'x' can't be referenced before it is declared.
}

void readVariableInMetadataElement(List<List<int>> list) {
  [for (@C(x) var [x] in list) 0];
  //       ^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Undefined name 'x'.
  // [cfe] Local variable 'x' can't be referenced before it is declared.
}

void writeVariableInMetadata(List<List<int>> list) {
  for (@C(x = 1) var [x] in list) {}
  //      ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Local variable 'x' can't be referenced before it is declared.
  //        ^
  // [cfe] Not a constant expression.
}

void writeVariableInMetadataElement(List<List<int>> list) {
  [for (@C(x = 1) var [x] in list) 0];
  //       ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Local variable 'x' can't be referenced before it is declared.
  //         ^
  // [cfe] Not a constant expression.
}

void readCaptureVariableInMetadata(List<List<int>> list) {
  for (@C(() => x) var [x] in list) {}
  //      ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Not a constant expression.
  //            ^
  // [cfe] Undefined name 'x'.
  // [cfe] Local variable 'x' can't be referenced before it is declared.
}

void writeCaptureVariableInMetadata(List<List<int>> list) {
  for (@C(() => x = 1) var [x] in list) {}
  //      ^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Not a constant expression.
  //            ^
  // [cfe] Local variable 'x' can't be referenced before it is declared.
  //              ^
  // [cfe] Not a constant expression.
}

main() {}
