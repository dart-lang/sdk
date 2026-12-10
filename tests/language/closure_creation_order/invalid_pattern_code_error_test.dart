// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Exercises error recovery for writes and closures in refutable patterns (and
// in the type annotations of patterns), where only constant expressions are
// allowed, when the `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) is enabled. See
// `invalid_pattern_code_disabled_error_test.dart` for the same tests with the
// experiment disabled.
//
// This is a regression test: flow analysis checks (with asserts enabled) that
// the variables the pre-traversal considers to be written after each closure
// is created match the order in which flow analysis visits the code. The
// pre-traversal used to visit expressions inside the type annotations of
// declared variable, wildcard, and object patterns, which the analyzer didn't
// resolve, so the check failed (or the analyzer crashed). And the analyzer
// resolved the type annotation of a cast pattern before its inner pattern,
// which is the opposite of the order in which the pre-traversal visits them,
// so flow analysis failed an assertion that offsets are visited in order.
//
// The `ifCase*InPattern*` tests (writes and closures in relational patterns)
// cover a similar problem with the patterns of if-case statements and
// elements, which was fixed separately; they're included as extra coverage.

class C {
  const C(Object? o);
}

void ifCaseWriteInPattern() {
  int? x = 0;
  () => x;
  if (0 case == (x = 1)) {}
  //             ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
  // [cfe] Not a constant expression.
}

void ifCaseElementWriteInPattern() {
  int? x = 0;
  () => x;
  [if (0 case == (x = 1)) 1];
  //              ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
  // [cfe] Not a constant expression.
}

void ifCaseClosureInPattern() {
  int? x = 0;
  if (0 case == (() => x)) {}
  //             ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
  // [cfe] Function expression is not a constant expression.
  x = null;
}

void ifCaseClosureInPatternWriteInGuard() {
  int? x = 0;
  if (0 case == (() => x) when (x = 1) > 0) {}
  //             ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
  // [cfe] Function expression is not a constant expression.
}

void ifCaseWriteInPatternClosureInGuard() {
  int? x = 0;
  if (0 case == (x = 1) when identical(() => x, 0)) {}
  //             ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_RELATIONAL_PATTERN_EXPRESSION
  // [cfe] Not a constant expression.
}

void ifCaseDeclaredVariableType(Object o) {
  int? x = 0;
  () => x;
  if (o case (@C(x = null) int,) y) print(y);
  //             ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //               ^
  // [cfe] Not a constant expression.
}

void ifCaseWildcardType(Object o) {
  int? x = 0;
  () => x;
  if (o case (@C(x = null) int,) _) {}
  //             ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //               ^
  // [cfe] Not a constant expression.
}

void ifCaseObjectType(Object o) {
  int? x = 0;
  () => x;
  if (o case List<(@C(x = null) int,)>()) {}
  //                  ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //                    ^
  // [cfe] Not a constant expression.
}

void ifCaseElementObjectType(Object o) {
  int? x = 0;
  () => x;
  [if (o case List<(@C(x = null) int,)>()) 0];
  //                   ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //                     ^
  // [cfe] Not a constant expression.
}

void ifCaseObjectTypeDefaultValue(Object o) {
  int? x = 0;
  () => x;
  if (o case List<void Function([int? a = (x = null)])>()) {}
  //                                    ^
  // [analyzer] SYNTACTIC_ERROR.DEFAULT_VALUE_IN_FUNCTION_TYPE
  // [cfe] Can't have a default value in a function type.
  //                                         ^
  // [cfe] Not a constant expression.
}

void switchStatementDeclaredVariableType(Object o) {
  int? x = 0;
  () => x;
  switch (o) {
    case (@C(x = null) int,) y:
      //     ^^^^^^^^
      // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
      //       ^
      // [cfe] Not a constant expression.
      print(y);
  }
}

int switchExpressionWildcardType(Object o) {
  int? x = 0;
  () => x;
  return switch (o) {
    (@C(x = null) int,) _ => 0,
    //  ^^^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
    //    ^
    // [cfe] Not a constant expression.
    _ => 1,
  };
}

void switchStatementObjectType(Object o) {
  int? x = 0;
  () => x;
  switch (o) {
    case List<(@C(x = null) int,)>():
      //          ^^^^^^^^
      // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
      //            ^
      // [cfe] Not a constant expression.
      break;
  }
}

void switchStatementClosureInType(Object o) {
  int? x = 0;
  switch (o) {
    case (@C(() => x) int,) y:
      //     ^^^^^^^
      // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
      // [cfe] Not a constant expression.
      //           ^
      // [cfe] Not a constant expression.
      print(y);
  }
  x = null;
}

void patternVariableDeclarationType(((int,),) r) {
  int? x = 0;
  () => x;
  var ((@C(x = null) int,) y,) = r;
  //       ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //         ^
  // [cfe] Not a constant expression.
  print(y);
}

void patternForInType(List<(int,)> list) {
  int? x = 0;
  () => x;
  for (var ((@C(x = null) int,) y) in list) print(y);
  //            ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //              ^
  // [cfe] Not a constant expression.
}

void ifCaseCastType(Object o) {
  int? x = 0;
  () => x;
  if (o case var y as (@C(x = null) int,)) print(y);
  //                      ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //                        ^
  // [cfe] Not a constant expression.
}

main() {}
