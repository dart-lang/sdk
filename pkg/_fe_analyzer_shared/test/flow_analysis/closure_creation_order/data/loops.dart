// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment (see
// https://github.com/dart-lang/language/issues/1536): a closure created
// inside a loop may be invoked after later iterations of the loop, so writes
// anywhere in the loop prevent promotions from being used inside the closure.

void writeBeforeLoop(Object x) {
  x = 'a';
  while (true) {
    if (x is int) {
      () {
        /*int*/
        x;
      };
    }
  }
}

void writeInLoopBeforeClosure_while(Object x) {
  while (true) {
    x = 'a';
    if (x is int) {
      () {
        x;
      };
    }
  }
}

void writeInLoopBeforeClosure_doWhile(Object x) {
  do {
    x = 'a';
    if (x is int) {
      () {
        x;
      };
    }
  } while (true);
}

void writeInLoopBeforeClosure_for(Object x) {
  for (;;) {
    x = 'a';
    if (x is int) {
      () {
        x;
      };
    }
  }
}

void writeInLoopBeforeClosure_forIn(Object x, List<int> list) {
  for (var _ in list) {
    x = 'a';
    if (x is int) {
      () {
        x;
      };
    }
  }
}

void writeInLoopAfterClosure(Object x) {
  while (true) {
    if (x is int) {
      () {
        x;
      };
    }
    x = 'a';
  }
}

void writeInLoopAfterLoop(Object x) {
  while (true) {
    if (x is int) {
      () {
        x;
      };
    }
  }
  x = 'a';
}

void loopInsideClosure(Object x) {
  x = 'a';
  if (x is int) {
    () {
      while (true) {
        /*int*/
        x;
      }
    };
  }
}

void loopInsideClosureWithWrite(Object x) {
  if (x is int) {
    () {
      while (true) {
        x;
        x = 'a';
      }
    };
  }
}

void forInImplicitWrite(Object x, List<Object> list) {
  for (x in list) {
    if (x is int) {
      () {
        x;
      };
    }
  }
}

void forInImplicitWriteBeforeLoop(Object x, List<Object> list) {
  for (x in list) {}
  if (x is int) {
    () {
      /*int*/
      x;
    };
  }
}

void variableDeclaredInLoop_writeBefore() {
  while (true) {
    Object x = 0;
    x = 'a';
    if (x is int) {
      () {
        /*int*/
        x;
      };
    }
  }
}

void variableDeclaredInLoop_writeAfter() {
  while (true) {
    Object x = 0;
    if (x is int) {
      () {
        x;
      };
    }
    x = 'a';
  }
}

void forLoopVariable_writeInUpdater() {
  // Each iteration gets a fresh copy of `x`, and the updater writes the copy
  // for the next iteration, so the closure's copy is never written after the
  // closure is created.
  for (Object x = 0; ; x = 'a') {
    if (x is int) {
      () {
        /*int*/
        x;
      };
    }
  }
}

void forLoopVariable_writeInCondition() {
  // Each iteration gets a fresh copy of `x`, and the condition is evaluated
  // before the body, so the closure's copy is never written after the closure
  // is created.
  for (Object x = 0; (x = 'a') == '';) {
    if (x is int) {
      () {
        /*int*/
        x;
      };
    }
  }
}

void forLoopVariable_writeInBodyAfterClosure() {
  for (Object x = 0; ;) {
    if (x is int) {
      () {
        x;
      };
    }
    x = 'a';
  }
}

void forLoopVariable_closureInUpdater_writeInBody() {
  // The closure captures the copy of `x` for the next iteration, which the
  // body writes.
  for (Object x = 0; ; x is int ? () => x : null) {
    x = 'a';
  }
}

void forLoopVariable_closureInUpdater_writeEarlierInUpdater() {
  for (Object x = 0; ; x = 0, x is int ? () => /*int*/ x : null) {}
}

void forLoopVariable_nestedLoopInBody() {
  // The nested loop can execute the write again after the closure is created.
  for (Object x = 0; ; x = 'a') {
    while (true) {
      x = 'a';
      if (x is int) {
        () {
          x;
        };
      }
    }
  }
}

void forLoopVariable_pattern() {
  for (var (Object x, Object y) = (0, 0); ; x = 'a', y = 'b') {
    if (x is int && y is int) {
      () {
        /*int*/
        x;
        /*int*/
        y;
      };
    }
  }
}

void forLoopVariable_element() {
  [
    for (Object x = 0; ; x = 'a')
      if (x is int)
        () {
          /*int*/
          x;
        },
  ];
}

void forInLoopVariable_writeBefore(List<Object> list) {
  // Each iteration gets a fresh copy of `x`, so the write can't happen after
  // the closure is created.
  for (var x in list) {
    x = 'a';
    if (x is int) {
      () {
        /*int*/
        x;
      };
    }
  }
}

void forInLoopVariable_writeAfter(List<Object> list) {
  for (var x in list) {
    if (x is int) {
      () {
        x;
      };
    }
    x = 'a';
  }
}

// Each iteration of a pattern for-in loop gets fresh copies of the pattern's
// variables (see https://github.com/dart-lang/language/issues/4821).

void patternForInVariable_writeBefore(List<List<Object>> list) {
  for (var [x] in list) {
    x = 'a';
    if (x is int) {
      () {
        /*int*/
        x;
      };
    }
  }
}

void patternForInVariable_writeAfter(List<List<Object>> list) {
  for (var [x] in list) {
    if (x is int) {
      () {
        x;
      };
    }
    x = 'a';
  }
}

void patternForInVariable_laterWriteCapture(List<List<Object>> list) {
  for (var [x] in list) {
    if (x is int) {
      /*int*/
      x;
    }
    () {
      x = 'a';
    };
  }
}

void patternForInVariable_earlierWriteCapture(List<List<Object>> list) {
  for (var [x] in list) {
    () {
      x = 'a';
    };
    if (x is int) {
      x;
    }
  }
}

void patternForInElementVariable_laterWriteCapture(List<List<Object>> list) {
  [
    for (var [x] in list)
      [
        if (x is int) /*int*/ x,
        () {
          x = 'a';
        },
      ],
  ];
}

void labeledSwitchCase(Object x, int i) {
  switch (i) {
    L:
    case 0:
      x = 'a';
      if (x is int) {
        () {
          x;
        };
      }
    case 1:
      continue L;
  }
}

// The inner closure is inside the loop too (through the outer closure), so the
// write in the loop prevents the promotion from being used inside it, even
// though `x` is re-promoted inside the outer closure.
void nestedClosureInLoop(Object x, List<int> list) {
  for (var _ in list) {
    x = 'a';
    () {
      if (x is int) {
        /*int*/
        x;
        () {
          x;
        };
      }
    };
  }
}
