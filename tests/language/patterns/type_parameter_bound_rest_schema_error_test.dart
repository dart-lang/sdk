// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Test that when a list pattern's rest element has a type parameter type
/// whose bound is an `Iterable`, the bound's element type is used to compute
/// the context type schema for the matched value
/// (https://github.com/dart-lang/sdk/issues/65134).

void bound<T extends Iterable<int>>() {
  // The context type schema is `List<int>`, so `[]` is inferred as
  // `<int>[]`, as shown by the error message. (It's an error because
  // `List<int>` isn't assignable to `T`.)
  var [...T _] = [];
  //      ^^^
  // [analyzer] COMPILE_TIME_ERROR.PATTERN_TYPE_MISMATCH_IN_IRREFUTABLE_CONTEXT
  //        ^
  // [cfe] The matched value of type 'List<int>' isn't assignable to the required type 'T'.
}

void chainedBound<U extends Iterable<int>, T extends U>() {
  var [...T _] = [];
  //      ^^^
  // [analyzer] COMPILE_TIME_ERROR.PATTERN_TYPE_MISMATCH_IN_IRREFUTABLE_CONTEXT
  //        ^
  // [cfe] The matched value of type 'List<int>' isn't assignable to the required type 'T'.
}

main() {}
