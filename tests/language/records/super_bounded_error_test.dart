// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that a type with a record type as a type argument is an error if it is
// neither regular-bounded nor super-bounded.
//
// See also super_bounded_test.dart.

class A<T extends (num, {num f})> {}

class AFunction<T extends void Function((num, num))> {}

A<(dynamic, {String f})>? a1;
// [error column 1]
// [cfe] Type argument '(dynamic, {String f})' doesn't conform to the bound '(num, {num f})' of the type variable 'T' on 'A'.
//^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

A<(String, {dynamic f})>? a2;
// [error column 1]
// [cfe] Type argument '(String, {dynamic f})' doesn't conform to the bound '(num, {num f})' of the type variable 'T' on 'A'.
//^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

AFunction<void Function((Never, String))>? aFunction;
// [error column 1]
// [cfe] Type argument 'void Function((Never, String))' doesn't conform to the bound 'void Function((num, num))' of the type variable 'T' on 'AFunction'.
//        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

void main() {
  print([a1, a2, aFunction]);
}
