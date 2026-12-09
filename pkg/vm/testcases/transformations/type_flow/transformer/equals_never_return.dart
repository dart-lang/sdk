// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class A {
  Never operator ==(Object other) => throw 'boom';
}

class B extends A {
  bool eq(Object? x) => super == x;
}

Object? x;

// Expected behavior: evaluates to `false` and calls `print` (must not be
// treated as unreachable by TFA).
// Determined from Dart Language Specification §17.27 ("Equality"): evaluating
// `e1 == e2` evaluates `A()` (returns an `A` without throwing) and `x` (`null`),
// then short-circuits to `false` without invoking `A.operator ==`; the static
// type of the equality expression is `bool`.
void testEqualsCall() {
  print(A() == x);
}

// Expected behavior: evaluates to `false` and calls `print` (must not be
// treated as unreachable by TFA).
// Determined from Dart Language Specification §17.27 ("Equality"): evaluating
// `super == e` evaluates `x` (`null`), then short-circuits to `false` without
// invoking `A.operator ==`; the static type of the equality expression is
// `bool`.
void testSuperEquals() {
  print(B().eq(null));
}

void main() {
  testEqualsCall();
  testSuperEquals();
}
