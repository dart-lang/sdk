// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that flow analysis sees the write to a variable that's assigned by a
// subpattern nested inside a cast pattern, a null-assert pattern, or a rest
// pattern of a pattern assignment.

import 'package:expect/static_type_helper.dart';

void castWriteCaptured(Object x, List<Object> list) {
  () {
    [x as int] = list;
  };
  // `x` is write captured, so it can't be promoted.
  if (x is int) {
    x.expectStaticType<Exactly<Object>>();
  }
}

void castInLoop(Object x, List<Object> list) {
  if (x is int) {
    for (var i = 0; i < 2; i++) {
      // `x` is written in the loop, so the promotion is discarded.
      x.expectStaticType<Exactly<Object>>();
      [x as int] = list;
    }
  }
}

void nullAssertWriteCaptured(Object x, List<Object?> list) {
  () {
    [x!] = list;
  };
  if (x is int) {
    x.expectStaticType<Exactly<Object>>();
  }
}

void nullAssertInLoop(Object x, List<Object?> list) {
  if (x is int) {
    for (var i = 0; i < 2; i++) {
      x.expectStaticType<Exactly<Object>>();
      [x!] = list;
    }
  }
}

void restWriteCaptured(Object x, List<Object> list) {
  () {
    [...[x]] = list;
  };
  if (x is int) {
    x.expectStaticType<Exactly<Object>>();
  }
}

void restInLoop(Object x, List<Object> list) {
  if (x is int) {
    for (var i = 0; i < 2; i++) {
      x.expectStaticType<Exactly<Object>>();
      [...[x]] = list;
    }
  }
}

main() {
  castWriteCaptured(0, [0]);
  castInLoop(0, [0]);
  nullAssertWriteCaptured(0, [0]);
  nullAssertInLoop(0, [0]);
  restWriteCaptured(0, [0]);
  restInLoop(0, [0]);
}
