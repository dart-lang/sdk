// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies FFI callback trampoline allocation on Linux when the AOT snapshot
// backing file is overwritten on disk before or after the first trampoline
// page is created.
//
// Trampoline pages are mapped from the snapshot file only if the VM can find
// it using PROCMAP_QUERY (Linux 6.11+). Otherwise they are filled by copying.

import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:expect/expect.dart';
import 'package:path/path.dart' as path;

import 'use_flag_test_helper.dart';

typedef CallbackNativeType = IntPtr Function(IntPtr);
typedef CallbackDartType = int Function(int);

// Exceeds FfiCallbackMetadata::NumCallbackTrampolinesPerPage() on all Linux
// architectures (including arm64 with 64 KB trampoline pages: 8157 per page).
const int kMultiPageCallbackCount = 8500;

int staticCallback(int x) => x + 1000;

class MappingInfo {
  MappingInfo(this.start, this.perms, this.path);

  final int start;
  final String perms;
  final String? path;
}

MappingInfo? findProcessMapping(int address) {
  final regex = RegExp(
    r'^([0-9a-fA-F]+)-([0-9a-fA-F]+)\s+(\S+)\s+[0-9a-fA-F]+\s+\S+\s+\d+'
    r'(?:\s+(.*))?$',
  );
  for (final line in File('/proc/self/maps').readAsLinesSync()) {
    final match = regex.firstMatch(line);
    if (match == null) {
      continue;
    }
    final start = int.parse(match.group(1)!, radix: 16);
    final end = int.parse(match.group(2)!, radix: 16);
    if (address >= start && address < end) {
      final rawPath = match.group(4)?.trim();
      return MappingInfo(
        start,
        match.group(3)!,
        (rawPath != null && rawPath.isNotEmpty) ? rawPath : null,
      );
    }
  }
  return null;
}

void writeCorruptFile(String targetPath, int length) {
  final bytes = Uint8List(length)..fillRange(0, length, 0xcc);
  File(targetPath).writeAsBytesSync(bytes, flush: true);
}

void atomicReplaceWithCorruptFile(String targetPath, int length) {
  final tmpPath = '$targetPath.replacement';
  writeCorruptFile(tmpPath, length);
  File(tmpPath).renameSync(targetPath);
}

Future<void> verifyAllCallbackKinds({
  required int isolateLocalCount,
  void Function(int firstAddress, int lastAddress)? checkMappings,
}) async {
  final staticPtr = Pointer.fromFunction<CallbackNativeType>(
    staticCallback,
    -1,
  );
  final staticFn = staticPtr.asFunction<CallbackDartType>();
  Expect.equals(1042, staticFn(42));

  final completer = Completer<int>();
  late final NativeCallable<Void Function(IntPtr)> listener;
  listener = NativeCallable<Void Function(IntPtr)>.listener((int value) {
    completer.complete(value);
    listener.close();
  });
  final asyncFn = listener.nativeFunction.asFunction<void Function(int)>();
  asyncFn(77);
  Expect.equals(77, await completer.future);

  final callables = <NativeCallable<CallbackNativeType>>[];
  try {
    for (var i = 0; i < isolateLocalCount; i++) {
      final addend = i;
      callables.add(
        NativeCallable<CallbackNativeType>.isolateLocal(
          (int x) => x + addend,
          exceptionalReturn: -1,
        ),
      );
    }

    final firstFn = callables.first.nativeFunction
        .asFunction<CallbackDartType>();
    final lastFn = callables.last.nativeFunction.asFunction<CallbackDartType>();
    Expect.equals(10, firstFn(10));
    Expect.equals(10 + isolateLocalCount - 1, lastFn(10));

    if (checkMappings != null) {
      checkMappings(
        callables.first.nativeFunction.address,
        callables.last.nativeFunction.address,
      );
    }
  } finally {
    for (final c in callables) {
      c.close();
    }
  }
}

Future<void> runChild(String mode, String snapshotPath) async {
  final canonicalPath = File(snapshotPath).resolveSymbolicLinksSync();
  final originalSize = File(snapshotPath).lengthSync();

  switch (mode) {
    case 'overwrite_after_first_page':
      // Allocate the first trampoline page while the snapshot is intact so
      // stub_fd_ is cached, then overwrite the snapshot and allocate a second
      // trampoline page.
      final firstCallable = NativeCallable<CallbackNativeType>.isolateLocal(
        (int x) => x + 5,
        exceptionalReturn: -1,
      );
      try {
        final firstFn = firstCallable.nativeFunction
            .asFunction<CallbackDartType>();
        Expect.equals(47, firstFn(42));

        final page1Map = findProcessMapping(
          firstCallable.nativeFunction.address,
        );
        Expect.isNotNull(page1Map);
        Expect.isTrue(page1Map!.perms.startsWith('r-x'));
        final isFileBacked = page1Map.path == canonicalPath;

        atomicReplaceWithCorruptFile(snapshotPath, 64);

        await verifyAllCallbackKinds(
          isolateLocalCount: kMultiPageCallbackCount,
          checkMappings: (_, int lastAddress) {
            final page2Map = findProcessMapping(lastAddress);
            Expect.isNotNull(page2Map);
            Expect.notEquals(page1Map.start, page2Map!.start);
            Expect.isTrue(page2Map.perms.startsWith('r-x'));
            Expect.equals(
              isFileBacked ? '$canonicalPath (deleted)' : page1Map.path,
              page2Map.path,
            );
          },
        );
      } finally {
        firstCallable.close();
      }

    case 'delete_and_overwrite_before_first_callback':
      File(snapshotPath).deleteSync();
      writeCorruptFile(snapshotPath, originalSize);
      await verifyAllCallbackKinds(
        isolateLocalCount: kMultiPageCallbackCount,
        checkMappings: (int firstAddress, int lastAddress) {
          final map1 = findProcessMapping(firstAddress);
          final map2 = findProcessMapping(lastAddress);
          Expect.isNotNull(map1);
          Expect.isNotNull(map2);
          Expect.notEquals(map1!.start, map2!.start);
          Expect.isTrue(map1.perms.startsWith('r-x'));
          Expect.isTrue(map2.perms.startsWith('r-x'));
        },
      );

    case 'imposter_truncated_deleted_file':
      // Exercises the inode check when open() resolves to a different file.
      atomicReplaceWithCorruptFile(snapshotPath, 64);
      writeCorruptFile('$canonicalPath (deleted)', 64);
      await verifyAllCallbackKinds(isolateLocalCount: 16);

    case 'imposter_corrupt_deleted_file':
      // Same, but with a file of the same size as the original snapshot.
      atomicReplaceWithCorruptFile(snapshotPath, originalSize);
      writeCorruptFile('$canonicalPath (deleted)', originalSize);
      await verifyAllCallbackKinds(isolateLocalCount: 16);

    default:
      throw ArgumentError('Unknown child mode: $mode');
  }

  stdout.writeln('OK:$mode');
}

Future<void> main(List<String> args) async {
  if (args.isNotEmpty && args.first == '--child') {
    await runChild(args[1], args[2]);
    return;
  }

  if (!Platform.isLinux || !isAOTRuntime || isSimulator) {
    return;
  }

  if (!await testExecutable(genSnapshot)) {
    throw StateError('Cannot run test as $genSnapshot not available');
  }
  if (!await testExecutable(dartPrecompiledRuntime)) {
    throw StateError(
      'Cannot run test as $dartPrecompiledRuntime not available',
    );
  }
  if (!File(platformDill).existsSync()) {
    throw StateError('Cannot run test as $platformDill does not exist');
  }

  await withTempDir('ffi-trampoline-overwritten-snapshot', (
    String tempDir,
  ) async {
    final scriptPath = path.join(
      sdkDir,
      'runtime',
      'tests',
      'vm',
      'dart',
      'ffi_trampoline_overwritten_snapshot_linux_test.dart',
    );
    final dillPath = path.join(tempDir, 'test.dill');
    final baseSnapshotPath = path.join(tempDir, 'base.aot');

    await run(genKernel, <String>[
      '--aot',
      '--platform=$platformDill',
      '-o',
      dillPath,
      scriptPath,
    ]);

    await run(genSnapshot, <String>[
      '--snapshot-kind=app-aot-elf',
      '--elf=$baseSnapshotPath',
      dillPath,
    ]);

    const modes = <String>[
      'overwrite_after_first_page',
      'delete_and_overwrite_before_first_callback',
      'imposter_truncated_deleted_file',
      'imposter_corrupt_deleted_file',
    ];

    for (final mode in modes) {
      final modeDir = Directory(path.join(tempDir, mode))..createSync();
      final snapshotPath = path.join(modeDir.path, 'app.aot');
      File(baseSnapshotPath).copySync(snapshotPath);

      final output = await runOutput(dartPrecompiledRuntime, <String>[
        snapshotPath,
        '--child',
        mode,
        snapshotPath,
      ]);
      Expect.listEquals(<String>['OK:$mode'], output);
    }
  });
}
