// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class A {
  Never operator ==(Object other) => /*Never*/ throw /*String!*/ 'error';
  Never alwaysThrows() => /*Never*/ throw /*String!*/ 'error';
}

class B extends A {
  // Expected static type: `bool` per Dart Language Specification §17.27
  // ("Equality"), since `super == x` evaluates to `false` when `x` is `null`
  // without invoking `A.operator ==`.
  bool eq(Object? x) => super /*invoke: bool!*/ /*B!*/ == /*Object?*/ x;

  // Non-`==` super calls still preserve a `Never` return type.
  Never fail() => super. /*invoke: Never*/ /*B!*/ alwaysThrows();
}

mixin M on A {
  // Expected static type: `bool` per Dart Language Specification §17.27
  // ("Equality"), for `super == x` inside a mixin.
  bool eq(Object? x) => super /*invoke: bool!*/ /*M!*/ == /*Object?*/ x;

  // Non-`==` super calls inside a mixin still preserve a `Never` return type.
  Never fail() => super. /*invoke: Never*/ /*M!*/ alwaysThrows();
}

Object? x;

// Expected static type: `bool` per Dart Language Specification §17.27
// ("Equality"), since `A() == x` evaluates to `false` when `x` is `null`
// without invoking `A.operator ==`.
bool testEqualsCall() => /*A!*/ A() /*invoke: bool!*/ == /*Object?*/ x;

// Expected static type: `Never` per Null Safety feature specification
// ("Expression typing"), since the LHS has a bottom type.
Never testBottomReceiver<T extends Never>(Never n, T t) {
  /*Never*/
  n /*invoke: Never*/ == /*Object?*/ x;
  return /*T!*/ t /*invoke: Never*/ == /*Object?*/ x;
}
