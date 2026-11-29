// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';

Future<void> testInvalidReasonPhrases() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final handlerDone = Completer<void>();

  server.listen((HttpRequest request) {
    try {
      final response = request.response;
      response.reasonPhrase = 'Initial';

      void expectRejected(String value, int expectedOffset) {
        Expect.throws<FormatException>(
          () => response.reasonPhrase = value,
          (e) => e.source == value && e.offset == expectedOffset,
        );
        Expect.equals('Initial', response.reasonPhrase);
      }

      // CR/LF response splitting payloads.
      expectRejected('Bad\r\nSet-Cookie: sid=evil', 3);
      expectRejected('Bad\rInjected', 3);
      expectRejected('Bad\nInjected', 3);
      expectRejected('\r', 0);
      expectRejected('\n', 0);

      // Control characters (0x00..0x08, 0x0A..0x1F) and DEL (0x7F).
      for (int c = 0x00; c <= 0x1F; c++) {
        if (c == 0x09) continue; // HTAB is allowed.
        expectRejected('a${String.fromCharCode(c)}b', 1);
      }
      expectRejected('abc\x7F', 3);

      // Code units > 0xFF (including ones whose low byte is CR/LF).
      expectRejected('OK\u010D\u010AX-Injected: yes', 2);
      expectRejected('OK\u010AX-Injected: yes', 2);
      expectRejected('\u0100', 0);
      expectRejected('Snowman \u2603', 8);

      // Once headers are written, StateError takes precedence.
      response.write('ok');
      Expect.throwsStateError(() => response.reasonPhrase = 'Bad\r\nHeader: x');
      response.close();
      handlerDone.complete();
    } catch (e, st) {
      handlerDone.completeError(e, st);
    }
  });

  final client = HttpClient();
  try {
    final req = await client.get('127.0.0.1', server.port, '/');
    final resp = await req.close();
    Expect.equals('Initial', resp.reasonPhrase);
    await resp.drain<void>();
    await handlerDone.future;
  } finally {
    client.close();
    await server.close();
  }
}

Future<void> testValidReasonPhrases() async {
  final allVcharAndObsText = String.fromCharCodes([
    0x09, // HTAB
    for (int c = 0x20; c <= 0x7E; c++) c, // SP and VCHAR
    for (int c = 0x80; c <= 0xFF; c++) c, // obs-text
  ]);
  final cases = <String>[
    '',
    'OK',
    'Custom\tTab Phrase',
    'Caf\u00E9',
    allVcharAndObsText,
  ];

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  int index = 0;
  server.listen((HttpRequest request) {
    request.response
      ..reasonPhrase = cases[index++]
      ..close();
  });

  final client = HttpClient();
  try {
    for (final expected in cases) {
      final req = await client.get('127.0.0.1', server.port, '/');
      final resp = await req.close();
      Expect.equals(expected, resp.reasonPhrase);
      await resp.drain<void>();
    }
  } finally {
    client.close();
    await server.close();
  }
}

Future<void> main() async {
  asyncStart();
  await testInvalidReasonPhrases();
  await testValidReasonPhrases();
  asyncEnd();
}
