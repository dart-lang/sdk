// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// ignore_for_file: unnecessary_string_escapes

import 'dart:convert';
import 'dart:io';

import 'package:expect/expect.dart';
import 'package:status_file/expectation.dart';
import 'package:test_runner/src/command.dart';
import 'package:test_runner/src/fuchsia.dart';
import 'package:test_runner/src/path.dart';
import 'package:test_runner/src/repository.dart';
import 'package:test_runner/src/test_case.dart';
import 'package:test_runner/src/test_file.dart';
import 'package:test_runner/src/test_suite.dart';

import 'utils.dart';

Future<void> main() async {
  testVmOptions();
  testVmOptionsStatusEntries();
  testParseVMUnitTestList();
  testAdbVMUnitTestCommand();
  testFuchsiaVMCommandOutput();
  await testFuchsiaEmulatorStopWithoutPublisher();
  await testFuchsiaVMTestSuite();
}

void testVmOptions() {
  // Note: The backslashes are to avoid the test_runner thinking these are
  // Requirements markers for this file itself.
  var testFiles = [
    createTestFile(source: "", path: "vm_no_options_test.dart"),
    createTestFile(
      source: "/\/ VMOptions=--a",
      path: "vm_one_option_test.dart",
    ),
    createTestFile(
      source: "/\/ VMOptions=--a --b\n/\/ VMOptions=--c",
      path: "vm_options_test.dart",
    ),
  ];

  expectTestCases([], testFiles, [
    "language/vm_no_options_test",
    "language/vm_one_option_test",
    "language/vm_options_test/0",
    "language/vm_options_test/1",
  ]);
}

void testVmOptionsStatusEntries() {
  // Status entries can name a single VMOptions variant, while entries for the
  // whole test apply to all of its variants.
  var testFiles = [
    createTestFile(
      source: "/\/ VMOptions=--a\n/\/ VMOptions=--b\n/\/ VMOptions=--c",
      path: "vm_options_test.dart",
    ),
    createTestFile(
      source: "/\/ VMOptions=--a\n/\/ VMOptions=--b",
      path: "vm_options_skipped_test.dart",
    ),
  ];

  var tempDir = Directory.systemTemp.createTempSync('test_suite_test');
  try {
    var statusFile = File('${tempDir.path}/language.status');
    statusFile.writeAsStringSync(
      'vm_options_test/1: Skip\n'
      'vm_options_skipped_test: Skip\n',
    );
    var statusFilePath = Path(
      statusFile.path,
    ).relativeTo(Repository.dir).toString();

    expectTestCases(
      [],
      testFiles,
      ["language/vm_options_test/0", "language/vm_options_test/2"],
      statusFilePaths: [statusFilePath],
    );
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}

void expectTestCases(
  List<String> options,
  List<TestFile> testFiles,
  List<String> expectedCaseNames, {
  String suite = "language",
  List<String> statusFilePaths = const [],
}) {
  var configuration = makeConfiguration(options, suite);
  var testSuite = makeTestSuite(
    configuration,
    testFiles,
    suite,
    statusFilePaths: statusFilePaths,
  );

  var testCaseNames = <String>[];
  testSuite.findTestCases((testCase) {
    testCaseNames.add(testCase.displayName);
  }, {});

  Expect.listEquals(expectedCaseNames, testCaseNames);
}

void testParseVMUnitTestList() {
  final standard = VMTestSuite.parseTestList(
    'GetRandomBytes Pass\n'
    'Fatal Crash\n\n',
  );
  Expect.equals(2, standard.length);
  Expect.equals('GetRandomBytes', standard[0].name);
  Expect.equals('Pass', standard[0].expectation);
  Expect.equals('Fatal', standard[1].name);
  Expect.equals('Crash', standard[1].expectation);

  final android = VMTestSuite.parseTestList(
    'GetRandomBytes Pass\r\n'
    'Fatal Crash\r\n'
    'AdbShellExitCode: 0\r\n',
    stripAdbMarker: true,
  );
  Expect.equals(2, android.length);
  Expect.equals('GetRandomBytes', android[0].name);
  Expect.equals('Fatal', android[1].name);

  Expect.isEmpty(
    VMTestSuite.parseTestList('AdbShellExitCode: 0\r\n', stripAdbMarker: true),
  );

  Expect.throwsFormatException(
    () => VMTestSuite.parseTestList('SingleTokenLine\n'),
  );
  Expect.throwsFormatException(
    () => VMTestSuite.parseTestList('WARNING: linker: stray stdout line\n'),
  );

  final fuchsia = VMTestSuite.parseTestList(
    "Running test 'fuchsia-pkg://fuchsia.com/dart_test#meta/run_vm_tests_test_component.cm'\n"
    '[RUNNING]\tmain\n'
    '[stdout - main]\n'
    'GetRandomBytes Pass\n'
    '[stdout - main]: Fatal Crash\n'
    '[PASSED]\tmain\n'
    '\n'
    '1 out of 1 tests passed...\n'
    'fuchsia-pkg://fuchsia.com/dart_test#meta/run_vm_tests_test_component.cm completed with result: PASSED\n',
    isFuchsia: true,
  );
  Expect.equals(2, fuchsia.length);
  Expect.equals('GetRandomBytes', fuchsia[0].name);
  Expect.equals('Pass', fuchsia[0].expectation);
  Expect.equals('Fatal', fuchsia[1].name);
  Expect.equals('Crash', fuchsia[1].expectation);
}

void testAdbVMUnitTestCommand() {
  final cmd1 = AdbVMUnitTestCommand('out/ReleaseAndroidX64C', [
    '--dfe=kernel_service.dill',
    '--android-log-to-stderr',
    'GetRandomBytes',
  ]);
  final cmd2 = AdbVMUnitTestCommand('out/ReleaseAndroidX64C', [
    '--dfe=kernel_service.dill',
    '--android-log-to-stderr',
    'GetRandomBytes',
  ]);
  final cmd3 = cmd1.indexedCopy(1);
  Expect.equals(cmd1, cmd2);
  Expect.equals(cmd1.hashCode, cmd2.hashCode);
  Expect.notEquals(cmd1, cmd3);

  final configuration = makeConfiguration([], 'vm');
  final testCase = TestCase(
    'vm/cc/Fail0',
    [cmd1],
    configuration,
    {Expectation.fail},
    TestFile.vmUnitTest(
      'Fail0',
      hasCompileError: false,
      hasRuntimeError: false,
      hasCrash: false,
    ),
  );

  Expect.equals(
    Expectation.pass,
    cmd1.createOutput(0, false, [], [], Duration.zero, false).result(testCase),
  );
  // run_vm_tests exits with 255 on EXPECT failure, which maps to Fail (not
  // RuntimeError).
  Expect.equals(
    Expectation.fail,
    cmd1
        .createOutput(255, false, [], [], Duration.zero, false)
        .result(testCase),
  );
  Expect.equals(
    Expectation.crash,
    cmd1.createOutput(-6, false, [], [], Duration.zero, false).result(testCase),
  );
  Expect.equals(
    Expectation.timeout,
    cmd1.createOutput(1, true, [], [], Duration.zero, false).result(testCase),
  );
  // A timed-out test with exit code 10 must report timeout rather than
  // aborting as an ADB infra failure.
  Expect.equals(
    Expectation.timeout,
    cmd1.createOutput(10, true, [], [], Duration.zero, false).result(testCase),
  );
}

void testFuchsiaVMCommandOutput() {
  final configuration = makeConfiguration(['--system=fuchsia'], 'vm');
  final cmd = VMCommand('./build/fuchsia/with_envs.py', [
    'run_executable_test.py',
  ], {});
  final testCase = TestCase(
    'vm/cc/GetRandomBytes',
    [cmd],
    configuration,
    {Expectation.pass},
    TestFile.vmUnitTest(
      'GetRandomBytes',
      hasCompileError: false,
      hasRuntimeError: false,
      hasCrash: false,
    ),
  );

  Expect.equals(
    Expectation.pass,
    cmd
        .createOutput(
          0,
          false,
          utf8.encode('completed with result: PASSED\n'),
          [],
          Duration.zero,
          false,
        )
        .result(testCase),
  );
  Expect.equals(
    Expectation.fail,
    cmd
        .createOutput(
          1,
          false,
          utf8.encode('completed with result: FAILED\n'),
          [],
          Duration.zero,
          false,
        )
        .result(testCase),
  );
  Expect.equals(
    Expectation.timeout,
    cmd.createOutput(1, true, [], [], Duration.zero, false).result(testCase),
  );
  // Malformed UTF-8 bytes in stdout must not throw FormatException.
  Expect.equals(
    Expectation.pass,
    cmd
        .createOutput(
          0,
          false,
          [0xff, 0xfe, ...utf8.encode('completed with result: PASSED\n')],
          [],
          Duration.zero,
          false,
        )
        .result(testCase),
  );
  Expect.equals(
    Expectation.fail,
    cmd
        .createOutput(1, false, [0xff, 0xfe], [], Duration.zero, false)
        .result(testCase),
  );
}

Future<void> testFuchsiaEmulatorStopWithoutPublisher() async {
  final emulator = FuchsiaEmulator();
  final dir = Directory.systemTemp.createTempSync('fuchsia_stop_test');
  emulator.daemonIsolateDir = dir;
  Expect.isTrue(dir.existsSync());

  await emulator.stop(false);
  Expect.isFalse(dir.existsSync());
  Expect.isNull(emulator.daemonIsolateDir);

  // Calling stop() again after cleanup is a no-op.
  await emulator.stop(false);
}

class _FakeProcess implements Process {
  @override
  final int pid;

  _FakeProcess(this.pid);

  @override
  Future<int> get exitCode => throw UnimplementedError();

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) =>
      throw UnimplementedError();

  @override
  Stream<List<int>> get stderr => throw UnimplementedError();

  @override
  IOSink get stdin => throw UnimplementedError();

  @override
  Stream<List<int>> get stdout => throw UnimplementedError();
}

Future<void> testFuchsiaVMTestSuite() async {
  final emulator = FuchsiaEmulator.instance();
  final previousPublisher = emulator.publisher;
  emulator.publisher = _FakeProcess(4242);
  try {
    final configuration = makeConfiguration([
      '--system=fuchsia',
      '--arch=x64',
      '--mode=release',
    ], 'vm/cc/');
    final suite = VMTestSuite(configuration);

    VMCommand? listCommand;
    await suite.loadFuchsiaTests(
      runCommand: (command) async {
        listCommand = command;
        return command.createOutput(
          0,
          false,
          utf8.encode(
            '[RUNNING]\tmain\n'
            '[stdout - main]\n'
            'GetRandomBytes Pass\n'
            'Fail0 Pass\n'
            'Fatal Crash\n'
            'FutureCrashTest Crash\n'
            '[PASSED]\tmain\n'
            'completed with result: PASSED\n',
          ),
          const [],
          Duration.zero,
          false,
        );
      },
    );

    Expect.isNotNull(listCommand);
    Expect.listEquals([
      '--list',
      '--',
    ], listCommand!.arguments.sublist(listCommand!.arguments.length - 2));

    final testCases = <TestCase>[];
    suite.findTestCases(testCases.add, {});
    // Crash-expecting cc/ tests are skipped automatically on Fuchsia while
    // Pass and Fail-in-status cc/ tests are enqueued with a trailing '--'.
    Expect.listEquals([
      'vm/cc/GetRandomBytes',
      'vm/cc/Fail0',
    ], testCases.map((tc) => tc.displayName).toList());
    final firstCommand = testCases.first.commands.single as VMCommand;
    Expect.listEquals([
      'GetRandomBytes',
      '--',
    ], firstCommand.arguments.sublist(firstCommand.arguments.length - 2));

    // Timeout during Fuchsia test listing throws.
    var timedOut = false;
    try {
      await suite.loadFuchsiaTests(
        runCommand: (command) async => command.createOutput(
          1,
          true,
          const [],
          const [],
          Duration.zero,
          false,
        ),
      );
    } catch (e) {
      timedOut = '$e'.contains('Timed out');
    }
    Expect.isTrue(timedOut);
  } finally {
    emulator.publisher = previousPublisher;
  }
}
