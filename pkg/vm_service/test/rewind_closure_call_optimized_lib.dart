// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:developer';

import 'common/test_helper.dart';

int global = 0;

@pragma('vm:never-inline')
void caller(void Function(int) f) {
  f(1);
}

void test() {
  @pragma('vm:never-inline')
  void callee(int x) {
    if (global >= 100) {
      debugger(); // LINE_A
    }
    global = global + x;
  }

  // Optimizes caller before the debugger pauses in callee.
  while (global <= 100) {
    caller(callee);
  }
  debugger(); // LINE_C
}

Future<void> main([List<String> args = const <String>[]]) {
  return startServiceTest(testeeConcurrent: test);
}
