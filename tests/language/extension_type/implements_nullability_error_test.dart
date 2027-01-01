// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that an extension type isn't considered non-nullable just because it
// implements another extension type. It's only non-nullable if it implements
// `Object`, directly or indirectly.

extension type E1(Object? o) {}

extension type E2(Object? o) implements E1 {}

extension type E3(Object? o) implements E2 {}

extension type N1(Object o) implements Object {}

extension type N2(Object o) implements N1 {}

// `EDiamond` implements `E1` in two ways. Nothing implements `Object`.

extension type E2b(Object? o) implements E1 {}

extension type EDiamond(Object? o) implements E2, E2b {}

// `NDiamond` implements `E1` in two ways, but only `N2b` implements `Object`.

extension type N2b(Object o) implements E1, Object {}

extension type NDiamond(Object o) implements E2, N2b {}

// `NDiamond2` implements `N1` in two ways, and `N1` implements `Object`.

extension type N2c(Object o) implements N1 {}

extension type NDiamond2(Object o) implements N2, N2c {}

Object upperBound1(bool b, Object o, E1 e) {
  var x = b ? o : e;
  return x;
  //     ^
  // [analyzer] COMPILE_TIME_ERROR.RETURN_OF_INVALID_TYPE
  // [cfe] A value of type 'Object?' can't be returned from a function with return type 'Object'.
}

Object upperBound2(bool b, Object o, E2 e) {
  var x = b ? o : e;
  return x;
  //     ^
  // [analyzer] COMPILE_TIME_ERROR.RETURN_OF_INVALID_TYPE
  // [cfe] A value of type 'Object?' can't be returned from a function with return type 'Object'.
}

Object upperBound3(bool b, Object o, E3 e) {
  var x = b ? o : e;
  return x;
  //     ^
  // [analyzer] COMPILE_TIME_ERROR.RETURN_OF_INVALID_TYPE
  // [cfe] A value of type 'Object?' can't be returned from a function with return type 'Object'.
}

Object upperBoundDiamond(bool b, Object o, EDiamond e) {
  var x = b ? o : e;
  return x;
  //     ^
  // [analyzer] COMPILE_TIME_ERROR.RETURN_OF_INVALID_TYPE
  // [cfe] A value of type 'Object?' can't be returned from a function with return type 'Object'.
}

Object upperBoundNonNullable(bool b, Object o, N2 e) {
  var x = b ? o : e;
  return x; // Ok, since `N2` is non-nullable.
}

Object upperBoundNonNullableDiamond(bool b, Object o, NDiamond e) {
  var x = b ? o : e;
  return x; // Ok, since `NDiamond` is non-nullable.
}

Object upperBoundNonNullableDiamond2(bool b, Object o, NDiamond2 e) {
  var x = b ? o : e;
  return x; // Ok, since `NDiamond2` is non-nullable.
}

void main() {}
