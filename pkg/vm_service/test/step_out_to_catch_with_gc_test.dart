// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies that the GC can scan the stack and the breakpoints at each single
// step while stepping from a breakpoint at a throw into the catch clause of a
// caller.

import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart';

import 'common/service_test_common.dart';
import 'common/test_helper.dart';
import 'step_out_to_catch_with_gc_lib.dart' as testee_lib;

// Checks that the calls of thrower in code have return addresses of different
// parity when code is interpreted, as a stale stack pointer only makes the GC
// fail on odd ones, see step_out_to_catch_with_gc_lib.dart.
Future<void> checkReturnAddressParity(
  VmService service,
  IsolateRef isolateRef,
) async {
  final isolateId = isolateRef.id!;
  final stack = await service.getStack(isolateId);
  final caller = stack.frames![1];
  expect(caller.function!.name, 'code');
  final code = await service.getObject(isolateId, caller.code!.id!) as Code;
  // Each instruction is the address, the hex encoding, the human readable
  // form and the object it refers to.
  final disassembly = code.json!['_disassembly'] as List;
  // Only bytecode starts with an Entry instruction, and compiled code keeps
  // no return addresses into bytecode in its frames.
  if (!(disassembly[2] as String).startsWith('Entry')) {
    return;
  }
  final returnAddresses = <int>[];
  for (int i = 0; i + 3 < disassembly.length; i += 4) {
    final instructionText = disassembly[i + 2] as String;
    final object = disassembly[i + 3];
    if (instructionText.startsWith('DirectCall') &&
        object is Map &&
        object['name'] == 'thrower') {
      final address = int.parse(disassembly[i] as String, radix: 16);
      final size =
          (disassembly[i + 1] as String).replaceAll(' ', '').length ~/ 2;
      returnAddresses.add(address + size);
    }
  }
  expect(returnAddresses, hasLength(2), reason: '$disassembly');
  expect(
    returnAddresses[0].isOdd != returnAddresses[1].isOdd,
    isTrue,
    reason:
        'Return addresses ${returnAddresses.map((a) => a.toRadixString(16))} '
        'have the same parity; change the calls in step_out_to_catch_with_gc_lib',
  );
}

// Removes the breakpoints, which uses the bytecode they were set in after the
// GC may have moved it.
Future<void> removeBreakpoints(VmService service, IsolateRef isolateRef) async {
  final isolateId = isolateRef.id!;
  final isolate = await service.getIsolate(isolateId);
  for (final breakpoint in isolate.breakpoints!) {
    await service.removeBreakpoint(isolateId, breakpoint.id!);
  }
}

void main([args = const <String>[]]) => IsolateTestHarness(
      'step_out_to_catch_with_gc_lib.dart',
      args,
    )
        .hasPausedAtStart()
        .setBreakpointAtLine('LINE_A')
        .resumeIsolate()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_A')
        .addCustomTest(checkReturnAddressParity)
        .stepOut()
        .stoppedAtLine('LINE_B')
        .resumeIsolate()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_A')
        .stepOut()
        .stoppedAtLine('LINE_C')
        .addCustomTest(removeBreakpoints)
        .resumeIsolate()
        .run(
      testeeMain: testee_lib.main,
      pauseOnStart: true,
      extraArgs: ['--gc-at-single-step', ...extraDebuggingArgs],
    );
