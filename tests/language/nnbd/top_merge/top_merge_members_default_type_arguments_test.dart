// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Test the default type arguments of a combined member signature, when the
/// inherited signatures are generic and an omitted bound (whose default type
/// argument is `dynamic`) is combined with `Object?` or `dynamic`.
///
/// If the `NNBD_TOP_MERGE` of the signatures is equal to the first signature,
/// treating an omitted bound as `Object?`, the first signature is used, with
/// its default type arguments. Otherwise, the default type arguments are the
/// `NNBD_TOP_MERGE` of the default type arguments of the signatures. So the
/// default type arguments can depend on the order of the superinterfaces.
///
/// See https://github.com/dart-lang/language/issues/4876.

import 'package:expect/static_type_helper.dart';

// `Exactly<...>` can't distinguish `dynamic` from `Object?`, since they are
// mutual subtypes. So the tests use this extension, which applies to an
// expression of type `Object?` (giving `int`), but not to one of type
// `dynamic` (giving `dynamic`). The expression is wrapped in a list literal,
// because `.expectStaticType` on a `dynamic` receiver is a dynamic call.
extension on Object? {
  int get isObjectQuestion => 0;
}

// The types are equal, treating an omitted bound as `Object?`.
abstract class A1 {
  T foo<T>();
}

abstract class B1 {
  T foo<T extends Object?>();
}

abstract class A1B1 implements A1, B1 {}

abstract class B1A1 implements B1, A1 {}

// The parameter types differ, so the merged signature is used.
abstract class A2 {
  T foo<T>(dynamic x);
}

abstract class B2 {
  T foo<T extends Object?>(Object? x);
}

abstract class A2B2 implements A2, B2 {}

abstract class B2A2 implements B2, A2 {}

// The types are equal.
abstract class A3 {
  T foo<T>();
}

abstract class B3 {
  T foo<T extends dynamic>();
}

abstract class A3B3 implements A3, B3 {}

abstract class B3A3 implements B3, A3 {}

// The parameter types differ, so the merged signature is used.
abstract class A4 {
  T foo<T>(void x);
}

abstract class B4 {
  T foo<T extends dynamic>(dynamic x);
}

abstract class A4B4 implements A4, B4 {}

abstract class B4A4 implements B4, A4 {}

// The parameter types differ, but the merged signature is equal to `A5.foo`,
// treating an omitted bound as `Object?`.
abstract class A5 {
  List<T> foo<T>(Object? x);
}

abstract class B5 {
  List<T> foo<T extends Object?>(dynamic x);
}

abstract class A5B5 implements A5, B5 {}

abstract class B5A5 implements B5, A5 {}

// The merged signature is equal to `B6.foo`.
abstract class A6 {
  List<T> foo<T>(dynamic x);
}

abstract class B6 {
  List<T> foo<T extends Object?>(Object? x);
}

abstract class A6B6 implements A6, B6 {}

// The merged signature is equal to `A7.foo` and to `B7.foo`, but not to
// `C7.foo`.
abstract class A7 {
  T foo<T>(Object? x);
}

abstract class B7 {
  T foo<T extends Object?>(Object? x);
}

abstract class C7 {
  T foo<T extends Object?>(dynamic x);
}

abstract class A7B7C7 implements A7, B7, C7 {}

abstract class B7A7C7 implements B7, A7, C7 {}

abstract class C7A7B7 implements C7, A7, B7 {}

void test(
  A1B1 a1b1,
  B1A1 b1a1,
  A2B2 a2b2,
  B2A2 b2a2,
  A3B3 a3b3,
  B3A3 b3a3,
  A4B4 a4b4,
  B4A4 b4a4,
  A5B5 a5b5,
  B5A5 b5a5,
  A6B6 a6b6,
  A7B7C7 a7b7c7,
  B7A7C7 b7a7c7,
  C7A7B7 c7a7b7,
) {
  // `dynamic`.
  [a1b1.foo().isObjectQuestion].expectStaticType<Exactly<List<dynamic>>>();
  [a3b3.foo().isObjectQuestion].expectStaticType<Exactly<List<dynamic>>>();
  [b3a3.foo().isObjectQuestion].expectStaticType<Exactly<List<dynamic>>>();
  [a4b4.foo(0).isObjectQuestion].expectStaticType<Exactly<List<dynamic>>>();
  [b4a4.foo(0).isObjectQuestion].expectStaticType<Exactly<List<dynamic>>>();
  [a5b5.foo(0).first.isObjectQuestion]
      .expectStaticType<Exactly<List<dynamic>>>();
  [a7b7c7.foo(0).isObjectQuestion].expectStaticType<Exactly<List<dynamic>>>();

  // `Object?`.
  [b1a1.foo().isObjectQuestion].expectStaticType<Exactly<List<int>>>();
  [a2b2.foo(0).isObjectQuestion].expectStaticType<Exactly<List<int>>>();
  [b2a2.foo(0).isObjectQuestion].expectStaticType<Exactly<List<int>>>();
  [b5a5.foo(0).first.isObjectQuestion].expectStaticType<Exactly<List<int>>>();
  [a6b6.foo(0).first.isObjectQuestion].expectStaticType<Exactly<List<int>>>();
  [b7a7c7.foo(0).isObjectQuestion].expectStaticType<Exactly<List<int>>>();
  [c7a7b7.foo(0).isObjectQuestion].expectStaticType<Exactly<List<int>>>();

  // In each case, the type is a top type, not some other type.
  [a1b1.foo()].expectStaticType<Exactly<List<Object?>>>();
  [b1a1.foo()].expectStaticType<Exactly<List<Object?>>>();
  [a2b2.foo(0)].expectStaticType<Exactly<List<Object?>>>();
  [b2a2.foo(0)].expectStaticType<Exactly<List<Object?>>>();
  [a3b3.foo()].expectStaticType<Exactly<List<Object?>>>();
  [b3a3.foo()].expectStaticType<Exactly<List<Object?>>>();
  [a4b4.foo(0)].expectStaticType<Exactly<List<Object?>>>();
  [b4a4.foo(0)].expectStaticType<Exactly<List<Object?>>>();
  a5b5.foo(0).expectStaticType<Exactly<List<Object?>>>();
  b5a5.foo(0).expectStaticType<Exactly<List<Object?>>>();
  a6b6.foo(0).expectStaticType<Exactly<List<Object?>>>();
  [a7b7c7.foo(0)].expectStaticType<Exactly<List<Object?>>>();
  [b7a7c7.foo(0)].expectStaticType<Exactly<List<Object?>>>();
  [c7a7b7.foo(0)].expectStaticType<Exactly<List<Object?>>>();
}

void main() {}
