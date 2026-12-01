// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// This test ensures that Mach-O snapshots generated with --macho-encryptable
// have an encryption range that starts on a page boundary after the header
// and covers the sections of the text segment, with both page-sized and
// reduced padding.

import "dart:async";
import "dart:convert";
import "dart:ffi" show Abi;
import "dart:io";

import 'package:native_stack_traces/src/macho.dart'
    show EncryptionInfoCommand, MachO, SegmentCommand;
import 'package:path/path.dart' as path;
import 'package:test/test.dart';

import 'use_flag_test_helper.dart';

Future<void> main() async {
  if (!isAOTRuntime) {
    return; // Running in JIT: AOT binaries not available.
  }

  if (Platform.isAndroid) {
    return; // SDK tree and dart_bootstrap not available on the test device.
  }

  if (isSimulator) {
    // Output of Mach-O snapshots isn't supported for most simulated
    // architectures, so don't run the test.
    return;
  }

  // These are the tools we need to be available to run on a given platform:
  if (!await testExecutable(genSnapshot)) {
    throw "Cannot run test as $genSnapshot not available";
  }
  if (!await testExecutable(dartPrecompiledRuntime)) {
    throw "Cannot run test as $dartPrecompiledRuntime not available";
  }
  if (!File(platformDill).existsSync()) {
    throw "Cannot run test as $platformDill does not exist";
  }

  await withTempDir('macho-encryptable', (String tempDir) async {
    // We have to use the program in its original location so it can use
    // the dart:_internal library (as opposed to adding it as an OtherResources
    // option to the test).
    final scriptPath = path.join(
      sdkDir,
      'runtime',
      'tests',
      'vm',
      'dart',
      'use_dwarf_stack_traces_flag_program.dart',
    );
    final scriptDill = path.join(tempDir, 'flag_program.dill');

    // Compile script to Kernel IR.
    await run(genKernel, <String>[
      '--aot',
      '--platform=$platformDill',
      '-o',
      scriptDill,
      scriptPath,
    ]);

    final pagePaddingTestCase = await createTestCase(
      tempDir,
      scriptDill,
      'page_padding',
      const ['--no-macho-reduce-padding'],
    );

    // TODO(dartbug.com/61973): Also run the snapshot with reduced padding once
    // its segments can be loaded.
    final reducedPaddingTestCase = await createTestCase(
      tempDir,
      scriptDill,
      'reduced_padding',
      const ['--macho-reduce-padding'],
      runSnapshot: false,
    );

    for (final (name, testCase) in [
      ('page-sized', pagePaddingTestCase),
      ('reduced', reducedPaddingTestCase),
    ]) {
      test(
        "Testing encryption range with $name MachO padding",
        () => checkEncryptionRange(testCase),
      );
      test(
        "Testing debugging information with $name MachO padding",
        () => checkDebugInfo(testCase),
      );
    }

    test(
      "Running snapshot with page-sized MachO padding",
      () => checkRunResult(pagePaddingTestCase),
    );
  });
}

class TestCase {
  MachO snapshot;
  MachO debugInfo;
  ProcessResult? runResult;

  TestCase(this.snapshot, this.debugInfo, this.runResult);
}

Future<TestCase> createTestCase(
  String tempDir,
  String scriptDill,
  String prefix,
  List<String> extraArgs, {
  bool runSnapshot = true,
}) async {
  print("Generating encryptable Mach-O snapshot for $prefix");
  final snapshotPath = path.join(tempDir, '$prefix.dylib');
  final debugInfoPath = path.join(tempDir, 'debug_info_$prefix.so');
  await run(genSnapshot, <String>[
    '--macho-encryptable',
    '--dwarf-stack-traces-mode',
    '--save-debugging-info=$debugInfoPath',
    '--snapshot-kind=app-aot-macho-dylib',
    '--macho=$snapshotPath',
    ...extraArgs,
    scriptDill,
  ]);

  // Run the snapshot now, as the temporary directory is deleted before the
  // tests are run.
  final runResult = runSnapshot
      ? await runHelper(dartPrecompiledRuntime, [snapshotPath])
      : null;

  return TestCase(
    MachO.fromFile(snapshotPath)!,
    MachO.fromFile(debugInfoPath)!,
    runResult,
  );
}

// The page size used for the target architecture by the Mach-O writer.
final int pageSize = Abi.current().toString().endsWith('arm64')
    ? 16 * 1024
    : 4 * 1024;

SegmentCommand textSegment(MachO macho) => macho
    .commandsWhereType<SegmentCommand>()
    .singleWhere((s) => s.segname == '__TEXT');

void checkEncryptionRange(TestCase testCase) {
  final snapshot = testCase.snapshot;
  final encryption = snapshot.commandsWhereType<EncryptionInfoCommand>().single;
  final start = encryption.fileOffset;
  final end = start + encryption.fileSize;
  print(encryption);
  // The header and load commands must not be encrypted.
  expect(
    start,
    greaterThanOrEqualTo(snapshot.header.size + snapshot.header.sizeofcmds),
  );
  expect(start % pageSize, equals(0));
  // The encrypted range must end on a page boundary within the text segment.
  expect(encryption.fileSize % pageSize, equals(0));
  final text = textSegment(snapshot);
  expect(end, lessThanOrEqualTo(text.fileoff + text.filesize));
  // The snapshot is not actually encrypted.
  expect(encryption.cryptId, equals(0));
  for (final section in text.sectionsInOrder) {
    print(section);
    expect(
      section.offset,
      greaterThanOrEqualTo(start),
      reason:
          'Section "${section.sectname}" starts at file offset '
          '0x${section.offset.toRadixString(16)}, before the encryption '
          'range starting at 0x${start.toRadixString(16)}',
    );
    expect(
      section.offset + section.size,
      lessThanOrEqualTo(end),
      reason:
          'Section "${section.sectname}" ends at file offset '
          '0x${(section.offset + section.size).toRadixString(16)}, after the '
          'encryption range ending at 0x${end.toRadixString(16)}',
    );
  }
}

void checkDebugInfo(TestCase testCase) {
  // The sections in the text segment must have the same addresses in the
  // snapshot and the separate debugging information.
  final snapshotSections = {
    for (final s in textSegment(testCase.snapshot).sectionsInOrder)
      s.sectname: s.addr,
  };
  final debugInfoSections = {
    for (final s in textSegment(testCase.debugInfo).sectionsInOrder)
      s.sectname: s.addr,
  };
  expect(debugInfoSections, equals(snapshotSections));
}

void checkRunResult(TestCase testCase) {
  // The program prints the start and end of the AllocateObject stub before
  // throwing an exception, so the snapshot was loaded if both were printed.
  final runResult = testCase.runResult!;
  final output = LineSplitter.split(runResult.stdout as String);
  expect(output.length, equals(2), reason: runResult.stderr);
}
