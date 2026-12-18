// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dart_runtime_service_dds/devtools_server.dart';
import 'package:devtools_shared/devtools_shared.dart';
import 'package:path/path.dart' as path;
import 'package:test/test.dart';

const _anyHost = 'any';
const _appSizeBase = 'base.json';
const _appSizeRoutePrefix = '/#/app-size?appSizeBase=';
const _chromeExecutableEnv = 'CHROME_EXECUTABLE';
const _chromeLaunchErrorPrefix = 'Unable to launch Chrome:';
const _clientListMethod = 'client.list';
const _clientsKey = 'clients';
const _crossOriginPublicIp = '203.0.113.5';
const _eventKey = 'event';
const _evilHost = 'evil.example.com';
const _idKey = 'id';
const _lanIpv4 = '192.168.1.123';
const _methodKey = 'method';
const _missingChromeName = 'missing-chrome';
const _originHeader = 'Origin';
const _readyKey = 'ready';
const _requestId = '1';
const _resultKey = 'result';
const _runnerFileName = 'serve_devtools.dart';
const _serverStartedEvent = 'server.started';
const _tempDirPrefix = 'devtools_server_test_';

const _runnerSource =
    '''
import 'dart:convert';

import 'package:dart_runtime_service_dds/devtools_server.dart';
import 'package:devtools_shared/devtools_shared.dart';
import 'package:shelf/shelf.dart' as shelf;

Future<void> main(List<String> args) async {
  final server = await DevToolsServer().serveDevTools(
    appSizeBase: '$_appSizeBase',
    customDevToolsPath: args.first,
    dtdInfo: DtdInfo(Uri.parse('ws://127.0.0.1:1/')),
    handler: (_) => shelf.Response.ok(''),
    launchBrowser: true,
    machineMode: true,
  );
  print(jsonEncode(<String, Object?>{'$_readyKey': server != null}));
}
''';

void main() {
  test('serveDevTools configures stdin handling when appSizeBase and '
      'launchBrowser are set', () async {
    final tempDir = await Directory.systemTemp.createTemp(_tempDirPrefix);
    addTearDown(() => tempDir.delete(recursive: true));

    final runnerFile = File(path.join(tempDir.path, _runnerFileName));
    await runnerFile.writeAsString(_runnerSource);

    final packageConfig = await Isolate.packageConfig;
    final process = await Process.start(
      Platform.resolvedExecutable,
      <String>[
        if (packageConfig != null) '--packages=${packageConfig.toFilePath()}',
        runnerFile.path,
        tempDir.path,
      ],
      environment: <String, String>{
        ...Platform.environment,
        _chromeExecutableEnv: path.join(tempDir.path, _missingChromeName),
      },
    );
    addTearDown(() async {
      process.kill();
      await process.exitCode;
    });

    final outputLines = <String>[];
    final stderrFuture = process.stderr.transform(utf8.decoder).join();
    final readyCompleter = Completer<void>();
    final responseCompleter = Completer<Map<String, Object?>>();
    Map<String, Object?>? startedEvent;

    final stdoutSub = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          outputLines.add(line);
          if (!line.startsWith('{')) {
            return;
          }
          try {
            final decoded = jsonDecode(line);
            if (decoded is! Map<String, Object?>) {
              return;
            }
            if (decoded case {_eventKey: _serverStartedEvent}) {
              startedEvent = decoded;
            } else if (decoded case {_readyKey: true}) {
              readyCompleter.complete();
            } else if (decoded case {_idKey: _requestId}) {
              responseCompleter.complete(decoded);
            }
          } on FormatException {
            // Ignore non-JSON lines emitted during launch failure output.
          }
        });
    addTearDown(stdoutSub.cancel);

    unawaited(
      process.exitCode.then((code) async {
        if (!readyCompleter.isCompleted) {
          final stderrOutput = await stderrFuture;
          readyCompleter.completeError(
            StateError(
              'Child exited with code $code before ready.\n'
              'stdout:\n${outputLines.join('\n')}\n'
              'stderr:\n$stderrOutput',
            ),
          );
        }
      }),
    );

    await readyCompleter.future;

    final output = outputLines.join('\n');
    expect(
      outputLines.where((line) => line.startsWith(_chromeLaunchErrorPrefix)),
      hasLength(1),
      reason: output,
    );
    expect(output, contains('$_appSizeRoutePrefix$_appSizeBase'));
    expect(startedEvent, isNotNull, reason: output);

    process.stdin.writeln(
      jsonEncode(<String, Object?>{
        _idKey: _requestId,
        _methodKey: _clientListMethod,
      }),
    );
    await process.stdin.flush();

    final response = await responseCompleter.future;
    expect(response[_resultKey], <String, Object?>{_clientsKey: <Object?>[]});
  });

  test('serveDevTools enforces wildcard bind rules for --host any', () async {
    final server = (await DevToolsServer().serveDevTools(
      enableStdinCommands: false,
      dtdInfo: DtdInfo(Uri.parse('ws://127.0.0.1:0')),
      hostname: _anyHost,
    ))!;
    final client = HttpClient();
    addTearDown(() async {
      client.close();
      await server.close(force: true);
    });
    final port = server.port;
    final connectHost = server.address == InternetAddress.anyIPv6
        ? InternetAddress.loopbackIPv6.address
        : InternetAddress.loopbackIPv4.address;
    final pingUri = Uri(
      scheme: 'http',
      host: connectHost,
      port: port,
      path: 'api/ping',
    );

    Future<int> statusFor(String hostHeader, {String? origin}) async {
      final request = await client.getUrl(pingUri);
      request.headers.set(HttpHeaders.hostHeader, hostHeader);
      if (origin != null) request.headers.set(_originHeader, origin);
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode;
    }

    expect(await statusFor('$_lanIpv4:$port'), HttpStatus.ok);
    expect(await statusFor('$_anyHost:$port'), HttpStatus.forbidden);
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
  });
}
