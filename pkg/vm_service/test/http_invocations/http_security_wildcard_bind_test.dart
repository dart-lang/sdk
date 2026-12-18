// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

const _childArg = 'child';
const _crossOriginPublicIp = '203.0.113.5';
const _evilHost = 'evil.example.com';
const _lanIpv4 = '192.168.1.123';
const _lanIpv6 = '2001:db8::1';
const _listeningPrefix = 'The Dart VM service is listening on ';
const _originHeader = 'Origin';

Future<({Process? process, Uri? serviceUri, Future<String> stderrFuture})>
    _startVmService({
  required String bindHost,
  required List<String> extraArgs,
}) async {
  final process = await Process.start(Platform.resolvedExecutable, <String>[
    '--disable-dart-dev',
    ...extraArgs,
    '--enable-vm-service=0/$bindHost',
    Platform.script.toFilePath(),
    _childArg,
  ]);
  final uriCompleter = Completer<Uri?>();
  final stdoutSub = process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .listen(
    (line) {
      final index = line.indexOf(_listeningPrefix);
      if (index != -1 && !uriCompleter.isCompleted) {
        uriCompleter.complete(
          Uri.parse(line.substring(index + _listeningPrefix.length).trim()),
        );
      }
    },
    onDone: () {
      if (!uriCompleter.isCompleted) uriCompleter.complete(null);
    },
  );
  final stderrFuture = process.stderr.transform(utf8.decoder).join();
  final serviceUri = await uriCompleter.future.timeout(
    const Duration(seconds: 30),
    onTimeout: () => null,
  );
  await stdoutSub.cancel();
  if (serviceUri == null) {
    process.kill();
    return (process: null, serviceUri: null, stderrFuture: stderrFuture);
  }
  return (process: process, serviceUri: serviceUri, stderrFuture: stderrFuture);
}

Future<int> _statusFor(
  HttpClient client,
  Uri uri,
  String hostHeader, {
  String? origin,
}) async {
  final request = await client.getUrl(uri);
  request.headers.set(HttpHeaders.hostHeader, hostHeader);
  if (origin != null) request.headers.set(_originHeader, origin);
  final response = await request.close();
  await response.drain<void>();
  return response.statusCode;
}

Future<void> _verifyWildcardServer({
  required String bindHost,
  required String connectHost,
  required String validHostIp,
  required String crossOriginIp,
  required List<String> extraArgs,
  bool skipIfUnavailable = false,
}) async {
  final (:process, :serviceUri, :stderrFuture) = await _startVmService(
    bindHost: bindHost,
    extraArgs: extraArgs,
  );
  if (process == null || serviceUri == null) {
    final stderrOutput = (await stderrFuture).trim();
    final details = stderrOutput.isEmpty ? '' : '\n$stderrOutput';
    if (skipIfUnavailable) {
      markTestSkipped(
        'Wildcard bind to $bindHost is unavailable on this host.$details',
      );
      return;
    }
    fail('Failed to start VM service on $bindHost.$details');
  }
  final client = HttpClient();
  addTearDown(() async {
    client.close();
    await process.stdin.close();
    process.kill();
    final stderrOutput = (await stderrFuture).trim();
    if (stderrOutput.isNotEmpty) {
      printOnFailure('VM service stderr ($bindHost):\n$stderrOutput');
    }
  });

  final port = serviceUri.port;
  final getVmUri = serviceUri.replace(host: connectHost).resolve('getVM');
  final validHost = '$validHostIp:$port';
  final crossOrigin = 'http://$crossOriginIp:$port';

  expect(await _statusFor(client, getVmUri, validHost), HttpStatus.ok);
  expect(
    await _statusFor(client, getVmUri, '$_evilHost:$port'),
    HttpStatus.forbidden,
  );
  expect(
    await _statusFor(client, getVmUri, '$validHostIp:${port + 1}'),
    HttpStatus.forbidden,
  );
  expect(
    await _statusFor(client, getVmUri, validHost, origin: 'http://$validHost'),
    HttpStatus.ok,
  );
  expect(
    await _statusFor(
      client,
      getVmUri,
      validHost,
      origin: 'http://localhost:12345',
    ),
    HttpStatus.ok,
  );
  expect(
    await _statusFor(client, getVmUri, validHost, origin: crossOrigin),
    HttpStatus.forbidden,
  );
}

Future<void> main(List<String> args) async {
  if (args.isNotEmpty && args.first == _childArg) {
    // Exit cleanly once the parent closes stdin.
    await stdin.drain<void>();
    return;
  }

  test('direct VM service wildcard IPv4 bind (0.0.0.0)', () async {
    await _verifyWildcardServer(
      bindHost: InternetAddress.anyIPv4.address,
      connectHost: InternetAddress.loopbackIPv4.address,
      validHostIp: _lanIpv4,
      crossOriginIp: _crossOriginPublicIp,
      extraArgs: const <String>['--no-dds'],
    );
  });

  test('direct VM service wildcard IPv6 bind (::)', () async {
    await _verifyWildcardServer(
      bindHost: InternetAddress.anyIPv6.address,
      connectHost: InternetAddress.loopbackIPv6.address,
      validHostIp: '[$_lanIpv6]',
      crossOriginIp: '[2001:db8::2]',
      extraArgs: const <String>['--no-dds'],
      skipIfUnavailable: true,
    );
  });

  test('legacy vmservice_server wildcard IPv4 bind (0.0.0.0)', () async {
    await _verifyWildcardServer(
      bindHost: InternetAddress.anyIPv4.address,
      connectHost: InternetAddress.loopbackIPv4.address,
      validHostIp: _lanIpv4,
      crossOriginIp: _crossOriginPublicIp,
      extraArgs: const <String>[
        '--no-dds',
        '--disable-experimental-vm-service',
      ],
    );
  });
}
