// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment (see
// https://github.com/dart-lang/language/issues/1536): writes in a branch
// that's mutually exclusive with the branch that creates a closure don't
// prevent promotions from being used inside the closure.

void ifStatement_writeInElse(Object x) {
  if (x is int) {
    () {
      /*int*/
      x;
    };
  } else {
    x = 'a';
  }
}

void ifStatement_writeInThen(Object x, bool b) {
  if (b) {
    x = 'a';
  } else if (x is int) {
    () {
      /*int*/
      x;
    };
  }
}

void ifStatement_writeAfter(Object x) {
  if (x is int) {
    () {
      x;
    };
  } else {
    x = 'a';
  }
  x = 'b';
}

void ifStatement_writeInElseIfCondition(Object x) {
  // The condition of the `else if` is part of the `else` branch.
  if (x is int) {
    () {
      /*int*/
      x;
    };
  } else if ((x = 'a') == '') {}
}

void ifStatement_closureInCondition_writeInElse(Object x) {
  // The condition is evaluated before either branch, so the closure might be
  // invoked after the write in the `else` branch.
  if (x is int &&
      () {
        x;
        return true;
      }()) {
  } else {
    x = 'a';
  }
}

void ifStatement_closureInCondition_writeInThen(Object x) {
  if (x is int &&
      () {
        x;
        return true;
      }()) {
    x = 'a';
  }
}

void conditionalExpression_writeInElse(Object x) {
  x is int
      ? () {
          /*int*/
          x;
        }
      : (x = 'a');
}

void conditionalExpression_writeInThen(Object x, bool b) {
  b
      ? (x = 'a')
      : x is int
      ? () {
          /*int*/
          x;
        }
      : null;
}

void ifElement_writeInElse(Object x) {
  [
    if (x is int)
      () {
        /*int*/
        x;
      }
    else
      x = 'a',
  ];
}

void ifElement_writeAfter(Object x) {
  [
    if (x is int)
      () {
        x;
      }
    else
      x = 'a',
    x = 'b',
  ];
}

void ifCaseStatement_writeInElse(Object x) {
  if (x case int _) {
    () {
      /*int*/
      x;
    };
  } else {
    x = 'a';
  }
}

void switchStatement_writeInOtherCase(Object x, int i) {
  // Switch cases are mutually exclusive (in the absence of labels).
  switch (i) {
    case 0:
      if (x is int) {
        () {
          /*int*/
          x;
        };
      }
    case 1:
      x = 'a';
  }
}

void tryCatch_writeInCatch(Object x) {
  // The try block isn't mutually exclusive with the catch clauses, since a
  // catch clause can run after part of the try block has executed.
  try {
    if (x is int) {
      () {
        x;
      };
    }
  } catch (_) {
    x = 'a';
  }
}
