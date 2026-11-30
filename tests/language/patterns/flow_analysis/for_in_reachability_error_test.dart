// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that the code after a pattern for-in loop is reachable even if
// matching the pattern can't complete normally, since if the iterable is
// empty, the pattern is never matched (see
// https://github.com/dart-lang/sdk/issues/64689).

class C {
  Never get neverGetter => throw UnimplementedError();
}

int nullAssert(List<Null> xs) {
  //^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.BODY_MIGHT_COMPLETE_NORMALLY
  // [cfe] A non-null value must be returned since the return type 'int' doesn't allow null.
  for (var (_!) in xs) {}
}

int nullAssertElement(List<Null> xs) {
  //^^^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.BODY_MIGHT_COMPLETE_NORMALLY
  // [cfe] A non-null value must be returned since the return type 'int' doesn't allow null.
  [for (var (_!) in xs) 0];
}

int cast(List<Null> xs) {
  //^^^^
  // [analyzer] COMPILE_TIME_ERROR.BODY_MIGHT_COMPLETE_NORMALLY
  // [cfe] A non-null value must be returned since the return type 'int' doesn't allow null.
  for (var (_ as int) in xs) {}
}

int neverField(List<C> cs) {
  //^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.BODY_MIGHT_COMPLETE_NORMALLY
  // [cfe] A non-null value must be returned since the return type 'int' doesn't allow null.
  for (var C(neverGetter: _) in cs) {}
}

main() {}
