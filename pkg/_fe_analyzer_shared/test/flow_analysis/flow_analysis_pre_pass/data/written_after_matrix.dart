// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Systematic tests of the `writtenAfter` set computed by `FlowAnalysisPrePass`.
// (See `written_after.dart` for tests targeting specific constructs where a
// front end's pre-traversal order might not match evaluation order.)
//
// The first part of this file covers each kind of write. For each kind, there
// are three tests:
//
// - `...BeforeClosure`: the write precedes the closure, outside any loop, so
//   it isn't in the closure's `writtenAfter` set.
// - `...AfterClosure`: the write follows the closure, so it is in the
//   closure's `writtenAfter` set.
// - `...BeforeClosureInLoop`: the write precedes the closure, but both are
//   inside a loop, so it is in the closure's `writtenAfter` set.
//
// The second part covers each kind of context. For each kind, a write
// precedes a closure inside the context. If the context is a loop, the write
// is in the closure's `writtenAfter` set; otherwise it isn't, unless the
// context is nested inside a loop.
//
// The last part covers closures passed as arguments, and kinds of closure
// other than function expressions (local functions and late variable
// initializers) inside a loop.

/*member: intFn:declared={g}*/
int intFn(int Function() g) => 0;

// Writes to a parameter.

/*member: parameterBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
parameterBeforeClosure(Object? x) {
  x = null;
  /*read={x}*/
  () => x;
}

/*member: parameterAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
parameterAfterClosure(Object? x) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  x = null;
}

/*member: parameterBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
parameterBeforeClosureInLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Writes to a local variable.

/*member: localBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
localBeforeClosure() {
  Object? x = 0;
  x = null;
  /*read={x}*/
  () => x;
}

/*member: localAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
localAfterClosure() {
  Object? x = 0;
  /*read={x}, writtenAfter={x}*/
  () => x;
  x = null;
}

/*member: localBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
localBeforeClosureInLoop(bool b) {
  Object? x = 0;
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Writes to a late local variable.

/*member: lateLocalBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
lateLocalBeforeClosure() {
  late Object? x;
  x = null;
  /*read={x}*/
  () => x;
}

/*member: lateLocalAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
lateLocalAfterClosure() {
  late Object? x;
  /*read={x}, writtenAfter={x}*/
  () => x;
  x = null;
}

/*member: lateLocalBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
lateLocalBeforeClosureInLoop(bool b) {
  late Object? x;
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Writes to a variable declared by a pattern.

/*member: patternVariableBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
patternVariableBeforeClosure() {
  var [x] = <Object?>[0];
  x = null;
  /*read={x}*/
  () => x;
}

/*member: patternVariableAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
patternVariableAfterClosure() {
  var [x] = <Object?>[0];
  /*read={x}, writtenAfter={x}*/
  () => x;
  x = null;
}

/*member: patternVariableBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
patternVariableBeforeClosureInLoop(bool b) {
  var [x] = <Object?>[0];
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Compound assignments.

/*member: compoundAssignmentBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
compoundAssignmentBeforeClosure(int x) {
  x += 1;
  /*read={x}*/
  () => x;
}

/*member: compoundAssignmentAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
compoundAssignmentAfterClosure(int x) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  x += 1;
}

/*member: compoundAssignmentBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
compoundAssignmentBeforeClosureInLoop(int x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x += 1;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// If-null assignments.

/*member: ifNullAssignmentBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
ifNullAssignmentBeforeClosure(int? x) {
  x ??= 0;
  /*read={x}*/
  () => x;
}

/*member: ifNullAssignmentAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
ifNullAssignmentAfterClosure(int? x) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  x ??= 0;
}

/*member: ifNullAssignmentBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifNullAssignmentBeforeClosureInLoop(int? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x ??= 0;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Postfix increments.

/*member: postfixIncrementBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
postfixIncrementBeforeClosure(int x) {
  x++;
  /*read={x}*/
  () => x;
}

/*member: postfixIncrementAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
postfixIncrementAfterClosure(int x) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  x++;
}

/*member: postfixIncrementBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
postfixIncrementBeforeClosureInLoop(int x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x++;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Prefix decrements.

/*member: prefixDecrementBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
prefixDecrementBeforeClosure(int x) {
  --x;
  /*read={x}*/
  () => x;
}

/*member: prefixDecrementAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
prefixDecrementAfterClosure(int x) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  --x;
}

/*member: prefixDecrementBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
prefixDecrementBeforeClosureInLoop(int x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    --x;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Pattern assignments.

/*member: patternAssignmentBeforeClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
patternAssignmentBeforeClosure(Object? x) {
  (x, _) = (null, 0);
  /*read={x}*/
  () => x;
}

/*member: patternAssignmentAfterClosure:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
patternAssignmentAfterClosure(Object? x) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  (x, _) = (null, 0);
}

/*member: patternAssignmentBeforeClosureInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
patternAssignmentBeforeClosureInLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    (x, _) = (null, 0);
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Implicit writes performed by for-in loops.

/*member: forInImplicitWriteBeforeClosure:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInImplicitWriteBeforeClosure(Object? x, List<Object?> xs) {
  /*none*/
  for (x in xs) {}
  /*read={x}*/
  () => x;
}

/*member: forInImplicitWriteAfterClosure:declared={x, xs}, read={x, xs}, readCaptured={x}, assigned={x}*/
forInImplicitWriteAfterClosure(Object? x, List<Object?> xs) {
  /*read={x}, writtenAfter={x}*/
  () => x;
  /*none*/
  for (x in xs) {}
}

/*member: forInImplicitWriteBeforeClosureInLoop:declared={b, x, xs}, read={b, x, xs}, readCaptured={x}, assigned={x}*/
forInImplicitWriteBeforeClosureInLoop(Object? x, List<Object?> xs, bool b) {
  /*read={b, x, xs}, readCaptured={x}, assigned={x}*/
  while (b) {
    /*none*/
    for (x in xs) {}
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

// Writes in each kind of loop.

// This is the same as `parameterBeforeClosureInLoop`: it's where the table of
// kinds of write meets the table of kinds of context.
/*member: whileLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
whileLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: doLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
doLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  do {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  } while (b);
}

/*member: forLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
forLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  for (; b;) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: patternForLoop:declared={b, e, x}, read={b, x}, readCaptured={x}, assigned={x}*/
patternForLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  for (var [e] = [0]; b;) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: forInLoop:declared={es, x}, read={es, x}, readCaptured={x}, assigned={x}*/
forInLoop(Object? x, List<Object?> es) {
  /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/
  for (var e in es) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: patternForInLoop:declared={e, es, x}, read={es, x}, readCaptured={x}, assigned={x}*/
patternForInLoop(Object? x, List<List<Object?>> es) {
  /*read={x}, readCaptured={x}, assigned={x}*/
  for (var [e] in es) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: awaitForLoop:declared={s, x}, read={s, x}, readCaptured={x}, assigned={x}*/
awaitForLoop(Object? x, Stream<Object?> s) async {
  /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/
  await for (var e in s) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    () => x;
  }
}

/*member: collectionForLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionForLoop(Object? x, bool b) {
  [
    /*read={b, x}, readCaptured={x}, assigned={x}*/ for (; b;)
      [x = null, /*read={x}, writtenAfter={x}*/ () => x],
  ];
}

/*member: collectionForInLoop:declared={es, x}, read={es, x}, readCaptured={x}, assigned={x}*/
collectionForInLoop(Object? x, List<Object?> es) {
  [
    /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/ for (var e in es)
      [x = null, /*read={x}, writtenAfter={x}*/ () => x],
  ];
}

/*member: collectionPatternForLoop:declared={b, e, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionPatternForLoop(Object? x, bool b) {
  [
    /*read={b, x}, readCaptured={x}, assigned={x}*/ for (var [e] = [0]; b;)
      [x = null, /*read={x}, writtenAfter={x}*/ () => x],
  ];
}

/*member: collectionPatternForInLoop:declared={e, es, x}, read={es, x}, readCaptured={x}, assigned={x}*/
collectionPatternForInLoop(Object? x, List<List<Object?>> es) {
  [
    /*read={x}, readCaptured={x}, assigned={x}*/ for (var [e] in es)
      [x = null, /*read={x}, writtenAfter={x}*/ () => x],
  ];
}

/*member: collectionAwaitForLoop:declared={s, x}, read={s, x}, readCaptured={x}, assigned={x}*/
collectionAwaitForLoop(Object? x, Stream<Object?> s) async {
  [
    /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/ await for (var e
        in s)
      [x = null, /*read={x}, writtenAfter={x}*/ () => x],
  ];
}

/*member: labeledSwitch:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
labeledSwitch(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    L:
    case 0:
      x = null;
      /*read={x}, writtenAfter={x}*/
      () => x;
      continue L;
  }
}

// Writes in each kind of non-loop context.

/*member: block:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
block(Object? x) {
  {
    x = null;
    /*read={x}*/
    () => x;
  }
}

/*member: ifThen:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifThen(Object? x, bool b) {
  /*read={x}, readCaptured={x}, assigned={x}*/
  if (b) {
    x = null;
    /*read={x}*/
    () => x;
  }
}

/*member: ifElse:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifElse(Object? x, bool b) {
  /*none*/
  if (b) {
  } else {
    x = null;
    /*read={x}*/
    () => x;
  }
}

/*member: conditionalThen:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
conditionalThen(Object? x, bool b) {
  b /*read={x}, readCaptured={x}, assigned={x}*/
      ? [x = null, /*read={x}*/ () => x]
      : 0;
}

/*member: conditionalElse:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
conditionalElse(Object? x, bool b) {
  b /*none*/ ? 0 : [x = null, /*read={x}*/ () => x];
}

/*member: collectionIfThen:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionIfThen(Object? x, bool b) {
  [
    /*read={x}, readCaptured={x}, assigned={x}*/ if (b)
      [x = null, /*read={x}*/ () => x],
  ];
}

/*member: collectionIfElse:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
collectionIfElse(Object? x, bool b) {
  [
    /*none*/ if (b) 0 else [x = null, /*read={x}*/ () => x],
  ];
}

// Only `&&` has node info (see `and.dart`), so `||` has no annotation.
/*member: logicalAndRhs:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
logicalAndRhs(Object? x, bool b) {
  b /*read={x}, readCaptured={x}, assigned={x}*/ &&
      [x = null, /*read={x}*/ () => x].isNotEmpty;
}

/*member: logicalOrRhs:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
logicalOrRhs(Object? x, bool b) {
  b || [x = null, /*read={x}*/ () => x].isNotEmpty;
}

/*member: ifNullRhs:declared={o, x}, read={o, x}, readCaptured={x}, assigned={x}*/
ifNullRhs(Object? x, Object? o) {
  o /*analyzer.read={x}, readCaptured={x}, assigned={x}*/ ??
      [x = null, /*read={x}*/ () => x];
}

/*member: switchStatementCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchStatementCase(Object? x, int i) {
  /*analyzer.read={x}, readCaptured={x}, assigned={x}*/
  switch (i) {
    case 0:
      x = null;
      /*read={x}*/
      () => x;
  }
}

/*member: switchExpressionCase:declared={i, x}, read={i, x}, readCaptured={x}, assigned={x}*/
switchExpressionCase(Object? x, int i) {
  (switch (i) {
    _ => [x = null, /*read={x}*/ () => x],
  });
}

/*member: tryBody:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
tryBody(Object? x) {
  /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/
  try /*read={x}, readCaptured={x}, assigned={x}*/ {
    x = null;
    /*read={x}*/
    () => x;
  } catch (e) {}
}

/*member: catchClause:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
catchClause(Object? x) {
  /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/
  try /*none*/ {} catch (e) {
    x = null;
    /*read={x}*/
    () => x;
  }
}

/*member: finallyClause:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
finallyClause(Object? x) {
  /*none*/
  try /*none*/ {} finally {
    x = null;
    /*read={x}*/
    () => x;
  }
}

/*member: closureBody:declared={x}, read={x}, readCaptured={x}, assigned={x}, captured={x}*/
closureBody(Object? x) {
  /*read={x}, readCaptured={x}, assigned={x}*/
  () {
    x = null;
    /*read={x}*/
    () => x;
  };
}

// The iterable of a for-in loop is evaluated once, before the loop, so it
// isn't part of the loop.
/*member: forInIterable:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
forInIterable(Object? x) {
  /*declared={e}*/
  for (var e in [x = null, /*read={x}*/ () => x]) {}
}

// Writes in non-loop contexts nested inside a loop. The closure is inside the
// non-loop context too, so these also check that the enclosing loop is found
// through the non-loop context.

/*member: ifThenInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
ifThenInLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    /*read={x}, readCaptured={x}, assigned={x}*/
    if (b) {
      x = null;
      /*read={x}, writtenAfter={x}*/
      () => x;
    }
  }
}

/*member: tryBodyInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
tryBodyInLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    /*declared={e}, read={x}, readCaptured={x}, assigned={x}*/
    try /*read={x}, readCaptured={x}, assigned={x}*/ {
      x = null;
      /*read={x}, writtenAfter={x}*/
      () => x;
    } catch (e) {}
  }
}

/*member: closureBodyInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}, captured={x}*/
closureBodyInLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}, captured={x}*/
  while (b) {
    /*read={x}, readCaptured={x}, assigned={x}, writtenAfter={x}*/
    () {
      x = null;
      /*read={x}, writtenAfter={x}*/
      () => x;
    };
  }
}

// Closures passed as arguments.

/*member: closureArgument:declared={x}, read={x}, readCaptured={x}, assigned={x}*/
closureArgument(int x) {
  x = 0;
  intFn(/*read={x}*/ () => x);
}

/*member: closureArgumentInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
closureArgumentInLoop(int x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = 0;
    intFn(/*read={x}, writtenAfter={x}*/ () => x);
  }
}

// Other kinds of closure, inside a loop. (See `written_after.dart` for
// writes before and after them outside a loop.)

/*member: localFunctionInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
localFunctionInLoop(Object? x, bool b) {
  /*read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = null;
    /*read={x}, writtenAfter={x}*/
    void g() {
      x;
    }
  }
}

/*member: lateInitializerInLoop:declared={b, x}, read={b, x}, readCaptured={x}, assigned={x}*/
lateInitializerInLoop(Object? x, bool b) {
  /*declared={y}, read={b, x}, readCaptured={x}, assigned={x}*/
  while (b) {
    x = null;
    late var /*read={x}, writtenAfter={x}*/ y = x;
  }
}
