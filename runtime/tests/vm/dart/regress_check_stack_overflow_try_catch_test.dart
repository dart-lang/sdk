// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// Regression test verifying that CheckStackOverflow inside a try block is
// treated as potentially throwing so catch-live variables are not pruned to
// #<optimized out> in its environment.

import 'package:expect/expect.dart';

@pragma('vm:never-inline')
int testNonOsr(int n, bool cond) {
  int x = 0;
  try {
    if (cond) {
      x = n + 1;
      throw 'boom';
    }
    do {
      if (!cond) break;
    } while (cond);
    return 0;
  } catch (e) {
    return x;
  }
}

int sink = 0;

@pragma('vm:never-inline')
int testOsr(bool doThrow) {
  int result = 0;
  try {
    try {
      if (doThrow) throw 'inner';
    } catch (e) {
      int i = 0;
      do {
        try {
          sink = i;
        } finally {
          sink = 1;
          break;
        }
      } while (++i < 10);
    }
  } finally {
    // Hot loop in finally triggers OSR while try_idx 0's catch block uses
    // :saved_try_context_var0.
    for (int j = 0; j < 50000; j++) {
      result += j & 1;
    }
  }
  return result;
}

void main() {
  Expect.equals(2, testNonOsr(1, true));
  for (int i = 0; i < 50000; i++) {
    Expect.equals(0, testNonOsr(i, false));
  }
  Expect.equals(25000, testOsr(false));
  Expect.equals(25000, testOsr(true));
}
