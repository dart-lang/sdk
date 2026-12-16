// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests erroneous field usage for the `out` variance modifier.

// SharedOptions=--enable-experiment=variance

import "variance_helper.dart";

class A<out T> {
  void set a(T value) => value;
  //         ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  //           ^
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
  final void Function(T) b = (T val) {};
  //                     ^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
  late T c;
//       ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'out' type variable 'T' in an 'in' position.

  T? d = null;
  // ^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.

  // A `late final` variable without an initializer implicitly induces a setter,
  // and its parameter type puts `T` in an `in` position.
  late final T e;
  //           ^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
}

mixin BMixin<out T> {
  void set a(T value) => value;
  //         ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  //           ^
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
  final void Function(T) b = (T val) {};
  //                     ^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
  late T c;
//       ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'out' type variable 'T' in an 'in' position.

  T? d = null;
  // ^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
}

abstract class C<out T> {
  void set a(T value) => value;
  //         ^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  //           ^
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
}

class D<out T> extends C<T> {
  late var a;
  //       ^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
}

// The first `late final` field has an initializer and no setter, while the
// second has no initializer and induces a setter that puts `T` in an `in`
// position.
class E<out T> {
  late final T? a = null, b;
  //                      ^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
}

// `x` inherits `covariant` from `InheritedCovariantBase.x=`, while `y` does
// not and puts `T` in an `in` position.
class F<out T> implements InheritedCovariantBase {
  T x, y;
  //   ^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
  // [cfe] Can't use 'out' type variable 'T' in an 'in' position.
  F(this.x, this.y);
}
