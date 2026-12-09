// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=remove-old-function-syntax

// The old syntax for function-typed parameters and function typedefs is
// allowed in language versions before `remove-old-function-syntax`, even when
// the experiment is enabled.

// @dart = 3.14

import "package:expect/expect.dart";

typedef int OldTypedef(String s);

typedef T OldGenericTypedef<T>(T t);

int topLevel(int f(String s)) => f('abc');

int generic(T f<T>(T t)) => f(3);

int? nullable([int f(String s)?]) => f?.call('abc');

class A {
  final int Function(String) f;

  A(int this.f(String s));
}

class B extends A {
  B(int super.f(String s));
}

T identityFunction<T>(T t) => t;

int length(String s) => s.length;

void main() {
  OldTypedef oldTypedef = length;
  Expect.equals(3, oldTypedef('abc'));

  OldGenericTypedef<int> oldGenericTypedef = identityFunction;
  Expect.equals(1, oldGenericTypedef(1));

  Expect.equals(3, topLevel(length));
  Expect.equals(3, generic(identityFunction));
  Expect.equals(null, nullable());
  Expect.equals(3, nullable(length));
  Expect.equals(3, A(length).f('abc'));
  Expect.equals(3, B(length).f('abc'));
}
