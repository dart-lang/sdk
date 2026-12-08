// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// dart2wasmOptions=--extra-compiler-option=--cfg

import 'dart:math' as math;

import 'package:expect/expect.dart';

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int doubleEqual(double a, double b) => a == b ? 1 : 0;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int doubleIsNaN(double a) => a.isNaN ? 1 : 0;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int doubleLess(double a, double b) => a < b ? 1 : 0;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int doubleLessOrEqual(double a, double b) => a <= b ? 1 : 0;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int doubleGreater(double a, double b) => a > b ? 1 : 0;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int doubleGreaterOrEqual(double a, double b) => a >= b ? 1 : 0;

// Comparisons against constants. Includes constant on the left and right to
// cover when it gets swapped on canonicalization.
@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int doubleSign(double a) => 0.0 < a ? 1 : (a < 0.0 ? -1 : 0);

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int intOps(int a, int b) {
  int r = 0;
  r += a + b;
  r += a - b;
  r += a * b;
  r += a & b;
  r += a | b;
  r += a ^ b;
  r += a << 2;
  r += a >> 1;
  r += a >>> 1;
  r += -a;
  r += ~b;
  return r;
}

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int greaterOrEqual(int a, int b) => a >= b ? 1 : 0;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleAdd(double a, double b) => a + b;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleSub(double a, double b) => a - b;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleMul(double a, double b) => a * b;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleDiv(double a, double b) => a / b;

// The CFG simplifier rewrites `a * a` to `square`.
@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleSquare(double a) => a * a;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleNeg(double a) => -a;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleAbs(double a) => a.abs();

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleSqrt(double a) => math.sqrt(a);

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleFloorToDouble(double a) => a.floorToDouble();

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleCeilToDouble(double a) => a.ceilToDouble();

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double doubleTruncateToDouble(double a) => a.truncateToDouble();

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double intToDouble(int a) => a.toDouble();

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double mixedAdd(int a, double b) => a + b;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double mixedSub(double a, int b) => a - b;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
double intDiv(int a, int b) => a / b;

void main() {
  final int0 = int.parse('0');
  final int3 = int.parse('3');
  final int5 = int.parse('5');
  final int10 = int.parse('10');
  final negFive = int.parse('-5');

  // Int operations
  Expect.equals(108, intOps(int10, int3));

  // Greater or equal
  Expect.equals(1, greaterOrEqual(int5, int3));
  Expect.equals(1, greaterOrEqual(int5, int5));
  Expect.equals(0, greaterOrEqual(int3, int5));
  Expect.equals(1, greaterOrEqual(int0, negFive));
  Expect.equals(0, greaterOrEqual(negFive, int0));

  final d1 = double.parse('1.5');
  final d2 = double.parse('2.5');
  final zero = double.parse('0.0');
  final negZero = double.parse('-0.0');
  final nan = double.parse('NaN');

  // Double equality (IEEE: NaN != NaN, 0.0 == -0.0)
  Expect.equals(1, doubleEqual(d1, d1));
  Expect.equals(0, doubleEqual(d1, d2));
  Expect.equals(1, doubleEqual(zero, negZero));
  Expect.equals(0, doubleEqual(nan, nan));

  // isNaN is lowered to doubleNotEqual(x, x)
  Expect.equals(0, doubleIsNaN(d1));
  Expect.equals(1, doubleIsNaN(nan));

  // Double ordering (all false when either operand is NaN)
  Expect.equals(1, doubleLess(d1, d2));
  Expect.equals(0, doubleLess(d2, d1));
  Expect.equals(0, doubleLess(d1, d1));
  Expect.equals(0, doubleLess(nan, d1));

  Expect.equals(1, doubleLessOrEqual(d1, d2));
  Expect.equals(1, doubleLessOrEqual(d1, d1));
  Expect.equals(0, doubleLessOrEqual(d2, d1));
  Expect.equals(0, doubleLessOrEqual(d1, nan));

  Expect.equals(1, doubleGreater(d2, d1));
  Expect.equals(0, doubleGreater(d1, d2));
  Expect.equals(0, doubleGreater(d1, d1));
  Expect.equals(0, doubleGreater(nan, d1));

  Expect.equals(1, doubleGreaterOrEqual(d2, d1));
  Expect.equals(1, doubleGreaterOrEqual(d1, d1));
  Expect.equals(0, doubleGreaterOrEqual(d1, d2));
  Expect.equals(0, doubleGreaterOrEqual(d1, nan));

  Expect.equals(1, doubleSign(d1));
  Expect.equals(-1, doubleSign(double.parse('-1.5')));
  Expect.equals(0, doubleSign(zero));
  Expect.equals(0, doubleSign(negZero));
  Expect.equals(0, doubleSign(nan));

  final negD1 = double.parse('-1.5');

  // Double arithmetic
  Expect.equals(4.0, doubleAdd(d1, d2));
  Expect.equals(-1.0, doubleSub(d1, d2));
  Expect.equals(3.75, doubleMul(d1, d2));
  Expect.equals(0.6, doubleDiv(d1, d2));
  Expect.equals(6.25, doubleSquare(d2));

  // Unary double operations
  Expect.equals(-1.5, doubleNeg(d1));
  Expect.isTrue(doubleNeg(zero).isNegative); // Not `0.0 - a`.
  Expect.equals(1.5, doubleAbs(negD1));
  Expect.isFalse(doubleAbs(negZero).isNegative); // Not `a < 0 ? -a : a`.
  Expect.equals(1.5, doubleSqrt(double.parse('2.25')));
  Expect.equals(-2.0, doubleFloorToDouble(negD1));
  Expect.equals(2.0, doubleCeilToDouble(d1));
  Expect.equals(1.0, doubleTruncateToDouble(d1));
  Expect.equals(-1.0, doubleTruncateToDouble(negD1));

  // Int to double conversions
  Expect.equals(-5.0, intToDouble(negFive));
  Expect.equals(4.5, mixedAdd(int3, d1));
  Expect.equals(-3.5, mixedSub(d1, int5));
  Expect.equals(0.6, intDiv(int3, int5));
}
