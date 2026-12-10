// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// dart2wasmOptions=--enable-deferred-loading

import '' deferred as D;

import 'package:expect/expect.dart';

void main() async {
  final dynamic obj = int.parse('1') == 1 ? A() : B();

  await D.loadLibrary();
  D.trigger();

  Expect.equals('A.foo', obj.foo());
  Expect.equals('A.bar', obj.bar);
  obj.baz = 'ok';
  Expect.equals('ok', (obj as A).value);
}

void trigger() {}

class A {
  String value = '';
  String foo() => 'A.foo';
  String get bar => 'A.bar';
  set baz(String v) => value = v;
}

class B {
  String foo() => 'B.foo';
  String get bar => 'B.bar';
  set baz(String v) {}
}
