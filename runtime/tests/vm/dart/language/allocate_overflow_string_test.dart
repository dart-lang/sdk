// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart';

const interestingLengths = <int>[
  0x3FFFFFFF00000000,
  0x3FFFFFFFFFFFFFF0,
  0x3FFFFFFFFFFFFFFE,
  0x3FFFFFFFFFFFFFFF,
  0x4000000000000000,
  0x4000000000000001,
  0x5555555555555556,
  0x5555555555555557,
  0x7FFFFFFF00000000,
  0x7FFFFFFFFFFFFFF0,
  0x7FFFFFFFFFFFFFFE,
  0x7FFFFFFFFFFFFFFF,
];

main() {
  for (int interestingLength in interestingLengths) {
    print(interestingLength);

    Expect.throws(() {
      var oneByteString = "v";
      oneByteString *= interestingLength;
    }, (e) => e is OutOfMemoryError);

    for (final base in ["", "v", "ab", "\u{1000}"]) {
      for (final pad in [" ", "xy", "xyz", "abcd", "\u{1000}", "\u{1000}xy"]) {
        Expect.throws(
          () => base.padLeft(interestingLength, pad),
          (e) => e is OutOfMemoryError,
        );
        Expect.throws(
          () => base.padRight(interestingLength, pad),
          (e) => e is OutOfMemoryError,
        );
      }

      Expect.equals(base, base.padLeft(interestingLength, ""));
      Expect.equals(base, base.padRight(interestingLength, ""));
    }
  }

  // Multiplication does not overflow int64, but adding base.length does:
  // delta = 0x1999999999999999, 5 * delta = MAX_INT64 - 2, + 3 overflows.
  for (final base in ["abc", "\u{1000}bc"]) {
    for (final pad in ["12345", "\u{1000}2345"]) {
      for (final width in [1844674407370955161, 1844674407370955164]) {
        Expect.throws(
          () => base.padLeft(width, pad),
          (e) => e is OutOfMemoryError,
        );
        Expect.throws(
          () => base.padRight(width, pad),
          (e) => e is OutOfMemoryError,
        );
      }
    }
  }

  const minInt64 = -0x8000000000000000;
  for (final base in ["", "v", "ab", "\u{1000}"]) {
    for (final pad in ["", " ", "xyz", "\u{1000}"]) {
      Expect.equals(base, base.padLeft(minInt64, pad));
      Expect.equals(base, base.padRight(minInt64, pad));
    }
  }
}
