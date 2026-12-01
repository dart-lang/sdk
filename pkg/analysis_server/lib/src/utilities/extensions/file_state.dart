// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/dart/analysis/file_state.dart';

extension FileStateExtension on FileState {
  /// Whether this file is considered a test file.
  ///
  /// A file is considered a test file if it is in a test directory of its
  /// workspace package or its path ends with `_test.dart`.
  bool get isTestFile => isInTestDirectory || path.endsWith('_test.dart');
}
