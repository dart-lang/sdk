// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:developer';

import 'common/test_helper.dart';

Object? foo() => 1;

void use(Object? o) {}

class C {
  void storeThis() {
    Object? x;
    debugger(); // LINE_0
    x = this; // LINE_A
    use(x); // LINE_B
  }

  void storeThisInClosure() {
    void f() {
      Object? x;
      debugger(); // LINE_1
      x = this; // LINE_C
      use(x); // LINE_D
    }

    f();
  }
}

void storeCaptured() {
  final captured = 1;
  Object? x;
  Object? f() => captured;
  debugger(); // LINE_2
  x = captured; // LINE_E
  use(x); // LINE_F
  f();
}

void storeUncheckedCast() {
  Object? x;
  debugger(); // LINE_3
  x = foo() as dynamic; // LINE_G
  use(x); // LINE_H
}

void testMain() {
  C().storeThis();
  C().storeThisInClosure();
  storeCaptured();
  storeUncheckedCast();
  debugger(); // LINE_END
}

Future<void> main([List<String> args = const <String>[]]) =>
    startServiceTest(testeeConcurrent: testMain);
