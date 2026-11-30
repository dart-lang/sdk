// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// @dart = 3.14

typedef void F1();

typedef int F2(String s);

typedef T F3<T>(T t);

void requiredPositional(int g(String s)) {}

void optionalNamed({int g(String s)?}) {}

class A {
  int Function(String)? f;

  A(int this.f(String s));
}

class B extends A {
  B(int super.f(String s));
}

class C(final int g(String s));

void f(F1 f1, F2 f2, F3<int> f3) {}

main() {}
