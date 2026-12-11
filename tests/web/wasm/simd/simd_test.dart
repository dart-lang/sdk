// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// dart2wasmOptions=--extra-compiler-option=--enable-experimental-wasm-interop

import 'package:expect/expect.dart';

// ignore: import_internal_library
import 'dart:_wasm';

void main() {
  final failures = <(String, Object, StackTrace)>[];

  void runTest(String name, void Function() testFn) {
    print('Running $name...');
    try {
      testFn();
    } catch (e, st) {
      print('  Failed: $e');
      failures.add((name, e, st));
    }
  }

  runTest('testI64x2', _testI64x2);
  runTest('testI8x16', _testI8x16);
  runTest('testI32x4', _testI32x4);
  runTest('testI16x8', _testI16x8);
  runTest('testF32x4', _testF32x4);
  runTest('testF64x2', _testF64x2);
  runTest('testV128', _testV128);

  if (failures.isNotEmpty) {
    print('\n${failures.length} tests failed:');
    for (var (name, e, st) in failures) {
      print('  $name: $e');
      print(st);
      print('');
    }
    throw 'Tests failed';
  } else {
    print('\nAll tests passed!');
  }
}

void _testI8x16() {
  // splat
  var v1 = WasmI8x16.splat(WasmI32.fromInt(10));
  var v2 = WasmI8x16.splat(WasmI32.fromInt(20));

  Expect.equals(v1.extractLaneSigned(0).toIntSigned(), 10);
  Expect.equals(v1.extractLaneUnsigned(0).toIntUnsigned(), 10);
  Expect.equals(v1.extractLaneSigned(15).toIntSigned(), 10);
  Expect.equals(v1.extractLaneUnsigned(15).toIntUnsigned(), 10);

  // replaceLane
  var v3 = v1.replaceLane(0, WasmI32.fromInt(5));
  Expect.equals(v3.extractLaneSigned(0).toIntSigned(), 5);
  Expect.equals(v3.extractLaneSigned(1).toIntSigned(), 10);

  // +
  var vAdd = v1 + v2;
  Expect.equals(vAdd.extractLaneSigned(0).toIntSigned(), 30);
  Expect.equals(vAdd.extractLaneSigned(15).toIntSigned(), 30);

  // -
  var vSub = v2 - v1;
  Expect.equals(vSub.extractLaneSigned(0).toIntSigned(), 10);
  Expect.equals(vSub.extractLaneSigned(15).toIntSigned(), 10);

  // unary -
  var vNeg = -v1;
  Expect.equals(vNeg.extractLaneSigned(0).toIntSigned(), -10);
  Expect.equals(vNeg.extractLaneSigned(15).toIntSigned(), -10);

  // eq
  var vEq = v1.eq(WasmI8x16.splat(WasmI32.fromInt(10))); // 10 == 10
  _expectCmpTrue(vEq.extractLaneSigned(0).toIntSigned()); // True is -1 (all 1s)
  vEq = v1.eq(WasmI8x16.splat(WasmI32.fromInt(11))); // 10 != 11
  _expectCmpFalse(vEq.extractLaneSigned(0).toIntSigned()); // False is 0

  // i8x16.bitmask
  {
    final _0 = WasmI8x16.splat(WasmI32.fromInt(0));
    final _n1 = WasmI32.fromInt(-1);
    final _n2 = WasmI32.fromInt(-2);
    final _sign = WasmI32.fromInt(0x80);
    final _max = WasmI32.fromInt(0x7F);
    Expect.equals(_0.bitmask.toIntUnsigned(), 0x0);
    // -1 has all bits set.
    Expect.equals(WasmI8x16.splat(_n1).bitmask.toIntUnsigned(), 0xFFFF);
    Expect.equals(_0.replaceLane(0, _n1).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _n1).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _n1).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _n1).bitmask.toIntUnsigned(), 1 << 3);
    Expect.equals(_0.replaceLane(4, _n1).bitmask.toIntUnsigned(), 1 << 4);
    Expect.equals(_0.replaceLane(5, _n1).bitmask.toIntUnsigned(), 1 << 5);
    Expect.equals(_0.replaceLane(6, _n1).bitmask.toIntUnsigned(), 1 << 6);
    Expect.equals(_0.replaceLane(7, _n1).bitmask.toIntUnsigned(), 1 << 7);
    Expect.equals(_0.replaceLane(8, _n1).bitmask.toIntUnsigned(), 1 << 8);
    Expect.equals(_0.replaceLane(9, _n1).bitmask.toIntUnsigned(), 1 << 9);
    Expect.equals(_0.replaceLane(10, _n1).bitmask.toIntUnsigned(), 1 << 10);
    Expect.equals(_0.replaceLane(11, _n1).bitmask.toIntUnsigned(), 1 << 11);
    Expect.equals(_0.replaceLane(12, _n1).bitmask.toIntUnsigned(), 1 << 12);
    Expect.equals(_0.replaceLane(13, _n1).bitmask.toIntUnsigned(), 1 << 13);
    Expect.equals(_0.replaceLane(14, _n1).bitmask.toIntUnsigned(), 1 << 14);
    Expect.equals(_0.replaceLane(15, _n1).bitmask.toIntUnsigned(), 1 << 15);
    // -2 has every bit except the lowest set, including the sign bit.
    Expect.equals(WasmI8x16.splat(_n2).bitmask.toIntUnsigned(), 0xFFFF);
    Expect.equals(_0.replaceLane(0, _n2).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _n2).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _n2).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _n2).bitmask.toIntUnsigned(), 1 << 3);
    Expect.equals(_0.replaceLane(4, _n2).bitmask.toIntUnsigned(), 1 << 4);
    Expect.equals(_0.replaceLane(5, _n2).bitmask.toIntUnsigned(), 1 << 5);
    Expect.equals(_0.replaceLane(6, _n2).bitmask.toIntUnsigned(), 1 << 6);
    Expect.equals(_0.replaceLane(7, _n2).bitmask.toIntUnsigned(), 1 << 7);
    Expect.equals(_0.replaceLane(8, _n2).bitmask.toIntUnsigned(), 1 << 8);
    Expect.equals(_0.replaceLane(9, _n2).bitmask.toIntUnsigned(), 1 << 9);
    Expect.equals(_0.replaceLane(10, _n2).bitmask.toIntUnsigned(), 1 << 10);
    Expect.equals(_0.replaceLane(11, _n2).bitmask.toIntUnsigned(), 1 << 11);
    Expect.equals(_0.replaceLane(12, _n2).bitmask.toIntUnsigned(), 1 << 12);
    Expect.equals(_0.replaceLane(13, _n2).bitmask.toIntUnsigned(), 1 << 13);
    Expect.equals(_0.replaceLane(14, _n2).bitmask.toIntUnsigned(), 1 << 14);
    Expect.equals(_0.replaceLane(15, _n2).bitmask.toIntUnsigned(), 1 << 15);
    // 0x7F has every bit except the sign bit set.
    Expect.equals(WasmI8x16.splat(_max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(0, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(1, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(2, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(3, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(4, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(5, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(6, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(7, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(8, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(9, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(10, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(11, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(12, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(13, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(14, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(15, _max).bitmask.toIntUnsigned(), 0x0);
    // 0x80 has only the sign bit set.
    Expect.equals(WasmI8x16.splat(_sign).bitmask.toIntUnsigned(), 0xFFFF);
    Expect.equals(_0.replaceLane(0, _sign).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _sign).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _sign).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _sign).bitmask.toIntUnsigned(), 1 << 3);
    Expect.equals(_0.replaceLane(4, _sign).bitmask.toIntUnsigned(), 1 << 4);
    Expect.equals(_0.replaceLane(5, _sign).bitmask.toIntUnsigned(), 1 << 5);
    Expect.equals(_0.replaceLane(6, _sign).bitmask.toIntUnsigned(), 1 << 6);
    Expect.equals(_0.replaceLane(7, _sign).bitmask.toIntUnsigned(), 1 << 7);
    Expect.equals(_0.replaceLane(8, _sign).bitmask.toIntUnsigned(), 1 << 8);
    Expect.equals(_0.replaceLane(9, _sign).bitmask.toIntUnsigned(), 1 << 9);
    Expect.equals(_0.replaceLane(10, _sign).bitmask.toIntUnsigned(), 1 << 10);
    Expect.equals(_0.replaceLane(11, _sign).bitmask.toIntUnsigned(), 1 << 11);
    Expect.equals(_0.replaceLane(12, _sign).bitmask.toIntUnsigned(), 1 << 12);
    Expect.equals(_0.replaceLane(13, _sign).bitmask.toIntUnsigned(), 1 << 13);
    Expect.equals(_0.replaceLane(14, _sign).bitmask.toIntUnsigned(), 1 << 14);
    Expect.equals(_0.replaceLane(15, _sign).bitmask.toIntUnsigned(), 1 << 15);
  }

  // i8x16.ne
  {
    final ten = WasmI8x16.splat(WasmI32.fromInt(10));
    _expectCmpFalse(ten.ne(ten).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(
      ten
          .ne(WasmI8x16.splat(WasmI32.fromInt(11)))
          .extractLaneSigned(0)
          .toIntSigned(),
    );
  }

  // i8x16.lt/gt/le/ge, _s and _u
  {
    final ten = WasmI8x16.splat(WasmI32.fromInt(10));
    final twenty = WasmI8x16.splat(WasmI32.fromInt(20));
    _expectCmpTrue(ten.ltS(twenty).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(twenty.gtS(ten).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(ten.leS(ten).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(ten.geS(ten).extractLaneSigned(0).toIntSigned());
    // -1 is 255 as unsigned: below 1 signed, above it unsigned.
    final neg = WasmI8x16.splat(WasmI32.fromInt(-1));
    final one = WasmI8x16.splat(WasmI32.fromInt(1));
    _expectCmpTrue(neg.ltS(one).extractLaneSigned(0).toIntSigned());
    _expectCmpFalse(neg.ltU(one).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(neg.gtU(one).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(neg.geU(one).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(one.leU(neg).extractLaneSigned(0).toIntSigned());
  }

  // i8x16.min_s/min_u and max_s/max_u
  {
    final ten = WasmI8x16.splat(WasmI32.fromInt(10));
    final twenty = WasmI8x16.splat(WasmI32.fromInt(20));
    Expect.equals(ten.minS(twenty).extractLaneSigned(0).toIntSigned(), 10);
    Expect.equals(ten.maxS(twenty).extractLaneSigned(0).toIntSigned(), 20);
    // -1 is 255 as unsigned.
    final neg = WasmI8x16.splat(WasmI32.fromInt(-1));
    final one = WasmI8x16.splat(WasmI32.fromInt(1));
    Expect.equals(neg.minS(one).extractLaneSigned(0).toIntSigned(), -1);
    Expect.equals(neg.minU(one).extractLaneUnsigned(0).toIntUnsigned(), 1);
    Expect.equals(neg.maxU(one).extractLaneUnsigned(0).toIntUnsigned(), 255);
  }

  // i8x16.avgr_u
  {
    // Rounding average: (10 + 20 + 1) >> 1 == 15.
    final a = WasmI8x16.splat(WasmI32.fromInt(10));
    final b = WasmI8x16.splat(WasmI32.fromInt(20));
    Expect.equals(a.avgrU(b).extractLaneUnsigned(0).toIntUnsigned(), 15);
  }

  // i8x16.sub_sat_s and sub_sat_u
  {
    // Signed underflow saturates to -128 (INT8_MIN).
    final negA = WasmI8x16.splat(WasmI32.fromInt(-100));
    final b = WasmI8x16.splat(WasmI32.fromInt(100));
    Expect.equals(negA.subSatS(b).extractLaneSigned(0).toIntSigned(), -128);
    // Unsigned underflow saturates to 0.
    final ten = WasmI8x16.splat(WasmI32.fromInt(10));
    final twenty = WasmI8x16.splat(WasmI32.fromInt(20));
    Expect.equals(
      ten.subSatU(twenty).extractLaneUnsigned(0).toIntUnsigned(),
      0,
    );
  }

  // i8x16.add_sat_s and add_sat_u
  {
    // Signed saturates to 127 (INT8_MAX).
    final a = WasmI8x16.splat(WasmI32.fromInt(100));
    Expect.equals(a.addSatS(a).extractLaneSigned(0).toIntSigned(), 127);
    // Unsigned saturates to 255 (UINT8_MAX).
    final b = WasmI8x16.splat(WasmI32.fromInt(200));
    final c = WasmI8x16.splat(WasmI32.fromInt(100));
    Expect.equals(b.addSatU(c).extractLaneUnsigned(0).toIntUnsigned(), 255);
  }

  // i8x16.shl, shr_s, shr_u
  {
    final one = WasmI8x16.splat(WasmI32.fromInt(1));
    Expect.equals(
      one.shl(WasmI32.fromInt(3)).extractLaneSigned(0).toIntSigned(),
      8,
    );
    final neg8 = WasmI8x16.splat(WasmI32.fromInt(-8));
    Expect.equals(
      neg8.shrS(WasmI32.fromInt(1)).extractLaneSigned(0).toIntSigned(),
      -4,
    );
    // -8 is 0xf8, so a logical >> 1 is 0x7c == 124.
    Expect.equals(
      neg8.shrU(WasmI32.fromInt(1)).extractLaneUnsigned(0).toIntUnsigned(),
      124,
    );
  }

  // i8x16.swizzle
  {
    // Selects lane indices[i] from a. An out-of-range index gives 0.
    final a = WasmI8x16.splat(WasmI32.fromInt(0))
        .replaceLane(3, WasmI32.fromInt(99));
    Expect.equals(
      a
          .swizzle(WasmI8x16.splat(WasmI32.fromInt(3)))
          .extractLaneUnsigned(0)
          .toIntUnsigned(),
      99,
    );
    Expect.equals(
      a
          .swizzle(WasmI8x16.splat(WasmI32.fromInt(16)))
          .extractLaneUnsigned(0)
          .toIntUnsigned(),
      0,
    );
  }

  // i8x16.popcnt
  {
    final all = WasmI8x16.splat(WasmI32.fromInt(255));
    Expect.equals(all.popcnt().extractLaneUnsigned(0).toIntUnsigned(), 8);
    final seven = WasmI8x16.splat(WasmI32.fromInt(7));
    Expect.equals(seven.popcnt().extractLaneUnsigned(0).toIntUnsigned(), 3);
  }

  // i8x16.abs
  {
    final neg5 = WasmI8x16.splat(WasmI32.fromInt(-5));
    Expect.equals(neg5.abs().extractLaneSigned(0).toIntSigned(), 5);
    // abs(INT8_MIN) wraps back to INT8_MIN.
    final min = WasmI8x16.splat(WasmI32.fromInt(-128));
    Expect.equals(min.abs().extractLaneSigned(0).toIntSigned(), -128);
  }
}

void _testI16x8() {
  // splat
  var v1 = WasmI16x8.splat(WasmI32.fromInt(10));
  var v2 = WasmI16x8.splat(WasmI32.fromInt(20));

  Expect.equals(v1.extractLaneSigned(0).toIntSigned(), 10);
  Expect.equals(v1.extractLaneUnsigned(0).toIntUnsigned(), 10);
  Expect.equals(v1.extractLaneSigned(7).toIntSigned(), 10);
  Expect.equals(v1.extractLaneUnsigned(7).toIntUnsigned(), 10);

  // replaceLane
  var v3 = v1.replaceLane(0, WasmI32.fromInt(5));
  Expect.equals(v3.extractLaneSigned(0).toIntSigned(), 5);
  Expect.equals(v3.extractLaneSigned(1).toIntSigned(), 10);

  // +
  var vAdd = v1 + v2;
  Expect.equals(vAdd.extractLaneSigned(0).toIntSigned(), 30);
  Expect.equals(vAdd.extractLaneSigned(7).toIntSigned(), 30);

  // -
  var vSub = v2 - v1;
  Expect.equals(vSub.extractLaneSigned(0).toIntSigned(), 10);
  Expect.equals(vSub.extractLaneSigned(7).toIntSigned(), 10);

  // *
  var vMul = v1 * v2;
  Expect.equals(vMul.extractLaneSigned(0).toIntSigned(), 200);
  Expect.equals(vMul.extractLaneSigned(7).toIntSigned(), 200);

  // unary -
  var vNeg = -v1;
  Expect.equals(vNeg.extractLaneSigned(0).toIntSigned(), -10);
  Expect.equals(vNeg.extractLaneSigned(7).toIntSigned(), -10);

  // dotProduct
  var vDot = v1.dotProduct(v2);
  Expect.equals(vDot.extractLane(0).toIntSigned(), 400); // 10*20 + 10*20
  Expect.equals(vDot.extractLane(3).toIntSigned(), 400);

  // eq
  var vEq = v1.eq(WasmI16x8.splat(WasmI32.fromInt(10)));
  _expectCmpTrue(vEq.extractLaneSigned(0).toIntSigned());
  vEq = v1.eq(WasmI16x8.splat(WasmI32.fromInt(11)));
  _expectCmpFalse(vEq.extractLaneSigned(0).toIntSigned());

  // i16x8.bitmask
  {
    final _0 = WasmI16x8.splat(WasmI32.fromInt(0));
    final _n1 = WasmI32.fromInt(-1);
    final _n2 = WasmI32.fromInt(-2);
    final _sign = WasmI32.fromInt(0x8000);
    final _max = WasmI32.fromInt(0x7FFF);
    Expect.equals(_0.bitmask.toIntUnsigned(), 0x0);
    // -1 has all bits set.
    Expect.equals(WasmI16x8.splat(_n1).bitmask.toIntUnsigned(), 0xFF);
    Expect.equals(_0.replaceLane(0, _n1).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _n1).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _n1).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _n1).bitmask.toIntUnsigned(), 1 << 3);
    Expect.equals(_0.replaceLane(4, _n1).bitmask.toIntUnsigned(), 1 << 4);
    Expect.equals(_0.replaceLane(5, _n1).bitmask.toIntUnsigned(), 1 << 5);
    Expect.equals(_0.replaceLane(6, _n1).bitmask.toIntUnsigned(), 1 << 6);
    Expect.equals(_0.replaceLane(7, _n1).bitmask.toIntUnsigned(), 1 << 7);
    // -2 has every bit except the lowest set, including the sign bit.
    Expect.equals(WasmI16x8.splat(_n2).bitmask.toIntUnsigned(), 0xFF);
    Expect.equals(_0.replaceLane(0, _n2).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _n2).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _n2).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _n2).bitmask.toIntUnsigned(), 1 << 3);
    Expect.equals(_0.replaceLane(4, _n2).bitmask.toIntUnsigned(), 1 << 4);
    Expect.equals(_0.replaceLane(5, _n2).bitmask.toIntUnsigned(), 1 << 5);
    Expect.equals(_0.replaceLane(6, _n2).bitmask.toIntUnsigned(), 1 << 6);
    Expect.equals(_0.replaceLane(7, _n2).bitmask.toIntUnsigned(), 1 << 7);
    // 0x7FFF has every bit except the sign bit set.
    Expect.equals(WasmI16x8.splat(_max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(0, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(1, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(2, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(3, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(4, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(5, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(6, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(7, _max).bitmask.toIntUnsigned(), 0x0);
    // 0x8000 has only the sign bit set.
    Expect.equals(WasmI16x8.splat(_sign).bitmask.toIntUnsigned(), 0xFF);
    Expect.equals(_0.replaceLane(0, _sign).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _sign).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _sign).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _sign).bitmask.toIntUnsigned(), 1 << 3);
    Expect.equals(_0.replaceLane(4, _sign).bitmask.toIntUnsigned(), 1 << 4);
    Expect.equals(_0.replaceLane(5, _sign).bitmask.toIntUnsigned(), 1 << 5);
    Expect.equals(_0.replaceLane(6, _sign).bitmask.toIntUnsigned(), 1 << 6);
    Expect.equals(_0.replaceLane(7, _sign).bitmask.toIntUnsigned(), 1 << 7);
  }

  // i16x8.q15mulr_sat_s (Q15 fixed-point rounding multiply, saturating)
  {
    // 0.5 * 0.5 == 0.25 in Q15: 16384 * 16384 -> 8192.
    final half = WasmI16x8.splat(WasmI32.fromInt(16384));
    Expect.equals(
      half.q15MulrSatS(half).extractLaneSigned(0).toIntSigned(),
      8192,
    );
    // -1.0 * -1.0 == 1.0 is unrepresentable in Q15 and saturates to INT16_MAX.
    final min = WasmI16x8.splat(WasmI32.fromInt(-32768));
    Expect.equals(
      min.q15MulrSatS(min).extractLaneSigned(0).toIntSigned(),
      32767,
    );
  }

  // i16x8.ne
  {
    final ten = WasmI16x8.splat(WasmI32.fromInt(10));
    _expectCmpFalse(ten.ne(ten).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(
      ten
          .ne(WasmI16x8.splat(WasmI32.fromInt(11)))
          .extractLaneSigned(0)
          .toIntSigned(),
    );
  }

  // i16x8.lt/gt/le/ge, _s and _u
  {
    final ten = WasmI16x8.splat(WasmI32.fromInt(10));
    final twenty = WasmI16x8.splat(WasmI32.fromInt(20));
    _expectCmpTrue(ten.ltS(twenty).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(twenty.gtS(ten).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(ten.leS(ten).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(ten.geS(ten).extractLaneSigned(0).toIntSigned());
    // -1 is 65535 as unsigned: below 1 signed, above it unsigned.
    final neg = WasmI16x8.splat(WasmI32.fromInt(-1));
    final one = WasmI16x8.splat(WasmI32.fromInt(1));
    _expectCmpTrue(neg.ltS(one).extractLaneSigned(0).toIntSigned());
    _expectCmpFalse(neg.ltU(one).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(neg.gtU(one).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(neg.geU(one).extractLaneSigned(0).toIntSigned());
    _expectCmpTrue(one.leU(neg).extractLaneSigned(0).toIntSigned());
  }

  // i16x8.min_s/min_u and max_s/max_u
  {
    final ten = WasmI16x8.splat(WasmI32.fromInt(10));
    final twenty = WasmI16x8.splat(WasmI32.fromInt(20));
    Expect.equals(ten.minS(twenty).extractLaneSigned(0).toIntSigned(), 10);
    Expect.equals(ten.maxS(twenty).extractLaneSigned(0).toIntSigned(), 20);
    // -1 is 65535 as unsigned.
    final neg = WasmI16x8.splat(WasmI32.fromInt(-1));
    final one = WasmI16x8.splat(WasmI32.fromInt(1));
    Expect.equals(neg.minS(one).extractLaneSigned(0).toIntSigned(), -1);
    Expect.equals(neg.minU(one).extractLaneUnsigned(0).toIntUnsigned(), 1);
    Expect.equals(neg.maxU(one).extractLaneUnsigned(0).toIntUnsigned(), 65535);
  }

  // i16x8.avgr_u
  {
    // Rounding average: (10 + 20 + 1) >> 1 == 15.
    final a = WasmI16x8.splat(WasmI32.fromInt(10));
    final b = WasmI16x8.splat(WasmI32.fromInt(20));
    Expect.equals(a.avgrU(b).extractLaneUnsigned(0).toIntUnsigned(), 15);
  }

  // i16x8.sub_sat_s and sub_sat_u
  {
    // Signed underflow saturates to -32768 (INT16_MIN).
    final negA = WasmI16x8.splat(WasmI32.fromInt(-30000));
    final b = WasmI16x8.splat(WasmI32.fromInt(30000));
    Expect.equals(negA.subSatS(b).extractLaneSigned(0).toIntSigned(), -32768);
    // Unsigned underflow saturates to 0.
    final ten = WasmI16x8.splat(WasmI32.fromInt(10));
    final twenty = WasmI16x8.splat(WasmI32.fromInt(20));
    Expect.equals(
      ten.subSatU(twenty).extractLaneUnsigned(0).toIntUnsigned(),
      0,
    );
  }

  // i16x8.add_sat_s and add_sat_u
  {
    // Signed saturates to 32767 (INT16_MAX).
    final a = WasmI16x8.splat(WasmI32.fromInt(30000));
    Expect.equals(a.addSatS(a).extractLaneSigned(0).toIntSigned(), 32767);
    // Unsigned saturates to 65535 (UINT16_MAX).
    final b = WasmI16x8.splat(WasmI32.fromInt(60000));
    final c = WasmI16x8.splat(WasmI32.fromInt(10000));
    Expect.equals(b.addSatU(c).extractLaneUnsigned(0).toIntUnsigned(), 65535);
  }

  // i16x8.shl, shr_s, shr_u
  {
    final one = WasmI16x8.splat(WasmI32.fromInt(1));
    Expect.equals(
      one.shl(WasmI32.fromInt(4)).extractLaneSigned(0).toIntSigned(),
      16,
    );
    final neg16 = WasmI16x8.splat(WasmI32.fromInt(-16));
    Expect.equals(
      neg16.shrS(WasmI32.fromInt(1)).extractLaneSigned(0).toIntSigned(),
      -8,
    );
    // -16 is 0xfff0, so a logical >> 1 is 0x7ff8 == 32760.
    Expect.equals(
      neg16.shrU(WasmI32.fromInt(1)).extractLaneUnsigned(0).toIntUnsigned(),
      32760,
    );
  }

  // i16x8.abs
  {
    final neg5 = WasmI16x8.splat(WasmI32.fromInt(-5));
    Expect.equals(neg5.abs().extractLaneSigned(0).toIntSigned(), 5);
    // abs(INT16_MIN) wraps back to INT16_MIN.
    final min = WasmI16x8.splat(WasmI32.fromInt(-32768));
    Expect.equals(min.abs().extractLaneSigned(0).toIntSigned(), -32768);
  }
}

void _testI32x4() {
  // splat
  var v1 = WasmI32x4.splat(WasmI32.fromInt(10));
  var v2 = WasmI32x4.splat(WasmI32.fromInt(20));

  Expect.equals(v1.extractLane(0).toIntSigned(), 10);
  Expect.equals(v1.extractLane(1).toIntSigned(), 10);
  Expect.equals(v1.extractLane(2).toIntSigned(), 10);
  Expect.equals(v1.extractLane(3).toIntSigned(), 10);

  // replaceLane
  var v3 = v1.replaceLane(0, WasmI32.fromInt(5));
  Expect.equals(v3.extractLane(0).toIntSigned(), 5);
  Expect.equals(v3.extractLane(1).toIntSigned(), 10);

  // +
  var vAdd = v1 + v2;
  Expect.equals(vAdd.extractLane(0).toIntSigned(), 30);
  Expect.equals(vAdd.extractLane(3).toIntSigned(), 30);

  // -
  var vSub = v2 - v1;
  Expect.equals(vSub.extractLane(0).toIntSigned(), 10);
  Expect.equals(vSub.extractLane(3).toIntSigned(), 10);

  // *
  var vMul = v1 * v2;
  Expect.equals(vMul.extractLane(0).toIntSigned(), 200);
  Expect.equals(vMul.extractLane(3).toIntSigned(), 200);

  // unary -
  var vNeg = -v1;
  Expect.equals(vNeg.extractLane(0).toIntSigned(), -10);
  Expect.equals(vNeg.extractLane(3).toIntSigned(), -10);

  // eq
  var vEq = v1.eq(WasmI32x4.splat(WasmI32.fromInt(10)));
  _expectCmpTrue(vEq.extractLane(0).toIntSigned());
  var s11 = WasmI32x4.splat(WasmI32.fromInt(11));
  vEq = v1.eq(s11);
  _expectCmpFalse(vEq.extractLane(0).toIntSigned());

  // ne
  var vNe = v1.ne(s11);
  _expectCmpTrue(vNe.extractLane(0).toIntSigned());
  vNe = v1.ne(WasmI32x4.splat(WasmI32.fromInt(10)));
  _expectCmpFalse(vNe.extractLane(0).toIntSigned());

  // i32x4.bitmask
  {
    final _0 = WasmI32x4.splat(WasmI32.fromInt(0));
    final _n1 = WasmI32.fromInt(-1);
    final _n2 = WasmI32.fromInt(-2);
    final _sign = WasmI32.fromInt(0x80000000);
    final _max = WasmI32.fromInt(0x7FFFFFFF);
    Expect.equals(_0.bitmask.toIntUnsigned(), 0x0);
    // -1 has all bits set.
    Expect.equals(WasmI32x4.splat(_n1).bitmask.toIntUnsigned(), 0xF);
    Expect.equals(_0.replaceLane(0, _n1).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _n1).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _n1).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _n1).bitmask.toIntUnsigned(), 1 << 3);
    // -2 has every bit except the lowest set, including the sign bit.
    Expect.equals(WasmI32x4.splat(_n2).bitmask.toIntUnsigned(), 0xF);
    Expect.equals(_0.replaceLane(0, _n2).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _n2).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _n2).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _n2).bitmask.toIntUnsigned(), 1 << 3);
    // 0x7FFFFFFF has every bit except the sign bit set.
    Expect.equals(WasmI32x4.splat(_max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(0, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(1, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(2, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(3, _max).bitmask.toIntUnsigned(), 0x0);
    // 0x80000000 has only the sign bit set.
    Expect.equals(WasmI32x4.splat(_sign).bitmask.toIntUnsigned(), 0xF);
    Expect.equals(_0.replaceLane(0, _sign).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _sign).bitmask.toIntUnsigned(), 1 << 1);
    Expect.equals(_0.replaceLane(2, _sign).bitmask.toIntUnsigned(), 1 << 2);
    Expect.equals(_0.replaceLane(3, _sign).bitmask.toIntUnsigned(), 1 << 3);
  }

  // i32x4.abs
  {
    final neg5 = WasmI32x4.splat(WasmI32.fromInt(-5));
    Expect.equals(neg5.abs().extractLane(0).toIntSigned(), 5);
    // abs(INT_MIN) wraps back to INT_MIN, its magnitude is unrepresentable.
    final min = WasmI32x4.splat(WasmI32.fromInt(-2147483648));
    Expect.equals(min.abs().extractLane(0).toIntSigned(), -2147483648);
  }

  // i32x4.min_s and i32x4.min_u
  {
    final ten = WasmI32x4.splat(WasmI32.fromInt(10));
    final twenty = WasmI32x4.splat(WasmI32.fromInt(20));
    Expect.equals(ten.minS(twenty).extractLane(0).toIntSigned(), 10);

    // Signed vs unsigned: -1 is 0xffffffff as unsigned, so it is the larger
    // operand for min_u but the smaller for min_s.
    final neg1 = WasmI32x4.splat(WasmI32.fromInt(-1));
    final one = WasmI32x4.splat(WasmI32.fromInt(1));
    Expect.equals(neg1.minS(one).extractLane(0).toIntSigned(), -1);
    Expect.equals(neg1.minU(one).extractLane(0).toIntSigned(), 1);
  }

  // i32x4.max_s and i32x4.max_u
  {
    final ten = WasmI32x4.splat(WasmI32.fromInt(10));
    final twenty = WasmI32x4.splat(WasmI32.fromInt(20));
    Expect.equals(ten.maxS(twenty).extractLane(0).toIntSigned(), 20);

    // Signed vs unsigned: -1 is 0xffffffff as unsigned, so it is the larger
    // operand for max_u but the smaller for max_s.
    final neg1 = WasmI32x4.splat(WasmI32.fromInt(-1));
    final one = WasmI32x4.splat(WasmI32.fromInt(1));
    Expect.equals(neg1.maxS(one).extractLane(0).toIntSigned(), 1);
    Expect.equals(neg1.maxU(one).extractLane(0).toIntSigned(), -1);
  }

  // In each block, -1 is below 1 as signed but above it as unsigned
  // (0xffffffff), which distinguishes the _s and _u forms.

  // i32x4.lt_s and i32x4.lt_u
  {
    final neg = WasmI32x4.splat(WasmI32.fromInt(-1));
    final one = WasmI32x4.splat(WasmI32.fromInt(1));
    final ten = WasmI32x4.splat(WasmI32.fromInt(10));
    final twenty = WasmI32x4.splat(WasmI32.fromInt(20));
    _expectCmpTrue(ten.ltS(twenty).extractLane(0).toIntSigned());
    _expectCmpFalse(twenty.ltS(ten).extractLane(0).toIntSigned());
    _expectCmpFalse(ten.ltS(ten).extractLane(0).toIntSigned());
    _expectCmpTrue(neg.ltS(one).extractLane(0).toIntSigned());
    _expectCmpFalse(neg.ltU(one).extractLane(0).toIntSigned());
  }

  // i32x4.gt_s and i32x4.gt_u
  {
    final neg = WasmI32x4.splat(WasmI32.fromInt(-1));
    final one = WasmI32x4.splat(WasmI32.fromInt(1));
    final ten = WasmI32x4.splat(WasmI32.fromInt(10));
    final twenty = WasmI32x4.splat(WasmI32.fromInt(20));
    _expectCmpTrue(twenty.gtS(ten).extractLane(0).toIntSigned());
    _expectCmpFalse(ten.gtS(twenty).extractLane(0).toIntSigned());
    _expectCmpFalse(neg.gtS(one).extractLane(0).toIntSigned());
    _expectCmpTrue(neg.gtU(one).extractLane(0).toIntSigned());
  }

  // i32x4.le_s and i32x4.le_u
  {
    final neg = WasmI32x4.splat(WasmI32.fromInt(-1));
    final one = WasmI32x4.splat(WasmI32.fromInt(1));
    final ten = WasmI32x4.splat(WasmI32.fromInt(10));
    final twenty = WasmI32x4.splat(WasmI32.fromInt(20));
    _expectCmpTrue(ten.leS(ten).extractLane(0).toIntSigned());
    _expectCmpTrue(ten.leS(twenty).extractLane(0).toIntSigned());
    _expectCmpFalse(twenty.leS(ten).extractLane(0).toIntSigned());
    _expectCmpTrue(one.leU(neg).extractLane(0).toIntSigned());
    _expectCmpFalse(neg.leU(one).extractLane(0).toIntSigned());
  }

  // i32x4.ge_s and i32x4.ge_u
  {
    final neg = WasmI32x4.splat(WasmI32.fromInt(-1));
    final one = WasmI32x4.splat(WasmI32.fromInt(1));
    final ten = WasmI32x4.splat(WasmI32.fromInt(10));
    final twenty = WasmI32x4.splat(WasmI32.fromInt(20));
    _expectCmpTrue(ten.geS(ten).extractLane(0).toIntSigned());
    _expectCmpTrue(twenty.geS(ten).extractLane(0).toIntSigned());
    _expectCmpFalse(ten.geS(twenty).extractLane(0).toIntSigned());
    _expectCmpTrue(neg.geU(one).extractLane(0).toIntSigned());
    _expectCmpFalse(one.geU(neg).extractLane(0).toIntSigned());
  }

  // i32x4.shl. The shift count is a scalar, taken modulo 32.
  {
    final one = WasmI32x4.splat(WasmI32.fromInt(1));
    Expect.equals(one.shl(WasmI32.fromInt(4)).extractLane(0).toIntSigned(), 16);
    // The shift count wraps modulo 32, so a shift by 32 is a shift by 0.
    Expect.equals(one.shl(WasmI32.fromInt(32)).extractLane(0).toIntSigned(), 1);
  }

  // i32x4.shr_s (arithmetic, sign-extending).
  {
    final neg8 = WasmI32x4.splat(WasmI32.fromInt(-8));
    Expect.equals(
      neg8.shrS(WasmI32.fromInt(1)).extractLane(0).toIntSigned(),
      -4,
    );
  }

  // i32x4.shr_u (logical).
  {
    // -8 is 0xfffffff8, so a logical >> 1 is 0x7ffffffc.
    final neg8 = WasmI32x4.splat(WasmI32.fromInt(-8));
    Expect.equals(
      neg8.shrU(WasmI32.fromInt(1)).extractLane(0).toIntSigned(),
      0x7ffffffc,
    );
  }

  // i32x4.all_true
  {
    final ones = WasmI32x4.splat(WasmI32.fromInt(1));
    Expect.isTrue(ones.allTrue);
    // A single zero lane makes it false.
    Expect.isFalse(ones.replaceLane(2, WasmI32.fromInt(0)).allTrue);
  }
}

void _testI64x2() {
  // splat
  var v1 = WasmI64x2.splat(WasmI64.fromInt(10));
  var v2 = WasmI64x2.splat(WasmI64.fromInt(20));

  Expect.equals(v1.extractLane(0).toInt(), 10);
  Expect.equals(v1.extractLane(1).toInt(), 10);

  // replaceLane
  var v3 = v1.replaceLane(0, WasmI64.fromInt(5));
  Expect.equals(v3.extractLane(0).toInt(), 5);
  Expect.equals(v3.extractLane(1).toInt(), 10);

  // +
  var vAdd = v1 + v2;
  Expect.equals(vAdd.extractLane(0).toInt(), 30);
  Expect.equals(vAdd.extractLane(1).toInt(), 30);

  // -
  var vSub = v2 - v1;
  Expect.equals(vSub.extractLane(0).toInt(), 10);
  Expect.equals(vSub.extractLane(1).toInt(), 10);

  // *
  var vMul = v1 * v2;
  Expect.equals(vMul.extractLane(0).toInt(), 200);
  Expect.equals(vMul.extractLane(1).toInt(), 200);

  // unary -
  var vNeg = -v1;
  Expect.equals(vNeg.extractLane(0).toInt(), -10);
  Expect.equals(vNeg.extractLane(1).toInt(), -10);

  // eq
  var vEq = v1.eq(WasmI64x2.splat(WasmI64.fromInt(10)));
  _expectCmpTrue(vEq.extractLane(0).toInt());
  vEq = v1.eq(WasmI64x2.splat(WasmI64.fromInt(11)));
  _expectCmpFalse(vEq.extractLane(0).toInt());

  // allTrue
  var vAllTrue = WasmI64x2.splat(WasmI64.fromInt(1)); // All non-zero
  Expect.isTrue(vAllTrue.allTrue);
  var vNotAllTrue = vAllTrue.replaceLane(0, WasmI64.fromInt(0));
  Expect.isFalse(vNotAllTrue.allTrue);
  vNotAllTrue = vAllTrue.replaceLane(1, WasmI64.fromInt(0));
  Expect.isFalse(vNotAllTrue.allTrue);
  var vZero = WasmI64x2.splat(WasmI64.fromInt(0));
  Expect.isFalse(vZero.allTrue);

  // i64x2.bitmask
  {
    final _0 = WasmI64x2.splat(WasmI64.fromInt(0));
    final _n1 = WasmI64.fromInt(-1);
    final _n2 = WasmI64.fromInt(-2);
    final _sign = WasmI64.fromInt(0x8000_0000_0000_0000);
    final _max = WasmI64.fromInt(0x7FFF_FFFF_FFFF_FFFF);
    Expect.equals(_0.bitmask.toIntUnsigned(), 0x0);
    // -1 has all bits set.
    Expect.equals(WasmI64x2.splat(_n1).bitmask.toIntUnsigned(), 0x3);
    Expect.equals(_0.replaceLane(0, _n1).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _n1).bitmask.toIntUnsigned(), 1 << 1);
    // -2 has every bit except the lowest set, including the sign bit.
    Expect.equals(WasmI64x2.splat(_n2).bitmask.toIntUnsigned(), 0x3);
    Expect.equals(_0.replaceLane(0, _n2).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _n2).bitmask.toIntUnsigned(), 1 << 1);
    // 0x7FFF_FFFF_FFFF_FFFF has every bit except the sign bit set.
    Expect.equals(WasmI64x2.splat(_max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(0, _max).bitmask.toIntUnsigned(), 0x0);
    Expect.equals(_0.replaceLane(1, _max).bitmask.toIntUnsigned(), 0x0);
    // 0x8000_0000_0000_0000 has only the sign bit set.
    Expect.equals(WasmI64x2.splat(_sign).bitmask.toIntUnsigned(), 0x3);
    Expect.equals(_0.replaceLane(0, _sign).bitmask.toIntUnsigned(), 1 << 0);
    Expect.equals(_0.replaceLane(1, _sign).bitmask.toIntUnsigned(), 1 << 1);
  }

  // i64x2.ne
  {
    final ten = WasmI64x2.splat(WasmI64.fromInt(10));
    _expectCmpFalse(ten.ne(ten).extractLane(0).toInt());
    _expectCmpTrue(
      ten.ne(WasmI64x2.splat(WasmI64.fromInt(11))).extractLane(0).toInt(),
    );
  }

  // i64x2.lt_s/gt_s/le_s/ge_s (signed only)
  {
    final ten = WasmI64x2.splat(WasmI64.fromInt(10));
    final twenty = WasmI64x2.splat(WasmI64.fromInt(20));
    _expectCmpTrue(ten.ltS(twenty).extractLane(0).toInt());
    _expectCmpFalse(twenty.ltS(ten).extractLane(0).toInt());
    _expectCmpTrue(twenty.gtS(ten).extractLane(0).toInt());
    _expectCmpTrue(ten.leS(ten).extractLane(0).toInt());
    _expectCmpTrue(ten.geS(ten).extractLane(0).toInt());
    // Signed: a large negative is below a small positive.
    final neg = WasmI64x2.splat(WasmI64.fromInt(-5));
    _expectCmpTrue(neg.ltS(ten).extractLane(0).toInt());
    _expectCmpFalse(neg.gtS(ten).extractLane(0).toInt());
  }

  // i64x2.shl, shr_s, shr_u
  {
    final one = WasmI64x2.splat(WasmI64.fromInt(1));
    Expect.equals(one.shl(WasmI32.fromInt(4)).extractLane(0).toInt(), 16);
    final neg16 = WasmI64x2.splat(WasmI64.fromInt(-16));
    Expect.equals(neg16.shrS(WasmI32.fromInt(1)).extractLane(0).toInt(), -8);
    // -16 as u64 >> 1 == 2^63 - 8 == 9223372036854775800.
    Expect.equals(
      neg16.shrU(WasmI32.fromInt(1)).extractLane(0).toInt(),
      9223372036854775800,
    );
  }

  // i64x2.abs
  {
    final neg5 = WasmI64x2.splat(WasmI64.fromInt(-5));
    Expect.equals(neg5.abs().extractLane(0).toInt(), 5);
    // abs(INT64_MIN) wraps back to INT64_MIN.
    final min = WasmI64x2.splat(WasmI64.fromInt(-9223372036854775808));
    Expect.equals(min.abs().extractLane(0).toInt(), -9223372036854775808);
  }
}

void _testF32x4() {
  // splat
  var v1 = WasmF32x4.splat(WasmF32.fromDouble(10.5));
  var v2 = WasmF32x4.splat(WasmF32.fromDouble(2.0));

  Expect.equals(v1.extractLane(0).toDouble(), 10.5);
  Expect.equals(v1.extractLane(1).toDouble(), 10.5);
  Expect.equals(v1.extractLane(2).toDouble(), 10.5);
  Expect.equals(v1.extractLane(3).toDouble(), 10.5);
  Expect.equals(v2.extractLane(0).toDouble(), 2.0);
  Expect.equals(v2.extractLane(1).toDouble(), 2.0);
  Expect.equals(v2.extractLane(2).toDouble(), 2.0);
  Expect.equals(v2.extractLane(3).toDouble(), 2.0);

  // replaceLane
  var v3 = v1.replaceLane(0, WasmF32.fromDouble(5.5));
  Expect.equals(v3.extractLane(0).toDouble(), 5.5);
  Expect.equals(v3.extractLane(1).toDouble(), 10.5);
  Expect.equals(v3.extractLane(2).toDouble(), 10.5);
  Expect.equals(v3.extractLane(3).toDouble(), 10.5);

  // +
  var vAdd = v1 + v2;
  Expect.equals(vAdd.extractLane(0).toDouble(), 12.5);
  Expect.equals(vAdd.extractLane(1).toDouble(), 12.5);
  Expect.equals(vAdd.extractLane(2).toDouble(), 12.5);
  Expect.equals(vAdd.extractLane(3).toDouble(), 12.5);

  // -
  var vSub = v1 - v2;
  Expect.equals(vSub.extractLane(0).toDouble(), 8.5);
  Expect.equals(vSub.extractLane(1).toDouble(), 8.5);
  Expect.equals(vSub.extractLane(2).toDouble(), 8.5);
  Expect.equals(vSub.extractLane(3).toDouble(), 8.5);

  // *
  var vMul = v1 * v2;
  Expect.equals(vMul.extractLane(0).toDouble(), 21.0);
  Expect.equals(vMul.extractLane(1).toDouble(), 21.0);
  Expect.equals(vMul.extractLane(2).toDouble(), 21.0);
  Expect.equals(vMul.extractLane(3).toDouble(), 21.0);

  // /
  var vDiv = v1 / v2;
  Expect.equals(vDiv.extractLane(0).toDouble(), 5.25);
  Expect.equals(vDiv.extractLane(1).toDouble(), 5.25);
  Expect.equals(vDiv.extractLane(2).toDouble(), 5.25);
  Expect.equals(vDiv.extractLane(3).toDouble(), 5.25);

  // unary -
  var vNeg = -v1;
  Expect.equals(vNeg.extractLane(0).toDouble(), -10.5);
  Expect.equals(vNeg.extractLane(1).toDouble(), -10.5);
  Expect.equals(vNeg.extractLane(2).toDouble(), -10.5);
  Expect.equals(vNeg.extractLane(3).toDouble(), -10.5);

  // abs
  var vAbs = vNeg.abs(); // abs(-10.5) -> 10.5
  Expect.equals(vAbs.extractLane(0).toDouble(), 10.5);
  Expect.equals(vAbs.extractLane(1).toDouble(), 10.5);
  Expect.equals(vAbs.extractLane(2).toDouble(), 10.5);
  Expect.equals(vAbs.extractLane(3).toDouble(), 10.5);

  // sqrt
  var vSqrt = WasmF32x4.splat(WasmF32.fromDouble(4.0)).sqrt();
  Expect.equals(vSqrt.extractLane(0).toDouble(), 2.0);
  Expect.equals(vSqrt.extractLane(1).toDouble(), 2.0);
  Expect.equals(vSqrt.extractLane(2).toDouble(), 2.0);
  Expect.equals(vSqrt.extractLane(3).toDouble(), 2.0);

  // fromDoubles with constant arguments
  var vFromConst = WasmF32x4.fromDoubles(1.5, 2.5, 0.1, 4.0);
  Expect.equals(vFromConst.extractLane(0).toDouble(), 1.5);
  Expect.equals(vFromConst.extractLane(1).toDouble(), 2.5);
  Expect.equals(vFromConst.extractLane(2).toDouble(), 0.10000000149011612);
  Expect.equals(vFromConst.extractLane(3).toDouble(), 4.0);

  // fromDoubles with non-constant arguments
  final doubles = <double>[int.parse('3') + 0.5, -0.25, 0.1, 1e40];
  var vFromVars = WasmF32x4.fromDoubles(
    doubles[0],
    doubles[1],
    doubles[2],
    doubles[3],
  );
  Expect.equals(vFromVars.extractLane(0).toDouble(), 3.5);
  Expect.equals(vFromVars.extractLane(1).toDouble(), -0.25);
  Expect.equals(vFromVars.extractLane(2).toDouble(), 0.10000000149011612);
  Expect.equals(vFromVars.extractLane(3).toDouble(), double.infinity);

  // promoteLowF64x2
  var vPromote = WasmF32x4.fromLaneValues(
    WasmF32.fromDouble(1.5),
    WasmF32.fromDouble(-0.25),
    WasmF32.fromDouble(7.0),
    WasmF32.fromDouble(8.0),
  ).promoteLowF64x2();
  Expect.equals(vPromote.extractLane(0).toDouble(), 1.5);
  Expect.equals(vPromote.extractLane(1).toDouble(), -0.25);

  // min
  var vMin = v1.min(v2); // min(10.5, 2.0) -> 2.0
  Expect.equals(vMin.extractLane(0).toDouble(), 2.0);
  Expect.equals(vMin.extractLane(1).toDouble(), 2.0);
  Expect.equals(vMin.extractLane(2).toDouble(), 2.0);
  Expect.equals(vMin.extractLane(3).toDouble(), 2.0);

  // max
  var vMax = v1.max(v2); // max(10.5, 2.0) -> 10.5
  Expect.equals(vMax.extractLane(0).toDouble(), 10.5);
  Expect.equals(vMax.extractLane(1).toDouble(), 10.5);
  Expect.equals(vMax.extractLane(2).toDouble(), 10.5);
  Expect.equals(vMax.extractLane(3).toDouble(), 10.5);

  // ceil
  var vCeil = WasmF32x4.splat(WasmF32.fromDouble(1.1)).ceil();
  Expect.equals(vCeil.extractLane(0).toDouble(), 2.0);
  Expect.equals(vCeil.extractLane(1).toDouble(), 2.0);
  Expect.equals(vCeil.extractLane(2).toDouble(), 2.0);
  Expect.equals(vCeil.extractLane(3).toDouble(), 2.0);

  vCeil = WasmF32x4.splat(WasmF32.fromDouble(-1.1)).ceil();
  Expect.equals(vCeil.extractLane(0).toDouble(), -1.0);

  // floor
  var vFloor = WasmF32x4.splat(WasmF32.fromDouble(1.9)).floor();
  Expect.equals(vFloor.extractLane(0).toDouble(), 1.0);

  vFloor = WasmF32x4.splat(WasmF32.fromDouble(-1.9)).floor();
  Expect.equals(vFloor.extractLane(0).toDouble(), -2.0);

  // trunc
  var vTrunc = WasmF32x4.splat(WasmF32.fromDouble(1.9)).trunc();
  Expect.equals(vTrunc.extractLane(0).toDouble(), 1.0);

  vTrunc = WasmF32x4.splat(WasmF32.fromDouble(-1.9)).trunc();
  Expect.equals(vTrunc.extractLane(0).toDouble(), -1.0);

  // nearest
  var vNearest = WasmF32x4.splat(WasmF32.fromDouble(1.6)).nearest();
  Expect.equals(vNearest.extractLane(0).toDouble(), 2.0);

  vNearest = WasmF32x4.splat(WasmF32.fromDouble(1.4)).nearest();
  Expect.equals(vNearest.extractLane(0).toDouble(), 1.0);

  // Comparisons
  // eq
  var vEq = v1.eq(WasmF32x4.splat(WasmF32.fromDouble(10.5)));
  _expectCmpTrue(vEq.extractLane(0).toIntSigned());
  _expectCmpTrue(vEq.extractLane(1).toIntSigned());
  _expectCmpTrue(vEq.extractLane(2).toIntSigned());
  _expectCmpTrue(vEq.extractLane(3).toIntSigned());

  vEq = v1.eq(WasmF32x4.splat(WasmF32.fromDouble(11.5)));
  _expectCmpFalse(vEq.extractLane(0).toIntSigned());
  _expectCmpFalse(vEq.extractLane(1).toIntSigned());
  _expectCmpFalse(vEq.extractLane(2).toIntSigned());
  _expectCmpFalse(vEq.extractLane(3).toIntSigned());

  // lt
  var vLt = v2.lt(v1); // 2.0 < 10.5 -> true
  _expectCmpTrue(vLt.extractLane(0).toIntSigned());
  _expectCmpTrue(vLt.extractLane(1).toIntSigned());
  _expectCmpTrue(vLt.extractLane(2).toIntSigned());
  _expectCmpTrue(vLt.extractLane(3).toIntSigned());
  vLt = v1.lt(v2); // 10.5 < 2.0 -> false
  _expectCmpFalse(vLt.extractLane(0).toIntSigned());
  _expectCmpFalse(vLt.extractLane(1).toIntSigned());
  _expectCmpFalse(vLt.extractLane(2).toIntSigned());
  _expectCmpFalse(vLt.extractLane(3).toIntSigned());

  // le
  var vLe = v2.le(v1); // 2.0 <= 10.5 -> true
  _expectCmpTrue(vLe.extractLane(0).toIntSigned());
  _expectCmpTrue(vLe.extractLane(1).toIntSigned());
  _expectCmpTrue(vLe.extractLane(2).toIntSigned());
  _expectCmpTrue(vLe.extractLane(3).toIntSigned());
  vLe = v1.le(v1); // 10.5 <= 10.5 -> true
  _expectCmpTrue(vLe.extractLane(0).toIntSigned());
  _expectCmpTrue(vLe.extractLane(1).toIntSigned());
  _expectCmpTrue(vLe.extractLane(2).toIntSigned());
  _expectCmpTrue(vLe.extractLane(3).toIntSigned());

  // gt
  var vGt = v1.gt(v2); // 10.5 > 2.0 -> true
  _expectCmpTrue(vGt.extractLane(0).toIntSigned());
  _expectCmpTrue(vGt.extractLane(1).toIntSigned());
  _expectCmpTrue(vGt.extractLane(2).toIntSigned());
  _expectCmpTrue(vGt.extractLane(3).toIntSigned());

  // ge
  var vGe = v1.ge(v2); // 10.5 >= 2.0 -> true
  _expectCmpTrue(vGe.extractLane(0).toIntSigned());
  _expectCmpTrue(vGe.extractLane(1).toIntSigned());
  _expectCmpTrue(vGe.extractLane(2).toIntSigned());
  _expectCmpTrue(vGe.extractLane(3).toIntSigned());
  vGe = v1.ge(v1); // 10.5 >= 10.5 -> true
  _expectCmpTrue(vGe.extractLane(0).toIntSigned());
  _expectCmpTrue(vGe.extractLane(1).toIntSigned());
  _expectCmpTrue(vGe.extractLane(2).toIntSigned());
  _expectCmpTrue(vGe.extractLane(3).toIntSigned());

  // f32x4.ne
  {
    final a = WasmF32x4.splat(WasmF32.fromDouble(1.5));
    _expectCmpFalse(a.ne(a).extractLane(0).toIntSigned());
    _expectCmpTrue(
      a
          .ne(WasmF32x4.splat(WasmF32.fromDouble(2.5)))
          .extractLane(0)
          .toIntSigned(),
    );
    // NaN compares not-equal to itself.
    final nan = WasmF32x4.splat(WasmF32.fromDouble(double.nan));
    _expectCmpTrue(nan.ne(nan).extractLane(0).toIntSigned());
  }
}

void _testF64x2() {
  // splat
  var v1 = WasmF64x2.splat(WasmF64.fromDouble(10.5));
  var v2 = WasmF64x2.splat(WasmF64.fromDouble(2.0));

  // constructor
  var vFromDoubles = WasmF64x2.fromLaneValues(
    10.5.toWasmF64(),
    2.0.toWasmF64(),
  );
  Expect.equals(vFromDoubles.extractLane(0).toDouble(), 10.5);
  Expect.equals(vFromDoubles.extractLane(1).toDouble(), 2.0);

  Expect.equals(v1.extractLane(0).toDouble(), 10.5);
  Expect.equals(v2.extractLane(0).toDouble(), 2.0);
  Expect.equals(v1.extractLane(1).toDouble(), 10.5);
  Expect.equals(v2.extractLane(1).toDouble(), 2.0);

  // replaceLane
  var v3 = v1.replaceLane(0, WasmF64.fromDouble(5.5));
  Expect.equals(v3.extractLane(0).toDouble(), 5.5);
  Expect.equals(v3.extractLane(1).toDouble(), 10.5);

  // +
  var vAdd = v1 + v2;
  Expect.equals(vAdd.extractLane(0).toDouble(), 12.5);
  Expect.equals(vAdd.extractLane(1).toDouble(), 12.5);

  // -
  var vSub = v1 - v2;
  Expect.equals(vSub.extractLane(0).toDouble(), 8.5);
  Expect.equals(vSub.extractLane(1).toDouble(), 8.5);

  // *
  var vMul = v1 * v2;
  Expect.equals(vMul.extractLane(0).toDouble(), 21.0);
  Expect.equals(vMul.extractLane(1).toDouble(), 21.0);

  // /
  var vDiv = v1 / v2;
  Expect.equals(vDiv.extractLane(0).toDouble(), 5.25);
  Expect.equals(vDiv.extractLane(1).toDouble(), 5.25);

  // unary -
  var vNeg = -v1;
  Expect.equals(vNeg.extractLane(0).toDouble(), -10.5);
  Expect.equals(vNeg.extractLane(1).toDouble(), -10.5);

  // abs
  var vAbs = vNeg.abs();
  Expect.equals(vAbs.extractLane(0).toDouble(), 10.5);
  Expect.equals(vAbs.extractLane(1).toDouble(), 10.5);

  // sqrt
  var vSqrt = WasmF64x2.splat(WasmF64.fromDouble(4.0)).sqrt();
  Expect.equals(vSqrt.extractLane(0).toDouble(), 2.0);
  Expect.equals(vSqrt.extractLane(1).toDouble(), 2.0);

  // demoteZeroF32x4
  var vDemote = WasmF64x2.fromDoubles(1.5, 0.1).demoteZeroF32x4();
  Expect.equals(vDemote.extractLane(0).toDouble(), 1.5);
  Expect.equals(
    vDemote.extractLane(1).toDouble(),
    WasmF32.fromDouble(0.1).toDouble(),
  );
  Expect.equals(vDemote.extractLane(2).toDouble(), 0.0);
  Expect.equals(vDemote.extractLane(3).toDouble(), 0.0);

  // min
  var vMin = v1.min(v2); // 2.0
  Expect.equals(vMin.extractLane(0).toDouble(), 2.0);
  Expect.equals(vMin.extractLane(1).toDouble(), 2.0);

  // max
  var vMax = v1.max(v2); // 10.5
  Expect.equals(vMax.extractLane(0).toDouble(), 10.5);
  Expect.equals(vMax.extractLane(1).toDouble(), 10.5);

  // ceil
  var vCeil = WasmF64x2.splat(WasmF64.fromDouble(1.1)).ceil();
  Expect.equals(vCeil.extractLane(0).toDouble(), 2.0);
  Expect.equals(vCeil.extractLane(1).toDouble(), 2.0);

  // floor
  var vFloor = WasmF64x2.splat(WasmF64.fromDouble(1.9)).floor();
  Expect.equals(vFloor.extractLane(0).toDouble(), 1.0);
  Expect.equals(vFloor.extractLane(1).toDouble(), 1.0);

  // trunc
  var vTrunc = WasmF64x2.splat(WasmF64.fromDouble(1.9)).trunc();
  Expect.equals(vTrunc.extractLane(0).toDouble(), 1.0);
  Expect.equals(vTrunc.extractLane(1).toDouble(), 1.0);

  // nearest
  var vNearest = WasmF64x2.splat(WasmF64.fromDouble(1.6)).nearest();
  Expect.equals(vNearest.extractLane(0).toDouble(), 2.0);
  Expect.equals(vNearest.extractLane(1).toDouble(), 2.0);

  // Comparisons
  // eq
  var vEq = v1.eq(WasmF64x2.splat(WasmF64.fromDouble(10.5)));
  _expectCmpTrue(vEq.extractLane(0).toInt());
  _expectCmpTrue(vEq.extractLane(1).toInt());
  vEq = v1.eq(WasmF64x2.splat(WasmF64.fromDouble(11.5)));
  _expectCmpFalse(vEq.extractLane(0).toInt());
  _expectCmpFalse(vEq.extractLane(1).toInt());

  // lt
  var vLt = v2.lt(v1); // 2.0 < 10.5
  _expectCmpTrue(vLt.extractLane(0).toInt());
  _expectCmpTrue(vLt.extractLane(1).toInt());

  // le
  var vLe = v2.le(v1);
  _expectCmpTrue(vLe.extractLane(0).toInt());
  _expectCmpTrue(vLe.extractLane(1).toInt());

  // gt
  var vGt = v1.gt(v2);
  _expectCmpTrue(vGt.extractLane(0).toInt());
  _expectCmpTrue(vGt.extractLane(1).toInt());

  // ge
  var vGe = v1.ge(v2);
  _expectCmpTrue(vGe.extractLane(0).toInt());
  _expectCmpTrue(vGe.extractLane(1).toInt());
  vGe = v1.ge(v1); // 10.5 >= 10.5 -> true
  _expectCmpTrue(vGe.extractLane(0).toInt());
  _expectCmpTrue(vGe.extractLane(1).toInt());

  // pmin
  var vPmin = v1.pmin(v2); // pmin(10.5, 2.0) -> 2.0
  Expect.equals(vPmin.extractLane(0).toDouble(), 2.0);
  Expect.equals(vPmin.extractLane(1).toDouble(), 2.0);
  // NaN handling
  var vNaN = WasmF64x2.splat(WasmF64.fromDouble(double.nan));
  vPmin = v1.pmin(vNaN);
  Expect.equals(
    vPmin.extractLane(0).toDouble(),
    10.5,
  ); // pmin(10.5, NaN) -> 10.5
  vPmin = vNaN.pmin(v1);
  Expect.isTrue(
    vPmin.extractLane(0).toDouble().isNaN,
  ); // pmin(NaN, 10.5) -> NaN

  // pmax
  var vPmax = v1.pmax(v2); // pmax(10.5, 2.0) -> 10.5
  Expect.equals(vPmax.extractLane(0).toDouble(), 10.5);
  Expect.equals(vPmax.extractLane(1).toDouble(), 10.5);

  // NaN handling
  vPmax = v1.pmax(vNaN);
  Expect.equals(
    vPmax.extractLane(0).toDouble(),
    10.5,
  ); // pmax(10.5, NaN) -> 10.5
  vPmax = vNaN.pmax(v1);
  Expect.isTrue(
    vPmax.extractLane(0).toDouble().isNaN,
  ); // pmax(NaN, 10.5) -> NaN

  // shuffle
  var vMixed = WasmF64x2.fromLaneValues(1.0.toWasmF64(), 2.0.toWasmF64());
  var vSwapped = vMixed.shuffle(vMixed, const [1, 0]);
  Expect.equals(vSwapped.extractLane(0).toDouble(), 2.0);
  Expect.equals(vSwapped.extractLane(1).toDouble(), 1.0);
  var vDup = vMixed.shuffle(vMixed, const [0, 0]);
  Expect.equals(vDup.extractLane(0).toDouble(), 1.0);
  Expect.equals(vDup.extractLane(1).toDouble(), 1.0);

  // f64x2.ne
  {
    final a = WasmF64x2.splat(WasmF64.fromDouble(1.5));
    _expectCmpFalse(a.ne(a).extractLane(0).toInt());
    _expectCmpTrue(
      a.ne(WasmF64x2.splat(WasmF64.fromDouble(2.5))).extractLane(0).toInt(),
    );
    // NaN compares not-equal to itself.
    final nan = WasmF64x2.splat(WasmF64.fromDouble(double.nan));
    _expectCmpTrue(nan.ne(nan).extractLane(0).toInt());
  }
}

void _testV128() {
  // Use WasmI32x4 as a concrete WasmV128
  var v1 = WasmI32x4.splat(WasmI32.fromInt(0xAAAAAAAA));
  var v2 = WasmI32x4.splat(WasmI32.fromInt(0x55555555));
  // & with heterogeneous lanes
  var v3 = WasmI32x4.splat(WasmI32.fromInt(0x12345678))
      .replaceLane(1, WasmI32.fromInt(0x9ABCDEF0))
      .replaceLane(2, WasmI32.fromInt(0x0FEDCBA9))
      .replaceLane(3, WasmI32.fromInt(0x87654321));
  var v4 = WasmI32x4.splat(WasmI32.fromInt(0x87654321))
      .replaceLane(1, WasmI32.fromInt(0x0FEDCBA9))
      .replaceLane(2, WasmI32.fromInt(0x9ABCDEF0))
      .replaceLane(3, WasmI32.fromInt(0x12345678));

  // ~
  var vNot = WasmI32x4(~v1);
  Expect.equals(vNot.extractLane(0).toIntUnsigned(), 0x55555555);

  // &
  var vAnd = WasmI32x4(v1 & v2);
  _expectCmpFalse(vAnd.extractLane(0).toIntSigned());

  var vAnd2 = WasmI32x4(v3 & v4);
  Expect.equals(vAnd2.extractLane(0).toIntUnsigned(), 0x12345678 & 0x87654321);
  Expect.equals(vAnd2.extractLane(1).toIntUnsigned(), 0x9ABCDEF0 & 0x0FEDCBA9);
  Expect.equals(vAnd2.extractLane(2).toIntUnsigned(), 0x0FEDCBA9 & 0x9ABCDEF0);
  Expect.equals(vAnd2.extractLane(3).toIntUnsigned(), 0x87654321 & 0x12345678);

  // |
  var vOr = WasmI32x4(v1 | v2);
  _expectCmpTrue(vOr.extractLane(0).toIntSigned());

  // | with heterogeneous lanes
  var vOr2 = WasmI32x4(v3 | v4);
  Expect.equals(vOr2.extractLane(0).toIntUnsigned(), 0x12345678 | 0x87654321);
  Expect.equals(vOr2.extractLane(1).toIntUnsigned(), 0x9ABCDEF0 | 0x0FEDCBA9);
  Expect.equals(vOr2.extractLane(2).toIntUnsigned(), 0x0FEDCBA9 | 0x9ABCDEF0);
  Expect.equals(vOr2.extractLane(3).toIntUnsigned(), 0x87654321 | 0x12345678);

  // xor
  var vXor = WasmI32x4(v1 ^ v1);
  _expectCmpFalse(vXor.extractLane(0).toIntSigned());

  // ^ with heterogeneous lanes
  var vXor2 = WasmI32x4(v3 ^ v4);
  Expect.equals(vXor2.extractLane(0).toIntUnsigned(), 0x12345678 ^ 0x87654321);
  Expect.equals(vXor2.extractLane(1).toIntUnsigned(), 0x9ABCDEF0 ^ 0x0FEDCBA9);
  Expect.equals(vXor2.extractLane(2).toIntUnsigned(), 0x0FEDCBA9 ^ 0x9ABCDEF0);
  Expect.equals(vXor2.extractLane(3).toIntUnsigned(), 0x87654321 ^ 0x12345678);

  // andNot
  var vAndNot = WasmI32x4(v1.andNot(v1));
  _expectCmpFalse(vAndNot.extractLane(0).toIntSigned());

  // andNot with heterogeneous lanes
  var vAndNot2 = WasmI32x4(v3.andNot(v4));
  Expect.equals(
    vAndNot2.extractLane(0).toIntUnsigned(),
    0x12345678 & ~0x87654321,
  );
  Expect.equals(
    vAndNot2.extractLane(1).toIntUnsigned(),
    0x9ABCDEF0 & ~0x0FEDCBA9,
  );
  Expect.equals(
    vAndNot2.extractLane(2).toIntUnsigned(),
    0x0FEDCBA9 & ~0x9ABCDEF0,
  );
  Expect.equals(
    vAndNot2.extractLane(3).toIntUnsigned(),
    0x87654321 & ~0x12345678,
  );

  // bitSelect
  var mask = WasmI32x4.splat(WasmI32.fromInt(0xFFFFFFFF));
  var vSel = WasmI32x4(mask.bitSelect(v1, v2));
  Expect.equals(vSel.extractLane(0).toIntUnsigned(), 0xAAAAAAAA);

  mask = WasmI32x4.splat(WasmI32.fromInt(0));
  vSel = WasmI32x4(mask.bitSelect(v1, v2));
  Expect.equals(vSel.extractLane(0).toIntUnsigned(), 0x55555555);

  // bitSelect with heterogeneous mask and lanes
  var mask2 = WasmI32x4.splat(WasmI32.fromInt(0xF0F0F0F0))
      .replaceLane(1, WasmI32.fromInt(0x0F0F0F0F))
      .replaceLane(2, WasmI32.fromInt(0x0AAAAAAA))
      .replaceLane(3, WasmI32.fromInt(0x05555555));
  var vSel2 = WasmI32x4(mask2.bitSelect(v3, v4));

  int bitSelect(int m, int a, int b) => (a & m) | (b & ~m);

  Expect.equals(
    vSel2.extractLane(0).toIntUnsigned(),
    bitSelect(0xF0F0F0F0, 0x12345678, 0x87654321),
  );
  Expect.equals(
    vSel2.extractLane(1).toIntUnsigned(),
    bitSelect(0x0F0F0F0F, 0x9ABCDEF0, 0x0FEDCBA9),
  );
  Expect.equals(
    vSel2.extractLane(2).toIntUnsigned(),
    bitSelect(0x0AAAAAAA, 0x0FEDCBA9, 0x9ABCDEF0),
  );
  Expect.equals(
    vSel2.extractLane(3).toIntUnsigned(),
    bitSelect(0x05555555, 0x87654321, 0x12345678),
  );

  // anyTrue
  var vZero = WasmI32x4.splat(WasmI32.fromInt(0));
  Expect.isFalse(vZero.anyTrue);
  var vNonZero = WasmI32x4.splat(WasmI32.fromInt(1));
  Expect.isTrue(vNonZero.anyTrue);
  var vOneBit = WasmI32x4.splat(WasmI32.fromInt(0))
      .replaceLane(0, WasmI32.fromInt(1));
  Expect.isTrue(vOneBit.anyTrue);
}

void _expectCmpTrue(int v) => Expect.equals(v, -1);
void _expectCmpFalse(int v) => Expect.equals(v, 0);
