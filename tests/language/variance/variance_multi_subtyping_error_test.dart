// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests subtyping for a class with `out`, `inout` and `in` type parameters.
// Each type argument is compared using the variance of its own type
// parameter, so the assignment fails when exactly one type argument fails.

// SharedOptions=--enable-experiment=variance

import "variance_helper.dart";

void subtyping() {
  Multi<Middle, Middle, Middle> middle = Multi<Lower, Middle, Upper>();

  Multi<Middle, Middle, Middle> outFails = Multi<Upper, Middle, Middle>();
  //                                       ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_ASSIGNMENT
  // [cfe] A value of type 'Multi<Upper, Middle, Middle>' can't be assigned to a variable of type 'Multi<Middle, Middle, Middle>'.

  Multi<Middle, Middle, Middle> inoutFailsLower =
      Multi<Middle, Lower, Middle>();
  //  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_ASSIGNMENT
  // [cfe] A value of type 'Multi<Middle, Lower, Middle>' can't be assigned to a variable of type 'Multi<Middle, Middle, Middle>'.

  Multi<Middle, Middle, Middle> inoutFailsUpper =
      Multi<Middle, Upper, Middle>();
  //  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_ASSIGNMENT
  // [cfe] A value of type 'Multi<Middle, Upper, Middle>' can't be assigned to a variable of type 'Multi<Middle, Middle, Middle>'.

  Multi<Middle, Middle, Middle> inFails = Multi<Middle, Middle, Lower>();
  //                                      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_ASSIGNMENT
  // [cfe] A value of type 'Multi<Middle, Middle, Lower>' can't be assigned to a variable of type 'Multi<Middle, Middle, Middle>'.
}
