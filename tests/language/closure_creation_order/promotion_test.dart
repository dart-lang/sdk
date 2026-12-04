// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Tests that when the `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) is enabled, promotions
// of a variable are kept inside a closure unless the variable might be
// written after the closure is created.

import 'package:expect/static_type_helper.dart';

void writeBeforeClosure(Object x) {
  x = 0;
  if (x is int) {
    () {
      // The write happened before the closure was created, so the promotion
      // is kept.
      x.expectStaticType<Exactly<int>>();
    };
  }
}

void writeAfterClosure(Object x) {
  if (x is int) {
    () {
      // The closure might be invoked after the write, so the promotion is
      // discarded.
      x.expectStaticType<Exactly<Object>>();
    };
  }
  x = 'a';
}

void writeCapturedByEarlierClosure(Object x) {
  () {
    x = 'a';
  };
  // `x` is write captured, so it can't be promoted at all.
  if (x is int) {
    x.expectStaticType<Exactly<Object>>();
    () {
      x.expectStaticType<Exactly<Object>>();
    };
  }
}

void localFunction(Object x) {
  x = 0;
  if (x is int) {
    void f() {
      x.expectStaticType<Exactly<int>>();
    }
  }
}

void lateInitializer(Object x) {
  x = 0;
  if (x is int) {
    late var y = x.expectStaticType<Exactly<int>>();
  }
}

void lateInitializerWriteAfter(Object x) {
  if (x is int) {
    late var y = x.expectStaticType<Exactly<Object>>();
  }
  x = 'a';
}

void writeInLoopBeforeClosure(Object x, int n) {
  for (var i = 0; i < n; i++) {
    x = 0;
    if (x is int) {
      () {
        // A closure created in one iteration might be invoked after a write
        // in a later iteration.
        x.expectStaticType<Exactly<Object>>();
      };
    }
  }
}

void writeBeforeLoop(Object x, int n) {
  x = 0;
  for (var i = 0; i < n; i++) {
    if (x is int) {
      () {
        x.expectStaticType<Exactly<int>>();
      };
    }
  }
}

void forInLoopWithImplicitWrite(Object x, List<Object> list) {
  for (x in list) {
    if (x is int) {
      () {
        x.expectStaticType<Exactly<Object>>();
      };
    }
  }
}

void variableDeclaredInLoop(int n) {
  for (var i = 0; i < n; i++) {
    // Each iteration gets a fresh `x`.
    Object x = i;
    x = 0;
    if (x is int) {
      () {
        x.expectStaticType<Exactly<int>>();
      };
    }
  }
}

void forInLoopVariableWriteBeforeClosure(List<Object> list) {
  for (var x in list) {
    // Each iteration gets a fresh `x`.
    x = 0;
    if (x is int) {
      () {
        x.expectStaticType<Exactly<int>>();
      };
    }
  }
}

void forInLoopVariableWriteAfterClosure(List<Object> list) {
  for (var x in list) {
    if (x is int) {
      () {
        x.expectStaticType<Exactly<Object>>();
      };
    }
    x = 'a';
  }
}

void forInElementLoopVariableWriteBeforeClosure(List<Object> list) {
  [
    for (var x in list) ...[
      // Each iteration gets a fresh `x`.
      x = 0,
      if (x is int)
        () {
          x.expectStaticType<Exactly<int>>();
        },
    ],
  ];
}

Future<void> awaitForLoopVariableWriteBeforeClosure(
  Stream<Object> stream,
) async {
  await for (var x in stream) {
    // Each iteration gets a fresh `x`.
    x = 0;
    if (x is int) {
      () {
        x.expectStaticType<Exactly<int>>();
      };
    }
  }
}

void patternForInLaterWriteCapture(List<List<Object>> list) {
  for (var [x] in list) {
    // Each iteration gets fresh copies of the pattern's variables (see
    // https://github.com/dart-lang/language/issues/4821).
    if (x is int) {
      x.expectStaticType<Exactly<int>>();
    }
    () {
      x = 'a';
    };
  }
}

void patternForInLaterWrite(List<List<int>> list) {
  for (var [int? x] in list) {
    // The loop's conservative join isn't applied to the pattern's variables,
    // so the promotion from matching the pattern is kept until `x` is written
    // (see https://github.com/dart-lang/language/issues/4821).
    x.expectStaticType<Exactly<int>>();
    x = null;
    x.expectStaticType<Exactly<int?>>();
  }
}

void patternForInEarlierWriteCapture(List<List<Object>> list) {
  for (var [x] in list) {
    () {
      x = 'a';
    };
    if (x is int) {
      x.expectStaticType<Exactly<Object>>();
    }
  }
}

void patternForInWriteBeforeClosure(List<List<Object>> list) {
  for (var [x] in list) {
    x = 0;
    if (x is int) {
      () {
        x.expectStaticType<Exactly<int>>();
      };
    }
  }
}

void patternForInWriteAfterClosure(List<List<Object>> list) {
  for (var [x] in list) {
    if (x is int) {
      () {
        x.expectStaticType<Exactly<Object>>();
      };
    }
    x = 'a';
  }
}

void patternForInElementLaterWriteCapture(List<List<Object>> list) {
  [
    for (var [x] in list) ...[
      if (x is int) x.expectStaticType<Exactly<int>>(),
      () {
        x = 'a';
      },
    ],
  ];
}

Future<void> patternAwaitForLaterWriteCapture(
  Stream<List<Object>> stream,
) async {
  await for (var [x] in stream) {
    // Each iteration gets fresh copies of the pattern's variables (see
    // https://github.com/dart-lang/language/issues/4821).
    if (x is int) {
      x.expectStaticType<Exactly<int>>();
    }
    () {
      x = 'a';
    };
  }
}

void writeInElseBranch(Object x) {
  if (x is int) {
    () {
      // The write in the `else` branch can't happen after the closure is
      // created.
      x.expectStaticType<Exactly<int>>();
    };
  } else {
    x = 'a';
  }
}

void writeInThenBranch(Object x, bool b) {
  if (b) {
    x = 'a';
  } else if (x is int) {
    () {
      x.expectStaticType<Exactly<int>>();
    };
  }
}

void writeAfterIfStatement(Object x) {
  if (x is int) {
    () {
      x.expectStaticType<Exactly<Object>>();
    };
  } else {
    x = 'a';
  }
  x = 'b';
}

void writeInOtherBranchOfConditional(Object x) {
  var f = x is int
      ? () {
          x.expectStaticType<Exactly<int>>();
        }
      : (x = 'a');
}

void writeInOtherSwitchCase(Object x, int i) {
  switch (i) {
    case 0:
      if (x is int) {
        () {
          x.expectStaticType<Exactly<int>>();
        };
      }
    case 1:
      x = 'a';
  }
}

void writeInCatchClause(Object x) {
  try {
    if (x is int) {
      () {
        // The catch clause might run after the closure is created.
        x.expectStaticType<Exactly<Object>>();
      };
    }
  } catch (_) {
    x = 'a';
  }
}

void nestedClosures() {
  () {
    Object x = 0;
    x = 'a';
    if (x is int) {
      () {
        x.expectStaticType<Exactly<int>>();
      };
    }
  };
}

void awaitInClosure(Object x) {
  x = 0;
  () async {
    if (x is int) {
      await null;
      // No write can happen after the closure is created, so the promotion
      // survives the `await`.
      x.expectStaticType<Exactly<int>>();
    }
  };
}

void awaitInClosureWriteAfter(Object x) {
  () async {
    if (x is int) {
      await null;
      x.expectStaticType<Exactly<Object>>();
    }
  };
  x = 'a';
}

class C {
  final Object? a;
  final void Function()? f;

  C.writeInEarlierInitializer(Object x)
    : a = (x = 0),
      f = (x is int
          ? () {
              x.expectStaticType<Exactly<int>>();
            }
          : null);

  C.writeInBody(Object x)
    : a = null,
      f = (x is int
          ? () {
              x.expectStaticType<Exactly<Object>>();
            }
          : null) {
    x = 'a';
  }
}

class D {
  final int? _f;
  D(this._f);
}

void fieldWriteBeforeClosure(D d) {
  d = D(0);
  if (d._f != null) {
    () {
      d._f.expectStaticType<Exactly<int>>();
    };
  }
}

void fieldWriteAfterClosure(D d) {
  if (d._f != null) {
    () {
      d._f.expectStaticType<Exactly<int?>>();
    };
  }
  d = D(null);
}

main() {
  writeBeforeClosure(0);
  writeAfterClosure(0);
  writeCapturedByEarlierClosure(0);
  localFunction(0);
  lateInitializer(0);
  lateInitializerWriteAfter(0);
  writeInLoopBeforeClosure(0, 2);
  writeBeforeLoop(0, 2);
  forInLoopWithImplicitWrite(0, [0, 'a']);
  variableDeclaredInLoop(2);
  forInLoopVariableWriteBeforeClosure([0, 'a']);
  forInLoopVariableWriteAfterClosure([0, 'a']);
  forInElementLoopVariableWriteBeforeClosure([0, 'a']);
  awaitForLoopVariableWriteBeforeClosure(Stream.fromIterable([0, 'a']));
  patternForInLaterWriteCapture([
    [0],
    ['a'],
  ]);
  patternForInLaterWrite([
    [0],
  ]);
  patternForInEarlierWriteCapture([
    [0],
    ['a'],
  ]);
  patternForInWriteBeforeClosure([
    [0],
    ['a'],
  ]);
  patternForInWriteAfterClosure([
    [0],
    ['a'],
  ]);
  patternForInElementLaterWriteCapture([
    [0],
    ['a'],
  ]);
  patternAwaitForLaterWriteCapture(
    Stream.fromIterable([
      [0],
      ['a'],
    ]),
  );
  writeInElseBranch(0);
  writeInThenBranch(0, false);
  writeAfterIfStatement(0);
  writeInOtherBranchOfConditional(0);
  writeInOtherSwitchCase(0, 0);
  writeInCatchClause(0);
  nestedClosures();
  awaitInClosure(0);
  awaitInClosureWriteAfter(0);
  C.writeInEarlierInitializer(0);
  C.writeInBody(0);
  fieldWriteBeforeClosure(D(0));
  fieldWriteAfterClosure(D(0));
}
