// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/utils/misc.dart';
import 'package:native_compiler/back_end/arm64/stack_frame.dart';
import 'package:native_compiler/back_end/assembler.dart';
import 'package:native_compiler/back_end/code.dart';
import 'package:native_compiler/back_end/locations.dart';
import 'package:native_compiler/back_end/object_pool.dart';
import 'package:native_compiler/back_end/stub_code_generator.dart'
    show PlatformStub;
import 'package:native_compiler/runtime/object_layout.dart';
import 'package:native_compiler/runtime/vm_defs.dart';
import 'package:cfg/ir/constant_value.dart';

const int log2wordSize = 3;
const int wordSize = 1 << log2wordSize;

// General-purpose registers.
const Register R0 = Register(0, 'R0');
const Register R1 = Register(1, 'R1');
const Register R2 = Register(2, 'R2');
const Register R3 = Register(3, 'R3');
const Register R4 = Register(4, 'R4');
const Register R5 = Register(5, 'R5');
const Register R6 = Register(6, 'R6');
const Register R7 = Register(7, 'R7');
const Register R8 = Register(8, 'R8');
const Register R9 = Register(9, 'R9');
const Register R10 = Register(10, 'R10');
const Register R11 = Register(11, 'R11');
const Register R12 = Register(12, 'R12');
const Register R13 = Register(13, 'R13');
const Register R14 = Register(14, 'R14');
const Register R15 = Register(15, 'R15');
const Register R16 = Register(16, 'R16');
const Register R17 = Register(17, 'R17');
const Register R18 = Register(18, 'R18');
const Register R19 = Register(19, 'R19');
const Register R20 = Register(20, 'R20');
const Register R21 = Register(21, 'R21');
const Register R22 = Register(22, 'R22');
const Register R23 = Register(23, 'R23');
const Register R24 = Register(24, 'R24');
const Register R25 = Register(25, 'R25');
const Register R26 = Register(26, 'R26');
const Register R27 = Register(27, 'R27');
const Register R28 = Register(28, 'R28');
const Register R29 = Register(29, 'R29');
const Register R30 = Register(30, 'R30');
// Intentionally skip R31 as both SP and ZR have the same encoding 31.
const Register SP = Register(32, 'SP');
const Register ZR = Register(33, 'ZR');

const int numberOfRegisters = 32;

// Register aliases.
const Register FP = R29;
const Register LR = R30;

/// Return value of a call.
const Register returnReg = R0;

/// Temporary register for code generator.
const Register tempReg = R16;

/// Temporary register for macro-instructions in assembler.
const Register temp2Reg = R17;

/// Untagged object pool.
const Register poolPointerReg = R27;

/// Dispatch table.
const Register dispatchTableReg = R21;

/// Code object during a call.
const Register codeReg = R24;

/// Function object during a call.
const Register functionReg = R0;

/// Dart stack pointer.
const Register stackPointerReg = R15;

/// ICData object during a call.
const Register inlineCacheDataReg = R5;

/// Arguments descriptor during a call.
const Register argumentsDescriptorReg = R4;

/// Current thread.
const Register threadReg = R26;

/// Write barrier mask << 32 | heap base >> 32.
const Register heapBitsReg = R28;

/// Dart null object.
const Register nullReg = R22;

/// Exception handler parameter registers.
const Register exceptionObjectReg = R0;
const Register stackTraceObjectReg = R1;

const Set<Register> allRegisters = {
  R0,
  R1,
  R2,
  R3,
  R4,
  R5,
  R6,
  R7,
  R8,
  R9,
  R10,
  R11,
  R12,
  R13,
  R14,
  R15,
  R16,
  R17,
  R18,
  R19,
  R20,
  R21,
  R22,
  R23,
  R24,
  R25,
  R26,
  R27,
  R28,
  R29,
  R30,
  SP,
  ZR,
};

/// Argument registers according to C ABI.
const List<Register> abiArgumentRegisters = [R0, R1, R2, R3, R4, R5, R6, R7];

/// Registers preserved by a call according to C ABI.
const List<Register> abiCalleeSaveRegisters = [
  R19,
  R20,
  R21,
  R22,
  R23,
  R24,
  R25,
  R26,
  R27,
  R28,
];

const Set<Register> reservedRegisters = {
  stackPointerReg,
  tempReg,
  temp2Reg,
  poolPointerReg,
  dispatchTableReg,
  codeReg,
  threadReg,
  heapBitsReg,
  nullReg,
  R18,
  LR,
  FP,
  SP,
  ZR,
};

final allocatableRegisters = allRegisters
    .where((r) => !reservedRegisters.contains(r))
    .toList();

final argumentRegisters = allocatableRegisters
    .where((r) => r != argumentsDescriptorReg)
    .take(16)
    .toList();

final prologueScratchRegisters = allocatableRegisters
    .where(
      (r) =>
          r != argumentsDescriptorReg && r.index > argumentRegisters.last.index,
    )
    .toList();

final calleeSaveAllocatableRegisters = abiCalleeSaveRegisters
    .where((r) => !reservedRegisters.contains(r))
    .toList();

/// Floating-point registers.
const FPRegister V0 = FPRegister(0, 'V0');
const FPRegister V1 = FPRegister(1, 'V1');
const FPRegister V2 = FPRegister(2, 'V2');
const FPRegister V3 = FPRegister(3, 'V3');
const FPRegister V4 = FPRegister(4, 'V4');
const FPRegister V5 = FPRegister(5, 'V5');
const FPRegister V6 = FPRegister(6, 'V6');
const FPRegister V7 = FPRegister(7, 'V7');
const FPRegister V8 = FPRegister(8, 'V8');
const FPRegister V9 = FPRegister(9, 'V9');
const FPRegister V10 = FPRegister(10, 'V10');
const FPRegister V11 = FPRegister(11, 'V11');
const FPRegister V12 = FPRegister(12, 'V12');
const FPRegister V13 = FPRegister(13, 'V13');
const FPRegister V14 = FPRegister(14, 'V14');
const FPRegister V15 = FPRegister(15, 'V15');
const FPRegister V16 = FPRegister(16, 'V16');
const FPRegister V17 = FPRegister(17, 'V17');
const FPRegister V18 = FPRegister(18, 'V18');
const FPRegister V19 = FPRegister(19, 'V19');
const FPRegister V20 = FPRegister(20, 'V20');
const FPRegister V21 = FPRegister(21, 'V21');
const FPRegister V22 = FPRegister(22, 'V22');
const FPRegister V23 = FPRegister(23, 'V23');
const FPRegister V24 = FPRegister(24, 'V24');
const FPRegister V25 = FPRegister(25, 'V25');
const FPRegister V26 = FPRegister(26, 'V26');
const FPRegister V27 = FPRegister(27, 'V27');
const FPRegister V28 = FPRegister(28, 'V28');
const FPRegister V29 = FPRegister(29, 'V29');
const FPRegister V30 = FPRegister(30, 'V30');
const FPRegister V31 = FPRegister(31, 'V31');

const int numberOfFPRegisters = 32;

// Register aliases.
const FPRegister returnFPReg = V0;
const FPRegister fpTempReg = V31;

const Set<FPRegister> allFPRegisters = {
  V0,
  V1,
  V2,
  V3,
  V4,
  V5,
  V6,
  V7,
  V8,
  V9,
  V10,
  V11,
  V12,
  V13,
  V14,
  V15,
  V16,
  V17,
  V18,
  V19,
  V20,
  V21,
  V22,
  V23,
  V24,
  V25,
  V26,
  V27,
  V28,
  V29,
  V30,
  V31,
};

/// Floating-point argument registers according to the C ABI.
const List<FPRegister> abiArgumentFPRegisters = [
  V0,
  V1,
  V2,
  V3,
  V4,
  V5,
  V6,
  V7,
];

const Set<FPRegister> reservedFPRegisters = {fpTempReg};

/// Floating-point registers preserved by a call according to C ABI
/// (only the bottom 64 bits are preserved).
const List<FPRegister> abiCalleeSaveFPRegisters = [
  V8,
  V9,
  V10,
  V11,
  V12,
  V13,
  V14,
  V15,
];

final allocatableFPRegisters = allFPRegisters
    .where((r) => !reservedFPRegisters.contains(r))
    .toList();

enum Extend {
  UXTB, // Zero extend byte.
  UXTH, // Zero extend halfword (16 bits).
  UXTW, // Zero extend word (32 bits).
  UXTX, // Zero extend doubleword (64 bits).
  SXTB, // Sign extend byte.
  SXTH, // Sign extend halfword (16 bits).
  SXTW, // Sign extend word (32 bits).
  SXTX, // Sign extend doubleword (64 bits).
}

enum Shift { LSL, LSR, ASR, ROR }

/// reg (LSL|LSR|ASR) #imm operand.
class const ShiftedRegOperand(
  final Register reg,
  final Shift shift,
  final int shiftAmount,
) implements Operand;

/// reg (U|S)XT(B|H|W|X) #imm operand.
class const ExtRegOperand(
  final Register reg,
  final Extend ext, [
  final int shiftAmount = 0,
]) implements Operand {
  this : assert(0 <= shiftAmount && shiftAmount <= 4);
}

/// [base + reg LSL #imm] address operand.
class RegRegAddress(final Register base, final Register reg, final int shift)
    implements Address;

/// [base + reg (S|U)XTW {imm}] address operand.
class RegExtRegAddress(
  final Register base,
  final Register reg,
  final Extend ext, {
  final bool scaled = false,
}) implements Address;

class WritebackRegOffsetAddress(
  final Register base,
  final int offset, {
  required final bool isPostIndexed,
}) implements Address;

/// `<Vreg>.<Tsz>[<index>]` vector element operand.
class VectorElement(final FPRegister reg, final int index, final OperandSize sz)
    implements Operand {
  this
    : assert(
        index >= 0 && index < (16 >> sz.log2sizeInBytes) && sz != .simd128,
      );
}

// Bits to simplify encoding of the instructions.
const int B0 = (1 << 0);
const int B1 = (1 << 1);
const int B2 = (1 << 2);
const int B3 = (1 << 3);
const int B4 = (1 << 4);
const int B5 = (1 << 5);
const int B6 = (1 << 6);
const int B7 = (1 << 7);
const int B8 = (1 << 8);
const int B9 = (1 << 9);
const int B10 = (1 << 10);
const int B11 = (1 << 11);
const int B12 = (1 << 12);
const int B13 = (1 << 13);
const int B14 = (1 << 14);
const int B15 = (1 << 15);
const int B16 = (1 << 16);
const int B17 = (1 << 17);
const int B18 = (1 << 18);
const int B19 = (1 << 19);
const int B20 = (1 << 20);
const int B21 = (1 << 21);
const int B22 = (1 << 22);
const int B23 = (1 << 23);
const int B24 = (1 << 24);
const int B25 = (1 << 25);
const int B26 = (1 << 26);
const int B27 = (1 << 27);
const int B28 = (1 << 28);
const int B29 = (1 << 29);
const int B30 = (1 << 30);
const int B31 = (1 << 31);

/// Assembler targeting ARM64 (ARMv8, AArch64) ISA.
///
/// Arguments of all methods are assumed to be within encoding constraints of
/// the target ISA unless noticed otherwise. This includes all offsets used in
/// addresses, immediates and branch distances.
/// The constraints are checked either with assertions or by throwing errors in
/// invalid cases. Certain macro-instructions can be used to lift these
/// restrictions by generating extra code.
///
/// TODO: support long branches and floating-point instructions.
/// TODO: measure performance overhead of always checking encoding constraints.
final class Arm64Assembler extends Assembler with Uint32OutputBuffer {
  final ObjectLayout objectLayout;

  Arm64Assembler(super.vmOffsets, super.addCallSiteMetadata, this.objectLayout);

  /// Size of each instruction in bytes.
  static const int instructionSize = 4;

  @override
  int get currentPcOffset => length << 2;

  /// Create a [base + offset] address for arbitrary offset,
  /// generating extra code if necessary.
  /// The resulting address can be used in ldr/str instructions.
  @override
  Address address(
    Register base,
    int offset, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    final scale = sz.log2sizeInBytes;
    if (_isInt(9, offset) ||
        (_isUint(12 + scale, offset) &&
            ((offset & (sz.sizeInBytes - 1)) == 0))) {
      return RegOffsetAddress(base, offset);
    } else {
      assert(base != scratch);
      final offsetBits = ((offset & (sz.sizeInBytes - 1)) == 0)
          ? 12 + scale
          : 8;
      final mask = (1 << offsetBits) - 1;
      final low = offset & mask;
      final high = offset & (~mask);
      addImmediate(scratch, base, high, .s64, scratch);
      return RegOffsetAddress(scratch, low);
    }
  }

  @override
  Address fieldAddress(
    Register obj,
    int offset, [
    OperandSize sz = OperandSize.s64,
  ]) => address(obj, offset - heapObjectTag, sz);

  /// Create a [base + offset] address for arbitrary offset,
  /// generating extra code if necessary.
  /// The resulting address can be used in ldp/stp instructions.
  Address pairAddress(
    Register base,
    int offset, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    final scale = sz.log2sizeInBytes;
    if (_isInt(7 + scale, offset) && ((offset & (sz.sizeInBytes - 1)) == 0)) {
      return RegOffsetAddress(base, offset);
    } else {
      assert(base != scratch);
      final offsetBits = ((offset & (sz.sizeInBytes - 1)) == 0) ? 6 + scale : 0;
      final mask = (1 << offsetBits) - 1;
      final low = offset & mask;
      final high = offset & (~mask);
      addImmediate(scratch, base, high, .s64, scratch);
      return RegOffsetAddress(scratch, low);
    }
  }

  @override
  void enterDartFrame() {
    pushPair(FP, LR);
    mov(FP, stackPointerReg);

    // Tag and save caller pool pointer.
    add(poolPointerReg, poolPointerReg, Immediate(heapObjectTag));
    pushPair(poolPointerReg, codeReg);

    loadPoolPointer();
  }

  /// Load and untag current pool pointer from [codeReg].
  void loadPoolPointer([Register ppReg = poolPointerReg]) {
    ldr(ppReg, fieldAddress(codeReg, vmOffsets.Code_object_pool_offset));
    sub(ppReg, ppReg, Immediate(heapObjectTag));
  }

  @override
  void leaveDartFrame() {
    // Restore and untag pool pointer.
    ldr(
      poolPointerReg,
      RegOffsetAddress(FP, Arm64StackFrame.poolPointerOffsetFromFP),
    );
    sub(poolPointerReg, poolPointerReg, Immediate(heapObjectTag));

    mov(stackPointerReg, FP);
    popPair(FP, LR);
  }

  @override
  void push(Register reg) {
    str(
      reg,
      WritebackRegOffsetAddress(
        stackPointerReg,
        -wordSize,
        isPostIndexed: false,
      ),
    );
  }

  @override
  void pop(Register reg) {
    ldr(
      reg,
      WritebackRegOffsetAddress(stackPointerReg, wordSize, isPostIndexed: true),
    );
  }

  @override
  void pushPair(Register low, Register high) {
    stp(
      low,
      high,
      WritebackRegOffsetAddress(
        stackPointerReg,
        -2 * wordSize,
        isPostIndexed: false,
      ),
    );
  }

  @override
  void popPair(Register low, Register high) {
    ldp(
      low,
      high,
      WritebackRegOffsetAddress(
        stackPointerReg,
        2 * wordSize,
        isPostIndexed: true,
      ),
    );
  }

  @override
  void bind(Label label) {
    final offset = length;
    label.bindTo(offset);
    for (final branchOffset in label.branchOffsets) {
      final instr = getAt(branchOffset);
      if ((instr & (B30 | B29 | B28 | B27 | B26)) == (B28 | B26)) {
        // Unconditional branch.
        assert((instr & 0x3ffffff) == 0);
        setAt(branchOffset, instr | label.encodingImm26(branchOffset));
      } else if ((instr &
              (B31 | B30 | B29 | B28 | B27 | B26 | B25 | B24 | B4)) ==
          (B30 | B28 | B26)) {
        // Conditional branch.
        assert(((instr >> 5) & 0x7ffff) == 0);
        setAt(branchOffset, instr | label.encodingImm19(branchOffset));
      } else if ((instr & (B30 | B29 | B28 | B27 | B26 | B25)) ==
          (B29 | B28 | B26)) {
        // Compare and branch.
        assert(((instr >> 5) & 0x7ffff) == 0);
        setAt(branchOffset, instr | label.encodingImm19(branchOffset));
      } else if ((instr & (B30 | B29 | B28 | B27 | B26 | B25)) ==
          (B29 | B28 | B26 | B25)) {
        // Test and branch.
        assert(((instr >> 5) & 0x3fff) == 0);
        setAt(branchOffset, instr | label.encodingImm14(branchOffset));
      } else {
        throw 'Unrecognized instruction ${instr.toRadixString(16)} at $branchOffset';
      }
    }
  }

  @override
  void jump(Label label) {
    b(label);
  }

  @override
  void branchIf(Condition condition, Label label) {
    b(label, condition);
  }

  @override
  void branchIfBoolIs(Register left, bool right, Label label) {
    // Test bool value bit: 0 = true, 1 = false.
    final boolValueBit = boolValueBitPosition(log2wordSize);
    if (right) {
      tbz(left, boolValueBit, label);
    } else {
      tbnz(left, boolValueBit, label);
    }
  }

  @override
  void loadFromPool(Register reg, Object obj) {
    int poolIndex = objectPool.getObject(obj);
    ldr(
      reg,
      address(poolPointerReg, vmOffsets.ObjectPool_elementOffset(poolIndex)),
    );
  }

  void loadPairFromPool(Register low, Register high, PairSpecializedEntry obj) {
    int poolIndex = objectPool.getObject(obj);
    ldp(
      low,
      high,
      pairAddress(
        poolPointerReg,
        vmOffsets.ObjectPool_elementOffset(poolIndex),
      ),
    );
  }

  @override
  void loadConstant(Register reg, ConstantValue value) {
    assert(reg != SP);

    if (value.isInt) {
      if (value.isUnboxed) {
        loadImmediate(reg, value.intValue);
      } else if (objectLayout.isSmi(value.intValue)) {
        loadImmediate(reg, value.intValue << smiShift);
      } else {
        loadFromPool(reg, value as Object);
      }
    } else if (value.isNull) {
      mov(reg, nullReg);
    } else if (value.isBool) {
      addImmediate(
        reg,
        nullReg,
        value.boolValue
            ? trueOffsetFromNull(wordSize)
            : falseOffsetFromNull(wordSize),
      );
    } else {
      loadFromPool(reg, value as Object);
    }
  }

  @override
  void loadImmediate(Register reg, int v) {
    assert(reg != SP);

    if (v >= 0) {
      // One movz.
      for (var shift = 0; shift < 64; shift += 16) {
        if (v & (0xffff << shift) == v) {
          movz(reg, (v >> shift) & 0xffff, shift);
          return;
        }
      }
    } else {
      // One movn.
      final negated = ~v;
      for (var shift = 0; shift < 64; shift += 16) {
        if (negated & (0xffff << shift) == negated) {
          movn(reg, (negated >> shift) & 0xffff, shift);
          return;
        }
      }
    }

    // One orr.
    if (canEncodeBitMasks(v)) {
      orr(reg, ZR, Immediate(v));
      return;
    }

    // Count number of 0 and 0xffff 16-bit parts.
    var countZ = 0, countN = 0;
    for (var shift = 0; shift < 64; shift += 16) {
      final mask = 0xffff << shift;
      if (v & mask == 0) {
        ++countZ;
      } else if (v & mask == mask) {
        ++countN;
      }
    }

    // Start with movz or movn, continue with movk.
    var initialized = false;
    final defaultValue = (countZ >= countN) ? 0 : 0xffff;
    for (var shift = 0; shift < 64; shift += 16) {
      final part = (v >> shift) & 0xffff;
      if (part != defaultValue) {
        if (initialized) {
          movk(reg, part, shift);
        } else {
          if (defaultValue == 0) {
            movz(reg, part, shift);
          } else {
            movn(reg, (~part) & 0xffff, shift);
          }
          initialized = true;
        }
      }
    }
    assert(initialized);
  }

  @override
  void loadDoubleImmediate(FPRegister reg, double v) {
    final imm = Immediate(doubleToIntBits(v));
    if (imm.tryEncodingFpImm(.s64) != null) {
      fmov(reg, imm);
      return;
    }
    if (imm.value == 0) {
      fmov(reg, ZR);
      return;
    }
    int poolIndex = objectPool.getObject(UnboxedDoubleConstant(v));
    fldr(
      reg,
      address(poolPointerReg, vmOffsets.ObjectPool_elementOffset(poolIndex)),
    );
  }

  bool canEncodeImm12(int value) =>
      _isUint(12, value) || (value & 0xfff == 0 && _isUint(12, value >> 12));

  bool canEncodeBitMasks(int value, [OperandSize sz = OperandSize.s64]) =>
      Immediate(value).tryEncodingBitMasks(sz) != null;

  @override
  void addImmediate(
    Register dst,
    Register src,
    int value, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    assert(sz.is32or64);
    assert(_isInt(sz.bitWidth, value) || _isUint(sz.bitWidth, value));
    if (value == 0) {
      if (dst != src) {
        mov(dst, src, sz);
      }
    } else if (canEncodeImm12(value)) {
      add(dst, src, Immediate(value), sz);
    } else if (canEncodeImm12(-value)) {
      sub(dst, src, Immediate(-value), sz);
    } else {
      assert(src != scratch);
      loadImmediate(scratch, value);
      if (dst == SP || src == SP) {
        add(dst, src, ExtRegOperand(scratch, .UXTX, 0), sz);
      } else {
        add(dst, src, scratch, sz);
      }
    }
  }

  @override
  void subImmediate(
    Register dst,
    Register src,
    int value, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    assert(sz.is32or64);
    assert(_isInt(sz.bitWidth, value) || _isUint(sz.bitWidth, value));
    if (value == 0) {
      if (dst != src) {
        mov(dst, src, sz);
      }
    } else if (canEncodeImm12(value)) {
      sub(dst, src, Immediate(value), sz);
    } else if (canEncodeImm12(-value)) {
      add(dst, src, Immediate(-value), sz);
    } else {
      assert(src != scratch);
      loadImmediate(scratch, value);
      if (dst == SP || src == SP) {
        sub(dst, src, ExtRegOperand(scratch, .UXTX, 0), sz);
      } else {
        sub(dst, src, scratch, sz);
      }
    }
  }

  @override
  void cmpImmediate(
    Register reg,
    int value, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    assert(sz.is32or64);
    assert(_isInt(sz.bitWidth, value) || _isUint(sz.bitWidth, value));
    if (canEncodeImm12(value)) {
      cmp(reg, Immediate(value), sz);
    } else if (canEncodeImm12(-value)) {
      cmn(reg, Immediate(-value), sz);
    } else {
      assert(reg != scratch);
      loadImmediate(scratch, value);
      cmp(reg, scratch, sz);
    }
  }

  @override
  void andImmediate(
    Register dst,
    Register src,
    int value, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    assert(sz.is32or64);
    assert(_isInt(sz.bitWidth, value) || _isUint(sz.bitWidth, value));
    if (value == 0) {
      movz(dst, 0);
    } else if (value == -1) {
      mov(dst, src, sz);
    } else if (canEncodeBitMasks(value, sz)) {
      and(dst, src, Immediate(value), sz);
    } else {
      assert(src != scratch);
      loadImmediate(scratch, value);
      and(dst, src, scratch, sz);
    }
  }

  @override
  void orImmediate(
    Register dst,
    Register src,
    int value, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    assert(sz.is32or64);
    assert(_isInt(sz.bitWidth, value) || _isUint(sz.bitWidth, value));
    if (value == 0) {
      if (dst != src) {
        mov(dst, src, sz);
      }
    } else if (value == -1 || (value == 0xffffffff && sz.is32)) {
      movn(dst, 0, 0, sz);
    } else if (canEncodeBitMasks(value, sz)) {
      orr(dst, src, Immediate(value), sz);
    } else {
      assert(src != scratch);
      loadImmediate(scratch, value);
      orr(dst, src, scratch, sz);
    }
  }

  @override
  void copyMemoryWords(
    Register src,
    Register dst,
    Register size,
    Register temp,
  ) {
    final loop = Label();
    final done = Label();
    cbz(size, done);
    bind(loop);
    ldr(temp, WritebackRegOffsetAddress(src, wordSize, isPostIndexed: true));
    str(temp, WritebackRegOffsetAddress(dst, wordSize, isPostIndexed: true));
    subs(size, size, Immediate(wordSize));
    b(loop, .notZero);
    bind(done);
  }

  @override
  void callRuntime(RuntimeEntry entry, int argumentCount) {
    ldr(
      R5,
      address(
        threadReg,
        vmOffsets.Thread_runtime_entry_offset(entry, wordSize),
      ),
    );
    loadImmediate(R4, argumentCount);
    ldr(
      LR,
      address(threadReg, vmOffsets.Thread_call_to_runtime_entry_point_offset),
    );
    blr(LR);
    addCallSiteMetadata?.call(
      (entry == .FatalError) ? .fatalError : .runtimeCall,
    );
  }

  @override
  void callLeafRuntime(LeafRuntimeEntry entry) {
    // Save SP and stackPointerReg, other reserved registers are callee-save.
    assert(
      [
        poolPointerReg,
        dispatchTableReg,
        threadReg,
        heapBitsReg,
        nullReg,
      ].every(abiCalleeSaveRegisters.contains),
    );
    final calleeSave1 = calleeSaveAllocatableRegisters[0];
    final calleeSave2 = calleeSaveAllocatableRegisters[1];
    mov(calleeSave1, SP);
    mov(calleeSave2, stackPointerReg);

    // TODO: align stack on entry to Dart code and remove this stack alignment.
    const stackAlignment = 16;
    and(SP, stackPointerReg, Immediate(~(stackAlignment - 1)));

    ldr(
      LR,
      address(
        threadReg,
        vmOffsets.Thread_leaf_runtime_entry_offset(entry, wordSize),
      ),
    );
    str(LR, address(threadReg, vmOffsets.Thread_vm_tag_offset));

    blr(LR);

    loadImmediate(LR, vmOffsets.VMTag_kDartTagId);
    str(LR, address(threadReg, vmOffsets.Thread_vm_tag_offset));

    mov(SP, calleeSave1);
    mov(stackPointerReg, calleeSave2);
  }

  @override
  void callStub(Code stub) {
    loadFromPool(codeReg, stub);
    ldr(LR, fieldAddress(codeReg, vmOffsets.Code_entry_point_offset.first));
    blr(LR);
    addCallSiteMetadata?.call(.stubCall);
  }

  void callPlatformStub(PlatformStub stub) {
    loadFromPool(codeReg, stub);
    ldr(LR, fieldAddress(codeReg, vmOffsets.Code_entry_point_offset.first));
    blr(LR);
    addCallSiteMetadata?.call(.stubCall);
  }

  void jumpPlatformStub(PlatformStub stub) {
    loadFromPool(codeReg, stub);
    ldr(LR, fieldAddress(codeReg, vmOffsets.Code_entry_point_offset.first));
    br(LR);
  }

  @override
  void unimplemented(String message) {
    loadConstant(R0, ConstantValue.fromString(message));
    push(R0);
    callRuntime(RuntimeEntry.FatalError, 1);
    breakpoint();
  }

  @override
  void breakpoint() {
    brk(0);
  }

  @override
  void smiTag(Register rd, [Register? rn]) {
    lsl(rd, rn ?? rd, smiShift);
  }

  @override
  void smiUntag(Register rd, [Register? rn]) {
    asr(rd, rn ?? rd, smiShift);
  }

  @override
  void branchIfSmi(Register object, Label target) {
    tbz(object, smiBit, target);
  }

  @override
  void branchIfNotSmi(Register object, Label target) {
    tbnz(object, smiBit, target);
  }

  /// Generate code for inline object allocation.
  void inlineAllocation(
    Register resultReg,
    Register tagsReg,
    Register scratch1Reg,
    Register scratch2Reg,
    int instanceSize,
    Label slowPath, {
    required bool initializeFields,
    Register initValueReg = nullReg,
  }) {
    final endReg = scratch1Reg;
    final newTopReg = scratch2Reg;
    // Load Thread.top_ and Thread.end_.
    ldp(resultReg, endReg, pairAddress(threadReg, vmOffsets.Thread_top_offset));
    addImmediate(newTopReg, resultReg, instanceSize);
    cmp(endReg, newTopReg);
    b(slowPath, .unsignedLessOrEqual);

    // TLAB has enough space. Update top and initialize object.
    str(newTopReg, address(threadReg, vmOffsets.Thread_top_offset));
    str(tagsReg, address(resultReg, vmOffsets.Object_tags_offset));
    // TODO: figure out if we need store-store barrier here.

    if (initializeFields) {
      // TODO: support compressed pointers.
      const maxUnrolledSize = 16 * wordSize;
      final alignment = objectAlignment(wordSize);
      assert(alignment == 2 * wordSize);
      assert(roundUp(instanceSize, alignment) == instanceSize);
      int offset = vmOffsets.Instance_first_field_offset;
      if (instanceSize <= maxUnrolledSize) {
        for (; offset + 2 * wordSize <= instanceSize; offset += 2 * wordSize) {
          stp(initValueReg, initValueReg, pairAddress(resultReg, offset));
        }
        if (offset < instanceSize) {
          str(initValueReg, address(resultReg, offset));
          offset += wordSize;
        }
        assert(offset == instanceSize);
      } else {
        if (offset < roundUp(offset, alignment)) {
          str(initValueReg, address(resultReg, offset));
          offset += wordSize;
        }
        // Start with a 2-word aligned offset and fill by 2 words.
        assert(roundUp(offset, alignment) == offset);
        final fieldReg = scratch1Reg;
        addImmediate(fieldReg, resultReg, offset);

        final loop = Label();
        bind(loop);
        stp(
          initValueReg,
          initValueReg,
          WritebackRegOffsetAddress(
            fieldReg,
            2 * wordSize,
            isPostIndexed: true,
          ),
        );
        cmp(fieldReg, newTopReg);
        b(loop, .unsignedLess);
      }
    }

    addImmediate(resultReg, resultReg, heapObjectTag);
  }

  /// Generate code for inline variable-length array allocation.
  void inlineArrayAllocation(
    Register resultReg,
    Register tagsReg,
    Register instanceSizeReg,
    Register scratch1Reg,
    Register scratch2Reg,
    Label slowPath, {
    required bool initializeFields,
    int? lengthFieldOffset,
    int? dataFieldOffset,
    int? headerSize,
    Register? lengthReg,
    Register initValueReg = nullReg,
  }) {
    assert(
      !initializeFields ||
          (lengthReg != null &&
              lengthFieldOffset != null &&
              headerSize != null),
    );
    final endReg = scratch1Reg;
    final newTopReg = scratch2Reg;
    // Load Thread.top_ and Thread.end_.
    ldp(resultReg, endReg, pairAddress(threadReg, vmOffsets.Thread_top_offset));
    // TODO: get rid of this overflow check
    adds(newTopReg, resultReg, instanceSizeReg);
    b(slowPath, .unsignedGreaterOrEqual);
    cmp(endReg, newTopReg);
    b(slowPath, .unsignedLessOrEqual);

    // TLAB has enough space. Update top and initialize object.
    str(newTopReg, address(threadReg, vmOffsets.Thread_top_offset));
    str(tagsReg, address(resultReg, vmOffsets.Object_tags_offset));
    // TODO: figure out if we need store-store barrier here.

    if (initializeFields) {
      // TODO: support compressed pointers.
      final fieldReg = scratch1Reg;

      str(lengthReg!, address(resultReg, lengthFieldOffset!));
      addImmediate(fieldReg, resultReg, headerSize!);
      if (dataFieldOffset != null) {
        str(fieldReg, address(resultReg, dataFieldOffset));
      }

      final alignment = objectAlignment(wordSize);
      assert(alignment == 2 * wordSize);
      assert(headerSize % wordSize == 0);
      if (headerSize < roundUp(headerSize, alignment)) {
        str(
          initValueReg,
          WritebackRegOffsetAddress(fieldReg, wordSize, isPostIndexed: true),
        );
      }
      // Start with a 2-word aligned offset and fill by 2 words.
      final done = Label();
      final loop = Label();
      cmp(fieldReg, newTopReg);
      b(done, .equal);
      bind(loop);
      stp(
        initValueReg,
        initValueReg,
        WritebackRegOffsetAddress(fieldReg, 2 * wordSize, isPostIndexed: true),
      );
      cmp(fieldReg, newTopReg);
      b(loop, .unsignedLess);
      bind(done);
    }

    addImmediate(resultReg, resultReg, heapObjectTag);
  }

  /// Branch to [target] if [object] should be added to the remembered set
  /// and/or deferred marking worklist.
  void branchIfRemembered(Register object, Label target, Register scratch) {
    assert(scratch != object);
    assert(scratch != temp2Reg);
    andImmediate(scratch, object, vmOffsets.Page_kPageMask);
    ldr(scratch, address(scratch, vmOffsets.Page_survivor_end_offset));
    cmp(object, scratch);
    b(target, .unsignedLess);
  }

  @override
  void loadClassId(
    Register result,
    Register object, {
    required bool canBeSmi,
    bool asTagged = false,
    Register scratch = temp2Reg,
  }) {
    final done = Label();
    if (canBeSmi) {
      if (result == object) {
        // Use another register to avoid clobbering [object].
        mov(scratch, object);
        object = scratch;
      }
      loadImmediate(result, ClassId.SmiCid.index << (asTagged ? smiShift : 0));
      branchIfSmi(object, done);
    }
    ldr(result, fieldAddress(object, vmOffsets.Object_tags_offset));
    ubfx(
      result,
      result,
      vmOffsets.UntaggedObject_kClassIdTagPos,
      vmOffsets.UntaggedObject_kClassIdTagSize,
    );
    if (asTagged) {
      smiTag(result);
    }
    bind(done);
  }

  @override
  void loadIsolateGroup(Register rd) {
    ldr(rd, address(threadReg, vmOffsets.Thread_isolate_group_offset));
  }

  @override
  void loadClassById(Register result, Register classId) {
    assert(result != classId);
    loadIsolateGroup(result);
    ldr(
      result,
      address(result, vmOffsets.IsolateGroup_cached_class_table_table_offset),
    );
    ldr(result, RegExtRegAddress(result, classId, Extend.UXTX, scaled: true));
  }

  /// Load array element from `[base + index*elemSize + offset]`.
  @override
  void loadIndexed(
    Register result,
    Register base,
    Register index,
    int offset, [
    OperandSize elemSize = .s64,
  ]) {
    if (offset == 0) {
      ldr(result, RegExtRegAddress(base, index, .UXTX, scaled: true), elemSize);
    } else {
      add(
        result,
        base,
        ShiftedRegOperand(index, .LSL, elemSize.log2sizeInBytes),
      );
      ldr(result, address(result, offset), elemSize);
    }
  }

  void loadAcquire(
    Register result,
    Register base,
    int offset, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    if (offset != 0) {
      addImmediate(scratch, base, offset, .s64, scratch);
      ldar(result, scratch, sz);
    } else {
      ldar(result, base, sz);
    }
  }

  void storeRelease(
    Register value,
    Register base,
    int offset, [
    OperandSize sz = OperandSize.s64,
    Register scratch = temp2Reg,
  ]) {
    if (offset != 0) {
      addImmediate(scratch, base, offset, .s64, scratch);
      stlr(value, scratch, sz);
    } else {
      stlr(value, base, sz);
    }
  }

  @override
  void combineHashes(Register hash, Register other) {
    // hash += other
    add(hash, hash, other, .u32);
    // hash += hash << 10
    add(hash, hash, ShiftedRegOperand(hash, Shift.LSL, 10), .u32);
    // hash ^= hash >> 6
    eor(hash, hash, ShiftedRegOperand(hash, Shift.LSR, 6), .u32);
  }

  @override
  void finalizeHash(int bitSize, Register hash) {
    assert(bitSize > 0 && bitSize <= 32);
    // hash += hash << 3;
    add(hash, hash, ShiftedRegOperand(hash, Shift.LSL, 3), .u32);
    // hash ^= hash >> 11;
    eor(hash, hash, ShiftedRegOperand(hash, Shift.LSR, 11), .u32);
    // hash += hash << 15;
    if (bitSize < 32) {
      add(hash, hash, ShiftedRegOperand(hash, Shift.LSL, 15), .u32);
      // Size to fit.
      ands(hash, hash, Immediate((1 << bitSize) - 1), .u32);
    } else {
      adds(hash, hash, ShiftedRegOperand(hash, Shift.LSL, 15), .u32);
    }
    // return (hash == 0) ? 1 : hash;
    cinc(hash, hash, .zero);
  }

  // [rd] and [rn] can be SP if [o] is Immediate or ExtRegOperand.
  // For an unmodified rm in this case, use ExtRegOperand(rm, Extend.UXTX, 0).
  void add(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitAddSub(rd, rn, o, sz, false, false);
  }

  // [rn] can be SP if [o] is Immediate or ExtRegOperand.
  // For an unmodified rm in this case, use ExtRegOperand(rm, Extend.UXTX, 0).
  void adds(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitAddSub(rd, rn, o, sz, true, false);
  }

  // [rd] and [rn] can be SP if [o] is Immediate or ExtRegOperand.
  // For an unmodified rm in this case, use ExtRegOperand(rm, Extend.UXTX, 0).
  void sub(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitAddSub(rd, rn, o, sz, false, true);
  }

  // [rn] can be SP if [o] is Immediate or ExtRegOperand.
  void subs(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitAddSub(rd, rn, o, sz, true, true);
  }

  void addw(Register rd, Register rn, Operand o) {
    add(rd, rn, o, OperandSize.s32);
  }

  void addsw(Register rd, Register rn, Operand o) {
    adds(rd, rn, o, OperandSize.s32);
  }

  void subw(Register rd, Register rn, Operand o) {
    sub(rd, rn, o, OperandSize.s32);
  }

  void subsw(Register rd, Register rn, Operand o) {
    subs(rd, rn, o, OperandSize.s32);
  }

  void cmp(Register rn, Operand o, [OperandSize sz = OperandSize.s64]) {
    subs(ZR, rn, o, sz);
  }

  void cmn(Register rn, Operand o, [OperandSize sz = OperandSize.s64]) {
    adds(ZR, rn, o, sz);
  }

  void neg(Register rd, Operand o, [OperandSize sz = OperandSize.s64]) {
    sub(rd, ZR, o, sz);
  }

  void negs(Register rd, Operand o, [OperandSize sz = OperandSize.s64]) {
    subs(rd, ZR, o, sz);
  }

  void _emitAddSub(
    Register rd,
    Register rn,
    Operand o,
    OperandSize sz,
    bool setFlags,
    bool subtract,
  ) {
    assert(sz.is32or64);
    if (o is Register) {
      o = ShiftedRegOperand(o, Shift.LSL, 0);
    }
    switch (o) {
      case Immediate():
        emit(
          (B24 | B28) |
              rd.encodingRd(allowSP: !setFlags) |
              rn.encodingRn(allowSP: true) |
              o.encodingImm12 |
              (setFlags ? B29 : 0) |
              (subtract ? B30 : 0) |
              (sz.is64 ? B31 : 0),
        );
      case ShiftedRegOperand():
        emit(
          (B24 | B25 | B27) |
              rd.encodingRd() |
              rn.encodingRn() |
              o.encoding(sz) |
              (setFlags ? B29 : 0) |
              (subtract ? B30 : 0) |
              (sz.is64 ? B31 : 0),
        );
      case ExtRegOperand():
        emit(
          (B24 | B25 | B27) |
              rd.encodingRd(allowSP: !setFlags) |
              rn.encodingRn(allowSP: true) |
              o.encoding |
              (setFlags ? B29 : 0) |
              (subtract ? B30 : 0) |
              (sz.is64 ? B31 : 0),
        );
      default:
        throw 'Unexpected operand ${o.runtimeType}';
    }
  }

  void adc(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitAddSubWithCarry(rd, rn, rm, sz, false, false);
  }

  void adcs(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitAddSubWithCarry(rd, rn, rm, sz, true, false);
  }

  void sbc(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitAddSubWithCarry(rd, rn, rm, sz, false, true);
  }

  void sbcs(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitAddSubWithCarry(rd, rn, rm, sz, true, true);
  }

  void adcw(Register rd, Register rn, Register rm) {
    adc(rd, rn, rm, OperandSize.s32);
  }

  void adcsw(Register rd, Register rn, Register rm) {
    adcs(rd, rn, rm, OperandSize.s32);
  }

  void sbcw(Register rd, Register rn, Register rm) {
    sbc(rd, rn, rm, OperandSize.s32);
  }

  void sbcsw(Register rd, Register rn, Register rm) {
    sbcs(rd, rn, rm, OperandSize.s32);
  }

  void _emitAddSubWithCarry(
    Register rd,
    Register rn,
    Register rm,
    OperandSize sz,
    bool setFlags,
    bool subtract,
  ) {
    assert(sz.is32or64);
    emit(
      (B25 | B27 | B28) |
          rd.encodingRd() |
          rn.encodingRn() |
          rm.encodingRm() |
          (setFlags ? B29 : 0) |
          (subtract ? B30 : 0) |
          (sz.is64 ? B31 : 0),
    );
  }

  void madd(
    Register rd,
    Register rn,
    Register rm,
    Register ra, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitMul(B24 | B25 | B27 | B28, rd, rn, rm, ra, sz);
  }

  void mul(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    madd(rd, rn, rm, ZR, sz);
  }

  void msub(
    Register rd,
    Register rn,
    Register rm,
    Register ra, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitMul(B15 | B24 | B25 | B27 | B28, rd, rn, rm, ra, sz);
  }

  void umulh(Register rd, Register rn, Register rm) {
    _emitMul(
      B22 | B23 | B24 | B25 | B27 | B28,
      rd,
      rn,
      rm,
      ZR,
      OperandSize.s64,
    );
  }

  void _emitMul(
    int opcode,
    Register rd,
    Register rn,
    Register rm,
    Register ra,
    OperandSize sz,
  ) {
    assert(sz.is32or64);
    emit(
      opcode |
          rd.encodingRd() |
          rn.encodingRn() |
          rm.encodingRm() |
          ra.encodingRa() |
          (sz.is64 ? B31 : 0),
    );
  }

  void csel(
    Register rd,
    Register rn,
    Register rm,
    Condition condition, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitConditionalSelect(B23 | B25 | B27 | B28, rd, rn, rm, condition, sz);
  }

  void csinc(
    Register rd,
    Register rn,
    Register rm,
    Condition condition, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitConditionalSelect(
      B10 | B23 | B25 | B27 | B28,
      rd,
      rn,
      rm,
      condition,
      sz,
    );
  }

  void cinc(
    Register rd,
    Register rn,
    Condition condition, [
    OperandSize sz = OperandSize.s64,
  ]) {
    csinc(rd, rn, rn, condition.inverted, sz);
  }

  void cset(
    Register rd,
    Condition condition, [
    OperandSize sz = OperandSize.s64,
  ]) {
    csinc(rd, ZR, ZR, condition.inverted, sz);
  }

  void csinv(
    Register rd,
    Register rn,
    Register rm,
    Condition condition, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitConditionalSelect(
      B23 | B25 | B27 | B28 | B30,
      rd,
      rn,
      rm,
      condition,
      sz,
    );
  }

  void csetm(
    Register rd,
    Condition condition, [
    OperandSize sz = OperandSize.s64,
  ]) {
    csinv(rd, ZR, ZR, condition.inverted, sz);
  }

  void csneg(
    Register rd,
    Register rn,
    Register rm,
    Condition condition, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitConditionalSelect(
      B10 | B23 | B25 | B27 | B28 | B30,
      rd,
      rn,
      rm,
      condition,
      sz,
    );
  }

  void cneg(
    Register rd,
    Register rn,
    Condition condition, [
    OperandSize sz = OperandSize.s64,
  ]) {
    csneg(rd, rn, rn, condition.inverted, sz);
  }

  void _emitConditionalSelect(
    int opcode,
    Register rd,
    Register rn,
    Register rm,
    Condition condition,
    OperandSize sz,
  ) {
    assert(sz.is32or64);
    emit(
      opcode |
          rd.encodingRd() |
          rn.encodingRn() |
          rm.encodingRm() |
          (condition.encoding << 12) |
          (sz.is64 ? B31 : 0),
    );
  }

  void bfm(
    Register rd,
    Register rn,
    int immR,
    int immS, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitBitfieldMove(B24 | B25 | B28 | B29, rd, rn, immR, immS, sz);
  }

  void sbfm(
    Register rd,
    Register rn,
    int immR,
    int immS, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitBitfieldMove(B24 | B25 | B28, rd, rn, immR, immS, sz);
  }

  void ubfm(
    Register rd,
    Register rn,
    int immR,
    int immS, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitBitfieldMove(B24 | B25 | B28 | B30, rd, rn, immR, immS, sz);
  }

  void bfi(
    Register rd,
    Register rn,
    int lowBit,
    int width, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert(sz.is32or64);
    bfm(rd, rn, (-lowBit) & (sz.bitWidth - 1), width - 1, sz);
  }

  void bfc(
    Register rd,
    int lowBit,
    int width, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert(sz.is32or64);
    bfm(rd, ZR, (-lowBit) & (sz.bitWidth - 1), width - 1, sz);
  }

  void bfxil(
    Register rd,
    Register rn,
    int lowBit,
    int width, [
    OperandSize sz = OperandSize.s64,
  ]) {
    bfm(rd, rn, lowBit, lowBit + width - 1, sz);
  }

  void sbfiz(
    Register rd,
    Register rn,
    int lowBit,
    int width, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert(sz.is32or64);
    sbfm(rd, rn, (-lowBit) & (sz.bitWidth - 1), width - 1, sz);
  }

  void sbfx(
    Register rd,
    Register rn,
    int lowBit,
    int width, [
    OperandSize sz = OperandSize.s64,
  ]) {
    sbfm(rd, rn, lowBit, lowBit + width - 1, sz);
  }

  void ubfiz(
    Register rd,
    Register rn,
    int lowBit,
    int width, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert(sz.is32or64);
    ubfm(rd, rn, (-lowBit) & (sz.bitWidth - 1), width - 1, sz);
  }

  void ubfx(
    Register rd,
    Register rn,
    int lowBit,
    int width, [
    OperandSize sz = OperandSize.s64,
  ]) {
    ubfm(rd, rn, lowBit, lowBit + width - 1, sz);
  }

  void sxtb(Register rd, Register rn, [OperandSize sz = OperandSize.s64]) {
    sbfm(rd, rn, 0, 7, sz);
  }

  void sxth(Register rd, Register rn, [OperandSize sz = OperandSize.s64]) {
    sbfm(rd, rn, 0, 15, sz);
  }

  void sxtw(Register rd, Register rn) {
    sbfm(rd, rn, 0, 31, OperandSize.s64);
  }

  void uxtb(Register rd, Register rn, [OperandSize sz = OperandSize.s64]) {
    ubfm(rd, rn, 0, 7, sz);
  }

  void uxth(Register rd, Register rn, [OperandSize sz = OperandSize.s64]) {
    ubfm(rd, rn, 0, 15, sz);
  }

  void asr(
    Register rd,
    Register rn,
    int shift, [
    OperandSize sz = OperandSize.s64,
  ]) {
    if (shift == 0) {
      mov(rd, rn, sz);
    } else {
      sbfm(rd, rn, shift, sz.bitWidth - 1, sz);
    }
  }

  void lsl(
    Register rd,
    Register rn,
    int shift, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert((0 <= shift) && (shift < sz.bitWidth));
    if (shift == 0) {
      mov(rd, rn, sz);
    } else {
      ubfm(rd, rn, sz.bitWidth - shift, sz.bitWidth - shift - 1, sz);
    }
  }

  void lsr(
    Register rd,
    Register rn,
    int shift, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert((0 <= shift) && (shift < sz.bitWidth));
    if (shift == 0) {
      mov(rd, rn, sz);
    } else {
      ubfm(rd, rn, shift, sz.bitWidth - 1, sz);
    }
  }

  void _emitBitfieldMove(
    int opcode,
    Register rd,
    Register rn,
    int immR,
    int immS,
    OperandSize sz,
  ) {
    assert(sz.is32or64);
    assert(0 <= immR && immR < sz.bitWidth);
    assert(0 <= immS && immS < sz.bitWidth);
    emit(
      opcode |
          rd.encodingRd() |
          rn.encodingRn() |
          (immS << 10) |
          (immR << 16) |
          (sz.is64 ? (B31 | B22) : 0),
    );
  }

  void asrv(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitDataProcessing2(B11 | B13, rd, rn, rm, sz);
  }

  void lslv(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitDataProcessing2(B13, rd, rn, rm, sz);
  }

  void lsrv(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitDataProcessing2(B10 | B13, rd, rn, rm, sz);
  }

  void sdiv(
    Register rd,
    Register rn,
    Register rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitDataProcessing2(B10 | B11, rd, rn, rm, sz);
  }

  void _emitDataProcessing2(
    int opcode,
    Register rd,
    Register rn,
    Register rm,
    OperandSize sz,
  ) {
    assert(sz.is32or64);
    emit(
      (B22 | B23 | B25 | B27 | B28) |
          opcode |
          rd.encodingRd() |
          rn.encodingRn() |
          rm.encodingRm() |
          (sz.is64 ? B31 : 0),
    );
  }

  void clz(Register rd, Register rn, [OperandSize sz = OperandSize.s64]) {
    _emitDataProcessing1(B12, rd, rn, sz);
  }

  void _emitDataProcessing1(
    int opcode,
    Register rd,
    Register rn,
    OperandSize sz,
  ) {
    assert(sz.is32or64);
    emit(
      (B22 | B23 | B25 | B27 | B28 | B30) |
          opcode |
          rd.encodingRd() |
          rn.encodingRn() |
          (sz.is64 ? B31 : 0),
    );
  }

  // Logical operations with immediate or shifted register.
  void and(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLogical(0, rd, rn, o, sz, false, true);
  }

  void ands(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLogical(B29 | B30, rd, rn, o, sz, true, true);
  }

  void eor(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLogical(B30, rd, rn, o, sz, false, true);
  }

  void orr(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLogical(B29, rd, rn, o, sz, false, true);
  }

  void tst(Register rn, Operand o, [OperandSize sz = OperandSize.s64]) {
    ands(ZR, rn, o, sz);
  }

  void andw(Register rd, Register rn, Operand o) {
    and(rd, rn, o, OperandSize.s32);
  }

  void eorw(Register rd, Register rn, Operand o) {
    eor(rd, rn, o, OperandSize.s32);
  }

  void orrw(Register rd, Register rn, Operand o) {
    orr(rd, rn, o, OperandSize.s32);
  }

  // Logical operations with shifted register.
  void bic(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLogical(B21, rd, rn, o, sz, false, false);
  }

  void bics(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLogical(B21 | B29 | B30, rd, rn, o, sz, false, false);
  }

  void eon(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLogical(B21 | B30, rd, rn, o, sz, false, false);
  }

  void orn(
    Register rd,
    Register rn,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLogical(B21 | B29, rd, rn, o, sz, false, false);
  }

  void mvn(Register rd, Operand o, [OperandSize sz = OperandSize.s64]) {
    orn(rd, ZR, o, sz);
  }

  void bicw(Register rd, Register rn, Operand o) {
    bic(rd, rn, o, OperandSize.s32);
  }

  void eonw(Register rd, Register rn, Operand o) {
    eon(rd, rn, o, OperandSize.s32);
  }

  void ornw(Register rd, Register rn, Operand o) {
    orn(rd, rn, o, OperandSize.s32);
  }

  void mov(Register rd, Register rn, [OperandSize sz = OperandSize.s64]) {
    if ((rd == SP) || (rn == SP)) {
      add(rd, rn, Immediate(0), sz);
    } else {
      orr(rd, ZR, rn, sz);
    }
  }

  void movw(Register rd, Register rn) {
    mov(rd, rn, OperandSize.s32);
  }

  void _emitLogical(
    int opcode,
    Register rd,
    Register rn,
    Operand o,
    OperandSize sz,
    bool setFlags,
    bool allowImmediate,
  ) {
    assert(sz.is32or64);
    if (o is Register) {
      o = ShiftedRegOperand(o, Shift.LSL, 0);
    }
    switch (o) {
      case Immediate():
        assert(allowImmediate);
        emit(
          B25 |
              B28 |
              opcode |
              rd.encodingRd(allowSP: !setFlags) |
              rn.encodingRn() |
              o.encodingBitMasks(sz) |
              (sz.is64 ? B31 : 0),
        );
      case ShiftedRegOperand():
        emit(
          B25 |
              B27 |
              opcode |
              rd.encodingRd() |
              rn.encodingRn() |
              o.encoding(sz) |
              (sz.is64 ? B31 : 0),
        );
      default:
        throw 'Unexpected operand ${o.runtimeType}';
    }
  }

  void movz(
    Register rd,
    int value, [
    int shift = 0,
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitMoveImm(B30, rd, value, shift, sz);
  }

  void movn(
    Register rd,
    int value, [
    int shift = 0,
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitMoveImm(0, rd, value, shift, sz);
  }

  void movk(
    Register rd,
    int value, [
    int shift = 0,
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitMoveImm(B29 | B30, rd, value, shift, sz);
  }

  void _emitMoveImm(
    int opcode,
    Register rd,
    int value,
    int shift,
    OperandSize sz,
  ) {
    assert(_isUint(16, value));
    assert(
      shift == 0 || shift == 16 || sz.is64 && (shift == 32 || shift == 48),
    );
    assert(sz.is32or64);
    emit(
      B28 |
          B25 |
          B23 |
          opcode |
          ((shift >> 4) << 21) |
          (value << 5) |
          rd.encodingRd() |
          (sz.is64 ? B31 : 0),
    );
  }

  void ldr(Register rt, Address a, [OperandSize sz = OperandSize.s64]) {
    final needsSignExtension = !sz.is64 && sz.isSigned;
    _emitLoadStore(
      B27 | B28 | B29 | (needsSignExtension ? B23 : B22),
      rt,
      a,
      sz,
    );
  }

  void str(Register rt, Address a, [OperandSize sz = OperandSize.s64]) {
    _emitLoadStore(B27 | B28 | B29, rt, a, sz);
  }

  void _emitLoadStore(int opcode, Register rt, Address a, OperandSize sz) {
    assert(!sz.is128);
    switch (a) {
      case RegOffsetAddress():
        emit(
          opcode |
              rt.encodingRt() |
              a.encoding(sz) |
              (sz.log2sizeInBytes << 30),
        );
      case RegExtRegAddress():
        emit(
          opcode | rt.encodingRt() | a.encoding | (sz.log2sizeInBytes << 30),
        );
      case WritebackRegOffsetAddress():
        // Same value and base registers in case of pre- and
        // post-indexing is unpredictable.
        assert(rt != a.base);
        emit(
          opcode |
              rt.encodingRt() |
              a.encoding(sz) |
              (sz.log2sizeInBytes << 30),
        );
      default:
        throw 'Unexpected address ${a.runtimeType}';
    }
  }

  /// Load-Acquire Register.
  void ldar(Register rt, Register rn, [OperandSize sz = OperandSize.s64]) {
    _emitLoadStoreExclusive(
      B10 | B11 | B12 | B13 | B14 | B15 | B22 | B23 | B27,
      ZR,
      rt,
      rn,
      sz,
    );
  }

  /// Store-Release Register.
  void stlr(Register rt, Register rn, [OperandSize sz = OperandSize.s64]) {
    _emitLoadStoreExclusive(
      B10 | B11 | B12 | B13 | B14 | B15 | B23 | B27,
      ZR,
      rt,
      rn,
      sz,
    );
  }

  /// Load-Exclusive Register.
  void ldxr(Register rt, Register rn, [OperandSize sz = OperandSize.s64]) {
    assert(sz.is64 || !sz.isSigned);
    _emitLoadStoreExclusive(
      B10 | B11 | B12 | B13 | B14 | B22 | B27,
      ZR,
      rt,
      rn,
      sz,
    );
  }

  /// Store-Exclusive Register.
  void stxr(
    Register rs,
    Register rt,
    Register rn, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert(rs != rt);
    assert(rs != rn || rs == ZR);
    _emitLoadStoreExclusive(B10 | B11 | B12 | B13 | B14 | B27, rs, rt, rn, sz);
  }

  void _emitLoadStoreExclusive(
    int opcode,
    Register rs,
    Register rt,
    Register rn,
    OperandSize sz,
  ) {
    assert(!sz.is128);
    emit(
      opcode |
          rn.encodingRn(allowSP: true) |
          rt.encodingRt() |
          rs.encodingRs() |
          (sz.log2sizeInBytes << 30),
    );
  }

  /// Clear Exclusive Monitor.
  void clrex() {
    emit(
      B0 |
          B1 |
          B2 |
          B3 |
          B4 |
          B6 |
          B8 |
          B9 |
          B10 |
          B11 |
          B12 |
          B13 |
          B16 |
          B17 |
          B24 |
          B26 |
          B28 |
          B30 |
          B31,
    );
  }

  void fldr(FPRegister rt, Address a, [OperandSize sz = OperandSize.s64]) {
    _emitFPLoadStore(B22 | B26 | B27 | B28 | B29, rt, a, sz);
  }

  void fstr(FPRegister rt, Address a, [OperandSize sz = OperandSize.s64]) {
    _emitFPLoadStore(B26 | B27 | B28 | B29, rt, a, sz);
  }

  void _emitFPLoadStore(int opcode, FPRegister rt, Address a, OperandSize sz) {
    switch (a) {
      case RegOffsetAddress():
        emit(
          opcode |
              rt.encodingRt |
              a.encoding(sz) |
              (sz.is128 ? B23 : 0) |
              ((sz.log2sizeInBytes & 3) << 30),
        );
      case RegExtRegAddress():
        emit(
          opcode |
              rt.encodingRt |
              a.encoding |
              (sz.is128 ? B23 : 0) |
              ((sz.log2sizeInBytes & 3) << 30),
        );
      case WritebackRegOffsetAddress():
        emit(
          opcode |
              rt.encodingRt |
              a.encoding(sz) |
              (sz.is128 ? B23 : 0) |
              ((sz.log2sizeInBytes & 3) << 30),
        );
      default:
        throw 'Unexpected address ${a.runtimeType}';
    }
  }

  void ldp(
    Register low,
    Register high,
    Address a, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert(low != high);
    assert(sz.is32or64);
    _emitLoadStorePair(
      B22 | B27 | B29 | (sz == OperandSize.s32 ? B30 : 0),
      low,
      high,
      a,
      sz,
    );
  }

  void stp(
    Register low,
    Register high,
    Address a, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitLoadStorePair(B27 | B29, low, high, a, sz);
  }

  void ldpsw(Register low, Register high, Address a) {
    ldp(low, high, a, OperandSize.s32);
  }

  void _emitLoadStorePair(
    int opcode,
    Register rt,
    Register rt2,
    Address a,
    OperandSize sz,
  ) {
    assert(sz.is32or64);
    switch (a) {
      case RegOffsetAddress():
        emit(
          opcode |
              rt.encodingRt() |
              rt2.encodingRt2() |
              a.encodingPair(sz) |
              (sz.is64 ? B31 : 0),
        );
      case WritebackRegOffsetAddress():
        // Same value and base registers in case of pre- and
        // post-indexing is unpredictable.
        assert(rt != a.base);
        assert(rt2 != a.base);
        emit(
          opcode |
              rt.encodingRt() |
              rt2.encodingRt2() |
              a.encodingPair(sz) |
              (sz.is64 ? B31 : 0),
        );
      default:
        throw 'Unexpected address ${a.runtimeType}';
    }
  }

  void fldp(
    FPRegister low,
    FPRegister high,
    Address a, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert(low != high);
    _emitFPLoadStorePair(B22 | B26 | B27 | B29, low, high, a, sz);
  }

  void fstp(
    FPRegister low,
    FPRegister high,
    Address a, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPLoadStorePair(B26 | B27 | B29, low, high, a, sz);
  }

  void _emitFPLoadStorePair(
    int opcode,
    FPRegister rt,
    FPRegister rt2,
    Address a,
    OperandSize sz,
  ) {
    assert(sz.is32or64 || sz.is128);
    switch (a) {
      case RegOffsetAddress():
        emit(
          opcode |
              rt.encodingRt |
              rt2.encodingRt2 |
              a.encodingPair(sz) |
              (sz.is64 ? B30 : (sz.is128 ? B31 : 0)),
        );
      case WritebackRegOffsetAddress():
        emit(
          opcode |
              rt.encodingRt |
              rt2.encodingRt2 |
              a.encodingPair(sz) |
              (sz.is64 ? B30 : (sz.is128 ? B31 : 0)),
        );
      default:
        throw 'Unexpected address ${a.runtimeType}';
    }
  }

  void nop() {
    emit(
      B31 | B30 | B28 | B26 | B24 | B17 | B16 | B13 | B4 | B3 | B2 | B1 | B0,
    );
  }

  /// Form PC-relative address: [rd] = PC of this instruction + [offset].
  void adr(Register rd, int offset) {
    assert(_isInt(21, offset));
    emit(
      B28 |
          ((offset & 0x3) << 29) |
          (((offset >> 2) & 0x7ffff) << 5) |
          rd.encodingRd(),
    );
  }

  void b(Label label, [Condition condition = Condition.unconditional]) {
    final branchOffset = length;
    if (condition == Condition.unconditional) {
      emit(B28 | B26 | label.encodingImm26(branchOffset));
    } else {
      emit(
        B30 |
            B28 |
            B26 |
            label.encodingImm19(branchOffset) |
            condition.encoding,
      );
    }
  }

  void cbz(Register rt, Label label, [OperandSize sz = OperandSize.s64]) {
    _emitCompareAndBranch(rt, label, sz, false);
  }

  void cbnz(Register rt, Label label, [OperandSize sz = OperandSize.s64]) {
    _emitCompareAndBranch(rt, label, sz, true);
  }

  void _emitCompareAndBranch(
    Register rt,
    Label label,
    OperandSize sz,
    bool isNonZero,
  ) {
    assert(sz.is32or64);
    final branchOffset = length;
    emit(
      B29 |
          B28 |
          B26 |
          (isNonZero ? B24 : 0) |
          label.encodingImm19(branchOffset) |
          rt.encodingRt() |
          (sz.is64 ? B31 : 0),
    );
  }

  void tbz(
    Register rt,
    int bitNumber,
    Label label, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitTestAndBranch(rt, bitNumber, label, sz, false);
  }

  void tbnz(
    Register rt,
    int bitNumber,
    Label label, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitTestAndBranch(rt, bitNumber, label, sz, true);
  }

  void _emitTestAndBranch(
    Register rt,
    int bitNumber,
    Label label,
    OperandSize sz,
    bool isNonZero,
  ) {
    assert(sz.is32or64);
    assert(0 <= bitNumber && bitNumber < sz.bitWidth);
    final branchOffset = length;
    emit(
      B29 |
          B28 |
          B26 |
          B25 |
          (isNonZero ? B24 : 0) |
          ((bitNumber & 0x1f) << 19) |
          label.encodingImm14(branchOffset) |
          rt.encodingRt() |
          (bitNumber >= 32 ? B31 : 0),
    );
  }

  void br(Register rn) {
    _emitBranchReg(0, rn);
  }

  void blr(Register rn) {
    _emitBranchReg(B21, rn);
  }

  void ret([Register rn = LR]) {
    _emitBranchReg(B22, rn);
  }

  void _emitBranchReg(int opcode, Register rn) {
    emit(
      B31 |
          B30 |
          B28 |
          B26 |
          B25 |
          B20 |
          B19 |
          B18 |
          B17 |
          B16 |
          opcode |
          rn.encodingRn(),
    );
  }

  void brk(int imm) {
    assert(_isUint(16, imm));
    emit(B31 | B30 | B28 | B26 | B21 | (imm << 5));
  }

  void scvtf(
    FPRegister rd,
    Register rn, [
    OperandSize srcSize = OperandSize.s64,
    OperandSize dstSize = OperandSize.s64,
  ]) {
    assert(srcSize.is32or64);
    assert(dstSize.is16or32or64);
    emit(
      B17 |
          B21 |
          B25 |
          B26 |
          B27 |
          B28 |
          rd.encodingRd |
          rn.encodingRn() |
          (dstSize.is64 ? B22 : (dstSize.is32 ? 0 : (B22 | B23))) |
          (srcSize.is64 ? B31 : 0),
    );
  }

  void fcvt(
    FPRegister rd,
    FPRegister rn, [
    OperandSize srcSize = OperandSize.s64,
    OperandSize dstSize = OperandSize.s64,
  ]) {
    assert(srcSize.is16or32or64);
    assert(dstSize.is16or32or64);
    assert(srcSize.sizeInBytes != dstSize.sizeInBytes);
    emit(
      B14 |
          B17 |
          B21 |
          B25 |
          B26 |
          B27 |
          B28 |
          rd.encodingRd |
          rn.encodingRn |
          (dstSize.is64 ? B15 : (dstSize.is32 ? 0 : (B15 | B16))) |
          (srcSize.is64 ? B22 : (srcSize.is32 ? 0 : (B22 | B23))),
    );
  }

  void fcvtas(
    Register rd,
    FPRegister rn, [
    OperandSize srcSize = OperandSize.s64,
    OperandSize dstSize = OperandSize.s64,
  ]) {
    _emitFPConversionToInteger(B18, rd, rn, srcSize, dstSize);
  }

  void fcvtzs(
    Register rd,
    FPRegister rn, [
    OperandSize srcSize = OperandSize.s64,
    OperandSize dstSize = OperandSize.s64,
  ]) {
    _emitFPConversionToInteger(B19 | B20, rd, rn, srcSize, dstSize);
  }

  void fcvtms(
    Register rd,
    FPRegister rn, [
    OperandSize srcSize = OperandSize.s64,
    OperandSize dstSize = OperandSize.s64,
  ]) {
    _emitFPConversionToInteger(B20, rd, rn, srcSize, dstSize);
  }

  void fcvtps(
    Register rd,
    FPRegister rn, [
    OperandSize srcSize = OperandSize.s64,
    OperandSize dstSize = OperandSize.s64,
  ]) {
    _emitFPConversionToInteger(B19, rd, rn, srcSize, dstSize);
  }

  void _emitFPConversionToInteger(
    int opcode,
    Register rd,
    FPRegister rn,
    OperandSize srcSize,
    OperandSize dstSize,
  ) {
    assert(srcSize.is16or32or64);
    assert(dstSize.is32or64);
    emit(
      B21 |
          B25 |
          B26 |
          B27 |
          B28 |
          opcode |
          rd.encodingRd() |
          rn.encodingRn |
          (srcSize.is64 ? B22 : (dstSize.is32 ? 0 : (B22 | B23))) |
          (dstSize.is64 ? B31 : 0),
    );
  }

  void fmov(
    PhysicalRegister rd,
    Operand o, [
    OperandSize sz = OperandSize.s64,
  ]) {
    assert(sz.is16or32or64);
    switch (rd) {
      case FPRegister():
        switch (o) {
          case FPRegister():
            emit(
              B14 |
                  B21 |
                  B25 |
                  B26 |
                  B27 |
                  B28 |
                  rd.encodingRd |
                  o.encodingRn |
                  (sz.is64 ? B22 : (sz.is32 ? 0 : (B22 | B23))),
            );
            break;
          case Register():
            assert(sz.is32or64);
            emit(
              B16 |
                  B17 |
                  B18 |
                  B21 |
                  B25 |
                  B26 |
                  B27 |
                  B28 |
                  rd.encodingRd |
                  o.encodingRn() |
                  (sz.is64 ? (B22 | B31) : 0),
            );
            break;
          case Immediate():
            emit(
              B12 |
                  B21 |
                  B25 |
                  B26 |
                  B27 |
                  B28 |
                  rd.encodingRd |
                  (o.encodingFpImm(sz) << 13) |
                  (sz.is64 ? B22 : (sz.is32 ? 0 : (B22 | B23))),
            );
            break;
          default:
            throw 'Unexpected operand ${o.runtimeType}';
        }
      case Register():
        switch (o) {
          case FPRegister():
            assert(sz.is32or64);
            emit(
              B17 |
                  B18 |
                  B21 |
                  B25 |
                  B26 |
                  B27 |
                  B28 |
                  rd.encodingRd() |
                  o.encodingRn |
                  (sz.is64 ? (B22 | B31) : 0),
            );
            break;
          default:
            throw 'Unexpected operand ${o.runtimeType}';
        }
      default:
        throw 'Unexpected destination register ${rd.runtimeType}';
    }
  }

  // Advanced SIMD copy.

  void smov(Register rd, VectorElement vn, [OperandSize sz = .s64]) {
    assert(sz.is32or64);
    assert(vn.sz.sizeInBytes < sz.sizeInBytes);
    _emitAdvancedSIMDCopy(
      B11 | B13,
      rd.encodingRd(),
      vn.reg.encodingRn,
      vn.encodingImm5,
      sz.is64,
    );
  }

  void umov(Register rd, VectorElement vn) {
    _emitAdvancedSIMDCopy(
      B11 | B12 | B13,
      rd.encodingRd(),
      vn.reg.encodingRn,
      vn.encodingImm5,
      vn.sz.is64,
    );
  }

  void ins(VectorElement vd, Operand o) {
    final sz = vd.sz;
    switch (o) {
      case VectorElement():
        assert(sz == o.sz);
        _emitAdvancedSIMDCopy(
          B29 | (o.encodingImm4 << 11),
          vd.reg.encodingRd,
          o.reg.encodingRn,
          vd.encodingImm5,
          true,
        );
      case Register():
        _emitAdvancedSIMDCopy(
          B11 | B12,
          vd.reg.encodingRd,
          o.encodingRn(),
          vd.encodingImm5,
          true,
        );
      default:
        throw 'Unexpected operand ${o.runtimeType}';
    }
  }

  void dup(
    FPRegister vd,
    Operand o, {
    OperandSize? elemSz,
    OperandSize vecSz = .simd128,
  }) {
    assert(vecSz.is64or128);
    switch (o) {
      case VectorElement():
        assert(elemSz == null || elemSz == o.sz);
        assert(vecSz.is128 || !o.sz.is64);
        _emitAdvancedSIMDCopy(
          0,
          vd.encodingRd,
          o.reg.encodingRn,
          o.encodingImm5,
          vecSz.is128,
        );
      case Register():
        final sz = elemSz!;
        assert(!sz.is128);
        assert(vecSz.is128 || !sz.is64);
        _emitAdvancedSIMDCopy(
          B11,
          vd.encodingRd,
          o.encodingRn(),
          1 << sz.log2sizeInBytes,
          vecSz.is128,
        );
      default:
        throw 'Unexpected operand ${o.runtimeType}';
    }
  }

  void _emitAdvancedSIMDCopy(int opcode, int rd, int rn, int imm5, bool q) {
    emit(
      B10 | B25 | B26 | B27 | opcode | rd | rn | (imm5 << 16) | (q ? B30 : 0),
    );
  }

  // Advanced SIMD three same.

  void vand(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm, [
    OperandSize sz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSame(B11 | B12, vd, vn, vm, sz);
  }

  void vbic(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm, [
    OperandSize sz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSame(B11 | B12 | B22, vd, vn, vm, sz);
  }

  void vorr(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm, [
    OperandSize sz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSame(B11 | B12 | B23, vd, vn, vm, sz);
  }

  void veor(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm, [
    OperandSize sz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSame(B11 | B12 | B29, vd, vn, vm, sz);
  }

  void vmov(FPRegister vd, FPRegister vn, [OperandSize sz = .simd128]) {
    vorr(vd, vn, vn, sz);
  }

  void vadd(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameInt(B15, vd, vn, vm, elemSz, vecSz);
  }

  void vsub(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameInt(B15 | B29, vd, vn, vm, elemSz, vecSz);
  }

  void vmul(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is64);
    _emitAdvancedSIMDThreeSameInt(B11 | B12 | B15, vd, vn, vm, elemSz, vecSz);
  }

  void vcmeq(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameInt(B11 | B15 | B29, vd, vn, vm, elemSz, vecSz);
  }

  void vcmgt(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameInt(B12 | B13, vd, vn, vm, elemSz, vecSz);
  }

  void vcmge(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameInt(B11 | B12 | B13, vd, vn, vm, elemSz, vecSz);
  }

  void vsmax(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is64);
    _emitAdvancedSIMDThreeSameInt(B13 | B14, vd, vn, vm, elemSz, vecSz);
  }

  void vsmin(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is64);
    _emitAdvancedSIMDThreeSameInt(B11 | B13 | B14, vd, vn, vm, elemSz, vecSz);
  }

  void vumaxp(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is64);
    _emitAdvancedSIMDThreeSameInt(B13 | B15 | B29, vd, vn, vm, elemSz, vecSz);
  }

  void vsshl(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameInt(B14, vd, vn, vm, elemSz, vecSz);
  }

  void vushl(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameInt(B14 | B29, vd, vn, vm, elemSz, vecSz);
  }

  void vfadd(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(B12 | B14 | B15, vd, vn, vm, elemSz, vecSz);
  }

  void vfsub(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B12 | B14 | B15 | B23,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void vfmul(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B11 | B12 | B14 | B15 | B29,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void vfdiv(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B11 | B12 | B13 | B14 | B15 | B29,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void vfcmeq(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(B13 | B14 | B15, vd, vn, vm, elemSz, vecSz);
  }

  void vfcmge(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B13 | B14 | B15 | B29,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void vfcmgt(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B13 | B14 | B15 | B23 | B29,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void vfmax(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B12 | B13 | B14 | B15,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void vfmin(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B12 | B13 | B14 | B15 | B23,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void vfrecps(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B11 | B12 | B13 | B14 | B15,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void vfrsqrts(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDThreeSameFP(
      B11 | B12 | B13 | B14 | B15 | B23,
      vd,
      vn,
      vm,
      elemSz,
      vecSz,
    );
  }

  void _emitAdvancedSIMDThreeSameInt(
    int opcode,
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz,
    OperandSize vecSz,
  ) {
    assert(!elemSz.is128);
    assert(vecSz.is128 || !elemSz.is64);
    _emitAdvancedSIMDThreeSame(
      opcode | (elemSz.log2sizeInBytes << 22),
      vd,
      vn,
      vm,
      vecSz,
    );
  }

  void _emitAdvancedSIMDThreeSameFP(
    int opcode,
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize elemSz,
    OperandSize vecSz,
  ) {
    assert(elemSz.is32or64);
    assert(vecSz.is128 || !elemSz.is64);
    _emitAdvancedSIMDThreeSame(
      opcode | (elemSz.is64 ? B22 : 0),
      vd,
      vn,
      vm,
      vecSz,
    );
  }

  void _emitAdvancedSIMDThreeSame(
    int opcode,
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    OperandSize sz,
  ) {
    assert(sz.is64or128);
    emit(
      B10 |
          B21 |
          B25 |
          B26 |
          B27 |
          opcode |
          vd.encodingRd |
          vn.encodingRn |
          vm.encodingRm |
          (sz.is128 ? B30 : 0),
    );
  }

  // Advanced SIMD two-register miscellaneous.

  void vnot(FPRegister vd, FPRegister vn, [OperandSize sz = .simd128]) {
    _emitAdvancedSIMDTwoRegMisc(B12 | B14 | B29, vd, vn, sz);
  }

  void vrev64(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is64 && !elemSz.is128);
    _emitAdvancedSIMDTwoRegMisc(elemSz.log2sizeInBytes << 22, vd, vn, vecSz);
  }

  void vabs(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is128);
    assert(vecSz.is128 || !elemSz.is64);
    _emitAdvancedSIMDTwoRegMisc(
      B12 | B13 | B15 | (elemSz.log2sizeInBytes << 22),
      vd,
      vn,
      vecSz,
    );
  }

  void vneg(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is128);
    assert(vecSz.is128 || !elemSz.is64);
    _emitAdvancedSIMDTwoRegMisc(
      B12 | B13 | B15 | B29 | (elemSz.log2sizeInBytes << 22),
      vd,
      vn,
      vecSz,
    );
  }

  void vfabs(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDTwoRegMiscFP(
      B12 | B13 | B14 | B15 | B23,
      vd,
      vn,
      elemSz,
      vecSz,
    );
  }

  void vfneg(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDTwoRegMiscFP(
      B12 | B13 | B14 | B15 | B23 | B29,
      vd,
      vn,
      elemSz,
      vecSz,
    );
  }

  void vfsqrt(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDTwoRegMiscFP(
      B12 | B13 | B14 | B15 | B16 | B23 | B29,
      vd,
      vn,
      elemSz,
      vecSz,
    );
  }

  void vfrecpe(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDTwoRegMiscFP(
      B12 | B14 | B15 | B16 | B23,
      vd,
      vn,
      elemSz,
      vecSz,
    );
  }

  void vfrsqrte(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    _emitAdvancedSIMDTwoRegMiscFP(
      B12 | B14 | B15 | B16 | B23 | B29,
      vd,
      vn,
      elemSz,
      vecSz,
    );
  }

  void _emitAdvancedSIMDTwoRegMiscFP(
    int opcode,
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz,
    OperandSize vecSz,
  ) {
    assert(elemSz.is32or64);
    assert(vecSz.is128 || !elemSz.is64);
    _emitAdvancedSIMDTwoRegMisc(
      opcode | (elemSz.is64 ? B22 : 0),
      vd,
      vn,
      vecSz,
    );
  }

  void _emitAdvancedSIMDTwoRegMisc(
    int opcode,
    FPRegister vd,
    FPRegister vn,
    OperandSize sz,
  ) {
    assert(sz.is64or128);
    emit(
      B11 |
          B21 |
          B25 |
          B26 |
          B27 |
          opcode |
          vd.encodingRd |
          vn.encodingRn |
          (sz.is128 ? B30 : 0),
    );
  }

  // Advanced SIMD across lanes.

  void vuminv(
    FPRegister vd,
    FPRegister vn,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is64 && !elemSz.is128);
    assert(vecSz.is128 || !elemSz.is32);
    _emitAdvancedSIMDAcrossLanes(
      B13 | B15 | B16 | B29 | (elemSz.log2sizeInBytes << 22),
      vd,
      vn,
      vecSz,
    );
  }

  void _emitAdvancedSIMDAcrossLanes(
    int opcode,
    FPRegister vd,
    FPRegister vn,
    OperandSize sz,
  ) {
    assert(sz.is64or128);
    emit(
      B11 |
          B20 |
          B21 |
          B25 |
          B26 |
          B27 |
          opcode |
          vd.encodingRd |
          vn.encodingRn |
          (sz.is128 ? B30 : 0),
    );
  }

  // Advanced SIMD extract.

  void vext(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm,
    int index, [
    OperandSize sz = .simd128,
  ]) {
    assert(sz.is64or128);
    assert(0 <= index && index < sz.sizeInBytes);
    emit(
      B25 |
          B26 |
          B27 |
          B29 |
          vd.encodingRd |
          vn.encodingRn |
          vm.encodingRm |
          (index << 11) |
          (sz.is128 ? B30 : 0),
    );
  }

  // Advanced SIMD table lookup.

  void vtbl1(
    FPRegister vd,
    FPRegister vn,
    FPRegister vm, [
    OperandSize sz = .simd128,
  ]) {
    assert(sz.is64or128);
    emit(
      B25 |
          B26 |
          B27 |
          vd.encodingRd |
          vn.encodingRn |
          vm.encodingRm |
          (sz.is128 ? B30 : 0),
    );
  }

  // Advanced SIMD shift by immediate.

  void vshl(
    FPRegister vd,
    FPRegister vn,
    int shift,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is128);
    assert(vecSz.is128 || !elemSz.is64);
    assert(0 <= shift && shift < elemSz.bitWidth);
    _emitAdvancedSIMDShiftByImm(
      B12 | B14,
      vd,
      vn,
      elemSz.bitWidth + shift,
      vecSz,
    );
  }

  void vsshr(
    FPRegister vd,
    FPRegister vn,
    int shift,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is128);
    assert(vecSz.is128 || !elemSz.is64);
    assert(1 <= shift && shift <= elemSz.bitWidth);
    _emitAdvancedSIMDShiftByImm(0, vd, vn, elemSz.bitWidth * 2 - shift, vecSz);
  }

  void vushr(
    FPRegister vd,
    FPRegister vn,
    int shift,
    OperandSize elemSz, [
    OperandSize vecSz = .simd128,
  ]) {
    assert(!elemSz.is128);
    assert(vecSz.is128 || !elemSz.is64);
    assert(1 <= shift && shift <= elemSz.bitWidth);
    _emitAdvancedSIMDShiftByImm(
      B29,
      vd,
      vn,
      elemSz.bitWidth * 2 - shift,
      vecSz,
    );
  }

  void _emitAdvancedSIMDShiftByImm(
    int opcode,
    FPRegister vd,
    FPRegister vn,
    int immhb,
    OperandSize sz,
  ) {
    assert(sz.is64or128);
    assert(0x08 <= immhb && immhb <= 0x7f);
    emit(
      B10 |
          B24 |
          B25 |
          B26 |
          B27 |
          opcode |
          (immhb << 16) |
          vd.encodingRd |
          vn.encodingRn |
          (sz.is128 ? B30 : 0),
    );
  }

  void fabs(FPRegister rd, FPRegister rn, [OperandSize sz = OperandSize.s64]) {
    _emitFPDataProcessing1(B15, rd, rn, sz);
  }

  void fneg(FPRegister rd, FPRegister rn, [OperandSize sz = OperandSize.s64]) {
    _emitFPDataProcessing1(B16, rd, rn, sz);
  }

  void fsqrt(FPRegister rd, FPRegister rn, [OperandSize sz = OperandSize.s64]) {
    _emitFPDataProcessing1(B15 | B16, rd, rn, sz);
  }

  void frintp(
    FPRegister rd,
    FPRegister rn, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPDataProcessing1(B15 | B18, rd, rn, sz);
  }

  void frintm(
    FPRegister rd,
    FPRegister rn, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPDataProcessing1(B16 | B18, rd, rn, sz);
  }

  void frintz(
    FPRegister rd,
    FPRegister rn, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPDataProcessing1(B15 | B16 | B18, rd, rn, sz);
  }

  void frinta(
    FPRegister rd,
    FPRegister rn, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPDataProcessing1(B17 | B18, rd, rn, sz);
  }

  void _emitFPDataProcessing1(
    int opcode,
    FPRegister rd,
    FPRegister rn,
    OperandSize sz,
  ) {
    assert(sz.is16or32or64);
    emit(
      B14 |
          B21 |
          B25 |
          B26 |
          B27 |
          B28 |
          opcode |
          rd.encodingRd |
          rn.encodingRn |
          (sz.is64 ? B22 : (sz.is32 ? 0 : (B22 | B23))),
    );
  }

  void fadd(
    FPRegister rd,
    FPRegister rn,
    FPRegister rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPBinary(B13, rd, rn, rm, sz);
  }

  void fsub(
    FPRegister rd,
    FPRegister rn,
    FPRegister rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPBinary(B12 | B13, rd, rn, rm, sz);
  }

  void fmul(
    FPRegister rd,
    FPRegister rn,
    FPRegister rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPBinary(0, rd, rn, rm, sz);
  }

  void fdiv(
    FPRegister rd,
    FPRegister rn,
    FPRegister rm, [
    OperandSize sz = OperandSize.s64,
  ]) {
    _emitFPBinary(B12, rd, rn, rm, sz);
  }

  void _emitFPBinary(
    int opcode,
    FPRegister rd,
    FPRegister rn,
    FPRegister rm,
    OperandSize sz,
  ) {
    assert(sz.is16or32or64);
    emit(
      B11 |
          B21 |
          B25 |
          B26 |
          B27 |
          B28 |
          opcode |
          rd.encodingRd |
          rn.encodingRn |
          rm.encodingRm |
          (sz.is64 ? B22 : (sz.is32 ? 0 : (B22 | B23))),
    );
  }

  void fcmp(FPRegister rn, Operand o, [OperandSize sz = OperandSize.s64]) {
    _emitFPCompare(0, rn, o, sz);
  }

  void _emitFPCompare(int opcode, FPRegister rn, Operand o, OperandSize sz) {
    assert(sz.is16or32or64);
    switch (o) {
      case FPRegister():
        emit(
          B13 |
              B21 |
              B25 |
              B26 |
              B27 |
              B28 |
              opcode |
              rn.encodingRn |
              o.encodingRm |
              (sz.is64 ? B22 : (sz.is32 ? 0 : (B22 | B23))),
        );
      case Immediate(value: 0):
        emit(
          B3 |
              B13 |
              B21 |
              B25 |
              B26 |
              B27 |
              B28 |
              opcode |
              rn.encodingRn |
              (sz.is64 ? B22 : (sz.is32 ? 0 : (B22 | B23))),
        );

      default:
        throw 'Unexpected operand ${o.runtimeType} $o';
    }
  }
}

bool _isUint(int numBits, int value) => (value >>> numBits) == 0;
bool _isInt(int numBits, int value) {
  final shiftedOut = value >> (numBits - 1);
  return shiftedOut == 0 || shiftedOut == -1;
}

extension on Register {
  int encoding({bool allowSP = false}) {
    if (allowSP) {
      assert(0 <= index && index <= 30 || this == SP);
      return (this == SP) ? 31 : index;
    } else {
      assert(0 <= index && index <= 30 || this == ZR);
      return (this == ZR) ? 31 : index;
    }
  }

  int encodingRd({bool allowSP = false}) => encoding(allowSP: allowSP);
  int encodingRn({bool allowSP = false}) => encoding(allowSP: allowSP) << 5;
  int encodingRa({bool allowSP = false}) => encoding(allowSP: allowSP) << 10;
  int encodingRm({bool allowSP = false}) => encoding(allowSP: allowSP) << 16;
  int encodingRs({bool allowSP = false}) => encoding(allowSP: allowSP) << 16;
  int encodingRt({bool allowSP = false}) => encoding(allowSP: allowSP);
  int encodingRt2({bool allowSP = false}) => encoding(allowSP: allowSP) << 10;
}

extension on FPRegister {
  int get encodingRd => index;
  int get encodingRt => index;
  int get encodingRt2 => index << 10;
  int get encodingRn => index << 5;
  int get encodingRm => index << 16;
}

extension on Immediate {
  int get encodingImm12 {
    if (_isUint(12, value)) {
      return value << 10;
    } else if (value & 0xfff == 0 && _isUint(12, value >> 12)) {
      return B22 | ((value >> 12) << 10);
    } else {
      throw 'Immediate $value cannot be encoded as imm12';
    }
  }

  int encodingBitMasks(OperandSize sz) =>
      tryEncodingBitMasks(sz) ??
      (throw 'Immediate $value cannot be encoded as bitmasks');

  int? tryEncodingBitMasks(OperandSize sz) {
    assert(sz.is32or64);
    int value = this.value;
    if (sz.is32) {
      // Ignore high 32 bits of 32-bit operands.
      value = value & 0xffffffff;
    }

    var n = 0;
    var immS = 0;
    var immR = 0;

    // Logical immediates are encoded using parameters N, imms and immr using
    // the following table:
    //
    //  N   imms    immr    size     S       R
    //  1  ssssss  rrrrrr    64    ssssss  rrrrrr
    //  0  0sssss  xrrrrr    32    sssss   rrrrr
    //  0  10ssss  xxrrrr    16    ssss    rrrr
    //  0  110sss  xxxrrr     8    sss     rrr
    //  0  1110ss  xxxxrr     4    ss      rr
    //  0  11110s  xxxxxr     2    s       r
    // (s bits must not be all set)
    //
    // A pattern is constructed of size bits, where the least significant S+1
    // bits are set. The pattern is rotated right by R, and repeated across a
    // 32 or 64-bit value, depending on destination register width.
    //
    // To test if an arbitrary immediate can be encoded using this scheme, an
    // iterative algorithm is used.

    // 1. If the value has all set or all clear bits, it can't be encoded.
    if (value == 0 || value == -1 || (sz.is32 && value == 0xffffffff)) {
      return null;
    }

    int width = sz.bitWidth;
    final leadingZeros = _countLeadingZeros(value, sz);
    final leadingOnes = _countLeadingZeros(
      ~value & (sz.is32 ? 0xffffffff : -1),
      sz,
    );
    final trailingZeros = value.trailingZeroBitCount;
    final trailingOnes = (~value).trailingZeroBitCount;
    int setBits = value.oneBitCount;

    // The fixed bits in the immediate s field.
    // If width == 64 (X reg), start at 0xFFFFFF80.
    // If width == 32 (W reg), start at 0xFFFFFFC0, as the iteration for 64-bit
    // widths won't be executed.
    var immSFixed = sz.is64 ? -128 : -64;
    const immSMask = 0x3F;

    for (;;) {
      // 2. If the value is two bits wide, it can be encoded.
      if (width == 2) {
        n = 0;
        immS = 0x3C;
        immR = (value & 3) - 1;
        break;
      }

      n = (width == 64) ? 1 : 0;
      immS = ((immSFixed | (setBits - 1)) & immSMask);
      if ((leadingZeros + setBits) == width) {
        immR = 0;
      } else {
        immR = (leadingZeros > 0) ? (width - trailingZeros) : leadingOnes;
      }

      // 3. If the sum of leading zeros, trailing zeros and set bits is equal to
      //    the bit width of the value, it can be encoded.
      if (leadingZeros + trailingZeros + setBits == width) {
        break;
      }

      // 4. If the sum of leading ones, trailing ones and unset bits in the
      //    value is equal to the bit width of the value, it can be encoded.
      if (leadingOnes + trailingOnes + (width - setBits) == width) {
        break;
      }

      // 5. If the most-significant half of the bitwise value is equal to the
      //    least-significant half, return to step 2 using the least-significant
      //    half of the value.
      final mask = (1 << (width >> 1)) - 1;
      if ((value & mask) == ((value >> (width >> 1)) & mask)) {
        width >>= 1;
        setBits >>= 1;
        immSFixed >>= 1;
        continue;
      }

      // 6. Otherwise, the value can't be encoded.
      return null;
    }
    assert(_isUint(6, immR));
    assert(_isUint(6, immS));
    return (n << 22) | (immR << 16) | (immS << 10);
  }

  static int _countLeadingZeros(int value, OperandSize sz) =>
      value < 0 ? 0 : (sz.bitWidth - value.bitLength);

  int encodingFpImm(OperandSize sz) =>
      tryEncodingFpImm(sz) ??
      (throw 'Immediate $value cannot be encoded as FP immediate');

  int? tryEncodingFpImm(OperandSize sz) {
    if (!sz.is64) {
      throw 'Unimplemented FP immediates of size $sz';
    }
    // value: aBbbbbbb bbcdefgh 00000000 00000000 00000000 00000000 00000000 00000000
    // encoded as: abcdefgh (where B = NOT(b)).
    final int value = this.value;
    if (value & ((1 << 48) - 1) != 0) {
      return null;
    }
    final int bitB = (value >> 62) & 0x1;
    const int maskb = 0xff << 54;
    if ((value & maskb) != ((bitB - 1) & maskb)) {
      return null;
    }
    return (((value >> 63) & 0x1) << 7) |
        ((((~value) >> 62) & 0x1) << 6) |
        ((value >> 48) & 0x3f);
  }
}

extension on ExtRegOperand {
  int get encoding {
    assert(0 <= shiftAmount && shiftAmount <= 4);
    return B21 | reg.encodingRm() | (ext.index << 13) | (shiftAmount << 10);
  }
}

extension on ShiftedRegOperand {
  int encoding(OperandSize sz) {
    assert(0 <= shiftAmount && shiftAmount < sz.bitWidth);
    return reg.encodingRm() | (shift.index << 22) | (shiftAmount << 10);
  }
}

extension on RegOffsetAddress {
  int encoding(OperandSize sz) {
    final scale = sz.log2sizeInBytes;
    if (_isUint(12 + scale, offset) && ((offset & (sz.sizeInBytes - 1)) == 0)) {
      return B24 | ((offset >> scale) << 10) | base.encodingRn(allowSP: true);
    } else if (_isInt(9, offset)) {
      return ((offset & 0x1ff) << 12) | base.encodingRn(allowSP: true);
    } else {
      throw 'Address offset is out of range: $offset';
    }
  }

  int encodingPair(OperandSize sz) {
    final scale = sz.log2sizeInBytes;
    assert(_isInt(7 + scale, offset) && ((offset & (sz.sizeInBytes - 1)) == 0));
    return B24 |
        (((offset >> scale) & 0x7f) << 15) |
        base.encodingRn(allowSP: true);
  }
}

extension on WritebackRegOffsetAddress {
  int encoding(OperandSize sz) {
    assert(_isInt(9, offset));
    return (isPostIndexed ? B10 : (B10 | B11)) |
        ((offset & 0x1ff) << 12) |
        base.encodingRn(allowSP: true);
  }

  int encodingPair(OperandSize sz) {
    final scale = sz.log2sizeInBytes;
    assert(_isInt(7 + scale, offset) && ((offset & (sz.sizeInBytes - 1)) == 0));
    return (isPostIndexed ? B23 : (B23 | B24)) |
        (((offset >> scale) & 0x7f) << 15) |
        base.encodingRn(allowSP: true);
  }
}

extension on RegExtRegAddress {
  int get encoding {
    assert(ext == .UXTW || ext == .UXTX || ext == .SXTW || ext == .SXTX);
    return B11 |
        B21 |
        base.encodingRn(allowSP: true) |
        (scaled ? B12 : 0) |
        (ext.index << 13) |
        reg.encodingRm();
  }
}

extension on VectorElement {
  int get encodingImm4 => index << sz.log2sizeInBytes;
  int get encodingImm5 => ((index << 1) | 1) << sz.log2sizeInBytes;
}

extension on Label {
  int encodingImm14(int branchOffset) {
    final relativeOffset = relativeBranchOffset(branchOffset);
    assert(_isInt(14, relativeOffset));
    return (relativeOffset & 0x3fff) << 5;
  }

  int encodingImm19(int branchOffset) {
    final relativeOffset = relativeBranchOffset(branchOffset);
    assert(_isInt(19, relativeOffset));
    return (relativeOffset & 0x7ffff) << 5;
  }

  int encodingImm26(int branchOffset) {
    final relativeOffset = relativeBranchOffset(branchOffset);
    assert(_isInt(26, relativeOffset));
    return (relativeOffset & 0x3ffffff);
  }
}

extension on Condition {
  int get encoding => switch (this) {
    .equal => 0, // EQ
    .notEqual => 1, // NE
    .unsignedGreaterOrEqual => 2, // CS/HS
    .unsignedLess => 3, // CC/LO
    .negative => 4, // MI
    .positiveOrZero => 5, // PL
    .overflow => 6, // VS
    .noOverflow => 7, // VC
    .unsignedGreater => 8, // HI
    .unsignedLessOrEqual => 9, // LS
    .greaterOrEqual => 10, // GE
    .less => 11, // LT
    .greater => 12, // GT
    .lessOrEqual => 13, // LE
    .unconditional => 14, // AL
  };

  Condition get inverted => switch (this) {
    .equal => .notEqual,
    .notEqual => .equal,
    .unsignedGreaterOrEqual => .unsignedLess,
    .unsignedLess => .unsignedGreaterOrEqual,
    .negative => .positiveOrZero,
    .positiveOrZero => .negative,
    .overflow => .noOverflow,
    .noOverflow => .overflow,
    .unsignedGreater => .unsignedLessOrEqual,
    .unsignedLessOrEqual => .unsignedGreater,
    .greaterOrEqual => .less,
    .less => .greaterOrEqual,
    .greater => .lessOrEqual,
    .lessOrEqual => .greater,
    .unconditional => throw '${this} cannot be negated',
  };
}
