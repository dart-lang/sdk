// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment
// (https://github.com/dart-lang/language/issues/1536): a promotion is kept
// inside a closure unless the variable might be written after the closure is
// created.

writeBeforeClosure(Object x) {
  x = 0;
  if (x is int) {
    return () => x.isEven;
  }
  return null;
}

writeAfterClosure(Object x) {
  Function? f;
  if (x is int) {
    f = () => x;
  }
  x = 'a';
  return f;
}

lateInitializer(Object x) {
  x = 0;
  if (x is int) {
    late var y = x.isEven;
    return y;
  }
  return null;
}

awaitInClosure(Object x) {
  x = 0;
  return () async {
    if (x is int) {
      await null;
      return x.isEven;
    }
    return null;
  };
}

awaitInClosureWriteAfter(Object x) {
  var f = () async {
    if (x is int) {
      await null;
      return x;
    }
    return null;
  };
  x = 'a';
  return f;
}

patternForInLaterWriteCapture(List<List<Object>> list) {
  for (var [x] in list) {
    if (x is int) {
      x.isEven;
    }
    () {
      x = 'a';
    };
  }
}

patternForInElementLaterWriteCapture(List<List<Object>> list) {
  return [
    for (var [x] in list) ...[
      if (x is int) x.isEven,
      () {
        x = 'a';
      },
    ],
  ];
}

main() {
  writeBeforeClosure(0);
  writeAfterClosure(0);
  lateInitializer(0);
  awaitInClosure(0);
  awaitInClosureWriteAfter(0);
  patternForInLaterWriteCapture([
    [0],
    ['a'],
  ]);
  patternForInElementLaterWriteCapture([
    [0],
    ['a'],
  ]);
}
