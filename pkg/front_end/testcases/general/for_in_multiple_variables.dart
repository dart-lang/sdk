// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests flow analysis of the variables of an erroneous for-in loop with
// more than one loop variable. They aren't definitely assigned at the start
// of the loop body.

void assignBeforeReadStatement(List<int> it) {
  for (final x, y in it) {
    x = 1;
    print(x);
  }
}

List<Object?> assignBeforeReadElement(List<int> it) => [
  for (int x, y in it) [x = 1, x],
];

void assignInBothBranchesStatement(List<int> it, bool b) {
  for (final int x, y in it) {
    if (b) {
      x = 1;
    } else {
      x = 2;
    }
    print(x);
  }
}

List<Object?> assignInBothBranchesElement(List<int> it, bool b) => [
  for (int x, y in it) [b ? x = 1 : x = 2, x],
];

main() {}
