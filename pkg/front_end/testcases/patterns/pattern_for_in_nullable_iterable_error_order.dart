// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that an error for a nullable iterable in a pattern for-in loop is
// reported before any errors in the loop body.

void forStatement(List<(int,)>? x) {
  for (var (a,) in x) {
    a.undefinedMethod();
  }
}

List<int> forElement(List<(int,)>? x) => [
  for (var (a,) in x) a.undefinedGetter,
];

Future<void> awaitForStatement(Stream<(int,)>? x) async {
  await for (var (a,) in x) {
    a.undefinedMethod();
  }
}
