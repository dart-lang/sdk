// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class A {
  new generative();
}

extension E on A {
  factory named() => new A.generative();
  factory () => new A.generative();
  factory redirecting() = named;
}

test() {
  new A.named();
  new A();
  new A.redirecting();
}
