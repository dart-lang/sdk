// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Golden decoding tests for `SourceMap.toDebugJson`.
///
/// Reads every `.map` file under `golden_data/`. For files under
/// `golden_data/errors/`, asserts that both eager parsing and lazy parsing
/// followed by [SourceMap.toDebugJson] throw a [FormatException], with no
/// `.map.golden` file. For all other files, compares the decoded debug JSON
/// against the sibling `.map.golden` file, both lazily and eagerly.
///
/// Flags:
/// - `-u` or `--update-expectations`: regenerate `.map.golden` files from
///   current decoder output.
/// - `-c` or `--continue`: run all files before failing on mismatches.
library;

import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:debug_info/debug_info.dart';
import 'package:expect/expect.dart';

const String updateExpectationsFlag = 'update-expectations';
const String continueFlag = 'continue';

void main(List<String> args) {
  final parser = ArgParser()
    ..addFlag(
      updateExpectationsFlag,
      abbr: 'u',
      negatable: false,
      help: 'Updates expectation files.',
    )
    ..addFlag(
      continueFlag,
      abbr: 'c',
      negatable: false,
      help: 'Runs all files before failing on mismatches.',
    );
  final parsedArgs = parser.parse(args);
  if (parsedArgs.rest.isNotEmpty) {
    print('Unknown arguments: ${parsedArgs.rest.join(' ')}');
    print('Usage:\n${parser.usage}');
    exit(1);
  }
  final continueOnError = parsedArgs.flag(continueFlag);
  final updateExpectations = parsedArgs.flag(updateExpectationsFlag);

  final dataDir = Directory.fromUri(Platform.script.resolve('golden_data/'));
  final mapFiles =
      dataDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.map'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  var failures = 0;
  var anyExpectationFailed = false;
  try {
    for (final mapFile in mapFiles) {
      final goldenFile = File('${mapFile.path}.golden');
      print('---- ${mapFile.path}');
      final mapContent = mapFile.readAsStringSync();

      try {
        if (mapFile.uri.pathSegments.contains('errors')) {
          if (updateExpectations) continue;
          Expect.throws<FormatException>(
            () => SourceMap.parseJsonString(mapContent, eager: true),
          );
          Expect.throws<FormatException>(
            () => SourceMap.parseJsonString(mapContent).toDebugJson(),
          );
          continue;
        }

        final sourceMap = SourceMap.parseJsonString(mapContent);
        final debugJson = sourceMap.toDebugJson();

        if (updateExpectations) {
          goldenFile.writeAsStringSync(
            '${const JsonEncoder.withIndent('  ').convert(debugJson)}\n',
          );
          continue;
        }

        if (!goldenFile.existsSync()) {
          anyExpectationFailed = true;
          Expect.fail('Missing golden file ${goldenFile.path}.');
        }

        final goldenJson = jsonDecode(goldenFile.readAsStringSync());
        try {
          Expect.deepEquals(goldenJson, debugJson);
        } catch (_) {
          anyExpectationFailed = true;
          rethrow;
        }

        // Eager decoding must match lazy decoding.
        final eagerSourceMap = SourceMap.parseJsonString(
          mapContent,
          eager: true,
        );
        Expect.deepEquals(goldenJson, eagerSourceMap.toDebugJson());
      } catch (e, s) {
        failures++;
        print('FAILED: ${mapFile.path}\n$e\n$s');
        if (!continueOnError) rethrow;
      }
    }

    if (failures > 0) {
      Expect.fail('$failures test(s) failed.');
    }
  } finally {
    if (anyExpectationFailed) {
      print(
        '\nTo update all expectations, run:\n\n  '
        '${_runScriptWithFlagMessage(updateExpectationsFlag)}',
      );
    }
  }
}

String _runScriptWithFlagMessage(String flag) {
  final cwd = Directory.current.path;
  final prefix = cwd.endsWith(Platform.pathSeparator)
      ? cwd
      : '$cwd${Platform.pathSeparator}';
  String formatPath(String path) =>
      path.startsWith(prefix) ? path.substring(prefix.length) : path;
  final dart = formatPath(Platform.executable);
  final script = formatPath(Platform.script.toFilePath());
  return '$dart $script --$flag';
}
