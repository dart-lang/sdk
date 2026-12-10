// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dart_data_home/dart_data_home.dart';
import 'package:dtd_impl/dtd.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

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
/// [Process], WebSocket URI, and trusted client secret once listening.
Future<(Process process, String uri, String secret)> startDtdSubprocess({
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
    throw StateError(
      'Failed to start DTD process. Missing URI or secret ($uri, $secret).',
    );
  }

  final dataHome = getDartDataHome(dtdDirName, environment: env);
  final pidFile = File(p.join(dataHome, process.pid.toString()));
  // On Windows bots, file creation visibility can lag slightly; poll up to
  // 5 seconds if not immediately visible (Issue #62872).
  for (var i = 0; i < 100 && !pidFile.existsSync(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  expect(pidFile.existsSync(), isTrue);

  return (process, uri, secret);
}
