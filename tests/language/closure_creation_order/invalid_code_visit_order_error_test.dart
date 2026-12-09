// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Exercises error recovery for writes and closures in parts of the code where
// only constant expressions are allowed, or that aren't assignable, when the
// `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) is enabled. See
// `invalid_code_visit_order_disabled_error_test.dart` for the same tests with
// the experiment disabled.
//
// This is a regression test: flow analysis checks (with asserts enabled) that
// the variables the pre-traversal considers to be written after each closure
// is created match the order in which flow analysis visits the code. In these
// cases, the pre-traversal used to visit the code in a different order than
// flow analysis (or not at all), so the check failed. Also, the analyzer's
// pre-traversal used to treat writes in the metadata and return type of a
// local function as being inside the local function, which prevented
// promotions (they're evaluated in the enclosing function).

class C {
  const C(Object? o);
}

int foo(Object? o) => 0;

void unassignableForInTargetClosureInIterable() {
  int? x = 0;
  for (foo(x = null) in <Object>[() => x]) {}
  //   ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_WRITE
  // [cfe] Can't assign to this, so it can't be used in a for-in loop.
  //      ^
  // [analyzer] SYNTACTIC_ERROR.UNEXPECTED_TOKEN
  // [cfe] Unexpected token '('.
}

void unassignableForInElementTargetClosureInIterable() {
  int? x = 0;
  [for (foo(x = null) in <Object>[() => x]) 0];
  //    ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_WRITE
  // [cfe] Can't assign to this, so it can't be used in a for-in loop.
  //       ^
  // [analyzer] SYNTACTIC_ERROR.UNEXPECTED_TOKEN
  // [cfe] Unexpected token '('.
}

void unassignableForInTargetClosureInBody(List<int> list) {
  int? x = 0;
  for (foo(x = null) in list) () => x;
  //   ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_UNQUALIFIED_NAME_WRITE
  // [cfe] Can't assign to this, so it can't be used in a for-in loop.
  //      ^
  // [analyzer] SYNTACTIC_ERROR.UNEXPECTED_TOKEN
  // [cfe] Unexpected token '('.
}

void forInMetadata() {
  int? x = 0;
  () => x;
  for (@C(x = null) var y in <int>[]) print(y);
  //      ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //        ^
  // [cfe] Not a constant expression.
}

void forInElementMetadata() {
  int? x = 0;
  () => x;
  [for (@C(x = null) var y in <int>[]) y];
  //       ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //         ^
  // [cfe] Not a constant expression.
}

void forInMetadataClosure(List<int> list) {
  int? x = 0;
  for (@C(() => x) var y in (x = null, list).$2) print(y);
  //      ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Not a constant expression.
  //            ^
  // [cfe] Not a constant expression.
}

void forInMetadataWriteClosureInIterable() {
  int? x = 0;
  for (@C(x = null) var y in [() => x]) print(y);
  //      ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //        ^
  // [cfe] Not a constant expression.
}

void forInType() {
  int? x = 0;
  () => x;
  for (void Function([int a = (x = 1)]) y in <Never>[]) print(y);
  //                        ^
  // [analyzer] SYNTACTIC_ERROR.DEFAULT_VALUE_IN_FUNCTION_TYPE
  // [cfe] Can't have a default value in a function type.
  //                             ^
  // [cfe] Not a constant expression.
}

void patternForInMetadata() {
  int? x = 0;
  () => x;
  for (@C(x = null) var (y) in <int>[]) print(y);
  //      ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //        ^
  // [cfe] Not a constant expression.
}

void patternForInElementMetadata() {
  int? x = 0;
  () => x;
  [for (@C(x = null) var (y) in <int>[]) y];
  //       ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //         ^
  // [cfe] Not a constant expression.
}

void patternForInMetadataClosure(List<int> list) {
  int? x = 0;
  for (@C(() => x) var (y) in (x = null, list).$2) print(y);
  //      ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  // [cfe] Not a constant expression.
  //            ^
  // [cfe] Not a constant expression.
}

void patternForInMetadataWriteClosureInIterable() {
  int? x = 0;
  for (@C(x = null) var (y) in [() => x]) print(y);
  //      ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //        ^
  // [cfe] Not a constant expression.
}

void localFunctionMetadata() {
  int? x = 0;
  () => x;
  @C(x = null)
  // ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //   ^
  // [cfe] Not a constant expression.
  void g() {}
  g();
}

void localFunctionReturnType() {
  int? x = 0;
  () => x;
  void Function([int a = (x = 1)]) g() => throw 0;
  //                   ^
  // [analyzer] SYNTACTIC_ERROR.DEFAULT_VALUE_IN_FUNCTION_TYPE
  // [cfe] Can't have a default value in a function type.
  //                        ^
  // [cfe] Not a constant expression.
  g();
}

void localFunctionMetadataPromotionInClosure() {
  // The write in the metadata isn't inside `g`, so `x` isn't write captured,
  // and can be promoted inside a closure.
  int? x = 0;
  @C(x = null)
  // ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //   ^
  // [cfe] Not a constant expression.
  void g() {}
  g();
  () {
    if (x != null) x.isEven;
  };
}

void localFunctionReturnTypePromotionInClosure() {
  // The write in the return type isn't inside `g`, so `x` isn't write captured,
  // and can be promoted inside a closure.
  int? x = 0;
  void Function([int? a = (x = null)]) g() => throw 0;
  //                    ^
  // [analyzer] SYNTACTIC_ERROR.DEFAULT_VALUE_IN_FUNCTION_TYPE
  // [cfe] Can't have a default value in a function type.
  //                         ^
  // [cfe] Not a constant expression.
  g();
  () {
    if (x != null) x.isEven;
  };
}

void localFunctionMetadataPromotionInLoop(bool b) {
  // The write in the metadata isn't inside `g`, so `x` isn't write captured,
  // and can be promoted by assignment.
  int? x = 0;
  while (b) {
    @C(x = null)
    // ^^^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
    //   ^
    // [cfe] Not a constant expression.
    void g() {}
    g();
    x = 0;
    x.isEven;
  }
}

void localFunctionMetadataPromotionPreserved(int? x) {
  // The write in the metadata isn't inside `g`, and happens before the closure
  // is created. So with the experiment, the promotion is preserved inside the
  // closure.
  @C(x = null)
  // ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //   ^
  // [cfe] Not a constant expression.
  void g() {}
  g();
  if (x != null) () => x.isEven;
}

void localFunctionTypeParameterMetadataCaptured() {
  // The write in the metadata of the type parameter is inside `g`, so `x` is
  // write captured, and can't be promoted inside a closure. (The CFE doesn't
  // treat this write as captured.)
  int? x = 0;
  void g<@C(x = null) T>() {}
  //        ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_WITH_NON_CONSTANT_ARGUMENT
  //          ^
  // [cfe] Not a constant expression.
  g();
  () {
    if (x != null) x.isEven;
    //               ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  };
}

void localFunctionDefaultValueCaptured() {
  // The write in the default value is inside `g`, so `x` is write captured,
  // and can't be promoted inside a closure. (The CFE doesn't treat this write
  // as captured.)
  int? x = 0;
  void g([int? a = (x = null)]) {}
  //                ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_DEFAULT_VALUE
  //                  ^
  // [cfe] Not a constant expression.
  g();
  () {
    if (x != null) x.isEven;
    //               ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  };
}

void localFunctionBodyCaptured() {
  // The write in the body is inside `g`, so `x` is write captured, and can't
  // be promoted inside a closure.
  int? x = 0;
  void g() {
    x = null;
  }

  g();
  () {
    if (x != null) x.isEven;
    //               ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
    // [cfe] Property 'isEven' cannot be accessed on 'int?' because it is potentially null.
  };
}

main() {}
