// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that only the first two parameters of a `catch` clause are in scope.
// More than two parameters is an error, and references to the others resolve
// as if they weren't declared.

void typedException() {
  // The parser treats this as `catch (FormatException, e, st)`.
  try {} catch (FormatException e, st) {
    st;
  }
}

void threeParameters() {
  try {} catch (a, b, c) {
    a;
    b;
    c;
  }
}

void threeParametersWithOn() {
  try {} on FormatException catch (e, st, x) {
    e;
    st;
    x;
  }
}

int z = 0;

void extraParameterDoesNotShadow() {
  // `z` refers to the top-level variable.
  try {} catch (x, y, z) {
    z;
  }
}

void duplicateExtraParameter() {
  // The third `e` isn't declared, so it isn't reported as a duplicate.
  try {} catch (e, s, e) {
    e;
  }
}

void assignExtraParameter() {
  try {} catch (a, b, c) {
    c = 1;
  }
}

main() {}
