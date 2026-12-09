// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:dart_runtime_service/dart_runtime_service_io.dart';
import 'package:path/path.dart' as path;
import 'package:test/test.dart';

const _connectTimeout = Duration(milliseconds: 200);
const _hostScriptName = 'host.dart';
const _hostTempDirPrefix = 'dtd_process_test_';
const _pollInterval = Duration(milliseconds: 50);
const _shutdownTimeout = Duration(seconds: 5);
const _startupTimeout = Duration(seconds: 15);

Future<({Process process, Uri dtdUri, Future<String> stderr})> _startDtdHost({
  bool shutdown = false,
}) async {
  final tempDir = Directory.systemTemp.createTempSync(_hostTempDirPrefix);
  addTearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });
  final script = File(path.join(tempDir.path, _hostScriptName))
    ..writeAsStringSync('''
import 'dart:async';
import 'dart:io';

import 'package:dart_runtime_service/dart_runtime_service_io.dart';

Future<void> main() async {
  final dtdInfo = await startDtd(machineMode: false, printDtdUri: false);
  if (dtdInfo == null) {
    exitCode = 1;
    return;
  }
  stdout.writeln(dtdInfo.localUri);
  await stdout.flush();
  ${shutdown ? 'await dtdInfo.shutdown();' : 'await Completer<void>().future;'}
}
''');
  final process = await Process.start(Platform.executable, <String>[
    if (Platform.packageConfig case final packageConfig?)
      '--packages=$packageConfig',
    script.path,
  ]);
  addTearDown(() async {
    if (process.kill()) {
      await process.exitCode;
    }
  });
  final stderr = process.stderr.transform(utf8.decoder).join();
  final uriLine = await process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .first
      .timeout(_startupTimeout);
  return (process: process, dtdUri: Uri.parse(uriLine.trim()), stderr: stderr);
}

Future<bool> _canConnect(Uri uri) async {
  try {
    final socket = await Socket.connect(
      uri.host,
      uri.port,
      timeout: _connectTimeout,
    );
    socket.destroy();
    return true;
  } on SocketException {
    return false;
  }
}

Future<bool> _waitForDtdExit(Uri uri) async {
  final deadline = Stopwatch()..start();
  while (deadline.elapsed < _shutdownTimeout) {
    if (!await _canConnect(uri)) {
      return true;
    }
    await Future<void>.delayed(_pollInterval);
  }
  return false;
}

void main() {
  group('DTD Snapshot Resolution', () {
    test('getDTDSnapshotDirInfo returns non-empty snapshot directory', () {
      final (snapshotDir, :runFromBuildRoot) = getDTDSnapshotDirInfo();
      expect(snapshotDir, isNotEmpty);
      expect(Directory(snapshotDir).existsSync(), isTrue);
      expect(runFromBuildRoot, isA<bool>());
    });

    test('getDTDSnapshotDir returns non-empty path', () {
      final snapshotDir = getDTDSnapshotDir();
      expect(snapshotDir, isNotEmpty);
      expect(Directory(snapshotDir).existsSync(), isTrue);
    });

    test('startDtd launches DTD without locking current directory', () async {
      final tempDir = Directory.systemTemp.createTempSync('dtd_test_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });
      final origDir = Directory.current;
      try {
        Directory.current = tempDir;
        final dtdInfo = await startDtd(machineMode: false, printDtdUri: false);
        addTearDown(() async {
          await dtdInfo?.shutdown();
        });
        expect(dtdInfo, isNotNull);
        expect(dtdInfo!.localUri.scheme, 'ws');
        expect(dtdInfo.secret, isNotNull);
        expect(dtdInfo.secret, isNotEmpty);
      } finally {
        Directory.current = origDir;
      }
      // On Windows, throws PathAccessException (errno = 32) if a DTD process
      // inherited tempDir as its working directory. The in-process AOT isolate
      // path is exercised by pkg/dartdev TestProject tests on Windows.
      tempDir.deleteSync(recursive: true);
    });

    test(
      'startDtd terminates hosted DTD process when host is killed',
      () async {
        final (:process, :dtdUri, stderr: _) = await _startDtdHost();
        expect(await _canConnect(dtdUri), isTrue);

        expect(process.kill(ProcessSignal.sigkill), isTrue);
        await process.exitCode.timeout(_shutdownTimeout);
        expect(
          await _waitForDtdExit(dtdUri),
          isTrue,
          reason:
              'Expected hosted DTD at $dtdUri to exit after host terminated.',
        );
      },
    );

    test('host process exits cleanly after HostedDtdInfo.shutdown', () async {
      final (:process, :dtdUri, :stderr) = await _startDtdHost(shutdown: true);
      final hostExitCode = await process.exitCode.timeout(_shutdownTimeout);
      expect(hostExitCode, 0, reason: await stderr);
      expect(await _canConnect(dtdUri), isFalse);
    });
  });
}
