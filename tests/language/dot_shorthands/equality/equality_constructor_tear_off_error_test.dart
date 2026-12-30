// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that a constant constructor tear-off written as a dot shorthand is
// equal to the tear-off of the same constructor with the class name, so they
// can't both be used in a constant set, or as keys in a constant map.

const Set<Object> set = {Object.new, .new};
//                      ^
// [cfe] Constant evaluation error:
//                                   ^^^^
// [analyzer] COMPILE_TIME_ERROR.EQUAL_ELEMENTS_IN_CONST_SET

const Map<Object, int> map = {Object.new: 0, .new: 1};
//                           ^
// [cfe] Constant evaluation error:
//                                           ^^^^
// [analyzer] COMPILE_TIME_ERROR.EQUAL_KEYS_IN_CONST_MAP

void main() {
  print([set, map]);
}
