// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'analytics_manager_test.dart' as analytics_manager;
import 'lsp_client_info_test.dart' as lsp_client_info;
import 'percentile_calculator_test.dart' as percentile_calculator;
import 'report_analysis_analytics_test.dart' as report_analysis_analytics;

void main() {
  defineReflectiveSuite(() {
    analytics_manager.main();
    lsp_client_info.main();
    percentile_calculator.main();
    report_analysis_analytics.main();
  });
}
