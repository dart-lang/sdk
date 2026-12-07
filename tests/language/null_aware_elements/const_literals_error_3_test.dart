// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that an expression that is not potentially constant is an error,
// also in a position that is not evaluated.
//
// See https://github.com/dart-lang/sdk/issues/65097

class Plain {
  final int x;
  const Plain(this.x);
}

const bool yes = true;
const bool no = false;

const inIf = [if (no) Plain(1).x];
//                    ^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_LIST_ELEMENT
// [cfe] unspecified
const inElse = [if (yes) 0 else Plain(1).x];
//                              ^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_LIST_ELEMENT
// [cfe] unspecified
const inConditional = yes ? 1 : Plain(1).x;
//                              ^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] unspecified

void main() {}
