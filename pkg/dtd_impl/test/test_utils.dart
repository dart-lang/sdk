// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dart_data_home/dart_data_home.dart';
import 'package:dtd_impl/dtd.dart';
import 'package:dtd_impl/src/dtd_connection_info.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const _pidFilePollInterval = Duration(milliseconds: 50);
const _maxPidFilePollAttempts = 100;

/// Metadata for a DTD subprocess launched by [startDtdSubprocess].
///
/// On Windows, `dart.exe` spawns `dartvm.exe` as a child process, so `pid` and
/// `pidFile` correspond to the child `dartvm.exe` process rather than
/// `process.pid`.
typedef DtdSubprocess = ({
  Process process,
  String uri,
  String secret,
  File pidFile,
  int pid,
});

/// Resolves the absolute file path to `pkg/dtd_impl/bin/dtd.dart`.
Future<String> resolveDtdScriptPath() async {
  final packageUri = await Isolate.resolvePackageUri(
    Uri.parse('package:dtd_impl/'),
  );
  return p.normalize(p.join(packageUri!.toFilePath(), '../bin/dtd.dart'));
}

/// Creates a copy of [Platform.environment] redirecting `dart_data_home` to
/// [tempDir] so parallel test suites do not share PID files.
Map<String, String> createIsolatedDtdEnvironment(Directory tempDir) {
  final env = Map<String, String>.from(Platform.environment);
  if (Platform.isWindows) {
    env['LOCALAPPDATA'] = tempDir.path;
    env['APPDATA'] = tempDir.path;
  } else if (Platform.isMacOS) {
    env['HOME'] = tempDir.path;
  } else {
    env['XDG_DATA_HOME'] = tempDir.path;
    env['HOME'] = tempDir.path;
  }
  return env;
}

/// Deletes all files inside the DTD data home directory for [env].
void clearIsolatedDtdDataHome(Map<String, String> env) {
  final dataHome = getDartDataHome(dtdDirName, environment: env);
  try {
    final dir = Directory(dataHome);
    if (dir.existsSync()) {
      for (final entity in dir.listSync()) {
        entity.deleteSync(recursive: true);
      }
    }
  } catch (_) {}
}

/// Spawns a child DTD process running [dtdScriptPath] and returns its
/// [DtdSubprocess] metadata once listening and its PID file is visible.
Future<DtdSubprocess> startDtdSubprocess({
  required String dtdScriptPath,
  required Map<String, String> env,
  String? workingDirectory,
}) async {
  final process = await Process.start(
    Platform.resolvedExecutable,
    [dtdScriptPath, '--port=0'],
    workingDirectory: workingDirectory,
    environment: env,
  );

  String? uri;
  String? secret;
  process.stderr.transform(utf8.decoder).listen((error) {
    if (error.trim().isNotEmpty) {
      print('DTD stderr: $error');
    }
  });

  final uriRegex = RegExp(r'The Dart Tooling Daemon is listening on (ws://.*)');
  final secretRegex = RegExp(r'Trusted Client Secret: (.*)');
  await for (final line
      in process.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())) {
    if (line.startsWith('The Dart Tooling Daemon is listening on')) {
      final match = uriRegex.firstMatch(line);
      if (match != null) {
        uri = match[1];
      }
    } else if (line.startsWith('Trusted Client Secret:')) {
      final match = secretRegex.firstMatch(line);
      if (match != null) {
        secret = match[1];
      }
      break; // Both the URI (printed first) and the secret have been read.
    }
  }

  if (uri == null || secret == null) {
    process.kill();
    await process.exitCode;
    throw StateError(
      'Failed to start DTD process. Missing URI or secret ($uri, $secret).',
    );
  }

  final dataHome = getDartDataHome(dtdDirName, environment: env);
  // On Windows, `dart.exe` spawns `dartvm.exe` as a child process, so the
  // PID file is named after `dartvm.exe`'s PID rather than `process.pid`.
  // Match the PID file by its recorded WebSocket URI instead, polling up to
  // 5 seconds for filesystem visibility lag (Issues #62872, #65239).
  for (var i = 0; i < _maxPidFilePollAttempts; i++) {
    for (final MapEntry(key: dtdPid, value: content) in listPidFiles(
      dataHome,
    ).entries) {
      try {
        final decoded = jsonDecode(content);
        if (decoded is Map<String, Object?> &&
            DTDConnectionInfo.fromJson(decoded).wsUri == uri) {
          return (
            process: process,
            uri: uri,
            secret: secret,
            pidFile: File(p.join(dataHome, '$dtdPid')),
            pid: dtdPid,
          );
        }
      } on FormatException {
        // Ignore files that are still being written or contain invalid JSON.
      }
    }
    await Future<void>.delayed(_pidFilePollInterval);
  }

  process.kill();
  await process.exitCode;
  fail('Expected PID file for DTD at $uri in $dataHome');
}

/// Kills [dtd], waits for it to exit, and deletes its PID file.
///
/// On Windows, `dart.exe` spawns `dartvm.exe` inside a Job Object, so
/// `dartvm.exe` may briefly keep its PID file open after `dart.exe` exits;
/// polling `deleteSync` waits for the handle to be released so leaked PID files
/// do not affect subsequent tests.
Future<int> stopDtdSubprocess(DtdSubprocess dtd) async {
  dtd.process.kill();
  final exitCode = await dtd.process.exitCode;
  for (
    var i = 0;
    i < _maxPidFilePollAttempts && dtd.pidFile.existsSync();
    i++
  ) {
    try {
      dtd.pidFile.deleteSync();
      break;
    } on FileSystemException {
      await Future<void>.delayed(_pidFilePollInterval);
    }
  }
  return exitCode;
}
