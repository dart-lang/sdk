// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:path/path.dart' as p;

import 'io_utils.dart';
import 'utils.dart';

/// The 0.975 quantile of Student's t-distribution, for the 18 degrees of
/// freedom of the 10 warm runs of each SDK, see [_warmRounds].
const _studentQuantile = 2.101;

/// Number of rounds of warm runs against the cache of the last cold run.
///
/// A round has one run, or with a baseline two runs of each SDK.
const _warmRounds = 5;

/// Runs `dart analyze` for each of the [scenarios] that the [options] select,
/// cold and warm, and prints the results.
///
/// Prints why, and sets [exitCode], if the [options] select no scenario or an
/// unknown one, or a selected scenario has a path that does not exist.
///
/// Throws if any run reports an error: the analysis then does other work than
/// the scenario intends, for example because `package_config.json` files are
/// out of date.
Future<void> runDartAnalyzeBenchmark({
  required String name,
  required DartAnalyzeOptions options,
  required List<DartAnalyzeScenario> scenarios,
}) async {
  var selected = _selectScenarios(options, scenarios);
  if (selected == null) {
    return;
  }

  var dart = options.dart;
  var baselineDart = options.baselineDart;
  var cachesDir = _cachesDir();

  // Before the runs, so that a repository that Git cannot read fails fast,
  // and the report has the state that was measured.
  var repositories = [
    for (var path in {for (var scenario in selected) scenario.repository})
      _Repository.read(path),
  ];

  var results = <_Result>[];
  for (var scenario in selected) {
    var result = await _runScenario(
      scenario,
      dart: dart,
      baselineDart: baselineDart,
      cachesDir: cachesDir,
    );
    results.add(result);
    if (!options.json) {
      for (var MapEntry(key: mode, value: runs) in result.runs.entries) {
        print('${result.scenario.name} | $mode | ${_formatTimes(runs)}');
        if (result.baselineRuns case var baselineRuns?) {
          print(
            '${result.scenario.name} | $mode | baseline | '
            '${_formatTimes(baselineRuns[mode]!)}',
          );
        }
      }
    }
  }

  if (options.json) {
    print(
      const JsonEncoder.withIndent('  ').convert({
        'benchmark': name,
        'dart': dart,
        'baselineDart': ?baselineDart,
        'repositories': repositories,
        'cachesDir': cachesDir.path,
        'results': results,
      }),
    );
    return;
  }

  print('');
  if (baselineDart != null) {
    print('Baseline: ${baselineDart.path}, ${baselineDart.version}');
  }
  print('Measured: ${dart.path}, ${dart.version}');
  for (var repository in repositories) {
    print(
      'Repository: ${repository.path}, ${repository.commit}'
      '${repository.isModified ? ', with local changes' : ''}',
    );
  }
  print('Caches: ${cachesDir.path}');

  print('');
  print('| Scenario | Files | Lines | Nested configs | Issues |');
  print('|---|---:|---:|---:|---:|');
  for (var result in results) {
    var input = result.input;
    print(
      '| ${result.scenario.name} | ${input.files} | ${input.lines} | '
      '${input.nestedPackageConfigs} | ${result.issues} |',
    );
  }

  print('');
  var metrics = _Metric.values.map((metric) => metric.title);
  print('| Scenario | Mode | ${metrics.join(' | ')} |');
  print('|---|---|${'---:|' * metrics.length}');
  for (var result in results) {
    for (var mode in result.runs.keys) {
      var cells = [
        for (var metric in _Metric.values) result.formatMetric(metric, mode),
      ];
      print('| ${result.scenario.name} | $mode | ${cells.join(' | ')} |');
    }
  }
}

/// The directory with the caches, in the repository of this benchmark.
///
/// Not the temp directory of the system, which can be in memory.
Directory _cachesDir() => Directory(p.join(computeRepoDir(), '.dart_tool'));

_Input _computeInput(String repository, List<String> paths) {
  var files = 0;
  var lines = 0;
  var nestedPackageConfigs = 0;

  void visit(Directory directory) {
    for (var entity in directory.listSync(followLinks: false)) {
      var name = entity.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (entity is Directory) {
        if (name == '.dart_tool') {
          var config = File.fromUri(entity.uri.resolve('package_config.json'));
          if (config.existsSync()) {
            nestedPackageConfigs++;
          }
        } else if (!name.startsWith('.')) {
          visit(entity);
        }
      } else if (entity is File && name.endsWith('.dart')) {
        files++;
        lines += const LineSplitter()
            .convert(entity.readAsStringSync(encoding: latin1))
            .length;
      }
    }
  }

  for (var path in paths) {
    visit(Directory(p.join(repository, path)));
  }
  return _Input(
    files: files,
    lines: lines,
    nestedPackageConfigs: nestedPackageConfigs,
  );
}

String _formatTimes(List<_Run> runs) {
  return '[${runs.map((run) => run.milliseconds).join(', ')}] ms';
}

String _git(String repoDir, List<String> args) {
  var result = Process.runSync('git', args, workingDirectory: repoDir);
  if (result.exitCode != 0) {
    throw StateError(
      'git ${args.join(' ')} in $repoDir failed: ${result.stderr}',
    );
  }
  return (result.stdout as String).trim();
}

Future<_Result> _runScenario(
  DartAnalyzeScenario scenario, {
  required DartExecutable dart,
  required DartExecutable? baselineDart,
  required Directory cachesDir,
}) async {
  var tmpDir = cachesDir.createTempSync('dart_analyze_');
  try {
    var measured = _Subject(dart, p.join(tmpDir.path, 'cache'));
    var baseline = baselineDart == null
        ? null
        : _Subject(baselineDart, p.join(tmpDir.path, 'baseline_cache'));

    // Both SDKs analyze the same `lib`, with the same path. The servers are
    // still their own.
    var sdkPath = baseline == null ? null : dart.sdkPath;

    Future<_Run> analyze(_Subject subject) async {
      var run = await subject.dart._analyze(
        scenario.paths,
        workingDirectory: scenario.repository,
        cachePath: subject.cachePath,
        sdkPath: sdkPath,
        tmpDir: tmpDir,
      );
      if (run.errors.isNotEmpty) {
        throw StateError(
          '${scenario.name}: dart analyze reported ${run.errors.length} '
          'errors, so it does other work than the scenario intends. Are the '
          'package configs up to date?\n'
          '${run.errors.take(10).join('\n')}',
        );
      }
      return run;
    }

    // With this order, a steady change of the speed of the machine affects
    // both SDKs equally. Repeating it for the warm runs also spreads short
    // disturbances over both.
    var order = baseline == null
        ? [measured]
        : [baseline, measured, measured, baseline];

    for (var subject in order) {
      subject.deleteCache();
      subject.cold.add(await analyze(subject));
      subject.checkCache();
    }
    for (var i = 0; i < _warmRounds; i++) {
      for (var subject in order) {
        subject.warm.add(await analyze(subject));
      }
    }

    var issues = {
      for (var subject in order)
        for (var run in subject.runs.values.expand((runs) => runs)) run.issues,
    };
    if (issues.length != 1) {
      throw StateError(
        'The runs reported different numbers of issues: $issues.',
      );
    }

    return _Result(
      scenario: scenario,
      input: _computeInput(scenario.repository, scenario.paths),
      issues: issues.single,
      runs: measured.runs,
      baselineRuns: baseline?.runs,
    );
  } finally {
    tmpDir.deleteSync(recursive: true);
  }
}

/// Returns the [scenarios] that the [options] select, or `null` after printing
/// why they cannot run.
List<DartAnalyzeScenario>? _selectScenarios(
  DartAnalyzeOptions options,
  List<DartAnalyzeScenario> scenarios,
) {
  var names = options.scenarioNames;
  var selected = names == null
      ? scenarios
      : scenarios.where((scenario) => names.contains(scenario.name)).toList();

  var errors = <String>[];
  if (names != null) {
    var unknown = names.where((n) => !scenarios.any((s) => s.name == n));
    if (unknown.isNotEmpty) {
      errors.add('Unknown scenario names: ${unknown.join(', ')}');
    } else if (selected.isEmpty) {
      errors.add('No scenario is selected.');
    }
  }
  for (var scenario in selected) {
    var notFound = scenario._pathsNotFound;
    if (notFound.isNotEmpty) {
      errors.add('Not found, for ${scenario.name}: ${notFound.join(' ')}');
    }
  }

  if (errors.isNotEmpty) {
    errors.forEach(stderr.writeln);
    stderr.writeln(
      'Scenarios: ${scenarios.map((scenario) => scenario.name).join(', ')}',
    );
    exitCode = 64;
    return null;
  }
  return selected;
}

/// The options that every `dart analyze` benchmark accepts, and the values of
/// the options of a specific benchmark.
class DartAnalyzeOptions {
  /// The measured `dart`.
  final DartExecutable dart;

  /// The `dart` of another SDK, to compare with, or `null` to measure only
  /// [dart].
  final DartExecutable? baselineDart;

  /// Whether to print the results as JSON.
  final bool json;

  /// The names of the scenarios to run, from `--scenario-names`, or `null` to
  /// run all of them.
  final List<String>? scenarioNames;

  /// The values of the specific options, by their names, such as
  /// `--flutter-repository`.
  final Map<String, String> specific;

  new({
    required this.dart,
    required this.baselineDart,
    required this.json,
    required this.scenarioNames,
    required this.specific,
  });

  /// Parses [args], with the required [specificOptions], such as
  /// `--flutter-repository`, each with an absolute normalized path.
  ///
  /// Returns `null`, prints the usage, and sets [exitCode] if [args] are not
  /// valid.
  static DartAnalyzeOptions? parse(
    List<String> args, {
    List<String> specificOptions = const [],
  }) {
    String? baselineDart;
    List<String>? scenarioNames;
    var specific = <String, String>{};
    var unsupported = <String>[];
    for (var arg in args) {
      if (arg == '--json' || arg.startsWith('--dart=')) {
        continue;
      }
      if (arg.startsWith('--baseline-dart=')) {
        baselineDart = arg.substring('--baseline-dart='.length);
        continue;
      }
      if (arg.startsWith('--scenario-names=')) {
        scenarioNames = arg
            .substring('--scenario-names='.length)
            .split(',')
            .where((name) => name.isNotEmpty)
            .toList();
        continue;
      }
      var name = specificOptions.where((o) => arg.startsWith('$o=')).toList();
      if (name.length == 1) {
        specific[name.single] = arg.substring(name.single.length + 1);
        continue;
      }
      unsupported.add(arg);
    }

    var missing = specificOptions.where((o) => !specific.containsKey(o));
    // Recorded commands must mean the same in any working directory.
    var notAbsolute = [
      for (var MapEntry(key: option, :value) in specific.entries)
        if (!p.isAbsolute(value) || p.normalize(value) != value)
          '$option=$value',
    ];
    var errors = [
      if (unsupported.isNotEmpty)
        'Unsupported arguments: ${unsupported.join(' ')}',
      if (missing.isNotEmpty) 'Missing arguments: ${missing.join(' ')}',
      if (notAbsolute.isNotEmpty)
        'Only absolute normalized paths are supported: '
            '${notAbsolute.join(' ')}',
    ];
    if (errors.isNotEmpty) {
      errors.forEach(stderr.writeln);
      var supported = [
        '--scenario-names=<names>',
        for (var option in specificOptions) '$option=<path>',
        '--dart=<path>',
        '--baseline-dart=<path>',
        '--json',
      ];
      stderr.writeln('Supported: ${supported.join(' ')}');
      exitCode = 64;
      return null;
    }

    return DartAnalyzeOptions(
      dart: DartExecutable(extractDartParamOrDefault(args)),
      baselineDart: baselineDart == null ? null : DartExecutable(baselineDart),
      json: args.contains('--json'),
      scenarioNames: scenarioNames,
      specific: specific,
    );
  }
}

/// The paths that one `dart analyze` process analyzes.
class DartAnalyzeScenario {
  final String name;

  /// The absolute path of the Git repository with the [paths].
  ///
  /// `dart analyze` runs in it, and the report prints its commit.
  final String repository;

  /// The analyzed paths, relative to [repository].
  final List<String> paths;

  new({required this.name, required this.repository, required this.paths});

  /// The [repository] if it does not exist, or the [paths] that do not exist.
  List<String> get _pathsNotFound {
    if (!Directory(repository).existsSync()) {
      return [repository];
    }
    return [
      for (var path in paths.map((path) => p.join(repository, path)))
        if (FileSystemEntity.typeSync(path) == FileSystemEntityType.notFound)
          path,
    ];
  }
}

/// The measured `dart`, which also runs the analysis server of its SDK.
class DartExecutable {
  static const _timePath = '/usr/bin/time';

  final String path;

  /// The output of `dart --version`.
  late final String version = () {
    var result = Process.runSync(path, ['--version']);
    if (result.exitCode != 0) {
      throw StateError('$path --version failed: ${result.stderr}');
    }
    return (result.stdout as String).trim();
  }();

  /// Whether instructions can be counted with `perf`, only on Linux.
  late final bool _hasPerf = _canRunOnLinux([
    'perf',
    'stat',
    '-e',
    'instructions:u',
    'true',
  ]);

  /// Whether peak memory can be measured with GNU `time`, only on Linux.
  late final bool _hasTime = _canRunOnLinux([
    _timePath,
    '-q',
    '-f',
    '%M',
    'true',
  ]);

  new(String path) : path = File(path).absolute.path;

  /// The directory of the SDK that the executable belongs to.
  String get sdkPath =>
      File(File(path).resolveSymbolicLinksSync()).parent.parent.path;

  Map<String, Object?> toJson() => {'path': path, 'version': version};

  /// Runs `dart analyze` of [paths] in a new process.
  Future<_Run> _analyze(
    List<String> paths, {
    required String workingDirectory,
    required String cachePath,
    required String? sdkPath,
    required Directory tmpDir,
  }) async {
    var perfFile = File(p.join(tmpDir.path, 'perf.txt'));
    var timeFile = File(p.join(tmpDir.path, 'time.txt'));
    var command = [
      if (_hasPerf) ...[
        'perf',
        'stat',
        '-x,',
        '-e',
        'instructions:u',
        '-o',
        perfFile.path,
      ],
      if (_hasTime) ...[_timePath, '-q', '-f', '%M', '-o', timeFile.path],
      path,
      'analyze',
      '--suppress-analytics',
      '--format=machine',
      '--cache=$cachePath',
      if (sdkPath != null) '--sdk-path=$sdkPath',
      ...paths,
    ];

    var stopwatch = Stopwatch()..start();
    var result = await Process.run(
      command.first,
      command.sublist(1),
      workingDirectory: workingDirectory,
    );
    stopwatch.stop();

    // The codes from 1 to 3 report issues of different severities.
    if (result.exitCode < 0 || result.exitCode > 3) {
      throw StateError(
        'dart analyze exited with ${result.exitCode}:\n'
        '${result.stdout}\n${result.stderr}',
      );
    }

    var issues = const LineSplitter()
        .convert(result.stdout as String)
        .where((line) => line.isNotEmpty)
        .toList();
    return _Run(
      milliseconds: stopwatch.elapsedMilliseconds,
      instructions: _hasPerf ? _parseInstructions(perfFile) : null,
      peakMemoryKiB: _hasTime ? int.parse(timeFile.readAsStringSync()) : null,
      issues: issues.length,
      errors: issues.where((line) => line.startsWith('ERROR|')).toList(),
    );
  }

  static bool _canRunOnLinux(List<String> command) {
    if (!Platform.isLinux) {
      return false;
    }
    try {
      var result = Process.runSync(command.first, command.sublist(1));
      return result.exitCode == 0;
    } on ProcessException {
      return false;
    }
  }

  /// Returns the sum of the counters, of which there is more than one on
  /// processors with different kinds of cores.
  static int? _parseInstructions(File perfFile) {
    int? result;
    for (var line in perfFile.readAsLinesSync()) {
      if (line.contains('instructions')) {
        var value = int.tryParse(line.split(',').first);
        if (value != null) {
          result = (result ?? 0) + value;
        }
      }
    }
    return result;
  }
}

/// The sources that a scenario analyzes.
class _Input {
  final int files;
  final int lines;

  /// The number of `package_config.json` files in the analyzed paths.
  ///
  /// Each of them creates an analysis context. Some are not a part of the
  /// repository, and are created by `dart pub get`.
  final int nestedPackageConfigs;

  new({
    required this.files,
    required this.lines,
    required this.nestedPackageConfigs,
  });

  Map<String, Object?> toJson() => {
    'files': files,
    'lines': lines,
    'nestedPackageConfigs': nestedPackageConfigs,
  };
}

/// What is measured for each run.
enum _Metric {
  time('Time', 'ms', 1, 0, showsChange: true),
  instructions('Instructions', 'G', 1e9, 2, showsChange: true),
  peakMemory('Peak memory', 'MiB', 1024, 0, showsChange: false);

  final String title;
  final String unit;

  /// The number of the recorded units in [unit].
  final num scale;

  final int fractionDigits;

  /// Whether the change between the two SDKs is printed.
  ///
  /// Peak memory differs between invocations more than its range shows:
  /// comparing an SDK to itself gave warm changes from −1.2% to +1.2%, with
  /// ranges that did not include 0, and cold changes from −4.3% to +3.4%.
  final bool showsChange;

  new(
    this.title,
    this.unit,
    this.scale,
    this.fractionDigits, {
    required this.showsChange,
  });

  /// Returns the means, and if [showsChange], the change of the mean, with its
  /// 95% range.
  ///
  /// With only a few values, returns these values instead of the means, and
  /// the change without the range.
  String formatChange(_Sample? before, _Sample? after) {
    if (before == null || after == null) {
      return '';
    }
    var isSmall = before.isSmall || after.isSmall;
    var values = isSmall
        ? '${_formatAll(before)} → ${_formatAll(after)} $unit'
        : '${_format(before.mean)} → ${_format(after.mean)} $unit';
    if (!showsChange) {
      return values;
    }
    var percent = _formatPercent((after.mean / before.mean - 1) * 100);
    if (isSmall) {
      return '$values ($percent)';
    }
    var range = before.differenceRange(after);
    var rangeText = (range / before.mean * 100).toStringAsFixed(1);
    return '$values ($percent ± $rangeText)';
  }

  /// Returns the mean, and the standard deviation of the runs.
  ///
  /// With only a few values, returns these values.
  String formatSample(_Sample? sample) {
    if (sample == null) {
      return '';
    }
    if (sample.isSmall) {
      return '${_formatAll(sample)} $unit';
    }
    var deviation = _format(math.sqrt(sample.variance));
    return '${_format(sample.mean)} ± $deviation $unit';
  }

  /// Returns the values of the [runs], or `null` if any is not measured.
  _Sample? sample(List<_Run> runs) {
    var values = runs.map(_value).nonNulls.toList();
    return values.length == runs.length ? _Sample(values) : null;
  }

  String _format(num value) => (value / scale).toStringAsFixed(fractionDigits);

  String _formatAll(_Sample sample) => sample.values.map(_format).join(', ');

  int? _value(_Run run) => switch (this) {
    time => run.milliseconds,
    instructions => run.instructions,
    peakMemory => run.peakMemoryKiB,
  };

  static String _formatPercent(double percent) {
    var digits = percent.abs().toStringAsFixed(1);
    if (digits == '0.0') {
      return '0.0%';
    }
    return '${percent < 0 ? '−' : '+'}$digits%';
  }
}

/// A Git repository with analyzed paths.
class _Repository {
  final String path;
  final String commit;
  final bool isModified;

  new({required this.path, required this.commit, required this.isModified});

  Map<String, Object?> toJson() => {
    'path': path,
    'commit': commit,
    'modified': isModified,
  };

  static _Repository read(String path) {
    return _Repository(
      path: path,
      commit: _git(path, ['rev-parse', '--short=11', 'HEAD']),
      isModified: _git(path, ['status', '--porcelain']).isNotEmpty,
    );
  }
}

/// The runs of one scenario.
class _Result {
  final DartAnalyzeScenario scenario;
  final _Input input;
  final int issues;

  /// The runs for each state of the cache, `cold` and `warm`.
  final Map<String, List<_Run>> runs;

  /// The [runs] of the baseline SDK, or `null` if there is no baseline.
  final Map<String, List<_Run>>? baselineRuns;

  new({
    required this.scenario,
    required this.input,
    required this.issues,
    required this.runs,
    required this.baselineRuns,
  });

  /// Returns the change from the baseline, or without it the value.
  String formatMetric(_Metric metric, String mode) {
    var sample = metric.sample(runs[mode]!);
    if (baselineRuns case var baselineRuns?) {
      return metric.formatChange(metric.sample(baselineRuns[mode]!), sample);
    }
    return metric.formatSample(sample);
  }

  Map<String, Object?> toJson() => {
    'scenario': scenario.name,
    'repository': scenario.repository,
    'paths': scenario.paths,
    'input': input,
    'issues': issues,
    'runs': runs,
    'baselineRuns': ?baselineRuns,
  };
}

/// The result of one `dart analyze` process.
class _Run {
  final int milliseconds;

  /// The user-space instructions of the process and its children, or `null`
  /// if they cannot be counted.
  final int? instructions;

  /// The peak resident memory of the largest process, or `null` if it cannot
  /// be measured.
  final int? peakMemoryKiB;

  final int issues;

  /// The reported issues with the severity `ERROR`, in the machine format.
  final List<String> errors;

  new({
    required this.milliseconds,
    required this.instructions,
    required this.peakMemoryKiB,
    required this.issues,
    required this.errors,
  });

  Map<String, Object?> toJson() => {
    'ms': milliseconds,
    'instructions': instructions,
    'peakMemoryKiB': peakMemoryKiB,
  };
}

/// Values of one metric in several runs.
class _Sample {
  final List<int> values;

  new(this.values);

  /// Whether there are too few values to estimate their spread.
  bool get isSmall => values.length < 5;

  double get mean => values.reduce((a, b) => a + b) / values.length;

  /// The unbiased variance.
  double get variance => _squaredDeviations / (values.length - 1);

  double get _squaredDeviations {
    var mean = this.mean;
    return values.fold(0, (sum, value) => sum + math.pow(value - mean, 2));
  }

  /// Returns the half-width of the 95% confidence interval of the difference
  /// of the means.
  ///
  /// Assumes that the values are independent, and that the samples have the
  /// same variance.
  double differenceRange(_Sample other) {
    var n1 = values.length;
    var n2 = other.values.length;
    assert(n1 == 2 * _warmRounds && n2 == 2 * _warmRounds);
    var variance =
        (_squaredDeviations + other._squaredDeviations) / (n1 + n2 - 2);
    return _studentQuantile * math.sqrt(variance * (1 / n1 + 1 / n2));
  }
}

/// An SDK that is measured in a scenario.
class _Subject {
  final DartExecutable dart;
  final String cachePath;
  final List<_Run> cold = [];
  final List<_Run> warm = [];

  new(this.dart, this.cachePath);

  Map<String, List<_Run>> get runs => {'cold': cold, 'warm': warm};

  /// Throws if the server did not write the cache, so it would not read it.
  void checkCache() {
    var directory = Directory(cachePath);
    var isFilled =
        directory.existsSync() &&
        directory
            .listSync(recursive: true)
            .whereType<File>()
            .any((file) => file.lengthSync() != 0);
    if (!isFilled) {
      throw StateError('No cache was written to $cachePath.');
    }
  }

  void deleteCache() {
    var directory = Directory(cachePath);
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  }
}
