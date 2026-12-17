// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// dart2wasmOptions=--enable-deferred-loading

import 'dart:js_interop';

import 'package:async_helper/async_helper.dart';
import 'package:expect/expect.dart';

import '' deferred as d1;
import '' deferred as d2;

@JS('Math.abs')
external double jsAbs(double x);

@JS('Math.floor')
external double jsFloor(double x);

@pragma('wasm:never-inline')
double useAbsD1(double x) => jsAbs(x) + jsAbs(x - 1);

@pragma('wasm:never-inline')
double useAbsD2(double x) => jsAbs(x);

@pragma('wasm:never-inline')
double useFloorD1(double x) => jsFloor(x);

@pragma('wasm:never-inline')
JSFunction makeCallbackD1() => ((int x) => x + 1).toJS;

@pragma('wasm:never-inline')
JSFunction makeCallbackD2() => ((int x) => x * 2).toJS;

void main() async {
  asyncStart();
  Expect.equals(3.0, jsFloor(3.7));
  await d1.loadLibrary();
  await d2.loadLibrary();
  Expect.equals(7.0, d1.useAbsD1(-3.0));
  Expect.equals(5.0, d2.useAbsD2(-5.0));
  Expect.equals(4.0, d1.useFloorD1(4.9));
  Expect.equals(
    6,
    (d1.makeCallbackD1().callAsFunction(null, 5.toJS) as JSNumber).toDartInt,
  );
  Expect.equals(
    10,
    (d2.makeCallbackD2().callAsFunction(null, 5.toJS) as JSNumber).toDartInt,
  );
  asyncEnd();
}
