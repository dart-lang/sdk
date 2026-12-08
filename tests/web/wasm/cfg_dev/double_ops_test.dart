// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Adapted from tests/web/wasm/cfg/numbers_test.dart.

import 'dart:math' as math;

// Equivalent of Expect.equals until package:expect is supported.
void expectEquals(double expected, double actual) =>
    print(expected == actual ? 'pass' : 'fail');

double doubleAdd(double a, double b) => a + b;

double doubleSub(double a, double b) => a - b;

double doubleMul(double a, double b) => a * b;

double doubleDiv(double a, double b) => a / b;

double doubleNeg(double a) => -a;

double doubleAbs(double a) => a.abs();

double doubleSqrt(double a) => math.sqrt(a);

double doubleFloorToDouble(double a) => a.floorToDouble();

double doubleCeilToDouble(double a) => a.ceilToDouble();

double doubleTruncateToDouble(double a) => a.truncateToDouble();

double intToDouble(int a) => a.toDouble();

double mixedAdd(int a, double b) => a + b;

double mixedSub(double a, int b) => a - b;

double intDiv(int a, int b) => a / b;

void main() {
  // Binary double operations.
  expectEquals(4.0, doubleAdd(1.5, 2.5));
  expectEquals(-1.0, doubleSub(1.5, 2.5));
  expectEquals(3.75, doubleMul(1.5, 2.5));
  expectEquals(0.6, doubleDiv(1.5, 2.5));

  // Unary double operations.
  expectEquals(-1.5, doubleNeg(1.5));
  expectEquals(1.5, doubleAbs(-1.5));
  expectEquals(1.5, doubleSqrt(2.25));
  expectEquals(-2.0, doubleFloorToDouble(-1.5));
  expectEquals(2.0, doubleCeilToDouble(1.5));
  expectEquals(1.0, doubleTruncateToDouble(1.5));
  expectEquals(-1.0, doubleTruncateToDouble(-1.5));

  // Int to double conversions.
  expectEquals(-5.0, intToDouble(-5));
  expectEquals(4.5, mixedAdd(3, 1.5));
  expectEquals(-3.5, mixedSub(1.5, 5));
  expectEquals(0.6, intDiv(3, 5));
}
