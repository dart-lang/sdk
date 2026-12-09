// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/instructions.dart';
import 'package:cfg/utils/misc.dart';
import 'package:native_compiler/back_end/arm64/assembler.dart';
import 'package:native_compiler/back_end/locations.dart';

/// Native calling convention for FFI calls on arm64
/// (Apple arm64 ABI used on macOS and iOS).
final class Arm64FfiCallingConvention {
  /// Register holding the address of the target native function.
  ///
  /// `CallNativeThroughSafepoint` stub expects target in R9.
  static const Register targetReg = R9;

  /// Callee-saved register used to preserve C stack pointer
  /// across the leaf FFI call.
  static const Register leafSavedCStackPointerReg = R25;

  /// Register (or FP register) holding each argument, or `null`
  /// if argument is not passed on a register.
  final List<PhysicalRegister?> argumentLocations;

  /// Offsets of arguments in the outgoing stack arguments area,
  /// or `null` if argument is passed in a register.
  final List<int?> stackArgumentOffsets;

  /// Size of the outgoing stack arguments area in bytes
  /// (not including alignment of the stack pointer).
  final int stackArgumentsSize;

  /// Location of the result of [FfiCall].
  final PhysicalRegister resultLocation;

  Arm64FfiCallingConvention._(
    this.argumentLocations,
    this.stackArgumentOffsets,
    this.stackArgumentsSize,
    this.resultLocation,
  );

  factory Arm64FfiCallingConvention(FfiCall instr) {
    final argumentLocations = <PhysicalRegister?>[];
    final stackArgumentOffsets = <int?>[];
    var numCpuArgRegs = 0;
    var numFpuArgRegs = 0;
    var stackOffset = 0;
    final argumentTypes = instr.argumentTypes;
    for (var i = 0, n = argumentTypes.length; i < n; ++i) {
      final type = argumentTypes[i];
      assert(type != FfiType.voidType);
      // TODO: compound types
      if (instr.isVarArg(i)) {
        // Apple arm64 ABI: variadic arguments are always passed on the
        // stack, each occupying a separate 8-byte aligned stack slot.
        argumentLocations.add(null);
        stackOffset = roundUp(stackOffset, wordSize);
        stackArgumentOffsets.add(stackOffset);
        stackOffset += wordSize;
        continue;
      }
      if (type.isFloatingPoint) {
        if (numFpuArgRegs < abiArgumentFPRegisters.length) {
          argumentLocations.add(abiArgumentFPRegisters[numFpuArgRegs++]);
          stackArgumentOffsets.add(null);
          continue;
        }
      } else {
        if (numCpuArgRegs < abiArgumentRegisters.length) {
          argumentLocations.add(abiArgumentRegisters[numCpuArgRegs++]);
          stackArgumentOffsets.add(null);
          continue;
        }
      }
      argumentLocations.add(null);
      // Apple arm64 ABI: arguments passed on the stack are aligned
      // to their natural alignment and are not extended to 8 bytes.
      final size = type.sizeInBytes;
      stackOffset = roundUp(stackOffset, size);
      stackArgumentOffsets.add(stackOffset);
      stackOffset += size;
    }
    // Stack arguments area is padded to a multiple of 8 bytes.
    stackOffset = roundUp(stackOffset, wordSize);

    final resultLocation = instr.returnType.isFloatingPoint ? V0 : R0;

    return Arm64FfiCallingConvention._(
      argumentLocations,
      stackArgumentOffsets,
      stackOffset,
      resultLocation,
    );
  }
}

extension on FfiType {
  int get sizeInBytes => switch (this) {
    .int8 || .uint8 || .boolean => 1,
    .int16 || .uint16 => 2,
    .int32 || .uint32 || .float32 => 4,
    .int64 || .uint64 || .float64 => 8,
    .pointer || .handle => wordSize,
    .compound => 0,
    .voidType => 0,
  };
}
