// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65158
//
// Record equality is defined fieldwise, so a record containing `double.nan`
// or any other non-reflexive field must not compare equal to itself.

import 'package:expect/expect.dart';

class NonReflexive {
  @override
  bool operator ==(Object other) => false;

  @override
  int get hashCode => 0;
}

// Prevents compilers from constant-folding record creation or statically
// proving identity/equality at the call site.
@pragma('vm:never-inline')
@pragma('dart2js:never-inline')
@pragma('wasm:never-inline')
(R,) make1<R>(R value) => (value,);

@pragma('vm:never-inline')
@pragma('dart2js:never-inline')
@pragma('wasm:never-inline')
(int, R) make2<R>(int a, R b) => (a, b);

@pragma('vm:never-inline')
@pragma('dart2js:never-inline')
@pragma('wasm:never-inline')
(int, int, int, R) make4<R>(int a, int b, int c, R d) => (a, b, c, d);

@pragma('vm:never-inline')
@pragma('dart2js:never-inline')
@pragma('wasm:never-inline')
({R a}) makeNamed<R>(R value) => (a: value);

void main() {
  // Establish the non-reflexive premise and keep `Expect.notEquals`
  // polymorphic across non-record types.
  const nan = double.nan;
  final nr = NonReflexive();
  Expect.notEquals(nan, nan);
  Expect.notEquals(nr, nr);

  // Check both direct `==` (possibly inlined) and `Expect.notEquals`
  // (polymorphic `Object.==`) across 1-, 2-, 4-element, and named shapes.
  final r1 = make1(nan);
  Expect.isFalse(r1 == r1);
  Expect.notEquals(r1, r1);
  Expect.isFalse(r1 == make1(nan));
  Expect.notEquals(r1, make1(nan));

  final r2 = make2(1, nan);
  Expect.isFalse(r2 == r2);
  Expect.notEquals(r2, r2);

  final r4 = make4(1, 2, 3, nan);
  Expect.isFalse(r4 == r4);
  Expect.notEquals(r4, r4);

  final rn = makeNamed(nan);
  Expect.isFalse(rn == rn);
  Expect.notEquals(rn, rn);
  Expect.isFalse(rn == makeNamed(nan));
  Expect.notEquals(rn, makeNamed(nan));

  final rc1 = make1(nr);
  Expect.isFalse(rc1 == rc1);
  Expect.notEquals(rc1, rc1);
  Expect.isFalse(rc1 == make1(NonReflexive()));
  Expect.notEquals(rc1, make1(NonReflexive()));

  final rc2 = make2(1, nr);
  Expect.isFalse(rc2 == rc2);
  Expect.notEquals(rc2, rc2);

  final rc4 = make4(1, 2, 3, nr);
  Expect.isFalse(rc4 == rc4);
  Expect.notEquals(rc4, rc4);

  // Nested record: recursive equality must also not short-circuit on identity.
  final (int, (double,)) nested = make2(1, r1);
  Expect.isFalse(nested == nested);
  Expect.notEquals(nested, nested);

  // Positive controls.
  final ok1 = make1(1.0);
  Expect.isTrue(ok1 == ok1);
  Expect.equals(make1(1.0), ok1);
  final ok2 = make2(1, 2.0);
  Expect.isTrue(ok2 == ok2);
  Expect.equals(make2(1, 2.0), ok2);
  final ok4 = make4(1, 2, 3, 4.0);
  Expect.isTrue(ok4 == ok4);
  Expect.equals(make4(1, 2, 3, 4.0), ok4);
}
