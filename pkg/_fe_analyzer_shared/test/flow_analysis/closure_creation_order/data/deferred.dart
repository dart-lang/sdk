// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment (see
// https://github.com/dart-lang/language/issues/1536) involving function
// literal arguments that are deferred by horizontal inference
// (inference-update-1). A deferred function literal (and everything nested
// inside it) is created after the other arguments are evaluated, so writes in
// later arguments don't prevent promotions from being used inside it.

void f(Object? a, Object? b) {}

void fNamed({Object? a, Object? b}) {}

T fGeneric<T>(T Function() a, Object? b) => a();

Object? g(Object? a) => a;

void deferredLiteral(int? x) {
  f(() {
    /*int*/
    x;
  }, x = 0);
}

void nestedInDeferredLiteral(int? x) {
  f(() {
    () {
      /*int*/
      x;
    };
  }, x = 0);
}

void nestedInDeferredLiteral_writeInsideAfterNested(int? x) {
  f(() {
    int? y;
    y = 0;
    () {
      /*int*/
      x;
      y;
    };
    y = null;
  }, x = 0);
}

void nestedInDeferredLiteral_writeAfterCall(int? x) {
  f(() {
    () {
      x;
    };
  }, x = 0);
  x = null;
}

void nestedInDeferredLiteral_writeInsideAfterNested_writeAfterCall(int? x) {
  f(() {
    int? y;
    y = 0;
    () {
      x;
      y;
    };
    y = null;
  }, x = 0);
  x = null;
}

void lateInitializerInDeferredLiteral(int? x) {
  f(() {
    late var y =
        /*int*/
        x;
  }, x = 0);
}

void notDeferredByOuterInvocation(int? x) {
  f(
    g(() {
      () {
        x;
      };
    }),
    x = 0,
  );
}

void namedArgument(int? x) {
  fNamed(
    a: () {
      () {
        /*int*/
        x;
      };
    },
    b: x = 0,
  );
}

void parenthesizedArgument(int? x) {
  f((() {
    () {
      /*int*/
      x;
    };
  }), x = 0);
}

void genericInvocation(int? x) {
  fGeneric(() {
    () {
      /*int*/
      x;
    };
  }, x = 0);
}

void deferredLiteralInLoop(int? x, bool b) {
  while (b) {
    x = null;
    // The loop might execute `x = null` after the function literal is
    // created, so the loop rule still applies.
    f(() {
      x;
    }, x = 0);
  }
}

void writeInLaterArgument(int? x) {
  if (x == null) return;
  // Flow analysis visits `x = null` before the function literal, so `x` is
  // already demoted inside it.
  f(() {
    x;
  }, x = null);
}

void writeInLaterSiblingLiteral(int? x) {
  if (x == null) return;
  // The second function literal might be invoked after the first one is
  // created, so `x` is write captured.
  f(
    () {
      x;
    },
    () {
      x = null;
    },
  );
}

// The CFE lowers the following constructs to invocations with synthesized
// argument lists, and infers a function literal operand as a deferred
// argument. These aren't syntactic argument lists, so `writtenAfter` isn't
// adjusted for them.

extension Ext on int {
  int operator +(Object? o) => 0;
}

class A {
  int operator [](Object? o) => 0;
  void operator []=(Object? i, Object? v) {}
  int operator +(Object? o) => 0;
}

class B extends A {
  void superIndex(int? x) {
    super[() {
      x;
    }];
  }

  void superEquals(int? x) {
    super ==
        (() {
          x;
        });
  }

  void superPlus(int? x) {
    super +
        (() {
          x;
        });
  }
}

void explicitExtensionOperator(int i, int? x) {
  Ext(i) +
      (() {
        x;
      });
}

// In `super[i] = v`, the index is visited before the value (see
// https://github.com/dart-lang/sdk/issues/64510), so a write in the value is
// after a function literal in the index is created.

class C extends A {
  void superIndexSet(int? x) {
    super[() => x] = x = 0;
  }
}
