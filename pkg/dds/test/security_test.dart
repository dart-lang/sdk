// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dds/dds_launcher.dart';
import 'package:test/test.dart';

import 'common/test_helper.dart';

const _crossOriginPublicIp = '203.0.113.5';
const _eventStreamMimeType = 'text/event-stream';
const _evilHost = 'evil.example.com';
const _evilOrigin = 'http://evil.example.com';
const _httpScheme = 'http';
const _lanIpv4 = '192.168.1.123';
const _originHeader = 'Origin';
const _sseClientId = 'test-client';
const _sseClientIdParam = 'sseClientId';

void main() {
  group('DDS Security', () {
    late Process process;

    setUpAll(() async {
      process = await spawnDartProcess('smoke.dart');
    });

    tearDownAll(() async {
      process.kill();
    });

    group('Host and Origin validation (Enabled by default)', () {
      late DartDevelopmentServiceLauncher dds;
      late HttpClient client;

      setUpAll(() async {
        dds = await DartDevelopmentServiceLauncher.start(
          remoteVmServiceUri: remoteVmServiceUri,
        );
        client = HttpClient();
      });

      tearDownAll(() async {
        await dds.shutdown();
        client.close();
      });

      test(
        'allows legitimate GET request to DDS-handled path (should return 404 '
        'Not Found, but NOT 403)',
        () async {
          final request = await client.getUrl(dds.uri.resolve('devtools'));
          final response = await request.close();
          expect(response.statusCode, HttpStatus.notFound);
          await response.drain<void>();
        },
      );

      test('forbids GET request with bad Host Header', () async {
        final request = await client.getUrl(dds.uri.resolve('devtools'));
        request.headers.set(HttpHeaders.hostHeader, 'evil.example.com');
        final response = await request.close();
        expect(response.statusCode, HttpStatus.forbidden);
        await response.drain<void>();
      });

      test('forbids GET request with bad Origin Header', () async {
        final request = await client.getUrl(dds.uri.resolve('devtools'));
        request.headers.set('Origin', 'http://evil.example.com');
        final response = await request.close();
        expect(response.statusCode, HttpStatus.forbidden);
        await response.drain<void>();
      });

      test('forbids WebSocket connection with bad Host header', () async {
        expect(
          () async => await WebSocket.connect(
            dds.wsUri.toString(),
            headers: {
              HttpHeaders.hostHeader: 'evil.example.com',
            },
          ),
          throwsA(isA<WebSocketException>()),
        );
      });

      test('forbids WebSocket connection with bad Origin header', () async {
        expect(
          () async => await WebSocket.connect(
            dds.wsUri.toString(),
            headers: {
              'Origin': 'http://evil.example.com',
            },
          ),
          throwsA(isA<WebSocketException>()),
        );
      });

      test('forbids SSE GET request with bad Origin header', () async {
        final sseUri = dds.sseUri.replace(
          scheme: _httpScheme,
          queryParameters: <String, String>{_sseClientIdParam: _sseClientId},
        );
        final request = await client.getUrl(sseUri);
        request.headers
          ..set(HttpHeaders.acceptHeader, _eventStreamMimeType)
          ..set(_originHeader, _evilOrigin);
        final response = await request.close();
        expect(response.statusCode, HttpStatus.forbidden);
        await response.drain<void>();
      });
    });

    group('Disable Origin Check', () {
      late DartDevelopmentServiceLauncher dds;
      late HttpClient client;

      setUpAll(() async {
        dds = await DartDevelopmentServiceLauncher.start(
          remoteVmServiceUri: remoteVmServiceUri,
          disableServiceOriginCheck: true,
        );
        client = HttpClient();
      });

      tearDownAll(() async {
        await dds.shutdown();
        client.close();
      });

      test(
        'allows bad Host Header (should be ALLOWED -> 404 because DevTools not '
        'served, but not 403)',
        () async {
          final request = await client.getUrl(dds.uri.resolve('devtools'));
          request.headers.set(HttpHeaders.hostHeader, 'evil.example.com');
          final response = await request.close();
          expect(response.statusCode, HttpStatus.notFound);
          await response.drain<void>();
        },
      );

      test('allows bad Origin Header', () async {
        final request = await client.getUrl(dds.uri.resolve('devtools'));
        request.headers.set('Origin', 'http://evil.example.com');
        final response = await request.close();
        expect(response.statusCode, HttpStatus.notFound);
        await response.drain<void>();
      });

      test('allows SSE GET request with bad Origin header', () async {
        final sseUri = dds.sseUri.replace(
          scheme: _httpScheme,
          queryParameters: <String, String>{_sseClientIdParam: _sseClientId},
        );
        final request = await client.getUrl(sseUri);
        request.headers
          ..set(HttpHeaders.acceptHeader, _eventStreamMimeType)
          ..set(_originHeader, _evilOrigin);
        final response = await request.close();
        expect(response.statusCode, HttpStatus.ok);
        final socket = await response.detachSocket();
        socket.destroy();
      });
    });

    test(
      'DDS-hosted DevTools allows cross-site iframe navigation to /devtools/ '
      'and forbids /devtools/api/ping',
      () async {
        final dds = await DartDevelopmentServiceLauncher.start(
          remoteVmServiceUri: remoteVmServiceUri,
          serveDevTools: true,
        );
        final client = HttpClient();
        addTearDown(() async {
          client.close();
          await dds.shutdown();
        });

        final docRequest = await client.getUrl(dds.uri.resolve('devtools/'));
        docRequest.headers.set('Sec-Fetch-Site', 'cross-site');
        docRequest.headers.set('Sec-Fetch-Dest', 'iframe');
        final docResponse = await docRequest.close();
        expect(docResponse.statusCode, HttpStatus.ok);
        await docResponse.drain<void>();

        final apiRequest = await client.getUrl(
          dds.uri.resolve('devtools/api/ping'),
        );
        apiRequest.headers.set('Sec-Fetch-Site', 'cross-site');
        apiRequest.headers.set('Sec-Fetch-Dest', 'iframe');
        final apiResponse = await apiRequest.close();
        expect(apiResponse.statusCode, HttpStatus.forbidden);
        await apiResponse.drain<void>();
      },
    );

    test('enforces wildcard bind rules on DDS (0.0.0.0)', () async {
      final dds = await DartDevelopmentServiceLauncher.start(
        remoteVmServiceUri: remoteVmServiceUri,
        serviceUri: Uri(
          scheme: _httpScheme,
          host: InternetAddress.anyIPv4.address,
          port: 0,
        ),
      );
      final client = HttpClient();
      addTearDown(() async {
        client.close();
        await dds.shutdown();
      });
      final port = dds.uri.port;
      // Hit the DDS-handled `/devtools` route (404 when allowed, 403 when
      // rejected) so requests are evaluated by DDS without proxying to the
      // loopback VM service.
      final devtoolsUri = dds.uri
          .replace(host: InternetAddress.loopbackIPv4.address)
          .resolve('devtools');

      Future<int> statusFor(String hostHeader, {String? origin}) async {
        final request = await client.getUrl(devtoolsUri);
        request.headers.set(HttpHeaders.hostHeader, hostHeader);
        if (origin != null) request.headers.set(_originHeader, origin);
        final response = await request.close();
        await response.drain<void>();
        return response.statusCode;
      }

      expect(await statusFor('$_lanIpv4:$port'), HttpStatus.notFound);
      expect(await statusFor('$_evilHost:$port'), HttpStatus.forbidden);
      expect(
        await statusFor('$_lanIpv4:$port', origin: 'http://$_lanIpv4:$port'),
        HttpStatus.notFound,
      );
      expect(
        await statusFor(
          '$_lanIpv4:$port',
          origin: 'http://$_crossOriginPublicIp:$port',
        ),
        HttpStatus.forbidden,
      );
    });
  });
}
