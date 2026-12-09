// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/instructions.dart';
import 'package:cfg/utils/misc.dart';
import 'package:native_compiler/back_end/arm64/assembler.dart';
import 'package:native_compiler/back_end/locations.dart';
import 'package:native_compiler/back_end/safepoint.dart';
import 'package:native_compiler/back_end/stack_frame.dart';

/// Stack frame layout used on arm64.
///
/// Currently stack frame has the following layout (stack grows down):
/// ```
///  (stackSlotIndex)
///  |
///  V     [param 1]
///        ...
/// -5     [param N]
///        -------------------------------------------------------------+
///        [saved LR]                                                   |
/// FP ->  [saved FP]                                                   | Fixed frame
///        [Code]                                                       | (numberOfFixedSlots)
///        [saved tagged ObjectPool]                                    |
///        -------------------------------------------------------------+
///  0     [suspend state (only for async/async*/sync* functions)]      |
///        [shadow space for optional parameters]                       |
///        [catch slots (values of local variables for catch blocks)]   |
///  |     [spill slot 0]                                               | Allocated frame
///  V     ...                                                          | (frameSizeInSlots)
///        [spill slot M]                                               |
/// S-1    [outgoing arguments area]                                    |
///        -------------------------------------------------------------+
///        (callee frame)
/// ```
///
/// Stack slots are numbered in the order of growing stack, starting with the
/// slot immediately following fixed frame. This numbering matches the
/// bit numbering in the stack maps used by safepoints.
final class Arm64StackFrame extends StackFrame {
  /// Stack frame alignment in stack slots (words).
  static const int frameSizeAlignmentInSlots = 2;

  /// Number of fixed frame slots; distance between the last parameter
  /// slot and the first spill slot in words.
  static const int numberOfFixedSlots = 4;

  /// Offset of the last parameter slot, relative to FP
  static const int lastParameterOffsetFromFP = 2 * wordSize;

  /// Offset of the saved caller FP relative to FP.
  static const int savedCallerFpOffsetFromFP = 0;

  /// Offset of the saved caller PC relative to FP.
  static const int savedCallerPcOffsetFromFP = 1 * wordSize;

  /// Offset of the Code object relative to FP.
  static const int codeOffsetFromFP = -1 * wordSize;

  /// Offset of the saved pool pointer relative to FP.
  static const int poolPointerOffsetFromFP = -2 * wordSize;

  /// Offset of the 0-th allocated stack slot, relative to FP
  static const int firstSlotOffsetFromFP = -3 * wordSize;

  /// Offset of the suspend state relative to FP, in bytes.
  /// If present, suspend state always occupies the first slot in the frame.
  static const int suspendStateOffsetFromFP = firstSlotOffsetFromFP;

  /// Number of stack slots used by suspend state.
  late final int _suspendStateStackSlots = (function.isSuspendable ? 1 : 0);

  /// Number of stack slots reserved for shadow parameters.
  late final int _shadowParametersStackSlots =
      ((function.hasOptionalPositionalParameters ||
              function.hasNamedParameters) &&
          function.numberOfParameters > argumentRegisters.length)
      ? function.numberOfParameters - argumentRegisters.length
      : 0;

  late final int _reservedStackSlots =
      _suspendStateStackSlots + _shadowParametersStackSlots;

  Arm64StackFrame(super.function) {
    reserveSpillSlots(_reservedStackSlots);
  }

  @override
  int spillSlotSizeInWords(ValueClass valueClass) => switch (valueClass) {
    .object || .int64 || .float64 => 1,
    .simd128 => 2,
  };

  @override
  int spillSlotAlignmentInWords(ValueClass valueClass) => switch (valueClass) {
    .object || .int64 || .float64 => 1,
    .simd128 => 2,
  };

  @override
  int argumentsStackSlots(Instruction instr) {
    // TODO: pass arguments on registers
    switch (instr) {
      case DynamicCall() when !instr.hasTypeArguments:
        // Reserve extra slot to pass default type arguments (in case target method is generic).
        // TODO: pass type arguments on register.
        return instr.inputCount + 1;
      case CallInstruction():
        return instr.inputCount;
      case AllocateClosure():
        return 4; // Result + 3 arguments for AllocateClosure runtime call.
      case AllocateContext():
        return 2; // Result + 1 argument for AllocateContext runtime call.
      case AllocateArray():
        switch (instr.kind) {
          case .oneByteString:
          case .twoByteString:
            return 2; // Result + 1 argument for AllocateOneByteString/AllocateTwoByteString runtime call.
          default:
            return 3; // Result + 2 arguments for AllocateList/AllocateTypedData runtime call.
        }
      case AllocateRecord():
        return 2; // Result + 1 argument for AllocateRecord runtime call.
      case TypeLiteral():
        return 4; // Result + 3 arguments for InstantiateType runtime call.
      case TypeCast():
        return 3; // Result + 2 arguments for TypeError runtime call.
      case TypeTest():
        return 6; // Result + 5 arguments for Instanceof runtime call.
      case Suspend(:var op) when op == .asyncYield || op == .asyncYieldStar:
        return 2; // 2 arguments for _AsyncStarStreamController.add/addStream call.
      case LoadInstanceField() when instr.checkInitialized:
        return 2; // Result + 1 argument for LateFieldAssignedDuringInitializationError/LateFieldNotInitializedError runtime call.
      case StoreInstanceField() when instr.checkNotInitialized:
        return 2; // Result + 1 argument for LateFieldAlreadyInitializedError runtime call.
      case LoadStaticField() when instr.checkInitialized:
        return 2; // Result + 1 argument for LateFieldAssignedDuringInitializationError/LateFieldNotInitializedError runtime call.
      case StoreStaticField() when instr.checkNotInitialized:
        return 2; // Result + 1 argument for LateFieldAlreadyInitializedError runtime call.
      case Throw(kind: .exception):
        return 2; // Result + 1 argument for Throw runtime call.
      case Throw(kind: .rethrowException):
        return 4; // Result + 3 argument for ReThrow runtime call.
      case NullCheck():
        return 1; // Result + 0 arguments for NullCastError runtime call.
      case IndexCheck():
        return 1; // Result for RangeErrorUnboxedInt64 runtime call.
      case InterruptCheck():
        return 1; // Result for InterruptOrStackOverflow runtime call.
      case SubtypeCheck():
        return 6; // Result + 5 arguments for SubtypeCheck call.
      case BinaryIntOp(:var op)
          when op == .truncatingDiv ||
              op == .mod ||
              op == .rem ||
              op == .shiftLeft ||
              op == .shiftRight ||
              op == .unsignedShiftRight:
        return 1; // Result for IntegerDivisionByZeroException/ArgumentErrorUnboxedInt64 runtime call.
      case UnaryDoubleOp(:var op)
          when op == .round || op == .floor || op == .ceil || op == .truncate:
        return 2; // Result + 1 argument for UnsupportedError runtime call.
      case BoxInt():
        return 1; // Result for BoxInt runtime call.
      case BoxDouble():
        return 1; // Result for BoxDouble runtime call.
      case BoxSimd():
        return 1; // Result for BoxFloat32x4/BoxFloat64x2/BoxInt32x4 runtime call.
      case FfiNativeAddress():
        return 3; // 3 arguments for Native._ffi_resolver_function call.
      case FfiCall():
        return instr.numberOfHandleArguments; // Slots for handle arguments.
      default:
        return 0;
    }
  }

  int _slotOffsetFromFP(int stackSlotIndex) =>
      firstSlotOffsetFromFP - stackSlotIndex * wordSize;

  @override
  int offsetFromFP(StackLocation location) {
    assert(isFinalized);
    return _slotOffsetFromFP(
      location.stackSlotIndex + (location is SimdSpillSlot ? 1 : 0),
    );
  }

  int _parameterSlotIndex(int paramIndex) {
    final numParams = function.numberOfParameters;
    assert(0 <= paramIndex && paramIndex < numParams);
    if (function.hasOptionalPositionalParameters ||
        function.hasNamedParameters) {
      assert(paramIndex >= argumentRegisters.length);
      return _suspendStateStackSlots + (paramIndex - argumentRegisters.length);
    } else {
      return -numberOfFixedSlots - numParams + paramIndex;
    }
  }

  @override
  int shadowParameterOffsetFromFP(int paramIndex) {
    assert(
      function.hasOptionalPositionalParameters || function.hasNamedParameters,
    );
    assert(paramIndex >= argumentRegisters.length);
    assert(paramIndex < function.numberOfParameters);
    return _slotOffsetFromFP(_parameterSlotIndex(paramIndex));
  }

  @override
  ParameterStackLocation getParameterSlot(
    int paramIndex,
    RegisterClass registerClass,
  ) {
    return ParameterStackLocation(
      paramIndex,
      _parameterSlotIndex(paramIndex),
      registerClass,
    );
  }

  @override
  late final int frameSizeInSlots = roundUp(
    usedSpillSlots + maxArgumentsStackSlots,
    frameSizeAlignmentInSlots,
  );

  @override
  void recordReservedLocations(Safepoint safepoint) {
    // TODO: unboxed parameters
    safepoint.addLiveStackSlots(0, _reservedStackSlots, isObjectPointer: true);
    // TODO: unboxed catch slots
    for (final slot in catchSlots) {
      safepoint.addLiveStackSlots(
        slot.stackSlotIndex,
        1,
        isObjectPointer: true,
      );
    }
  }
}
