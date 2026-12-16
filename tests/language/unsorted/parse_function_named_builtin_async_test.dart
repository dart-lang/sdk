// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for built-in identifier usage as described in
// https://github.com/dart-lang/sdk/issues/64830, testing that these
// identifiers can be recognized as the name of a function declaration
// with different body syntaxes. The purpose of the test is to confirm
// that no syntax errors are reported during parsing of this library.

abstract() async {}
static() async => 0;
external() sync* {}
late() async {}
required() async* {}

class B {
  abstract() async* {}
  static() async => 0;
  external() async* {}
  late() sync* {}
  required() async {}
}

void main() {}
