// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import "dart:async";
import "dart:io";
import "dart:isolate";

import "package:path/path.dart" as path;

import "../../../pkg/vm/bin/gen_kernel.dart" as gen_kernel;

child(replyPort) async {
  await runZoned(
    () => gen_kernel.compile(<String>[
      "--platform",
      path.join(path.dirname(Platform.executable), "vm_platform.dill"),
      "--output",
      "/dev/null",
      "benchmarks/ParallelIndependentMutators/dart/ParallelIndependentMutators.dart",
    ]),
  );
  replyPort.send(null);
}

run(int count) async {
  var stopwatch = new Stopwatch();
  var compilePending = 0;
  var compilePort = new RawReceivePort();
  compilePort.handler = (_) {
    compilePending--;
    if (compilePending == 0) {
      compilePort.close();
      stopwatch.stop();
      print(
        "ParallelIndependentMutators.$count(RunTimeRaw): "
        "${stopwatch.elapsedMicroseconds} us.",
      );
    }
  };

  var completer = new Completer();
  var exitPending = 0;
  var exitPort = new RawReceivePort();
  exitPort.handler = (_) {
    exitPending--;
    if (exitPending == 0) {
      exitPort.close();
      completer.complete(null);
    }
  };

  stopwatch.start();
  for (var i = 0; i < count; i++) {
    compilePending++;
    exitPending++;
    await Isolate.spawn(child, compilePort.sendPort, onExit: exitPort.sendPort);
  }

  // Avoid starting next run before isolates exit to reduce peak RSS.
  await completer.future;
}

main() async {
  await run(2);
  await run(4); // The Raspberry Pi 4's have 4 cores and 4GB free memory.
}
