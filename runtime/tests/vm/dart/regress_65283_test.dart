// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65283.
//
// Verifies that generic closures whose type parameter bounds use class type
// parameters can be called dynamically, whether or not anything else in the
// closure uses the class type parameters, and whether or not the closure
// allocates a context.

import 'package:expect/expect.dart';

@pragma('vm:never-inline')
Object? hide(Object? x) => x;

class G<T> {
  dynamic localFunction() {
    X local<X extends List<T>>(X x) => x;
    return hide(local);
  }

  dynamic functionExpression() => hide(<X extends List<T>>(X x) => x);

  dynamic withContext() {
    X local<X extends List<T>>(X x) => (() => x)();
    return hide(local);
  }

  dynamic usesClassTypeParameter() {
    X local<X extends List<T>>(X x) {
      Expect.equals(int, T);
      return (() => x)();
    }

    return hide(local);
  }
}

void testClosure(dynamic fn) {
  final list = <int>[];
  Expect.identical(list, fn(list));
  Expect.identical(list, fn<List<int>>(list));
  Expect.throwsTypeError(() => fn<List<Object>>(<Object>[]));
}

main() {
  testClosure(G<int>().localFunction());
  testClosure(G<int>().functionExpression());
  testClosure(G<int>().withContext());
  testClosure(G<int>().usesClassTypeParameter());
}
