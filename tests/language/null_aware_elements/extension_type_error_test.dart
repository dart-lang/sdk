// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The element type of a null-aware element `?e` is NonNull(U), where U is the
// type of `e`. When U is `Ext?` and `Ext` is an extension type that does not
// implement `Object`, that is `Ext`, which is not assignable to `Object`.
//
// See https://github.com/dart-lang/sdk/issues/65098

extension type const Ext(int v) {}

const Ext ext = Ext(1);
const Ext? nullableExt = Ext(1);

// `Ext` is not assignable to `Object`.
const plain = <Object>[ext];
//                     ^^^
// [analyzer] COMPILE_TIME_ERROR.LIST_ELEMENT_TYPE_NOT_ASSIGNABLE
// [cfe] A value of type 'Ext' can't be assigned to a variable of type 'Object'.

const inList = <Object>[?nullableExt];
//                      ^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.LIST_ELEMENT_TYPE_NOT_ASSIGNABLE
// [cfe] A value of type 'Ext' can't be assigned to a variable of type 'Object'.
const inSet = <Object>{?nullableExt};
//                     ^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.SET_ELEMENT_TYPE_NOT_ASSIGNABLE
// [cfe] A value of type 'Ext' can't be assigned to a variable of type 'Object'.
const inKey = <Object, int>{?nullableExt: 1};
//                           ^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.MAP_KEY_TYPE_NOT_ASSIGNABLE
// [cfe] A value of type 'Ext' can't be assigned to a variable of type 'Object'.
const inValue = <int, Object>{1: ?nullableExt};
//                                ^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.MAP_VALUE_TYPE_NOT_ASSIGNABLE
// [cfe] A value of type 'Ext' can't be assigned to a variable of type 'Object'.

void notConstant(Ext? e) {
  <Object>[?e];
  //       ^^
  // [analyzer] COMPILE_TIME_ERROR.LIST_ELEMENT_TYPE_NOT_ASSIGNABLE
  // [cfe] A value of type 'Ext' can't be assigned to a variable of type 'Object'.
}

void main() {}
