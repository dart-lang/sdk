// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

// Inherited member signatures that are mutual subtypes, but whose normal forms
// can't be merged with NNBD_TOP_MERGE. The combined member signature is the
// signature from the first interface, as declared.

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
  method();
  set setter(value);
}

abstract class D3 implements B1, A1 {
  get getter;
  method();
  set setter(value);
}

// The parameter is covariant, because it's covariant in `B4`.
abstract class A4 {
  FutureOr<Future<Object>> method(Object? x);
}

abstract class B4 {
  Future<Object> method(covariant Object? x);
}

abstract class C4 implements A4, B4 {}

// `A5.method` and `B5.method` can be merged, but the result can't be merged
// with `C5.method`, so the signature of `A5.method` is used as declared.
abstract class A5 {
  FutureOr<Future<Object>> method(dynamic x);
}

abstract class B5 {
  FutureOr<Future<Object>> method(Object? x);
}

abstract class C5 {
  Future<Object> method(Object? x);
}

abstract class D5 implements A5, B5, C5 {}

// `L6.getter` isn't one of the most specific members.
abstract class L6 {
  Object get getter;
}

abstract class C6 implements L6, A1, B1 {}

abstract class D6 implements L6, B1, A1 {}

// The signature is used as declared: the parameter type is `FutureOr<Never>`,
// not `Future<Never>`.
abstract class A7 {
  FutureOr<Future<Object>> method(FutureOr<Never> x);
}

abstract class B7 {
  Future<Object> method(Future<Never> x);
}

abstract class C7 implements A7, B7 {}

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

test(C1 c1, D1 d1, C3 c3, D3 d3, C6 c6, D6 d6, F8 f8, G8 g8) {
  c1.getter.then((_) {}); // Error: `then` isn't defined for `FutureOr`.
  d1.getter.then((_) {}); // OK.
  c3.getter.then((_) {}); // Error: `then` isn't defined for `FutureOr`.
  d3.getter.then((_) {}); // OK.
  c6.getter.then((_) {}); // Error: `then` isn't defined for `FutureOr`.
  d6.getter.then((_) {}); // OK.
  f8.getter.then((_) {}); // Error: `then` isn't defined for `FutureOr`.
  g8.getter.then((_) {}); // OK.
}

main() {}
