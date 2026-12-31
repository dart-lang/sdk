// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that a type with a record type as a type argument can be super-bounded.
//
// A type is super-bounded if it satisfies its bounds after the top types in
// covariant positions are replaced with `Never`, and `Never` in contravariant
// positions is replaced with `Object?`. Fields of record types are covariant.
//
// See also super_bounded_error_test.dart.

import 'package:expect/expect.dart';

class A<T extends (num, {num f})> {}

class ANullable<T extends (num,)?> {}

class ANested<T extends (List<num>,)> {}

class AFunction<T extends void Function((num, {num f}))> {}

class AFBounded<T extends (AFBounded<T>?,)> {}

A<(dynamic, {dynamic f})>? a1 = A<(int, {double f})>();
A<(Object?, {void f})>? a2 = A<(int, {double f})>();
A<(dynamic, {int f})>? a3 = A<(int, {int f})>();

ANullable<(dynamic,)?>? aNullable1 = ANullable<(int,)?>();
ANullable<(void,)?>? aNullable2 = ANullable<(int,)>();

ANested<(List<dynamic>,)>? aNested = ANested<(List<int>,)>();

AFunction<void Function((Never, {Never f}))>? aFunction =
    AFunction<void Function((num, {num f}))>();

AFBounded<(dynamic,)>? aFBounded1 = AFBounded<(Never,)>();
AFBounded? aFBounded2 = AFBounded<(Never,)>();

void main() {
  Expect.type<A<(int, {double f})>>(a1);
  Expect.type<A<(int, {double f})>>(a2);
  Expect.type<A<(int, {int f})>>(a3);
  Expect.type<ANullable<(int,)?>>(aNullable1);
  Expect.type<ANullable<(int,)>>(aNullable2);
  Expect.type<ANested<(List<int>,)>>(aNested);
  Expect.type<AFunction<void Function((num, {num f}))>>(aFunction);
  Expect.type<AFBounded<(Never,)>>(aFBounded1);
  Expect.type<AFBounded<(Never,)>>(aFBounded2);
}
