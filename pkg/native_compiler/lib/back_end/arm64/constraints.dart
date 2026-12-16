// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/instructions.dart';
import 'package:cfg/ir/types.dart';
import 'package:kernel/ast.dart' as ast;
import 'package:native_compiler/back_end/arm64/assembler.dart';
import 'package:native_compiler/back_end/arm64/ffi_calling_convention.dart';
import 'package:native_compiler/back_end/arm64/stub_code_generator.dart';
import 'package:native_compiler/back_end/constraints.dart';
import 'package:native_compiler/back_end/locations.dart';
import 'package:native_compiler/back_end/safepoint.dart';
import 'package:native_compiler/back_end/stack_frame.dart';
import 'package:native_compiler/runtime/type_utils.dart';

/// Defines arm64 register allocation contraints for
/// inputs/outputs/temporaries of the IR instructions.
final class Arm64Constraints extends Constraints {
  // TODO: enable returning unboxed FP values on FP register.
  static const bool returnFPValuesOnFPRegister = false;

  final StackFrame stackFrame;

  late final allRegisters = <PhysicalRegister>[
    ...getAllocatableRegisters(),
    ...getAllocatableFPRegisters(),
  ];
  // TODO:add callee-save registers
  late final volatileRegisters = allRegisters;

  late final volatileRegistersExceptReturnReg = volatileRegistersExcept(
    returnReg,
  );
  late final volatileRegistersExceptFPReturnReg = volatileRegistersExcept(
    returnFPReg,
  );

  List<Constraint?>? _parameters;

  Arm64Constraints(super.unboxing, this.stackFrame);

  @override
  int getNumberOfRegisters() => numberOfRegisters;

  @override
  List<Register> getAllocatableRegisters() => allocatableRegisters;

  @override
  int getNumberOfFPRegisters() => numberOfFPRegisters;

  @override
  List<FPRegister> getAllocatableFPRegisters() => allocatableFPRegisters;

  List<PhysicalRegister> volatileRegistersExcept(PhysicalRegister reg) => [
    for (final r in volatileRegisters)
      if (r != reg) r,
  ];

  List<PhysicalRegister> allRegistersExcept(
    Constraint? result,
    List<Constraint?> inputs,
  ) => [
    for (final r in allRegisters)
      if (r != result && !inputs.contains(r)) r,
  ];

  // TODO: pass arguments on registers
  // TODO: add callee-save registers
  InstructionConstraints callConstraints(CallInstruction instr) {
    final resultReg = (returnFPValuesOnFPRegister && instr.type is DoubleType)
        ? returnFPReg
        : returnReg;
    return InstructionConstraints(
      resultReg,
      List<Constraint?>.generate(
        instr.inputCount,
        (int i) => anyLocationOrImmediate(instr.inputDefAt(i)),
      ),
      const [],
      Safepoint(),
      (resultReg == returnFPReg)
          ? volatileRegistersExceptFPReturnReg
          : volatileRegistersExceptReturnReg,
    );
  }

  // TODO: pass arguments on registers
  Constraint parameterConstraint(Parameter instr) {
    final paramIndex = instr.variable.index;
    final function = instr.graph.function;
    final numParams = function.numberOfParameters;
    assert(0 <= paramIndex && paramIndex < numParams);
    Constraint? paramConstraint = _parameters?[paramIndex];
    if (paramConstraint != null) {
      return paramConstraint;
    }
    if (paramIndex == 0 && function.hasOptionalFunctionTypeParameters) {
      // Optional function type arguments are loaded to the register
      // in the prologue.
      paramConstraint = argumentRegisters[0];
    } else if (function.hasOptionalPositionalParameters ||
        function.hasNamedParameters) {
      if (paramIndex < argumentRegisters.length) {
        paramConstraint = argumentRegisters[paramIndex];
      } else {
        paramConstraint = stackFrame.getParameterSlot(
          paramIndex,
          registerClass(instr, unboxing),
        );
      }
    } else {
      paramConstraint = stackFrame.getParameterSlot(
        paramIndex,
        registerClass(instr, unboxing),
      );
    }
    final parameters = (_parameters ??= List<Constraint?>.filled(
      numParams,
      null,
    ));
    parameters[paramIndex] = paramConstraint;
    return paramConstraint;
  }

  @override
  InstructionConstraints? visitBranch(Branch instr) =>
      const InstructionConstraints(null, [anyCpuRegister]);

  @override
  InstructionConstraints? visitCompareAndBranch(CompareAndBranch instr) =>
      InstructionConstraints(
        null,
        instr.op.isDoubleComparison
            ? const [anyFpuRegister, anyFpuRegister]
            : [anyCpuRegister, anyRegisterOrImmediate(instr.right)],
      );

  @override
  InstructionConstraints? visitComparison(Comparison instr) {
    final op = instr.op;
    if (op == .identical || op == .notIdentical) {
      return const InstructionConstraints(
        anyCpuRegister,
        [anyCpuRegister, anyCpuRegister],
        [anyCpuRegister, anyCpuRegister],
      );
    } else {
      return InstructionConstraints(
        anyCpuRegister,
        op.isDoubleComparison
            ? [anyFpuRegister, anyFpuRegisterOrZero(instr.right)]
            : [anyCpuRegister, anyRegisterOrImmediate(instr.right)],
      );
    }
  }

  @override
  InstructionConstraints? visitReturn(Return instr) =>
      InstructionConstraints(null, [
        (returnFPValuesOnFPRegister &&
                instr.graph.function.returnType is DoubleType)
            ? returnFPReg
            : returnReg,
      ]);

  @override
  InstructionConstraints? visitDirectCall(DirectCall instr) =>
      callConstraints(instr);

  @override
  InstructionConstraints? visitInterfaceCall(InterfaceCall instr) =>
      callConstraints(instr);

  @override
  InstructionConstraints? visitClosureCall(ClosureCall instr) =>
      callConstraints(instr);

  @override
  InstructionConstraints? visitDynamicCall(DynamicCall instr) =>
      callConstraints(instr);

  @override
  InstructionConstraints? visitExternalCall(ExternalCall instr) =>
      callConstraints(instr);

  @override
  InstructionConstraints? visitParameter(Parameter instr) {
    Constraint result;
    if (instr.isFunctionParameter) {
      result = parameterConstraint(instr);
    } else {
      final variable = instr.variable;
      if (variable.isExceptionVariable) {
        result = exceptionObjectReg;
      } else if (variable.isStackTraceVariable) {
        result = stackTraceObjectReg;
      } else {
        assert(instr.hasExceptionalInputs);
        result = stackFrame.getCatchSlot(variable);
      }
    }
    return InstructionConstraints(result, const []);
  }

  @override
  InstructionConstraints? visitLoadLocal(LoadLocal instr) =>
      throw 'Unexpected LoadLocal';

  @override
  InstructionConstraints? visitStoreLocal(StoreLocal instr) =>
      throw 'Unexpected StoreLocal';

  @override
  InstructionConstraints? visitExceptionalInput(ExceptionalInput instr) =>
      InstructionConstraints(null, [anyLocationOrImmediate(instr.value)]);

  @override
  InstructionConstraints? visitLoadInstanceField(LoadInstanceField instr) {
    if (instr.checkInitialized) {
      final inputs = const [R1];
      return InstructionConstraints(
        returnReg,
        inputs,
        // TODO: save registers on slow path
        allRegistersExcept(returnReg, inputs),
        Safepoint(),
      );
    }
    return const InstructionConstraints(anyCpuRegister, [anyCpuRegister]);
  }

  @override
  InstructionConstraints? visitStoreInstanceField(StoreInstanceField instr) {
    if (instr.checkNotInitialized) {
      final inputs = allocatableRegisters.take(instr.inputCount).toList();
      return InstructionConstraints(
        null,
        inputs,
        // TODO: save registers on slow path
        allRegistersExcept(null, inputs),
        Safepoint(),
      );
    }
    return InstructionConstraints(
      null,
      const [anyCpuRegister, anyCpuRegister],
      const [anyCpuRegister, anyCpuRegister],
      Safepoint(), // For write barrier slow path.
    );
  }

  @override
  InstructionConstraints? visitLoadStaticField(LoadStaticField instr) =>
      instr.checkInitialized
      ? InstructionConstraints(
          returnReg,
          const [],
          // TODO: save registers on slow path
          volatileRegistersExceptReturnReg,
          Safepoint(),
        )
      : const InstructionConstraints(anyCpuRegister, [], [
          anyCpuRegister,
          anyCpuRegister,
        ]);

  @override
  InstructionConstraints? visitStoreStaticField(StoreStaticField instr) {
    if (instr.checkNotInitialized) {
      final inputs = allocatableRegisters.take(instr.inputCount).toList();
      return InstructionConstraints(
        null,
        inputs,
        // TODO: save registers on slow path
        allRegistersExcept(null, inputs),
        Safepoint(),
      );
    }
    return const InstructionConstraints(
      null,
      [anyCpuRegister],
      [anyCpuRegister, anyCpuRegister],
    );
  }

  @override
  InstructionConstraints? visitLoadExternalField(LoadExternalField instr) =>
      InstructionConstraints(anyCpuRegister, [
        if (instr.hasObject) anyCpuRegister,
      ]);

  @override
  InstructionConstraints? visitStoreExternalField(StoreExternalField instr) =>
      InstructionConstraints(null, [
        if (instr.hasObject) anyCpuRegister,
        anyCpuRegister,
      ]);

  @override
  InstructionConstraints? visitLoadArrayElement(LoadArrayElement instr) =>
      switch (instr.kind) {
        .float32List ||
        .float32ListView ||
        .float32ByteData ||
        .float64List ||
        .float64ListView ||
        .float64ByteData ||
        .float32x4List ||
        .float32x4ListView ||
        .float32x4ByteData ||
        .float64x2List ||
        .float64x2ListView ||
        .float64x2ByteData ||
        .int32x4List ||
        .int32x4ListView ||
        .int32x4ByteData => InstructionConstraints(anyFpuRegister, [
          anyCpuRegister,
          anyRegisterOrImmediate(instr.inputDefAt(1)),
        ]),
        _ => InstructionConstraints(anyCpuRegister, [
          anyCpuRegister,
          anyRegisterOrImmediate(instr.inputDefAt(1)),
        ]),
      };

  @override
  InstructionConstraints? visitStoreArrayElement(StoreArrayElement instr) =>
      switch (instr.kind) {
        .fixedLengthList => InstructionConstraints(
          null,
          [anyCpuRegister, anyRegisterOrImmediate(instr.index), anyCpuRegister],
          const [anyCpuRegister, anyCpuRegister, WriteBarrierStub.slotReg],
          Safepoint(), // For write barrier.
        ),
        .uint8ClampedList || .uint8ClampedListView => InstructionConstraints(
          null,
          [anyCpuRegister, anyRegisterOrImmediate(instr.index), anyCpuRegister],
          const [anyCpuRegister],
        ),
        .float32List ||
        .float32ListView ||
        .float32ByteData ||
        .float64List ||
        .float64ListView ||
        .float64ByteData ||
        .float32x4List ||
        .float32x4ListView ||
        .float32x4ByteData ||
        .float64x2List ||
        .float64x2ListView ||
        .float64x2ByteData ||
        .int32x4List ||
        .int32x4ListView ||
        .int32x4ByteData => InstructionConstraints(null, [
          anyCpuRegister,
          anyRegisterOrImmediate(instr.index),
          anyFpuRegister,
        ]),
        _ => InstructionConstraints(null, [
          anyCpuRegister,
          anyRegisterOrImmediate(instr.index),
          anyCpuRegister,
        ]),
      };

  @override
  InstructionConstraints? visitLoadExternalArrayElement(
    LoadExternalArrayElement instr,
  ) => const InstructionConstraints(anyCpuRegister, [
    anyCpuRegister,
    anyCpuRegister,
  ]);

  @override
  InstructionConstraints? visitCopyArrayElements(CopyArrayElements instr) {
    final inputs = allocatableRegisters.take(instr.inputCount).toList();
    return InstructionConstraints(
      null,
      inputs,
      // TODO: save registers on slow path
      allRegistersExcept(null, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitThrow(Throw instr) {
    final inputs = allocatableRegisters.take(instr.inputCount).toList();
    return InstructionConstraints(
      null,
      inputs,
      allRegistersExcept(null, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitNullCheck(NullCheck instr) =>
      InstructionConstraints(anyCpuRegister, [anyCpuRegister], [], Safepoint());

  @override
  InstructionConstraints? visitInterruptCheck(InterruptCheck instr) =>
      InstructionConstraints(
        null,
        [],
        // TODO: save live registers on slow path instead of clobbering them.
        allRegisters,
        Safepoint(),
      );

  @override
  InstructionConstraints? visitIndexCheck(IndexCheck instr) =>
      InstructionConstraints(
        anyCpuRegister,
        [anyCpuRegister, anyCpuRegister],
        [],
        Safepoint(),
      );

  @override
  InstructionConstraints? visitSubtypeCheck(SubtypeCheck instr) {
    final inputs = allocatableRegisters.take(instr.inputCount).toList();

    return InstructionConstraints(
      null,
      inputs,
      allRegistersExcept(null, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitTypeCast(TypeCast instr) {
    final callsTypeTestingStub =
        instr.isChecked && getSpecializedTypeCheck(instr.testedType) == null;
    if (callsTypeTestingStub) {
      final inputs = [
        TypeTestingStub.instanceReg,
        if (instr.inputCount > 1) ...const [
          TypeTestingStub.instantiatorTypeArgumentsReg,
          TypeTestingStub.functionTypeArgumentsReg,
        ],
      ];
      return InstructionConstraints(
        TypeTestingStub.instanceReg,
        inputs,
        // Type testing stub can call runtime without preserving registers.
        // TODO: save registers on slow path
        allRegistersExcept(TypeTestingStub.instanceReg, inputs),
        Safepoint(),
      );
    }
    return InstructionConstraints(
      anyCpuRegister,
      [
        anyCpuRegister,
        if (instr.inputCount > 1) ...[
          anyRegisterOrImmediate(instr.inputDefAt(1)),
          anyRegisterOrImmediate(instr.inputDefAt(2)),
        ],
      ],
      const [],
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitTypeTest(TypeTest instr) {
    final callsSubtypeTestCacheStub =
        getSpecializedTypeCheck(instr.testedType) == null;
    if (callsSubtypeTestCacheStub) {
      final inputs = [
        SubtypeTestCacheStub.instanceReg,
        if (instr.inputCount > 1) ...const [
          SubtypeTestCacheStub.instantiatorTypeArgumentsReg,
          SubtypeTestCacheStub.functionTypeArgumentsReg,
        ],
      ];
      return InstructionConstraints(
        SubtypeTestCacheStub.subtypeTestCacheResultReg,
        inputs,
        // TODO: save registers on slow path
        allRegistersExcept(
          SubtypeTestCacheStub.subtypeTestCacheResultReg,
          inputs,
        ),
        Safepoint(),
      );
    }
    return InstructionConstraints(anyCpuRegister, [
      anyCpuRegister,
      if (instr.inputCount > 1) ...[
        anyRegisterOrImmediate(instr.inputDefAt(1)),
        anyRegisterOrImmediate(instr.inputDefAt(2)),
      ],
    ]);
  }

  @override
  InstructionConstraints? visitTypeArguments(TypeArguments instr) {
    final inputs = const [
      InstantiateTypeArgumentsStub.instantiatorTypeArgumentsReg,
      InstantiateTypeArgumentsStub.functionTypeArgumentsReg,
    ];
    return InstructionConstraints(
      InstantiateTypeArgumentsStub.resultTypeArgumentsReg,
      inputs,
      // TODO: save registers on slow ptah
      allRegistersExcept(
        InstantiateTypeArgumentsStub.resultTypeArgumentsReg,
        inputs,
      ),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitTypeLiteral(TypeLiteral instr) {
    final type = instr.uninstantiatedType;
    final callsRuntime =
        type is! ast.TypeParameterType || type.nullability == .nullable;
    if (callsRuntime) {
      final inputs = const [R1, R2];
      return InstructionConstraints(
        R0,
        inputs,
        allRegistersExcept(R0, inputs),
        Safepoint(),
      );
    }
    return const InstructionConstraints(anyCpuRegister, [
      anyCpuRegister,
      anyCpuRegister,
    ]);
  }

  @override
  InstructionConstraints? visitAllocateObject(AllocateObject instr) {
    final inputs = [
      if (instr.hasTypeArguments) AllocationStub.typeArgumentsReg,
    ];
    return InstructionConstraints(
      AllocationStub.resultReg,
      inputs,
      // TODO: save registers on slow path
      allRegistersExcept(AllocationStub.resultReg, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitAllocateClosure(AllocateClosure instr) =>
      InstructionConstraints(
        AllocationStub.resultReg,
        [],
        // TODO: save registers on slow path
        allRegistersExcept(AllocationStub.resultReg, []),
        Safepoint(),
      );

  @override
  InstructionConstraints? visitAllocateContext(AllocateContext instr) =>
      InstructionConstraints(
        AllocationStub.resultReg,
        [],
        // TODO: save registers on slow path
        allRegistersExcept(AllocationStub.resultReg, []),
        Safepoint(),
      );

  @override
  InstructionConstraints? visitAllocateArray(AllocateArray instr) {
    final inputs = [
      if (instr.hasTypeArguments) AllocationStub.typeArgumentsReg,
      registerOrImmediate(AllocationStub.lengthReg, instr.length),
    ];
    return InstructionConstraints(
      AllocationStub.resultReg,
      inputs,
      // TODO: save registers on slow path
      allRegistersExcept(AllocationStub.resultReg, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitAllocateRecord(AllocateRecord instr) =>
      InstructionConstraints(
        AllocationStub.resultReg,
        [],
        // TODO: save registers on slow path
        allRegistersExcept(AllocationStub.resultReg, []),
        Safepoint(),
      );

  @override
  InstructionConstraints? visitBoxInt(BoxInt instr) {
    final inputs = [allocatableRegisters.where((r) => r != returnReg).first];
    return InstructionConstraints(
      returnReg,
      inputs,
      // TODO: save registers on slow path
      allRegistersExcept(returnReg, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitBoxDouble(BoxDouble instr) {
    final inputs = [allocatableFPRegisters.first];
    return InstructionConstraints(
      returnReg,
      inputs,
      // TODO: save registers on slow path
      allRegistersExcept(returnReg, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitBoxSimd(BoxSimd instr) {
    final inputs = [allocatableFPRegisters.first];
    return InstructionConstraints(
      returnReg,
      inputs,
      // TODO: save registers on slow path
      allRegistersExcept(returnReg, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitUnboxInt(UnboxInt instr) =>
      const InstructionConstraints(anyCpuRegister, [anyCpuRegister]);

  @override
  InstructionConstraints? visitUnboxDouble(UnboxDouble instr) =>
      const InstructionConstraints(anyFpuRegister, [anyCpuRegister]);

  @override
  InstructionConstraints? visitUnboxSimd(UnboxSimd instr) =>
      const InstructionConstraints(anyFpuRegister, [anyCpuRegister]);

  static Constraint _simdRegConstraint(CType type) => switch (type) {
    IntType() || BoolType() => anyCpuRegister,
    DoubleType() || SimdType() => anyFpuRegister,
    _ => throw 'Unexpected SIMD operand type $type',
  };

  @override
  InstructionConstraints? visitSimdOp(SimdOp instr) {
    final op = instr.op;
    final result = _simdRegConstraint(op.resultType);
    switch (op) {
      case .float32x4Reciprocal || .float32x4ReciprocalSqrt:
        return InstructionConstraints(
          result,
          const [anyFpuRegister],
          const [anyFpuRegister],
        );
      case .int32x4Select:
        return InstructionConstraints(
          result,
          const [anyFpuRegister, anyFpuRegister, anyFpuRegister],
          const [anyFpuRegister],
        );
      case .int32x4Shl || .int32x4ShrS || .int32x4ShrU:
        return InstructionConstraints(result, [
          anyFpuRegister,
          instr.constantShiftCount != null ? null : anyCpuRegister,
        ]);
      case .float32x4Shuffle || .int32x4Shuffle:
        final isConstMask = instr.constantShuffleMask != null;
        return InstructionConstraints(result, [
          anyFpuRegister,
          isConstMask ? null : anyCpuRegister,
        ], isConstMask ? const [] : const [anyCpuRegister, anyCpuRegister]);
      case .float32x4ShuffleMix || .int32x4ShuffleMix:
        final isConstMask = instr.constantShuffleMask != null;
        return InstructionConstraints(
          result,
          [anyFpuRegister, anyFpuRegister, isConstMask ? null : anyCpuRegister],
          isConstMask
              ? const []
              : const [anyCpuRegister, anyCpuRegister, anyFpuRegister],
        );
      default:
        return InstructionConstraints(result, [
          for (final type in op.inputTypes) _simdRegConstraint(type),
        ]);
    }
  }

  @override
  InstructionConstraints? visitBinaryIntOp(BinaryIntOp instr) =>
      switch (instr.op) {
        .truncatingDiv || .rem => InstructionConstraints(
          anyCpuRegister,
          const [anyCpuRegister, anyCpuRegister],
          const [],
          instr.right.canBeZero ? Safepoint() : null,
        ),
        .mod => InstructionConstraints(
          anyCpuRegister,
          const [anyCpuRegister, anyCpuRegister],
          const [anyCpuRegister],
          instr.right.canBeZero ? Safepoint() : null,
        ),
        .shiftLeft ||
        .shiftRight ||
        .unsignedShiftRight => InstructionConstraints(
          anyCpuRegister,
          [anyCpuRegister, anyRegisterOrImmediate(instr.right)],
          const [],
          instr.right.canBeNegative ? Safepoint() : null,
        ),
        _ => InstructionConstraints(anyCpuRegister, [
          anyCpuRegister,
          anyRegisterOrImmediate(instr.right),
        ]),
      };

  @override
  InstructionConstraints? visitUnaryIntOp(UnaryIntOp instr) =>
      switch (instr.op) {
        .toDouble => const InstructionConstraints(anyFpuRegister, [
          anyCpuRegister,
        ]),
        .hash => const InstructionConstraints(
          anyCpuRegister,
          [anyCpuRegister],
          [anyCpuRegister],
        ),
        _ => const InstructionConstraints(anyCpuRegister, [anyCpuRegister]),
      };

  @override
  InstructionConstraints? visitBinaryDoubleOp(BinaryDoubleOp instr) =>
      switch (instr.op) {
        .mod || .rem || .pow || .atan2 => InstructionConstraints(
          returnFPReg,
          const [V0, V1],
          allRegistersExcept(returnFPReg, const [V0, V1]),
          Safepoint(),
        ),
        _ => const InstructionConstraints(anyFpuRegister, [
          anyFpuRegister,
          anyFpuRegister,
        ]),
      };

  @override
  InstructionConstraints? visitUnaryDoubleOp(UnaryDoubleOp instr) =>
      switch (instr.op) {
        .isNegative || .isInfinite => const InstructionConstraints(
          anyCpuRegister,
          [anyFpuRegister],
        ),
        .round || .floor || .ceil || .truncate => InstructionConstraints(
          anyCpuRegister,
          const [anyFpuRegister],
          const [],
          Safepoint(),
        ),
        .neg ||
        .abs ||
        .square ||
        .sqrt ||
        .roundToDouble ||
        .floorToDouble ||
        .ceilToDouble ||
        .truncateToDouble => const InstructionConstraints(anyFpuRegister, [
          anyFpuRegister,
        ]),
        .hash => const InstructionConstraints(
          anyCpuRegister,
          [anyFpuRegister],
          [anyCpuRegister, anyCpuRegister],
        ),
        .sin ||
        .cos ||
        .tan ||
        .asin ||
        .acos ||
        .atan ||
        .exp ||
        .log => InstructionConstraints(
          returnFPReg,
          const [V0],
          allRegistersExcept(returnFPReg, const [V0]),
          Safepoint(),
        ),
      };

  @override
  InstructionConstraints? visitUnaryBoolOp(UnaryBoolOp instr) =>
      const InstructionConstraints(anyCpuRegister, [anyCpuRegister]);

  @override
  InstructionConstraints? visitFfiNativeAddress(FfiNativeAddress instr) =>
      InstructionConstraints(
        returnReg,
        const [],
        // Slow path calls Dart function to resolve native symbol.
        // TODO: save registers on slow path
        volatileRegistersExceptReturnReg,
        Safepoint(),
      );

  @override
  InstructionConstraints? visitFfiCall(FfiCall instr) {
    final callingConvention = Arm64FfiCallingConvention(instr);
    final result = callingConvention.resultLocation;
    final inputs = <Constraint?>[
      Arm64FfiCallingConvention.targetReg,
      for (
        var i = 0, n = callingConvention.argumentLocations.length;
        i < n;
        ++i
      )
        callingConvention.argumentLocations[i] ??
            anyLocation(instr.argumentAt(i)),
    ];
    return InstructionConstraints(
      result,
      inputs,
      const [],
      // GC can happen while native code is running
      // (thread is in a safepoint during non-leaf FFI calls).
      instr.isLeaf ? null : Safepoint(),
      // Native code can clobber any register which is not callee-saved.
      // TODO: add callee-save registers
      allRegistersExcept(result, const []),
    );
  }

  @override
  InstructionConstraints? visitFfiHandleScope(FfiHandleScope instr) =>
      InstructionConstraints(
        null,
        const [],
        const [],
        null,
        allRegisters, // Leaf runtime call.
      );

  @override
  InstructionConstraints? visitEnterSuspendableFunction(
    EnterSuspendableFunction instr,
  ) {
    final inputs = [InitSuspendableFunctionStub.typeArgsReg];
    return InstructionConstraints(
      null,
      inputs,
      allRegistersExcept(null, inputs),
      Safepoint(),
    );
  }

  @override
  InstructionConstraints? visitSuspend(Suspend instr) {
    final inputs = [
      SuspendStub.argumentReg,
      if (instr.op == .awaitWithTypeCheck) SuspendStub.typeArgsReg,
    ];
    return InstructionConstraints(
      returnReg,
      inputs,
      allRegistersExcept(returnReg, inputs),
      Safepoint(),
    );
  }
}
