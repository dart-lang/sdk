// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/64830.
// Testing that `Function` can be recognized as the name of a function
// declaration with different body syntaxes. The purpose of the test is
// to confirm that no syntax errors are reported during parsing of this
// library.

class AA {
  Future<void> Function() async => 0;
  Future<void> NotFunction() async => 0;
}

class AB {
  Future<void> Function() => Future.value(0);
}

class BA {
  Iterable<int> Function(int x) sync* {}
  Iterable<int> NotFunction(int x) sync* {}
}

class BB {
  Iterable<int> Function(int x) => [0];
}

Stream<void> Function() async* {}

Object f(Object o) => switch (o) {
  int Function() async => async,
  String Function() sync => sync,
  _ => 0,
};

void main() {}
