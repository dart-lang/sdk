// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_runtime_service_dds/devtools_server.dart';
import 'package:dds/dds_launcher.dart';
import 'package:path/path.dart' as path;
import 'package:test/test.dart';

import 'devtools_server/utils/server_driver.dart';

Future<(Process, Uri, Directory)> _spawnDartTargetProcess() async {
  final tmpDir = await Directory.systemTemp.createTemp('dart_service');
  final serviceInfoUri = tmpDir.uri.resolve('service_info.json');
  final serviceInfoFile = await File.fromUri(serviceInfoUri).create();
  final scriptFile = File(path.join(tmpDir.path, 'target.dart'));
  await scriptFile.writeAsString('''
import 'dart:async';

Future<void> main() async {
  await Completer<void>().future;
}
''');

  final arguments = <String>[
    '--no-dds',
    '--observe=0',
    '--write-service-info=$serviceInfoUri',
    ...Platform.executableArguments,
    scriptFile.path,
  ];
  final process = await Process.start(Platform.executable, arguments);
  while ((await serviceInfoFile.length()) <= 5) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  final content = await serviceInfoFile.readAsString();
  final infoJson = json.decode(content) as Map<String, Object?>;
  final remoteVmServiceUri = Uri.parse(infoJson['uri']! as String);
  return (process, remoteVmServiceUri, tmpDir);
}

void main() {
  Process? process;
  Directory? tmpDir;
  late Uri remoteVmServiceUri;
  DartDevelopmentServiceLauncher? dds;
  HttpServer? devToolsServer;

  setUp(() async {
    (process, remoteVmServiceUri, tmpDir) = await _spawnDartTargetProcess();

    devToolsServer = (await DevToolsServer().serveDevTools(
      customDevToolsPath: devtoolsAppUri().toFilePath(),
    ))!;
  });

  tearDown(() async {
    await devToolsServer?.close(force: true);
    await dds?.shutdown();
    process?.kill();
    await process?.exitCode;
    tmpDir?.deleteSync(recursive: true);
    dds = null;
    process = null;
    tmpDir = null;
    devToolsServer = null;
  });

  void defineTest({required bool authCodesEnabled}) {
    test('Ensure external DevTools assets are available with '
        '${authCodesEnabled ? '' : 'no '}auth codes', () async {
      final devToolsServerAddress = Uri(
        scheme: 'http',
        host: devToolsServer!.address.host,
        port: devToolsServer!.port,
      );
      dds = await DartDevelopmentServiceLauncher.start(
        remoteVmServiceUri: remoteVmServiceUri,
        enableAuthCodes: authCodesEnabled,
        serveDevTools: true,
        devToolsServerAddress: devToolsServerAddress,
      );
      final ddsInstance = dds!;
      expect(ddsInstance.devToolsUri, isNotNull);

      final client = HttpClient();
      addTearDown(client.close);

      // Check that DevTools assets are accessible via the DDS DevTools URI.
      final devtoolsRequest = await client.getUrl(ddsInstance.devToolsUri!);
      final devtoolsResponse = await devtoolsRequest.close();
      expect(devtoolsResponse.connectionInfo!.remotePort, devToolsServer!.port);
      expect(devtoolsResponse.statusCode, HttpStatus.ok);
      final devtoolsContent = await devtoolsResponse
          .transform(utf8.decoder)
          .join();
      expect(devtoolsContent, startsWith('<!DOCTYPE html>'));

      // Check that navigating to /devtools on the DDS URI redirects to the
      // external DevTools server.
      final ddsDevToolsPathUri = ddsInstance.uri.replace(
        pathSegments: <String>[
          ...ddsInstance.uri.pathSegments.where((s) => s.isNotEmpty),
          'devtools',
        ],
      );
      final redirectRequest = await client.getUrl(ddsDevToolsPathUri);
      final redirectResponse = await redirectRequest.close();
      expect(redirectResponse.connectionInfo!.remotePort, devToolsServer!.port);
      expect(redirectResponse.statusCode, HttpStatus.ok);
      final redirectContent = await redirectResponse
          .transform(utf8.decoder)
          .join();
      expect(redirectContent, startsWith('<!DOCTYPE html>'));
    });
  }

  defineTest(authCodesEnabled: true);
  defineTest(authCodesEnabled: false);
}
