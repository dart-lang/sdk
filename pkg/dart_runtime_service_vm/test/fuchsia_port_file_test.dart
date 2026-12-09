// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:dart_runtime_service/dart_runtime_service_io.dart';
import 'package:dart_runtime_service_vm/dart_runtime_service_vm.dart';
import 'package:dart_runtime_service_vm/src/native_bindings.dart';
import 'package:dart_runtime_service_vm/src/vm_isolate_manager.dart';
import 'package:test/test.dart';

const _fuchsiaServicesDirName = 'dart.services';

void main() {
  group('Fuchsia port file publication', () {
    File portFileFor(Directory tempDir, int port) =>
        File.fromUri(tempDir.uri.resolve('$_fuchsiaServicesDirName/$port'));

    Future<void> runWithTempService({
      required bool isFuchsia,
      required Future<void> Function(
        DartRuntimeService service,
        Directory tempDir,
      )
      body,
      void Function(String)? notifyServerState,
      Stdout? stderrOverride,
    }) {
      final tempDir = Directory.systemTemp.createTempSync(
        'fuchsia_port_file_test_',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));
      return IOOverrides.runZoned(
        () async {
          final service = await DartRuntimeService.initialize(
            config: const DartRuntimeServiceOptions(disableAuthCodes: true),
            backendBuilder: (frontend) => DartRuntimeServiceVMBackend(
              frontend: frontend,
              signalWatch: (_) => const Stream<ProcessSignal>.empty(),
              runningIsolatesStream: const Stream<VmRunningIsolate>.empty(),
              ddsManager: DartDevelopmentServiceManager(
                frontend: frontend,
                launchOnStart: false,
                printDtd: false,
                host: InternetAddress.loopbackIPv4.address,
                port: 0,
              ),
              isFuchsia: isFuchsia,
              nativeBindings: _FakeNativeBindings(),
              notifyServerState: notifyServerState,
            ),
          );
          addTearDown(() async {
            if (!service.isShuttingDown) {
              await service.shutdown();
            }
          });
          await body(service, tempDir);
        },
        getSystemTempDirectory: () => tempDir,
        stderr: stderrOverride == null ? null : () => stderrOverride,
      );
    }

    test(
      'creates and deletes port file across start, stop, restart, and shutdown',
      () => runWithTempService(
        isFuchsia: true,
        body: (service, tempDir) async {
          final firstPortFile = portFileFor(tempDir, service.httpUri.port);
          expect(firstPortFile.existsSync(), isTrue);

          await service.serverControl(enable: false);
          expect(firstPortFile.existsSync(), isFalse);

          await service.serverControl(enable: true);
          final secondPortFile = portFileFor(tempDir, service.httpUri.port);
          expect(secondPortFile.existsSync(), isTrue);

          await service.shutdown();
          expect(secondPortFile.existsSync(), isFalse);
        },
      ),
    );

    test(
      'ignores already-deleted port file on shutdown',
      () => runWithTempService(
        isFuchsia: true,
        body: (service, tempDir) async {
          final portFile = portFileFor(tempDir, service.httpUri.port);
          expect(portFile.existsSync(), isTrue);

          portFile.deleteSync();
          expect(portFile.existsSync(), isFalse);

          await expectLater(service.shutdown(), completes);
        },
      ),
    );

    test(
      'prints warning and completes shutdown when deleting port file fails',
      () async {
        final serverStates = <String>[];
        final fakeStderr = _FakeStderr();
        await runWithTempService(
          isFuchsia: true,
          notifyServerState: serverStates.add,
          stderrOverride: fakeStderr,
          body: (service, tempDir) async {
            final portFile = portFileFor(tempDir, service.httpUri.port);
            expect(portFile.existsSync(), isTrue);

            // Replace the port file with a directory so File.deleteSync()
            // fails with a FileSystemException rather than
            // PathNotFoundException.
            portFile.deleteSync();
            Directory(portFile.path).createSync();

            await expectLater(service.shutdown(), completes);
            expect(serverStates, [isNotEmpty, isEmpty]);
            expect(
              fakeStderr.lines,
              contains(contains('Could not delete ${portFile.path}')),
            );
          },
        );
      },
    );

    test(
      'does not create port file when not on Fuchsia',
      () => runWithTempService(
        isFuchsia: false,
        body: (service, tempDir) async {
          final servicesDir = Directory.fromUri(
            tempDir.uri.resolve('$_fuchsiaServicesDirName/'),
          );
          expect(servicesDir.existsSync(), isFalse);

          await service.shutdown();
          expect(servicesDir.existsSync(), isFalse);
        },
      ),
    );
  });
}

final class _FakeNativeBindings implements NativeBindings {
  @override
  Object? noSuchMethod(Invocation _) => null;
}

final class _FakeStderr implements Stdout {
  final lines = <String>[];

  @override
  void writeln([Object? object = '']) {
    lines.add('$object');
  }

  @override
  Object? noSuchMethod(Invocation _) => null;
}
