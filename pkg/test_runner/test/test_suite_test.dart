// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// ignore_for_file: unnecessary_string_escapes

import 'dart:io';

import 'package:expect/expect.dart';
import 'package:test_runner/src/path.dart';
import 'package:test_runner/src/repository.dart';
import 'package:test_runner/src/test_file.dart';

import 'utils.dart';

void main() {
  testVmOptions();
  testVmOptionsStatusEntries();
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
