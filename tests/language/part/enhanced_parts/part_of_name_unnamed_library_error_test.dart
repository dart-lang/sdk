// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=enhanced-parts

// The formatter puts a blank line above the static error marker.
// dart format off

// A 'part of' with a library name is an error with enhanced parts, also
// when the including library has no name.

part 'part_of_name_unnamed_library_part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.PART_OF_UNNAMED_LIBRARY
// [cfe] The 'part of' directive can't use a name with the enhanced-parts feature.

void main() {}
