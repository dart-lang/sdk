// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:dds/dds_launcher.dart';
import 'package:dtd/dtd.dart';
import 'package:test/test.dart';
import 'package:vm_service/vm_service_io.dart';

import 'common/test_helper.dart';

void main() {
  group('DDS', () {
    late Process process;
    DartDevelopmentServiceLauncher? dds;

    setUp(() async {
      process = await spawnDartProcess('smoke.dart');
    });

    tearDown(() async {
      await dds?.shutdown();
      dds = null;
      process.kill();
    });

    void createSmokeTest(bool useAuthCodes) {
      test(
        'Launcher Smoke Test with ${useAuthCodes ? "" : "no"} authentication codes',
        () async {
          final launcher = dds = await DartDevelopmentServiceLauncher.start(
            remoteVmServiceUri: remoteVmServiceUri,
            enableAuthCodes: useAuthCodes,
          );

          // Ensure basic websocket requests are forwarded correctly to the VM service.
          final service = await vmServiceConnectUri(launcher.wsUri.toString());
          final version = await service.getVersion();
          expect(version.major! > 0, true);
          expect(version.minor! >= 0, true);

          expect(
            launcher.uri.pathSegments,
            useAuthCodes ? isNotEmpty : isEmpty,
          );

          // Ensure we can still make requests of the VM service via HTTP.
          HttpClient client = HttpClient();
          final request = await client.getUrl(remoteVmServiceUri.replace(
            pathSegments: [
              if (remoteVmServiceUri.pathSegments.isNotEmpty)
                remoteVmServiceUri.pathSegments.first,
              'getVersion',
            ],
          ));
          final response = await request.close();
          final Map<String, dynamic> jsonResponse = (await response
              .transform(utf8.decoder)
              .transform(json.decoder)
              .single) as Map<String, dynamic>;
          expect(jsonResponse['result']['type'], 'Version');
          expect(jsonResponse['result']['major'] > 0, true);
          expect(jsonResponse['result']['minor'] >= 0, true);
        },
      );
    }

    test(
      'External DevTools address and appName are reported correctly',
      () async {
        final fakeDevToolsUri =
            Uri.parse('http://localhost:12345/my_devtools/');
        final launcher = dds = await DartDevelopmentServiceLauncher.start(
          remoteVmServiceUri: remoteVmServiceUri,
          serveDevTools: true,
          devToolsServerAddress: fakeDevToolsUri,
          appName: 'my-app',
        );

        expect(
          launcher.devToolsUri,
          fakeDevToolsUri.replace(query: 'uri=${launcher.wsUri.toString()}'),
        );

        expect(launcher.appName, 'my-app');
        final dtdUri = launcher.dtdUri;
        expect(dtdUri, isNotNull);

        final dtdClient = await DartToolingDaemon.connect(dtdUri!);
        try {
          final response = await dtdClient.getVmServices();
          final vmServiceInfo = response.vmServicesInfos
              .firstWhere((info) => info.name == 'my-app');
          expect(vmServiceInfo.uri, launcher.wsUri.toString());
        } finally {
          await dtdClient.close();
        }
      },
    );

    test(
      'forwards allowedExternalUris and allowedOrigins to DDS',
      () async {
        final launcher = dds = await DartDevelopmentServiceLauncher.start(
          remoteVmServiceUri: remoteVmServiceUri,
          allowedExternalUris: <Uri>{
            Uri.parse('https://proxy.example.com'),
            Uri.parse('https://proxy-port.example.com:8443'),
          },
          allowedOrigins: <Uri>{
            Uri.parse('https://devtools.example.com'),
            Uri.parse('https://devtools-port.example.com:8443'),
          },
        );

        final client = HttpClient();
        addTearDown(client.close);

        Future<int> statusFor({String? hostHeader, String? origin}) async {
          final request = await client.getUrl(launcher.uri.resolve('devtools'));
          if (hostHeader != null) {
            request.headers.set(HttpHeaders.hostHeader, hostHeader);
          }
          if (origin != null) {
            request.headers.set('Origin', origin);
          }
          final response = await request.close();
          await response.drain<void>();
          return response.statusCode;
        }

        // Allowed requests pass security checks and reach the DevTools route
        // (404 because serveDevTools is false).
        expect(
          await statusFor(
            hostHeader: 'proxy.example.com',
            origin: 'https://devtools.example.com',
          ),
          HttpStatus.notFound,
        );
        expect(
          await statusFor(
            hostHeader: 'proxy-port.example.com:8443',
            origin: 'https://devtools-port.example.com:8443',
          ),
          HttpStatus.notFound,
        );

        // Unlisted or cross-role hosts and origins remain forbidden.
        expect(
          await statusFor(hostHeader: 'evil.example.com'),
          HttpStatus.forbidden,
        );
        expect(
          await statusFor(origin: 'https://evil.example.com'),
          HttpStatus.forbidden,
        );
        expect(
          await statusFor(hostHeader: 'devtools.example.com'),
          HttpStatus.forbidden,
        );
        expect(
          await statusFor(origin: 'https://proxy.example.com'),
          HttpStatus.forbidden,
        );

        // WebSocket upgrades honor the same allowlists.
        final webSocket = await WebSocket.connect(
          launcher.wsUri.toString(),
          headers: <String, Object>{
            HttpHeaders.hostHeader: 'proxy.example.com',
            'Origin': 'https://devtools.example.com',
          },
        );
        await webSocket.close();

        await expectLater(
          WebSocket.connect(
            launcher.wsUri.toString(),
            headers: <String, Object>{
              HttpHeaders.hostHeader: 'evil.example.com',
            },
          ),
          throwsA(isA<WebSocketException>()),
        );
        await expectLater(
          WebSocket.connect(
            launcher.wsUri.toString(),
            headers: <String, Object>{
              'Origin': 'https://evil.example.com',
            },
          ),
          throwsA(isA<WebSocketException>()),
        );
      },
    );

    test(
      'fails to start when allowedExternalUris or allowedOrigins is invalid',
      () async {
        await expectLater(
          DartDevelopmentServiceLauncher.start(
            remoteVmServiceUri: remoteVmServiceUri,
            allowedExternalUris: <Uri>{Uri.parse('https://proxy.example.com/')},
          ),
          throwsA(isA<StateError>()),
        );
        await expectLater(
          DartDevelopmentServiceLauncher.start(
            remoteVmServiceUri: remoteVmServiceUri,
            allowedOrigins: <Uri>{Uri.parse('ws://devtools.example.com')},
          ),
          throwsA(isA<StateError>()),
        );
      },
    );

    createSmokeTest(true);
    createSmokeTest(false);
  });
}
