// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/flutter/flutter/issues/197991:
// Ensure gen_snapshot and analyze_snapshot handle non-ASCII paths on Windows
// (and other platforms).

import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:expect/expect.dart';
import 'package:path/path.dart' as path;

import 'use_flag_test_helper.dart';

Future<void> main() async {
  if (!isAOTRuntime) {
    return; // Running in JIT: AOT binaries not available.
  }

  if (Platform.isAndroid || Platform.isFuchsia) {
    return; // SDK tree and gen_snapshot not available on the test device.
  }

  if (!File(platformDill).existsSync()) {
    throw 'Cannot run test as $platformDill does not exist';
  }
  if (!await testExecutable(genSnapshot)) {
    throw 'Cannot run test as $genSnapshot is not available';
  }

  await withTempDir('gen_snapshot_non_ascii_path', (String tempDir) async {
    // Include both Western European (CP 1252) and non-CP-1252 characters.
    final nonAsciiDir = Directory(path.join(tempDir, 'Jürgen_Ö_日本語_кириллица'))
      ..createSync();

    final scriptPath = path.join(nonAsciiDir.path, 'main_ü.dart');
    File(scriptPath).writeAsStringSync('''
void main() {
  print('Hello from non-ASCII path!');
}
''');

    final dillPath = path.join(nonAsciiDir.path, 'app_Ö.dill');
    final snapshotPath = path.join(nonAsciiDir.path, 'aot_ü.snapshot');
    final debugInfoPath = path.join(nonAsciiDir.path, 'debug_日本語.so');

    // Compile script to Kernel IR directly with Dart VM (avoiding .bat wrapper).
    await run(path.join(sdkDir, checkedInDartVM), <String>[
      path.join(sdkDir, genKernelDart),
      '--aot',
      '--platform=$platformDill',
      '-o',
      dillPath,
      scriptPath,
    ]);

    // Run gen_snapshot with non-ASCII input and output paths.
    await run(genSnapshot, <String>[
      if (Platform.isMacOS) ...[
        '--snapshot-kind=app-aot-macho-dylib',
        '--macho=$snapshotPath',
      ] else ...[
        '--snapshot-kind=app-aot-elf',
        '--elf=$snapshotPath',
      ],
      '--strip',
      '--save-debugging-info=$debugInfoPath',
      dillPath,
    ]);

    Expect.isTrue(File(snapshotPath).existsSync());
    Expect.isTrue(File(snapshotPath).lengthSync() > 0);
    Expect.isTrue(File(debugInfoPath).existsSync());
    Expect.isTrue(File(debugInfoPath).lengthSync() > 0);

    // Run the generated AOT snapshot from the non-ASCII path.
    final output = await runOutput(dartPrecompiledRuntime, <String>[
      snapshotPath,
    ]);
    Expect.listEquals(<String>['Hello from non-ASCII path!'], output);

    // Also verify analyze_snapshot with non-ASCII input and --out paths on
    // 64-bit non-simulator host builds.
    if (sizeOf<Pointer>() == 8 && !isSimulator) {
      final analyzeSnapshot = path.join(buildDir, 'analyze_snapshot$exeSuffix');
      Expect.isTrue(
        File(analyzeSnapshot).existsSync(),
        'Expected $analyzeSnapshot to exist on 64-bit non-simulator builds',
      );
      final analysisPath = path.join(nonAsciiDir.path, 'analysis_ü.json');
      await run(analyzeSnapshot, <String>['--out=$analysisPath', snapshotPath]);
      final analysisJson = jsonDecode(File(analysisPath).readAsStringSync());
      Expect.isTrue(analysisJson is Map);
    }
  });
}
