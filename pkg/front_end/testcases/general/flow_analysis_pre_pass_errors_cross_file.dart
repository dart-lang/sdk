// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that the flow analysis pre-traversal checker (which is enabled when
// assertions are enabled) doesn't report disagreements caused by error
// recovery, when the error is reported in another file. Here, error recovery
// drops the read of the super parameter `x`, because the super constructor is
// a duplicate declaration.

import 'flow_analysis_pre_pass_errors_cross_file_lib.dart';

class B extends A {
  B(super.x) {}
}

main() {}
