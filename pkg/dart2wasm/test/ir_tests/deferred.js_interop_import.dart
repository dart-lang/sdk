// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// functionFilter=useD
// globalFilter=NoMatch
// tableFilter=cross-module-funcs
// typeFilter=NoMatch
// compilerOption=--enable-deferred-loading
// compilerOption=--no-minify

import 'dart:js_interop';

import '' deferred as D1;
import '' deferred as D2;

@JS('Math.abs')
external JSNumber jsAbs(JSNumber x);

void main() async {
  final a = (-1).toJS;
  final b = (-2).toJS;
  await D1.loadLibrary();
  await D2.loadLibrary();
  print(D1.useD1(a));
  print(D2.useD2(b));
}

@pragma('wasm:never-inline')
JSNumber useD1(JSNumber x) {
  return jsAbs(jsAbs(x));
}

@pragma('wasm:never-inline')
JSNumber useD2(JSNumber x) {
  return jsAbs(x);
}
