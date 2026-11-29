// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The formatter puts a blank line above the static error marker.
// dart format off

part of 'part_of_ancestor_error_test.dart'; // Skips parent file.
//      ^
// [analyzer] unspecified
// [cfe] unspecified

int x = 42;
