// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Tests that when the `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) is enabled, a `late`
// variable is considered definitely unassigned inside a closure if it's
// definitely unassigned where the closure is created, and it can't be
// written after the closure is created.

void writeBeforeClosure() {
  late int x;
  x = 0;
  () {
    x;
  };
}

void writeAfterClosure() {
  late int x;
  () {
    // The closure might be invoked after the write.
    x;
  };
  x = 0;
}

void writeInElseBranch(bool b) {
  late int x;
  if (b) {
    () {
      x;
      // [error column 7, length 1]
      // [analyzer] COMPILE_TIME_ERROR.DEFINITELY_UNASSIGNED_LATE_LOCAL_VARIABLE
      // [cfe] Late variable 'x' without initializer is definitely unassigned.
    };
  } else {
    x = 0;
  }
}

void writeInElseBranchAndAfter(bool b) {
  late int x;
  if (b) {
    () {
      x;
    };
  } else {
    x = 0;
  }
  x = 1;
}

void writeInLoop(int n) {
  late int x;
  for (var i = 0; i < n; i++) {
    () {
      // A later iteration might write `x`.
      x;
    };
    x = i;
  }
}

main() {
  writeBeforeClosure();
  writeAfterClosure();
  writeInElseBranch(false);
  writeInElseBranchAndAfter(false);
  writeInLoop(2);
}
