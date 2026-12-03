// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:developer';

import 'common/test_helper.dart';

@pragma('vm:never-inline')
void thrower(int n) {
  // Keeps heap objects in the frame, which the GC moves.
  final list = List<Object>.filled(n + 1, Object());
  final message = 'Hello, world $n';
  // Pauses without a breakpoint, as the test only checks the GC while
  // stepping.
  debugger(); // LINE_A
  throw '$message ${list.length}';
}

void code() {
  // The return addresses of these calls end up in the dead frame of thrower
  // when entering the catch clause. A stale stack pointer only makes the GC
  // fail on an odd return address, so the first catch clause has an extra
  // statement for the return addresses to differ in parity, which the test
  // checks.
  try {
    thrower(0);
  } catch (e, st) {
    print(e); // LINE_B
    print(st);
  }
  try {
    thrower(1);
  } catch (e) {
    print(e); // LINE_C
  }
}

Future<void> main([List<String> args = const <String>[]]) {
  return startServiceTest(testeeConcurrent: code);
}
