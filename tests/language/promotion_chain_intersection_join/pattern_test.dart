// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that when a pattern promotes its scrutinee more than once, each
// promotion is computed relative to the scrutinee's current type, as it would
// be for an equivalent sequence of `is` checks, so that the enhanced promotion
// chain join algorithm (https://github.com/dart-lang/language/issues/4757)
// doesn't depend on the order of the control flow paths being joined. See
// https://github.com/dart-lang/sdk/issues/64812.

import 'dart:async';

import 'package:expect/static_type_helper.dart';

abstract interface class I {
  void iMethod();
}

class A {
  int get foo => 0;
}

class B extends A {}

class BI extends B implements I {
  void iMethod() {}
}

class C {
  final Object? _f;
  C(this._f);
}

class D {
  final FutureOr<num>? _f;
  D(this._f);
}

// `v case X() && I()` promotes `v` to `X`, but not to `I`, since `I` isn't a
// subtype of `X`. So the promotion chains in the two branches are `[B]` and
// `[A]`, and their join is `[]`, regardless of the order of the branches.

void thenBElseA(Object? v, bool flag) {
  if (flag) {
    if (v case B() && I()) {
    } else {
      return;
    }
  } else {
    if (v case A() && I()) {
    } else {
      return;
    }
  }
  v.expectStaticType<Exactly<Object?>>();
}

void thenAElseB(Object? v, bool flag) {
  if (flag) {
    if (v case A() && I()) {
    } else {
      return;
    }
  } else {
    if (v case B() && I()) {
    } else {
      return;
    }
  }
  v.expectStaticType<Exactly<Object?>>();
}

void insideBranchUnrelated(Object? v) {
  if (v case B() && I()) {
    v.expectStaticType<Exactly<B>>();
  }
}

void insideBranchSupertype(Object? v) {
  if (v case B() && A(foo: 0)) {
    // `A` isn't a subtype of `B`, so `v` remains promoted to `B`.
    v.expectStaticType<Exactly<B>>();
  }
}

void switchCases(FutureOr<num>? v) {
  switch (v) {
    case null:
      return;
    case Future<num>():
      return;
    default:
      // The first case promotes `v` to `FutureOr<num>`, and the second case
      // factors `Future<num>` out of that, producing `num`.
      v.expectStaticType<Exactly<num>>();
  }
}

void guardThenNullCheck(Object? v) {
  switch (v) {
    case _ when v is! int?:
      return;
    case _?:
      // The guard promotes `v` to `int?`, and the null check promotes that to
      // `int`.
      v.expectStaticType<Exactly<int>>();
    default:
  }
}

int guardThenTypeTest(Object? v) => switch (v) {
  _ when v is! B => 0,
  A() => 1,
  // When the guard is false, `v` is promoted to `B`, so this case can't be
  // reached. But exhaustiveness analysis ignores guards, so it requires this
  // case, and flow analysis considers it reachable.
  _ => 2,
};

// The same tests, for a promotable field.

void propertyThenBElseA(C c, bool flag) {
  if (flag) {
    if (c._f case B() && I()) {
    } else {
      return;
    }
  } else {
    if (c._f case A() && I()) {
    } else {
      return;
    }
  }
  c._f.expectStaticType<Exactly<Object?>>();
}

void propertyThenAElseB(C c, bool flag) {
  if (flag) {
    if (c._f case A() && I()) {
    } else {
      return;
    }
  } else {
    if (c._f case B() && I()) {
    } else {
      return;
    }
  }
  c._f.expectStaticType<Exactly<Object?>>();
}

void propertyInsideBranchUnrelated(C c) {
  if (c._f case B() && I()) {
    c._f.expectStaticType<Exactly<B>>();
  }
}

void propertyInsideBranchSupertype(C c) {
  if (c._f case B() && A(foo: 0)) {
    c._f.expectStaticType<Exactly<B>>();
  }
}

void propertySwitchCases(D d) {
  switch (d._f) {
    case null:
      return;
    case Future<num>():
      return;
    default:
      d._f.expectStaticType<Exactly<num>>();
  }
}

void main() {
  for (var v in [null, 0, A(), B(), BI()]) {
    for (var flag in [true, false]) {
      thenBElseA(v, flag);
      thenAElseB(v, flag);
      propertyThenBElseA(C(v), flag);
      propertyThenAElseB(C(v), flag);
    }
    insideBranchUnrelated(v);
    insideBranchSupertype(v);
    guardThenNullCheck(v);
    guardThenTypeTest(v);
    propertyInsideBranchUnrelated(C(v));
    propertyInsideBranchSupertype(C(v));
  }
  for (var v in <FutureOr<num>?>[null, 0, Future<num>.value(0)]) {
    switchCases(v);
    propertySwitchCases(D(v));
  }
}
