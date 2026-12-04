// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Exercises error recovery for metadata on the loop variable of a for-in loop
// that refers to the loop variable itself, when the `closure-creation-order`
// experiment (https://github.com/dart-lang/language/issues/1536) is enabled.
// See `invalid_for_in_metadata_disabled_error_test.dart` for the same tests
// with the experiment disabled.
//
// The analyzer's flow analysis pre-traversal visits the metadata before it
// begins the loop node (the analyzer resolves `x` in the metadata to the loop
// variable), and then moves the loop variable's declaration into the loop
// node, along with the reads, writes, and captures of it recorded by the
// metadata. These tests exercise that moving; without it, the pre-traversal
// fails an assertion (with asserts enabled), because it records reads and
// writes of the loop variable outside of its declaration.

class C {
  const C(Object? o);
}

void readInMetadata(List<int> list) {
  for (@C(x) var x in list) {}
  //      ^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Undefined name 'x'.
  // [cfe] Local variable 'x' can't be referenced before it is declared.
}

void readInMetadataElement(List<int> list) {
  [for (@C(x) var x in list) 0];
  //       ^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Undefined name 'x'.
  // [cfe] Local variable 'x' can't be referenced before it is declared.
}

void writeInMetadata(List<int> list) {
  for (@C(x = 1) var x in list) {}
  //      ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Local variable 'x' can't be referenced before it is declared.
  //        ^
  // [cfe] Not a constant expression.
}

void writeInMetadataElement(List<int> list) {
  [for (@C(x = 1) var x in list) 0];
  //       ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Local variable 'x' can't be referenced before it is declared.
  //         ^
  // [cfe] Not a constant expression.
}

void readCaptureInMetadata(List<int> list) {
  for (@C(() => x) var x in list) {}
  //      ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Not a constant expression.
  //            ^
  // [cfe] Undefined name 'x'.
  // [cfe] Local variable 'x' can't be referenced before it is declared.
}

void writeCaptureInMetadata(List<int> list) {
  for (@C(() => x = 1) var x in list) {}
  //      ^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Not a constant expression.
  //            ^
  // [cfe] Local variable 'x' can't be referenced before it is declared.
  //              ^
  // [cfe] Not a constant expression.
}

main() {}
