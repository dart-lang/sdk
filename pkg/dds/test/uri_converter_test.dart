// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:dds/dds_launcher.dart';
import 'package:path/path.dart' as path;
import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';
import 'common/test_helper.dart';

void main() {
  late Process process;
  DartDevelopmentServiceLauncher? dds;

  setUp(() async {
    process = await spawnDartProcess(
      'get_cached_cpu_samples_script.dart',
      disableServiceAuthCodes: true,
    );
  });

  tearDown(() async {
    await dds?.shutdown();
    process.kill();
  });

  test(
    'DDS can handle basic google3:// paths',
    () async {
      final workspaceRoot = <String>[
        '',
        'workspace',
        'root',
      ].join(Platform.pathSeparator);
      final expectedWorkspaceRoot = path.normalize(
        path.absolute(workspaceRoot),
      );
      dds = await DartDevelopmentServiceLauncher.start(
        remoteVmServiceUri: remoteVmServiceUri,
        google3WorkspaceRoot: workspaceRoot,
      );
      final serviceUri = dds!.wsUri;
      final service = await vmServiceConnectUri(serviceUri.toString());

      IsolateRef isolate;
      while (true) {
        final vm = await service.getVM();
        if (vm.isolates!.isNotEmpty) {
          isolate = vm.isolates!.first;
          try {
            isolate = await service.getIsolate(isolate.id!);
            if ((isolate as Isolate).runnable!) {
              break;
            }
          } on SentinelException {
            // ignore
          }
        }
        await Future<void>.delayed(const Duration(seconds: 1));
      }
      expect(isolate, isNotNull);

      final unresolvedUris = <String>[
        // TODO(b/261234406): Handle `dart:` URIs.
        'dart:io', // dart:io -> file:///workspace/root/io
        'google3://workspace_name/my/script.dart', // google3://workspace_name/my/script.dart -> file:///workspace/root/my/script.dart
        'package:foo/foo.dart', // package:foo/foo.dart -> file:///workspace/root/third_party/dart/foo/lib/foo.dart
      ];
      final result = await service.lookupResolvedPackageUris(
        isolate.id!,
        unresolvedUris,
        local: true,
      );

      expect(
        result.uris?[0],
        Uri.file(path.join(expectedWorkspaceRoot, 'io')).toString(),
      );
      expect(
        result.uris?[1],
        Uri.file(
          path.join(expectedWorkspaceRoot, 'my', 'script.dart'),
        ).toString(),
      );
      expect(
        result.uris?[2],
        Uri.file(
          path.join(
            expectedWorkspaceRoot,
            'third_party',
            'dart',
            'foo',
            'lib',
            'foo.dart',
          ),
        ).toString(),
      );
    },
    timeout: Timeout.none,
  );
}
