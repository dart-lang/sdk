#! dart
// [error column 1]
// [analyzer] SYNTACTIC_ERROR.SCRIPT_TAG_IN_PART_FILE
// [cfe] A part file can't have script tag.

// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

part of 'part_file_with_hashbang_part1.dart';

var x = 42;
