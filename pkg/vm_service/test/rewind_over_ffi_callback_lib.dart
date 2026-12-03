// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:developer';
import 'dart:ffi';

import 'common/test_helper.dart';

int global = 0;

void callback(int x) {
  debugger(); // LINE_A
  global = global + x;
}

void caller() {
  // The callback is called through native code, which the debugger cannot
  // rewind over.
  final callable = NativeCallable<Void Function(Int64)>.isolateLocal(callback);
  final f = callable.nativeFunction.asFunction<void Function(int)>();
  f(1);
  callable.close();
}

void test() {
  caller();
  debugger(); // LINE_B
}

Future<void> main([List<String> args = const <String>[]]) {
  return startServiceTest(testeeConcurrent: test);
}
