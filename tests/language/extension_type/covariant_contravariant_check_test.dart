// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65154
//
// Extension types wrapping a class type parameter must still trigger
// covariant-by-class parameter checks and contravariant return checks.

import 'package:expect/expect.dart';

extension type ET<X>(X v) {}

extension type ETList<X>(List<X> xs) {}

class Box<T>(final ET<void Function(T)> fn) {
  void put(ET<T> x) {}
  void putList(ETList<T> xs) {}
  ET<void Function(T)> getFn() => fn;
}

// Prevents compilers from statically devirtualizing the upcast receiver.
@pragma('vm:never-inline')
@pragma('dart2js:never-inline')
@pragma('wasm:never-inline')
Box<Object> upcast(Box<int> box) => box;

void main() {
  final exact = Box<int>(ET((int i) {}));
  exact.put(ET<int>(1));
  exact.putList(ETList<int>(<int>[1]));
  exact.getFn().v(1);

  final box = upcast(exact);
  Expect.throwsTypeError(() => box.put(ET<Object>('not an int')));
  Expect.throwsTypeError(
    () => box.putList(ETList<Object>(<Object>['not an int'])),
  );
  Expect.throwsTypeError(() => box.getFn());
  Expect.throwsTypeError(() => box.getFn);
  Expect.throwsTypeError(() => box.fn);
}
