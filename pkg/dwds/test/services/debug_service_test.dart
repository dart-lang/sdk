// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:dwds/src/config/tool_configuration.dart';
import 'package:dwds/src/services/debug_service.dart';
import 'package:test/test.dart';

void main() {
  group('resolveDdsLaunchOptions', () {
    test(
      'returns default port and empty allowlists without urlEncoder',
      () async {
        var findUnusedPortCalled = false;
        final result = await resolveDdsLaunchOptions(
          hostname: 'localhost',
          ddsConfig: DartDevelopmentServiceConfiguration(
            devToolsServerAddress: Uri.parse('http://localhost:9100'),
          ),
          urlEncoder: null,
          findUnusedPort: (_) async {
            findUnusedPortCalled = true;
            return 12345;
          },
        );

        expect(findUnusedPortCalled, isFalse);
        expect(result.port, 0);
        expect(result.allowedExternalUris, isEmpty);
        expect(result.allowedOrigins, isEmpty);
      },
    );

    test(
      'picks an unused port and derives allowlists from urlEncoder',
      () async {
        final encodedInputs = <String>[];
        final result = await resolveDdsLaunchOptions(
          hostname: 'devbox.example.com',
          ddsConfig: DartDevelopmentServiceConfiguration(
            devToolsServerAddress: Uri.parse(
              'http://devbox.example.com:9100/devtools/',
            ),
          ),
          urlEncoder: (url) async {
            encodedInputs.add(url);
            final uri = Uri.parse(url);
            return 'https://${uri.port}-proxy.example.com:443/prefix?foo=bar';
          },
          findUnusedPort: (hostname) async {
            expect(hostname, 'devbox.example.com');
            return 45678;
          },
        );

        expect(encodedInputs, [
          'http://devbox.example.com:45678',
          'http://devbox.example.com:9100/devtools/',
        ]);
        expect(result.port, 45678);
        expect(result.allowedExternalUris, {
          Uri.parse('https://45678-proxy.example.com'),
        });
        expect(result.allowedOrigins, {
          Uri.parse('https://9100-proxy.example.com'),
        });
      },
    );

    test('uses configured port instead of picking an unused port', () async {
      var findUnusedPortCalled = false;
      final result = await resolveDdsLaunchOptions(
        hostname: 'localhost',
        ddsConfig: const DartDevelopmentServiceConfiguration(port: 8181),
        urlEncoder: (url) async {
          final uri = Uri.parse(url);
          return 'https://proxy.example.com:${uri.port}/dds';
        },
        findUnusedPort: (_) async {
          findUnusedPortCalled = true;
          return 9999;
        },
      );

      expect(findUnusedPortCalled, isFalse);
      expect(result.port, 8181);
      expect(result.allowedExternalUris, {
        Uri.parse('https://proxy.example.com:8181'),
      });
      expect(result.allowedOrigins, {
        Uri.parse('https://proxy.example.com:8181'),
      });
    });

    test('returns empty allowlists when urlEncoder leaves scheme and authority '
        'unchanged', () async {
      final result = await resolveDdsLaunchOptions(
        hostname: 'localhost',
        ddsConfig: DartDevelopmentServiceConfiguration(
          port: 8181,
          devToolsServerAddress: Uri.parse('http://localhost:9100'),
        ),
        urlEncoder: (url) async => '$url/extra?a=1',
      );

      expect(result.port, 8181);
      expect(result.allowedExternalUris, isEmpty);
      expect(result.allowedOrigins, isEmpty);
    });

    test('ignores non-HTTP(S) URIs returned by urlEncoder', () async {
      final result = await resolveDdsLaunchOptions(
        hostname: 'localhost',
        ddsConfig: DartDevelopmentServiceConfiguration(
          port: 8181,
          devToolsServerAddress: Uri.parse('http://localhost:9100'),
        ),
        urlEncoder: (url) async => url.replaceFirst('http://', 'ws://proxy-'),
      );

      expect(result.port, 8181);
      expect(result.allowedExternalUris, isEmpty);
      expect(result.allowedOrigins, isEmpty);
    });

    test(
      'preserves explicit allowlists without calling urlEncoder or picking a '
      'port',
      () async {
        var urlEncoderCalled = false;
        var findUnusedPortCalled = false;
        final explicitExternal = {Uri.parse('https://explicit-dds.example')};
        final explicitOrigins = {Uri.parse('https://explicit-dt.example')};

        final result = await resolveDdsLaunchOptions(
          hostname: 'localhost',
          ddsConfig: DartDevelopmentServiceConfiguration(
            devToolsServerAddress: Uri.parse('http://localhost:9100'),
            allowedExternalUris: explicitExternal,
            allowedOrigins: explicitOrigins,
          ),
          urlEncoder: (url) async {
            urlEncoderCalled = true;
            return 'https://encoded.example';
          },
          findUnusedPort: (_) async {
            findUnusedPortCalled = true;
            return 12345;
          },
        );

        expect(urlEncoderCalled, isFalse);
        expect(findUnusedPortCalled, isFalse);
        expect(result.port, 0);
        expect(result.allowedExternalUris, explicitExternal);
        expect(result.allowedOrigins, explicitOrigins);
      },
    );

    test(
      'respects explicit empty allowlists to opt out of urlEncoder derivation',
      () async {
        var urlEncoderCalled = false;
        var findUnusedPortCalled = false;

        final result = await resolveDdsLaunchOptions(
          hostname: 'localhost',
          ddsConfig: DartDevelopmentServiceConfiguration(
            devToolsServerAddress: Uri.parse('http://localhost:9100'),
            allowedExternalUris: const {},
            allowedOrigins: const {},
          ),
          urlEncoder: (url) async {
            urlEncoderCalled = true;
            return 'https://encoded.example';
          },
          findUnusedPort: (_) async {
            findUnusedPortCalled = true;
            return 12345;
          },
        );

        expect(urlEncoderCalled, isFalse);
        expect(findUnusedPortCalled, isFalse);
        expect(result.port, 0);
        expect(result.allowedExternalUris, isEmpty);
        expect(result.allowedOrigins, isEmpty);
      },
    );

    test('binds a real unused port by default when port is 0', () async {
      final result = await resolveDdsLaunchOptions(
        hostname: '127.0.0.1',
        ddsConfig: const DartDevelopmentServiceConfiguration(),
        urlEncoder: (url) async {
          final uri = Uri.parse(url);
          return 'https://${uri.port}-proxy.example.com';
        },
      );

      expect(result.port, isPositive);
      expect(result.allowedExternalUris, {
        Uri.parse('https://${result.port}-proxy.example.com'),
      });
      expect(result.allowedOrigins, {
        Uri.parse('https://${result.port}-proxy.example.com'),
      });
    });

    test('leaves allowedOrigins empty when serveDevTools is false and '
        'devToolsServerAddress is null', () async {
      final result = await resolveDdsLaunchOptions(
        hostname: 'localhost',
        ddsConfig: const DartDevelopmentServiceConfiguration(
          port: 8181,
          serveDevTools: false,
        ),
        urlEncoder: (url) async {
          final uri = Uri.parse(url);
          return 'https://proxy.example.com:${uri.port}/dds';
        },
      );

      expect(result.allowedExternalUris, {
        Uri.parse('https://proxy.example.com:8181'),
      });
      expect(result.allowedOrigins, isEmpty);
    });

    test(
      'reuses explicit allowedExternalUris for allowedOrigins when DDS serves '
      'DevTools',
      () async {
        final explicitExternal = {Uri.parse('https://explicit-dds.example')};
        final result = await resolveDdsLaunchOptions(
          hostname: 'localhost',
          ddsConfig: DartDevelopmentServiceConfiguration(
            allowedExternalUris: explicitExternal,
          ),
          urlEncoder: null,
        );

        expect(result.allowedExternalUris, explicitExternal);
        expect(result.allowedOrigins, explicitExternal);
      },
    );

    test(
      'respects explicit empty allowedOrigins when DDS serves DevTools',
      () async {
        final result = await resolveDdsLaunchOptions(
          hostname: 'localhost',
          ddsConfig: const DartDevelopmentServiceConfiguration(
            port: 8181,
            allowedOrigins: {},
          ),
          urlEncoder: (url) async {
            final uri = Uri.parse(url);
            return 'https://proxy.example.com:${uri.port}/dds';
          },
        );

        expect(result.allowedExternalUris, {
          Uri.parse('https://proxy.example.com:8181'),
        });
        expect(result.allowedOrigins, isEmpty);
      },
    );
  });
}
