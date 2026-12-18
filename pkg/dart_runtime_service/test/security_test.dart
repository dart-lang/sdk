// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dart_runtime_service/dart_runtime_service_io.dart';
import 'package:dart_runtime_service/src/io/handlers.dart';
import 'package:devtools_shared/devtools_extensions_io.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:test/test.dart';

import 'utils/utilities.dart';

const _crossOriginPublicIp = '203.0.113.5';
const _debugSseHandlerPath = r'$debugHandler';
const _devToolsSsePath = 'api/sse';
const _eventStreamMimeType = 'text/event-stream';
const _evilHost = 'evil.example.com';
const _evilOrigin = 'http://evil.example.com';
const _lanIpv4 = '192.168.1.123';
const _lanIpv6 = '2001:db8::1';
const _originHeader = 'Origin';
const _proxyAuthority = 'proxy.example.com:8443';
const _sseClientId = 'test-client';
const _sseClientIdParam = 'sseClientId';

void main() {
  group('Host and Origin security:', () {
    late DartRuntimeService service;
    late HttpClient client;

    setUp(() async {
      service = await createDartRuntimeServiceForTest(
        config: const DartRuntimeServiceOptions(
          enableLogging: true,
          disableAuthCodes: true,
        ),
      );
      client = HttpClient();
    });

    tearDown(() {
      client.close();
    });

    test('allows requests with loopback Host header', () async {
      final request = await client.getUrl(service.httpUri);
      request.headers.set(HttpHeaders.hostHeader, 'localhost');
      final response = await request.close();
      expect(response.statusCode, isNot(equals(HttpStatus.forbidden)));
      await response.drain<void>();
    });

    test('allows requests with matching Host header', () async {
      final request = await client.getUrl(service.httpUri);
      request.headers.set(
        HttpHeaders.hostHeader,
        '${service.uri.host}:${service.uri.port}',
      );
      final response = await request.close();
      expect(response.statusCode, isNot(equals(HttpStatus.forbidden)));
      await response.drain<void>();
    });

    test('forbids requests with invalid Host header', () async {
      final request = await client.getUrl(service.httpUri);
      request.headers.set(HttpHeaders.hostHeader, 'evil.example.com');
      final response = await request.close();
      expect(response.statusCode, equals(HttpStatus.forbidden));
      await response.drain<void>();
    });

    test('allows requests with loopback Origin header', () async {
      final request = await client.getUrl(service.httpUri);
      request.headers.set('Origin', 'http://localhost');
      final response = await request.close();
      expect(response.statusCode, isNot(equals(HttpStatus.forbidden)));
      await response.drain<void>();
    });

    test('allows requests with matching Origin header', () async {
      final request = await client.getUrl(service.httpUri);
      request.headers.set('Origin', service.httpUri.toString());
      final response = await request.close();
      expect(response.statusCode, isNot(equals(HttpStatus.forbidden)));
      await response.drain<void>();
    });

    test('forbids requests with invalid Origin header', () async {
      final request = await client.getUrl(service.httpUri);
      request.headers.set('Origin', 'http://evil.example.com');
      final response = await request.close();
      expect(response.statusCode, equals(HttpStatus.forbidden));
      await response.drain<void>();
    });

    test(
      'allows invalid Host and Origin when origin checks are disabled',
      () async {
        final noCheckService = await createDartRuntimeServiceForTest(
          config: const DartRuntimeServiceOptions(
            enableLogging: true,
            disableAuthCodes: true,
            disableOriginCheck: true,
          ),
        );

        final request = await client.getUrl(noCheckService.httpUri);
        request.headers.set(HttpHeaders.hostHeader, 'evil.example.com');
        request.headers.set('Origin', 'http://evil.example.com');
        final response = await request.close();
        expect(response.statusCode, isNot(equals(HttpStatus.forbidden)));
        await response.drain<void>();
      },
    );

    test('forbids SSE GET request with invalid Origin header', () async {
      final sseService = await createDartRuntimeServiceForTest(
        config: const DartRuntimeServiceOptions(
          enableLogging: true,
          disableAuthCodes: true,
          sseHandlerPath: _debugSseHandlerPath,
        ),
      );
      final sseUri = sseService.httpUri.replace(
        path: '/$_debugSseHandlerPath',
        queryParameters: <String, String>{_sseClientIdParam: _sseClientId},
      );
      final request = await client.getUrl(sseUri);
      request.headers
        ..set(HttpHeaders.acceptHeader, _eventStreamMimeType)
        ..set(_originHeader, _evilOrigin);
      final response = await request.close();
      expect(response.statusCode, equals(HttpStatus.forbidden));
      await response.drain<void>();
    });

    test(
      'allows SSE GET request with invalid Host and Origin when origin checks '
      'are disabled',
      () async {
        final noCheckSseService = await createDartRuntimeServiceForTest(
          config: const DartRuntimeServiceOptions(
            enableLogging: true,
            disableAuthCodes: true,
            disableOriginCheck: true,
            sseHandlerPath: _debugSseHandlerPath,
          ),
        );
        final sseUri = noCheckSseService.httpUri.replace(
          path: '/$_debugSseHandlerPath',
          queryParameters: <String, String>{_sseClientIdParam: _sseClientId},
        );
        final request = await client.getUrl(sseUri);
        request.headers
          ..set(HttpHeaders.acceptHeader, _eventStreamMimeType)
          ..set(HttpHeaders.hostHeader, _evilHost)
          ..set(_originHeader, _evilOrigin);
        final response = await request.close();
        expect(response.statusCode, equals(HttpStatus.ok));
        final socket = await response.detachSocket();
        socket.destroy();
      },
    );
  });

  group('Host and Origin allowlists:', () {
    late DartRuntimeService service;
    late HttpClient client;

    setUp(() async {
      service = await createDartRuntimeServiceForTest(
        config: DartRuntimeServiceOptions(
          enableLogging: true,
          disableAuthCodes: true,
          allowedExternalUris: {
            Uri.parse('https://proxy.example.com'),
            Uri.parse('https://proxy-port.example.com:8443'),
            Uri.parse('https://proxy-default-port.example.com:443'),
            Uri.parse('http://proxy-http-default.example.com:80'),
          },
          allowedOrigins: {
            Uri.parse('https://devtools.example.com'),
            Uri.parse('https://devtools-port.example.com:8443'),
            Uri.parse('https://devtools-default-port.example.com:443'),
            Uri.parse('http://devtools-http-default.example.com:80'),
          },
        ),
      );
      client = HttpClient();
    });

    tearDown(() {
      client.close();
    });

    /// Sends a request to [service] with the given headers and returns the
    /// response status code.
    Future<int> statusFor({
      String? hostHeader,
      String? origin,
      String? webSocketOrigin,
    }) async {
      final request = await client.getUrl(service.httpUri);
      if (hostHeader != null) {
        request.headers.set(HttpHeaders.hostHeader, hostHeader);
      }
      if (origin != null) {
        request.headers.set('Origin', origin);
      }
      if (webSocketOrigin != null) {
        request.headers.set('Sec-WebSocket-Origin', webSocketOrigin);
      }
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode;
    }

    test(
      'allows Host header matching an entry in allowedExternalUris',
      () async {
        expect(
          await statusFor(hostHeader: 'proxy.example.com'),
          isNot(equals(HttpStatus.forbidden)),
        );
        expect(
          await statusFor(hostHeader: 'proxy-port.example.com:8443'),
          isNot(equals(HttpStatus.forbidden)),
        );
        expect(
          await statusFor(hostHeader: 'proxy-default-port.example.com'),
          isNot(equals(HttpStatus.forbidden)),
        );
        expect(
          await statusFor(hostHeader: 'proxy-http-default.example.com'),
          isNot(equals(HttpStatus.forbidden)),
        );
      },
    );

    test(
      'allows Host header matching allowedExternalUris case-insensitively',
      () async {
        expect(
          await statusFor(hostHeader: 'PROXY.EXAMPLE.COM'),
          isNot(equals(HttpStatus.forbidden)),
        );
        expect(
          await statusFor(hostHeader: 'Proxy-Port.Example.Com:8443'),
          isNot(equals(HttpStatus.forbidden)),
        );
      },
    );

    test('forbids Host header not matching allowedExternalUris', () async {
      for (final host in [
        'evil.example.com',
        'proxy.example.com:8443',
        'proxy-port.example.com',
        'proxy-port.example.com:9999',
        'sub.proxy.example.com',
      ]) {
        expect(
          await statusFor(hostHeader: host),
          equals(HttpStatus.forbidden),
          reason: 'Expected Host "$host" to be forbidden.',
        );
      }
    });

    test('allows Origin header matching an entry in allowedOrigins', () async {
      expect(
        await statusFor(origin: 'https://devtools.example.com'),
        isNot(equals(HttpStatus.forbidden)),
      );
      expect(
        await statusFor(origin: 'https://devtools-port.example.com:8443'),
        isNot(equals(HttpStatus.forbidden)),
      );
      expect(
        await statusFor(origin: 'https://devtools-default-port.example.com'),
        isNot(equals(HttpStatus.forbidden)),
      );
      expect(
        await statusFor(origin: 'http://devtools-http-default.example.com'),
        isNot(equals(HttpStatus.forbidden)),
      );
    });

    test(
      'allows Origin header matching allowedOrigins case-insensitively',
      () async {
        expect(
          await statusFor(origin: 'HTTPS://DEVTOOLS.EXAMPLE.COM'),
          isNot(equals(HttpStatus.forbidden)),
        );
        expect(
          await statusFor(origin: 'Https://DevTools-Port.Example.Com:8443'),
          isNot(equals(HttpStatus.forbidden)),
        );
      },
    );

    test(
      'allows Sec-WebSocket-Origin header matching allowedOrigins',
      () async {
        expect(
          await statusFor(webSocketOrigin: 'https://devtools.example.com'),
          isNot(equals(HttpStatus.forbidden)),
        );
      },
    );

    test(
      'allows comma-separated Origin header containing an allowed origin',
      () async {
        expect(
          await statusFor(
            origin: 'http://evil.example.com, https://devtools.example.com',
          ),
          isNot(equals(HttpStatus.forbidden)),
        );
      },
    );

    test('forbids Origin header not matching allowedOrigins', () async {
      for (final origin in [
        'https://evil.example.com',
        'http://devtools.example.com',
        'https://devtools.example.com:443',
        'https://devtools.example.com/',
        'https://devtools-port.example.com',
        'https://devtools-port.example.com:9999',
      ]) {
        expect(
          await statusFor(origin: origin),
          equals(HttpStatus.forbidden),
          reason: 'Expected Origin "$origin" to be forbidden.',
        );
      }
    });

    test('keeps allowedExternalUris and allowedOrigins independent', () async {
      expect(
        await statusFor(origin: 'https://proxy.example.com'),
        equals(HttpStatus.forbidden),
      );
      expect(
        await statusFor(hostHeader: 'devtools.example.com'),
        equals(HttpStatus.forbidden),
      );
    });

    test('allows requests with both an allowed Host and Origin', () async {
      expect(
        await statusFor(
          hostHeader: 'proxy.example.com',
          origin: 'https://devtools.example.com',
        ),
        isNot(equals(HttpStatus.forbidden)),
      );
    });

    test('allows SSE GET request matching allowedExternalUris and '
        'allowedOrigins', () async {
      final sseService = await createDartRuntimeServiceForTest(
        config: DartRuntimeServiceOptions(
          enableLogging: true,
          disableAuthCodes: true,
          sseHandlerPath: _debugSseHandlerPath,
          allowedExternalUris: {Uri.parse('https://proxy.example.com')},
          allowedOrigins: {Uri.parse('https://devtools.example.com')},
        ),
      );
      final sseUri = sseService.httpUri.replace(
        path: '/$_debugSseHandlerPath',
        queryParameters: <String, String>{_sseClientIdParam: _sseClientId},
      );

      final allowedRequest = await client.getUrl(sseUri);
      allowedRequest.headers
        ..set(HttpHeaders.acceptHeader, _eventStreamMimeType)
        ..set(HttpHeaders.hostHeader, 'proxy.example.com')
        ..set(_originHeader, 'https://devtools.example.com');
      final allowedResponse = await allowedRequest.close();
      expect(allowedResponse.statusCode, equals(HttpStatus.ok));
      final socket = await allowedResponse.detachSocket();
      socket.destroy();

      final forbiddenRequest = await client.getUrl(sseUri);
      forbiddenRequest.headers
        ..set(HttpHeaders.acceptHeader, _eventStreamMimeType)
        ..set(HttpHeaders.hostHeader, 'proxy.example.com')
        ..set(_originHeader, _evilOrigin);
      final forbiddenResponse = await forbiddenRequest.close();
      expect(forbiddenResponse.statusCode, equals(HttpStatus.forbidden));
      await forbiddenResponse.drain<void>();
    });

    test('still allows loopback Host and Origin', () async {
      expect(
        await statusFor(hostHeader: 'localhost', origin: 'http://localhost'),
        isNot(equals(HttpStatus.forbidden)),
      );
    });

    test('DartRuntimeServiceOptions.isHttpOrigin validates URIs', () {
      for (final valid in [
        'http://example.com',
        'https://example.com',
        'http://example.com:80',
        'https://example.com:443',
        'http://example.com:8080',
        'https://EXAMPLE.COM',
      ]) {
        expect(
          DartRuntimeServiceOptions.isHttpOrigin(Uri.parse(valid)),
          isTrue,
          reason: 'Expected "$valid" to be a valid HTTP origin.',
        );
      }

      for (final invalid in [
        'ws://example.com',
        'ftp://example.com',
        'example.com',
        'https://',
        'https://example.com/',
        'https://example.com/path',
        'https://example.com?query=1',
        'https://example.com#fragment',
        'https://user@example.com',
      ]) {
        expect(
          DartRuntimeServiceOptions.isHttpOrigin(Uri.parse(invalid)),
          isFalse,
          reason: 'Expected "$invalid" to be rejected as an HTTP origin.',
        );
      }
    });

    test(
      'throws ArgumentError on startup for invalid allowedExternalUris',
      () async {
        for (final invalid in [
          'https://proxy.example.com/',
          'ws://proxy.example.com',
          'proxy.example.com',
        ]) {
          await expectLater(
            createDartRuntimeServiceForTest(
              config: DartRuntimeServiceOptions(
                enableLogging: true,
                disableAuthCodes: true,
                allowedExternalUris: {Uri.parse(invalid)},
              ),
            ),
            throwsA(
              isA<ArgumentError>().having(
                (e) => e.name,
                'name',
                'allowedExternalUris',
              ),
            ),
            reason: 'Expected "$invalid" to throw ArgumentError.',
          );
        }
      },
    );

    test(
      'throws ArgumentError on startup for invalid allowedOrigins',
      () async {
        for (final invalid in [
          'https://devtools.example.com/path',
          'ws://devtools.example.com',
          'devtools.example.com',
        ]) {
          await expectLater(
            createDartRuntimeServiceForTest(
              config: DartRuntimeServiceOptions(
                enableLogging: true,
                disableAuthCodes: true,
                allowedOrigins: {Uri.parse(invalid)},
              ),
            ),
            throwsA(
              isA<ArgumentError>().having(
                (e) => e.name,
                'name',
                'allowedOrigins',
              ),
            ),
            reason: 'Expected "$invalid" to throw ArgumentError.',
          );
        }
      },
    );

    test(
      'ignores invalid allowlist entries when disableOriginCheck is true',
      () async {
        final noCheckService = await createDartRuntimeServiceForTest(
          config: DartRuntimeServiceOptions(
            enableLogging: true,
            disableAuthCodes: true,
            disableOriginCheck: true,
            allowedExternalUris: {Uri.parse('https://proxy.example.com/path')},
            allowedOrigins: {Uri.parse('ws://devtools.example.com')},
          ),
        );
        expect(noCheckService.isServerRunning, isTrue);
      },
    );

    test(
      'DartRuntimeServiceOptions.copyWith preserves and updates allowlists',
      () {
        final original = DartRuntimeServiceOptions(
          allowedExternalUris: {Uri.parse('https://proxy.example.com')},
          allowedOrigins: {Uri.parse('https://devtools.example.com')},
        );

        final preserved = original.copyWith(port: 1234);
        expect(
          preserved.allowedExternalUris,
          equals({Uri.parse('https://proxy.example.com')}),
        );
        expect(
          preserved.allowedOrigins,
          equals({Uri.parse('https://devtools.example.com')}),
        );

        final updated = original.copyWith(
          allowedExternalUris: {Uri.parse('https://other.example.com:8080')},
          allowedOrigins: {Uri.parse('https://other.example.com')},
        );
        expect(
          updated.allowedExternalUris,
          equals({Uri.parse('https://other.example.com:8080')}),
        );
        expect(
          updated.allowedOrigins,
          equals({Uri.parse('https://other.example.com')}),
        );
      },
    );
  });

  group('Host and Origin security when bound by hostname:', () {
    late HttpClient client;
    DartRuntimeService? service;
    InternetAddress? bindAddress;

    setUp(() async {
      client = HttpClient();
      final hostname = Platform.localHostname;
      bindAddress = await resolveBindAddress(hostname);
      if (bindAddress == null || bindAddress!.isLoopback) return;
      service = await createDartRuntimeServiceForTest(
        config: DartRuntimeServiceOptions(
          enableLogging: true,
          disableAuthCodes: true,
          host: hostname,
        ),
      );
    });

    tearDown(() {
      client.close();
      service = null;
    });

    /// Sends a request to the bound address with the given [hostHeader] and
    /// [origin], and returns the response status code.
    Future<int> statusFor({String? hostHeader, String? origin}) async {
      final uri = service!.httpUri.replace(host: bindAddress!.address);
      final request = await client.getUrl(uri);
      if (hostHeader != null) {
        request.headers.set(HttpHeaders.hostHeader, hostHeader);
      }
      if (origin != null) request.headers.set('Origin', origin);
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode;
    }

    /// Returns `true` and marks the test skipped if this machine's hostname
    /// doesn't resolve to a non-loopback address.
    bool skipIfNoHostname() {
      if (service != null) return false;
      markTestSkipped(
        '${Platform.localHostname} does not resolve to a non-loopback address.',
      );
      return true;
    }

    test('allows Host header with the configured hostname', () async {
      if (skipIfNoHostname()) return;
      final port = service!.uri.port;
      expect(
        await statusFor(hostHeader: '${service!.uri.host}:$port'),
        isNot(equals(HttpStatus.forbidden)),
      );
    });

    test('allows Host header with the bound IP address', () async {
      if (skipIfNoHostname()) return;
      final port = service!.uri.port;
      expect(
        await statusFor(hostHeader: '${bindAddress!.address}:$port'),
        isNot(equals(HttpStatus.forbidden)),
      );
    });

    test('allows Origin header with the bound IP address', () async {
      if (skipIfNoHostname()) return;
      final origin = service!.httpUri.replace(host: bindAddress!.address);
      expect(
        await statusFor(origin: origin.origin),
        isNot(equals(HttpStatus.forbidden)),
      );
    });

    test(
      'forbids Host header with the bound IP address on another port',
      () async {
        if (skipIfNoHostname()) return;
        final otherPort = service!.uri.port + 1;
        expect(
          await statusFor(hostHeader: '${bindAddress!.address}:$otherPort'),
          equals(HttpStatus.forbidden),
        );
      },
    );
  });

  group('DevTools handler security:', () {
    group(
      'Host, Origin, and Sec-Fetch-Site validation (Enabled by default)',
      () {
        late HttpServer server;
        late Uri serverUri;
        late HttpClient client;

        setUpAll(() async {
          server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
          serverUri = Uri(
            scheme: 'http',
            host: server.address.host,
            port: server.port,
          );
          final handler = await defaultHandler(
            devtoolsExtensionsManager: ExtensionsManager(),
            serverUri: serverUri,
          );
          shelf_io.serveRequests(server, handler);
          client = HttpClient();
        });

        tearDownAll(() async {
          client.close();
          await server.close(force: true);
        });

        test('allows legitimate GET request to /api/ping', () async {
          final request = await client.getUrl(serverUri.resolve('api/ping'));
          final response = await request.close();
          expect(response.statusCode, HttpStatus.ok);
          await response.drain<void>();
        });

        test('forbids GET request with bad Host header to /api/ping', () async {
          final request = await client.getUrl(serverUri.resolve('api/ping'));
          request.headers.set(HttpHeaders.hostHeader, 'evil.example.com');
          final response = await request.close();
          expect(response.statusCode, HttpStatus.forbidden);
          await response.drain<void>();
        });

        test(
          'forbids GET request with bad Origin header to /api/ping',
          () async {
            final request = await client.getUrl(serverUri.resolve('api/ping'));
            request.headers.set('Origin', 'http://evil.example.com');
            final response = await request.close();
            expect(response.statusCode, HttpStatus.forbidden);
            await response.drain<void>();
          },
        );

        for (final (site, status) in [
          ('cross-site', HttpStatus.forbidden),
          ('same-site', HttpStatus.forbidden),
          ('same-origin', HttpStatus.ok),
          ('none', HttpStatus.ok),
        ]) {
          test('returns $status for GET request without Origin and with '
              'Sec-Fetch-Site: $site to /api/ping', () async {
            final request = await client.getUrl(serverUri.resolve('api/ping'));
            request.headers.set('Sec-Fetch-Site', site);
            final response = await request.close();
            expect(response.statusCode, status);
            await response.drain<void>();
          });
        }

        test('forbids GET request without Origin and with cross-site '
            'Sec-Fetch-Site header to /api/sse', () async {
          final request = await client.getUrl(serverUri.resolve('api/sse'));
          request.headers.set('Sec-Fetch-Site', 'cross-site');
          final response = await request.close();
          expect(response.statusCode, HttpStatus.forbidden);
          await response.drain<void>();
        });

        test(
          'forbids SSE GET request with bad Origin header to /api/sse',
          () async {
            final sseUri = serverUri
                .resolve(_devToolsSsePath)
                .replace(
                  queryParameters: <String, String>{
                    _sseClientIdParam: _sseClientId,
                  },
                );
            final request = await client.getUrl(sseUri);
            request.headers
              ..set(HttpHeaders.acceptHeader, _eventStreamMimeType)
              ..set(_originHeader, _evilOrigin);
            final response = await request.close();
            expect(response.statusCode, HttpStatus.forbidden);
            await response.drain<void>();
          },
        );

        test('allows GET request with loopback Origin and same-site '
            'Sec-Fetch-Site header to /api/ping', () async {
          final request = await client.getUrl(serverUri.resolve('api/ping'));
          request.headers.set('Origin', 'http://localhost:12345');
          request.headers.set('Sec-Fetch-Site', 'same-site');
          final response = await request.close();
          expect(response.statusCode, HttpStatus.ok);
          await response.drain<void>();
        });
      },
    );

    group('Disable Origin Check', () {
      late HttpServer server;
      late Uri serverUri;
      late HttpClient client;

      setUpAll(() async {
        server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        serverUri = Uri(
          scheme: 'http',
          host: server.address.host,
          port: server.port,
        );
        final handler = await defaultHandler(
          devtoolsExtensionsManager: ExtensionsManager(),
          serverUri: serverUri,
          disableServiceOriginCheck: true,
        );
        shelf_io.serveRequests(server, handler);
        client = HttpClient();
      });

      tearDownAll(() async {
        client.close();
        await server.close(force: true);
      });

      test('allows bad Host, Origin, and cross-site Sec-Fetch-Site to '
          '/api/ping', () async {
        final request = await client.getUrl(serverUri.resolve('api/ping'));
        request.headers.set(HttpHeaders.hostHeader, 'evil.example.com');
        request.headers.set('Sec-Fetch-Site', 'cross-site');
        final response = await request.close();
        expect(response.statusCode, HttpStatus.ok);
        await response.drain<void>();
      });

      test(
        'allows SSE GET request with bad Origin header to /api/sse',
        () async {
          final sseUri = serverUri
              .resolve(_devToolsSsePath)
              .replace(
                queryParameters: <String, String>{
                  _sseClientIdParam: _sseClientId,
                },
              );
          final request = await client.getUrl(sseUri);
          request.headers
            ..set(HttpHeaders.acceptHeader, _eventStreamMimeType)
            ..set(_originHeader, _evilOrigin);
          final response = await request.close();
          expect(response.statusCode, HttpStatus.ok);
          final socket = await response.detachSocket();
          socket.destroy();
        },
      );
    });
  });

  group('Wildcard bind validation:', () {
    const port = 8181;
    const otherPort = 8182;

    test('validates Host and Origin across wildcard and loopback binds', () {
      for (final (bound, host, expected) in <(String, String, bool)>[
        ('0.0.0.0', '$_lanIpv4:$port', true),
        ('::', '[$_lanIpv6]:$port', true),
        ('::', '$_lanIpv4:$port', true),
        ('0.0.0.0', '$_evilHost:$port', false),
        ('::', '$_evilHost:$port', false),
        ('0.0.0.0', '$_lanIpv4:$otherPort', false),
        ('127.0.0.1', '$_lanIpv4:$port', false),
      ]) {
        expect(
          isAllowedHostHeader(
            host,
            allowedUris: <Uri>[Uri(host: bound, port: port)],
          ),
          expected,
          reason: 'Host $host on bound $bound',
        );
      }

      for (final (bound, host, origin, expected)
          in <(String, String, String, bool)>[
            ('0.0.0.0', '$_lanIpv4:$port', 'http://$_lanIpv4:$port', true),
            ('0.0.0.0', '$_lanIpv4:$port', 'http://localhost:12345', true),
            (
              '0.0.0.0',
              '$_lanIpv4:$port',
              'http://$_crossOriginPublicIp:$port',
              false,
            ),
            (
              '0.0.0.0',
              '127.0.0.1:$port',
              'http://$_crossOriginPublicIp:$port',
              false,
            ),
            (
              '0.0.0.0',
              '$_lanIpv4:$port',
              'http://$_lanIpv4:$otherPort',
              false,
            ),
            ('::', '[$_lanIpv6]:$port', 'http://[$_lanIpv6]:$port', true),
            ('::', '[$_lanIpv6]:$port', 'http://[2001:db8::2]:$port', false),
            ('0.0.0.0', '$_evilHost:$port', 'http://$_evilHost:$port', false),
          ]) {
        expect(
          isAllowedOriginHeader(
            origin,
            allowedUris: <Uri>[Uri(host: bound, port: port)],
            hostHeader: host,
          ),
          expected,
          reason: 'Origin $origin (Host $host) on bound $bound',
        );
      }
    });

    test('enforces wildcard bind rules over HTTP (0.0.0.0)', () async {
      final service = await createDartRuntimeServiceForTest(
        config: DartRuntimeServiceOptions(
          disableAuthCodes: true,
          host: InternetAddress.anyIPv4.address,
          allowedExternalUris: <Uri>{Uri.parse('https://$_proxyAuthority')},
        ),
      );
      final client = HttpClient();
      addTearDown(client.close);
      final port = service.uri.port;
      final uri = Uri(
        scheme: 'http',
        host: InternetAddress.loopbackIPv4.address,
        port: port,
        path: '/',
      );

      Future<int> statusFor(String hostHeader, {String? origin}) async {
        final request = await client.getUrl(uri);
        request.headers.set(HttpHeaders.hostHeader, hostHeader);
        if (origin != null) request.headers.set(_originHeader, origin);
        final response = await request.close();
        await response.drain<void>();
        return response.statusCode;
      }

      expect(await statusFor('$_lanIpv4:$port'), HttpStatus.ok);
      expect(await statusFor('$_evilHost:$port'), HttpStatus.forbidden);
      expect(
        await statusFor('$_lanIpv4:$port', origin: 'http://$_lanIpv4:$port'),
        HttpStatus.ok,
      );
      expect(
        await statusFor(
          '$_lanIpv4:$port',
          origin: 'http://$_crossOriginPublicIp:$port',
        ),
        HttpStatus.forbidden,
      );
      // A Host allowed only via allowedExternalUris is accepted on its own,
      // but must not be accepted as an Origin by the same-authority Host
      // check unless it is also in allowedOrigins (use an explicit port so
      // Origin and the `http://`-parsed Host header share the same port).
      expect(await statusFor(_proxyAuthority), HttpStatus.ok);
      expect(
        await statusFor(_proxyAuthority, origin: 'https://$_proxyAuthority'),
        HttpStatus.forbidden,
      );
    });
  });
}
