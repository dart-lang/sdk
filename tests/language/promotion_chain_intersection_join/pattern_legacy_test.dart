// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that when the `promotion-chain-intersection-join` feature flag is
// disabled, a pattern that promotes its scrutinee more than once computes each
// promotion relative to the scrutinee's type before the pattern, rather than
// its current type. See https://github.com/dart-lang/sdk/issues/64812.

// @dart=3.14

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

void insideBranchUnrelated(Object? v) {
  if (v case B() && I()) {
    // The promotion chain is `[B, I]`.
    v.expectStaticType<Exactly<I>>();
  }
}

void insideBranchSupertype(Object? v) {
  if (v case B() && A(foo: 0)) {
    // The promotion chain is `[B, A]`.
    v.expectStaticType<Exactly<A>>();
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
      // factors `Future<num>` out of `FutureOr<num>?`, producing `num?`.
      v.expectStaticType<Exactly<num?>>();
  }
}

void guardThenNullCheck(Object? v) {
  switch (v) {
    case _ when v is! int?:
      return;
    case _?:
      // The guard promotes `v` to `int?`, but the null check promotes `v`'s
      // type before the pattern (`Object?`) to `Object`.
      v.expectStaticType<Exactly<Object>>();
    default:
  }
}

void propertyInsideBranchUnrelated(C c) {
  if (c._f case B() && I()) {
    c._f.expectStaticType<Exactly<I>>();
  }
}

void propertyInsideBranchSupertype(C c) {
  if (c._f case B() && A(foo: 0)) {
    c._f.expectStaticType<Exactly<A>>();
  }
}

void propertySwitchCases(D d) {
  switch (d._f) {
    case null:
      return;
    case Future<num>():
      return;
    default:
      d._f.expectStaticType<Exactly<num?>>();
  }
}

void main() {
  for (var v in [null, 0, A(), B(), BI()]) {
    insideBranchUnrelated(v);
    insideBranchSupertype(v);
    guardThenNullCheck(v);
    propertyInsideBranchUnrelated(C(v));
    propertyInsideBranchSupertype(C(v));
  }
  for (var v in <FutureOr<num>?>[null, 0, Future<num>.value(0)]) {
    switchCases(v);
    propertySwitchCases(D(v));
  }
}
