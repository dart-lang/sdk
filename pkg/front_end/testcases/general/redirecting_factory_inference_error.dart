// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The type arguments of the target can't be inferred, because the numbers of
// formal parameters are different. The target also has a different number of
// type parameters than the class with the factory.

class C<X, Y> {
  C();
  factory C.toFewer(X x) = D1;
  factory C.toMore(X x) = D3;
  factory C.toFewerFactory(X x) = D1.redirecting;
  factory C.toMoreFactory(X x) = D3.redirecting;
}

class D1<X> extends C<X, int> {
  D1();
  factory D1.redirecting() = E1;
}

class E1<X> extends D1<X> {}

class D3<X, Y, Z> extends C<X, Y> {
  D3();
  factory D3.redirecting() = E3;
}

class E3<X, Y, Z> extends D3<X, Y, Z> {}
