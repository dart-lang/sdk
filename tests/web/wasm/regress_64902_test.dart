// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart';

class Other {
  int get bitLength => -1;
  int get trailingZeroBitCount => -2;
  int get oneBitCount => -3;
}

@pragma('wasm:never-inline')
void checkDynamicInt(
  dynamic value,
  int expectedBitLength,
  int expectedTrailingZeroBitCount,
  int expectedOneBitCount,
) {
  Expect.equals(expectedBitLength, value.bitLength);
  Expect.equals(expectedTrailingZeroBitCount, value.trailingZeroBitCount);
  Expect.equals(expectedOneBitCount, value.oneBitCount);
}

void main() {
  final values = <dynamic>[
    Other(),
    BigInt.from(1234),
    int.parse('0'),
    int.parse('1'),
    int.parse('-1'),
    int.parse('-2'),
    int.parse('1234'),
    int.parse('1234567890123'),
    int.parse('9223372036854775807'), // max 64-bit signed int
    int.parse('-9223372036854775808'), // min 64-bit signed int
  ];

  // Prevent TFA from devirtualizing dynamic getter calls to BoxedInt.
  checkDynamicInt(values[0], -1, -2, -3);
  Expect.equals(11, values[1].bitLength);

  checkDynamicInt(values[2], 0, 64, 0);
  checkDynamicInt(values[3], 1, 0, 1);
  checkDynamicInt(values[4], 0, 0, 64);
  checkDynamicInt(values[5], 1, 1, 63);
  checkDynamicInt(values[6], 11, 1, 5);
  checkDynamicInt(values[7], 41, 0, 23);
  checkDynamicInt(values[8], 63, 0, 63);
  checkDynamicInt(values[9], 63, 63, 1);
}
