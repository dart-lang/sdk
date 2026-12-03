// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies rewinding to a frame which called into the SDK, which then called
// back into the frames being rewound. When the testee is interpreted, the SDK
// frames are compiled code called from and calling back into the interpreter.

import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart';

import 'common/service_test_common.dart';
import 'common/test_helper.dart';
import 'rewind_over_sdk_frames_lib.dart' as testee_lib;

IsolateTest expectGlobal(String expected) =>
    (VmService service, IsolateRef isolateRef) async {
      final isolateId = isolateRef.id!;
      final isolate = await service.getIsolate(isolateId);
      final rootLibId = isolate.libraries!
          .firstWhere((l) => l.uri!.contains('rewind_over_sdk_frames_lib'))
          .id!;
      final result =
          await service.evaluate(isolateId, rootLibId, 'global') as InstanceRef;
      expect(result.valueAsString, expected);
    };

Future<void> rewindToCaller(VmService service, IsolateRef isolateRef) =>
    rewindTo(service, isolateRef, 'caller');

// Rewinds to the frame calling the caller, so the frame called by the target
// is interpreted while compiled frames are above it.
Future<void> rewindToOuter(VmService service, IsolateRef isolateRef) =>
    rewindTo(service, isolateRef, 'outer');

Future<void> rewindTo(
  VmService service,
  IsolateRef isolateRef,
  String name,
) async {
  final isolateId = isolateRef.id!;
  final stack = await service.getStack(isolateId);
  final index = stack.frames!.indexWhere((f) => f.function?.name == name);
  // The SDK frames calling the callback are between it and the target.
  expect(index, greaterThan(1));
  await service.resume(
    isolateId,
    step: StepOption.kRewind,
    frameIndex: index,
  );
}

void main([args = const <String>[]]) => IsolateTestHarness(
      'rewind_over_sdk_frames_lib.dart',
      args,
    )
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_A')
        .addCustomTest(expectGlobal('0'))
        .addCustomTest(rewindToCaller)
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_B')
        .addCustomTest(expectGlobal('0'))
        .resumeIsolate()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_A')
        .addCustomTest(expectGlobal('0'))
        .addCustomTest(rewindToOuter)
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_C')
        .addCustomTest(expectGlobal('0'))
        .resumeIsolate()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_A')
        .addCustomTest(expectGlobal('0'))
        .resumeIsolate()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_D')
        .addCustomTest(expectGlobal('1'))
        .resumeIsolate()
        .run(
      testeeMain: testee_lib.main,
      extraArgs: ['--trace-rewind', ...extraDebuggingArgs],
    );
