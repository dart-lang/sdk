// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The type arguments of the target are specified, but the ones of the target of
// the target are inferred, and it is declared later.

extension type ET<X>(Object? it) {
  factory a(Object? it) = ET<X>.b;
  factory b(Object? it) = ET<X>.c;
  factory c(Object? it) = ET;
}

main() {
  expect(0, ET<int>.a(0).it);
  expect(0, (ET<int>.a)(0).it);
}

expect(expected, actual) {
  if (expected != actual) throw 'Expected $expected, actual $actual';
}
