// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:js_interop';

import '' deferred as D1;
import '' deferred as D2;

@JS('Math.abs')
external JSNumber jsAbs(JSNumber x);

void main() async {
  final a = (-1).toJS;
  final b = (-2).toJS;
  await D1.loadLibrary();
  print(D1.useD1(a));
  await D2.loadLibrary();
  print(D2.useD2(b));
}

JSNumber useD1(JSNumber x) => jsAbs(x);

JSNumber useD2(JSNumber x) => jsAbs(x);
