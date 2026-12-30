// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The type arguments of the first target are specified, and the ones of the
// next target are inferred.

class A<T> {
  A();
  factory A.first() = A<T>.next;
  factory A.next() = B;
}

class B<T> extends A<T> {}

main() {
  A<int> Function() tearOff = A.first;
  expect(true, tearOff() is B<int>);
  expect(true, new A<String>.first() is B<String>);
}

expect(expected, actual) {
  if (expected != actual) throw 'Expected $expected, actual $actual';
}
