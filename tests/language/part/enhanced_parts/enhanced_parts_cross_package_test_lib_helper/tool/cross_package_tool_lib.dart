// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The formatter puts a blank line above the static error marker.
// dart format off

part "../../enhanced_parts_cross_package_test_part_helper/tool/cross_package_tool_part.dart";
//   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.PART_IN_DIFFERENT_PACKAGE
// [cfe] unspecified

var tl = 42;
