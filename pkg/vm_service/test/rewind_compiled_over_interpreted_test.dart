// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies that rewinding to a frame of compiled code is refused when there
// are interpreted frames above it.

import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart';

import 'common/service_test_common.dart';
import 'common/test_helper.dart';
import 'rewind_compiled_over_interpreted_lib.dart' as testee_lib;

Future<void> rewindToSdkFrame(VmService service, IsolateRef isolateRef) async {
  final isolateId = isolateRef.id!;
  final stack = await service.getStack(isolateId);
  final sdkIndex =
      stack.frames!.indexWhere((f) => f.location!.script!.uri!.startsWith(
            'dart:',
          ));
  expect(sdkIndex, greaterThan(0));
  try {
    await service.resume(
      isolateId,
      step: StepOption.kRewind,
      frameIndex: sdkIndex,
    );
    fail('Unreachable');
  } on RPCError catch (e) {
    expect(e.code, RPCErrorKind.kIsolateCannotBeResumed.code);
    expect(
      e.details,
      startsWith(
        'Cannot rewind to frame $sdkIndex as rewinding compiled frames over '
        'interpreted frames is not supported.',
      ),
    );
  }
}

void main([args = const <String>[]]) => IsolateTestHarness(
      'rewind_compiled_over_interpreted_lib.dart',
      args,
    )
        .markDartColonLibrariesDebuggable()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_A')
        .addCustomTest(rewindToSdkFrame)
        .resumeIsolate()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_B')
        .resumeIsolate()
        .run(
      testeeMain: testee_lib.main,
      extraArgs: ['--trace-rewind', ...extraDebuggingArgs],
    );
