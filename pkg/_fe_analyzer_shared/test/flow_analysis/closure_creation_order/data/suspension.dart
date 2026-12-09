// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment (see
// https://github.com/dart-lang/language/issues/1536) involving `await` and
// `yield` inside closures: only variables that might be written after the
// closure is created are demoted at a suspension point.

void await_writeBefore(Object x) {
  x = 'a';
  () async {
    if (x is int) {
      await null;
      /*int*/
      x;
    }
  };
}

void await_writeAfter(Object x) {
  () async {
    if (x is int) {
      await null;
      x;
    }
  };
  x = 'a';
}

void yield_writeBefore(Object x) {
  x = 'a';
  () sync* {
    if (x is int) {
      yield 0;
      /*int*/
      x;
    }
  };
}

void yield_writeAfter(Object x) {
  () sync* {
    if (x is int) {
      yield 0;
      x;
    }
  };
  x = 'a';
}

void await_writeInElse(Object x, bool b) {
  if (b) {
    () async {
      if (x is int) {
        await null;
        /*int*/
        x;
      }
    };
  } else {
    x = 'a';
  }
}
