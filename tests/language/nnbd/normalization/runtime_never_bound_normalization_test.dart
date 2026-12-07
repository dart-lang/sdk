// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65157
//
// All runtime `Type` objects represent **NORM**-alized types, so type
// parameters bounded by `Never` must normalize to `Never` on non-const
// runtime types (`.runtimeType`, reified type parameters, and closures),
// not only on constant `Type` literals.

import 'package:expect/expect.dart';

typedef D = void Function<T extends Never>(T);
typedef DNorm = void Function<T extends Never>(Never);

class Box<T> {
  Type get type => T;
}

void f<T extends Never>(T a) {}

void main() {
  final box = Box<D>();
  Expect.equals(D, box.type);
  Expect.equals(DNorm, box.type);
  Expect.equals(Box<D>, box.runtimeType);
  Expect.equals(Box<DNorm>, box.runtimeType);
  Expect.equals(D, f.runtimeType);
  Expect.equals(DNorm, f.runtimeType);
}
