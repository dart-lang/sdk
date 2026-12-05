// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Tests that when the `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) is enabled, a function
// literal argument that is deferred by horizontal inference (and any closure
// nested inside it) is considered to be created after the invocation's other
// arguments are evaluated, so writes in those arguments don't discard
// promotions inside it.

import 'package:expect/static_type_helper.dart';

void f(Object? a, Object? b) {}

void fNamed({Object? a, Object? b}) {}

T fGeneric<T>(T Function() a, Object? b) => a();

Object? g(Object? a) => a;

class C {
  C(Object? a, Object? b);

  void m(Object? a, Object? b) {}
}

void deferredLiteral(int? x) {
  f(() {
    x.expectStaticType<Exactly<int>>();
  }, x = 0);
}

void nestedClosure(int? x) {
  f(
    () => () {
      x.expectStaticType<Exactly<int>>();
    },
    x = 0,
  );
}

void nestedClosure_writeInsideAfterIt(int? x) {
  f(() {
    int? y;
    y = 0;
    () {
      // `x = 0` is evaluated before the outer function literal is created.
      x.expectStaticType<Exactly<int>>();
      // But `y = null` might be executed after the inner closure is created.
      y.expectStaticType<Exactly<int?>>();
    };
    y = null;
  }, x = 0);
}

void nestedClosure_writeAfterInvocation(int? x) {
  f(
    () => () {
      x.expectStaticType<Exactly<int?>>();
    },
    x = 0,
  );
  x = null;
}

void nestedClosure_notDeferredByOuterInvocation(int? x) {
  // The function literal is deferred within `g(...)`, not `f(...)`, so
  // `x = 0` might be executed after the inner closure is created.
  f(
    g(
      () => () {
        x.expectStaticType<Exactly<int?>>();
      },
    ),
    x = 0,
  );
}

void namedArgument(int? x) {
  fNamed(
    a: () => () {
      x.expectStaticType<Exactly<int>>();
    },
    b: x = 0,
  );
}

void parenthesizedArgument(int? x) {
  f(
    (() => () {
      x.expectStaticType<Exactly<int>>();
    }),
    x = 0,
  );
}

void genericInvocation(int? x) {
  fGeneric(() {
    x.expectStaticType<Exactly<int>>();
  }, x = 0);
}

void constructorInvocation(int? x) {
  C(() {
    x.expectStaticType<Exactly<int>>();
  }, x = 0);
}

void methodInvocation(C c, int? x) {
  c.m(() {
    x.expectStaticType<Exactly<int>>();
  }, x = 0);
}

void lateInitializerInDeferredLiteral(int? x) {
  f(() {
    late var y = x.expectStaticType<Exactly<int>>();
  }, x = 0);
}

void deferredLiteralInLoop(int? x, bool b) {
  while (b) {
    x = null;
    // The loop might execute `x = null` after the function literal is
    // created, so the loop rule still applies.
    f(() {
      x.expectStaticType<Exactly<int?>>();
    }, x = 0);
  }
}

void writeInLaterArgument(int? x) {
  if (x == null) return;
  f(() {
    // Flow analysis visits `x = null` before the function literal, so `x` is
    // already demoted.
    x.expectStaticType<Exactly<int?>>();
  }, x = null);
}

void writeInLaterSiblingLiteral(int? x) {
  if (x == null) return;
  f(
    () {
      // The second function literal might be invoked after this one is
      // created, so `x` is write captured.
      x.expectStaticType<Exactly<int?>>();
    },
    () {
      x = null;
    },
  );
}

void lateWrittenInLaterArgument() {
  late int y;
  // `y = 0` is evaluated before the function literal can be invoked, so `y`
  // isn't definitely unassigned inside it, and reading `y` isn't an error.
  f(() => y, y = 0);
}

void lateWrittenInLaterSiblingLiteral() {
  late int y;
  // The second function literal might be invoked before the first one, so `y`
  // isn't definitely unassigned inside the first one, and reading `y` isn't an
  // error.
  f(() => y, () {
    y = 0;
  });
}

// The CFE lowers the following constructs to invocations with synthesized
// argument lists. A function literal operand isn't a deferred argument of a
// syntactic argument list, so writes after it still discard promotions.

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
      x.expectStaticType<Exactly<int?>>();
    }];
  }

  void superEquals(int? x) {
    super ==
        (() {
          x.expectStaticType<Exactly<int?>>();
        });
  }

  void superPlus(int? x) {
    super +
        (() {
          x.expectStaticType<Exactly<int?>>();
        });
  }
}

void explicitExtensionOperator(int i, int? x) {
  Ext(i) +
      (() {
        x.expectStaticType<Exactly<int?>>();
      });
}

// In `super[i] = v`, the index is visited before the value (see
// https://github.com/dart-lang/sdk/issues/64510), so a write in the value is
// after a function literal in the index is created.

class D extends A {
  void superIndexSet(int? x) {
    super[() => x.expectStaticType<Exactly<int?>>()] = x = 0;
  }
}

main() {
  deferredLiteral(null);
  nestedClosure(null);
  nestedClosure_writeInsideAfterIt(null);
  nestedClosure_writeAfterInvocation(null);
  nestedClosure_notDeferredByOuterInvocation(null);
  namedArgument(null);
  parenthesizedArgument(null);
  genericInvocation(null);
  constructorInvocation(null);
  methodInvocation(C(null, null), null);
  lateInitializerInDeferredLiteral(null);
  deferredLiteralInLoop(null, false);
  writeInLaterArgument(0);
  writeInLaterSiblingLiteral(0);
  lateWrittenInLaterArgument();
  lateWrittenInLaterSiblingLiteral();
  B()
    ..superIndex(null)
    ..superEquals(null)
    ..superPlus(null);
  explicitExtensionOperator(0, null);
  D().superIndexSet(null);
}
