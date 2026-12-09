// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=enhanced-parts

// The formatter puts a blank line above the static error marker.
// dart format off

// Does not `part of` back to this file.
part 'part_of_self_part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.PART_OF_DIFFERENT_LIBRARY
// [cfe] Using 'tests/language/part/enhanced_parts/part_of_self_part.dart' as part of 'tests/language/part/enhanced_parts/part_of_self_error_test.dart' but its 'part of' declaration says 'tests/language/part/enhanced_parts/part_of_self_part.dart'.

void main() {}
