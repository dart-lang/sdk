// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// VMOptions=
// VMOptions=--short_socket_read
// VMOptions=--short_socket_write
// VMOptions=--short_socket_read --short_socket_write

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:async_helper/async_helper.dart';
import 'package:expect/expect.dart';

Future<void> testInterimResponses() async {
  for (final responseChunks in [
    [
      'HTTP/1.1 103 Early Hints\r\n'
          'Link: </style.css>; rel=preload; as=style\r\n\r\n'
          'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK',
    ],
    [
      'HTTP/1.1 103 Early Hints\r\n'
          'Link: </style.css>; rel=preload; as=style\r\n\r\n',
      'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK',
    ],
    [
      'HTTP/1.1 102 Processing\r\n\r\n',
      'HTTP/1.1 103 Early Hints\r\nContent-Length: 999\r\n\r\n',
      'HTTP/1.1 100 Continue\r\n\r\n',
      'HTTP/1.1 199 Informational\r\n\r\n',
      'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK',
    ],
  ]) {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((socket) {
      socket.done.ignore();
      final buf = StringBuffer();
      var responded = false;
      socket.listen((data) async {
        buf.write(ascii.decode(data));
        if (!responded && buf.toString().contains('\r\n\r\n')) {
          responded = true;
          try {
            for (final chunk in responseChunks) {
              socket.add(ascii.encode(chunk));
              await socket.flush();
              await Future<void>.delayed(const Duration(milliseconds: 10));
            }
            await socket.close();
          } catch (_) {}
        }
      }, onError: (_) {});
    });

    final client = HttpClient()..maxConnectionsPerHost = 1;
    try {
      final request = await client.getUrl(
        Uri.parse('http://127.0.0.1:${server.port}/'),
      );
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      Expect.equals(HttpStatus.ok, response.statusCode);
      Expect.equals('OK', body);
    } finally {
      client.close(force: true);
      await server.close();
    }
  }
}

Future<void> testProxyNoCrossOriginDesync() async {
  var connections = 0;
  var secondRequestArrivedEarly = false;
  final sockets = <Socket>[];
  final timers = <Timer>[];
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((socket) {
    socket.done.ignore();
    sockets.add(socket);
    connections++;
    final buf = StringBuffer();
    var firstFinalSent = false;
    socket.listen((chunk) {
      buf.write(ascii.decode(chunk));
      while (buf.toString().contains('\r\n\r\n')) {
        final s = buf.toString();
        final idx = s.indexOf('\r\n\r\n');
        final requestLine = s.substring(0, idx).split('\r\n').first;
        buf.clear();
        buf.write(s.substring(idx + 4));
        if (requestLine.contains('attacker.test')) {
          socket.write(
            'HTTP/1.1 103 Early Hints\r\n'
            'Link: </a.css>; rel=preload\r\n\r\n',
          );
          timers.add(
            Timer(const Duration(milliseconds: 100), () {
              firstFinalSent = true;
              socket.write(
                'HTTP/1.1 200 OK\r\n'
                'Content-Length: 16\r\n\r\n'
                'ATTACKER-PAYLOAD',
              );
            }),
          );
        } else if (requestLine.contains('victim.test')) {
          if (!firstFinalSent) {
            secondRequestArrivedEarly = true;
          }
          socket.write(
            'HTTP/1.1 200 OK\r\n'
            'Content-Length: 16\r\n\r\n'
            'REAL-VICTIM-DATA',
          );
        }
      }
    }, onError: (_) {});
  });

  final client = HttpClient()
    ..maxConnectionsPerHost = 1
    ..findProxy = (_) => 'PROXY 127.0.0.1:${server.port}';
  try {
    final req1 = await client.getUrl(Uri.parse('http://attacker.test/a'));
    final res1 = await req1.close();
    final body1 = await res1.transform(utf8.decoder).join();
    Expect.equals(HttpStatus.ok, res1.statusCode);
    Expect.equals('ATTACKER-PAYLOAD', body1);

    final req2 = await client.getUrl(Uri.parse('http://victim.test/secret'));
    final res2 = await req2.close();
    final body2 = await res2.transform(utf8.decoder).join();
    Expect.equals(HttpStatus.ok, res2.statusCode);
    Expect.equals('REAL-VICTIM-DATA', body2);

    Expect.isFalse(secondRequestArrivedEarly);
    Expect.equals(1, connections);
  } finally {
    for (final t in timers) {
      t.cancel();
    }
    client.close(force: true);
    for (final s in sockets) {
      s.destroy();
    }
    await server.close();
  }
}

Future<void> test101WithoutUpgradeNotReused() async {
  var connections = 0;
  final sockets = <Socket>[];
  final timers = <Timer>[];
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((socket) {
    socket.done.ignore();
    sockets.add(socket);
    final connId = ++connections;
    final buf = StringBuffer();
    var responded = false;
    socket.listen((chunk) {
      buf.write(ascii.decode(chunk));
      if (!responded && buf.toString().contains('\r\n\r\n')) {
        responded = true;
        if (connId == 1) {
          socket.write('HTTP/1.1 101 Switching Protocols\r\n\r\n');
          timers.add(
            Timer(const Duration(milliseconds: 50), () {
              try {
                socket.write(
                  'HTTP/1.1 200 OK\r\n'
                  'Content-Length: 16\r\n\r\n'
                  'ATTACKER-PAYLOAD',
                );
              } catch (_) {}
            }),
          );
        } else {
          socket.write(
            'HTTP/1.1 200 OK\r\n'
            'Content-Length: 16\r\n\r\n'
            'REAL-VICTIM-DATA',
          );
        }
      }
    }, onError: (_) {});
  });

  final client = HttpClient()
    ..maxConnectionsPerHost = 1
    ..findProxy = (_) => 'PROXY 127.0.0.1:${server.port}';
  try {
    final req1 = await client.getUrl(Uri.parse('http://attacker.test/a'));
    final res1 = await req1.close();
    await res1.drain<void>();
    Expect.equals(HttpStatus.switchingProtocols, res1.statusCode);

    final req2 = await client.getUrl(Uri.parse('http://victim.test/secret'));
    final res2 = await req2.close();
    final body2 = await res2.transform(utf8.decoder).join();
    Expect.equals(HttpStatus.ok, res2.statusCode);
    Expect.equals('REAL-VICTIM-DATA', body2);
    Expect.equals(2, connections);
  } finally {
    for (final t in timers) {
      t.cancel();
    }
    client.close(force: true);
    for (final s in sockets) {
      s.destroy();
    }
    await server.close();
  }
}

Future<void> testHeadWithInterimResponse() async {
  final sockets = <Socket>[];
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((socket) {
    socket.done.ignore();
    sockets.add(socket);
    final buf = StringBuffer();
    var reqCount = 0;
    socket.listen((chunk) {
      buf.write(ascii.decode(chunk));
      while (buf.toString().contains('\r\n\r\n')) {
        final s = buf.toString();
        final idx = s.indexOf('\r\n\r\n');
        buf.clear();
        buf.write(s.substring(idx + 4));
        reqCount++;
        if (reqCount == 1) {
          socket.write(
            'HTTP/1.1 103 Early Hints\r\n\r\n'
            'HTTP/1.1 200 OK\r\n'
            'Content-Length: 50\r\n\r\n',
          );
        } else {
          socket.write(
            'HTTP/1.1 200 OK\r\n'
            'Content-Length: 5\r\n\r\n'
            'hello',
          );
        }
      }
    }, onError: (_) {});
  });

  final client = HttpClient()..maxConnectionsPerHost = 1;
  try {
    final headReq = await client.headUrl(
      Uri.parse('http://127.0.0.1:${server.port}/'),
    );
    final headRes = await headReq.close();
    final headBody = await headRes.transform(utf8.decoder).join();
    Expect.equals(HttpStatus.ok, headRes.statusCode);
    Expect.equals(50, headRes.contentLength);
    Expect.equals('', headBody);

    final getReq = await client.getUrl(
      Uri.parse('http://127.0.0.1:${server.port}/'),
    );
    final getRes = await getReq.close();
    final getBody = await getRes.transform(utf8.decoder).join();
    Expect.equals(HttpStatus.ok, getRes.statusCode);
    Expect.equals('hello', getBody);
  } finally {
    client.close(force: true);
    for (final s in sockets) {
      s.destroy();
    }
    await server.close();
  }
}

Future<void> testInterimThenCloseFails() async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((socket) {
    socket.done.ignore();
    final buf = StringBuffer();
    var responded = false;
    socket.listen((chunk) async {
      buf.write(ascii.decode(chunk));
      if (!responded && buf.toString().contains('\r\n\r\n')) {
        responded = true;
        try {
          socket.write('HTTP/1.1 103 Early Hints\r\n\r\n');
          await socket.flush();
          await socket.close();
        } catch (_) {}
      }
    }, onError: (_) {});
  });

  final client = HttpClient()..maxConnectionsPerHost = 1;
  try {
    final req = await client.getUrl(
      Uri.parse('http://127.0.0.1:${server.port}/'),
    );
    await asyncExpectThrows<HttpException>(req.close());
  } finally {
    client.close(force: true);
    await server.close();
  }
}

Future<void> testInvalidStatusCodesRejected() async {
  for (final rawResponse in [
    'HTTP/1.1  OK\r\n\r\n',
    'HTTP/1.1 \r\n\r\n',
    'HTTP/1.1 2 OK\r\n\r\n',
    'HTTP/1.1 20 OK\r\n\r\n',
    'HTTP/1.1 20\r\n\r\n',
    'HTTP/1.1 000 OK\r\n\r\n',
    'HTTP/1.1 099 OK\r\n\r\n',
    'HTTP/1.1 2000 OK\r\n\r\n',
    'HTTP/1.1 200X OK\r\n\r\n',
  ]) {
    final sockets = <Socket>[];
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((socket) {
      socket.done.ignore();
      sockets.add(socket);
      final buf = StringBuffer();
      var responded = false;
      socket.listen((chunk) {
        buf.write(ascii.decode(chunk));
        if (!responded && buf.toString().contains('\r\n\r\n')) {
          responded = true;
          socket.write(rawResponse);
        }
      }, onError: (_) {});
    });

    final client = HttpClient()..maxConnectionsPerHost = 1;
    try {
      final req = await client.getUrl(
        Uri.parse('http://127.0.0.1:${server.port}/'),
      );
      await asyncExpectThrows<HttpException>(req.close());
    } finally {
      client.close(force: true);
      for (final s in sockets) {
        s.destroy();
      }
      await server.close();
    }
  }
}

Future<void> main() async {
  asyncStart();
  await testInterimResponses();
  await testProxyNoCrossOriginDesync();
  await test101WithoutUpgradeNotReused();
  await testHeadWithInterimResponse();
  await testInterimThenCloseFails();
  await testInvalidStatusCodesRejected();
  asyncEnd();
}
