// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// ddcOptions=--deprecated-js-interop

// Verifies that type table entries stay distinct when a generic `package:js`
// type is emitted both with exact type arguments (instantiation) and with `any`
// (type checks).

@JS()
library js_interop_generic_type_test;

import 'package:expect/expect.dart';
import 'package:js/js.dart';

@JS()
external dynamic eval(String code);

@JS()
class JsBox<T> {
  external JsBox();
}

@JS('JSBoxWithFactory')
class JsBoxWithFactory<T> {
  external JsBoxWithFactory._();
  factory JsBoxWithFactory(T value) {
    Expect.type<T>(value);
    Expect.notType<T>('');
    return JsBoxWithFactory._();
  }
}

class DartBox<T> {
  DartBox();
}

bool _checkFactoryType(Object x) => x is JsBoxWithFactory<int>;

void main() {
  eval('function JSBoxWithFactory() {}');

  // Instantiation before type check: `DartBox<JsBox<int>>` is emitted first
  // with `int`, then with `any`. The `any` recipe must not reuse the `int`
  // entry and break checks for `DartBox<JsBox<String>>`.
  Object a = DartBox<JsBox<int>>();
  Expect.isTrue(a is DartBox<JsBox<int>>);

  Object b = DartBox<JsBox<String>>();
  Expect.isTrue(b is DartBox<JsBox<String>>);
  Expect.isTrue(a is DartBox<JsBox<String>>);
  Expect.isTrue(b is DartBox<JsBox<int>>);

  // Type check before instantiation: `_checkFactoryType` emits
  // `JsBoxWithFactory<any>` before the factory call emits
  // `JsBoxWithFactory<int>`. The factory must still receive the `int` RTI.
  Expect.isFalse(_checkFactoryType(Object()));
  JsBoxWithFactory<int>(1);
}
