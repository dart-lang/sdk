// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The initializers are inferred before errors in the factories are reported.

class C<T> {
  C();
  const C.constant();

  factory C.cycle1() = C<T>.cycle2;
  factory C.cycle2() = C<T>.cycle1;
  factory C.toCycle() = C<T>.cycle1;
  const factory C.constCycle1() = C<T>.constCycle2;
  const factory C.constCycle2() = C<T>.constCycle1;

  factory C.redirecting() = C<T>;
  factory C.wrongCount() = C<T, int>.redirecting;
  factory C.toWrongCount() = C<T>.wrongCount;
  factory C.wrongCountOfConstructor() = C<T, int>;
}

class D {
  D();

  factory D.redirecting() = D;
  factory D.wrongCount() = D<int>.redirecting;
}

var cycle = C<int>.cycle1();
var toCycle = C<int>.toCycle();
const constCycle = C<int>.constCycle1();
var wrongCount = C<int>.wrongCount();
var toWrongCount = C<int>.toWrongCount();
var wrongCountOfConstructor = C<int>.wrongCountOfConstructor();
var wrongCountNotGeneric = D.wrongCount();

test() {
  C<int>.cycle1();
  C<int>.wrongCount();
  C<int>.toWrongCount();
  D.wrongCount();
}
