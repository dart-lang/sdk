// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65207.
//
// A program cancelling its subscription to a piped stdin must exit even while
// the parent keeps the write end open. On Windows this tests both Process.start
// (synchronous inherited pipe) and a child spawned with an explicitly
// FILE_FLAG_OVERLAPPED stdin pipe handle via create_process_test_helper.exe.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:expect/expect.dart';
import 'package:path/path.dart' as p;

// Shorter than test_runner's 30s default timeout so a hung child is terminated
// and reported with a clear failure message before the outer test times out.
const Duration childTimeout = Duration(seconds: 10);

void runAsChild() {
  late StreamSubscription<List<int>> subscription;
  subscription = stdin.listen((_) {
    // Leave time for the follow-up read to be queued, then cancel it.
    Timer(const Duration(milliseconds: 5), subscription.cancel);
  });
  print('ready');
}

Future<void> runChild({
  required String executable,
  required List<String> arguments,
  required String label,
}) async {
  final process = await Process.start(executable, arguments);
  process.stderr.listen(stderr.add);
  final ready = Completer<void>();
  process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .listen(
        (line) {
          if (line == 'ready' && !ready.isCompleted) {
            ready.complete();
          }
        },
        onDone: () {
          if (!ready.isCompleted) {
            process.exitCode.then((code) {
              if (!ready.isCompleted) {
                ready.completeError(
                  StateError(
                    '$label exited with code $code before becoming ready',
                  ),
                );
              }
            });
          }
        },
      );
  try {
    await ready.future.timeout(
      childTimeout,
      onTimeout: () {
        process.kill();
        Expect.fail('$label did not become ready');
      },
    );
    // Keep stdin open so the child must exit due to cancelling its listener.
    process.stdin.writeln('line');
    await process.stdin.flush();
    final exitCode = await process.exitCode.timeout(
      childTimeout,
      onTimeout: () {
        process.kill();
        Expect.fail('$label did not exit after cancelling stdin');
        return -1;
      },
    );
    Expect.equals(0, exitCode);
  } finally {
    await process.stdin.close();
  }
}

Future<void> main(List<String> args) async {
  if (args.contains('--child')) {
    runAsChild();
    return;
  }

  final fromSource = Platform.script.path.endsWith('.dart');
  final hasSnapshotArg = Platform.executableArguments.any(
    (arg) => arg.startsWith('--snapshot'),
  );
  Directory? tempDir;
  var childScript = Platform.script.toFilePath();
  var precompiledKernel = false;

  try {
    if (fromSource && !hasSnapshotArg) {
      // Compile to a kernel snapshot once so sequential JIT children do not
      // re-run the front end on every iteration.
      tempDir = Directory.systemTemp.createTempSync('stdin_cancel_exit_');
      final dillPath = p.join(tempDir.path, 'child.dill');
      final compile = await Process.run(Platform.resolvedExecutable, [
        ...Platform.executableArguments,
        '--snapshot-kind=kernel',
        '--snapshot=$dillPath',
        childScript,
      ]);
      if (compile.exitCode == 0) {
        childScript = dillPath;
        precompiledKernel = true;
      }
    }

    final childArgs = [...Platform.executableArguments, childScript, '--child'];
    final runs = !fromSource ? 50 : (precompiledKernel ? 8 : 4);

    for (var i = 0; i < runs; i++) {
      await runChild(
        executable: Platform.resolvedExecutable,
        arguments: childArgs,
        label: 'Child $i (Process.start)',
      );
    }

    if (Platform.isWindows) {
      final helper = p.join(
        p.dirname(Platform.resolvedExecutable),
        'create_process_test_helper.exe',
      );
      for (var i = 0; i < runs; i++) {
        await runChild(
          executable: helper,
          arguments: [
            '--overlapped-stdin',
            '--',
            Platform.resolvedExecutable,
            ...childArgs,
          ],
          label: 'Child $i (overlapped stdin)',
        );
      }
    }
  } finally {
    tempDir?.deleteSync(recursive: true);
  }
}
