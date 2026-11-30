// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The formatter puts a blank line above the static error marker.
// dart format off

part of 'different_language_version_error_test.dart';
part 'different_language_version_part2.dart';
//   ^
// [analyzer] unspecified
// [cfe] The language version override has to be the same in the library and its part(s).
