// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io' as io;

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:analyzer/source/error_processor.dart';
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/src/lint/registry.dart';
import 'package:cli_util/cli_logging.dart';

import '../../test/mocks.dart';
import '../util/formatter.dart';
import '../util/path_utils.dart';
import 'rules/no_solo_tests.dart';
import 'rules/no_trailing_spaces.dart';
import 'rules/visit_registered_nodes.dart';

Future<void> main() async {
  var results = await runChecks();
  if (results.isNotEmpty) {
    io.exitCode = 3;
  }
}

var customChecks = [VisitRegisteredNodes(), NoSoloTests(), NoTrailingSpaces()];

Future<List<Diagnostic>> runChecks() async {
  // Resolve from the package root, not the current directory: tests may run
  // from the SDK root, where these relative paths match nothing, and the
  // checks would pass without analyzing any file.
  var rules = pathRelativeToPackageRoot(['lib', 'src', 'rules']);
  var tests = pathRelativeToPackageRoot(['test']);
  var results = await Driver(customChecks).analyze([rules, tests]);
  return results;
}

class Driver {
  Logger logger = Logger.standard();

  final List<AnalysisRule> lints;
  final bool silent;

  new(this.lints, {this.silent = true});

  Future<List<Diagnostic>> analyze(List<String> sources) async {
    if (sources.isEmpty) {
      _print('Specify one or more files and directories.');
      return [];
    }
    ResourceProvider resourceProvider = PhysicalResourceProvider.INSTANCE;
    var pathContext = resourceProvider.pathContext;
    var normalizedSources = [
      for (var source in sources)
        pathContext.normalize(pathContext.absolute(source)),
    ];
    // A missing source would be analyzed as empty, and its checks would pass.
    for (var source in normalizedSources) {
      if (!resourceProvider.getResource(source).exists) {
        throw ArgumentError.value(source, 'sources', 'Does not exist.');
      }
    }
    var failedChecks = await _analyzeFiles(resourceProvider, normalizedSources);
    _print('Finished.');
    return failedChecks;
  }

  Future<List<Diagnostic>> _analyzeFiles(
    ResourceProvider resourceProvider,
    List<String> analysisRoots,
  ) async {
    _print('Analyzing...');

    // Register our checks.
    lints.forEach(Registry.ruleRegistry.registerLintRule);

    var collection = AnalysisContextCollectionImpl(
      includedPaths: analysisRoots,
      resourceProvider: resourceProvider,
      // Omit `withFineDependencies`: fine-grained dependencies only benefit
      // incremental re-analysis, not a single batch pass, and add overhead.
      configureAnalysisOptionsBuilder: ({required analysisOptionsBuilder}) {
        analysisOptionsBuilder.lintRules = [
          ...analysisOptionsBuilder.lintRules,
          ...lints,
        ];
        analysisOptionsBuilder.lint = true;
      },
    );

    // Track failures.
    var failedChecks = <Diagnostic>{};

    try {
      var diagnostics = <Diagnostic>[];

      for (var context in collection.contexts) {
        for (var filePath in context.contextRoot.analyzedFiles()) {
          if (isDartFileName(filePath)) {
            try {
              var result = await context.currentSession.getErrors(filePath);
              if (result is ErrorsResult) {
                // `getErrors` does not apply `analyzer: errors:` from the
                // analysis options, clients do. Drop what is configured as
                // `ignore`, as `dart analyze` does.
                var analysisOptions = result.analysisOptions;
                diagnostics.addAll(
                  result.diagnostics.where((diagnostic) {
                    var processor = ErrorProcessor.getProcessor(
                      analysisOptions,
                      diagnostic,
                    );
                    return processor == null || processor.severity != null;
                  }),
                );
              }
            } on Exception catch (e) {
              _print('Exception caught analyzing: $filePath');
              _print(e.toString());
            }
          }
        }
      }
      ReportFormatter(diagnostics, silent ? MockIOSink() : io.stdout).write();

      failedChecks.addAll(diagnostics);
    } finally {
      await collection.dispose();
      // Unregister our checks.
      lints.forEach(Registry.ruleRegistry.unregisterLintRule);
    }

    return failedChecks.toList();
  }

  /// Pass the following [msg] to the [logger] instance iff [silent] is false.
  void _print(String msg) {
    if (!silent) {
      logger.stdout(msg);
    }
  }

  /// Returns `true` if this [fileName] is a Dart file.
  static bool isDartFileName(String fileName) => fileName.endsWith('.dart');
}
