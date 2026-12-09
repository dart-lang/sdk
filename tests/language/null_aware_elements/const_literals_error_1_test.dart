// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests spreads in constant collection literals. A constant spread is
// allowed. If it includes downcasts from `dynamic`, a failed downcast is a
// compile-time error.
//
// See https://github.com/dart-lang/sdk/issues/65093

const dynamic dynamicStrings = <String>['a'];
const dynamic dynamicStringValues = <int, String>{1: 'a'};
const List<dynamic> listOfDynamic = ['a'];
const dynamic dynamicInts = <int?>[1, 2];

const listIntoList = <int>[...dynamicStrings];
//                        ^
// [analyzer] unspecified
// [cfe] Constant evaluation error:
const listIntoSet = <int>{...dynamicStrings};
//                       ^
// [analyzer] unspecified
// [cfe] Constant evaluation error:
const mapValue = <int, int>{...dynamicStringValues};
//    ^
// [analyzer] unspecified
// [cfe] Constant evaluation error:
const staticallyDynamic = <int>[...listOfDynamic];
//                             ^
// [analyzer] unspecified
// [cfe] Constant evaluation error:
const nullAwareIntoList = <int>[...?dynamicStrings];
//                             ^
// [analyzer] unspecified
// [cfe] Constant evaluation error:
const nullAwareIntoSet = <int>{...?dynamicStrings};
//                            ^
// [analyzer] unspecified
// [cfe] Constant evaluation error:
const nullAwareMapValue = <int, int>{...?dynamicStringValues};
//    ^
// [analyzer] unspecified
// [cfe] Constant evaluation error:

// The elements are checked, not the type argument of the operand.
const elementsMatch = <int>[...dynamicInts];

void main() {}
