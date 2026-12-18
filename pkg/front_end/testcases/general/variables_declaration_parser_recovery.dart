// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that if some of the variables in a declaration can't be parsed, the
// ones that could be parsed are still declared.

const annotation = null;

void localVariable() {
  var , y = 0;
  y;
}

void annotatedLocalVariable() {
  @annotation
  var , y = 0;
  y;
}

void labeledLocalVariable() {
  L:
  var , y = 0;
  y;
}

void severalLocalVariables() {
  var x = 0, , z = 1;
  x;
  z;
}

void annotatedSeveralLocalVariables() {
  @annotation
  var x = 0, , z = 1;
  x;
  z;
}

void labeledSeveralLocalVariables() {
  L:
  var x = 0, , z = 1;
  x;
  z;
}

void noLocalVariables() {
  var , ;
}

void labeledNoLocalVariables() {
  L:
  var , ;
}

void noLocalVariablesAsIfBody() {
  if (true) var , ;
}

// In the following, the `await` is allowed, because it isn't in the
// initializer of a late variable.

Future<void> lateLocalVariable(Future<int> f) async {
  late var x = 0, ;
  x;
  await f;
}

Future<void> lateNoLocalVariables(Future<int> f) async {
  late var , ;
  await f;
}

Future<void> lateNoLocalVariable(Future<int> f) async {
  late var ;
  await f;
}

void forLoopStatement() {
  for (var , y = 0; y < 10; y++) {
    y;
  }
}

List<Object?> forLoopElement() => [
  for (var , y = 0; y < 10; y++) y,
];

void forLoopSeveralVariables() {
  for (var x = 0, , z = 10; x < z; x++) {
    x;
    z;
  }
}

void forInStatement(List<int> xs) {
  for (var , y in xs) {
    y;
  }
}

List<Object?> forInElement(List<int> xs) => [
  for (var , y in xs) y,
];

void forInStatementSeveralVariables(List<int> xs) {
  for (var x, , z in xs) {
    x;
    z;
  }
}

List<Object?> forInElementSeveralVariables(List<int> xs) => [
  for (var x, , z in xs) [x, z],
];

void forInStatementFinal(List<int> xs) {
  for (final , y in xs) {
    y;
  }
}

main() {}
