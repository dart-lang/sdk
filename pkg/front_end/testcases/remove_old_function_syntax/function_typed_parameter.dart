// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

void requiredPositional(int g(String s)) {}

void optionalPositional([int g(String s)?]) {}

void optionalNamed({int g(String s)?}) {}

void requiredNamed({required int g(String s)}) {}

void generic(T g<T>(T t)) {}

void noReturnType(g(x)) {}

class A {
  int Function(String)? f;

  A(int this.f(String s));
}

class B extends A {
  B(int super.f(String s));
}

class C(final int g(String s));

main() {}
