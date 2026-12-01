// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The formatter puts a blank line above the static error marker.
// dart format off

part of 'part_cycle_part1.dart';

// Includes its parent file.
part 'part_cycle_part1.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.DUPLICATE_PART
// [cfe] Can't use 'tests/language/part/enhanced_parts/part_cycle_part1.dart' as a part of more than one library.

int y = 42;
