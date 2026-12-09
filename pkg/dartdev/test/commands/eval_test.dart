// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:args/command_runner.dart';
import 'package:cli_util/cli_logging.dart' as cli_logging;
import 'package:dartdev/dartdev.dart';
import 'package:dartdev/src/commands/run.dart';
import 'package:dartdev/src/core.dart';
import 'package:dartdev/src/eval_packages.dart';
import 'package:dartdev/src/utils.dart';
import 'package:dartdev/src/vm_interop_handler.dart';
import 'package:path/path.dart' as path;
import 'package:test/test.dart';

import '../utils.dart';

void main() {
  group('eval option parsing', () {
    test(
      'globalDartdevOptionsParser does not include -e, -P / --package-constraint, or --offline',
      () {
        final parser = globalDartdevOptionsParser();
        expect(parser.options.containsKey(evalOption), isFalse);
        expect(parser.options.containsKey(packageConstraintOption), isFalse);
        expect(parser.options.containsKey(offlineOption), isFalse);
        expect(parser.options.containsKey('package'), isFalse);
        expect(parser.options.containsKey('with'), isFalse);
      },
    );

    test(
      'RunCommand argParser includes -e, -P / --package-constraint, --offline',
      () {
        final runCmd = RunCommand();
        expect(runCmd.argParser.options.containsKey(evalOption), isTrue);
        expect(runCmd.argParser.options[evalOption]?.abbr, equals('e'));
        expect(
          runCmd.argParser.options.containsKey(packageConstraintOption),
          isTrue,
        );
        expect(
          runCmd.argParser.options[packageConstraintOption]?.abbr,
          equals('P'),
        );
        expect(runCmd.argParser.options.containsKey(offlineOption), isTrue);
        expect(runCmd.argParser.options.containsKey('package'), isFalse);
        expect(runCmd.argParser.options.containsKey('with'), isFalse);
      },
    );

    test(
      'RunCommand argParser accepts VM options after -P and -e while preserving script args',
      () {
        final runCmd = RunCommand();
        final parsed = runCmd.argParser.parse(const [
          '-P',
          'path',
          '--enable-asserts',
          '-e',
          'void main(List<String> args) { assert(args.isNotEmpty); }',
          '--define=foo=bar',
          'script_arg',
          '--script-flag',
        ]);
        expect(parsed.multiOption(packageConstraintOption), equals(['path']));
        expect(parsed.flag('enable-asserts'), isTrue);
        expect(parsed.multiOption('define'), equals(['foo=bar']));
        expect(
          parsed.option(evalOption),
          equals('void main(List<String> args) { assert(args.isNotEmpty); }'),
        );
        expect(parsed.rest, equals(['script_arg', '--script-flag']));
      },
    );

    test('RunCommand argParser parses -e, -P, --offline, and arguments', () {
      final runCmd = RunCommand();
      final results = runCmd.argParser.parse(const [
        '-P',
        'http',
        '--offline',
        '-e',
        'void main() {}',
        'arg1',
        'arg2',
      ]);
      expect(results.wasParsed(evalOption), isTrue);
      expect(results.option(evalOption), equals('void main() {}'));
      expect(results.wasParsed(packageConstraintOption), isTrue);
      expect(
        results.multiOption(packageConstraintOption),
        equals(const ['http']),
      );
      expect(results.wasParsed(offlineOption), isTrue);
      expect(results.flag(offlineOption), isTrue);
      expect(results.rest, equals(const ['arg1', 'arg2']));
    });
  });

  group('PackageUriExtension', () {
    test('isPackage correctly identifies valid package URIs', () {
      expect(Uri.parse('package:http/http.dart').isPackage, isTrue);
      expect(Uri.parse('package:path').isPackage, isTrue);
      expect(Uri.parse('package:').isPackage, isFalse);
      expect(Uri.parse('package:/').isPackage, isFalse);
      expect(Uri.parse('dart:io').isPackage, isFalse);
      expect(Uri.parse('file:///foo/bar.dart').isPackage, isFalse);
      expect(Uri.parse('https://example.com').isPackage, isFalse);
    });

    test('packageName extracts package name from package URIs', () {
      expect(
        Uri.parse('package:http/http.dart').packageName,
        equals('http'),
      );
      expect(
        Uri.parse('package:path').packageName,
        equals('path'),
      );
      expect(Uri.parse('package:').packageName, isNull);
      expect(Uri.parse('package:/').packageName, isNull);
      expect(Uri.parse('dart:io').packageName, isNull);
      expect(Uri.parse('file:///foo/bar.dart').packageName, isNull);
    });
  });

  group('EvalPackageResolver AST import extraction', () {
    test('extracts package imports using Dart AST parser', () {
      const code = '''
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' show join;

// import 'package:commented_out/commented_out.dart';
/*
import 'package:block_commented/block.dart';
*/

void main() {
  const fakeImport = "import 'package:in_string/in_string.dart'";
  print(fakeImport);
}
''';
      final imports = EvalPackageResolver.extractPackageImports(code);
      expect(imports, equals(const {'http', 'path'}));
    });
  });

  group('EvalPackageResolver.hasMainEntrypoint', () {
    const validSnippets = <String, String>{
      'void main block': 'void main() { print(1); }',
      'untyped main arrow': 'main() => print(1);',
      'async main with args':
          'Future<void> main(List<String> args) async { print(args); }',
      'syntax error inside main body': 'void main() { print(1) }',
      'syntax error before main': "import 'dart:io'\nvoid main() {}",
    };

    for (final MapEntry(:key, :value) in validSnippets.entries) {
      test('returns true for $key', () {
        expect(EvalPackageResolver.hasMainEntrypoint(value), isTrue);
      });
    }

    const invalidSnippets = <String, String>{
      'bare call expression': 'print(1)',
      'bare call statement': 'print(1);',
      'arithmetic expression': '1 + 1',
      'import followed by statement': "import 'dart:math'; print(sqrt(2));",
      'variable and statement': 'var x = 1; print(x);',
      'other top-level function': 'void foo() { print(1); }',
      'static class method named main': 'class A { static void main() {} }',
      'top-level getter named main': 'int get main => 1;',
      'top-level setter named main': 'set main(int value) {}',
      'top-level variable named main': 'final main = () => print(1);',
      're-exported main': "export 'package:foo/main.dart';",
      'part directive': "part 'main_part.dart';",
      'whitespace only': '   \n\t  ',
    };

    for (final MapEntry(:key, :value) in invalidSnippets.entries) {
      test('returns false for $key', () {
        expect(EvalPackageResolver.hasMainEntrypoint(value), isFalse);
      });
    }
  });

  group('EvalPackageResolver package config resolution', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('dartdev_eval_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('throws StateError when localPackageConfig does not exist', () async {
      final nonexistent = path.join(tempDir.path, 'missing_config.json');
      await expectLater(
        EvalPackageResolver.resolvePackageConfig(
          'import "package:foo/foo.dart"; void main() {}',
          localPackageConfig: nonexistent,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('Specified package configuration file does not exist'),
          ),
        ),
      );
    });

    test(
      'throws StateError when localPackageConfig has invalid JSON',
      () async {
        final invalidFile = File(path.join(tempDir.path, 'bad_config.json'))
          ..writeAsStringSync('{ malformed json');
        await expectLater(
          EvalPackageResolver.resolvePackageConfig(
            'import "package:foo/foo.dart"; void main() {}',
            localPackageConfig: invalidFile.path,
          ),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('Failed to parse package configuration file'),
            ),
          ),
        );
      },
    );

    test(
      'reuses localPackageConfig when no explicit constraints and packages present',
      () async {
        final configFile = File(path.join(tempDir.path, 'valid_config.json'))
          ..writeAsStringSync(
            jsonEncode({
              'configVersion': 2,
              'packages': [
                {'name': 'http', 'rootUri': 'file:///mock/http'},
              ],
            }),
          );

        final result = await EvalPackageResolver.resolvePackageConfig(
          'import "package:http/http.dart"; void main() {}',
          localPackageConfig: configFile.path,
        );

        expect(result, equals(configFile.path));
      },
    );

    test(
      'resolves ephemeral pub get on pre-release SDKs using -0 version suffix',
      () async {
        final mockPkgDir = Directory(path.join(tempDir.path, 'mock_pkg'))
          ..createSync(recursive: true);
        File(path.join(mockPkgDir.path, 'pubspec.yaml')).writeAsStringSync('''
name: mock_pkg
version: 1.0.0
environment:
  sdk: '>=3.0.0 <4.0.0'
''');
        Directory(path.join(mockPkgDir.path, 'lib')).createSync();
        File(
          path.join(mockPkgDir.path, 'lib', 'mock_pkg.dart'),
        ).writeAsStringSync('final int meaning = 42;\n');

        final result = await EvalPackageResolver.resolvePackageConfig(
          'import "package:mock_pkg/mock_pkg.dart"; void main() {}',
          packageConstraints: [
            'mock_pkg: {path: "${mockPkgDir.path.replaceAll(r'\', '/')}"}',
          ],
          offline: true,
        );

        expect(result, isNotNull);
        expect(File(result!).existsSync(), isTrue);
        final generatedPubspec = File(
          path.join(File(result).parent.parent.path, 'pubspec.yaml'),
        ).readAsStringSync();
        expect(generatedPubspec, contains(RegExp(r'sdk: "\^\d+\.\d+\.\d+-0"')));
      },
    );
  });

  group('RunCommand.runEval execution', () {
    late ReceivePort receivePort;
    late StreamController<List<Object?>> vmInteropEvents;

    setUp(() {
      vmInteropEvents = StreamController<List<Object?>>();
      receivePort = ReceivePort()
        ..listen((msg) {
          if (msg is List) {
            vmInteropEvents.add(msg);
          }
        });
      VmInteropHandler.initialize(receivePort.sendPort);
    });

    tearDown(() {
      receivePort.close();
      vmInteropEvents.close();
      VmInteropHandler.initialize(null);
    });

    test(
      'runEval invokes VmInteropHandler with data URI and useExecProcess',
      () async {
        const code = 'void main(List<String> args) { print("hello"); }';
        final runCmd = RunCommand();
        final args = runCmd.argParser.parse(
          const ['-e', code, 'arg1', 'arg2'],
        );

        final exitCode = await runCmd.runEval(args);
        expect(exitCode, equals(0));

        final message = await vmInteropEvents.stream.first;
        expect(message[0], equals(2));
        final scriptUri = Uri.parse(message[1] as String);
        expect(scriptUri.scheme, equals('data'));
        expect(scriptUri.data?.mimeType, equals(dartMimeType));
        expect(scriptUri.data?.contentAsString(encoding: utf8), equals(code));
        expect(message[5], equals(const ['arg1', 'arg2']));
      },
    );

    test(
      'runEval preserves multiline code verbatim without modification',
      () async {
        const multilineCode = '''
import 'dart:math';

class Calculator {
  int add(int a, int b) => a + b;
}

void main(List<String> args) {
  final calc = Calculator();
  print(calc.add(2, 3));
}
''';
        final runCmd = RunCommand();
        final args = runCmd.argParser.parse(const ['-e', multilineCode]);

        final exitCode = await runCmd.runEval(args);
        expect(exitCode, equals(0));

        final message = await vmInteropEvents.stream.first;
        expect(message[0], equals(2));
        final scriptUri = Uri.parse(message[1] as String);
        expect(scriptUri.scheme, equals('data'));
        expect(
          scriptUri.data?.contentAsString(encoding: utf8),
          equals(multilineCode),
        );
      },
    );

    test('runEval respects explicit --packages option', () async {
      const code = 'void main() {}';
      final runCmd = RunCommand();
      final args = runCmd.argParser.parse(const [
        '--packages=/custom/path/package_config.json',
        '-e',
        code,
      ]);

      final exitCode = await runCmd.runEval(args);
      expect(exitCode, equals(0));

      final message = await vmInteropEvents.stream.first;
      expect(message[0], equals(2));
      expect(message[3], equals('/custom/path/package_config.json'));
    });

    test('runEval returns errorExitCode when code is empty', () async {
      final stderrBuffer = StringBuffer();
      final runCmd = RunCommand();
      final args = runCmd.argParser.parse(const ['-e', '']);

      final exitCode = await withLogger(
        _RecordingLogger(stderrBuffer),
        () => runCmd.runEval(args),
      );
      expect(exitCode, equals(RunCommand.errorExitCode));
      expect(
        stderrBuffer.toString(),
        contains("Example: dart run -e 'void main() { print(1); }'"),
      );
    });

    test(
      'runEval rejects snippets without main() with compilationErrorExitCode and example',
      () async {
        final stderrBuffer = StringBuffer();
        var vmInvoked = false;
        final sub = vmInteropEvents.stream.listen((_) => vmInvoked = true);
        addTearDown(sub.cancel);

        final runCmd = RunCommand();
        final args = runCmd.argParser.parse(const ['-e', 'print(1)']);

        final exitCode = await withLogger(
          _RecordingLogger(stderrBuffer),
          () => runCmd.runEval(args),
        );
        expect(exitCode, equals(RunCommand.compilationErrorExitCode));
        expect(
          stderrBuffer.toString(),
          allOf(
            contains(
              "'dart run -e' requires a Dart program with a 'main()' function.",
            ),
            contains("Example: dart run -e 'void main() { print(1); }'"),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(vmInvoked, isFalse);
      },
    );

    test(
      'runEval fails fast on missing main() before resolving package imports',
      () async {
        final stderrBuffer = StringBuffer();
        final runCmd = RunCommand();
        final args = runCmd.argParser.parse(const [
          '--offline',
          '-e',
          "import 'package:nonexistent_eval_pkg/foo.dart'; print(1);",
        ]);

        final exitCode = await withLogger(
          _RecordingLogger(stderrBuffer),
          () => runCmd.runEval(args),
        );
        expect(exitCode, equals(RunCommand.compilationErrorExitCode));
        expect(
          stderrBuffer.toString(),
          contains("requires a Dart program with a 'main()' function."),
        );
      },
    );
  });

  String evalHint(String option) =>
      'Did you mean "dart run $option \'void main() { ... }\'"?';

  String constraintHint(String option) =>
      'Did you mean "dart run $option <package-spec> -e \'void main() { ... }\'"?';

  group('DartdevRunner top-level eval option rejection', () {
    const suppressAnalytics = '--suppress-analytics';
    const sampleCode = 'void main() { print(1); }';

    void expectRunOptionHint(
      String description,
      List<String> args,
      String expectedHint, {
      List<String> vmArgs = const <String>[],
    }) {
      test(
        '$description throws UsageException pointing to $expectedHint',
        () async {
          final runner = DartdevRunner(args, vmArgs: vmArgs);
          await expectLater(
            runner.run(args),
            throwsA(
              isA<UsageException>().having(
                (e) => e.toString(),
                'toString()',
                contains(expectedHint),
              ),
            ),
          );
        },
      );
    }

    expectRunOptionHint(
      'raw dart -e',
      const [suppressAnalytics, '-e', sampleCode],
      evalHint('-e'),
    );
    expectRunOptionHint(
      'raw dart -e<code> (attached)',
      const [suppressAnalytics, '-e$sampleCode'],
      evalHint('-e'),
    );
    expectRunOptionHint(
      'raw dart --eval',
      const [suppressAnalytics, '--$evalOption', sampleCode],
      evalHint('--$evalOption'),
    );
    expectRunOptionHint(
      'raw dart --eval=<code>',
      const [suppressAnalytics, '--$evalOption=$sampleCode'],
      evalHint('--$evalOption'),
    );
    expectRunOptionHint(
      'raw dart -P <pkg>',
      const [suppressAnalytics, '-P', 'path'],
      constraintHint('-P'),
    );
    expectRunOptionHint(
      'raw dart -P<pkg> (attached)',
      const [suppressAnalytics, '-Ppath'],
      constraintHint('-P'),
    );
    expectRunOptionHint(
      'raw dart --package-constraint <pkg>',
      const [suppressAnalytics, '--$packageConstraintOption', 'path'],
      constraintHint('--$packageConstraintOption'),
    );
    expectRunOptionHint(
      'raw dart --package-constraint=<pkg>',
      const [suppressAnalytics, '--$packageConstraintOption=path'],
      constraintHint('--$packageConstraintOption'),
    );
    expectRunOptionHint(
      'dart --eval via vmArgs (space-separated)',
      const [sampleCode],
      evalHint('--$evalOption'),
      vmArgs: const ['--$evalOption'],
    );
    expectRunOptionHint(
      'dart --eval=<code> with trailing arg via vmArgs',
      const ['extra_arg'],
      evalHint('--$evalOption'),
      vmArgs: const ['--$evalOption=$sampleCode'],
    );
    expectRunOptionHint(
      'dart --package-constraint via vmArgs (space-separated)',
      const ['path'],
      constraintHint('--$packageConstraintOption'),
      vmArgs: const ['--$packageConstraintOption'],
    );

    test('unrelated unknown global option does not suggest dart run', () async {
      const args = [suppressAnalytics, '-x'];
      final runner = DartdevRunner(args);
      await expectLater(
        runner.run(args),
        throwsA(
          isA<UsageException>().having(
            (e) => e.toString(),
            'toString()',
            allOf(isNot(contains('dart run')), contains('Usage: dart')),
          ),
        ),
      );
    });

    test('unknown -e on a subcommand does not suggest dart run -e', () async {
      const args = [suppressAnalytics, 'analyze', '-e'];
      final runner = DartdevRunner(args);
      await expectLater(
        runner.run(args),
        throwsA(
          isA<UsageException>().having(
            (e) => e.toString(),
            'toString()',
            isNot(contains('dart run -e')),
          ),
        ),
      );
    });
  });

  group('end-to-end process execution', () {
    const sampleCode = 'void main() {}';
    const samplePackage = 'path';
    final topLevelOptionCases = <(String, List<String>)>[
      (evalHint('-e'), ['-e', sampleCode]),
      (evalHint('--$evalOption'), ['--$evalOption', sampleCode]),
      (evalHint('--$evalOption'), ['--$evalOption=$sampleCode']),
      (constraintHint('-P'), ['-P', samplePackage]),
      (
        constraintHint('--$packageConstraintOption'),
        ['--$packageConstraintOption', samplePackage],
      ),
      (
        constraintHint('--$packageConstraintOption'),
        ['--$packageConstraintOption=$samplePackage'],
      ),
    ];

    for (final (expectedHint, args) in topLevelOptionCases) {
      test(
        'dart ${args.join(' ')} exits with usage exit code and prints hint',
        () async {
          final p = project();
          final result = await p.run(args);
          expect(
            result.exitCode,
            equals(DartdevRunner.usageExitCode),
            reason: 'stderr: ${result.stderr}',
          );
          expect(result.stderr, contains(expectedHint));
        },
      );
    }

    test(
      'dart run -e rejects bare expression without main() with helpful error',
      () async {
        final p = project();
        final result = await p.run(['run', '-e', 'print(1)']);
        expect(
          result.exitCode,
          equals(RunCommand.compilationErrorExitCode),
          reason: 'stderr: ${result.stderr}',
        );
        expect(
          result.stderr,
          allOf(
            contains(
              "'dart run -e' requires a Dart program with a 'main()' function.",
            ),
            contains("Example: dart run -e 'void main() { print(1); }'"),
          ),
        );
      },
    );

    test(
      'dart run -e succeeds from a directory with no pubspec.yaml or package_config.json',
      () async {
        final emptyDir = Directory.systemTemp.createTempSync('eval_no_pkg_');
        addTearDown(() {
          if (emptyDir.existsSync()) {
            emptyDir.deleteSync(recursive: true);
          }
        });
        final p = project();
        final result = await p.run(
          ['run', '-e', 'void main() { print("hello_outside_package"); }'],
          workingDir: emptyDir.path,
        );
        expect(result.exitCode, equals(0), reason: 'stderr: ${result.stderr}');
        expect(result.stdout, contains('hello_outside_package'));
      },
    );

    test(
      'dart run enables assertions when --enable-asserts follows -e',
      () async {
        final p = project();
        final resultAfterE = await p.run([
          'run',
          '-e',
          'void main() { assert(false, "boom_after_e"); }',
          '--enable-asserts',
        ]);
        expect(resultAfterE.exitCode, isNot(equals(0)));
        expect(resultAfterE.stderr, contains('boom_after_e'));
      },
    );

    test(
      'dart run -e passes flags after -- separator to script args instead of VM',
      () async {
        final p = project();
        final result = await p.run([
          'run',
          '-e',
          r'void main(List<String> args) { assert(false); print("args=$args"); }',
          '--',
          '--enable-asserts',
        ]);
        expect(result.exitCode, equals(0), reason: 'stderr: ${result.stderr}');
        expect(result.stdout, contains('args=[--enable-asserts]'));
      },
    );
  }, timeout: longTimeout);
}

final class _RecordingLogger implements cli_logging.Logger {
  final StringSink _stderrSink;

  _RecordingLogger(this._stderrSink);

  @override
  bool get isVerbose => false;

  @override
  cli_logging.Ansi get ansi => cli_logging.Ansi(false);

  @override
  void stdout(String message) {}

  @override
  void stderr(String message) {
    _stderrSink.writeln(message);
  }

  @override
  void trace(String message) {}

  @override
  void write(String message) {}

  @override
  void writeCharCode(int charCode) {}

  @override
  cli_logging.Progress progress(String message) => _NoopProgress();

  @override
  void flush() {}
}

final class _NoopProgress implements cli_logging.Progress {
  @override
  String get message => '';

  @override
  Duration get elapsed => Duration.zero;

  @override
  void cancel() {}

  @override
  void finish({String? message, bool showTiming = false}) {}
}
