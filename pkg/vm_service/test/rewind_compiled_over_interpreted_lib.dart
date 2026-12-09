// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:developer';

import 'common/test_helper.dart';

int global = 0;

void callback(int x) {
  debugger(); // LINE_A
  global = global + x;
}

void test() {
  // The interpreted callback is called from compiled code in the SDK.
  [1].forEach(callback);
  debugger(); // LINE_B
}

Future<void> main([List<String> args = const <String>[]]) {
  return startServiceTest(testeeConcurrent: test);
}
