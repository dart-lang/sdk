// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that annotations inside the type annotations of patterns are accepted.
// (The analyzer used to report a spurious
// `CONST_WITH_UNDEFINED_CONSTRUCTOR_DEFAULT` error for them, because it didn't
// resolve them.)

import 'package:expect/expect.dart';

class A {
  const A(int _);
}

String declaredVariable(Object? x) {
  if (x case (@A(0) int,) y) return 'declaredVariable ${y.$1}';
  return 'no match';
}

String wildcard(Object? x) {
  if (x case (@A(0) int,) _) return 'wildcard';
  return 'no match';
}

String object(Object? x) {
  if (x case List<(@A(0) int,)>()) return 'object';
  return 'no match';
}

String cast(Object? x) => switch (x) {
  var y as (@A(0) int,) => 'cast ${y.$1}',
};

String switchExpression(Object? x) => switch (x) {
  (@A(0) int,) y => 'switchExpression ${y.$1}',
  _ => 'no match',
};

String patternVariableDeclaration((int,) r) {
  var ((@A(0) int,) y,) = (r,);
  return 'patternVariableDeclaration ${y.$1}';
}

main() {
  Expect.equals('declaredVariable 1', declaredVariable((1,)));
  Expect.equals('no match', declaredVariable(1));
  Expect.equals('wildcard', wildcard((1,)));
  Expect.equals('object', object(<(int,)>[]));
  Expect.equals('no match', object(<int>[]));
  Expect.equals('cast 1', cast((1,)));
  Expect.equals('switchExpression 1', switchExpression((1,)));
  Expect.equals(
    'patternVariableDeclaration 1',
    patternVariableDeclaration((1,)),
  );
}
