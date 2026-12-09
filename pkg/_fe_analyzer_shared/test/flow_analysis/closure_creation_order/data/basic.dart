// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment (see
// https://github.com/dart-lang/language/issues/1536): writes that precede
// the creation of a closure don't prevent promotions from being used inside
// it.

void writeBefore(Object x) {
  x = 'a';
  if (x is int) {
    () {
      /*int*/
      x;
    };
  }
}

void writeAfter(Object x) {
  if (x is int) {
    () {
      x;
    };
  }
  x = 'a';
}

void writeBeforeAndAfter(Object x) {
  x = 'a';
  if (x is int) {
    () {
      x;
    };
  }
  x = 'b';
}

void writeInsideClosure(Object x) {
  x = 'a';
  if (x is int) {
    () {
      x;
      x = 'b';
    };
  }
}

void writeCapturedByEarlierClosure(Object x) {
  () {
    x = 'a';
  };
  if (x is int) {
    () {
      x;
    };
  }
}

void writeInLocalFunctionBefore(Object x) {
  void f() {
    x = 'a';
  }

  if (x is int) {
    () {
      x;
    };
  }
}

void localFunctionWithWriteBefore(Object x) {
  x = 'a';
  if (x is int) {
    void f() {
      /*int*/
      x;
    }
  }
}

void localFunctionWithWriteAfter(Object x) {
  if (x is int) {
    void f() {
      x;
    }
  }
  x = 'a';
}

void nestedWriteInOuterBeforeInner() {
  () {
    Object x = 0;
    x = 'a';
    if (x is int) {
      () {
        /*int*/
        x;
      };
    }
  };
}

void nestedWriteInOuterAfterInner() {
  () {
    Object x = 0;
    if (x is int) {
      () {
        x;
      };
    }
    x = 'a';
  };
}

void nestedWriteInOuterBeforeInner_capturedVariable(Object x) {
  // Since `x` is written inside a closure, it's write captured, so it can't
  // be promoted inside any closure. The "closure-creation-order" experiment
  // doesn't change this.
  () {
    x = 'a';
    if (x is int) {
      () {
        x;
      };
    }
  };
}
