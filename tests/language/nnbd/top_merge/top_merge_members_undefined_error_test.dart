// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Test that when a class inherits member signatures that are mutual subtypes,
/// but whose normal forms can't be merged with NNBD_TOP_MERGE, the program is
/// accepted, and the combined member signature is the signature from the
/// first interface (https://github.com/dart-lang/sdk/issues/65233).

import 'dart:async';

abstract class A1 {
  FutureOr<Future<Object>> get getter;
  FutureOr<Future<Object>> method();
  set setter(FutureOr<Future<Object>> value);
}

abstract class B1 {
  Future<Object> get getter;
  Future<Object> method();
  set setter(Future<Object> value);
}

abstract class C1 implements A1, B1 {}

abstract class D1 implements B1, A1 {}

abstract class A2<X extends Null> {
  X? get getter;
  X? method(X? x);
  set setter(X? value);
}

abstract class B2 {
  Null get getter;
  Null method(Null x);
  set setter(Null value);
}

abstract class C2<X extends Null> implements A2<X>, B2 {}

abstract class D2<X extends Null> implements B2, A2<X> {}

// Override inference uses the signature from the first interface.
abstract class C3 implements A1, B1 {
  get getter;
}

abstract class D3 implements B1, A1 {
  get getter;
}

// The parameter of `C4.method` is covariant, because it's covariant in
// `B4.method`, so `D4.method` can narrow its type.
abstract class A4 {
  FutureOr<Future<Object>> method(Object? x);
}

abstract class B4 {
  Future<Object> method(covariant Object? x);
}

abstract class C4 implements A4, B4 {}

abstract class D4 extends C4 {
  FutureOr<Future<Object>> method(int x);
}

// `L6.getter` isn't one of the most specific members, so it doesn't count as
// the first interface.
abstract class L6 {
  Object get getter;
}

abstract class C6 implements L6, A1, B1 {}

abstract class D6 implements L6, B1, A1 {}

// For extension types, the first superinterface in declaration order is used,
// whether it's a class or an extension type.
extension type E8(A1 it) implements A1 {}

extension type F8(C1 it) implements E8, B1 {}

extension type G8(C1 it) implements B1, E8 {}

// https://github.com/dart-lang/sdk/issues/51231
mixin CvModelMixin implements CvModel {
  @override
  CvField<T>? field<T>(String name) {
    return null;
  }
}

class CvField<T> {}

abstract class CvModel {
  CvField<T>? field<T extends Object?>(String name);
}

abstract class CvModelBase with CvModelMixin {}

abstract class MyModel implements CvModel {}

mixin MyModelMixin implements MyModel {}

abstract class MyModelBase extends CvModelBase
    with MyModelMixin
    implements MyModel {}

void test(C1 c1, D1 d1, C2<Null> c2, D2<Null> d2, MyModelBase m) {
  // The signatures from `A1` (for `C1`) and `B1` (for `D1`) are used.
  // `FutureOr` has no `then` method, and with the context type
  // `FutureOr<Future<Object>>`, `Future.value` is inferred as
  // `Future<Future<Object>>.value`, which doesn't accept `0`.
  c1.getter.then((_) {});
  //        ^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_INSTANCE_MEMBER_READ
  // [cfe] The method 'then' isn't defined for the type 'FutureOr<Future<Object>>'.
  c1.method().then((_) {});
  //          ^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_INSTANCE_MEMBER_READ
  // [cfe] The method 'then' isn't defined for the type 'FutureOr<Future<Object>>'.
  d1.getter.then((_) {});
  d1.method().then((_) {});
  c1.setter = Future.value(0);
  //                       ^
  // [analyzer] COMPILE_TIME_ERROR.ARGUMENT_TYPE_NOT_ASSIGNABLE
  // [cfe] The argument type 'int' can't be assigned to the parameter type 'FutureOr<Future<Object>>?'.
  d1.setter = Future.value(0);

  Null n1 = c2.getter;
  Null n2 = c2.method(null);
  Null n3 = d2.getter;
  Null n4 = d2.method(null);
  c2.setter = null;
  d2.setter = null;

  CvField<int>? f = m.field<int>('');
}

void test2(C3 c3, D3 d3, C6 c6, D6 d6, F8 f8, G8 g8) {
  c3.getter.then((_) {});
  //        ^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_INSTANCE_MEMBER_READ
  // [cfe] The method 'then' isn't defined for the type 'FutureOr<Future<Object>>'.
  d3.getter.then((_) {});
  c6.getter.then((_) {});
  //        ^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_INSTANCE_MEMBER_READ
  // [cfe] The method 'then' isn't defined for the type 'FutureOr<Future<Object>>'.
  d6.getter.then((_) {});
  f8.getter.then((_) {});
  //        ^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_INSTANCE_MEMBER_READ
  // [cfe] The method 'then' isn't defined for the type 'FutureOr<Future<Object>>'.
  g8.getter.then((_) {});
}

main() {}
