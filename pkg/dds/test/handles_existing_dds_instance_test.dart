// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dds/dds.dart';
import 'package:dds/dds_launcher.dart';
import 'package:test/test.dart';

import 'common/test_helper.dart';

void main() {
  late Process process;
  late DartDevelopmentServiceLauncher dds;

  setUp(() async {
    process = await spawnDartProcess(
      'handles_existing_dds_instance_script.dart',
    );
  });

  tearDown(() async {
    await dds.shutdown();
    process.kill();
  });

  test('Handle the VM already having an existing DDS instance', () async {
    // Connect a first DDS instance to the VM Service.
    dds = await DartDevelopmentServiceLauncher.start(
      remoteVmServiceUri: remoteVmServiceUri,
    );

    // Trying to launch a second DDS instance via the CLI launcher should
    // throw ExistingDartDevelopmentServiceException with the first DDS URI.
    await expectLater(
      DartDevelopmentServiceLauncher.start(
        remoteVmServiceUri: remoteVmServiceUri,
      ),
      throwsA(
        isA<ExistingDartDevelopmentServiceException>()
            .having(
              (e) => e.errorCode,
              'errorCode',
              DartDevelopmentServiceException.existingDdsInstanceError,
            )
            .having((e) => e.ddsUri, 'ddsUri', isNotNull)
            .having(
              (e) => e.ddsUri!.scheme,
              'ddsUri.scheme',
              anyOf('http', 'https'),
            )
            .having(
              (e) => e.ddsUri!.path,
              'ddsUri.path',
              isNot(endsWith('/ws')),
            )
            .having((e) => e.ddsUri, 'ddsUri', dds.uri)
            .having(
              (e) => e.toString(),
              'toString()',
              contains('A DDS instance is already connected'),
            ),
      ),
    );
  });
}
