// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dds/dds.dart';
import 'package:dds/dds_launcher.dart';
import 'package:test/test.dart';

// Regression test for https://github.com/flutter/flutter/issues/86361.
void main() {
  test('Shutdown before server startup complete', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((HttpRequest request) async {
      if (WebSocketTransformer.isUpgradeRequest(request)) {
        final ws = await WebSocketTransformer.upgrade(request);
        await ws.close();
        await server.close(force: true);
      } else {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      }
    });
    final uri = Uri(
      scheme: 'http',
      host: server.address.address,
      port: server.port,
    );
    await expectLater(
      DartDevelopmentServiceLauncher.start(remoteVmServiceUri: uri),
      throwsA(isA<DartDevelopmentServiceException>()),
    );
  });

  test('Error shutdown before server startup complete', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final uri = Uri(
      scheme: 'http',
      host: server.address.address,
      port: server.port,
    );
    await server.close(force: true);
    await expectLater(
      DartDevelopmentServiceLauncher.start(remoteVmServiceUri: uri),
      throwsA(isA<DartDevelopmentServiceException>()),
    );
  });

  test('Shutdown during initialization complete', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((HttpRequest request) async {
      if (WebSocketTransformer.isUpgradeRequest(request)) {
        final ws = await WebSocketTransformer.upgrade(request);
        ws.listen((_) async {
          await ws.close();
          await server.close(force: true);
        });
      } else {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      }
    });
    final uri = Uri(
      scheme: 'http',
      host: server.address.address,
      port: server.port,
    );
    await expectLater(
      DartDevelopmentServiceLauncher.start(remoteVmServiceUri: uri),
      throwsA(isA<DartDevelopmentServiceException>()),
    );
  });
}
