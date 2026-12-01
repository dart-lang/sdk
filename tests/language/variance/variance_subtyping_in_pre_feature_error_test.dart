// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Subtyping in a pre-feature library rejects assignments that violate the
// variance modifiers of imported types.

// SharedOptions=--enable-experiment=variance

// @dart=3.0

import "variance_helper.dart";

void subtyping(Contravariant<int> contra, Invariant<int> invariant) {
  Contravariant<num> contraNum = contra;
  //                             ^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_ASSIGNMENT
  // [cfe] A value of type 'Contravariant<int>' can't be assigned to a variable of type 'Contravariant<num>'.

  Invariant<num> invariantNum = invariant;
  //                            ^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_ASSIGNMENT
  // [cfe] A value of type 'Invariant<int>' can't be assigned to a variable of type 'Invariant<num>'.
}
