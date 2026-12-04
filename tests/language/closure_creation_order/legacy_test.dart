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

main() {
  writeBeforeClosure(0);
  writeBeforeClosure_await(0);
  writeInElseBranch(0);
  writeInElseBranch_late(false);
  writeInLaterArgument(null);
}
