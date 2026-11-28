// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=remove-old-function-syntax

// The function type syntax for parameters and typedefs is allowed when the
// `remove-old-function-syntax` feature is enabled.

import "package:expect/expect.dart";

typedef NewTypedef = int Function(String s);

typedef NewGenericTypedef<T> = T Function(T t);

typedef NewGenericFunction = T Function<T>(T t);

typedef ListOfInts = List<int>;

int topLevel(int Function(String s) f) => f('abc');

int? nullable([int Function(String s)? f]) => f?.call('abc');

class A {
  final int Function(String) f;

  A(int Function(String s) this.f);
}

class B extends A {
  B(int Function(String s) super.f);
}

class C(final int Function(String s) f);

extension type ET(int Function(String s) f) {}

T identityFunction<T>(T t) => t;

int length(String s) => s.length;

void main() {
  NewTypedef newTypedef = length;
  Expect.equals(3, newTypedef('abc'));

  NewGenericTypedef<int> newGenericTypedef = identityFunction;
  Expect.equals(1, newGenericTypedef(1));

  NewGenericFunction newGenericFunction = identityFunction;
  Expect.equals(1, newGenericFunction(1));

  ListOfInts listOfInts = [1];
  Expect.equals(1, listOfInts.single);

  Expect.equals(3, topLevel(length));
  Expect.equals(null, nullable());
  Expect.equals(3, nullable(length));
  Expect.equals(3, A(length).f('abc'));
  Expect.equals(3, B(length).f('abc'));
  Expect.equals(3, C(length).f('abc'));
  Expect.equals(3, ET(length).f('abc'));
}
