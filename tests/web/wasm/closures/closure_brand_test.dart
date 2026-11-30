// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// dart2wasmOptions=--extra-compiler-option=--enable-experimental-wasm-interop --extra-compiler-option=--no-unique-types

// We compile `<obj> is Function` to `ref.test (ref $_Closure)`
//
// In order for this to be correct, we have to ensure that the wasm struct
// for `_Closure` class is branded (i.e. a 1<->1 mapping between the wasm struct
// and the closure class) -- even with `--no-unique-types`

// ignore: import_internal_library
import 'dart:_wasm';

import 'package:expect/expect.dart';

void main() {
  final dummy = WasmStructRef.fromObject(Object());
  final fake = FakeClosure(dummy);
  final fakeSub = FakeClosureSub(dummy, int.parse('42'));
  Expect.isNotNull(readField(fake));
  Expect.equals(42, readExtra(fakeSub));

  final items = <Object>[fake, fakeSub, () => 1];
  Expect.isFalse(isFunction(items[0]));
  Expect.isFalse(isFunction(items[1]));
  Expect.isTrue(isFunction(items[2]));
}

@pragma('wasm:never-inline')
bool isFunction(Object o) => o is Function;

@pragma('wasm:never-inline')
WasmStructRef readField(FakeClosure f) => f.field;

@pragma('wasm:never-inline')
int readExtra(FakeClosureSub f) => f.extra;

class FakeClosure {
  final WasmStructRef field;
  FakeClosure(this.field);
}

class FakeClosureSub extends FakeClosure {
  final int extra;
  FakeClosureSub(super.field, this.extra);
}
