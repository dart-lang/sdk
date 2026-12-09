// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../dart_analyze_benchmark.dart';
import '../io_utils.dart';

/// `dart analyze` of packages of this repository, with an empty and with a
/// filled analysis cache.
///
/// ```
/// out/ReleaseX64/dart-sdk/bin/dart \
///   pkg/analysis_server/tool/benchmark_tools/single_benchmarks/dart_analyze_packages.dart
/// ```
///
/// Accepts `--scenario-names=<names>`, separated with commas, to run only some
/// of the scenarios, `--dart=<path>`, and `--json`. With
/// `--baseline-dart=<path>`, the `dart` of another SDK, also measures that SDK,
/// and prints the changes.
///
/// See `SCENARIOS.md` in `tool/benchmark_tools/` for rationale and caveats.
Future<void> main(List<String> args) async {
  var options = DartAnalyzeOptions.parse(args);
  if (options == null) {
    return;
  }

  var repository = computeRepoDir();
  await runDartAnalyzeBenchmark(
    name: 'dart_analyze_packages',
    options: options,
    scenarios: [
      DartAnalyzeScenario(
        name: 'analyzer',
        repository: repository,
        paths: ['pkg/analyzer'],
      ),
      DartAnalyzeScenario(
        name: 'several_packages',
        repository: repository,
        paths: [
          'pkg/analysis_server',
          'pkg/analysis_server_client',
          'pkg/analyzer',
          'pkg/analyzer_cli',
          'pkg/analyzer_plugin',
          'pkg/analyzer_utilities',
          'pkg/_fe_analyzer_shared',
        ],
      ),
    ],
  );
}
