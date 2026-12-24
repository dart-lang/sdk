// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// ignore_for_file: unnecessary_string_escapes

import 'dart:io';

import 'package:expect/expect.dart';
import 'package:status_file/expectation.dart';
import 'package:test_runner/src/command.dart';
import 'package:test_runner/src/path.dart';
import 'package:test_runner/src/repository.dart';
import 'package:test_runner/src/test_case.dart';
import 'package:test_runner/src/test_file.dart';
import 'package:test_runner/src/test_suite.dart';

import 'utils.dart';

void main() {
  testVmOptions();
  testVmOptionsStatusEntries();
  testParseVMUnitTestList();
  testAdbVMUnitTestCommand();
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
