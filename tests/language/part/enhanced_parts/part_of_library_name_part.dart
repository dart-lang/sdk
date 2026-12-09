// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The formatter puts a blank line above the static error marker.
// dart format off

part of part_of_library_name_error_test;
//      ^
// [analyzer] unspecified
// [cfe] The 'part of' directive can't use a name with the enhanced-parts feature.

int x = 42;
