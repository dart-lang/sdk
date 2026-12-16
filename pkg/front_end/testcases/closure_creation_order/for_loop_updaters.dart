// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test: the CFE visits the updaters `U` of a loop of the form
// `for (D; E; U) S` before the body `S`, but they execute after it. The flow
// analysis pre-pass used to compute `writtenAfter` from the visit order, so
// with assertions enabled, the flow analysis pre-pass checker (which uses the
// order in which flow analysis visits the code) reported mismatches for
// variables declared inside the loop.

// A closure in the updaters, and a variable declared and written in the body.
// The body has a fresh copy of the variable in each iteration, and executes
// before the updaters, so the write isn't after the closure.
closureInUpdatersWriteInBody() {
  for (int i = 0; i < 1; i++, () {}) {
    int? y;
    y = 0;
    y;
  }
}

// A closure in the body, and a variable declared and written in the updaters
// (in an if-case element). The updaters execute after the body, so the write is
// after the closure.
closureInBodyWriteInUpdaters(int x) {
  for (int i = 0; i < 1; i++, [if (x case int z) z = 0]) {
    () {};
  }
}

main() {
  closureInUpdatersWriteInBody();
  closureInBodyWriteInUpdaters(0);
}
