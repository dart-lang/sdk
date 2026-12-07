// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65153
//
// `FutureOr<int?>` is not a subtype of `Object`, because `Null` is not a
// subtype of `Object`.

import 'dart:async';

import 'package:expect/expect.dart';

class Box<T> {}

// Prevents compilers from statically folding type tests on known concrete types.
@pragma('vm:never-inline')
@pragma('dart2js:never-inline')
@pragma('wasm:never-inline')
Object upcast(Object x) => x;

void main() {
  final list = upcast(<FutureOr<int?>>[null]);
  Expect.notType<List<Object>>(list);
  Expect.notType<List<FutureOr<Object>>>(list);
  Expect.throwsTypeError(() => list as List<Object>);
  Expect.throwsTypeError(() => list as List<FutureOr<Object>>);
  Expect.type<List<Object?>>(list);

  final box = upcast(Box<FutureOr<int?>>());
  Expect.notType<Box<Object>>(box);
  Expect.notType<Box<FutureOr<Object>>>(box);
  Expect.throwsTypeError(() => box as Box<Object>);
  Expect.type<Box<Object?>>(box);

  final nonNullList = upcast(<FutureOr<int>>[1]);
  Expect.type<List<Object>>(nonNullList);
  Expect.type<List<FutureOr<Object>>>(nonNullList);
}
