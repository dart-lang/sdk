// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies that rewinding over the native frames of an FFI callback is
// refused.

import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart';

import 'common/service_test_common.dart';
import 'common/test_helper.dart';
import 'rewind_over_ffi_callback_lib.dart' as testee_lib;

IsolateTest expectGlobal(String expected) =>
    (VmService service, IsolateRef isolateRef) async {
      final isolateId = isolateRef.id!;
      final isolate = await service.getIsolate(isolateId);
      final rootLibId = isolate.libraries!
          .firstWhere((l) => l.uri!.contains('rewind_over_ffi_callback_lib'))
          .id!;
      final result =
          await service.evaluate(isolateId, rootLibId, 'global') as InstanceRef;
      expect(result.valueAsString, expected);
    };

Future<void> expectRewindRefused(
  VmService service,
  IsolateRef isolateRef,
  String functionName,
  Matcher details,
) async {
  final isolateId = isolateRef.id!;
  final stack = await service.getStack(isolateId);
  final index =
      stack.frames!.indexWhere((f) => f.function?.name == functionName);
  expect(index, greaterThan(0));
  try {
    await service.resume(
      isolateId,
      step: StepOption.kRewind,
      frameIndex: index,
    );
    fail('Unreachable');
  } on RPCError catch (e) {
    expect(e.code, RPCErrorKind.kIsolateCannotBeResumed.code);
    expect(e.details, details);
  }
}

// The frames of the FFI call and callback are above both the caller and the
// frame calling it.
final Matcher overNativeFrames = anyOf(
  contains('as rewinding interpreted frames over frames of native code, '
      'such as FFI calls and callbacks, is not supported'),
  contains('as rewinding compiled frames over native frames is not '
      'supported'),
);

Future<void> rewindToCaller(VmService service, IsolateRef isolateRef) =>
    expectRewindRefused(service, isolateRef, 'caller', overNativeFrames);

Future<void> rewindToTest(VmService service, IsolateRef isolateRef) =>
    expectRewindRefused(service, isolateRef, 'test', overNativeFrames);

void main([args = const <String>[]]) => IsolateTestHarness(
      'rewind_over_ffi_callback_lib.dart',
      args,
    )
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_A')
        .addCustomTest(rewindToCaller)
        .addCustomTest(rewindToTest)
        .resumeIsolate()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_B')
        .addCustomTest(expectGlobal('1'))
        .resumeIsolate()
        .run(
      testeeMain: testee_lib.main,
      extraArgs: ['--trace-rewind', ...extraDebuggingArgs],
    );
