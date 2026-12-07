// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/64738
//
// Implicit `.call` tear-off must perform the same contravariant return check
// as an explicit `.call` tear-off.

import 'package:expect/expect.dart';

class GenericCallable<T> {
  void call<U extends T>(U u) {}
}

class ReturnCallable<T> {
  void Function(T) call() => (T x) {};
}

// Prevents compilers from statically devirtualizing the upcast receiver.
@pragma('vm:never-inline')
@pragma('dart2js:never-inline')
@pragma('wasm:never-inline')
T cast<T>(Object? value) => value as T;

// Keeps local tear-off variables used so they are not flagged as unused.
void use(Object? x) {}

void main() {
  final exactGeneric = GenericCallable<int>();
  final void Function<U extends int>(U) okGeneric = exactGeneric;
  okGeneric<int>(1);

  final exactReturn = ReturnCallable<int>();
  final void Function(int) Function() okReturn = exactReturn;
  okReturn()(1);

  final g = cast<GenericCallable<Object>>(exactGeneric);
  Expect.throwsTypeError(() {
    final void Function<U extends Object>(U) f = g.call;
    use(f);
  });
  Expect.throwsTypeError(() {
    final void Function<U extends Object>(U) f = g;
    use(f);
  });

  final r = cast<ReturnCallable<Object>>(exactReturn);
  Expect.throwsTypeError(() {
    final void Function(Object) Function() f = r.call;
    use(f);
  });
  Expect.throwsTypeError(() {
    final void Function(Object) Function() f = r;
    use(f);
  });
}
