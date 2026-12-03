// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/48937.

import 'dart:async';

import 'package:expect/expect.dart';

void f1(List<FutureOr<String?>> l) {}
void f2(List<FutureOr<String?>?> l) {}

@pragma('vm:never-inline')
@pragma('dart2js:noInline')
bool isA<T>(Object? o) => o is T;

@pragma('vm:never-inline')
@pragma('dart2js:noInline')
void check(Object? o) {
  Expect.isTrue(o is List<FutureOr<String?>>);
  Expect.isTrue(o is List<FutureOr<String?>?>);
}

void main() {
  final List<Future<String?>?> l = [];
  f1(l);
  f2(l);
  check(l);
  Expect.isTrue(isA<List<FutureOr<String?>>>(l));
  Expect.isTrue(isA<List<FutureOr<String?>?>>(l));
}
