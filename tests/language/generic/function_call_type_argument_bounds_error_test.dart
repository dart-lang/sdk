// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that explicit type arguments are checked against the bounds of the
// type parameters when a function-typed value is invoked through `call`, and
// when the type of the invoked value is a type variable with a function type
// as its bound.

void callMethod(void Function<T extends num>() f) {
  f.call<int>();
  f.call<String>();
  //^
  // [cfe] Type argument 'String' doesn't conform to the bound 'num' of the type variable 'T' on 'call'.
  //     ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

  f..call<int>();
  f..call<String>();
  // ^
  // [cfe] Type argument 'String' doesn't conform to the bound 'num' of the type variable 'T' on 'call'.
  //      ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS
}

void callMethodNullAware(void Function<T extends num>()? f) {
  f?.call<int>();
  f?.call<String>();
  // ^
  // [cfe] Type argument 'String' doesn't conform to the bound 'num' of the type variable 'T' on 'call'.
  //      ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

  f?..call<int>();
  f?..call<String>();
  //  ^
  // [cfe] Type argument 'String' doesn't conform to the bound 'num' of the type variable 'T' on 'call'.
  //       ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS
}

void callMethodFBounded(void Function<T extends Comparable<T>>() f) {
  f.call<String>();
  f.call<Object>();
  //^
  // [cfe] Type argument 'Object' doesn't conform to the bound 'Comparable<T>' of the type variable 'T' on 'call'.
  //     ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS
}

void topLevelFunction<T extends num>() {}

void callMethodOfTopLevelFunction() {
  topLevelFunction.call<int>();
  topLevelFunction.call<String>();
  //               ^
  // [cfe] Type argument 'String' doesn't conform to the bound 'num' of the type variable 'T' on 'call'.
  //                    ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS
}

void typeVariable<F extends void Function<T extends num>()>(F f) {
  f<int>();
  f<String>();
  // [error column 4]
  // [cfe] Type argument 'String' doesn't conform to the bound 'num' of the type variable 'T' on 'call'.
  //^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

  f.call<int>();
  f.call<String>();
  //^
  // [cfe] Type argument 'String' doesn't conform to the bound 'num' of the type variable 'T' on 'call'.
  //     ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS
}

extension E on void Function<T extends num>() {
  void callMethodImplicitThis() {
    call<int>();
    call<String>();
    // [error column 5]
    // [cfe] Type argument 'String' doesn't conform to the bound 'num' of the type variable 'T' on 'call'.
    //   ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS
  }
}

void main() {}
