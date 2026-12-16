// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests of the `writtenAfter` set computed by `FlowAnalysisPrePass` for
// closures, local functions, and late variable initializers. This set should
// contain the variables that might be written after the closure is created.
//
// Each front end performs its pre-traversal in its own order, so these tests
// focus on constructs where the pre-traversal order might not match
// evaluation order.

class C {
  /*cfe.member: C.f:none*/
  final Object? f;
  /*cfe.member: C.:declared={f}, read={f}*/
  /*analyzer.member: C.new:declared={f}*/
  C(this.f);
}

class D {
  /*cfe.member: D.f:none*/
  final Object? Function() f;

  // The closure in the initializer is created before the constructor body
  // runs, so the write in the body is after it.
  /*cfe.member: D.:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
  /*analyzer.member: D.new:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
  D(Object? x) : f = ( /*read={x}, writtenAfter={x}*/ () => x) {
    x = null;
  }
}

/*member: boolFn:declared={g}*/
bool boolFn(Object? Function() g) => true;

/*member: intFn:declared={g}*/
int intFn(int Function() g) => 0;

/*member: objectFn:declared={g}*/
Object? objectFn(Object? Function() g) => null;

/*member: objectToBool:declared={o}*/
bool objectToBool(Object? o) => true;

// Pattern assignments: the writes happen after the RHS is evaluated.

/*member: patternAssignment:declared={x, y}, read={x}, readCaptured={x}, assigned={x, y}*/
patternAssignment(Object? x, Object? y) {
  (x, y) = (/*read={x}, writtenAfter={x, y}*/ () => x, 0);
}

/*member: patternAssignmentControl:declared={x, y, z}, read={x}, readCaptured={x}, assigned={y, z}*/
patternAssignmentControl(Object? x, Object? y, Object? z) {
  (y, z) = (/*read={x}, writtenAfter={y, z}*/ () => x, 0);
}

/*member: patternAssignmentNested:declared={x, y, z}, read={z}, readCaptured={z}, assigned={x, y}*/
patternAssignmentNested(Object? x, Object? y, Object? z) {
  (a: [x!, ...], b: {'k': y as int}) = (
    a: [/*read={z}, writtenAfter={x, y}*/ () => z],
    b: {'k': 0},
  );
}

/*member: patternAssignmentObject:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
patternAssignmentObject(Object? x) {
  C(f: x) = C(/*read={x}, writtenAfter={x}*/ () => x);
}

/*member: patternAssignmentInLoop:declared={b, x, y, z}, read={b, x}, readCaptured={x}, assigned={y, z}*/
patternAssignmentInLoop(Object? x, Object? y, Object? z, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={y, z}*/
  while (b) {
    (y, z) = (/*read={x}, writtenAfter={y, z}*/ () => x, 0);
  }
}

// For-in loops with a pre-existing variable: the implicit write happens at
// the start of each iteration.

/*member: forInStatement:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInStatement(Object? x, List<Object?> xs) {
  /*read={x}, readCaptured={x}*/
  for (x in xs) {
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: forInStatementClosureBefore:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInStatementClosureBefore(Object? x, List<Object?> xs) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  /*none*/
  for (x in xs) {}
}

/*member: forInStatementDeclaredVariable:declared={xs}, read={x, xs}, readCaptured={x}*/
forInStatementDeclaredVariable(List<Object?> xs) {
  /*declared={x}*/
  for (var x in xs) {
    /*read={x}*/
    () => x;
  }
}

/*member: forInStatementDeclaredVariableWriteBeforeClosure:declared={xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInStatementDeclaredVariableWriteBeforeClosure(List<Object?> xs) {
  /*declared={x}*/
  for (var x in xs) {
    x = null;
    // Each iteration gets a fresh copy of `x`, so the write can't happen after
    // the closure is created.
    /*read={x}*/
    () => x;
  }
}

/*member: forInElementDeclaredVariableWriteBeforeClosure:declared={xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInElementDeclaredVariableWriteBeforeClosure(List<Object?> xs) {
  [
    /*declared={x}*/ for (var x in xs) [x = null, /*read={x}*/ () => x],
  ];
}

// Variables declared by patterns inside a loop: each iteration gets a fresh
// copy, so a write before the closure in the same iteration can't happen after
// the closure is created.

/*member: patternVariableDeclarationInLoop:declared={b}, read={b, x}, readCaptured={x}, assigned={x}*/
patternVariableDeclarationInLoop(bool b) {
  /*declared={x}, read={b}*/
  while (b) {
    var [x] = [0];
    x = 1;
    /*read={x}*/
    () => x;
  }
}

/*member: ifCaseInLoop:declared={b, o}, read={b, o, x}, readCaptured={x}, assigned={x}*/
ifCaseInLoop(bool b, Object? o) {
  /*cfe.declared={x}, read={b, o}*/
  /*analyzer.read={b, o}*/
  while (b) {
    if (o case var x) {
      x = null;
      /*read={x}*/
      () => x;
    }
  }
}

/*member: logicalOrPatternInLoop:declared={b, o}, read={b, o, x}, readCaptured={x}, assigned={x}*/
logicalOrPatternInLoop(bool b, Object? o) {
  /*read={b, o}*/
  while (b) {
    switch (o) {
      case int x || [int x]:
        x = 0;
        /*read={x}*/
        () => x;
    }
  }
}

/*member: sharedCaseVariablesInLoop:declared={b, o}, read={b, o, x}, readCaptured={x}, assigned={x}*/
sharedCaseVariablesInLoop(bool b, Object? o) {
  /*read={b, o}*/
  while (b) {
    switch (o) {
      case (int x, _):
      case (_, int x):
        x = 0;
        /*read={x}*/
        () => x;
    }
  }
}

/*member: patternForInWriteBeforeClosure:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
patternForInWriteBeforeClosure(List<List<Object?>> xs) {
  /*read={x}, readCaptured={x}, assigned={x}*/
  for (var [x] in xs) {
    x = null;
    // This test runs without the "closure-creation-order" feature, so the
    // pattern's variables are declared outside the loop. With the feature,
    // they're declared inside the loop, since each iteration gets fresh copies
    // of them (see https://github.com/dart-lang/language/issues/4821).
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: forInAwait:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInAwait(Object? x, Stream<Object?> xs) async {
  /*read={x}, readCaptured={x}*/
  await for (x in xs) {
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: forInListElement:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInListElement(Object? x, List<Object?> xs) {
  [
    /*read={x}, readCaptured={x}*/ for (x in xs) /*read={x}, writtenAfter={x}*/
      () => x,
  ];
}

/*member: forInSetElement:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInSetElement(Object? x, List<Object?> xs) {
  ({
    /*read={x}, readCaptured={x}*/ for (x in xs) /*read={x}, writtenAfter={x}*/
      () => x,
  });
}

/*member: forInMapElement:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInMapElement(Object? x, List<Object?> xs) {
  ({
    /*read={x}, readCaptured={x}*/ for (x in xs)
      0: /*read={x}, writtenAfter={x}*/ () => x,
  });
}

// Compound assignments, `??=`, and `++`: the write happens after the RHS is
// evaluated.

/*member: compoundAssignment:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
compoundAssignment(int x) {
  x += intFn(/*read={x}, writtenAfter={x}*/ () => x);
}

/*member: ifNullAssignment:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
ifNullAssignment(int? x) {
  x ??= intFn(/*read={x}, writtenAfter={x}*/ () => x!);
}

/*member: postfixIncrementAfter:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
postfixIncrementAfter(int x) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  x++;
}

/*member: prefixIncrementAfter:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
prefixIncrementAfter(int x) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  ++x;
}

/*member: postfixIncrementBefore:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
postfixIncrementBefore(int x) {
  x++;
  /*read={x}*/
  () => x;
}

// C-style for loops.

/*member: forClosureInBodyWriteInUpdater:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
forClosureInBodyWriteInUpdater(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  for (; b; x = null) {
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: forClosureInUpdaterWriteInBody:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
forClosureInUpdaterWriteInBody(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  for (; b; /*read={x}, writtenAfter={x}*/ () => x) {
    x = null;
  }
}

/*member: forClosureInConditionWriteInBody:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
forClosureInConditionWriteInBody(Object? x) {
  /*read={x}, readCaptured={x}, assigned={x}*/
  for (; boolFn(/*read={x}, writtenAfter={x}*/ () => x);) {
    x = null;
  }
}

/*member: forClosureInInitializerWriteInBody:declared={b, g, x}, read={b, x}, readCaptured={x}, assigned={x}*/
forClosureInInitializerWriteInBody(Object? x, bool b) {
  /*read={b}, assigned={x}*/
  for (var g = /*read={x}, writtenAfter={x}*/ () => x; b;) {
    x = null;
  }
}

/*member: forClosureInInitializerWriteInUpdater:declared={b, g, x}, read={b, x}, readCaptured={x}, assigned={x}*/
forClosureInInitializerWriteInUpdater(Object? x, bool b) {
  /*read={b}, assigned={x}*/
  for (var g = /*read={x}, writtenAfter={x}*/ () => x; b; x = null) {}
}

/*member: forClosureAfterLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
forClosureAfterLoop(Object? x, bool b) {
  /*read={b}, assigned={x}*/
  for (; b;) {
    x = null;
  }
  /*read={x}*/
  () => x;
}

/*member: forLoopVariable:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariable(bool b) {
  // Each iteration gets a fresh copy of `i`, and `i++` writes the copy for the
  // next iteration, so the closure's copy is never written after the closure
  // is created.
  /*read={b, i}, readCaptured={i}, assigned={i}*/
  for (var i = 0; b; i++) {
    /*read={i}*/
    () => i;
  }
}

/*member: forLoopVariableWriteBeforeClosure:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableWriteBeforeClosure(bool b) {
  /*read={b, i}, readCaptured={i}, assigned={i}*/
  for (Object? i = 0; b;) {
    i = null;
    // Each iteration gets a fresh copy of `i`, so the write can't happen after
    // the closure is created.
    /*read={i}*/
    () => i;
  }
}

/*member: forLoopVariableWriteAfterClosure:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableWriteAfterClosure(bool b) {
  /*read={b, i}, readCaptured={i}, assigned={i}*/
  for (Object? i = 0; b;) {
    /*read={i}, writtenAfter={i}*/
    () => i;
    i = null;
  }
}

/*member: forLoopVariableClosureInInitializer:declared={b, i, j}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableClosureInInitializer(bool b) {
  // The closure captures the copy of `i` for the first iteration, and `i++`
  // writes the copy for the next iteration.
  /*read={b, i}, assigned={i}*/
  for (int i = 0, j = intFn(/*read={i}*/ () => i); b; i++) {}
}

/*member: forLoopVariableClosureInInitializerWriteInBody:declared={b, i, j}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableClosureInInitializerWriteInBody(bool b) {
  // The body writes the copy of `i` for the first iteration.
  /*read={b}, assigned={i}*/
  for (int i = 0, j = intFn(/*read={i}, writtenAfter={i}*/ () => i); b;) {
    i = 1;
  }
}

/*member: forLoopVariableClosureInCondition:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableClosureInCondition(bool b) {
  /*read={b, i}, readCaptured={i}, assigned={i}*/
  for (
    int i = 0;
    b /*read={i}, readCaptured={i}*/ && boolFn(/*read={i}*/ () => i);
    i++
  ) {}
}

/*member: forLoopVariableClosureInUpdaterWriteInBody:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableClosureInUpdaterWriteInBody(bool b) {
  // The closure captures the copy of `i` for the next iteration, which the
  // body writes.
  /*read={b, i}, readCaptured={i}, assigned={i}*/
  for (int i = 0; b; intFn(/*read={i}, writtenAfter={i}*/ () => i)) {
    i++;
  }
}

/*member: forLoopVariableClosureInUpdaterWriteInCondition:declared={i}, read={i}, readCaptured={i}, assigned={i}*/
forLoopVariableClosureInUpdaterWriteInCondition() {
  /*read={i}, readCaptured={i}, assigned={i}*/
  for (int i = 0; i++ > 0; intFn(/*read={i}, writtenAfter={i}*/ () => i)) {}
}

/*member: forLoopVariableClosureInUpdaterWriteEarlierInUpdater:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableClosureInUpdaterWriteEarlierInUpdater(bool b) {
  /*read={b, i}, readCaptured={i}, assigned={i}*/
  for (int i = 0; b; i++, intFn(/*read={i}*/ () => i)) {}
}

/*member: forLoopVariableClosureInUpdaterWriteLaterInUpdater:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableClosureInUpdaterWriteLaterInUpdater(bool b) {
  /*read={b, i}, readCaptured={i}, assigned={i}*/
  for (int i = 0; b; intFn(/*read={i}, writtenAfter={i}*/ () => i), i++) {}
}

/*member: forLoopVariableNestedLoopInBody:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forLoopVariableNestedLoopInBody(bool b) {
  // The nested loop can execute the write again after the closure is created.
  /*read={b, i}, readCaptured={i}, assigned={i}*/
  for (int i = 0; b; i++) {
    /*read={b, i}, readCaptured={i}, assigned={i}*/
    while (b) {
      i++;
      /*read={i}, writtenAfter={i}*/
      () => i;
    }
  }
}

/*member: forLoopVariableCollectionForInCondition:declared={b, i}, read={b, i, j}, readCaptured={i}, assigned={i, j}*/
forLoopVariableCollectionForInCondition(bool b) {
  // The collection `for` element in the condition is a nested loop, which can
  // execute the write again after the closure is created.
  /*declared={j}, read={b, i}, readCaptured={i}, assigned={i}*/
  for (
    int i = 0;
    [
      /*read={b, i, j}, readCaptured={i}, assigned={i, j}*/
      for (var j = 0; b; j++) (i++, /*read={i}, writtenAfter={i}*/ () => i),
    ].isEmpty;
  ) {}
}

/*member: forLoopVariablePattern:declared={b, i, j}, read={b, i, j}, readCaptured={i, j}, assigned={i, j}*/
forLoopVariablePattern(bool b) {
  /*read={b, i, j}, readCaptured={i, j}, assigned={i, j}*/
  for (var (i, j) = (0, 0); b; i++, j++) {
    /*read={i, j}*/
    () => (i, j);
  }
}

/*member: forElementLoopVariable:declared={b, i}, read={b, i}, readCaptured={i}, assigned={i}*/
forElementLoopVariable(bool b) {
  [
    /*read={b, i}, readCaptured={i}, assigned={i}*/
    for (var i = 0; b; i++) /*read={i}*/ () => i,
  ];
}

/*member: forElementLoopVariableClosureInUpdater:declared={i}, read={i}, readCaptured={i}, assigned={i}*/
forElementLoopVariableClosureInUpdater() {
  [
    /*read={i}, readCaptured={i}, assigned={i}*/
    for (var i = 0; i++ > 0; intFn(/*read={i}, writtenAfter={i}*/ () => i)) 0,
  ];
}

/*member: forElementPatternLoopVariable:declared={b, i, j}, read={b, i, j}, readCaptured={i, j}, assigned={i, j}*/
forElementPatternLoopVariable(bool b) {
  [
    /*read={b, i, j}, readCaptured={i, j}, assigned={i, j}*/
    for (var (i, j) = (0, 0); b; i++, j++) /*read={i, j}*/ () => (i, j),
  ];
}

// Other loops.

/*member: whileWriteBeforeClosure:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
whileWriteBeforeClosure(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: whileDeclaredInsideWriteBefore:declared={b}, read={b, y}, readCaptured={y}, assigned={y}*/
whileDeclaredInsideWriteBefore(bool b) {
  /*declared={y}, read={b}*/
  while (b) {
    Object? y = 0;
    y = null;
    /*read={y}*/
    () => y;
  }
}

/*member: whileDeclaredInsideWriteAfter:declared={b}, read={b, y}, readCaptured={y}, assigned={y}*/
whileDeclaredInsideWriteAfter(bool b) {
  /*declared={y}, read={b}*/
  while (b) {
    Object? y = 0;
    /*read={y}, writtenAfter={y}*/
    () => y;
    y = null;
  }
}

/*member: doWriteInCondition:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
doWriteInCondition(Object? x) {
  /*read={x}, readCaptured={x}, assigned={x}*/
  do {
    /*read={x}, writtenAfter={x}*/
    () => x;
  } while (objectToBool(x = null));
}

// Collection for elements.

/*member: collectionForWriteInUpdater:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionForWriteInUpdater(Object? x, bool b) {
  [
    /*read={b, x}, readCaptured={x}, assigned={x}*/ for (
      ;
      b;
      x = null
    ) /*read={x}, writtenAfter={x}*/
      () => x,
  ];
}

/*member: collectionForWriteInLaterElement:declared={es, x}, read={es, x}, readCaptured={x}, assigned={x}*/
collectionForWriteInLaterElement(Object? x, List<Object?> es) {
  [
    /*declared={e}, read={x}, readCaptured={x}*/ for (var e
        in es) /*read={x}, writtenAfter={x}*/
      () => x,
    x = null,
  ];
}

/*member: collectionForClosureInInitializerWriteInUpdater:declared={b, g, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionForClosureInInitializerWriteInUpdater(Object? x, bool b) {
  [
    /*read={b}, assigned={x}*/ for (
      var g = /*read={x}, writtenAfter={x}*/ () => x;
      b;
      x = null
    )
      0,
  ];
}

/*member: collectionForInsideStatementLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionForInsideStatementLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    [
      /*read={b, x}, readCaptured={x}*/ for (
        ;
        b;
      ) /*read={x}, writtenAfter={x}*/
        () => x,
    ];
    x = null;
  }
}

// Switch statements with labeled cases might contain a backward jump, so
// they are treated as loops.

/*member: labeledSwitchWriteInLaterCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
labeledSwitchWriteInLaterCase(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    case 0:
      /*read={x}, writtenAfter={x}*/
      () => x;
      break;
    L:
    case 1:
      x = null;
      continue L;
  }
}

/*member: labeledSwitchWriteInEarlierCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
labeledSwitchWriteInEarlierCase(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    L:
    case 0:
      x = null;
      break;
    case 1:
      /*read={x}, writtenAfter={x}*/
      () => x;
      continue L;
  }
}

/*member: labeledSwitchWithoutContinue:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
labeledSwitchWithoutContinue(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    L:
    case 0:
      x = null;
    case 1:
      /*read={x}, writtenAfter={x}*/
      () => x;
  }
}

/*member: unlabeledSwitch:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
unlabeledSwitch(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    case 0:
      x = null;
    case 1:
      /*read={x}*/
      () => x;
  }
}

/*member: switchExpression:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchExpression(Object? x, int i) {
  (switch (i) {
    0 => x = null,
    _ => /*read={x}*/ () => x,
  });
}

// Direct assignments: the write happens after the RHS is evaluated.

/*member: directAssignment:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
directAssignment(Object? x) {
  x = /*read={x}, writtenAfter={x}*/ () => x;
}

/*member: directAssignmentNested:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
directAssignmentNested(Object? x) {
  x = objectFn(/*read={x}, writtenAfter={x}*/ () => x);
}

// Local functions.

/*member: localFunctionWriteBefore:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
localFunctionWriteBefore(Object? x) {
  x = null;
  /*read={x}*/
  void g() {
    x;
  }
}

/*member: localFunctionWriteAfter:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
localFunctionWriteAfter(Object? x) {
  /*read={x}, writtenAfter={x}*/
  void g() {
    x;
  }

  x = null;
}

/*member: localFunctionRecursive:declared={x}, read={x}, readCaptured={x}, assigned={x}, captured={x}*/
localFunctionRecursive(Object? x) {
  /*read={x}, assigned={x}*/
  void g() {
    x;
    x = null;
    g();
  }
}

// Nested closures.

/*member: nestedClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}, captured={x}*/
nestedClosure(Object? x) {
  /*read={x}, readCaptured={x}, assigned={x}*/
  () {
    /*read={x}, writtenAfter={x}*/
    () => x;
    x = null;
  };
}

// Late variable initializers: the closure is "created" when the declaration
// is reached.

/*member: lateWriteBefore:declared={x, y}, read={x}, readCaptured={x}, assigned={x}*/
lateWriteBefore(Object? x) {
  x = null;
  late var /*read={x}*/ y = x;
}

/*member: lateWriteAfter:declared={x, y}, read={x}, readCaptured={x}, assigned={x}*/
lateWriteAfter(Object? x) {
  late var /*read={x}, writtenAfter={x}*/ y = x;
  x = null;
}

// Mutually exclusive branches: writes in a later branch of the same
// construct can't happen after a closure in an earlier branch.

/*member: ifThenClosureElseWrite:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifThenClosureElseWrite(Object? x, bool b) {
  /*read={x}, readCaptured={x}*/
  if (b) {
    /*read={x}*/
    () => x;
  } else {
    x = null;
  }
}

/*member: ifThenWriteElseClosure:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifThenWriteElseClosure(Object? x, bool b) {
  /*assigned={x}*/
  if (b) {
    x = null;
  } else {
    /*read={x}*/
    () => x;
  }
}

/*member: ifThenClosureWriteAfterIf:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifThenClosureWriteAfterIf(Object? x, bool b) {
  /*read={x}, readCaptured={x}*/
  if (b) {
    /*read={x}, writtenAfter={x}*/
    () => x;
  } else {
    x = null;
  }
  x = null;
}

/*member: ifThenClosureWriteLaterInThen:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifThenClosureWriteLaterInThen(Object? x, bool b) {
  /*read={x}, readCaptured={x}, assigned={x}*/
  if (b) {
    /*read={x}, writtenAfter={x}*/
    () => x;
    x = null;
  }
}

/*member: ifThenClosureElseWriteInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifThenClosureElseWriteInLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    /*read={x}, readCaptured={x}*/
    if (b) {
      /*read={x}, writtenAfter={x}*/
      () => x;
    } else {
      x = null;
    }
  }
}

/*member: ifThenClosureEarlyExitWriteAfter:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifThenClosureEarlyExitWriteAfter(Object? x, bool b) {
  /*read={x}, readCaptured={x}*/
  if (b) {
    /*read={x}, writtenAfter={x}*/
    () => x;
    return;
  }
  x = null;
}

/*member: ifNestedClosureWriteInOuterElse:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifNestedClosureWriteInOuterElse(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  if (b) {
    /*read={x}, readCaptured={x}*/
    if (b) {
      /*read={x}*/
      () => x;
    } else {
      x = null;
    }
  } else {
    x = null;
  }
}

/*member: ifNestedClosureWriteAfterInnerIf:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifNestedClosureWriteAfterInnerIf(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  if (b) {
    /*read={x}, readCaptured={x}*/
    if (b) {
      /*read={x}, writtenAfter={x}*/
      () => x;
    }
    x = null;
  } else {
    x = null;
  }
}

/*member: ifThenSwitchGuardClosure:declared={i, x, y}, read={i, x, y}, readCaptured={x, y}, assigned={x, y}*/
ifThenSwitchGuardClosure(Object? x, Object? y, int i) {
  /*read={i, x, y}, readCaptured={x, y}, assigned={y}*/
  if (i > 0) {
    /*analyzer.read={x, y}, readCaptured={x, y}, assigned={y}*/
    switch (i) {
      case 0 when boolFn(/*read={x, y}, writtenAfter={y}*/ () => x == y):
        break;
      case 1:
        y = null;
    }
  } else {
    x = null;
  }
}

/*member: ifConditionClosureElseWrite:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
ifConditionClosureElseWrite(Object? x) {
  /*none*/
  if (boolFn(/*read={x}, writtenAfter={x}*/ () => x)) {
  } else {
    x = null;
  }
}

/*member: ifCaseThenClosureElseWrite:declared={o, x}, read={o, x}, readCaptured={x}, assigned={x}*/
ifCaseThenClosureElseWrite(Object? x, Object? o) {
  /*analyzer.read={x}, readCaptured={x}*/
  if (o case int _) {
    /*read={x}*/
    () => x;
  } else {
    x = null;
  }
}

/*member: ifCaseGuardClosureElseWrite:declared={o, x}, read={o, x}, readCaptured={x}, assigned={x}*/
ifCaseGuardClosureElseWrite(Object? x, Object? o) {
  /*analyzer.read={x}, readCaptured={x}*/
  if (o case int _ when boolFn(/*read={x}, writtenAfter={x}*/ () => x)) {
  } else {
    x = null;
  }
}

/*member: collectionIfThenClosureElseWrite:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionIfThenClosureElseWrite(Object? x, bool b) {
  [/*read={x}, readCaptured={x}*/ if (b) /*read={x}*/ () => x else x = null];
}

/*member: collectionIfThenWriteElseClosure:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionIfThenWriteElseClosure(Object? x, bool b) {
  [/*assigned={x}*/ if (b) x = null else /*read={x}*/ () => x];
}

/*member: collectionIfCaseThenClosureElseWrite:declared={o, x}, read={o, x}, readCaptured={x}, assigned={x}*/
collectionIfCaseThenClosureElseWrite(Object? x, Object? o) {
  [
    /*analyzer.read={x}, readCaptured={x}*/ if (o case int _) /*read={x}*/
      () => x
    else
      x = null,
  ];
}

/*member: conditionalThenClosureElseWrite:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
conditionalThenClosureElseWrite(Object? x, bool b) {
  b /*read={x}, readCaptured={x}*/ ? /*read={x}*/ () => x : x = null;
}

/*member: conditionalThenWriteElseClosure:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
conditionalThenWriteElseClosure(Object? x, bool b) {
  b /*assigned={x}*/ ? x = null : /*read={x}*/ () => x;
}

/*member: switchStatementClosureWriteInLaterCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchStatementClosureWriteInLaterCase(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    case 0:
      /*read={x}*/
      () => x;
    case 1:
      x = null;
  }
}

/*member: switchStatementClosureWriteInLaterGuard:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchStatementClosureWriteInLaterGuard(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    case 0:
      /*read={x}*/
      () => x;
    case 1 when objectToBool(x = null):
      break;
  }
}

/*member: switchStatementClosureInGuardWriteInLaterCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchStatementClosureInGuardWriteInLaterCase(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    case 0 when boolFn(/*read={x}, writtenAfter={x}*/ () => x):
      break;
    case 1:
      x = null;
  }
}

/*member: switchStatementClosureInGuardWriteInSameCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchStatementClosureInGuardWriteInSameCase(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    case 0 when boolFn(/*read={x}, writtenAfter={x}*/ () => x):
      x = null;
  }
}

/*member: switchStatementSharedBodyClosureInSecondGuard:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchStatementSharedBodyClosureInSecondGuard(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    case 0:
    case 1 when boolFn(/*read={x}, writtenAfter={x}*/ () => x):
      break;
    case 2:
      x = null;
  }
}

/*member: switchExpressionClosureWriteInLaterCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchExpressionClosureWriteInLaterCase(Object? x, int i) {
  (switch (i) {
    0 => /*read={x}*/ () => x,
    _ => x = null,
  });
}

/*member: switchExpressionGuardedCaseClosureWriteInLaterCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchExpressionGuardedCaseClosureWriteInLaterCase(Object? x, int i) {
  (switch (i) {
    0 when objectToBool(x) => /*read={x}*/ () => x,
    _ => x = null,
  });
}

/*member: switchExpressionClosureInGuardWriteInLaterCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchExpressionClosureInGuardWriteInLaterCase(Object? x, int i) {
  (switch (i) {
    0 when boolFn(/*read={x}, writtenAfter={x}*/ () => x) => 0,
    _ => x = null,
  });
}

/*member: switchExpressionClosureInGuardWriteInSameCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchExpressionClosureInGuardWriteInSameCase(Object? x, int i) {
  (switch (i) {
    0 when boolFn(/*read={x}, writtenAfter={x}*/ () => x) => x = null,
    _ => 0,
  });
}

/*member: tryCatchClosureWriteInLaterCatch:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
tryCatchClosureWriteInLaterCatch(Object? x) {
  /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/
  try /*none*/ {} on int {
    /*read={x}*/
    () => x;
  } catch (e) {
    x = null;
  }
}

/*member: tryBodyClosureWriteInCatch:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
tryBodyClosureWriteInCatch(Object? x) {
  /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/
  try /*read={x}, readCaptured={x}*/ {
    /*read={x}, writtenAfter={x}*/
    () => x;
  } catch (e) {
    x = null;
  }
}

/*member: tryCatchClosureWriteInFinally:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
tryCatchClosureWriteInFinally(Object? x) {
  /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/
  try /*none*/ {} on int {
    /*read={x}, writtenAfter={x}*/
    () => x;
  } catch (e) {
    x = null;
  } finally {
    x = null;
  }
}

/*member: tryCatchClosureWriteAfterTry:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
tryCatchClosureWriteAfterTry(Object? x) {
  /*declared={e}, read={x}, readCaptured={x}*/
  try /*none*/ {} catch (e) {
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
  x = null;
}

// The CFE doesn't register the write performed by an assignment or postfix
// increment until after it has visited some of the code that follows it.
// These tests make sure that such writes are still ordered correctly relative
// to closures.

/*member: listElementAssignmentThenClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
listElementAssignmentThenClosure(Object? x) {
  [x = null, /*read={x}*/ () => x];
}

/*member: setElementAssignmentThenClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
setElementAssignmentThenClosure(Object? x) {
  <Object?>{x = null, /*read={x}*/ () => x};
}

/*member: listElementAssignmentThenCollectionIfClosure:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
listElementAssignmentThenCollectionIfClosure(Object? x, bool b) {
  [x = null, /*read={x}, readCaptured={x}*/ if (b) /*read={x}*/ () => x else 0];
}

/*member: mapKeyAssignmentThenValueClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
mapKeyAssignmentThenValueClosure(Object? x) {
  <Object?, Object?>{x = null: /*read={x}*/ () => x};
}

/*member: stringInterpolationAssignmentThenClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
stringInterpolationAssignmentThenClosure(Object? x) {
  '${x = null}${ /*read={x}*/ () => x}';
}

/*member: forInitializerAssignmentThenClosure:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
forInitializerAssignmentThenClosure(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}*/
  for (x = null; b;) {
    /*read={x}*/
    () => x;
  }
}

/*member: collectionForInitializerAssignmentThenClosure:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionForInitializerAssignmentThenClosure(Object? x, bool b) {
  [/*read={b, x}, readCaptured={x}*/ for (x = null; b;) /*read={x}*/ () => x];
}

/*member: assertConditionAssignmentThenMessageClosure:declared={b}, read={b}, readCaptured={b}, assigned={b}*/
assertConditionAssignmentThenMessageClosure(bool b) {
  assert(b = true, '${ /*read={b}*/ () => b}');
}

/*member: postfixIncrementThenClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
postfixIncrementThenClosure(int x) {
  x++ + intFn(/*read={x}*/ () => x);
}

/*member: listElementPostfixIncrementThenClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
listElementPostfixIncrementThenClosure(int x) {
  [x++, /*read={x}*/ () => x];
}

/*member: listElementCompoundAssignmentThenClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
listElementCompoundAssignmentThenClosure(int x) {
  [x += 1, /*read={x}*/ () => x];
}

/*member: listElementIfNullAssignmentThenClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
listElementIfNullAssignmentThenClosure(int? x) {
  [x ??= 0, /*read={x}*/ () => x];
}

// Deferred function literal arguments: horizontal inference defers a function
// literal argument until after the other arguments, so writes in later
// arguments happen before the function literal is created.

/*member: twoArgs:declared={a, b}*/
void twoArgs(Object? a, Object? b) {}

/*member: twoNamedArgs:declared={a, b}*/
void twoNamedArgs({Object? a, Object? b}) {}

/*member: deferredLiteralWriteInLaterArgument:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
deferredLiteralWriteInLaterArgument(Object? x) {
  twoArgs(/*read={x}*/ () => x, x = null);
}

/*member: deferredLiteralWriteInLaterNamedArgument:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
deferredLiteralWriteInLaterNamedArgument(Object? x) {
  twoNamedArgs(a: /*read={x}*/ () => x, b: x = null);
}

/*member: deferredLiteralWriteAfterCall:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
deferredLiteralWriteAfterCall(Object? x) {
  twoArgs(/*read={x}, writtenAfter={x}*/ () => x, x = null);
  x = null;
}

/*member: nestedInDeferredLiteral:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
nestedInDeferredLiteral(Object? x) {
  twoArgs(/*read={x}, readCaptured={x}*/ () {
    /*read={x}*/
    () => x;
  }, x = null);
}

// The write to `x` later in the argument list is excluded, but the write to
// `y` is still included, because of the loop.
/*member: nestedInLoopInDeferredLiteral:declared={b, x, y}, read={b, x, y}, readCaptured={b, x, y}, assigned={x, y}, captured={y}*/
nestedInLoopInDeferredLiteral(Object? x, Object? y, bool b) {
  twoArgs(/*read={b, x, y}, readCaptured={x, y}, assigned={y}*/ () {
    /*read={b, x, y}, readCaptured={x, y}, assigned={y}*/
    while (b) {
      y = null;
      /*read={x, y}, writtenAfter={y}*/
      () => x == y;
    }
  }, x = null);
}

/*member: deferredLiteralInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
deferredLiteralInLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    twoArgs(/*read={x}, writtenAfter={x}*/ () => x, x = null);
  }
}

// In `super[i] = v`, the index is visited before the value (see
// https://github.com/dart-lang/sdk/issues/64510), so a write in the value is
// after a closure in the index. (The analyzer's ID data extractor doesn't
// visit methods, so only the CFE has annotations here.)

class SuperIndexSetBase {
  /*cfe.member: SuperIndexSetBase.[]=:declared={i, v}*/
  void operator []=(Object? i, Object? v) {}
}

class SuperIndexSet extends SuperIndexSetBase {
  /*cfe.member: SuperIndexSet.superIndexSet:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
  superIndexSet(Object? x) {
    super[ /*cfe.read={x}, writtenAfter={x}*/ () => x] = x = null;
  }
}
