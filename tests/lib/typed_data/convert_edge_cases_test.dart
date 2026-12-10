// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests Float32x4.fromFloat64x2 and Float64x2.fromFloat32x4 on edge cases.

import 'dart:typed_data';

import "package:expect/expect.dart";
import "package:expect/float_bits.dart";

void main() {
  const f32MaxAsF64 = Float64(0x47EFFFFF, 0xE0000000);
  const f32MaxTie = Float64(0x47EFFFFF, 0xF0000000);
  const belowF32MaxTie = Float64(0x47EFFFFF, 0xEFFFFFFF);
  const oneTieDown = Float64(0x3FF00000, 0x10000000); // 1 + 2^-24
  const oneTieUp = Float64(0x3FF00000, 0x30000000); // 1 + 3 * 2^-24
  const f32SubMinAsF64 = Float64(0x36A00000, 0); // 2^-149
  const f32SubMinTie = Float64(0x36900000, 0); // 2^-150
  const f32SubMaxAsF64 = Float64(0x380FFFFF, 0xC0000000);
  const f32NormMinAsF64 = Float64(0x38100000, 0);
  const f32SubNormTie = Float64(0x380FFFFF, 0xE0000000); // 2^-126 - 2^-150
  const belowF32SubNormTie = Float64(0x380FFFFF, 0xDFFFFFFF);

  const one32 = Float32(0x3F800000);
  const oneUp32 = Float32(0x3F800002);

  const positiveDemoteCases = [
    (Float64.positiveInfinity, Float32.positiveInfinity),
    (Float64.positiveZero, Float32.positiveZero),
    (Float64.positiveNormal, Float32.positiveNormal),
    (Float64.positiveSmallestSubnormal, Float32.positiveZero),
    (Float64.positiveLargestSubnormal, Float32.positiveZero),
    (Float64.positiveSmallestNormal, Float32.positiveZero),
    (Float64.positiveLargestNormal, Float32.positiveInfinity),
    (oneTieDown, one32),
    (oneTieUp, oneUp32),
    (f32MaxAsF64, Float32.positiveLargestNormal),
    (f32MaxTie, Float32.positiveInfinity),
    (belowF32MaxTie, Float32.positiveLargestNormal),
    (f32NormMinAsF64, Float32.positiveSmallestNormal),
    (f32SubNormTie, Float32.positiveSmallestNormal),
    (belowF32SubNormTie, Float32.positiveLargestSubnormal),
    (f32SubMinAsF64, Float32.positiveSmallestSubnormal),
    (f32SubMinTie, Float32.positiveZero),
    (Float64.positiveQuietNan, Float32.positiveQuietNan),
    (Float64.positiveQuietNanLowPayload, Float32.positiveQuietNan),
    (Float64.positiveSignalingNanLowPayload, Float32.positiveQuietNan),
  ];

  const positivePromoteCases = [
    (Float32.positiveInfinity, Float64.positiveInfinity),
    (Float32.positiveZero, Float64.positiveZero),
    (Float32.positiveNormal, Float64.positiveNormal),
    (Float32.positiveSmallestSubnormal, f32SubMinAsF64),
    (Float32.positiveLargestSubnormal, f32SubMaxAsF64),
    (Float32.positiveSmallestNormal, f32NormMinAsF64),
    (Float32.positiveLargestNormal, f32MaxAsF64),
    (Float32.positiveQuietNan, Float64.positiveQuietNan),
    (Float32.positiveQuietNanPayload, Float64.positiveQuietNan),
    (Float32.positiveSignalingNanPayload, Float64.positiveQuietNan),
  ];

  final demoteCases = [
    for (final (operand, want) in positiveDemoteCases) ...[
      (operand, want),
      (operand.negate(), want.negate()),
    ],
  ];

  final promoteCases = [
    for (final (operand, want) in positivePromoteCases) ...[
      (operand, want),
      (operand.negate(), want.negate()),
    ],
  ];

  void check(String name, FloatBits operand, FloatBits want, FloatBits got) {
    // The sign and payload of a converted NaN are unspecified.
    if (want.isNaN) {
      Expect.isTrue(got.isNaN, '$name($operand) was $got');
      return;
    }
    if (subnormalsAreZero && (operand.isSubnormal || want.isSubnormal)) {
      final g = got.toDouble();
      if (g == 0 && g.isNegative == want.toDouble().isNegative) return;
    }
    Expect.equals(want, got, '$name($operand)');
  }

  (Float32, Float32) demote(double x, double y) {
    final bits = Int32x4.fromFloat32x4Bits(
      Float32x4.fromFloat64x2(Float64x2(x, y)),
    );
    Expect.equals(Float32.positiveZero, Float32(bits.z.toUnsigned(32)));
    Expect.equals(Float32.positiveZero, Float32(bits.w.toUnsigned(32)));
    return (Float32(bits.x.toUnsigned(32)), Float32(bits.y.toUnsigned(32)));
  }

  // The operand goes into one lane and 1.0 into the other, so a conversion
  // that swaps or duplicates lanes fails.
  for (final (operand, want) in demoteCases) {
    final v = operand.toDouble();
    final (x1, y1) = demote(v, 1.0);
    check('fromFloat64x2 x', operand, want, x1);
    Expect.equals(one32, y1, '$operand');
    final (x2, y2) = demote(1.0, v);
    Expect.equals(one32, x2, '$operand');
    check('fromFloat64x2 y', operand, want, y2);
  }

  (Float64, Float64) promote(int x, int y) {
    final r = Float64x2.fromFloat32x4(
      Float32x4.fromInt32x4Bits(Int32x4(x, y, one32.bits, one32.bits)),
    );
    return (Float64.fromDouble(r.x), Float64.fromDouble(r.y));
  }

  const one64 = Float64(0x3FF00000, 0);
  for (final (operand, want) in promoteCases) {
    final (x1, y1) = promote(operand.bits, one32.bits);
    check('fromFloat32x4 x', operand, want, x1);
    Expect.equals(one64, y1, '$operand');
    final (x2, y2) = promote(one32.bits, operand.bits);
    Expect.equals(one64, x2, '$operand');
    check('fromFloat32x4 y', operand, want, y2);
  }
}
