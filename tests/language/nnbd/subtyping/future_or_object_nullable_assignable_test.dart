// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65155
//
// `FutureOr<Object>?`, `FutureOr<Object?>`, and `Object?` are all top types,
// so `Box<FutureOr<Object?>>`, `Box<FutureOr<Object>?>`, and `Box<Object?>`
// are mutually assignable and mutually subtypes.

import 'dart:async';

import 'package:expect/expect.dart';

class Box<T> {}

void main() {
  final Box<Object?> c = Box<Object?>();
  final Box<FutureOr<Object>?> a = Box<FutureOr<Object?>>();
  final Box<FutureOr<Object?>> b = Box<FutureOr<Object>?>();
  final Box<FutureOr<Object>?> aFromTop = c;
  final Box<FutureOr<Object?>> bFromTop = c;

  Expect.type<Box<FutureOr<Object>?>>(c);
  Expect.type<Box<FutureOr<Object?>>>(c);
  Expect.type<Box<FutureOr<Object?>>>(a);
  Expect.type<Box<FutureOr<Object>?>>(b);
  Expect.type<Box<FutureOr<Object>?>>(aFromTop);
  Expect.type<Box<FutureOr<Object?>>>(bFromTop);
}
