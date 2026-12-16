// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that the `closure-creation-order` behavior
// (https://github.com/dart-lang/language/issues/1536) does not take effect
// when the `closure-creation-order` feature flag is disabled.

// @dart=3.13

import 'package:expect/static_type_helper.dart';

void writeBeforeClosure(Object x) {
  x = 0;
  if (x is int) {
    () {
      x.expectStaticType<Exactly<Object>>();
    };
  }
}

void writeBeforeClosure_await(Object x) {
  x = 0;
  () async {
    if (x is int) {
      x.expectStaticType<Exactly<int>>();
      await null;
      x.expectStaticType<Exactly<Object>>();
    }
  };
}

void writeInElseBranch(Object x) {
  if (x is int) {
    () {
      x.expectStaticType<Exactly<Object>>();
    };
  } else {
    x = 'a';
  }
}

void writeInElseBranch_late(bool b) {
  late int x;
  if (b) {
    () {
      x;
    };
  } else {
    x = 0;
  }
}

void f(Object? a, Object? b) {}

void writeInLaterArgument(int? x) {
  // Without the feature, a write in a later argument discards promotions
  // inside a deferred function literal argument, even though flow analysis
  // visits the write first.
  f(() {
    x.expectStaticType<Exactly<int?>>();
  }, x = 0);
}

void patternForInLaterWriteCapture(List<List<Object>> list) {
  for (var [x] in list) {
    if (x is int) {
      // Without the feature, a pattern for-in variable that a closure later in
      // the body writes can't be promoted anywhere in the body (see
      // https://github.com/dart-lang/language/issues/4821).
      x.expectStaticType<Exactly<Object>>();
    }
    () {
      x = 'a';
    };
  }
}

void patternForInLaterWrite(List<List<int>> list) {
  for (var [int? x] in list) {
    // Without the feature, a pattern for-in variable that is written in the
    // body loses the promotion it gets from matching the pattern on entry to
    // the body (see https://github.com/dart-lang/language/issues/4821).
    x.expectStaticType<Exactly<int?>>();
    x = null;
  }
}

void forLoopVariableWriteInUpdater() {
  var i = 0;
  for (Object x = 0; i++ < 1; x = 'a') {
    if (x is int) {
      () {
        // Without the feature, a `for` loop variable that is written in the
        // updaters can't be promoted inside a closure in the loop, even though
        // the updaters operate on the next iteration's copy of the variable.
        x.expectStaticType<Exactly<Object>>();
      };
    }
  }
}

main() {
  writeBeforeClosure(0);
  writeBeforeClosure_await(0);
  writeInElseBranch(0);
  writeInElseBranch_late(false);
  writeInLaterArgument(null);
  patternForInLaterWriteCapture([
    [0],
    ['a'],
  ]);
  patternForInLaterWrite([
    [0],
  ]);
  forLoopVariableWriteInUpdater();
}
