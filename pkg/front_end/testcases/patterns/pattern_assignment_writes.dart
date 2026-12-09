// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that writes are registered for variables assigned by subpatterns of
// cast, null-assert, and rest patterns in a pattern assignment.

castPattern(List<Object?> list) {
  Object? x;
  [x as int] = list;
  return x;
}

nullAssertPattern(List<Object?> list) {
  Object? x;
  [x!] = list;
  return x;
}

restPatternWithSubpattern(List<Object?> list) {
  Object? x;
  Object? y;
  [x, ...[y]] = list;
  return [x, y];
}

nestedPatterns(List<Object?> list) {
  Object? x;
  [(x as int?)!] = list;
  return x;
}
