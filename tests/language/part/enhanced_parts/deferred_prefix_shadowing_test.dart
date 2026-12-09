// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=enhanced-parts

// Regression test for https://github.com/dart-lang/sdk/issues/65120.
// Tests shadowing between deferred and non-deferred import prefixes with the
// same name across a library and its parts (in both orders) as well as two
// deferred imports with the same prefix name in different parts.

import 'package:async_helper/async_helper.dart';
import 'package:expect/expect.dart';

import 'src/lib_x.dart' as p1;
import 'src/lib_xy.dart' deferred as p2;

part 'deferred_prefix_shadowing_part1.dart';
part 'deferred_prefix_shadowing_part2.dart';

Future<void> main() async {
  asyncStart();

  // Non-deferred prefixes are immediately usable.
  Expect.equals('x1', p1.x1);
  Expect.equals('x2', part2NonDeferredP2());

  // Deferred prefixes throw before loadLibrary().
  Expect.throws(() => p2.x2);
  Expect.throws(() => part1DeferredP1());
  Expect.throws(() => part1DeferredP3());
  Expect.throws(() => part2DeferredP3());

  // Deferred prefix in main library shadowed by non-deferred prefix in part2.
  await p2.loadLibrary();
  Expect.equals('y2', p2.x2);
  Expect.equals('x2', part2NonDeferredP2());

  // Non-deferred prefix in main library shadowed by deferred prefix in part1.
  await part1LoadP1();
  Expect.equals('y1', part1DeferredP1());
  Expect.equals('x1', p1.x1);

  // Two deferred prefixes with the same name in sibling parts load independently.
  await part1LoadP3();
  Expect.equals('x3', part1DeferredP3());
  Expect.throws(() => part2DeferredP3());

  await part2LoadP3();
  Expect.equals('y3', part2DeferredP3());

  asyncEnd();
}
