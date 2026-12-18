// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that annotations inside types are accepted:
//
// - In the types of `as` expressions and `on` clauses. (With assertions
//   enabled, the analyzer used to crash on them, because it recorded flow
//   analysis state at source offsets that were out of order.)
//
// - In the type arguments of a redirecting factory constructor's target. (The
//   analyzer used to not resolve them, so it reported a bogus error for the
//   annotation's constant constructor invocation.)

import 'package:expect/expect.dart';

class A {
  const A(int _);
}

String asExpression(Object? x) {
  var y = x as (@A(0) int,);
  return 'asExpression ${y.$1}';
}

String onClause(Object? x) {
  try {
    throw x!;
  } on (@A(0) int,) catch (e) {
    return 'onClause ${e.$1}';
  } catch (_) {
    return 'no match';
  }
}

class C {
  factory C() = D<(@A(-1) int,)>;
}

class D<T> implements C {}

main() {
  Expect.equals('asExpression 1', asExpression((1,)));
  Expect.throws<TypeError>(() => asExpression(1));
  Expect.equals('onClause 1', onClause((1,)));
  Expect.equals('no match', onClause(1));
  Expect.type<D<(int,)>>(C());
}
