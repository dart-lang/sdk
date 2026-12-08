// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'completion_metrics_test.dart' as completion_metrics_test;
import 'metrics_util_test.dart' as metrics_util_test;
import 'relevance_table_generator_test.dart' as relevance_table_generator_test;

void main() {
  defineReflectiveSuite(() {
    completion_metrics_test.main();
    metrics_util_test.main();
    relevance_table_generator_test.main();
  }, name: 'completion_metrics');
}
