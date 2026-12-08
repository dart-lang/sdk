// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:path/path.dart' as p;

import '../dart_analyze_benchmark.dart';

/// `dart analyze` of Flutter code, with an empty and with a filled analysis
/// cache: the framework in a checkout of Flutter, and applications.
///
/// ```
/// out/ReleaseX64/dart-sdk/bin/dart \
///   pkg/analysis_server/tool/benchmark_tools/single_benchmarks/dart_analyze_flutter.dart \
///   --flutter-repository=<path> --apps-directory=<path>
/// ```
///
/// `--flutter-repository` is a checkout of Flutter, `--apps-directory` has a
/// checkout of each application, both absolute normalized paths. Each checkout
/// must have the package configs of its revision, see `SCENARIOS.md`.
///
/// Accepts also `--scenario-names=<names>`, separated with commas, to run only
/// some of the scenarios, `--dart=<path>`, and `--json`. With
/// `--baseline-dart=<path>`, the `dart` of another SDK, also measures that
/// SDK, and prints the changes.
///
/// See `SCENARIOS.md` in `tool/benchmark_tools/` for rationale and caveats.
Future<void> main(List<String> args) async {
  var options = DartAnalyzeOptions.parse(
    args,
    specificOptions: [_flutterRepositoryOption, _appsDirectoryOption],
  );
  if (options == null) {
    return;
  }

  var flutterRepository = options.specific[_flutterRepositoryOption]!;
  var appsDirectory = options.specific[_appsDirectoryOption]!;
  await runDartAnalyzeBenchmark(
    name: 'dart_analyze_flutter',
    options: options,
    scenarios: [
      // The framework with its tests, without the API samples, which are a
      // separate package under it.
      DartAnalyzeScenario(
        name: 'flutter',
        repository: flutterRepository,
        paths: ['packages/flutter/lib', 'packages/flutter/test'],
      ),
      // The code samples of the API documentation: many small libraries,
      // each imports a library that exports thousands of names, and uses a
      // few of them. Not an application, but an upper bound for costs per
      // library and per imported name.
      DartAnalyzeScenario(
        name: 'flutter_api_samples',
        repository: flutterRepository,
        paths: ['packages/flutter/examples/api'],
      ),
      // An application with generated code, built with the latest stable
      // Flutter.
      DartAnalyzeScenario(
        name: 'server_box',
        repository: p.join(appsDirectory, 'server_box'),
        paths: ['.'],
      ),
      // A large application, 2.8 times as many files as `server_box`, with
      // the same kinds of packages and generated code.
      DartAnalyzeScenario(
        name: 'lotti',
        repository: p.join(appsDirectory, 'lotti'),
        paths: ['.'],
      ),
    ],
  );
}

/// A directory with a checkout of each application.
const _appsDirectoryOption = '--apps-directory';

/// A checkout of Flutter.
const _flutterRepositoryOption = '--flutter-repository';
