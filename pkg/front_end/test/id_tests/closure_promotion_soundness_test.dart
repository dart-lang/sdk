// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io' show Directory, Platform;

import 'package:_fe_analyzer_shared/src/testing/id_testing.dart'
    show cfeMarker, runTests;
import 'package:front_end/src/api_prototype/experimental_flags.dart';
import 'package:front_end/src/testing/id_testing_helper.dart';
import 'package:kernel/ast.dart';

import 'type_promotion_test.dart';

Future<void> main(List<String> args) async {
  Directory dataDir = new Directory.fromUri(
    Platform.script.resolve(
      '../../../_fe_analyzer_shared/test/flow_analysis/'
      'closure_promotion_soundness/data',
    ),
  );
  await runTests<DartType>(
    dataDir,
    args: args,
    createUriForFileName: createUriForFileName,
    onFailure: onFailure,
    runTest: runTestFor(const TypePromotionDataComputer(), [
      const CfeTestConfig(
        cfeMarker,
        'cfe with experiments',
        explicitExperimentalFlags: const {
          ExperimentalFlag.closureCreationOrder: true,
          ExperimentalFlag.closurePromotionSoundness: true,
        },
      ),
    ]),
  );
}
