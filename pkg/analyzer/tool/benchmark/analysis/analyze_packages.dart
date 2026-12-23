// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/session.dart';
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/src/dart/analysis/byte_store.dart';
import 'package:analyzer/src/dart/analysis/driver_event.dart';
import 'package:analyzer/src/util/performance/operation_performance.dart';
import 'package:analyzer_testing/package_root.dart';
import 'package:args/args.dart';
import 'package:collection/collection.dart';
import 'package:linter/src/rules.dart';
import 'package:path/path.dart' as p;

/// Measures three independent AnalysisSession workloads. From pkg/analyzer:
///
/// ```
/// dart compile exe tool/benchmark/analysis/analyze_packages.dart -o /tmp/analyze_packages
/// /tmp/analyze_packages
/// /tmp/analyze_packages --scenario-names=analyzer
/// ```
///
/// By default, run all scenarios. Pass `--scenario-names` with a comma-separated
/// list of names to run a subset.
///
/// Run both revisions' executables from the same checkout so that they
/// analyze the same sources with the same SDK libraries.
///
/// Each operation and dependency mode starts with an empty byte store.
/// Contexts within one run can share bundles, even during cold analysis.
/// Warm runs reuse only the byte store, never elements or resolved ASTs.
Future<void> main(List<String> args) async {
  var parser = ArgParser()
    ..addMultiOption(
      'scenario-names',
      allowed: _scenarios.keys,
      defaultsTo: _scenarios.keys,
      help: 'Run only the named scenarios (comma-separated).',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help.');
  List<String> scenarioNames;
  try {
    var options = parser.parse(args);
    if (options.rest.isNotEmpty) {
      throw FormatException('Unexpected arguments: ${options.rest.join(' ')}');
    }
    if (options.flag('help')) {
      print(parser.usage);
      return;
    }
    scenarioNames = options.multiOption('scenario-names');
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    stderr.writeln(parser.usage);
    exitCode = 64;
    return;
  }

  registerLintRules();
  var pkg = Directory('pkg/analyzer').existsSync()
      ? p.absolute('pkg')
      : packageRoot;
  var sdkPath = p.join(p.dirname(pkg), 'tools', 'sdks', 'dart-sdk');
  if (!File(p.join(sdkPath, 'lib', 'core', 'core.dart')).existsSync()) {
    throw StateError('Missing Dart SDK: $sdkPath');
  }
  print('SDK: $sdkPath');
  print(
    'Milliseconds per workload including context creation, excluding input discovery.',
  );
  print('Cold: 1 run. Warm: mean of $_warmRuns runs. Counts are marked (#).');

  for (var scenario in _scenarios.entries) {
    if (!scenarioNames.contains(scenario.key)) {
      continue;
    }
    var paths = [for (var name in scenario.value) p.join(pkg, name)];
    for (var path in paths) {
      if (!File(p.join(path, 'pubspec.yaml')).existsSync()) {
        throw StateError('Missing package: $path');
      }
    }
    var inputs = await _discover(paths, sdkPath);
    var libraries = inputs.values.map((input) => input.libraryUris.length).sum;
    var units = inputs.values.map((input) => input.unitPaths.length).sum;
    if (libraries == 0) {
      throw StateError('No libraries in ${scenario.key}');
    }
    print('\n${scenario.key} ($libraries libraries, $units units)');
    _printHeader('Operation');
    var results = <_Operation, _Measurements>{};
    for (var operation in _Operation.values) {
      var measurements = await _Measurements.measure(
        (store, withFineDependencies) => _analyze(
          paths: paths,
          sdkPath: sdkPath,
          inputs: inputs,
          operation: operation,
          store: store,
          withFineDependencies: withFineDependencies,
        ),
      );
      results[operation] = measurements;
      measurements.printTime(operation.label, (r) => r.total);
    }
    for (var entry in results.entries) {
      print('');
      _printHeader(entry.key.label);
      entry.value.printBreakdown();
    }
  }
}

// Keep the workloads in sync with the analysis server's
// tool/benchmark_tools/single_benchmarks/dart_analyze_packages.dart.
const _scenarios = {
  'analyzer': ['analyzer'],
  'several_packages': [
    'analysis_server',
    'analysis_server_client',
    'analyzer',
    'analyzer_cli',
    'analyzer_plugin',
    'analyzer_utilities',
    '_fe_analyzer_shared',
  ],
};

const _warmRuns = 5;

Future<_Result> _analyze({
  required List<String> paths,
  required String sdkPath,
  required Map<String, _Inputs> inputs,
  required _Operation operation,
  required MemoryByteStore store,
  required bool withFineDependencies,
}) async {
  var result = _Result();
  var timer = Stopwatch()..start();
  var collection = AnalysisContextCollectionImpl(
    includedPaths: paths,
    sdkPath: sdkPath,
    byteStore: store,
    withFineDependencies: withFineDependencies,
    drainStreams: false,
  );
  try {
    result.context = timer.elapsed;
    var scheduler = collection.scheduler;
    scheduler.events.listen((event) {
      switch (event) {
        case LinkLibraryCycle():
          result.linked++;
        case ReuseLinkedBundle():
          result.reused++;
      }
    });
    StateError? failure;
    for (var context in collection.contexts) {
      context.driver.exceptions.listen((error) {
        failure ??= StateError('${error.filePath}: ${error.exception}');
      });
      var input = inputs[context.contextRoot.root.path]!;
      await operation.run(context.currentSession, input);
    }
    await scheduler.waitForIdle();
    result.total = timer.elapsed;
    if (failure case var error?) {
      throw error;
    }
    result.collectTimings(scheduler.accumulatedPerformance);
    return result;
  } finally {
    await collection.dispose();
  }
}

/// Discover canonical URIs and separate libraries from parts in a disposable
/// collection. getFile() populates file state, which would skew cold timings.
Future<Map<String, _Inputs>> _discover(
  List<String> paths,
  String sdkPath,
) async {
  var collection = AnalysisContextCollectionImpl(
    includedPaths: paths,
    sdkPath: sdkPath,
  );
  try {
    var inputs = <String, _Inputs>{};
    for (var context in collection.contexts) {
      var root = context.contextRoot;
      var input = _Inputs();
      inputs[root.root.path] = input;
      var parts = <String>[];
      var session = context.currentSession;
      var files = root.analyzedFiles().where((path) => path.endsWith('.dart'));
      for (var path in files.sorted()) {
        var file = session.getFile(path) as FileResult;
        if (file.isLibrary) {
          input.libraryUris.add(file.uri.toString());
          input.unitPaths.add(path);
        } else {
          parts.add(path);
        }
      }
      input.unitPaths.addAll(parts);
    }
    return inputs;
  } finally {
    await collection.dispose();
  }
}

void _printHeader(String label) {
  print('                               Coarse                   Fine');
  print(
    '${label.padRight(22)}        Cold        Warm        Cold        Warm',
  );
  print('-' * 70);
}

class _Inputs {
  final libraryUris = <String>[];
  final unitPaths = <String>[];
}

class _Measurements {
  final List<List<_Result>> _columns;

  new(this._columns);

  void printBreakdown() {
    printTime('Context', (r) => r.context);
    printTime('libraryCycle (self)', (r) => r.cycles);
    printTime('loadBundle', (r) => r.bundles);
    printTime('  probeLinkedBundle', (r) => r.probe);
    printTime('  link', (r) => r.link);
    printTime('  bundleReader', (r) => r.reader);
    printTime('LibraryAnalyzer', (r) => r.analysis);
    _printRow('Library analyses (#)', (r) => r.analyses);
    _printRow('Linked bundles (#)', (r) => r.linked);
    _printRow('Reused bundles (#)', (r) => r.reused);
  }

  void printTime(String label, Duration Function(_Result) read) {
    _printRow(
      label,
      (r) => read(r).inMicroseconds / Duration.microsecondsPerMillisecond,
    );
  }

  void _printRow(String label, num Function(_Result) read) {
    var row = StringBuffer(label.padRight(22));
    for (var runs in _columns) {
      row.write(runs.map(read).average.toStringAsFixed(1).padLeft(12));
    }
    print(row);
  }

  static Future<_Measurements> measure(
    Future<_Result> Function(MemoryByteStore store, bool withFineDependencies)
    run,
  ) async {
    var columns = <List<_Result>>[];
    for (var withFineDependencies in [false, true]) {
      var store = MemoryByteStore();
      columns.add([await run(store, withFineDependencies)]);
      var warm = <_Result>[];
      for (var i = 0; i < _warmRuns; i++) {
        var result = await run(store, withFineDependencies);
        if (result.reused == 0) {
          throw StateError('Warm analysis reused no linked bundles.');
        }
        warm.add(result);
      }
      columns.add(warm);
    }
    return _Measurements(columns);
  }
}

enum _Operation {
  libraryElement('Library element'),
  diagnostics('Diagnostics'),
  resolvedUnit('Resolved unit');

  final String label;

  new(this.label);

  Future<void> run(AnalysisSession session, _Inputs input) async {
    if (this == libraryElement) {
      for (var uri in input.libraryUris) {
        var result = await session.getLibraryByUri(uri);
        if (result is! LibraryElementResult) {
          throw StateError('$label for $uri returned ${result.runtimeType}');
        }
      }
      return;
    }

    // Queue defining units before parts. Resolving a library completes all
    // outstanding requests for its units. Discard each AST as it arrives.
    await Future.wait<void>(
      input.unitPaths.map((path) async {
        if (this == diagnostics) {
          var result = await session.getErrors(path);
          if (result is! ErrorsResult) {
            throw StateError('$label for $path returned ${result.runtimeType}');
          }
        } else {
          var result = await session.getResolvedUnit(path);
          if (result is! ResolvedUnitResult) {
            throw StateError('$label for $path returned ${result.runtimeType}');
          }
        }
      }),
    );
  }
}

class _Result {
  int analyses = 0;
  int linked = 0;
  int reused = 0;
  late Duration context;
  Duration cycles = Duration.zero;
  Duration bundles = Duration.zero;
  Duration probe = Duration.zero;
  Duration link = Duration.zero;
  Duration reader = Duration.zero;
  Duration analysis = Duration.zero;
  late Duration total;

  void collectTimings(OperationPerformance operation) {
    switch (operation.name) {
      case 'LibraryAnalyzer':
        analysis += operation.elapsed;
        analyses += operation.count;
      case 'libraryCycle':
        // Exclude fileState.refresh when a dependency is first discovered.
        cycles += operation.elapsedSelf;
      case 'loadBundle':
        bundles += operation.elapsed;
        probe +=
            operation.getChild('probeLinkedBundle')?.elapsed ?? Duration.zero;
        link += operation.getChild('link')?.elapsed ?? Duration.zero;
        reader += operation.getChild('bundleReader')?.elapsed ?? Duration.zero;
    }
    for (var child in operation.children) {
      collectTimings(child);
    }
  }
}
