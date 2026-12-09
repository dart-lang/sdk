// Copyright (c) 2013, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import "dart:async";
import "dart:io";

import "package:expect/async_helper.dart";
import "package:expect/expect.dart";

const sendPath = '/path?a=b#c';
const expectedPath = '/path?a=b';

void test(String expected, Map headers) {
  asyncStart();
  HttpServer.bind("localhost", 0).then((server) {
    expected = expected.replaceAll('%PORT', server.port.toString());
    server.listen((request) {
      Expect.equals("$expected$expectedPath", request.requestedUri.toString());
      request.response.close();
    });
    HttpClient client = new HttpClient();
    client
        .get("localhost", server.port, sendPath)
        .then((request) {
          for (var v in headers.keys) {
            if (headers[v] != null) {
              request.headers.set(v, headers[v]);
            } else {
              request.headers.removeAll(v);
            }
          }
          return request.close();
        })
        .then((response) => response.drain())
        .then((_) {
          server.close();
          asyncEnd();
        });
  });
}

/// Send an HTTP request to the server containing an absolute URL
/// (RFC 3986 section 4.3) as allowed by RFC 2616 section 5.1.2.
void testAbsoluteUriInRequest() {
  asyncStart();
  Uri? requestedUri;
  HttpServer.bind("localhost", 0).then((server) {
    server.listen((request) {
      requestedUri = request.requestedUri;
      request.response.close();
    });

    Socket.connect("localhost", server.port).then((socket) {
      socket.write("GET http://google.com/ HTTP/1.1\r\n");
      socket.write("Host: google.com\r\n");
      socket.write("Connection: close\r\n");
      socket.write("\r\n");
      socket.flush().then(
        (_) => socket.drain().then((_) {
          Expect.equals(Uri.http("google.com", "/"), requestedUri);
          socket.close();
          server.close();
          asyncEnd();
        }),
      );
    });
  });
}

Future<void> testInvalidHeaders() async {
  asyncStart();
  final invalidRequests = <String>[
    // Scheme injection via X-Forwarded-Proto.
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Proto: https://attacker.tld/?x=\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Proto: https://u@attacker.tld/\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Proto: \r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Proto: 123\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Proto: https, http\r\n'
        'Connection: close\r\n\r\n',
    // Empty host.
    'GET /admin HTTP/1.1\r\n'
        'Host: \r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: :8080\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Host: \r\n'
        'Connection: close\r\n\r\n',
    // Delimiter and host injection via Host.
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com#\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com/evil\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com?q=1\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: ignored@attacker.tld\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com:80/evil\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com:80#evil\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com:+80\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com:-0\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com:-1\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com: 80\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com:65536\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com:99999999999999999999\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com:abc\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: [::1]/evil\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: [::1]#evil\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: [::1]:80/evil\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: [::1\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: 1::2:80\r\n'
        'Connection: close\r\n\r\n',
    // Delimiter and host injection via X-Forwarded-Host.
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Host: ignored@attacker.tld\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Host: real.example.com#\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Host: real.example.com/evil\r\n'
        'Connection: close\r\n\r\n',
    'GET /admin HTTP/1.1\r\n'
        'Host: real.example.com\r\n'
        'X-Forwarded-Host: real.example.com?q=1\r\n'
        'Connection: close\r\n\r\n',
  ];

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  try {
    Completer<void>? pending;
    server.listen((request) {
      final completer = pending!;
      pending = null;
      try {
        Expect.throwsFormatException(() => request.requestedUri);
        completer.complete();
      } catch (e, s) {
        completer.completeError(e, s);
      }
      request.response.close();
    });

    for (final raw in invalidRequests) {
      final completer = Completer<void>();
      pending = completer;
      final socket = await Socket.connect(
        InternetAddress.loopbackIPv4,
        server.port,
      );
      socket.write(raw);
      await socket.flush();
      await socket.drain();
      await socket.close();

      await completer.future;
    }
  } finally {
    await server.close();
  }
  asyncEnd();
}

Future<void> testRawValidEdgeCases() async {
  asyncStart();
  final cases = <(String, String)>[
    (
      'GET /admin HTTP/1.1\r\n'
          'Host: real.example.com:\r\n'
          'Connection: close\r\n\r\n',
      'http://real.example.com/admin',
    ),
    (
      'GET /admin HTTP/1.1\r\n'
          'Host: real.example.com:80\r\n'
          'Connection: close\r\n\r\n',
      'http://real.example.com/admin',
    ),
    (
      'GET /admin HTTP/1.1\r\n'
          'Host: real.example.com\r\n'
          'X-Forwarded-Proto: HTTPS\r\n'
          'Connection: close\r\n\r\n',
      'https://real.example.com/admin',
    ),
    (
      'GET /admin HTTP/1.1\r\n'
          'Host: [::1]:8080\r\n'
          'Connection: close\r\n\r\n',
      'http://[::1]:8080/admin',
    ),
    (
      'GET /admin HTTP/1.1\r\n'
          'Host: [::1]:\r\n'
          'Connection: close\r\n\r\n',
      'http://[::1]/admin',
    ),
    (
      'GET /admin HTTP/1.1\r\n'
          'Host: real.example.com\r\n'
          'X-Forwarded-Host: [::1]:321\r\n'
          'Connection: close\r\n\r\n',
      'http://[::1]:321/admin',
    ),
    (
      'GET //evil.com:9999/admin?x=1 HTTP/1.1\r\n'
          'Host: real.example.com\r\n'
          'Connection: close\r\n\r\n',
      'http://real.example.com//evil.com:9999/admin?x=1',
    ),
    (
      'GET /path? HTTP/1.1\r\n'
          'Host: real.example.com\r\n'
          'Connection: close\r\n\r\n',
      'http://real.example.com/path?',
    ),
    (
      'GET /a%20b/c%2Fd?k=v%262 HTTP/1.1\r\n'
          'Host: real.example.com\r\n'
          'Connection: close\r\n\r\n',
      'http://real.example.com/a%20b/c%2Fd?k=v%262',
    ),
    (
      'GET /admin HTTP/1.1\r\n'
          'Host: attacker.tld\\real.example.com\r\n'
          'Connection: close\r\n\r\n',
      'http://attacker.tld%5Creal.example.com/admin',
    ),
  ];

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  try {
    Completer<Uri>? pending;
    server.listen((request) {
      final completer = pending!;
      pending = null;
      completer.complete(request.requestedUri);
      request.response.close();
    });

    for (final (raw, expected) in cases) {
      final completer = Completer<Uri>();
      pending = completer;
      final socket = await Socket.connect(
        InternetAddress.loopbackIPv4,
        server.port,
      );
      socket.write(raw);
      await socket.flush();
      await socket.drain();
      await socket.close();

      final uri = await completer.future;
      Expect.equals(expected, uri.toString());
    }
  } finally {
    await server.close();
  }
  asyncEnd();
}

void main() {
  test('http://localhost:%PORT', {});
  test('https://localhost:%PORT', {'x-forwarded-proto': 'https'});
  test('ws://localhost:%PORT', {'x-forwarded-proto': 'ws'});
  test('http://my-host:321', {'x-forwarded-host': 'my-host:321'});
  test('http://localhost:%PORT', {'host': null});
  testAbsoluteUriInRequest();
  testInvalidHeaders();
  testRawValidEdgeCases();
}
