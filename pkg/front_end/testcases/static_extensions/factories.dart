// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class A {
  new generative();
}

extension E on A {
  factory named() => new A.generative();
  factory () => new A.generative();
  factory redirecting1() = A.generative;
  factory redirecting2() = E.named;
  factory redirecting3() = E;
  factory redirecting4() = E.redirecting1;
}

test() {
  new A.named();
  new A();
  new A.redirecting1();
  new A.redirecting2();
  new A.redirecting3();
  new A.redirecting4();
}
