// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dtd/dtd.dart' as dtd_client;
import 'package:dtd_impl/dtd.dart';
import 'package:dtd_impl/src/dtd_connection_info.dart';
import 'package:dtd_impl/src/service/connected_app_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'test_utils.dart';

void main() {
  late Directory tempDir;
  late Map<String, String> env;
  late String dtdScriptPath;

  Future<String> startFakeVmService({Future<void>? delayUpgrade}) async {
    final sockets = <WebSocket>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      if (delayUpgrade != null) {
        await delayUpgrade;
      }
      if (WebSocketTransformer.isUpgradeRequest(request)) {
        final socket = await WebSocketTransformer.upgrade(request);
        sockets.add(socket);
      } else {
        request.response.statusCode = HttpStatus.badRequest;
        await request.response.close();
      }
    });
    addTearDown(() async {
      for (final socket in sockets) {
        await socket.close();
      }
      await server.close(force: true);
    });
    return 'ws://${server.address.address}:${server.port}/ws';
  }

  Future<(Process process, String uri, String secret)> startDtdProcess({
    String? ideName,
    String? workingDirectory,
  }) async {
    final childEnv = <String, String>{...env, 'DASH__IDE_NAME': ?ideName};
    final (process, uri, secret) = await startDtdSubprocess(
      dtdScriptPath: dtdScriptPath,
      env: childEnv,
      workingDirectory: workingDirectory,
    );
    addTearDown(() async {
      process.kill();
      await process.exitCode;
    });
    return (process, uri, secret);
  }

  setUpAll(() async {
    dtdScriptPath = await resolveDtdScriptPath();
    tempDir = Directory.systemTemp.createTempSync('dtd_multi_connected_app_');
    env = createIsolatedDtdEnvironment(tempDir);
  });

  setUp(() {
    DartToolingDaemon.environmentOverride = env;
  });

  tearDown(() {
    DartToolingDaemon.environmentOverride = null;
    clearIsolatedDtdDataHome(env);
  });

  tearDownAll(() {
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('ConnectedApp.getVmServices cross-DTD discovery', () {
    test(
      'returns only local VM services with connection metadata by default',
      () async {
        final workDir1 = Directory(p.join(tempDir.path, 'work1'))..createSync();
        final workDir2 = Directory(p.join(tempDir.path, 'work2'))..createSync();

        final (_, dtdUri1, secret1) = await startDtdProcess(
          ideName: 'VSCode',
          workingDirectory: workDir1.path,
        );
        final (_, dtdUri2, secret2) = await startDtdProcess(
          ideName: 'IntelliJ',
          workingDirectory: workDir2.path,
        );

        final client1 = await dtd_client.DartToolingDaemon.connect(
          Uri.parse(dtdUri1),
        );
        addTearDown(client1.close);
        final client2 = await dtd_client.DartToolingDaemon.connect(
          Uri.parse(dtdUri2),
        );
        addTearDown(client2.close);

        final vmUri1 = await startFakeVmService();
        final vmUri2 = await startFakeVmService();

        await client1.registerVmService(
          uri: vmUri1,
          secret: secret1,
          name: 'app1',
        );
        await client2.registerVmService(
          uri: vmUri2,
          secret: secret2,
          name: 'app2',
        );

        final response = await client1.getVmServices();
        expect(response.vmServicesInfos, hasLength(1));
        final info = response.vmServicesInfos.single;
        expect(info.uri, vmUri1);
        expect(info.name, 'app1');
        expect(info.ideName, 'VSCode');
        final workingDirUri = Uri.parse(info.workingDirectory!);
        expect(workingDirUri.isScheme('file'), isTrue);
        expect(
          Directory.fromUri(workingDirUri).resolveSymbolicLinksSync(),
          workDir1.resolveSymbolicLinksSync(),
        );
        expect(info.workspaceRoots, isEmpty);
      },
    );

    test('aggregates VM services across multiple DTD instances with dynamic '
        'workspaceRoots and ideName when includeOtherDtds is true', () async {
      final workDir1 = Directory(p.join(tempDir.path, 'ide_cwd'))..createSync();
      final workDir2 = Directory(p.join(tempDir.path, 'cli_cwd'))..createSync();
      final workspaceRoot = Directory(p.join(tempDir.path, 'ide_workspace'))
        ..createSync();

      final (_, dtdUri1, secret1) = await startDtdProcess(
        ideName: 'VSCode',
        workingDirectory: workDir1.path,
      );
      final (_, dtdUri2, secret2) = await startDtdProcess(
        workingDirectory: workDir2.path,
      );

      final client1 = await dtd_client.DartToolingDaemon.connect(
        Uri.parse(dtdUri1),
      );
      addTearDown(client1.close);
      final client2 = await dtd_client.DartToolingDaemon.connect(
        Uri.parse(dtdUri2),
      );
      addTearDown(client2.close);

      await client1.setIDEWorkspaceRoots(secret1, <Uri>[workspaceRoot.uri]);

      final vmUri1 = await startFakeVmService();
      final vmUri2 = await startFakeVmService();

      await client1.registerVmService(
        uri: vmUri1,
        secret: secret1,
        name: 'ide_app',
      );
      await client2.registerVmService(
        uri: vmUri2,
        secret: secret2,
        name: 'cli_app',
      );

      // Query from client1 (IDE DTD) with includeOtherDtds: true.
      final fromClient1 = await client1.getVmServices(
        includeOtherDtds: true,
        secret: secret1,
      );
      expect(fromClient1.vmServicesInfos, hasLength(2));

      final localEntry = fromClient1.vmServicesInfos.firstWhere(
        (e) => e.uri == vmUri1,
      );
      expect(localEntry.name, 'ide_app');
      expect(localEntry.ideName, 'VSCode');
      final localWorkingDirUri = Uri.parse(localEntry.workingDirectory!);
      expect(localWorkingDirUri.isScheme('file'), isTrue);
      expect(
        Directory.fromUri(localWorkingDirUri).resolveSymbolicLinksSync(),
        workDir1.resolveSymbolicLinksSync(),
      );
      expect(
        localEntry.workspaceRoots,
        equals(<String>[workspaceRoot.uri.toString()]),
      );

      final peerEntry = fromClient1.vmServicesInfos.firstWhere(
        (e) => e.uri == vmUri2,
      );
      expect(peerEntry.name, 'cli_app');
      expect(peerEntry.ideName, isNull);
      final peerWorkingDirUri = Uri.parse(peerEntry.workingDirectory!);
      expect(peerWorkingDirUri.isScheme('file'), isTrue);
      expect(
        Directory.fromUri(peerWorkingDirUri).resolveSymbolicLinksSync(),
        workDir2.resolveSymbolicLinksSync(),
      );
      expect(peerEntry.workspaceRoots, isEmpty);

      // Query from client2 (CLI DTD) with includeOtherDtds: true to verify
      // dynamic workspaceRoots and ideName on peer DTD are reflected.
      final fromClient2 = await client2.getVmServices(
        includeOtherDtds: true,
        secret: secret2,
      );
      expect(fromClient2.vmServicesInfos, hasLength(2));
      final idePeerEntry = fromClient2.vmServicesInfos.firstWhere(
        (e) => e.uri == vmUri1,
      );
      expect(idePeerEntry.ideName, 'VSCode');
      expect(
        idePeerEntry.workspaceRoots,
        equals(<String>[workspaceRoot.uri.toString()]),
      );
    });

    test(
      'deduplicates identical VM service URIs preserving local entry first',
      () async {
        final (_, dtdUri1, secret1) = await startDtdProcess(ideName: 'VSCode');
        final (_, dtdUri2, secret2) = await startDtdProcess(
          ideName: 'IntelliJ',
        );

        final client1 = await dtd_client.DartToolingDaemon.connect(
          Uri.parse(dtdUri1),
        );
        addTearDown(client1.close);
        final client2 = await dtd_client.DartToolingDaemon.connect(
          Uri.parse(dtdUri2),
        );
        addTearDown(client2.close);

        final sharedVmUri = await startFakeVmService();
        final uniqueVmUri = await startFakeVmService();

        await client1.registerVmService(
          uri: sharedVmUri,
          secret: secret1,
          name: 'local_shared_app',
        );
        await client2.registerVmService(
          uri: sharedVmUri,
          secret: secret2,
          name: 'peer_shared_app',
        );
        await client2.registerVmService(
          uri: uniqueVmUri,
          secret: secret2,
          name: 'peer_unique_app',
        );

        final response = await client1.getVmServices(
          includeOtherDtds: true,
          secret: secret1,
        );
        expect(response.vmServicesInfos, hasLength(2));
        expect(response.vmServicesInfos[0].uri, sharedVmUri);
        expect(response.vmServicesInfos[0].name, 'local_shared_app');
        expect(response.vmServicesInfos[0].ideName, 'VSCode');

        expect(response.vmServicesInfos[1].uri, uniqueVmUri);
        expect(response.vmServicesInfos[1].name, 'peer_unique_app');
        expect(response.vmServicesInfos[1].ideName, 'IntelliJ');
      },
    );

    test('ignores malformed, refused, and stalling peer DTDs and closes late '
        'WebSocket connections', () async {
      // 1. Bind and immediately close a server to get a port that refuses
      // TCP connections.
      final closedServer = await ServerSocket.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      final refusedPort = closedServer.port;
      await closedServer.close();

      // 2. Start an HTTP server that accepts TCP connections and stalls the
      // WebSocket upgrade until [releaseHandshake] completes, tracking when
      // the resulting WebSocket is closed by the timed-out client.
      final releaseHandshake = Completer<void>();
      final lateSocketClosed = Completer<void>();
      final stallingServer = await HttpServer.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      addTearDown(() => stallingServer.close(force: true));
      stallingServer.listen((request) async {
        await releaseHandshake.future;
        if (WebSocketTransformer.isUpgradeRequest(request)) {
          final socket = await WebSocketTransformer.upgrade(request);
          socket.listen(
            (_) {},
            onDone: () {
              if (!lateSocketClosed.isCompleted) {
                lateSocketClosed.complete();
              }
            },
          );
        }
      });

      // 3. Start an HTTP server that completes the WebSocket upgrade
      // immediately but never replies to `ConnectedApp.getVmServices`,
      // verifying that the timeout closes the connected client in `finally`.
      final hangingRpcSocketClosed = Completer<void>();
      final hangingRpcServer = await HttpServer.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      addTearDown(() => hangingRpcServer.close(force: true));
      hangingRpcServer.listen((request) async {
        if (WebSocketTransformer.isUpgradeRequest(request)) {
          final socket = await WebSocketTransformer.upgrade(request);
          socket.listen(
            (_) {},
            onDone: () {
              if (!hangingRpcSocketClosed.isCompleted) {
                hangingRpcSocketClosed.complete();
              }
            },
          );
        }
      });

      // 4. Start a server that returns a malformed `VmServicesResponse` payload
      // (causing `VmServicesResponse.fromDTDResponse` to throw a `TypeError`).
      final malformedPayloadServer = await HttpServer.bind(
        InternetAddress.loopbackIPv4,
        0,
      );
      addTearDown(() => malformedPayloadServer.close(force: true));
      malformedPayloadServer.listen((request) async {
        if (WebSocketTransformer.isUpgradeRequest(request)) {
          final socket = await WebSocketTransformer.upgrade(request);
          socket.listen((data) {
            final msg = jsonDecode(data as String) as Map<String, Object?>;
            socket.add(
              jsonEncode(<String, Object?>{
                'jsonrpc': '2.0',
                'id': msg['id'],
                'result': <String, Object?>{
                  'type': 'VmServicesResponse',
                  'vmServices': 'not-a-list',
                },
              }),
            );
          });
        }
      });

      // 5. Start a healthy peer DTD with a registered VM service.
      final (_, healthyPeerUri, healthySecret) = await startDtdProcess(
        ideName: 'HealthyIDE',
      );
      final healthyClient = await dtd_client.DartToolingDaemon.connect(
        Uri.parse(healthyPeerUri),
      );
      addTearDown(healthyClient.close);
      final healthyVmUri = await startFakeVmService();
      await healthyClient.registerVmService(
        uri: healthyVmUri,
        secret: healthySecret,
        name: 'healthy_peer_app',
      );

      // 6. Start an in-process DTD and inject [ConnectedAppService] with
      // [peerDtdInstancesProvider] returning a malformed URI peer, a malformed
      // response payload peer, the refused peer, the hanging RPC peer, the
      // stalling handshake peer, and the healthy peer.
      final localDtd = await DartToolingDaemon.startService([]);
      addTearDown(() async => await localDtd?.close());
      final localInfo = DTDConnectionInfo(
        wsUri: localDtd!.uri.toString(),
        epoch: 1000,
        pid: pid,
        dartVersion: Platform.version,
        workingDirectory: '/local/cwd',
        workspaceRoots: const <String>['/local/root'],
        ideName: 'LocalIDE',
      );
      localDtd.internalServices[dtd_client
          .ConnectedAppServiceConstants
          .serviceName] = ConnectedAppService(
        connectionInfoProvider: () => localInfo,
        peerDtdInstancesProvider: () => <DTDConnectionInfo>[
          DTDConnectionInfo(
            wsUri: 'http://[::1',
            epoch: 4000,
            pid: 10000,
            dartVersion: Platform.version,
            workingDirectory: '/malformed/cwd',
          ),
          DTDConnectionInfo(
            wsUri:
                'ws://127.0.0.1:${malformedPayloadServer.port}/malformed_body',
            epoch: 3200,
            pid: 10007,
            dartVersion: Platform.version,
            workingDirectory: '/malformed_body/cwd',
          ),
          DTDConnectionInfo(
            wsUri: 'ws://127.0.0.1:$refusedPort/refused',
            epoch: 3000,
            pid: 10001,
            dartVersion: Platform.version,
            workingDirectory: '/refused/cwd',
          ),
          DTDConnectionInfo(
            wsUri: 'ws://127.0.0.1:${hangingRpcServer.port}/hanging_rpc',
            epoch: 2200,
            pid: 10003,
            dartVersion: Platform.version,
            workingDirectory: '/hanging/cwd',
          ),
          DTDConnectionInfo(
            wsUri: 'ws://127.0.0.1:${stallingServer.port}/stalling',
            epoch: 2000,
            pid: 10004,
            dartVersion: Platform.version,
            workingDirectory: '/stalling/cwd',
          ),
          DTDConnectionInfo(
            wsUri: healthyPeerUri,
            epoch: 1500,
            pid: 10005,
            dartVersion: Platform.version,
            workingDirectory: '/healthy/cwd',
            workspaceRoots: const <String>['/healthy/root'],
            ideName: 'HealthyIDE',
          ),
        ],
        secret: localDtd.secret,
        unrestrictedMode: false,
      );

      final localClient = await dtd_client.DartToolingDaemon.connect(
        localDtd.uri!,
      );
      addTearDown(localClient.close);

      final localVmUri = await startFakeVmService();
      await localClient.registerVmService(
        uri: localVmUri,
        secret: localDtd.secret,
        name: 'local_app',
      );

      final response = await localClient.getVmServices(
        includeOtherDtds: true,
        secret: localDtd.secret,
      );
      expect(response.vmServicesInfos, hasLength(2));
      expect(response.vmServicesInfos[0].uri, localVmUri);
      expect(response.vmServicesInfos[0].ideName, 'LocalIDE');
      expect(response.vmServicesInfos[1].uri, healthyVmUri);
      expect(response.vmServicesInfos[1].ideName, 'HealthyIDE');

      // Verify the hanging RPC server's WebSocket was closed in `finally`.
      await hangingRpcSocketClosed.future.timeout(const Duration(seconds: 2));

      // Release the stalling server's WebSocket upgrade and verify the
      // timed-out client immediately closes the late WebSocket.
      releaseHandshake.complete();
      await lateSocketClosed.future.timeout(const Duration(seconds: 2));
    });

    test(
      'handles bidirectional concurrent getVmServices(includeOtherDtds: true) '
      'and concurrent registerVmService without deadlock',
      () async {
        final (_, dtdUri1, secret1) = await startDtdProcess();
        final (_, dtdUri2, secret2) = await startDtdProcess();

        final client1 = await dtd_client.DartToolingDaemon.connect(
          Uri.parse(dtdUri1),
        );
        addTearDown(client1.close);
        final client2 = await dtd_client.DartToolingDaemon.connect(
          Uri.parse(dtdUri2),
        );
        addTearDown(client2.close);

        final vmUri1 = await startFakeVmService();
        final vmUri2 = await startFakeVmService();

        await client1.registerVmService(
          uri: vmUri1,
          secret: secret1,
          name: 'app1',
        );
        await client2.registerVmService(
          uri: vmUri2,
          secret: secret2,
          name: 'app2',
        );

        // Start a registration on client1 whose target VM service delays
        // completing its WebSocket upgrade while getVmServices calls are made.
        final releaseSlowVmUpgrade = Completer<void>();
        final slowVmUri = await startFakeVmService(
          delayUpgrade: releaseSlowVmUpgrade.future,
        );
        final inFlightRegister = client1.registerVmService(
          uri: slowVmUri,
          secret: secret1,
          name: 'slow_app',
        );

        final results = await Future.wait([
          for (var i = 0; i < 5; i++) ...[
            client1.getVmServices(includeOtherDtds: true, secret: secret1),
            client2.getVmServices(includeOtherDtds: true, secret: secret2),
          ],
        ]);

        for (final result in results) {
          expect(
            result.vmServicesInfos.map((e) => e.uri).toSet(),
            equals(<String>{vmUri1, vmUri2}),
          );
        }

        // Complete the in-flight registration and verify subsequent
        // registerVmService calls do not hang (regression test for legacy
        // Mutex.runGuardedWeak lock handoff).
        releaseSlowVmUpgrade.complete();
        await inFlightRegister.timeout(const Duration(seconds: 2));

        final vmUri3 = await startFakeVmService();
        await client1
            .registerVmService(uri: vmUri3, secret: secret1, name: 'app3')
            .timeout(const Duration(seconds: 2));

        final afterRegister = await client1.getVmServices(
          includeOtherDtds: true,
          secret: secret1,
        );
        expect(
          afterRegister.vmServicesInfos.map((e) => e.uri).toSet(),
          equals(<String>{vmUri1, vmUri2, slowVmUri, vmUri3}),
        );
      },
    );

    test('preserves peer metadata and backfills missing metadata from '
        'DTDConnectionInfo for legacy peers', () async {
      Future<String> startMockPeerDtd(
        List<Map<String, Object?>> vmServices,
      ) async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((request) async {
          if (!WebSocketTransformer.isUpgradeRequest(request)) return;
          final socket = await WebSocketTransformer.upgrade(request);
          socket.listen((data) {
            final msg = jsonDecode(data as String) as Map<String, Object?>;
            socket.add(
              jsonEncode(<String, Object?>{
                'jsonrpc': '2.0',
                'id': msg['id'],
                'result': <String, Object?>{
                  'type': 'VmServicesResponse',
                  'vmServices': vmServices,
                },
              }),
            );
          });
        });
        return 'ws://127.0.0.1:${server.port}/ws';
      }

      final legacyWorkDir = Directory(p.join(tempDir.path, 'legacy_cwd'))
        ..createSync();
      final legacyRoot = Directory(p.join(tempDir.path, 'legacy_root'))
        ..createSync();

      final modernPeerUri = await startMockPeerDtd(<Map<String, Object?>>[
        <String, Object?>{
          'uri': 'ws://127.0.0.1:9101/modern',
          'name': 'modern_app',
          'workingDirectory': 'file:///from/peer/cwd/',
          'workspaceRoots': <String>['file:///from/peer/root/'],
          'ideName': 'PeerReportedIDE',
        },
      ]);
      final legacyPeerUri = await startMockPeerDtd(<Map<String, Object?>>[
        <String, Object?>{
          'uri': 'ws://127.0.0.1:9102/legacy',
          'name': 'legacy_app',
        },
      ]);
      final invalidPathPeerUri = await startMockPeerDtd(<Map<String, Object?>>[
        <String, Object?>{
          'uri': 'ws://127.0.0.1:9103/invalid_path',
          'name': 'invalid_path_app',
        },
      ]);

      final localDtd = await DartToolingDaemon.startService([]);
      addTearDown(() async => await localDtd?.close());
      localDtd!.internalServices[dtd_client
          .ConnectedAppServiceConstants
          .serviceName] = ConnectedAppService(
        connectionInfoProvider: () => null,
        peerDtdInstancesProvider: () => <DTDConnectionInfo>[
          DTDConnectionInfo(
            wsUri: modernPeerUri,
            epoch: 3000,
            pid: 20001,
            dartVersion: Platform.version,
            workingDirectory: legacyWorkDir.path,
            workspaceRoots: <String>[legacyRoot.path],
            ideName: 'FallbackIDE',
          ),
          DTDConnectionInfo(
            wsUri: legacyPeerUri,
            epoch: 2000,
            pid: 20002,
            dartVersion: Platform.version,
            workingDirectory: legacyWorkDir.path,
            workspaceRoots: <String>[legacyRoot.path],
            ideName: 'LegacyIDE',
          ),
          DTDConnectionInfo(
            wsUri: invalidPathPeerUri,
            epoch: 1000,
            pid: 20003,
            dartVersion: Platform.version,
            workingDirectory: '',
            workspaceRoots: <String>['relative/root', legacyRoot.path],
          ),
        ],
        secret: localDtd.secret,
        unrestrictedMode: false,
      );

      final localClient = await dtd_client.DartToolingDaemon.connect(
        localDtd.uri!,
      );
      addTearDown(localClient.close);

      final response = await localClient.getVmServices(
        includeOtherDtds: true,
        secret: localDtd.secret,
      );
      expect(response.vmServicesInfos, hasLength(3));

      final modernEntry = response.vmServicesInfos.firstWhere(
        (e) => e.uri == 'ws://127.0.0.1:9101/modern',
      );
      expect(modernEntry.workingDirectory, 'file:///from/peer/cwd/');
      expect(
        modernEntry.workspaceRoots,
        equals(<String>['file:///from/peer/root/']),
      );
      expect(modernEntry.ideName, 'PeerReportedIDE');

      final legacyEntry = response.vmServicesInfos.firstWhere(
        (e) => e.uri == 'ws://127.0.0.1:9102/legacy',
      );
      expect(legacyEntry.workingDirectory, legacyWorkDir.uri.toString());
      expect(
        legacyEntry.workspaceRoots,
        equals(<String>[legacyRoot.uri.toString()]),
      );
      expect(legacyEntry.ideName, 'LegacyIDE');

      final invalidPathEntry = response.vmServicesInfos.firstWhere(
        (e) => e.uri == 'ws://127.0.0.1:9103/invalid_path',
      );
      expect(invalidPathEntry.workingDirectory, isNull);
      expect(
        invalidPathEntry.workspaceRoots,
        equals(<String>[legacyRoot.uri.toString()]),
      );
      expect(invalidPathEntry.ideName, isNull);
    });
  });
}
