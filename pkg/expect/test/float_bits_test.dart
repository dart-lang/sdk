// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests FloatBits.negate on the presets.

import "package:expect/expect.dart";
import "package:expect/float_bits.dart";

void main() {
  const pairs = <(FloatBits, FloatBits)>[
    (Float64.positiveInfinity, Float64.negativeInfinity),
    (Float64.positiveZero, Float64.negativeZero),
    (Float64.positiveNormal, Float64.negativeNormal),
    (Float64.positiveQuietNan, Float64.negativeQuietNan),
    (Float64.positiveSmallestSubnormal, Float64.negativeSmallestSubnormal),
    (Float64.positiveLargestSubnormal, Float64.negativeLargestSubnormal),
    (Float64.positiveSmallestNormal, Float64.negativeSmallestNormal),
    (Float64.positiveLargestNormal, Float64.negativeLargestNormal),
    (Float64.positiveQuietNanLowPayload, Float64.negativeQuietNanLowPayload),
    (
      Float64.positiveSignalingNanLowPayload,
      Float64.negativeSignalingNanLowPayload,
    ),
    (Float32.positiveInfinity, Float32.negativeInfinity),
    (Float32.positiveZero, Float32.negativeZero),
    (Float32.positiveNormal, Float32.negativeNormal),
    (Float32.positiveSmallestSubnormal, Float32.negativeSmallestSubnormal),
    (Float32.positiveLargestSubnormal, Float32.negativeLargestSubnormal),
    (Float32.positiveSmallestNormal, Float32.negativeSmallestNormal),
    (Float32.positiveLargestNormal, Float32.negativeLargestNormal),
    (Float32.positiveQuietNan, Float32.negativeQuietNan),
    (Float32.positiveQuietNanPayload, Float32.negativeQuietNanPayload),
    (Float32.positiveSignalingNanPayload, Float32.negativeSignalingNanPayload),
  ];
  for (final (positive, negative) in pairs) {
    Expect.equals(negative, positive.negate());
    Expect.equals(positive, negative.negate());
  }
}
