// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a

import 'dart:convert';
import 'dart:io';

import 'package:dart_data_home/dart_data_home.dart';
import 'package:dtd/dtd.dart' as dtd_client;
import 'package:dtd_impl/dtd.dart';
import 'package:dtd_impl/src/dtd_connection_info.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'test_utils.dart';

void main() {
  DartToolingDaemon? dtd;
  late Directory tempDir;
  late Map<String, String> env;

  // In the CI environment, `dart test` executes in a temporary build directory,
  // meaning `Platform.script` does not reliably point to the local source tree.
  // We use `Isolate.resolvePackageUri` in `setUpAll` to dynamically find the
  // correct absolute path to `bin/dtd.dart` so test subprocesses do not crash.
  late String dtdScriptPath;

  Future<DtdSubprocess> startDtdProcess({String? scriptPath}) async {
    final dtdProcess = await startDtdSubprocess(
      dtdScriptPath: scriptPath ?? dtdScriptPath,
      env: env,
    );
    addTearDown(() => stopDtdSubprocess(dtdProcess));
    return dtdProcess;
  }

  // To prevent test flakiness when running `dart test` in parallel, we
  // isolate this test suite's `dart_data_home` directory. Other test files
  // (like `dtd_test.dart`) may spin up DTD instances that write to the
  // default system data directories. By spoofing the environment variables
  // (LOCALAPPDATA, HOME, XDG_DATA_HOME), we ensure this suite only sees its
  // own PID files in a clean, isolated temporary directory.
  setUpAll(() async {
    dtdScriptPath = await resolveDtdScriptPath();
    tempDir = Directory.systemTemp.createTempSync('dtd_list_test_');
    env = createIsolatedDtdEnvironment(tempDir);
  });

  setUp(() {
    DartToolingDaemon.environmentOverride = env;
  });

  tearDown(() async {
    await dtd?.close();
    dtd = null;
    DartToolingDaemon.environmentOverride = null;
    clearIsolatedDtdDataHome(env);
  });

  tearDownAll(() {
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('PID File Discovery', () {
    test('broadcasts connection info via pid file', () async {
      final dtdProcess = await startDtdProcess();

      final dataHome = getDartDataHome(dtdDirName, environment: env);
      expect(dataHome, isNotEmpty);

      final file = dtdProcess.pidFile;
      expect(file.existsSync(), isTrue);
      if (!Platform.isWindows) {
        expect(dtdProcess.pid, dtdProcess.process.pid);
      }

      final content = file.readAsStringSync();
      final json = jsonDecode(content) as Map<String, Object?>;
      final info = DTDConnectionInfo.fromJson(json);

      expect(info.wsUri, dtdProcess.uri);
      expect(info.pid, dtdProcess.pid);
      expect(info.dartVersion, Platform.version);
      expect(info.workingDirectory, Directory.current.path);
      expect(info.workspaceRoots, isEmpty);

      expect(await stopDtdSubprocess(dtdProcess), isNot(0));
    });

    test('connection info contains correct workingDirectory', () async {
      final dtdProcess = await startDtdProcess();

      final file = dtdProcess.pidFile;
      expect(file.existsSync(), isTrue);

      final content = file.readAsStringSync();
      final json = jsonDecode(content) as Map<String, Object?>;
      final info = DTDConnectionInfo.fromJson(json);

      // Verify that workingDirectory matches the current working directory of
      // the process.
      expect(info.workingDirectory, Directory.current.path);

      expect(await stopDtdSubprocess(dtdProcess), isNot(0));
    });

    test('connection info contains IDE information from env vars', () async {
      env['DASH__IDE_NAME'] = 'TEST IDE';
      final dtdProcess = await startDtdProcess();

      final file = dtdProcess.pidFile;
      expect(file.existsSync(), isTrue);

      final content = file.readAsStringSync();
      final json = jsonDecode(content) as Map<String, Object?>;
      final info = DTDConnectionInfo.fromJson(json);

      expect(info.ideName, 'TEST IDE');
    });

    test(
      'connection info updates workspaceRoots on setIDEWorkspaceRoots',
      () async {
        final dtdProcess = await startDtdProcess();

        final dirA = Directory(p.join(tempDir.path, 'project_alpha'))
          ..createSync();
        final dirB = Directory(p.join(tempDir.path, 'project_beta'))
          ..createSync();
        final dirC = Directory(p.join(tempDir.path, 'c'))..createSync();

        final client = await dtd_client.DartToolingDaemon.connect(
          Uri.parse(dtdProcess.uri),
        );
        addTearDown(client.close);

        await client.setIDEWorkspaceRoots(dtdProcess.secret, <Uri>[
          dirA.uri,
          dirB.uri,
        ]);

        final file = dtdProcess.pidFile;
        expect(file.existsSync(), isTrue);

        var info = DTDConnectionInfo.fromJson(
          jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
        );
        expect(info.workingDirectory, Directory.current.path);
        expect(
          info.workspaceRoots,
          equals(<String>[p.normalize(dirA.path), p.normalize(dirB.path)]),
        );

        var listResult = await Process.run(Platform.resolvedExecutable, [
          dtdScriptPath,
          '--list',
        ], environment: env);
        expect(
          listResult.stdout.toString(),
          allOf(
            contains('Working Directory: ${Directory.current.path}'),
            contains(
              'Workspace Roots:   '
              '${p.normalize(dirA.path)}, ${p.normalize(dirB.path)}',
            ),
          ),
        );

        final listMachineResult = await Process.run(
          Platform.resolvedExecutable,
          [dtdScriptPath, '--list', '--machine'],
          environment: env,
        );
        final machineList =
            jsonDecode(listMachineResult.stdout.toString()) as List<Object?>;
        expect(machineList, hasLength(1));
        final machineEntry = machineList.first as Map<String, Object?>;
        expect(machineEntry['workingDirectory'], Directory.current.path);
        expect(
          machineEntry['workspaceRoots'],
          equals(<String>[p.normalize(dirA.path), p.normalize(dirB.path)]),
        );

        // Update workspace roots dynamically to a shorter list/path and verify
        // the pid file is truncated cleanly and remains locked (not purged as
        // stale by `--list`).
        await client.setIDEWorkspaceRoots(dtdProcess.secret, <Uri>[dirC.uri]);

        info = DTDConnectionInfo.fromJson(
          jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
        );
        expect(info.workspaceRoots, equals(<String>[p.normalize(dirC.path)]));

        listResult = await Process.run(Platform.resolvedExecutable, [
          dtdScriptPath,
          '--list',
        ], environment: env);
        expect(
          listResult.stdout.toString(),
          allOf(
            contains('Found 1 Dart Tooling Daemon instance(s):'),
            contains('Workspace Roots:   ${p.normalize(dirC.path)}'),
            isNot(contains('project_alpha')),
          ),
        );
      },
    );

    test('list cleans up stale pid files', () async {
      final dataHome = getDartDataHome(dtdDirName, environment: env);
      final garbageFile = File(p.join(dataHome, '999999'));

      // Even valid JSON should be cleaned up if the process is no longer
      // active.
      garbageFile.writeAsStringSync(
        jsonEncode(<String, Object?>{
          'wsUri': 'ws://127.0.0.1:0',
          'epoch': 123456789,
          'pid': 999999,
          'dartVersion': '3.0.0',
          'workingDirectory': '/test',
        }),
      );

      // Trigger the list command
      final result = await Process.run(Platform.resolvedExecutable, [
        dtdScriptPath,
        '--list',
      ], environment: env);

      // It shouldn't crash, instead saying 0 instances
      expect(result.stdout.toString(), contains(noInstancesMessage));
      expect(result.stderr.toString(), isEmpty);

      // And it should have deleted the stale file.
      expect(garbageFile.existsSync(), isFalse);
    });

    test('list prints correct number of instances', () async {
      // 0 instances initially.
      var result = await Process.run(Platform.resolvedExecutable, [
        dtdScriptPath,
        '--list',
      ], environment: env);
      expect(result.stdout.toString(), contains(noInstancesMessage));

      // 1 instance.
      final dtd1 = await startDtdProcess();
      result = await Process.run(Platform.resolvedExecutable, [
        dtdScriptPath,
        '--list',
      ], environment: env);
      expect(
        result.stdout.toString(),
        contains('Found 1 Dart Tooling Daemon instance(s):'),
      );

      // 2 instances.
      final dtd2 = await startDtdProcess();
      result = await Process.run(Platform.resolvedExecutable, [
        dtdScriptPath,
        '--list',
      ], environment: env);
      expect(
        result.stdout.toString(),
        contains('Found 2 Dart Tooling Daemon instance(s):'),
      );

      expect(await stopDtdSubprocess(dtd1), isNot(0));
      expect(await stopDtdSubprocess(dtd2), isNot(0));
    });

    test('list --machine prints JSON list of instances', () async {
      // 0 instances initially.
      var result = await Process.run(Platform.resolvedExecutable, [
        dtdScriptPath,
        '--list',
        '--machine',
      ], environment: env);
      var json = jsonDecode(result.stdout.toString()) as List<Object?>;
      expect(json, isEmpty);

      // 1 instance.
      final dtd1 = await startDtdProcess();
      result = await Process.run(Platform.resolvedExecutable, [
        dtdScriptPath,
        '--list',
        '--machine',
      ], environment: env);
      json = jsonDecode(result.stdout.toString()) as List<Object?>;
      expect(json.length, 1);

      // 2 instances.
      final dtd2 = await startDtdProcess();
      result = await Process.run(Platform.resolvedExecutable, [
        dtdScriptPath,
        '--list',
        '--machine',
      ], environment: env);
      json = jsonDecode(result.stdout.toString()) as List<Object?>;
      expect(json.length, 2);

      expect(await stopDtdSubprocess(dtd1), isNot(0));
      expect(await stopDtdSubprocess(dtd2), isNot(0));
    });

    test(
      'discovers pid file when launcher spawns DTD in a child process',
      () async {
        final launcherScript = File(
          p.join(tempDir.path, 'child_dtd_launcher.dart'),
        );
        launcherScript.writeAsStringSync('''
import 'dart:io';

Future<void> main(List<String> args) async {
  final child = await Process.start(
    Platform.resolvedExecutable,
    <String>[${jsonEncode(dtdScriptPath)}, ...args, '--exit-on-stdin-eof'],
  );
  child.stdout.listen(stdout.add);
  child.stderr.listen(stderr.add);
  exit(await child.exitCode);
}
''');

        final dtdProcess = await startDtdProcess(
          scriptPath: launcherScript.path,
        );

        expect(dtdProcess.pidFile.existsSync(), isTrue);
        expect(dtdProcess.pid, isNot(dtdProcess.process.pid));

        final json =
            jsonDecode(dtdProcess.pidFile.readAsStringSync())
                as Map<String, Object?>;
        final info = DTDConnectionInfo.fromJson(json);
        expect(info.wsUri, dtdProcess.uri);
        expect(info.pid, dtdProcess.pid);

        expect(await stopDtdSubprocess(dtdProcess), isNot(0));
      },
    );
  });
}
