// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import '../io_utils.dart';
import '../utils.dart';

/// `dart analyze` of packages of this repository, with an empty and with a
/// filled analysis cache.
///
/// ```
/// out/ReleaseX64/dart-sdk/bin/dart \
///   pkg/analysis_server/tool/benchmark_tools/single_benchmarks/dart_analyze_packages.dart
/// ```
///
/// Accepts `--dart=<path>` and `--json`. With `--baseline-dart=<path>`, the
/// `dart` of another SDK, also measures that SDK, and prints the changes.
///
/// See `SCENARIOS.md` in `tool/benchmark_tools/` for rationale and caveats.
Future<void> main(List<String> args) async {
  var unsupported = args.where((arg) => !_isSupportedArgument(arg));
  if (unsupported.isNotEmpty) {
    stderr.writeln('Unsupported arguments: ${unsupported.join(' ')}');
    stderr.writeln('Supported: --dart=<path> --baseline-dart=<path> --json');
    exitCode = 64;
    return;
  }

  var jsonOutput = args.contains('--json');
  var dart = _DartExecutable(extractDartParamOrDefault(args));
  var baselineDart = _extractBaselineDart(args);
  var repoDir = computeRepoDir();

  var results = <_Result>[];
  for (var scenario in _scenarios) {
    var result = await _runScenario(
      scenario,
      dart: dart,
      baselineDart: baselineDart,
      repoDir: repoDir,
    );
    results.add(result);
    if (!jsonOutput) {
      for (var MapEntry(key: mode, value: runs) in result.runs.entries) {
        print('${result.scenario} | $mode | ${_formatTimes(runs)}');
        if (result.baselineRuns case var baselineRuns?) {
          print(
            '${result.scenario} | $mode | baseline | '
            '${_formatTimes(baselineRuns[mode]!)}',
          );
        }
      }
    }
  }

  var commit = _git(repoDir, ['rev-parse', '--short=11', 'HEAD']);
  var isModified = _git(repoDir, ['status', '--porcelain']).isNotEmpty;

  if (jsonOutput) {
    print(
      const JsonEncoder.withIndent('  ').convert({
        'benchmark': 'dart_analyze_packages',
        'dart': dart,
        'baselineDart': ?baselineDart,
        'sourcesCommit': commit,
        'sourcesModified': isModified,
        'cachesDir': _cachesDir(repoDir).path,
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
  print('Sources: $commit${isModified ? ', with local changes' : ''}');
  print('Caches: ${_cachesDir(repoDir).path}');

  print('');
  print('| Scenario | Files | Lines | Nested configs | Issues |');
  print('|---|---:|---:|---:|---:|');
  for (var result in results) {
    var input = result.input;
    print(
      '| ${result.scenario} | ${input.files} | ${input.lines} | '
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
      print('| ${result.scenario} | $mode | ${cells.join(' | ')} |');
    }
  }
}

/// Fixed scenarios executed by this benchmark.
const _scenarios = [
  _Scenario(name: 'analyzer', packages: ['analyzer']),
  _Scenario(
    name: 'several_packages',
    packages: [
      'analysis_server',
      'analysis_server_client',
      'analyzer',
      'analyzer_cli',
      'analyzer_plugin',
      'analyzer_utilities',
      '_fe_analyzer_shared',
    ],
  ),
];

/// The 0.975 quantile of Student's t-distribution, for the 18 degrees of
/// freedom of the 10 warm runs of each SDK, see [_warmRounds].
const _studentQuantile = 2.101;

/// Number of rounds of warm runs against the cache of the last cold run.
///
/// A round has one run, or with a baseline two runs of each SDK.
const _warmRounds = 5;

/// The directory with the caches.
///
/// Not the temp directory of the system, which can be in memory.
Directory _cachesDir(String repoDir) => Directory('$repoDir/.dart_tool');

_Input _computeInput(String pkgDir, List<String> packages) {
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

  for (var package in packages) {
    visit(Directory('$pkgDir/$package'));
  }
  return _Input(
    files: files,
    lines: lines,
    nestedPackageConfigs: nestedPackageConfigs,
  );
}

_DartExecutable? _extractBaselineDart(List<String> args) {
  const prefix = '--baseline-dart=';
  for (var arg in args) {
    if (arg.startsWith(prefix)) {
      return _DartExecutable(arg.substring(prefix.length));
    }
  }
  return null;
}

String _formatTimes(List<_Run> runs) {
  return '[${runs.map((run) => run.milliseconds).join(', ')}] ms';
}

String _git(String repoDir, List<String> args) {
  var result = Process.runSync('git', args, workingDirectory: repoDir);
  if (result.exitCode != 0) {
    throw StateError('git ${args.join(' ')} failed: ${result.stderr}');
  }
  return (result.stdout as String).trim();
}

bool _isSupportedArgument(String arg) =>
    arg == '--json' ||
    arg.startsWith('--dart=') ||
    arg.startsWith('--baseline-dart=');

Future<_Result> _runScenario(
  _Scenario scenario, {
  required _DartExecutable dart,
  required _DartExecutable? baselineDart,
  required String repoDir,
}) async {
  var pkgDir = '$repoDir/pkg';
  var tmpDir = _cachesDir(repoDir).createTempSync('dart_analyze_');
  try {
    var measured = _Subject(dart, '${tmpDir.path}/cache');
    var baseline = baselineDart == null
        ? null
        : _Subject(baselineDart, '${tmpDir.path}/baseline_cache');

    // Both SDKs analyze the same `lib`, with the same path. The servers are
    // still their own.
    var sdkPath = baseline == null ? null : dart.sdkPath;

    Future<_Run> analyze(_Subject subject) {
      return subject.dart.analyze(
        scenario.packages,
        workingDirectory: pkgDir,
        cachePath: subject.cachePath,
        sdkPath: sdkPath,
        tmpDir: tmpDir,
      );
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
      scenario: scenario.name,
      packages: scenario.packages,
      input: _computeInput(pkgDir, scenario.packages),
      issues: issues.single,
      runs: measured.runs,
      baselineRuns: baseline?.runs,
    );
  } finally {
    tmpDir.deleteSync(recursive: true);
  }
}

/// The measured `dart`, which also runs the analysis server of its SDK.
class _DartExecutable {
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

  /// Runs `dart analyze` of [packages] in a new process.
  Future<_Run> analyze(
    List<String> packages, {
    required String workingDirectory,
    required String cachePath,
    required String? sdkPath,
    required Directory tmpDir,
  }) async {
    var perfFile = File('${tmpDir.path}/perf.txt');
    var timeFile = File('${tmpDir.path}/time.txt');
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
      ...packages,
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

    return _Run(
      milliseconds: stopwatch.elapsedMilliseconds,
      instructions: _hasPerf ? _parseInstructions(perfFile) : null,
      peakMemoryKiB: _hasTime ? int.parse(timeFile.readAsStringSync()) : null,
      issues: const LineSplitter()
          .convert(result.stdout as String)
          .where((line) => line.isNotEmpty)
          .length,
    );
  }

  Map<String, Object?> toJson() => {'path': path, 'version': version};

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

  /// The number of `package_config.json` files in the packages.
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

/// The runs of one scenario.
class _Result {
  final String scenario;
  final List<String> packages;
  final _Input input;
  final int issues;

  /// The runs for each state of the cache, `cold` and `warm`.
  final Map<String, List<_Run>> runs;

  /// The [runs] of the baseline SDK, or `null` if there is no baseline.
  final Map<String, List<_Run>>? baselineRuns;

  new({
    required this.scenario,
    required this.packages,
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
    'scenario': scenario,
    'packages': packages,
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

  new({
    required this.milliseconds,
    required this.instructions,
    required this.peakMemoryKiB,
    required this.issues,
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

class _Scenario {
  final String name;
  final List<String> packages;

  const new({required this.name, required this.packages});
}

/// An SDK that is measured in a scenario.
class _Subject {
  final _DartExecutable dart;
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
