// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The formatter puts a blank line above the static error marker.
// dart format off

part of 'non_tree_error_test.dart';

// The parent file of the included file is `non_tree_part1.dart`.
part 'non_tree_shared.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.DUPLICATE_PART
// [cfe] Using 'tests/language/part/enhanced_parts/non_tree_shared.dart' as part of 'tests/language/part/enhanced_parts/non_tree_part2.dart' but its 'part of' declaration says 'tests/language/part/enhanced_parts/non_tree_part1.dart'.

int y = 42;
