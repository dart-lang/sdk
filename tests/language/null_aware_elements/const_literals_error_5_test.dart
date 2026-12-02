// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Records are equal when their fields are, whatever order the named fields
// are written in. Equal records are duplicate elements of a constant set and
// duplicate keys of a constant map.
//
// See https://github.com/dart-lang/sdk/issues/65100.

const sameOrderSet = {(a: 1, b: 2), (a: 1, b: 2)};
//                   ^
// [cfe] Constant evaluation error:
//                                  ^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.EQUAL_ELEMENTS_IN_CONST_SET
const otherOrderSet = {(a: 1, b: 2), (b: 2, a: 1)};
//                    ^
// [cfe] Constant evaluation error:
//                                   ^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.EQUAL_ELEMENTS_IN_CONST_SET
const sameOrderMap = {(a: 1, b: 2): 1, (a: 1, b: 2): 2};
//                   ^
// [cfe] Constant evaluation error:
//                                     ^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.EQUAL_KEYS_IN_CONST_MAP
const otherOrderMap = {(a: 1, b: 2): 1, (b: 2, a: 1): 2};
//                    ^
// [cfe] Constant evaluation error:
//                                      ^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.EQUAL_KEYS_IN_CONST_MAP

void main() {}
