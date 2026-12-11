// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:native_compiler/back_end/locations.dart';
import 'package:native_compiler/back_end/safepoint.dart';
import 'package:native_compiler/passes/unboxing.dart';
import 'package:cfg/ir/instructions.dart';
import 'package:cfg/ir/types.dart';
import 'package:cfg/ir/visitor.dart';

final class const AnyCpuRegister() implements Constraint {
  @override
  RegisterClass get registerClass => RegisterClass.cpu;

  @override
  String toString() => 'reg';
}

final class const AnyFpuRegister() implements Constraint {
  @override
  RegisterClass get registerClass => RegisterClass.fpu;

  @override
  String toString() => 'fpreg';
}

final class const AnyLocation(final RegisterClass registerClass)
    implements Constraint {
  @override
  String toString() => 'any';
}

/// Register allocation constraints for locations of instruction inputs,
/// result and temporaries needed to generate code for the instruction.
///
/// Code generated for each instruction should read inputs and
/// then write output. It may also clobber temporaries.
///
/// Output may be allocated to the same register as one of the inputs
/// (if it was the last use of the input). Unless output is allocated
/// to the same location as input, instruction should not modify inputs.
///
/// Temporaries are allocated to the registers which are different from
/// both inputs and outputs.
///
/// Clobbered registers are registers which are overwritten by the
/// instruction after all inputs are read (e.g. registers which are not
/// preserved across a call). Inputs can be allocated to clobbered
/// registers, but outputs and values which are live across the
/// instruction cannot. Currently, instructions with clobbered registers
/// cannot have [AnyCpuRegister] or [AnyFpuRegister] inputs.
///
/// Safepoint automatically records inputs as live iff there are
/// no clobbered registers (non-empty [clobbers] implies inputs are
/// consumed before the safepoint).
/// TODO: avoid adding inputs to safepoint.
///
/// TODO: encode constraints as int/Uint32List.
class const InstructionConstraints(
  final Constraint? result,
  final List<Constraint?> inputs, [
  final List<Constraint> temps = const [],
  final Safepoint? safepoint,
  final List<PhysicalRegister> clobbers = const [],
]);

const anyCpuRegister = AnyCpuRegister();
const anyFpuRegister = AnyFpuRegister();
const anyCpuLocation = AnyLocation(RegisterClass.cpu);
const anyFpuLocation = AnyLocation(RegisterClass.fpu);

ValueClass valueClass(Definition def, Unboxing unboxing) {
  if (unboxing.hasUnboxedResult(def)) {
    return switch (def.type) {
      IntType() => .int64,
      DoubleType() => .float64,
      SimdType() => .simd128,
      _ => throw 'Unexpected unboxed type ${def.type}',
    };
  }
  return .object;
}

RegisterClass registerClass(Definition def, Unboxing unboxing) =>
    valueClass(def, unboxing).registerClass;

/// Base class to define register allocation contraints for
/// inputs/outputs/temporaries of the IR instructions.
abstract base class Constraints(final Unboxing unboxing)
    implements InstructionVisitor<InstructionConstraints?> {
  int getNumberOfRegisters();
  List<Register> getAllocatableRegisters();

  int getNumberOfFPRegisters();
  List<FPRegister> getAllocatableFPRegisters();

  InstructionConstraints? getConstraints(Instruction instr) =>
      instr.accept(this);

  Constraint anyRegister(Definition def) =>
      switch (registerClass(def, unboxing)) {
        .cpu => anyCpuRegister,
        .fpu => anyFpuRegister,
      };

  Constraint anyLocation(Definition def) =>
      switch (registerClass(def, unboxing)) {
        .cpu => anyCpuLocation,
        .fpu => anyFpuLocation,
      };

  Constraint? registerOrImmediate(Register reg, Definition def) =>
      def is Constant ? null : reg;

  Constraint? anyRegisterOrImmediate(Definition def) =>
      def is Constant ? null : anyRegister(def);

  Constraint? anyLocationOrImmediate(Definition def) =>
      def is Constant ? null : anyLocation(def);

  Constraint? anyFpuRegisterOrZero(Definition def) =>
      (def is Constant && def.value.isZero) ? null : anyFpuRegister;

  @override
  InstructionConstraints? visitEntryBlock(EntryBlock instr) => null;

  @override
  InstructionConstraints? visitJoinBlock(JoinBlock instr) => null;

  @override
  InstructionConstraints? visitTargetBlock(TargetBlock instr) => null;

  @override
  InstructionConstraints? visitCatchBlock(CatchBlock instr) =>
      InstructionConstraints(
        null,
        const [],
        const [],
        // VM requires a safepoint at every exception handler.
        Safepoint(),
      );

  @override
  InstructionConstraints? visitGoto(Goto instr) => null;

  @override
  InstructionConstraints? visitTryEntry(TryEntry instr) => null;

  @override
  InstructionConstraints? visitUnreachable(Unreachable instr) => null;

  @override
  InstructionConstraints? visitConstant(Constant instr) => null;

  @override
  InstructionConstraints? visitPhi(Phi instr) => InstructionConstraints(
    anyLocation(instr),
    List.generate(
      instr.inputCount,
      (int i) => anyLocationOrImmediate(instr.inputDefAt(i)),
    ),
  );

  @override
  InstructionConstraints? visitReachabilityFence(ReachabilityFence instr) =>
      InstructionConstraints(null, [anyLocation(instr.value)]);

  @override
  InstructionConstraints? visitParallelMove(ParallelMove instr) => null;

  @override
  InstructionConstraints? visitTypeParameters(TypeParameters instr) =>
      throw 'Unexpected TypeParameters (should be lowered)';

  @override
  InstructionConstraints? visitAllocateListLiteral(AllocateListLiteral instr) =>
      throw 'Unexpected AllocateListLiteral (should be lowered)';

  @override
  InstructionConstraints? visitAllocateMapLiteral(AllocateMapLiteral instr) =>
      throw 'Unexpected AllocateMapLiteral (should be lowered)';

  @override
  InstructionConstraints? visitAllocateRecordLiteral(
    AllocateRecordLiteral instr,
  ) => throw 'Unexpected AllocateRecordLiteral (should be lowered)';

  @override
  InstructionConstraints? visitStringInterpolation(StringInterpolation instr) =>
      throw 'Unexpected StringInterpolation (should be lowered)';

  @override
  InstructionConstraints? visitInstantiateClosure(InstantiateClosure instr) =>
      throw 'Unexpected InstantiateClosure (should be lowered)';

  @override
  InstructionConstraints? visitDeferredLibraryAction(
    DeferredLibraryAction instr,
  ) => throw 'Unexpected DeferredLibraryAction (should be lowered)';
}
