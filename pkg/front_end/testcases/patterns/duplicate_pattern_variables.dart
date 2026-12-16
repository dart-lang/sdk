// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests patterns that declare the same variable twice (which is an error).
// References to the name resolve to the first variable, so that's the one
// whose type must be inferred and that must be known to flow analysis.

Object? labeled(Object? x) {
  switch (x) {
    case 0:
      continue L;
    L:
    case (int dup1, String dup1): // Error
      return dup1; // Error
  }
  return null;
}

Object? sharedWithDefault(Object? x) {
  switch (x) {
    case (int dup2, String dup2): // Error
    default:
      return dup2; // Error
  }
}

Object? multipleHeadsSameType(Object? x) {
  switch (x) {
    case (int dup3, int dup3): // Error
    case int dup3:
      return dup3;
  }
  return null;
}

Object? multipleHeadsNonPattern(Object? x) {
  switch (x) {
    case (int dup4, String dup4): // Error
    case 0:
      return dup4; // Error
  }
  return null;
}

Object? logicalOrInSwitchStatement(Object? x) {
  switch (x) {
    case (int dup5, int dup5) || int dup5: // Error
      return dup5;
  }
  return null;
}

Object? logicalOrInSwitchExpression(Object? x) => switch (x) {
  (int dup6, int dup6) || int dup6 => dup6, // Error
  _ => null,
};

Object? logicalOrInIfCaseStatement(Object? x) {
  if (x case (int dup7, int dup7) || int dup7) return dup7; // Error
  return null;
}

List<Object?> logicalOrInIfCaseElement(Object? x) => [
  if (x case (int dup8, int dup8) || int dup8) dup8, // Error
];

Object? logicalOrInPatternForIn(Object? x) {
  for (var ((int d9, int d9) || int d9) in [x]) return d9; // Error
  return null;
}

Object? logicalOrInPatternVariableDeclaration(Object? x) {
  var ((int dup10, int dup10) || int dup10) = x; // Error
  return dup10;
}

List<Object?> logicalOrInPatternForLoop(Object? x) => [
  for (var ((int dup11, int dup11) || int dup11) = x; false;) dup11, // Error
];

Object? logicalOrWithDifferingDuplicates(Object? x) {
  // The types of the joined variables are compared using the first `dup12`
  // on the left, so there's no type mismatch.
  if (x case (int dup12, String dup12) || int dup12) return dup12; // Error
  return null;
}

Object? logicalOrFirst(Object? x) {
  // The first `dup13` is the variable joining the logical-or pattern's
  // operands, so the inferred type is joined from them.
  if (x case ((int dup13 || int dup13), int dup13)) return dup13; // Error
  return null;
}

Object? finalityMatchesFirst(Object? x) {
  switch (x) {
    // The finality of the joined variables is compared using the first
    // `dup14` in the second head, so there's no finality mismatch.
    case final int dup14:
    case (final int dup14, int dup14): // Error
      return dup14;
  }
  return null;
}

Object? finalityDiffersFromFirst(Object? x) {
  switch (x) {
    // The first `dup15` in the second head isn't final, so there's a
    // finality mismatch.
    case final int dup15:
    case (int dup15, final int dup15): // Error
      return dup15;
  }
  return null;
}
