// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Test chains of redirecting factories, where type arguments of the first
// target are specified, and type arguments of the next target are inferred.

import 'package:expect/expect.dart';

class A<T> {
  const A();
  const factory A.first() = A<T>.next;
  const factory A.next() = B;
}

class B<T> extends A<T> {
  const B();
}

// The type arguments change their order at every step.
class C<X, Y> {
  const C();
  const factory C.first() = D<Y, X>.next;
}

class D<X, Y> extends C<Y, X> {
  const D();
  const factory D.next() = E;
}

class E<X, Y> extends D<Y, X> {
  const E();
}

extension type const ET<T>(List<T> it) {
  const factory ET.first(List<T> it) = ET<T>.next;
  const factory ET.next(List<T> it) = ET;
}

// These casts are compile-time errors if wrong type arguments are inferred.
const constB = A<int>.first() as B<int>;
const constE = C<int, String>.first() as E<int, String>;
const constET = ET<int>.first([]) as List<int>;

void main() {
  Expect.identical(const B<int>(), constB);
  Expect.identical(const E<int, String>(), constE);
  Expect.identical(const <int>[], constET);

  Expect.type<B<int>>(A<int>.first());
  Expect.notType<B<String>>(A<int>.first());
  Expect.type<E<int, String>>(C<int, String>.first());
  Expect.identical(constET, ET<int>.first(const []));

  A<int> Function() tearOffA = A.first;
  Expect.type<B<int>>(tearOffA());
  Expect.notType<B<String>>(tearOffA());

  C<int, String> Function() tearOffC = C.first;
  Expect.type<E<int, String>>(tearOffC());

  ET<int> Function(List<int>) tearOffET = ET.first;
  Expect.identical(constET, tearOffET(const []));
}
