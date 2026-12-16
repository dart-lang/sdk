// Copyright (c) 2026 the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:math' as math;

import 'package:cfg/ir/constant_value.dart';
import 'package:cfg/ir/field.dart';
import 'package:cfg/ir/functions.dart';
import 'package:cfg/ir/global_context.dart';
import 'package:cfg/ir/instructions.dart';
import 'package:cfg/ir/simd_operations.dart';
import 'package:cfg/ir/types.dart';
import 'package:cfg/utils/misc.dart';
import 'package:kernel/ast.dart' as ast;
import 'package:native_compiler/back_end/arm64/assembler.dart';
import 'package:native_compiler/back_end/arm64/ffi_calling_convention.dart';
import 'package:native_compiler/back_end/arm64/stack_frame.dart';
import 'package:native_compiler/back_end/arm64/stub_code_generator.dart';
import 'package:native_compiler/back_end/assembler.dart';
import 'package:native_compiler/back_end/code_generator.dart';
import 'package:native_compiler/back_end/locations.dart';
import 'package:native_compiler/back_end/object_pool.dart';
import 'package:native_compiler/front_end/ffi_utils.dart';
import 'package:native_compiler/runtime/names.dart';
import 'package:native_compiler/runtime/object_layout.dart';
import 'package:native_compiler/runtime/type_utils.dart';
import 'package:native_compiler/runtime/vm_defs.dart';
import 'package:vm/modular/transformations/pragma.dart';

final class Arm64CodeGenerator extends CodeGenerator {
  final FunctionRegistry functionRegistry;
  final FfiUtils ffiUtils;
  late final Arm64Assembler _asm;

  late final CFunction _asyncStarStreamControllerAdd = functionRegistry
      .getFunction(
        GlobalContext.instance.coreLibraries.getProcedure(
          'dart:async',
          '_AsyncStarStreamController',
          'add',
        ),
      );
  late final CFunction _asyncStarStreamControllerAddStream = functionRegistry
      .getFunction(
        GlobalContext.instance.coreLibraries.getProcedure(
          'dart:async',
          '_AsyncStarStreamController',
          'addStream',
        ),
      );

  late final CField _syncStarIteratorCurrent = CField(
    GlobalContext.instance.coreLibraries.getField(
      'dart:async',
      '_SyncStarIterator',
      '_current',
    ),
  );

  late final CField _syncStarIteratorYieldStarIterable = CField(
    GlobalContext.instance.coreLibraries.getField(
      'dart:async',
      '_SyncStarIterator',
      '_yieldStarIterable',
    ),
  );

  late final CFunction _nativeFfiResolverFunction = functionRegistry
      .getFunction(
        GlobalContext.instance.coreLibraries.getProcedure(
          'dart:ffi',
          'Native',
          '_ffi_resolver_function',
        ),
      );

  Arm64CodeGenerator(
    super.backEndState,
    super.asmIntrinsics,
    this.functionRegistry,
    this.ffiUtils,
  );

  @override
  Assembler createAssembler() => _asm = Arm64Assembler(
    backEndState.vmOffsets,
    addCallSiteMetadata,
    backEndState.objectLayout,
  );

  @override
  void enterFrame() {
    _asm.enterDartFrame();
    _asm.subImmediate(
      stackPointerReg,
      stackPointerReg,
      stackFrame.frameSizeInSlots * wordSize,
    );
    final function = graph.function;
    if (function.hasOptionalPositionalParameters) {
      _prepareOptionalPositionalParameters(function);
    } else if (function.hasNamedParameters) {
      _prepareNamedParameters(function);
    } else if (function.hasOptionalFunctionTypeParameters) {
      // All parameters are passed on the stack, so the offset of
      // the type arguments slot (if passed) is known statically.
      _loadOptionalFunctionTypeArguments(
        FP,
        Arm64StackFrame.lastParameterOffsetFromFP +
            (function.numberOfParameters - 1) * wordSize,
      );
    }
    if (function.isSuspendable) {
      _asm.str(
        nullReg,
        _asm.address(FP, Arm64StackFrame.suspendStateOffsetFromFP),
      );
    }
    // Catch slots are always included into stack maps,
    // so they should be initialized.
    for (final slot in stackFrame.catchSlots) {
      // TODO: unboxed catch slots
      _asm.str(nullReg, _asm.address(FP, stackFrame.offsetFromFP(slot)));
    }
  }

  /// Load optional function type arguments into the first argument register.
  ///
  /// If function type arguments are passed (according to the arguments
  /// descriptor), they are loaded from [base] + [offset]. Otherwise,
  /// UnsetTypeArgumentsConstant is loaded.
  ///
  /// Should be called before [argumentsDescriptorReg] is clobbered.
  void _loadOptionalFunctionTypeArguments(Register base, int offset) {
    assert(graph.function.hasOptionalFunctionTypeParameters);
    final typeArgsReg = argumentRegisters[0];
    final notPassed = Label();
    final done = Label();

    // TODO: compressed pointers
    // Load [ArgumentsDescriptor.typeArgsLen] as a Smi.
    _asm.ldr(
      tempReg,
      _asm.fieldAddress(
        argumentsDescriptorReg,
        vmOffsets.ArgumentsDescriptor_type_args_len_offset,
      ),
    );
    _asm.cbz(tempReg, notPassed);
    _asm.ldr(typeArgsReg, _asm.address(base, offset));
    _asm.b(done);
    _asm.bind(notPassed);
    _asm.loadConstant(typeArgsReg, ConstantValue(UnsetTypeArgumentsConstant()));
    _asm.bind(done);
  }

  /// Load positional required and optional arguments into argument registers,
  /// filling in the default values if optional arguments are not passed.
  /// Extra arguments are copied to the shadow parameters area on the stack.
  void _prepareOptionalPositionalParameters(CFunction function) {
    final argCountReg = prologueScratchRegisters[0];
    final argPtrReg = prologueScratchRegisters[1];

    final numRequired = function.numberOfRequiredPositionalParameters;
    final total = function.numberOfParameters;
    assert(numRequired < total);

    // TODO: compressed pointers
    // Load number of arguments (without type arguments) as a Smi.
    _asm.ldr(
      argCountReg,
      _asm.fieldAddress(
        argumentsDescriptorReg,
        vmOffsets.ArgumentsDescriptor_count_offset,
      ),
    );
    // Type arguments are passed as the first required positional parameter,
    // but it is not counted in [ArgumentsDescriptor.count].
    final typeArg = function.hasFunctionTypeParameters ? 1 : 0;
    // Arguments pointer points to FP + [ArgumentsDescriptor.count]*wordSize.
    _asm.add(
      argPtrReg,
      FP,
      ShiftedRegOperand(argCountReg, .LSL, log2wordSize - smiShift),
    );
    // Offset of the first argument, relative to argPtrReg.
    final int baseOffset =
        Arm64StackFrame.lastParameterOffsetFromFP + (typeArg - 1) * wordSize;
    // Label for each number of optional arguments passed.
    final labels = List.generate(total - numRequired, (_) => Label());

    var i = 0;
    if (function.hasOptionalFunctionTypeParameters) {
      // Type arguments are the first parameter.
      assert(numRequired > 0);
      _loadOptionalFunctionTypeArguments(argPtrReg, baseOffset);
      i = 1;
    }
    final int numArgsToLoadInPairs = math.min(total, argumentRegisters.length);
    for (; i + 1 < numArgsToLoadInPairs; i += 2) {
      if (i >= numRequired) {
        _asm.cmp(argCountReg, Immediate((i + 1 - typeArg) << smiShift));
        _asm.b(labels[i - numRequired], .less);
      }
      // TODO: pass arguments on registers and avoid these loads
      _asm.ldp(
        argumentRegisters[i + 1],
        argumentRegisters[i],
        _asm.pairAddress(argPtrReg, baseOffset - (i + 1) * wordSize),
      );
      if (i >= numRequired) {
        _asm.b(labels[i + 1 - numRequired], .equal);
      } else if (i + 1 >= numRequired) {
        _asm.cmp(argCountReg, Immediate((i + 1 - typeArg) << smiShift));
        _asm.b(labels[i + 1 - numRequired], .equal);
      }
    }
    for (; i < total; ++i) {
      if (i >= numRequired) {
        _asm.cmp(argCountReg, Immediate((i - typeArg) << smiShift));
        _asm.b(labels[i - numRequired], .equal);
      }
      final reg = (i < argumentRegisters.length)
          ? argumentRegisters[i]
          : tempReg;
      _asm.ldr(reg, _asm.address(argPtrReg, baseOffset - i * wordSize));
      if (i >= argumentRegisters.length) {
        _asm.str(
          reg,
          _asm.address(FP, stackFrame.shadowParameterOffsetFromFP(i)),
        );
      }
    }
    final done = Label();
    _asm.b(done);
    for (var i = numRequired; i < total; ++i) {
      _asm.bind(labels[i - numRequired]);
      final reg = (i < argumentRegisters.length)
          ? argumentRegisters[i]
          : tempReg;
      _asm.loadConstant(reg, function.getParameterDefaultValue(i));
      if (i >= argumentRegisters.length) {
        _asm.str(
          reg,
          _asm.address(FP, stackFrame.shadowParameterOffsetFromFP(i)),
        );
      }
    }
    _asm.bind(done);
  }

  /// Load required positional and named arguments into argument registers,
  /// filling in the default values if optional arguments are not passed.
  /// Extra arguments are copied to the shadow parameters area on the stack.
  void _prepareNamedParameters(CFunction function) {
    final argPtrReg = prologueScratchRegisters[0];
    final argNameReg = prologueScratchRegisters[1];

    final numRequired = function.numberOfRequiredPositionalParameters;
    final total = function.numberOfParameters;
    assert(numRequired < total);

    // TODO: compressed pointers
    // Load number of arguments (without type arguments) as a Smi.
    _asm.ldr(
      tempReg,
      _asm.fieldAddress(
        argumentsDescriptorReg,
        vmOffsets.ArgumentsDescriptor_count_offset,
      ),
    );
    // Type arguments are passed as the first required positional parameter,
    // but it is not counted in [ArgumentsDescriptor.count].
    final typeArg = function.hasFunctionTypeParameters ? 1 : 0;
    // Arguments pointer points to FP + [ArgumentsDescriptor.count]*wordSize.
    _asm.add(
      argPtrReg,
      FP,
      ShiftedRegOperand(tempReg, .LSL, log2wordSize - smiShift),
    );
    // Offset of the first argument (without type args), relative to argPtrReg.
    // Used when accessing named arguments as their positions do not count type args.
    final int baseOffsetWithoutTypeArgs =
        Arm64StackFrame.lastParameterOffsetFromFP - wordSize;
    // Offset of the first argument (with type args), relative to argPtrReg.
    // Used when accessing positional arguments.
    final int baseOffset = baseOffsetWithoutTypeArgs + typeArg * wordSize;

    var i = 0;
    if (function.hasOptionalFunctionTypeParameters) {
      // Type arguments are the first parameter.
      assert(numRequired > 0);
      _loadOptionalFunctionTypeArguments(argPtrReg, baseOffset);
      i = 1;
    }
    final int numArgsToLoadInPairs = math.min(
      numRequired,
      argumentRegisters.length,
    );
    for (; i + 1 < numArgsToLoadInPairs; i += 2) {
      // TODO: pass arguments on registers and avoid these loads
      _asm.ldp(
        argumentRegisters[i + 1],
        argumentRegisters[i],
        _asm.pairAddress(argPtrReg, baseOffset - (i + 1) * wordSize),
      );
    }
    for (; i < numRequired; ++i) {
      final reg = (i < argumentRegisters.length)
          ? argumentRegisters[i]
          : tempReg;
      _asm.ldr(reg, _asm.address(argPtrReg, baseOffset - i * wordSize));
      if (i >= argumentRegisters.length) {
        _asm.str(
          reg,
          _asm.address(FP, stackFrame.shadowParameterOffsetFromFP(i)),
        );
      }
    }

    // Each argument entry has 2 words: name and position.
    assert(vmOffsets.ArgumentsDescriptor_name_offset == 0);
    assert(vmOffsets.ArgumentsDescriptor_position_offset == wordSize);
    assert(vmOffsets.ArgumentsDescriptor_named_entry_size == 2 * wordSize);

    // argumentsDescriptorReg points to the position field of the current argument.
    _asm.add(
      argumentsDescriptorReg,
      argumentsDescriptorReg,
      Immediate(
        vmOffsets.ArgumentsDescriptor_first_named_entry_offset -
            heapObjectTag +
            vmOffsets.ArgumentsDescriptor_position_offset,
      ),
    );

    final namedParams = [
      for (var i = numRequired; i < total; ++i)
        (
          name: function.getParameterName(i),
          index: i,
          isRequired: function.isRequiredParameter(i),
        ),
    ];
    namedParams.sort((a, b) => a.name.compareTo(b.name));

    if (!namedParams.first.isRequired) {
      // Load name of the first optional named parameter.
      _asm.ldr(
        argNameReg,
        RegOffsetAddress(
          argumentsDescriptorReg,
          -vmOffsets.ArgumentsDescriptor_position_offset +
              vmOffsets.ArgumentsDescriptor_name_offset,
        ),
      );
    }

    for (i = 0; i < namedParams.length; ++i) {
      Label? proceed;
      final param = namedParams[i];
      final destReg = (param.index < argumentRegisters.length)
          ? argumentRegisters[param.index]
          : tempReg;
      if (!param.isRequired) {
        _asm.loadFromPool(tempReg, param.name);
        _asm.cmp(argNameReg, tempReg);
        final passed = Label();
        _asm.b(passed, .equal);

        _asm.loadConstant(
          destReg,
          function.getParameterDefaultValue(param.index),
        );
        proceed = Label();
        _asm.b(proceed);

        _asm.bind(passed);
      }
      if (i + 1 < namedParams.length && !namedParams[i + 1].isRequired) {
        // Load both position of this argument and the name of the next argument.
        _asm.ldp(
          tempReg,
          argNameReg,
          WritebackRegOffsetAddress(
            argumentsDescriptorReg,
            vmOffsets.ArgumentsDescriptor_named_entry_size,
            isPostIndexed: true,
          ),
        );
      } else {
        // Only load the position of this argument.
        _asm.ldr(
          tempReg,
          WritebackRegOffsetAddress(
            argumentsDescriptorReg,
            vmOffsets.ArgumentsDescriptor_named_entry_size,
            isPostIndexed: true,
          ),
        );
      }
      _asm.sub(
        tempReg,
        argPtrReg,
        ShiftedRegOperand(tempReg, .LSL, log2wordSize - smiShift),
      );
      _asm.ldr(destReg, _asm.address(tempReg, baseOffsetWithoutTypeArgs));
      if (proceed != null) {
        _asm.bind(proceed);
      }
      if (param.index >= argumentRegisters.length) {
        _asm.str(
          destReg,
          _asm.address(FP, stackFrame.shadowParameterOffsetFromFP(param.index)),
        );
      }
    }
  }

  void _generateBranch(
    Block trueSuccessor,
    Block falseSuccessor,
    void Function(bool, Label) branch,
  ) {
    if (canFallThroughTo(trueSuccessor)) {
      branch(false, blockLabel(falseSuccessor));
    } else {
      branch(true, blockLabel(trueSuccessor));
      if (!canFallThroughTo(falseSuccessor)) {
        _asm.b(blockLabel(falseSuccessor));
      }
    }
  }

  @override
  void visitBranch(Branch instr) {
    final cond = inputReg(instr, 0);
    _generateBranch(instr.trueSuccessor, instr.falseSuccessor, (
      bool value,
      Label label,
    ) {
      _asm.branchIfBoolIs(cond, value, label);
    });
  }

  @override
  void visitCompareAndBranch(CompareAndBranch instr) {
    final trueSuccessor = instr.trueSuccessor;
    final falseSuccessor = instr.falseSuccessor;
    final left = inputReg(instr, 0);
    final right = instr.right;
    switch (instr.op) {
      case ComparisonOpcode.equal:
      case ComparisonOpcode.intEqual:
      case ComparisonOpcode.notEqual:
      case ComparisonOpcode.intNotEqual:
        if (right is Constant && right.value.isZero) {
          _generateBranch(trueSuccessor, falseSuccessor, (
            bool value,
            Label label,
          ) {
            if (value ==
                (instr.op == ComparisonOpcode.equal ||
                    instr.op == ComparisonOpcode.intEqual)) {
              _asm.cbz(left, label);
            } else {
              _asm.cbnz(left, label);
            }
          });
          return;
        }
      case ComparisonOpcode.intTestIsZero:
      case ComparisonOpcode.intTestIsNotZero:
        if (right is Constant &&
            right.value.isInt &&
            isPowerOf2(right.value.intValue)) {
          final bitNumber = log2OfPowerOf2(right.value.intValue);
          _generateBranch(trueSuccessor, falseSuccessor, (
            bool value,
            Label label,
          ) {
            if (value == (instr.op == ComparisonOpcode.intTestIsZero)) {
              _asm.tbz(left, bitNumber, label);
            } else {
              _asm.tbnz(left, bitNumber, label);
            }
          });
        }
      default:
        break;
    }
    switch (instr.op) {
      case ComparisonOpcode.equal:
      case ComparisonOpcode.notEqual:
      case ComparisonOpcode.intEqual:
      case ComparisonOpcode.intNotEqual:
      case ComparisonOpcode.intLess:
      case ComparisonOpcode.intLessOrEqual:
      case ComparisonOpcode.intGreater:
      case ComparisonOpcode.intGreaterOrEqual:
        final (operand, negated) = _generateAddSubRightOperand(
          instr,
          right,
          isUnboxed: instr.op.isIntComparison,
        );
        if (negated) {
          _asm.cmn(left, operand);
        } else {
          _asm.cmp(left, operand);
        }
        break;
      case ComparisonOpcode.intTestIsZero:
      case ComparisonOpcode.intTestIsNotZero:
        final operand = _generateLogicalRightOperand(instr, right);
        _asm.tst(left, operand);
        break;
      default:
        throw 'Unexpected ${instr.op}';
    }
    _generateBranch(trueSuccessor, falseSuccessor, (bool value, Label label) {
      final op = value ? instr.op : instr.op.negate();
      _asm.b(label, op.conditionCode);
    });
  }

  (Operand, bool negated) _generateAddSubRightOperand(
    Instruction instr,
    Definition right, {
    required bool isUnboxed,
  }) {
    if (right is Constant) {
      if (right.value.isInt) {
        int value = right.value.intValue;
        if (!isUnboxed) {
          value = value << smiShift;
        }
        if (value == 0) {
          return (ZR, false);
        } else if (_asm.canEncodeImm12(value)) {
          return (Immediate(value), false);
        } else if (_asm.canEncodeImm12(-value)) {
          return (Immediate(-value), true);
        }
      }
      _asm.loadConstant(tempReg, right.value);
      return (tempReg, false);
    }
    return (inputReg(instr, 1), false);
  }

  Operand _generateLogicalRightOperand(Instruction instr, Definition right) {
    if (right is Constant) {
      if (right.value.isInt) {
        final value = right.value.intValue;
        if (_asm.canEncodeBitMasks(value)) {
          return Immediate(value);
        }
      }
      _asm.loadConstant(tempReg, right.value);
      return tempReg;
    }
    return inputReg(instr, 1);
  }

  @override
  void visitReturn(Return instr) {
    assert(inputReg(instr, 0) == returnReg);
    switch (graph.function.asyncMarker) {
      case .Async:
        _asm.jumpPlatformStub(
          stubFactory.getPlatformStub(
            instr.value.type.canBeFuture
                ? StubCode.ReturnAsync
                : StubCode.ReturnAsyncNotFuture,
          ),
        );
        return;
      case .AsyncStar:
        _asm.jumpPlatformStub(stubFactory.getPlatformStub(.ReturnAsyncStar));
        return;
      case .SyncStar:
        // Overwrite the return value to indicate the end of iteration.
        _asm.loadConstant(returnReg, ConstantValue.fromBool(false));
        break;
      case .Sync:
        break;
    }
    _asm.leaveDartFrame();
    _asm.ret();
  }

  @override
  void visitUnreachable(Unreachable instr) {
    _asm.unimplemented('Unreachable: ${instr.message}');
  }

  @override
  void visitComparison(Comparison instr) {
    final right = instr.right;
    final result = outputReg(instr);
    switch (instr.op) {
      case .equal:
      case .notEqual:
      case .intEqual:
      case .intNotEqual:
      case .intLess:
      case .intLessOrEqual:
      case .intGreater:
      case .intGreaterOrEqual:
        final left = inputReg(instr, 0);
        final (operand, negated) = _generateAddSubRightOperand(
          instr,
          right,
          isUnboxed: instr.op.isIntComparison,
        );
        if (negated) {
          _asm.cmn(left, operand);
        } else {
          _asm.cmp(left, operand);
        }
        break;
      case .intTestIsZero:
      case .intTestIsNotZero:
        final left = inputReg(instr, 0);
        final operand = _generateLogicalRightOperand(instr, right);
        _asm.tst(left, operand);
        break;
      case .doubleEqual:
      case .doubleNotEqual:
      case .doubleLess:
      case .doubleLessOrEqual:
      case .doubleGreater:
      case .doubleGreaterOrEqual:
        final left = inputFPReg(instr, 0);
        if (right is Constant && right.value.isZero) {
          _asm.fcmp(left, Immediate(0));
        } else {
          _asm.fcmp(left, inputFPReg(instr, 1));
        }
        break;
      case .identical:
      case .notIdentical:
        _generateIdentical(instr);
        break;
    }
    _asm.loadConstant(result, ConstantValue.fromBool(true));
    _asm.loadConstant(tempReg, ConstantValue.fromBool(false));
    _asm.csel(result, result, tempReg, instr.op.conditionCode);
  }

  void _generateIdentical(Comparison instr) {
    assert((instr.op == .identical) || (instr.op == .notIdentical));
    final leftReg = inputReg(instr, 0);
    final rightReg = inputReg(instr, 1);
    final scratch1Reg = temporaryReg(instr, 0);
    final scratch2Reg = temporaryReg(instr, 1);
    final done = Label();
    final notDouble = Label();
    final compareValues = Label();

    // Same value => identical.
    _asm.cmp(leftReg, rightReg);
    _asm.b(done, .equal); // Z is set.

    // Any Smi => not identical.
    _asm.and(tempReg, leftReg, rightReg);
    _asm.tbz(tempReg, smiBit, done); // Z is not set (from previous cmp).

    _asm.loadClassId(scratch1Reg, leftReg, canBeSmi: false);
    _asm.loadClassId(scratch2Reg, rightReg, canBeSmi: false);

    // Different class ids => not identical.
    _asm.cmp(scratch1Reg, scratch2Reg);
    _asm.b(done, .notEqual); // Z is not set.

    _asm.cmpImmediate(scratch1Reg, ClassId.DoubleCid.index);
    _asm.b(notDouble, .notEqual);

    _asm.ldr(
      scratch1Reg,
      _asm.fieldAddress(leftReg, vmOffsets.Double_value_offset),
    );
    _asm.ldr(
      scratch2Reg,
      _asm.fieldAddress(rightReg, vmOffsets.Double_value_offset),
    );
    _asm.b(compareValues);

    _asm.bind(notDouble);
    _asm.cmpImmediate(scratch1Reg, ClassId.MintCid.index);
    _asm.b(done, .notEqual); // Z is not set.

    _asm.ldr(
      scratch1Reg,
      _asm.fieldAddress(leftReg, vmOffsets.Mint_value_offset),
    );
    _asm.ldr(
      scratch2Reg,
      _asm.fieldAddress(rightReg, vmOffsets.Mint_value_offset),
    );

    _asm.bind(compareValues);
    _asm.cmp(scratch1Reg, scratch2Reg);

    _asm.bind(done);
  }

  @override
  void visitConstant(Constant instr) {
    // No-op.
  }

  void _passArguments(CallInstruction instr) {
    Register pendingReg = invalidReg;
    var offset = 0;

    Register getTempReg() => (pendingReg == tempReg) ? LR : tempReg;

    for (var i = instr.inputCount - 1; i >= 0; --i) {
      final arg = instr.inputDefAt(i);
      Register reg;
      if (arg is Constant) {
        final value = arg.value;
        if (value.isZero && (value.isInt || value.isUnboxed)) {
          reg = ZR;
        } else if (value.isNull) {
          reg = nullReg;
        } else {
          reg = getTempReg();
          _asm.loadConstant(reg, value);
        }
      } else {
        final loc = inputLoc(instr, i);
        if (loc is Register) {
          reg = loc;
        } else {
          reg = getTempReg();
          generateMove(loc, reg);
        }
      }
      if (pendingReg == invalidReg) {
        pendingReg = reg;
      } else {
        _asm.stp(pendingReg, reg, _asm.pairAddress(stackPointerReg, offset));
        pendingReg = invalidReg;
        offset += 2 * wordSize;
      }
    }
    if (pendingReg != invalidReg) {
      _asm.str(pendingReg, _asm.address(stackPointerReg, offset));
      offset += wordSize;
    }
    int numArgs = instr.inputCount;
    if (instr is DynamicCall && !instr.hasTypeArguments) {
      // Reserve extra slot to pass default type arguments (in case target method is generic).
      // TODO: pass type arguments on register.
      _asm.str(nullReg, _asm.address(stackPointerReg, offset));
      offset += wordSize;
      ++numArgs;
    }
    assert(offset <= stackFrame.maxArgumentsStackSlots * wordSize);
    recordOutgoingArgumentsAtSafepoint(.dartCall, numArgs);
  }

  void _callFunction(CFunction function) {
    // TODO: call directly through Code.
    _asm.loadFromPool(functionReg, function);
    _asm.ldr(
      codeReg,
      _asm.fieldAddress(functionReg, vmOffsets.Function_code_offset),
    );
    _asm.ldr(
      tempReg,
      _asm.fieldAddress(
        functionReg,
        vmOffsets.Function_entry_point_offset.first,
      ),
    );
    _asm.blr(tempReg);
    addCallSiteMetadata(.dartCall);
  }

  void _callRuntime(RuntimeEntry entry, int argumentCount) {
    recordOutgoingArgumentsAtSafepoint(.runtimeCall, argumentCount + 1);
    _asm.callRuntime(entry, argumentCount);
  }

  @override
  void visitDirectCall(DirectCall instr) {
    _passArguments(instr);
    _asm.loadFromPool(argumentsDescriptorReg, instr.argumentsShape);
    _callFunction(instr.target);
  }

  @override
  void visitInterfaceCall(InterfaceCall instr) {
    _passArguments(instr);
    _asm.loadFromPool(argumentsDescriptorReg, instr.argumentsShape);
    // TODO: call through monomorphic/table dispatcher.
    _asm.loadFromPool(R6, graph.function);
    _asm.ldr(
      R0,
      _asm.address(
        stackPointerReg,
        (instr.inputCount - 1 - (instr.hasTypeArguments ? 1 : 0)) * wordSize,
      ),
    );
    _asm.loadPairFromPool(
      inlineCacheDataReg,
      codeReg,
      InterfaceCallEntry(
        graph.function,
        instr.argumentsShape,
        // TODO: monomorphic/table dispatcher
        stubFactory.dynamicCallStub,
        instr.interfaceTarget,
      ),
    );
    _asm.ldr(
      tempReg,
      _asm.fieldAddress(codeReg, vmOffsets.Code_entry_point_offset.first),
    );
    _asm.blr(tempReg);
    addCallSiteMetadata(.dartCall);
  }

  @override
  void visitDynamicCall(DynamicCall instr) {
    _passArguments(instr);
    _asm.loadFromPool(argumentsDescriptorReg, instr.argumentsShape);
    _asm.loadFromPool(R6, graph.function);
    _asm.ldr(
      R0,
      _asm.address(
        stackPointerReg,
        (instr.inputCount - 1 - (instr.hasTypeArguments ? 1 : 0)) * wordSize,
      ),
    );
    _asm.loadPairFromPool(
      inlineCacheDataReg,
      codeReg,
      DynamicCallEntry(
        graph.function,
        instr.argumentsShape,
        stubFactory.dynamicCallStub,
        instr.kind,
        instr.selector,
      ),
    );
    _asm.ldr(
      tempReg,
      _asm.fieldAddress(codeReg, vmOffsets.Code_entry_point_offset.first),
    );
    _asm.blr(tempReg);
    addCallSiteMetadata(.dartCall);
  }

  @override
  void visitExternalCall(ExternalCall instr) {
    _passArguments(instr);
    // ExternalCall instruction takes an extra `null` input to reserve
    // slot for the return value in the stack frame.
    final numArgs = instr.inputCount - 1;
    assert(numArgs < (1 << vmOffsets.NativeArguments_kArgcBitsSize));
    final argcTag =
        (numArgs << vmOffsets.NativeArguments_kArgcBitsPos) |
        (instr.target.hasFunctionTypeParameters
            ? (1 << vmOffsets.NativeArguments_kGenericFunctionBitPos)
            : 0);
    _asm.addImmediate(
      CallBootstrapNativeStub.firstArgPointerReg,
      stackPointerReg,
      (1 /* slot for result */ + numArgs - 1) * wordSize,
    );
    _asm.loadImmediate(CallBootstrapNativeStub.argcTagReg, argcTag);
    _asm.loadFromPool(
      CallBootstrapNativeStub.nativeFunctionReg,
      NativeFunction(instr.target),
    );
    _asm.callPlatformStub(stubFactory.getPlatformStub(.CallBootstrapNative));
    _asm.ldr(returnReg, _asm.address(stackPointerReg, 0));
  }

  @override
  void visitFfiNativeAddress(FfiNativeAddress instr) {
    final resultReg = outputReg(instr);
    assert(resultReg == returnReg);
    final scratch1Reg = temporaryReg(instr, 0);
    final scratch2Reg = temporaryReg(instr, 1);

    final resolverArgs = ffiUtils.getFfiNativeResolverArgs(
      instr.nativeAnnotation,
    );
    final entryOffset = vmOffsets.ObjectPool_elementOffset(
      _asm.objectPool.getObject(FfiNativeFunction()),
    );

    final done = Label();
    final slowPath = addSlowPath(() {
      // Call _ffi_resolver_function(assetId, symbol, numArguments).
      assert(stackFrame.maxArgumentsStackSlots >= 3);
      _asm.loadConstant(
        scratch1Reg,
        ConstantValue.fromString(resolverArgs.assetId),
      );
      _asm.str(scratch1Reg, _asm.address(stackPointerReg, 2 * wordSize));
      _asm.loadConstant(
        scratch1Reg,
        ConstantValue.fromString(resolverArgs.symbol),
      );
      _asm.loadConstant(
        scratch2Reg,
        ConstantValue.fromInt(resolverArgs.numArguments),
      );
      _asm.stp(scratch2Reg, scratch1Reg, _asm.pairAddress(stackPointerReg, 0));
      recordOutgoingArgumentsAtSafepoint(.dartCall, 3);
      _asm.loadFromPool(
        argumentsDescriptorReg,
        functionRegistry.getArgumentsShape(3),
      );
      _callFunction(_nativeFfiResolverFunction);

      // Unbox resolved address.
      final store = Label();
      _asm.asr(tempReg, returnReg, smiShift);
      _asm.branchIfSmi(returnReg, store);
      _asm.ldr(
        tempReg,
        _asm.fieldAddress(returnReg, vmOffsets.Mint_value_offset),
      );
      _asm.bind(store);

      // Cache resolved address in the object pool.
      // Resolution is idempotent, so concurrent updates are benign.
      _asm.str(tempReg, _asm.address(poolPointerReg, entryOffset));
      _asm.mov(resultReg, tempReg);
      _asm.b(done);
    });

    _asm.ldr(resultReg, _asm.address(poolPointerReg, entryOffset));
    _asm.cbz(resultReg, slowPath);
    _asm.bind(done);
  }

  /// Convert FFI call argument in [src] from its Dart representation
  /// to the native representation and place it to [reg] or stack location at [stackOffset].
  void _passFfiArgument(
    FfiType type,
    Location src,
    PhysicalRegister? reg,
    int? stackOffset, {
    required bool insideDummyExitFrame,
    required bool isVarArg,
  }) {
    assert(!isVarArg || (reg == null && stackOffset != null));
    assert(reg != null || stackOffset != null);
    if (reg != null) {
      assert(reg == src);
      _convertFfiArgument(type, reg, reg);
    } else {
      final scratchReg = type.isFloatingPoint ? fpTempReg : tempReg;
      if (src is! PhysicalRegister) {
        assert(src is! SimdSpillSlot);
        Register frameReg = FP;
        if (insideDummyExitFrame) {
          // Load FP of the current function saved in the dummy exit frame.
          _asm.ldr(tempReg, RegOffsetAddress(FP, 0));
          frameReg = tempReg;
        }
        final address = _asm.address(
          frameReg,
          stackFrame.offsetFromFP(src as StackLocation),
        );
        if (type.isFloatingPoint) {
          _asm.fldr(scratchReg as FPRegister, address);
        } else {
          _asm.ldr(scratchReg as Register, address);
        }
        src = scratchReg;
      }
      switch (type) {
        case .float32 || .boolean:
        case .int8 || .int16 || .int32 || .uint8 || .uint16 || .uint32
            when isVarArg:
          _convertFfiArgument(type, src, scratchReg);
          src = scratchReg;
        case .compound:
          _asm.unimplemented('Unimplemented: FFI compound argument');
          return;
        case .handle:
          throw 'Handle arguments should be passed separately';
        default:
      }
      final operandSize = (isVarArg && !type.isFloatingPoint)
          ? OperandSize.s64
          : type.operandSize;
      if (type.isFloatingPoint) {
        _asm.fstr(
          src as FPRegister,
          _asm.address(stackPointerReg, stackOffset!, operandSize),
          operandSize,
        );
      } else {
        _asm.str(
          src as Register,
          _asm.address(stackPointerReg, stackOffset!, operandSize),
          operandSize,
        );
      }
    }
  }

  /// Convert FFI call argument from Dart representation in [src] to its
  /// native representation in [dst] register.
  void _convertFfiArgument(
    FfiType type,
    PhysicalRegister src,
    PhysicalRegister dst,
  ) {
    switch (type) {
      case .int8:
        _asm.sxtb(dst as Register, src as Register);
      case .int16:
        _asm.sxth(dst as Register, src as Register);
      case .int32:
        _asm.sxtw(dst as Register, src as Register);
      case .uint8:
        _asm.uxtb(dst as Register, src as Register);
      case .uint16:
        _asm.uxth(dst as Register, src as Register);
      case .uint32:
        // 32-bit move zero-extends the value.
        _asm.movw(dst as Register, src as Register);
      case .int64 || .uint64 || .pointer:
        if (dst != src) {
          _asm.mov(dst as Register, src as Register);
        }
      case .float32:
        _asm.fcvt(dst as FPRegister, src as FPRegister, .s64, .s32);
      case .float64:
        if (dst != src) {
          _asm.fmov(dst as FPRegister, src as FPRegister);
        }
      case .boolean:
        // Convert Dart bool to 0 or 1.
        // Bool value bit is 0 for true and 1 for false.
        _asm.tst(
          src as Register,
          Immediate(1 << boolValueBitPosition(log2wordSize)),
        );
        _asm.cset(dst as Register, .equal);
      case .compound:
        _asm.unimplemented('Unimplemented: FFI compound argument');
      case .handle:
        throw 'Handle arguments should be passed separately';
      case .voidType:
        throw 'Unexpected void argument';
    }
  }

  /// Convert FFI call result in [reg] from its native representation
  /// to the Dart representation (in place).
  void _convertFfiResult(FfiType type, PhysicalRegister reg) {
    // Apple arm64 ABI extends 1 and 2-byte results to 4 bytes, but
    // the upper bits are not specified, so always extend result to 8 bytes.
    switch (type) {
      case .int8:
        _asm.sxtb(reg as Register, reg);
      case .int16:
        _asm.sxth(reg as Register, reg);
      case .int32:
        _asm.sxtw(reg as Register, reg);
      case .uint8:
        _asm.uxtb(reg as Register, reg);
      case .uint16:
        _asm.uxth(reg as Register, reg);
      case .uint32:
        // 32-bit move zero-extends the value.
        _asm.movw(reg as Register, reg);
      case .int64 || .uint64 || .pointer:
        break;
      case .float32:
        _asm.fcvt(reg as FPRegister, reg, .s32, .s64);
      case .float64:
        break;
      case .boolean:
        // C bool is 1 byte, upper bits are not specified.
        _asm.tst(reg as Register, Immediate(0xff));
        _asm.loadConstant(reg, ConstantValue.fromBool(true));
        _asm.loadConstant(tempReg, ConstantValue.fromBool(false));
        _asm.csel(reg, reg, tempReg, .notEqual);
      case .handle:
        // Unwrap Dart_Handle (LocalHandle*) and propagate error if needed.
        // Dummy exit frame is still active so PropagateError can unwind.
        final handleReg = reg as Register;
        final notError = Label();
        final propagateError = addSlowPath(() {
          assert(handleReg == abiArgumentRegisters[0]);
          const targetReg = Arm64FfiCallingConvention.targetReg;
          _asm.ldr(
            targetReg,
            _asm.address(
              threadReg,
              vmOffsets.Thread_leaf_runtime_entry_offset(
                LeafRuntimeEntry.PropagateError,
                wordSize,
              ),
            ),
          );
          _asm.ldr(
            tempReg,
            _asm.address(
              threadReg,
              vmOffsets.Thread_call_native_through_safepoint_entry_point_offset,
            ),
          );
          _asm.blr(tempReg);
          _asm.breakpoint();
        });
        const objectReg = R1;
        const cidReg = R2;
        assert(objectReg != handleReg);
        assert(cidReg != handleReg);
        _asm.ldr(
          objectReg,
          _asm.address(handleReg, vmOffsets.LocalHandle_ptr_offset),
        );
        _asm.branchIfSmi(objectReg, notError);
        _asm.loadClassId(cidReg, objectReg, canBeSmi: false);
        assert(ClassId.ErrorCid.index + 1 == ClassId.ApiErrorCid.index);
        assert(ClassId.ErrorCid.index + 2 == ClassId.LanguageErrorCid.index);
        assert(
          ClassId.ErrorCid.index + 3 == ClassId.UnhandledExceptionCid.index,
        );
        assert(ClassId.ErrorCid.index + 4 == ClassId.UnwindErrorCid.index);
        _asm.subImmediate(cidReg, cidReg, ClassId.ErrorCid.index);
        _asm.cmpImmediate(
          cidReg,
          ClassId.UnwindErrorCid.index - ClassId.ErrorCid.index,
        );
        _asm.b(propagateError, .unsignedLessOrEqual);
        _asm.bind(notError);
        _asm.mov(handleReg, objectReg);
      case .compound:
        _asm.unimplemented('Unimplemented: FFI compound result');
      case .voidType:
        _asm.mov(reg as Register, nullReg);
    }
  }

  @override
  void visitFfiCall(FfiCall instr) {
    const targetReg = Arm64FfiCallingConvention.targetReg;
    final callingConvention = Arm64FfiCallingConvention(instr);
    final argumentTypes = instr.argumentTypes;
    assert(inputReg(instr, 0) == targetReg);

    // Handle arguments are passed as pointers to the stack slots
    // containing object pointers (Dart_Handle is a pointer to LocalHandle,
    // which only contains an object pointer).
    //
    // Objects are stored into the outgoing arguments area of the
    // current Dart frame. These slots are recorded in the stack map at the
    // safepoint of this call, so GC keeps objects alive and updates
    // slots if objects are moved while native code is running.
    //
    // This should be done before entering the dummy exit frame, as
    // stack locations of the inputs are addressed relative to FP.
    final handleSlotOffsets = List<int?>.filled(argumentTypes.length, null);
    final numberOfHandleArguments = instr.numberOfHandleArguments;
    assert(numberOfHandleArguments <= stackFrame.maxArgumentsStackSlots);
    if (numberOfHandleArguments > 0) {
      assert(!instr.isLeaf);
      assert(vmOffsets.LocalHandle_ptr_offset == 0);
      var handleSlotOffset = 0;
      for (var i = 0, n = argumentTypes.length; i < n; ++i) {
        if (argumentTypes[i] != .handle) {
          continue;
        }
        final src = inputLoc(instr, i + 1);
        final Register objectReg;
        if (src is Register) {
          objectReg = src;
        } else {
          generateMove(src, tempReg);
          objectReg = tempReg;
        }
        _asm.str(objectReg, _asm.address(stackPointerReg, handleSlotOffset));
        handleSlotOffsets[i] = handleSlotOffset;
        final argReg = callingConvention.argumentLocations[i];
        if (argReg != null) {
          // Pass address of the stack slot in the argument register.
          assert(argReg == objectReg);
          _asm.addImmediate(
            argReg as Register,
            stackPointerReg,
            handleSlotOffset,
          );
        }
        handleSlotOffset += wordSize;
      }
      assert(handleSlotOffset == numberOfHandleArguments * wordSize);
      recordOutgoingArgumentsAtSafepoint(.runtimeCall, numberOfHandleArguments);
    }

    if (!instr.isLeaf) {
      // Create a dummy exit frame with the same pool pointer
      // and null Code object. Stack walker uses it to find the
      // frame of the current function and its safepoint.
      _asm.pushPair(FP, LR);
      _asm.mov(FP, stackPointerReg);
      // Tag and save caller pool pointer.
      _asm.add(tempReg, poolPointerReg, Immediate(heapObjectTag));
      _asm.pushPair(tempReg, nullReg);
    }

    // Allocate outgoing stack arguments area.
    _asm.subImmediate(
      stackPointerReg,
      stackPointerReg,
      callingConvention.stackArgumentsSize,
    );
    // Native stack should be aligned according to the C ABI.
    // TODO: align frame at compile time.
    const stackAlignment = 16;
    _asm.andImmediate(stackPointerReg, stackPointerReg, ~(stackAlignment - 1));

    // Convert arguments to the native representation and move them to the
    // outgoing locations.
    for (var i = 0, n = argumentTypes.length; i < n; ++i) {
      final argLoc = callingConvention.argumentLocations[i];
      final stackOffset = callingConvention.stackArgumentOffsets[i];
      if (argumentTypes[i] == .handle) {
        if (argLoc == null) {
          // Pass address of the stack slot on the stack.
          // Stack pointer of the Dart frame is located right above
          // the saved FP and LR of the dummy exit frame.
          assert(!instr.isLeaf);
          _asm.addImmediate(
            tempReg,
            FP,
            Arm64StackFrame.lastParameterOffsetFromFP + handleSlotOffsets[i]!,
          );
          _asm.str(tempReg, _asm.address(stackPointerReg, stackOffset!));
        }
        continue;
      }
      _passFfiArgument(
        argumentTypes[i],
        inputLoc(instr, i + 1),
        argLoc,
        stackOffset,
        insideDummyExitFrame: !instr.isLeaf,
        isVarArg: instr.isVarArg(i),
      );
    }

    if (instr.isLeaf) {
      const savedCStackPointerReg =
          Arm64FfiCallingConvention.leafSavedCStackPointerReg;
      assert(abiCalleeSaveRegisters.contains(savedCStackPointerReg));

      _asm.mov(savedCStackPointerReg, SP);
      _asm.mov(SP, stackPointerReg);

      // Mark that thread is executing native code (for the profiler).
      _asm.str(
        FP,
        _asm.address(threadReg, vmOffsets.Thread_top_exit_frame_info_offset),
      );
      _asm.str(
        targetReg,
        _asm.address(threadReg, vmOffsets.Thread_vm_tag_offset),
      );

      _asm.blr(targetReg);

      _asm.loadImmediate(tempReg, vmOffsets.VMTag_kDartTagId);
      _asm.str(
        tempReg,
        _asm.address(threadReg, vmOffsets.Thread_vm_tag_offset),
      );
      _asm.str(
        ZR,
        _asm.address(threadReg, vmOffsets.Thread_top_exit_frame_info_offset),
      );

      _asm.mov(SP, savedCStackPointerReg);

      // Restore stackPointerReg.
      _asm.subImmediate(
        stackPointerReg,
        FP,
        (2 + stackFrame.frameSizeInSlots) * wordSize,
      );
    } else {
      // Use the address of the next instruction as a return address
      // in the dummy exit frame, so stack walker can find
      // the stack map of the current function.
      _asm.adr(tempReg, Arm64Assembler.instructionSize);
      addCallSiteMetadata(.runtimeCall);
      _asm.str(tempReg, RegOffsetAddress(FP, wordSize));

      // Transition to native state, enter safepoint and call target
      // (in [targetReg]).
      // Clobbers R19/R25 in addition to volatile registers.
      _asm.ldr(
        tempReg,
        _asm.address(
          threadReg,
          vmOffsets.Thread_call_native_through_safepoint_entry_point_offset,
        ),
      );
      _asm.blr(tempReg);

      // Refresh write barrier mask which could change while
      // thread was in a safepoint.
      _asm.ldr(
        heapBitsReg,
        _asm.address(threadReg, vmOffsets.Thread_write_barrier_mask_offset),
      );
      _asm.lsl(heapBitsReg, heapBitsReg, 32);
    }

    final resultLoc = callingConvention.resultLocation;
    assert(outputLoc(instr) == resultLoc);
    _convertFfiResult(instr.returnType, resultLoc);

    if (!instr.isLeaf) {
      // Leave the dummy exit frame and reload pool pointer
      // (which could be moved by GC).
      _asm.leaveDartFrame();
    }
  }

  @override
  void visitFfiHandleScope(FfiHandleScope instr) {
    _asm.mov(abiArgumentRegisters[0], threadReg);
    _asm.callLeafRuntime(switch (instr.op) {
      .enter => LeafRuntimeEntry.EnterHandleScope,
      .exit => LeafRuntimeEntry.ExitHandleScope,
    });
  }

  @override
  void visitClosureCall(ClosureCall instr) {
    _passArguments(instr);
    _asm.loadFromPool(argumentsDescriptorReg, instr.argumentsShape);
    _asm.ldr(
      R0,
      _asm.address(
        stackPointerReg,
        (instr.inputCount - 1 - (instr.hasTypeArguments ? 1 : 0)) * wordSize,
      ),
    );
    _asm.ldr(
      functionReg,
      _asm.fieldAddress(R0, vmOffsets.Closure_function_offset),
    );
    _asm.ldr(
      codeReg,
      _asm.fieldAddress(functionReg, vmOffsets.Function_code_offset),
    );
    _asm.ldr(
      tempReg,
      _asm.fieldAddress(
        functionReg,
        vmOffsets.Function_entry_point_offset.first,
      ),
    );
    _asm.blr(tempReg);
    addCallSiteMetadata(.dartCall);
  }

  @override
  void visitParameter(Parameter instr) {
    // No-op.
  }

  @override
  void visitLoadLocal(LoadLocal instr) => throw 'Unexpected LoadLocal';

  @override
  void visitStoreLocal(StoreLocal instr) => throw 'Unexpected StoreLocal';

  @override
  void visitExceptionalInput(ExceptionalInput instr) {
    final slot = stackFrame.getCatchSlot(instr.variable);
    final value = instr.value;
    if (value is Constant) {
      generateLoadConstant(value.value, slot);
      return;
    }
    final from = inputLoc(instr, 0);
    switch (from) {
      case Register():
        generateMove(from, slot);
      case StackLocation():
        generateMove(from, tempReg);
        generateMove(tempReg, slot);
      default:
        throw 'Unexpected location $from';
    }
  }

  @override
  void visitLoadInstanceField(LoadInstanceField instr) {
    final objectReg = inputReg(instr, 0);
    final valueReg = outputReg(instr);
    final field = instr.field;

    if (field == objectLayout.Object_classId) {
      _asm.loadClassId(valueReg, objectReg, canBeSmi: _canBeSmi(instr.object));
      return;
    }

    final fieldOffset = objectLayout.getFieldOffset(field);
    final memoryOrder = objectLayout.getFieldMemoryOrder(field);
    final isUnboxed = objectLayout.isUnboxedField(field);
    // TODO: compressed pointers
    final OperandSize sz = isUnboxed
        ? objectLayout.getFieldStorageType(field).operandSize
        : .s64;
    switch (memoryOrder) {
      case .relaxed:
        _asm.ldr(valueReg, _asm.fieldAddress(objectReg, fieldOffset, sz), sz);
      case .acquireRelease:
        _asm.loadAcquire(valueReg, objectReg, fieldOffset - heapObjectTag, sz);
    }
    if (instr.checkInitialized) {
      assert(valueReg != objectReg);
      assert(memoryOrder == .relaxed);
      assert(!isUnboxed);

      _asm.loadFromPool(tempReg, SentinelConstant());
      _asm.cmp(valueReg, tempReg);

      final done = Label();
      Label slowPath = addSlowPath(() {
        if (hasNonTrivialInitializer(field.astField)) {
          assert(valueReg == returnReg);
          assert(stackFrame.maxArgumentsStackSlots >= 1);
          _asm.str(objectReg, RegOffsetAddress(stackPointerReg, 0));
          recordOutgoingArgumentsAtSafepoint(.dartCall, 1);
          _callFunction(
            functionRegistry.getFunction(field.astField, isInitializer: true),
          );
          // Reload object from the stack after the call.
          _asm.ldr(objectReg, RegOffsetAddress(stackPointerReg, 0));

          // TODO: consider moving this code into field initializer
          if (field.isLate && field.isFinal) {
            final ok = Label();
            final scratch1Reg = temporaryReg(instr, 0);
            _asm.ldr(scratch1Reg, _asm.fieldAddress(objectReg, fieldOffset));
            _asm.loadFromPool(tempReg, SentinelConstant());
            _asm.cmp(scratch1Reg, tempReg);
            _asm.b(ok, .equal);

            assert(stackFrame.maxArgumentsStackSlots >= 2);
            _asm.loadFromPool(tempReg, field.astField);
            _asm.stp(
              tempReg,
              nullReg, // Space for result.
              RegOffsetAddress(stackPointerReg, 0),
            );
            _callRuntime(
              RuntimeEntry.LateFieldAssignedDuringInitializationError,
              1,
            );
            _asm.breakpoint();

            _asm.bind(ok);
          }

          _storeFieldWithWriteBarrier(
            valueReg,
            objectReg,
            fieldOffset,
            temporaryReg(instr, 0),
            temporaryReg(instr, 1),
            valueCanBeSmi: _canBeSmi(instr),
          );
          _asm.b(done);
        } else {
          assert(stackFrame.maxArgumentsStackSlots >= 2);
          _asm.loadFromPool(tempReg, field.astField);
          _asm.stp(
            tempReg,
            nullReg, // Space for result.
            RegOffsetAddress(stackPointerReg, 0),
          );
          _callRuntime(RuntimeEntry.LateFieldNotInitializedError, 1);
          _asm.breakpoint();
        }
      });

      _asm.b(slowPath, .equal);
      _asm.bind(done);
    }
  }

  bool _canSkipWriteBarrier(Definition objectDef, Definition valueDef) =>
      (objectDef == valueDef) ||
      switch (valueDef) {
        Constant(:var value)
            when value.isNull ||
                value.isBool ||
                (value.isInt && objectLayout.isSmi(value.intValue)) =>
          true,
        _ => false,
      };

  bool _canBeSmi(Definition def) => switch (def) {
    Constant(:var value) => value.isInt && objectLayout.isSmi(value.intValue),
    Definition(:var type) => type.canBeInt,
  };

  void _writeBarrier(
    Register objectReg,
    Register valueReg,
    Register scratch1Reg,
    Register scratch2Reg, {
    required bool valueCanBeSmi,
    bool isArray = false,
  }) {
    // Test whether
    //  - object is old and not remembered and value is new, or
    //  - object is old and value is old and not marked and concurrent marking is in progress.
    // If so, call the WriteBarrier stub.

    final done = Label();
    Label slowPath = addSlowPath(() {
      _asm.callStub(
        stubFactory.getWriteBarrierStub(objectReg, valueReg, isArray),
      );
      _asm.b(done);
    });

    if (valueCanBeSmi) {
      _asm.branchIfSmi(valueReg, done);
    } else {
      final ok = Label();
      _asm.branchIfNotSmi(valueReg, ok);
      _asm.unimplemented('Smi value in _writeBarrier');
      _asm.bind(ok);
    }

    _asm.ldr(
      scratch1Reg,
      _asm.address(
        objectReg,
        vmOffsets.Object_tags_offset - heapObjectTag,
        .u8,
      ),
      .u8,
    );
    _asm.ldr(
      scratch2Reg,
      _asm.address(valueReg, vmOffsets.Object_tags_offset - heapObjectTag, .u8),
      .u8,
    );
    _asm.and(
      scratch1Reg,
      scratch2Reg,
      ShiftedRegOperand(
        scratch1Reg,
        .LSR,
        vmOffsets.UntaggedObject_kBarrierOverlapShift,
      ),
    );
    _asm.tst(scratch1Reg, ShiftedRegOperand(heapBitsReg, .LSR, 32));
    _asm.b(slowPath, .notEqual);

    _asm.bind(done);
  }

  void _storeFieldWithWriteBarrier(
    Register valueReg,
    Register objectReg,
    int fieldOffset,
    Register scratch1Reg,
    Register scratch2Reg, {
    required bool valueCanBeSmi,
  }) {
    _asm.str(valueReg, _asm.fieldAddress(objectReg, fieldOffset));
    _writeBarrier(
      objectReg,
      valueReg,
      scratch1Reg,
      scratch2Reg,
      valueCanBeSmi: valueCanBeSmi,
    );
  }

  @override
  void visitStoreInstanceField(StoreInstanceField instr) {
    final objectReg = inputReg(instr, 0);
    final valueReg = inputReg(instr, 1);
    final scratch1Reg = temporaryReg(instr, 0);
    final scratch2Reg = temporaryReg(instr, 1);
    final field = instr.field;
    final memoryOrder = objectLayout.getFieldMemoryOrder(field);
    final fieldOffset = objectLayout.getFieldOffset(field);
    final isUnboxed = objectLayout.isUnboxedField(field);
    // TODO: compressed pointers
    final OperandSize sz = isUnboxed
        ? objectLayout.getFieldStorageType(field).operandSize
        : .s64;

    if (instr.checkNotInitialized) {
      assert(memoryOrder == .relaxed);
      assert(!isUnboxed);
      assert(field.isLate && field.isFinal);

      _asm.ldr(scratch1Reg, _asm.fieldAddress(objectReg, fieldOffset));
      _asm.loadFromPool(tempReg, SentinelConstant());
      _asm.cmp(scratch1Reg, tempReg);

      Label slowPath = addSlowPath(() {
        assert(stackFrame.maxArgumentsStackSlots >= 2);
        _asm.loadFromPool(tempReg, field.astField);
        _asm.stp(
          tempReg,
          nullReg, // Space for result.
          RegOffsetAddress(stackPointerReg, 0),
        );
        _callRuntime(RuntimeEntry.LateFieldAlreadyInitializedError, 1);
        _asm.breakpoint();
      });

      _asm.b(slowPath, .notEqual);
    }

    switch (memoryOrder) {
      case .relaxed:
        _asm.str(valueReg, _asm.fieldAddress(objectReg, fieldOffset, sz), sz);
      case .acquireRelease:
        _asm.storeRelease(valueReg, objectReg, fieldOffset - heapObjectTag, sz);
    }
    if (!isUnboxed && !_canSkipWriteBarrier(instr.object, instr.value)) {
      _writeBarrier(
        objectReg,
        valueReg,
        scratch1Reg,
        scratch2Reg,
        valueCanBeSmi: _canBeSmi(instr.value),
      );
    }
  }

  void _loadStaticFieldAddress(
    Register dst,
    CField field,
    Register scratch, {
    required bool isShared,
  }) {
    _asm.ldr(
      scratch,
      _asm.address(
        threadReg,
        isShared
            ? vmOffsets.Thread_shared_field_table_values_offset
            : vmOffsets.Thread_field_table_values_offset,
      ),
    );
    _asm.loadFromPool(dst, StaticFieldOffset(field));
    _asm.add(dst, dst, scratch);
  }

  @override
  void visitLoadStaticField(LoadStaticField instr) {
    final field = instr.field;
    final isShared = field.astField.isShared(GlobalContext.instance.coreTypes);
    final valueReg = outputReg(instr);
    final scratch1Reg = temporaryReg(instr, 0);
    final scratch2Reg = temporaryReg(instr, 1);

    // TODO: shared static fields with experiment enabled
    _loadStaticFieldAddress(
      scratch1Reg,
      field,
      scratch2Reg,
      isShared: isShared,
    );

    if (isShared) {
      _asm.ldar(valueReg, scratch1Reg);
    } else {
      _asm.ldr(valueReg, RegOffsetAddress(scratch1Reg, 0));
    }

    if (instr.checkInitialized) {
      _asm.loadFromPool(scratch2Reg, SentinelConstant());
      _asm.cmp(valueReg, scratch2Reg);

      final done = Label();
      Label slowPath = addSlowPath(() {
        if (hasNonTrivialInitializer(field.astField)) {
          _callFunction(
            functionRegistry.getFunction(field.astField, isInitializer: true),
          );
          assert(valueReg == returnReg);
          _loadStaticFieldAddress(
            scratch1Reg,
            field,
            scratch2Reg,
            isShared: isShared,
          );

          // TODO: consider moving this code into field initializer
          if (field.isLate && field.isFinal) {
            final ok = Label();
            _asm.ldr(scratch2Reg, RegOffsetAddress(scratch1Reg, 0));
            _asm.loadFromPool(tempReg, SentinelConstant());
            _asm.cmp(scratch2Reg, tempReg);
            _asm.b(ok, .equal);

            assert(stackFrame.maxArgumentsStackSlots >= 2);
            _asm.loadFromPool(tempReg, field.astField);
            _asm.stp(
              tempReg,
              nullReg, // Space for result.
              RegOffsetAddress(stackPointerReg, 0),
            );
            _callRuntime(
              RuntimeEntry.LateFieldAssignedDuringInitializationError,
              1,
            );
            _asm.breakpoint();

            _asm.bind(ok);
          }

          _asm.str(valueReg, RegOffsetAddress(scratch1Reg, 0));
          _asm.b(done);
        } else {
          assert(stackFrame.maxArgumentsStackSlots >= 2);
          _asm.loadFromPool(tempReg, field.astField);
          _asm.stp(
            tempReg,
            nullReg, // Space for result.
            RegOffsetAddress(stackPointerReg, 0),
          );
          _callRuntime(RuntimeEntry.LateFieldNotInitializedError, 1);
          _asm.breakpoint();
        }
      });

      _asm.b(slowPath, .equal);
      _asm.bind(done);
    }
  }

  @override
  void visitStoreStaticField(StoreStaticField instr) {
    final field = instr.field;
    final isShared = field.astField.isShared(GlobalContext.instance.coreTypes);
    final valueReg = inputReg(instr, 0);
    final scratch1Reg = temporaryReg(instr, 0);
    final scratch2Reg = temporaryReg(instr, 1);

    // TODO: shared static fields with experiment enabled
    _loadStaticFieldAddress(
      scratch1Reg,
      field,
      scratch2Reg,
      isShared: isShared,
    );

    if (instr.checkNotInitialized) {
      _asm.ldr(scratch2Reg, RegOffsetAddress(scratch1Reg, 0));
      _asm.loadFromPool(tempReg, SentinelConstant());
      _asm.cmp(scratch2Reg, tempReg);

      Label slowPath = addSlowPath(() {
        assert(stackFrame.maxArgumentsStackSlots >= 2);
        _asm.loadFromPool(tempReg, field.astField);
        _asm.stp(
          tempReg,
          nullReg, // Space for result.
          RegOffsetAddress(stackPointerReg, 0),
        );
        _callRuntime(RuntimeEntry.LateFieldAlreadyInitializedError, 1);
        _asm.breakpoint();
      });

      _asm.b(slowPath, .notEqual);
    }

    if (isShared) {
      _asm.stlr(valueReg, scratch1Reg);
    } else {
      _asm.str(valueReg, RegOffsetAddress(scratch1Reg, 0));
    }
  }

  @override
  void visitLoadExternalField(LoadExternalField instr) {
    final valueReg = outputReg(instr);
    final objectReg = instr.hasObject ? inputReg(instr, 0) : threadReg;
    final field = instr.field;
    final fieldOffset = objectLayout.getFieldOffset(field);
    final OperandSize sz = objectLayout.isUnboxedField(field)
        ? objectLayout.getFieldStorageType(field).operandSize
        : .s64;
    switch (objectLayout.getFieldMemoryOrder(field)) {
      case .relaxed:
        _asm.ldr(valueReg, _asm.address(objectReg, fieldOffset, sz), sz);
      case .acquireRelease:
        _asm.loadAcquire(valueReg, objectReg, fieldOffset, sz);
    }
  }

  @override
  void visitStoreExternalField(StoreExternalField instr) {
    final objectReg = instr.hasObject ? inputReg(instr, 0) : threadReg;
    final valueReg = instr.hasObject ? inputReg(instr, 1) : inputReg(instr, 0);
    final field = instr.field;
    final fieldOffset = objectLayout.getFieldOffset(field);
    final OperandSize sz = objectLayout.isUnboxedField(field)
        ? objectLayout.getFieldStorageType(field).operandSize
        : .s64;
    switch (objectLayout.getFieldMemoryOrder(field)) {
      case .relaxed:
        _asm.str(valueReg, _asm.address(objectReg, fieldOffset, sz), sz);
      case .acquireRelease:
        _asm.storeRelease(valueReg, objectReg, fieldOffset, sz);
    }
  }

  Address _computeArrayElementAddress(
    ArrayKind kind,
    Register baseReg,
    Definition index,
    Register indexReg,
    Register scratchReg,
  ) {
    final OperandSize sz = kind.elementSize(objectLayout);

    var offset = 0;
    if (kind.indirectElements) {
      _asm.ldr(
        scratchReg,
        _asm.fieldAddress(baseReg, kind.dataFieldOffset(vmOffsets)!),
      );
      baseReg = scratchReg;
    } else {
      offset = kind.dataOffset(vmOffsets) - heapObjectTag;
    }

    if (index is Constant) {
      if (kind.unscaledIndex) {
        offset += index.value.intValue;
      } else {
        offset += index.value.intValue << sz.log2sizeInBytes;
      }
    } else {
      if (offset == 0) {
        return RegExtRegAddress(
          baseReg,
          indexReg,
          .UXTX,
          scaled: !kind.unscaledIndex,
        );
      }
      _asm.add(
        scratchReg,
        baseReg,
        kind.unscaledIndex
            ? indexReg
            : ShiftedRegOperand(indexReg, .LSL, sz.log2sizeInBytes),
      );
      baseReg = scratchReg;
    }
    return _asm.address(baseReg, offset, sz);
  }

  @override
  void visitLoadArrayElement(LoadArrayElement instr) {
    final OperandSize sz = instr.kind.elementSize(objectLayout);
    final arrayReg = inputReg(instr, 0);
    final indexReg = (instr.index is Constant)
        ? invalidReg
        : inputReg(instr, 1);

    final elementAddr = _computeArrayElementAddress(
      instr.kind,
      arrayReg,
      instr.index,
      indexReg,
      tempReg,
    );

    switch (instr.kind) {
      case .float32List || .float32ListView || .float32ByteData:
        final resultReg = outputFPReg(instr);
        _asm.fldr(resultReg, elementAddr, sz);
        _asm.fcvt(resultReg, resultReg, .s32, .s64);
      case .float64List ||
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
          .int32x4ByteData:
        _asm.fldr(outputFPReg(instr), elementAddr, sz);
      default:
        _asm.ldr(outputReg(instr), elementAddr, sz);
    }
  }

  @override
  void visitStoreArrayElement(StoreArrayElement instr) {
    final OperandSize sz = instr.kind.elementSize(objectLayout);
    final arrayReg = inputReg(instr, 0);
    final indexReg = (instr.index is Constant)
        ? invalidReg
        : inputReg(instr, 1);

    final elementAddr = _computeArrayElementAddress(
      instr.kind,
      arrayReg,
      instr.index,
      indexReg,
      tempReg,
    );

    switch (instr.kind) {
      case .uint8ClampedList || .uint8ClampedListView:
        // Clamp value to [0, 0xff] range.
        final valueReg = inputReg(instr, 2);
        final scratchReg = temporaryReg(instr, 0);
        _asm.cmpImmediate(valueReg, 0xff);
        // x = value > 0xff ? 0xff : 0
        _asm.csetm(scratchReg, .greater);
        // y = value in range ? value : x
        _asm.csel(scratchReg, valueReg, scratchReg, .unsignedLessOrEqual);
        _asm.str(scratchReg, elementAddr, sz);

      case .float32List || .float32ListView || .float32ByteData:
        _asm.fcvt(fpTempReg, inputFPReg(instr, 2), .s64, .s32);
        _asm.fstr(fpTempReg, elementAddr, sz);

      case .float64List ||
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
          .int32x4ByteData:
        _asm.fstr(inputFPReg(instr, 2), elementAddr, sz);

      default:
        _asm.str(inputReg(instr, 2), elementAddr, sz);
    }

    assert(instr.kind != .record);
    if (instr.kind == .fixedLengthList &&
        !_canSkipWriteBarrier(instr.array, instr.value)) {
      assert(temporaryReg(instr, 2) == WriteBarrierStub.slotReg);
      final addr = elementAddr as RegOffsetAddress;
      _asm.addImmediate(WriteBarrierStub.slotReg, addr.base, addr.offset);
      final valueReg = inputReg(instr, 2);
      final scratch1Reg = temporaryReg(instr, 0);
      final scratch2Reg = temporaryReg(instr, 1);
      _writeBarrier(
        arrayReg,
        valueReg,
        scratch1Reg,
        scratch2Reg,
        valueCanBeSmi: _canBeSmi(instr.value),
        isArray: true,
      );
    }
  }

  @override
  void visitLoadExternalArrayElement(LoadExternalArrayElement instr) {
    final arrayReg = inputReg(instr, 0);
    final indexReg = inputReg(instr, 1);
    final resultReg = outputReg(instr);
    _asm.ldr(
      resultReg,
      RegExtRegAddress(arrayReg, indexReg, .UXTX, scaled: true),
    );
  }

  @override
  void visitCopyArrayElements(CopyArrayElements instr) {
    final srcArrayReg = inputReg(instr, 0);
    final srcStartReg = inputReg(instr, 1);
    final dstArrayReg = inputReg(instr, 2);
    final dstStartReg = inputReg(instr, 3);
    final lengthReg = inputReg(instr, 4);
    final scratch1Reg = temporaryReg(instr, 0);

    assert(instr.kind != .fixedLengthList && instr.kind != .record);
    final OperandSize sz = instr.kind.elementSize(objectLayout);
    final dataFieldOffset = instr.kind.dataFieldOffset(vmOffsets);
    final done = Label();
    final loop = Label();

    _asm.cbz(lengthReg, done);

    void loadElementAddress(Register array, Register start) {
      if (dataFieldOffset != null) {
        // Use 'data' field as we don't know actual type of the typed data list.
        _asm.ldr(array, _asm.fieldAddress(array, dataFieldOffset));
      } else {
        _asm.addImmediate(
          array,
          array,
          instr.kind.dataOffset(vmOffsets) - heapObjectTag,
        );
      }
      _asm.add(
        array,
        array,
        ShiftedRegOperand(start, .LSL, sz.log2sizeInBytes),
      );
    }

    loadElementAddress(srcArrayReg, srcStartReg);
    loadElementAddress(dstArrayReg, dstStartReg);

    Label slowPath = addSlowPath(() {
      assert(srcArrayReg == R0);
      assert(dstArrayReg == R2);
      assert(lengthReg == R4);
      _asm.mov(R1, srcArrayReg);
      _asm.mov(R0, dstArrayReg);
      _asm.lsl(R2, lengthReg, sz.log2sizeInBytes);
      // memmove(dst, src, n).
      _asm.callLeafRuntime(LeafRuntimeEntry.MemoryMove);
      _asm.b(done);
    });

    const maxElementsToCopy = 256;
    _asm.cmpImmediate(lengthReg, maxElementsToCopy);
    _asm.b(slowPath, .greater);

    if (instr.canOverlap) {
      _asm.cmp(dstArrayReg, srcArrayReg);
      _asm.b(loop, .unsignedLessOrEqual);

      _asm.add(
        tempReg,
        srcArrayReg,
        ShiftedRegOperand(lengthReg, .LSL, sz.log2sizeInBytes),
      );
      _asm.cmp(dstArrayReg, tempReg);
      _asm.b(slowPath, .unsignedLess);
    }

    _asm.bind(loop);
    if (sz.is128) {
      _asm.ldp(
        tempReg,
        scratch1Reg,
        WritebackRegOffsetAddress(
          srcArrayReg,
          sz.sizeInBytes,
          isPostIndexed: true,
        ),
      );
      _asm.stp(
        tempReg,
        scratch1Reg,
        WritebackRegOffsetAddress(
          dstArrayReg,
          sz.sizeInBytes,
          isPostIndexed: true,
        ),
      );
    } else {
      _asm.ldr(
        tempReg,
        WritebackRegOffsetAddress(
          srcArrayReg,
          sz.sizeInBytes,
          isPostIndexed: true,
        ),
        sz,
      );
      _asm.str(
        tempReg,
        WritebackRegOffsetAddress(
          dstArrayReg,
          sz.sizeInBytes,
          isPostIndexed: true,
        ),
        sz,
      );
    }
    _asm.subImmediate(lengthReg, lengthReg, 1);
    _asm.cbnz(lengthReg, loop);

    _asm.bind(done);
  }

  @override
  void visitThrow(Throw instr) {
    switch (instr.kind) {
      case .exception:
        assert(stackFrame.maxArgumentsStackSlots >= 2);
        _asm.stp(
          inputReg(instr, 0),
          nullReg, // Space for result.
          RegOffsetAddress(stackPointerReg, 0),
        );
        _callRuntime(RuntimeEntry.Throw, 1);
        _asm.breakpoint();
        break;
      case .rethrowException:
        assert(stackFrame.maxArgumentsStackSlots >= 4);
        _asm.stp(ZR, inputReg(instr, 1), RegOffsetAddress(stackPointerReg, 0));
        _asm.stp(
          inputReg(instr, 0),
          nullReg, // Space for result.
          RegOffsetAddress(stackPointerReg, 2 * wordSize),
        );
        _callRuntime(RuntimeEntry.ReThrow, 3);
        _asm.breakpoint();
        break;
      case .lateLocalNotInitialized:
      case .lateLocalAlreadyInitialized:
      case .lateLocalAssignedDuringInitialization:
      case .assertionError:
        throw 'Unexpected Throw ${instr.kind} - should be lowered.';
    }
  }

  @override
  void visitNullCheck(NullCheck instr) {
    final operandReg = inputReg(instr, 0);
    final resultReg = outputReg(instr);
    if (operandReg != resultReg) {
      _asm.mov(resultReg, operandReg);
    }
    final Label slowPath = addSlowPath(() {
      assert(stackFrame.maxArgumentsStackSlots >= 1);
      // Space for result.
      _asm.str(nullReg, RegOffsetAddress(stackPointerReg, 0));
      _callRuntime(RuntimeEntry.NullCastError, 0);
      _asm.breakpoint();
    });
    _asm.cmp(resultReg, nullReg);
    _asm.b(slowPath, .equal);
  }

  @override
  void visitInterruptCheck(InterruptCheck instr) {
    final done = Label();
    final Label slowPath = addSlowPath(() {
      assert(stackFrame.maxArgumentsStackSlots >= 1);
      // Space for result.
      _asm.str(nullReg, RegOffsetAddress(stackPointerReg, 0));
      _callRuntime(RuntimeEntry.InterruptOrStackOverflow, 0);
      _asm.b(done);
    });
    _asm.ldr(
      tempReg,
      _asm.address(threadReg, vmOffsets.Thread_stack_limit_offset),
    );
    _asm.cmp(stackPointerReg, tempReg);
    _asm.b(slowPath, .unsignedLessOrEqual);
    _asm.bind(done);
  }

  @override
  void visitIndexCheck(IndexCheck instr) {
    final indexReg = inputReg(instr, 0);
    final lengthReg = inputReg(instr, 1);
    final resultReg = outputReg(instr);
    final Label slowPath = addSlowPath(() {
      assert(stackFrame.maxArgumentsStackSlots >= 1);
      _asm.stp(
        lengthReg,
        indexReg,
        _asm.pairAddress(
          threadReg,
          vmOffsets.Thread_unboxed_runtime_arg_offset,
        ),
      );
      _asm.str(
        nullReg, // Space for result.
        RegOffsetAddress(stackPointerReg, 0),
      );
      _callRuntime(RuntimeEntry.RangeErrorUnboxedInt64, 0);
      _asm.breakpoint();
    });
    _asm.cmp(indexReg, lengthReg);
    _asm.b(slowPath, .unsignedGreaterOrEqual);
    if (indexReg != resultReg) {
      _asm.mov(resultReg, indexReg);
    }
  }

  @override
  void visitSubtypeCheck(SubtypeCheck instr) {
    final temp0Reg = temporaryReg(instr, 0);
    final temp1Reg = temporaryReg(instr, 1);
    // The arrangement of arguments on the stack for runtime call:
    //     args[0]  instantiator type args
    //     args[1]  function type args
    //     args[2]  sub_type
    //     args[3]  super_type
    //     args[4]  name
    //   no return value, but slot is still allocated for it
    const nArguments = 5;
    const nArgumentsPlusReturnResult = nArguments + 1;
    // Order of inputs is determined by _referencedTypeParameters in ast_to_ir.dart.
    final instantiatorTypeReg = inputReg(instr, 0);
    final functionTypeReg = inputReg(instr, 1);

    _asm.loadFromPool(temp0Reg, instr.name);
    _asm.loadFromPool(temp1Reg, instr.bound.dartType);
    assert(stackFrame.maxArgumentsStackSlots >= nArgumentsPlusReturnResult);
    _asm.stp(temp0Reg, temp1Reg, RegOffsetAddress(stackPointerReg, 0));
    _asm.loadFromPool(temp0Reg, instr.type.dartType);
    _asm.stp(
      temp0Reg,
      functionTypeReg,
      RegOffsetAddress(stackPointerReg, 2 * wordSize),
    );
    _asm.stp(
      instantiatorTypeReg,
      nullReg,
      RegOffsetAddress(stackPointerReg, 4 * wordSize),
    );
    _callRuntime(RuntimeEntry.SubtypeCheck, nArguments);
  }

  int _getNumberOfInputsForSubtypeTestCache(
    ast.DartType type, {
    required bool hasInstantiatorTypeArgs,
    required bool hasFunctionTypeArgs,
  }) {
    if (type is ast.ExtensionType) {
      type = type.extensionTypeErasure;
    }
    switch (type) {
      case ast.NullType():
      case ast.NeverType():
      case ast.InterfaceType() when type.classNode.typeParameters.isEmpty:
        return 1;
      case ast.InterfaceType():
      case ast.FutureOrType():
        if (hasFunctionTypeArgs) {
          return 4;
        }
        if (hasInstantiatorTypeArgs) {
          return 3;
        }
        return 2;
      case ast.FunctionType():
      case ast.RecordType():
      case ast.TypeParameterType():
        return 6;
      case ast.ExtensionType():
      case ast.DynamicType():
      case ast.VoidType():
      case ast.StructuralParameterType():
      case ast.IntersectionType():
      case ast.TypedefType():
      case ast.InvalidType():
      case ast.AuxiliaryType():
      case ast.ExperimentalType():
        throw 'Unexpected type ${type.runtimeType} $type';
    }
  }

  @override
  void visitTypeCast(TypeCast instr) {
    final operandReg = inputReg(instr, 0);
    final resultReg = outputReg(instr);
    if (operandReg != resultReg) {
      _asm.mov(resultReg, operandReg);
    }

    if (!instr.isChecked) {
      return;
    }

    final type = instr.testedType;
    final dartType = type.dartType;
    final done = Label();
    late final Label slowPath = addSlowPath(() {
      assert(stackFrame.maxArgumentsStackSlots >= 3);
      _asm.loadFromPool(tempReg, dartType);
      _asm.stp(tempReg, resultReg, RegOffsetAddress(stackPointerReg, 0));
      _asm.str(
        nullReg, // Space for result.
        RegOffsetAddress(stackPointerReg, 2 * wordSize),
      );
      _callRuntime(RuntimeEntry.TypeError, 2);
      _asm.breakpoint();
    });

    // Handle a few built-in types, use TTS for other types.
    switch (getSpecializedTypeCheck(type)) {
      case .object:
        _asm.cmp(resultReg, nullReg);
        _asm.b(slowPath, .equal);
      case .nullType:
        _asm.cmp(resultReg, nullReg);
        _asm.b(slowPath, .notEqual);
      case .int:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(resultReg, done);
        }
        _asm.loadClassId(tempReg, resultReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.MintCid.index);
        _asm.b(slowPath, .notEqual);
      case .smi:
        _asm.branchIfNotSmi(resultReg, slowPath);
      case .mint:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(resultReg, slowPath);
        }
        _asm.loadClassId(tempReg, resultReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.MintCid.index);
        _asm.b(slowPath, .notEqual);
      case .double:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(resultReg, slowPath);
        }
        _asm.loadClassId(tempReg, resultReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.DoubleCid.index);
        _asm.b(slowPath, .notEqual);
      case .bool:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(resultReg, slowPath);
        }
        _asm.loadClassId(tempReg, resultReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.BoolCid.index);
        _asm.b(slowPath, .notEqual);
      case .string:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(resultReg, slowPath);
        }
        _asm.loadClassId(tempReg, resultReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.OneByteStringCid.index);
        _asm.b(done, .equal);
        _asm.cmpImmediate(tempReg, ClassId.TwoByteStringCid.index);
        _asm.b(slowPath, .notEqual);
      case .oneByteString:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(resultReg, slowPath);
        }
        _asm.loadClassId(tempReg, resultReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.OneByteStringCid.index);
        _asm.b(slowPath, .notEqual);
      case .twoByteString:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(resultReg, slowPath);
        }
        _asm.loadClassId(tempReg, resultReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.TwoByteStringCid.index);
        _asm.b(slowPath, .notEqual);
      case null:
        if (_canBeSmi(instr.operand)) {
          if (const IntType().isSubtypeOf(type)) {
            _asm.branchIfSmi(resultReg, done);
          } else if (!type.canBeInt) {
            _asm.branchIfSmi(resultReg, slowPath);
          }
        }
        if (type.isNullable && instr.operand.canBeNull) {
          _asm.cmp(resultReg, nullReg);
          _asm.b(done, .equal);
        }
        if (dartType is ast.TypeParameterType) {
          final declaration = dartType.parameter.declaration;
          assert(instr.inputCount == 3);
          final instantiatorTypeArgsReg = inputReg(instr, 1);
          final functionTypeArgsReg = inputReg(instr, 2);
          final typeArgsReg = (declaration is ast.Class)
              ? instantiatorTypeArgsReg
              : functionTypeArgsReg;
          final index = computeIndexOfTypeParameter(dartType.parameter);
          _asm.cmp(typeArgsReg, nullReg);
          _asm.b(done, .equal);
          _asm.ldr(
            TypeTestingStub.dstTypeReg,
            _asm.fieldAddress(
              typeArgsReg,
              vmOffsets.TypeArguments_types_offset +
                  index * objectLayout.compressedWordSize,
            ),
          );
        } else {
          _asm.loadFromPool(TypeTestingStub.dstTypeReg, dartType);
        }
        _asm.ldr(
          TypeTestingStub.entryPointReg,
          _asm.fieldAddress(
            TypeTestingStub.dstTypeReg,
            vmOffsets.AbstractType_type_test_stub_entry_point_offset,
          ),
        );
        bool isNullConstant(Definition def) =>
            def is Constant && def.value.isNull;
        final hasInstantiatorTypeArgs =
            instr.inputCount > 1 && !isNullConstant(instr.inputDefAt(1));
        final hasFunctionTypeArgs =
            instr.inputCount > 1 && !isNullConstant(instr.inputDefAt(2));
        final stc = SubtypeTestCache(
          _getNumberOfInputsForSubtypeTestCache(
            dartType,
            hasInstantiatorTypeArgs: hasInstantiatorTypeArgs,
            hasFunctionTypeArgs: hasFunctionTypeArgs,
          ),
        );
        if (instr.inputCount == 1) {
          _asm.mov(TypeTestingStub.instantiatorTypeArgumentsReg, nullReg);
          _asm.mov(TypeTestingStub.functionTypeArgumentsReg, nullReg);
        }
        // VM expects exact code pattern for type testing stub calling sequence.
        _asm.loadFromPool(
          TypeTestingStub.subtypeTestCacheReg,
          SubtypeTestCacheWithName(stc, Name('', null)),
        );
        _asm.blr(TypeTestingStub.entryPointReg);
        addCallSiteMetadata(.stubCall);
    }

    _asm.bind(done);
  }

  @override
  void visitTypeTest(TypeTest instr) {
    final operandReg = inputReg(instr, 0);
    final resultReg = outputReg(instr);
    final doneFalse = Label();
    final doneTrue = Label();
    final done = Label();

    // Handle a few built-in types, use STC for other types.
    final type = instr.testedType;
    switch (getSpecializedTypeCheck(type)) {
      case .object:
        _asm.cmp(operandReg, nullReg);
        _asm.b(doneTrue, .notEqual);
      case .nullType:
        _asm.cmp(operandReg, nullReg);
        _asm.b(doneTrue, .equal);
      case .int:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(operandReg, doneTrue);
        }
        _asm.loadClassId(tempReg, operandReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.MintCid.index);
        _asm.b(doneTrue, .equal);
      case .smi:
        _asm.branchIfSmi(operandReg, doneTrue);
      case .mint:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(operandReg, doneFalse);
        }
        _asm.loadClassId(tempReg, operandReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.MintCid.index);
        _asm.b(doneTrue, .equal);
      case .double:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(operandReg, doneFalse);
        }
        _asm.loadClassId(tempReg, operandReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.DoubleCid.index);
        _asm.b(doneTrue, .equal);
      case .bool:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(operandReg, doneFalse);
        }
        _asm.loadClassId(tempReg, operandReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.BoolCid.index);
        _asm.b(doneTrue, .equal);
      case .string:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(operandReg, doneFalse);
        }
        _asm.loadClassId(tempReg, operandReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.OneByteStringCid.index);
        _asm.b(doneTrue, .equal);
        _asm.cmpImmediate(tempReg, ClassId.TwoByteStringCid.index);
        _asm.b(doneTrue, .equal);
      case .oneByteString:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(operandReg, doneFalse);
        }
        _asm.loadClassId(tempReg, operandReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.OneByteStringCid.index);
        _asm.b(doneTrue, .equal);
      case .twoByteString:
        if (_canBeSmi(instr.operand)) {
          _asm.branchIfSmi(operandReg, doneFalse);
        }
        _asm.loadClassId(tempReg, operandReg, canBeSmi: false);
        _asm.cmpImmediate(tempReg, ClassId.TwoByteStringCid.index);
        _asm.b(doneTrue, .equal);
      case null:
        if (_canBeSmi(instr.operand)) {
          if (const IntType().isSubtypeOf(type)) {
            _asm.branchIfSmi(operandReg, doneTrue);
          } else if (!type.canBeInt) {
            _asm.branchIfSmi(operandReg, doneFalse);
          }
        }
        if (type.isNullable && instr.operand.canBeNull) {
          _asm.cmp(operandReg, nullReg);
          _asm.b(doneTrue, .equal);
        }
        bool isNullConstant(Definition def) =>
            def is Constant && def.value.isNull;
        final hasInstantiatorTypeArgs =
            instr.inputCount > 1 && !isNullConstant(instr.inputDefAt(1));
        final hasFunctionTypeArgs =
            instr.inputCount > 1 && !isNullConstant(instr.inputDefAt(2));
        final stc = SubtypeTestCache(
          _getNumberOfInputsForSubtypeTestCache(
            type.dartType,
            hasInstantiatorTypeArgs: hasInstantiatorTypeArgs,
            hasFunctionTypeArgs: hasFunctionTypeArgs,
          ),
        );
        final Label slowPath = addSlowPath(() {
          assert(stackFrame.maxArgumentsStackSlots >= 6);
          _asm.loadFromPool(tempReg, type.dartType);
          _asm.stp(
            SubtypeTestCacheStub.subtypeTestCacheReg,
            hasFunctionTypeArgs
                ? SubtypeTestCacheStub.functionTypeArgumentsReg
                : nullReg,
            RegOffsetAddress(stackPointerReg, 0),
          );
          _asm.stp(
            hasInstantiatorTypeArgs
                ? SubtypeTestCacheStub.instantiatorTypeArgumentsReg
                : nullReg,
            tempReg,
            RegOffsetAddress(stackPointerReg, 2 * wordSize),
          );
          _asm.stp(
            SubtypeTestCacheStub.instanceReg,
            nullReg, // Space for result
            RegOffsetAddress(stackPointerReg, 4 * wordSize),
          );
          _callRuntime(RuntimeEntry.Instanceof, 5);
          _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 5 * wordSize));
          _asm.b(done);
        });

        _asm.loadFromPool(SubtypeTestCacheStub.subtypeTestCacheReg, stc);
        final stub = stubFactory.getSubtypeTestCacheStub(stc.numInputs);
        _asm.callStub(stub);

        _asm.cmp(SubtypeTestCacheStub.subtypeTestCacheResultReg, nullReg);
        _asm.b(slowPath, .equal);
        _asm.mov(resultReg, SubtypeTestCacheStub.subtypeTestCacheResultReg);
        _asm.b(done);
    }

    _asm.bind(doneFalse);
    _asm.loadConstant(resultReg, ConstantValue.fromBool(false));
    _asm.b(done);
    _asm.bind(doneTrue);
    _asm.loadConstant(resultReg, ConstantValue.fromBool(true));
    _asm.bind(done);
  }

  @override
  void visitTypeArguments(TypeArguments instr) {
    switch (computeTypeArgumentsReuse(instr.types)) {
      case .instantiator:
        _asm.mov(outputReg(instr), inputReg(instr, 0));
        return;
      case .function:
        _asm.mov(outputReg(instr), inputReg(instr, 1));
        return;
      case .none:
        break;
    }
    _asm.loadConstant(
      InstantiateTypeArgumentsStub.uninstantiatedTypeArgumentsReg,
      ConstantValue(TypeArgumentsConstant(instr.types)),
    );
    _asm.callPlatformStub(
      stubFactory.getPlatformStub(.InstantiateTypeArguments),
    );
  }

  @override
  void visitTypeLiteral(TypeLiteral instr) {
    final instantiatorTypeArgsReg = inputReg(instr, 0);
    final functionTypeArgsReg = inputReg(instr, 1);
    final resultReg = outputReg(instr);
    final type = instr.uninstantiatedType;
    if (type is ast.TypeParameterType &&
        type.nullability != ast.Nullability.nullable) {
      final declaration = type.parameter.declaration;
      final index = computeIndexOfTypeParameter(type.parameter);
      final typeArgsReg = (declaration is ast.Class)
          ? instantiatorTypeArgsReg
          : functionTypeArgsReg;
      final done = Label();
      final slowPath = addSlowPath(() {
        _asm.loadFromPool(resultReg, const ast.DynamicType());
        _asm.b(done);
      });
      _asm.cmp(typeArgsReg, nullReg);
      _asm.b(slowPath, .equal);
      _asm.ldr(
        resultReg,
        _asm.fieldAddress(
          typeArgsReg,
          vmOffsets.TypeArguments_types_offset +
              index * objectLayout.compressedWordSize,
        ),
      );
      _asm.bind(done);
      return;
    }
    assert(stackFrame.maxArgumentsStackSlots >= 4);
    _asm.loadFromPool(tempReg, type);
    _asm.stp(
      functionTypeArgsReg,
      instantiatorTypeArgsReg,
      RegOffsetAddress(stackPointerReg, 0),
    );
    _asm.stp(tempReg, nullReg, RegOffsetAddress(stackPointerReg, 2 * wordSize));
    _callRuntime(RuntimeEntry.InstantiateType, 3);
    _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 3 * wordSize));
  }

  @override
  void visitAllocateObject(AllocateObject instr) {
    final cls = (instr.type.dartType as ast.InterfaceType).classNode;
    final instanceSize = objectLayout.getInstanceSize(cls);
    final typeArgsField = objectLayout.getTypeArgumentsField(cls);
    final typeArgumentsReg = AllocationStub.typeArgumentsReg;
    final tagsReg = AllocationStub.tagsReg;
    final resultReg = AllocationStub.resultReg;
    assert(!instr.hasTypeArguments || inputReg(instr, 0) == typeArgumentsReg);
    assert(outputReg(instr) == resultReg);

    // TODO: support huge objects

    final done = Label();
    Label slowPath = addSlowPath(() {
      _asm.callStub(stubFactory.getAllocationStub(cls));
      _asm.b(done);
    });

    _asm.loadFromPool(tagsReg, NewObjectTags(cls));
    _asm.inlineAllocation(
      resultReg,
      tagsReg,
      AllocationStub.scratch1Reg,
      AllocationStub.scratch2Reg,
      instanceSize,
      slowPath,
      initializeFields: true,
    );

    if (typeArgsField != null) {
      if (instr.hasTypeArguments) {
        _asm.str(
          typeArgumentsReg,
          _asm.fieldAddress(
            resultReg,
            objectLayout.getFieldOffset(typeArgsField),
          ),
        );
      } else {
        final typeArgs = getInstantiatorTypeArguments(cls, []);
        if (typeArgs != null) {
          _asm.loadConstant(
            typeArgumentsReg,
            ConstantValue(TypeArgumentsConstant(typeArgs)),
          );
          _asm.str(
            typeArgumentsReg,
            _asm.fieldAddress(
              resultReg,
              objectLayout.getFieldOffset(typeArgsField),
            ),
          );
        }
      }
    }

    // TODO: allocation profile; allocation probe points.

    _asm.bind(done);
  }

  @override
  void visitAllocateClosure(AllocateClosure instr) {
    final function = instr.function;
    final closureLayout = instr.closureLayout;
    final lengthAndFlags = vmOffsets.encodeClosureLengthAndFlags(
      closureLayout.length,
      hasDelayedTypeArgs: closureLayout.hasDelayedTypeArgs,
      hasInstantiatorTypeArgs: closureLayout.hasClassTypeArgs,
      hasFunctionTypeArgs: closureLayout.hasFunctionTypeArgs,
    );
    final instanceSize = roundUp(
      vmOffsets.Closure_elementsStartOffset +
          closureLayout.length * objectLayout.compressedWordSize,
      objectAlignment(wordSize),
    );

    final resultReg = AllocationStub.resultReg;
    assert(outputReg(instr) == resultReg);

    final done = Label();
    Label slowPath = addSlowPath(() {
      assert(stackFrame.maxArgumentsStackSlots >= 4);
      _asm.loadImmediate(tempReg, lengthAndFlags << smiShift);
      _asm.stp(
        nullReg, // Context.
        tempReg,
        RegOffsetAddress(stackPointerReg, 0),
      );
      _asm.loadFromPool(tempReg, function);
      _asm.stp(
        tempReg,
        nullReg, // Space for result.
        RegOffsetAddress(stackPointerReg, 2 * wordSize),
      );
      _callRuntime(RuntimeEntry.AllocateClosure, 3);
      _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 3 * wordSize));
      _asm.b(done);
    });

    _asm.loadImmediate(
      AllocationStub.tagsReg,
      vmOffsets.computeNewObjectTags(
        ClassId.ClosureCid,
        instanceSize,
        log2wordSize,
      ),
    );
    _asm.inlineAllocation(
      resultReg,
      AllocationStub.tagsReg,
      AllocationStub.scratch1Reg,
      AllocationStub.scratch2Reg,
      instanceSize,
      slowPath,
      initializeFields: true,
    );
    final fieldReg = AllocationStub.scratch1Reg;
    _asm.loadFromPool(fieldReg, function);
    _asm.str(
      fieldReg,
      _asm.fieldAddress(resultReg, vmOffsets.Closure_function_offset),
    );
    _asm.loadImmediate(fieldReg, lengthAndFlags << smiShift);
    _asm.str(
      fieldReg,
      _asm.fieldAddress(resultReg, vmOffsets.Closure_length_and_flags_offset),
    );
    _asm.str(ZR, _asm.fieldAddress(resultReg, vmOffsets.Closure_hash_offset));
    if (closureLayout.hasDelayedTypeArgs) {
      _asm.loadConstant(fieldReg, ConstantValue(UnsetTypeArgumentsConstant()));
      _asm.str(
        fieldReg,
        _asm.fieldAddress(
          resultReg,
          vmOffsets.Closure_elementsStartOffset +
              closureLayout.delayedTypeArgsIndex *
                  objectLayout.compressedWordSize,
        ),
      );
    }
    _asm.bind(done);
  }

  @override
  void visitAllocateContext(AllocateContext instr) {
    final instanceSize = roundUp(
      vmOffsets.Context_elementsStartOffset +
          instr.length * objectLayout.compressedWordSize,
      objectAlignment(wordSize),
    );
    final resultReg = AllocationStub.resultReg;
    assert(outputReg(instr) == resultReg);

    final done = Label();
    Label slowPath = addSlowPath(() {
      assert(stackFrame.maxArgumentsStackSlots >= 2);
      _asm.loadImmediate(tempReg, instr.length << smiShift);
      _asm.stp(
        tempReg,
        nullReg, // Space for result.
        RegOffsetAddress(stackPointerReg, 0),
      );
      _callRuntime(RuntimeEntry.AllocateContext, 1);
      _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 1 * wordSize));
      _asm.b(done);
    });

    _asm.loadImmediate(
      AllocationStub.tagsReg,
      vmOffsets.computeNewObjectTags(
        ClassId.ContextCid,
        instanceSize,
        log2wordSize,
      ),
    );
    _asm.inlineAllocation(
      resultReg,
      AllocationStub.tagsReg,
      AllocationStub.scratch1Reg,
      AllocationStub.scratch2Reg,
      instanceSize,
      slowPath,
      initializeFields: true,
    );
    final fieldReg = AllocationStub.scratch1Reg;
    _asm.loadImmediate(fieldReg, instr.length);
    _asm.str(
      fieldReg,
      _asm.fieldAddress(resultReg, vmOffsets.Context_num_variables_offset),
    );
    _asm.bind(done);
  }

  @override
  void visitAllocateArray(AllocateArray instr) {
    final arrayKind = instr.kind;
    final elemSize = arrayKind.elementSize(objectLayout);
    final headerSize = arrayKind.dataOffset(vmOffsets);
    final maxElements = arrayKind.maxNewSpaceElements(objectLayout);
    final classId = arrayKind.classId;
    final alignment = objectAlignment(wordSize);
    final tagsReg = temporaryReg(instr, 0);
    final scratch1Reg = temporaryReg(instr, 1);
    final scratch2Reg = temporaryReg(instr, 2);
    final instanceSizeReg = temporaryReg(instr, 3);
    final resultReg = outputReg(instr);
    final typeArgsReg = instr.hasTypeArguments ? inputReg(instr, 0) : nullReg;

    final lengthDef = instr.length;
    var lengthReg = invalidReg;
    var length = -1;
    var instanceSize = 0;
    if (lengthDef is Constant) {
      length = lengthDef.value.intValue;
      if (0 <= length && length <= maxElements) {
        instanceSize = roundUp(
          headerSize + (length << elemSize.log2sizeInBytes),
          alignment,
        );
      } else {
        lengthReg = tempReg;
        _asm.loadConstant(lengthReg, lengthDef.value);
      }
    } else {
      lengthReg = inputReg(instr, instr.hasTypeArguments ? 1 : 0);
    }

    final done = Label();
    Label slowPath = addSlowPath(() {
      if (lengthReg == invalidReg) {
        lengthReg = tempReg;
        _asm.loadConstant(lengthReg, (lengthDef as Constant).value);
      }
      switch (arrayKind) {
        case .fixedLengthList:
          assert(stackFrame.maxArgumentsStackSlots >= 3);
          _asm.stp(
            typeArgsReg, // Type arguments.
            lengthReg, // Array length.
            RegOffsetAddress(stackPointerReg, 0),
          );
          _asm.str(
            nullReg, // Space for result.
            RegOffsetAddress(stackPointerReg, 2 * wordSize),
          );
          _callRuntime(RuntimeEntry.AllocateArray, 2);
          _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 2 * wordSize));
          break;
        case .oneByteString:
          assert(stackFrame.maxArgumentsStackSlots >= 2);
          _asm.stp(
            lengthReg, // Array length.
            nullReg, // Space for result.
            RegOffsetAddress(stackPointerReg, 0),
          );
          _callRuntime(RuntimeEntry.AllocateOneByteString, 1);
          _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, wordSize));
          break;
        case .twoByteString:
          assert(stackFrame.maxArgumentsStackSlots >= 2);
          _asm.stp(
            lengthReg, // Array length.
            nullReg, // Space for result.
            RegOffsetAddress(stackPointerReg, 0),
          );
          _callRuntime(RuntimeEntry.AllocateTwoByteString, 1);
          _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, wordSize));
          break;
        case .int8List ||
            .uint8List ||
            .uint8ClampedList ||
            .int16List ||
            .uint16List ||
            .int32List ||
            .uint32List ||
            .int64List ||
            .uint64List ||
            .float32List ||
            .float64List ||
            .float32x4List ||
            .float64x2List ||
            .int32x4List:
          assert(stackFrame.maxArgumentsStackSlots >= 3);
          _asm.loadImmediate(scratch1Reg, classId.index << smiShift);
          _asm.stp(
            lengthReg, // Array length.
            scratch1Reg, // Class ID.
            RegOffsetAddress(stackPointerReg, 0),
          );
          _asm.str(
            nullReg, // Space for result.
            RegOffsetAddress(stackPointerReg, 2 * wordSize),
          );
          _callRuntime(RuntimeEntry.AllocateTypedData, 2);
          _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 2 * wordSize));
          break;
        case .record ||
            .int8ListView ||
            .uint8ListView ||
            .uint8ClampedListView ||
            .int16ListView ||
            .uint16ListView ||
            .int32ListView ||
            .uint32ListView ||
            .int64ListView ||
            .uint64ListView ||
            .float32ListView ||
            .float64ListView ||
            .float32x4ListView ||
            .float64x2ListView ||
            .int32x4ListView ||
            .int8ByteData ||
            .uint8ByteData ||
            .int16ByteData ||
            .uint16ByteData ||
            .int32ByteData ||
            .uint32ByteData ||
            .int64ByteData ||
            .uint64ByteData ||
            .float32ByteData ||
            .float64ByteData ||
            .float32x4ByteData ||
            .float64x2ByteData ||
            .int32x4ByteData:
          throw 'Unexpected array kind $arrayKind';
      }
      _asm.b(done);
    });

    _asm.loadImmediate(
      tagsReg,
      vmOffsets.computeNewObjectTags(classId, instanceSize, log2wordSize),
    );

    if (lengthReg == invalidReg) {
      _asm.inlineAllocation(
        resultReg,
        tagsReg,
        scratch1Reg,
        scratch2Reg,
        instanceSize,
        slowPath,
        initializeFields: true,
        initValueReg: (arrayKind == .fixedLengthList) ? nullReg : ZR,
      );

      _asm.loadImmediate(tempReg, length << smiShift);
      _asm.str(
        tempReg,
        _asm.fieldAddress(resultReg, arrayKind.lengthFieldOffset(vmOffsets)),
      );

      final dataFieldOffset = arrayKind.dataFieldOffset(vmOffsets);
      if (dataFieldOffset != null) {
        _asm.addImmediate(tempReg, resultReg, headerSize - heapObjectTag);
        _asm.str(tempReg, _asm.fieldAddress(resultReg, dataFieldOffset));
      }
    } else {
      // Make sure length is a Smi and between 0 and maxElements.
      _asm.branchIfNotSmi(lengthReg, slowPath);
      _asm.cmpImmediate(lengthReg, maxElements << smiShift);
      _asm.b(slowPath, .unsignedGreater);

      // Compute instance size.
      final shift = elemSize.log2sizeInBytes - smiShift;
      if (shift < 0) {
        _asm.lsr(instanceSizeReg, lengthReg, -shift);
      } else {
        _asm.lsl(instanceSizeReg, lengthReg, shift);
      }
      _asm.addImmediate(
        instanceSizeReg,
        instanceSizeReg,
        headerSize + alignment - 1,
      );
      _asm.andImmediate(instanceSizeReg, instanceSizeReg, ~(alignment - 1));

      // Combine tags and size.
      final log2alignment = log2objectAlignment(log2wordSize);
      _asm.cmpImmediate(
        instanceSizeReg,
        (1 << (vmOffsets.UntaggedObject_kSizeTagSize + log2alignment)),
      );
      _asm.lsl(
        tempReg,
        instanceSizeReg,
        vmOffsets.UntaggedObject_kSizeTagPos - log2alignment,
      );
      _asm.csel(tempReg, ZR, tempReg, .unsignedGreaterOrEqual);
      _asm.orr(tagsReg, tagsReg, tempReg);

      _asm.inlineArrayAllocation(
        resultReg,
        tagsReg,
        instanceSizeReg,
        scratch1Reg,
        scratch2Reg,
        slowPath,
        initializeFields: true,
        lengthFieldOffset: arrayKind.lengthFieldOffset(vmOffsets),
        dataFieldOffset: arrayKind.dataFieldOffset(vmOffsets),
        headerSize: headerSize,
        lengthReg: lengthReg,
        initValueReg: (arrayKind == .fixedLengthList) ? nullReg : ZR,
      );
    }
    if (instr.hasTypeArguments) {
      assert(arrayKind == .fixedLengthList);
      _asm.str(
        typeArgsReg,
        _asm.fieldAddress(resultReg, vmOffsets.Array_type_arguments_offset),
      );
    }
    _asm.bind(done);
  }

  @override
  void visitAllocateRecord(AllocateRecord instr) {
    final instanceSize = roundUp(
      vmOffsets.Record_elementsStartOffset +
          instr.type.numFields * objectLayout.compressedWordSize,
      objectAlignment(wordSize),
    );
    final resultReg = AllocationStub.resultReg;
    assert(outputReg(instr) == resultReg);

    final done = Label();
    Label slowPath = addSlowPath(() {
      assert(stackFrame.maxArgumentsStackSlots >= 2);
      _asm.loadFromPool(tempReg, instr.type.shape);
      _asm.stp(
        tempReg, // Record shape.
        nullReg, // Space for result.
        RegOffsetAddress(stackPointerReg, 0),
      );
      _callRuntime(RuntimeEntry.AllocateRecord, 1);
      _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 1 * wordSize));
      _asm.b(done);
    });

    _asm.loadImmediate(
      AllocationStub.tagsReg,
      vmOffsets.computeNewObjectTags(
        ClassId.RecordCid,
        instanceSize,
        log2wordSize,
      ),
    );
    _asm.inlineAllocation(
      resultReg,
      AllocationStub.tagsReg,
      AllocationStub.scratch1Reg,
      AllocationStub.scratch2Reg,
      instanceSize,
      slowPath,
      initializeFields: true,
    );
    final fieldReg = AllocationStub.scratch1Reg;
    _asm.loadFromPool(fieldReg, instr.type.shape);
    _asm.str(
      fieldReg,
      _asm.fieldAddress(resultReg, vmOffsets.Record_shape_offset),
    );
    _asm.bind(done);
  }

  @override
  void visitBoxInt(BoxInt instr) {
    var operandReg = inputReg(instr, 0);
    final tagsReg = temporaryReg(instr, 0);
    final scratch1Reg = temporaryReg(instr, 1);
    final scratch2Reg = temporaryReg(instr, 2);
    final resultReg = outputReg(instr);
    final done = Label();
    final instanceSize = vmOffsets.Mint_InstanceSize;

    Label slowPath = addSlowPath(() {
      _asm.str(
        operandReg,
        _asm.address(threadReg, vmOffsets.Thread_unboxed_runtime_arg_offset),
      );
      _asm.str(
        nullReg, // Space for result.
        RegOffsetAddress(stackPointerReg, 0),
      );
      _callRuntime(RuntimeEntry.BoxInt, 0);
      _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 0));
      _asm.b(done);
    });

    if (operandReg == resultReg) {
      _asm.mov(tempReg, operandReg);
      operandReg = tempReg;
    }

    _asm.adds(resultReg, operandReg, operandReg);
    _asm.b(done, .noOverflow);

    _asm.loadImmediate(
      tagsReg,
      vmOffsets.computeNewObjectTags(
        ClassId.MintCid,
        instanceSize,
        log2wordSize,
      ),
    );
    _asm.inlineAllocation(
      resultReg,
      tagsReg,
      scratch1Reg,
      scratch2Reg,
      instanceSize,
      slowPath,
      initializeFields: false,
    );
    _asm.str(
      operandReg,
      _asm.fieldAddress(resultReg, vmOffsets.Mint_value_offset),
    );
    _asm.bind(done);
  }

  @override
  void visitBoxDouble(BoxDouble instr) {
    final operandReg = inputFPReg(instr, 0);
    final tagsReg = temporaryReg(instr, 0);
    final scratch1Reg = temporaryReg(instr, 1);
    final scratch2Reg = temporaryReg(instr, 2);
    final resultReg = outputReg(instr);
    final done = Label();
    final instanceSize = vmOffsets.Double_InstanceSize;

    Label slowPath = addSlowPath(() {
      _asm.fstr(
        operandReg,
        _asm.address(threadReg, vmOffsets.Thread_unboxed_runtime_arg_offset),
      );
      _asm.str(
        nullReg, // Space for result.
        RegOffsetAddress(stackPointerReg, 0),
      );
      _callRuntime(RuntimeEntry.BoxDouble, 0);
      _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 0));
      _asm.b(done);
    });

    _asm.loadImmediate(
      tagsReg,
      vmOffsets.computeNewObjectTags(
        ClassId.DoubleCid,
        instanceSize,
        log2wordSize,
      ),
    );
    _asm.inlineAllocation(
      resultReg,
      tagsReg,
      scratch1Reg,
      scratch2Reg,
      instanceSize,
      slowPath,
      initializeFields: false,
    );
    _asm.fstr(
      operandReg,
      _asm.fieldAddress(resultReg, vmOffsets.Double_value_offset),
    );
    _asm.bind(done);
  }

  @override
  void visitBoxSimd(BoxSimd instr) {
    final operandReg = inputFPReg(instr, 0);
    final tagsReg = temporaryReg(instr, 0);
    final scratch1Reg = temporaryReg(instr, 1);
    final scratch2Reg = temporaryReg(instr, 2);
    final resultReg = outputReg(instr);
    final done = Label();
    final type = instr.type;
    final instanceSize = roundUp(
      type.unalignedInstanceSize(vmOffsets),
      objectAlignment(wordSize),
    );

    Label slowPath = addSlowPath(() {
      _asm.fstr(
        operandReg,
        _asm.address(
          threadReg,
          vmOffsets.Thread_unboxed_runtime_arg_offset,
          .simd128,
        ),
        .simd128,
      );
      _asm.str(
        nullReg, // Space for result.
        RegOffsetAddress(stackPointerReg, 0),
      );
      final runtimeEntry = switch (instr.type) {
        Float32x4Type() => RuntimeEntry.BoxFloat32x4,
        Float64x2Type() => RuntimeEntry.BoxFloat64x2,
        Int32x4Type() => RuntimeEntry.BoxInt32x4,
      };
      _callRuntime(runtimeEntry, 0);
      _asm.ldr(resultReg, RegOffsetAddress(stackPointerReg, 0));
      _asm.b(done);
    });

    _asm.loadImmediate(
      tagsReg,
      vmOffsets.computeNewObjectTags(type.classId, instanceSize, log2wordSize),
    );
    _asm.inlineAllocation(
      resultReg,
      tagsReg,
      scratch1Reg,
      scratch2Reg,
      instanceSize,
      slowPath,
      initializeFields: false,
    );
    _asm.fstr(
      operandReg,
      _asm.fieldAddress(resultReg, type.valueOffset(vmOffsets), .simd128),
      .simd128,
    );
    _asm.bind(done);
  }

  @override
  void visitUnboxInt(UnboxInt instr) {
    var operandReg = inputReg(instr, 0);
    final resultReg = outputReg(instr);
    final done = Label();

    if (operandReg == resultReg) {
      _asm.mov(tempReg, operandReg);
      operandReg = tempReg;
    }

    if (_canBeSmi(instr.operand)) {
      _asm.asr(resultReg, operandReg, smiShift);
      _asm.branchIfSmi(operandReg, done);
    }
    _asm.ldr(
      resultReg,
      _asm.fieldAddress(operandReg, vmOffsets.Mint_value_offset),
    );
    _asm.bind(done);
  }

  @override
  void visitUnboxDouble(UnboxDouble instr) {
    final operandReg = inputReg(instr, 0);
    final resultReg = outputFPReg(instr);
    _asm.fldr(
      resultReg,
      _asm.fieldAddress(operandReg, vmOffsets.Double_value_offset),
    );
  }

  @override
  void visitUnboxSimd(UnboxSimd instr) {
    final operandReg = inputReg(instr, 0);
    final resultReg = outputFPReg(instr);
    _asm.fldr(
      resultReg,
      _asm.fieldAddress(
        operandReg,
        instr.type.valueOffset(vmOffsets),
        .simd128,
      ),
      .simd128,
    );
  }

  void _emitConstLaneShuffle(
    FPRegister resultReg,
    FPRegister loReg,
    FPRegister hiReg,
    int mask,
  ) {
    final srcs = [loReg, loReg, hiReg, hiReg];
    final lanes = [mask & 3, (mask >> 2) & 3, (mask >> 4) & 3, (mask >> 6) & 3];
    // If resultReg does not alias either input, copying an input that already
    // has at least 2 lanes in their target positions saves instructions.
    if (resultReg != loReg && resultReg != hiReg) {
      var loMatches = 0;
      var hiMatches = 0;
      for (var i = 0; i < 4; ++i) {
        if (lanes[i] == i) {
          if (srcs[i] == loReg) ++loMatches;
          if (srcs[i] == hiReg) ++hiMatches;
        }
      }
      if (loMatches >= 2 || hiMatches >= 2) {
        final copyReg = loMatches >= hiMatches ? loReg : hiReg;
        _asm.vmov(resultReg, copyReg);
        for (var i = 0; i < 4; ++i) {
          if (srcs[i] != copyReg || lanes[i] != i) {
            _asm.ins(
              VectorElement(resultReg, i, .s32),
              VectorElement(srcs[i], lanes[i], .s32),
            );
          }
        }
        return;
      }
      for (var i = 0; i < 4; ++i) {
        _asm.ins(
          VectorElement(resultReg, i, .s32),
          VectorElement(srcs[i], lanes[i], .s32),
        );
      }
      return;
    }

    // resultReg aliases at least one input. Check whether writing a lane of
    // resultReg would clobber a lane that a later instruction needs to read.
    bool isInPlace(int i) => srcs[i] == resultReg && lanes[i] == i;
    var needsTemp = false;
    for (var i = 0; i < 4 && !needsTemp; ++i) {
      if (!isInPlace(i)) {
        for (var j = i + 1; j < 4; ++j) {
          if (!isInPlace(j) && srcs[j] == resultReg && lanes[j] == i) {
            needsTemp = true;
            break;
          }
        }
      }
    }
    if (needsTemp) {
      _asm.vmov(fpTempReg, resultReg);
    }
    for (var i = 0; i < 4; ++i) {
      if (!isInPlace(i)) {
        final srcReg = (needsTemp && srcs[i] == resultReg)
            ? fpTempReg
            : srcs[i];
        _asm.ins(
          VectorElement(resultReg, i, .s32),
          VectorElement(srcReg, lanes[i], .s32),
        );
      }
    }
  }

  void _buildDynamicShuffleTableIndices(
    FPRegister dst,
    Register maskReg,
    Register scratch1,
    Register scratch2,
  ) {
    _asm.loadImmediate(scratch1, 0x04040404);
    _asm.loadImmediate(scratch2, 0x03020100);
    for (var i = 0; i < 4; ++i) {
      _asm.ubfx(tempReg, maskReg, i * 2, 2);
      _asm.madd(tempReg, tempReg, scratch1, scratch2, .s32);
      _asm.ins(VectorElement(dst, i, .s32), tempReg);
    }
  }

  @override
  void visitSimdOp(SimdOp instr) {
    switch (instr.op) {
      case .float32x4Factory:
        final resultReg = outputFPReg(instr);
        var converted = false;
        for (var i = 0; i < 4; ++i) {
          final operandReg = inputFPReg(instr, i);
          if (operandReg == resultReg) {
            if (!converted) {
              _asm.fcvt(fpTempReg, operandReg, .s64, .s32);
              converted = true;
            }
            _asm.ins(
              VectorElement(resultReg, i, .s32),
              VectorElement(fpTempReg, 0, .s32),
            );
          }
        }
        for (var i = 0; i < 4; ++i) {
          final operandReg = inputFPReg(instr, i);
          if (operandReg != resultReg) {
            _asm.fcvt(fpTempReg, operandReg, .s64, .s32);
            _asm.ins(
              VectorElement(resultReg, i, .s32),
              VectorElement(fpTempReg, 0, .s32),
            );
          }
        }
      case .float32x4Zero || .float64x2Zero:
        final resultReg = outputFPReg(instr);
        _asm.veor(resultReg, resultReg, resultReg);
      case .float32x4Splat:
        final resultReg = outputFPReg(instr);
        final operandReg = inputFPReg(instr, 0);
        _asm.fcvt(fpTempReg, operandReg, .s64, .s32);
        _asm.dup(resultReg, VectorElement(fpTempReg, 0, .s32));
      case .float32x4FromInt32x4Bits || .int32x4FromFloat32x4Bits:
        final resultReg = outputFPReg(instr);
        final operandReg = inputFPReg(instr, 0);
        if (resultReg != operandReg) {
          _asm.vmov(resultReg, operandReg);
        }
      case .float32x4FromFloat64x2:
        final resultReg = outputFPReg(instr);
        final operandReg = inputFPReg(instr, 0);
        // Convert lane 1 first into fpTempReg before writing resultReg,
        // so operandReg == resultReg works without clobbering lane 1.
        _asm.ins(
          VectorElement(fpTempReg, 0, .s64),
          VectorElement(operandReg, 1, .s64),
        );
        _asm.fcvt(fpTempReg, fpTempReg, .s64, .s32);
        // Scalar fcvt writes lane 0 and zeroes bits 32..127 (z=0.0, w=0.0).
        _asm.fcvt(resultReg, operandReg, .s64, .s32);
        _asm.ins(
          VectorElement(resultReg, 1, .s32),
          VectorElement(fpTempReg, 0, .s32),
        );
      case .float32x4Add:
        _asm.vfadd(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4Sub:
        _asm.vfsub(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4Mul:
        _asm.vfmul(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4Div:
        _asm.vfdiv(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4Negate:
        _asm.vfneg(outputFPReg(instr), inputFPReg(instr, 0), .s32);
      case .float32x4Abs:
        _asm.vfabs(outputFPReg(instr), inputFPReg(instr, 0), .s32);
      case .float32x4Sqrt:
        _asm.vfsqrt(outputFPReg(instr), inputFPReg(instr, 0), .s32);
      case .float32x4Reciprocal:
        final resultReg = outputFPReg(instr);
        final operandReg = inputFPReg(instr, 0);
        final temp = tempFPReg(instr, 0);
        // Compute estimate in temp so operandReg stays intact when resultReg == operandReg.
        _asm.vfrecpe(temp, operandReg, .s32);
        // 2 Newton-Raphson steps.
        _asm.vfrecps(fpTempReg, operandReg, temp, .s32);
        _asm.vfmul(temp, temp, fpTempReg, .s32);
        _asm.vfrecps(fpTempReg, operandReg, temp, .s32);
        _asm.vfmul(resultReg, temp, fpTempReg, .s32);
      case .float32x4ReciprocalSqrt:
        final resultReg = outputFPReg(instr);
        final operandReg = inputFPReg(instr, 0);
        final temp = tempFPReg(instr, 0);
        // Compute estimate in temp so operandReg stays intact when resultReg == operandReg.
        _asm.vfrsqrte(temp, operandReg, .s32);
        // 2 Newton-Raphson steps: x_{n+1} = x_n * (3 - a * x_n^2) / 2.
        _asm.vfmul(fpTempReg, temp, temp, .s32);
        _asm.vfrsqrts(fpTempReg, operandReg, fpTempReg, .s32);
        _asm.vfmul(temp, temp, fpTempReg, .s32);
        _asm.vfmul(fpTempReg, temp, temp, .s32);
        _asm.vfrsqrts(fpTempReg, operandReg, fpTempReg, .s32);
        _asm.vfmul(resultReg, temp, fpTempReg, .s32);
      case .float32x4Scale:
        final resultReg = outputFPReg(instr);
        final leftReg = inputFPReg(instr, 0);
        final rightReg = inputFPReg(instr, 1);
        _asm.fcvt(fpTempReg, rightReg, .s64, .s32);
        _asm.dup(fpTempReg, VectorElement(fpTempReg, 0, .s32));
        _asm.vfmul(resultReg, leftReg, fpTempReg, .s32);
      case .float32x4Min:
        _asm.vfmin(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4Max:
        _asm.vfmax(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4Equal:
        _asm.vfcmeq(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4NotEqual:
        final resultReg = outputFPReg(instr);
        _asm.vfcmeq(
          resultReg,
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
        _asm.vnot(resultReg, resultReg);
      case .float32x4GreaterThan:
        _asm.vfcmgt(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4GreaterThanOrEqual:
        _asm.vfcmge(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .float32x4LessThan:
        _asm.vfcmgt(
          outputFPReg(instr),
          inputFPReg(instr, 1),
          inputFPReg(instr, 0),
          .s32,
        );
      case .float32x4LessThanOrEqual:
        _asm.vfcmge(
          outputFPReg(instr),
          inputFPReg(instr, 1),
          inputFPReg(instr, 0),
          .s32,
        );
      case .float32x4GetX || .float32x4GetY || .float32x4GetZ || .float32x4GetW:
        final resultReg = outputFPReg(instr);
        final operandReg = inputFPReg(instr, 0);
        final index = instr.op.laneIndex;
        if (index == 0) {
          _asm.fcvt(resultReg, operandReg, .s32, .s64);
        } else {
          _asm.ins(
            VectorElement(resultReg, 0, .s32),
            VectorElement(operandReg, index, .s32),
          );
          _asm.fcvt(resultReg, resultReg, .s32, .s64);
        }
      case .float32x4GetSignMask || .int32x4GetSignMask:
        final resultReg = outputReg(instr);
        final operandReg = inputFPReg(instr, 0);
        // Extract sign bits of lanes 0 and 1 (bits 31 and 63 of d[0]).
        _asm.umov(resultReg, VectorElement(operandReg, 0, .s64));
        _asm.and(resultReg, resultReg, Immediate(0x80000000_80000000));
        _asm.orr(resultReg, resultReg, ShiftedRegOperand(resultReg, .LSR, 31));
        _asm.ubfx(resultReg, resultReg, 31, 2);
        // Extract sign bits of lanes 2 and 3 (bits 31 and 63 of d[1]).
        _asm.umov(tempReg, VectorElement(operandReg, 1, .s64));
        _asm.and(tempReg, tempReg, Immediate(0x80000000_80000000));
        _asm.orr(tempReg, tempReg, ShiftedRegOperand(tempReg, .LSR, 31));
        _asm.ubfx(tempReg, tempReg, 31, 2);
        _asm.orr(resultReg, resultReg, ShiftedRegOperand(tempReg, .LSL, 2));
      case .float32x4WithX ||
          .float32x4WithY ||
          .float32x4WithZ ||
          .float32x4WithW:
        final resultReg = outputFPReg(instr);
        final valueReg = inputFPReg(instr, 0);
        final laneReg = inputFPReg(instr, 1);
        final index = instr.op.laneIndex;
        // Convert laneReg first so resultReg == laneReg is preserved.
        _asm.fcvt(fpTempReg, laneReg, .s64, .s32);
        if (resultReg != valueReg) {
          _asm.vmov(resultReg, valueReg);
        }
        _asm.ins(
          VectorElement(resultReg, index, .s32),
          VectorElement(fpTempReg, 0, .s32),
        );
      case .float32x4Shuffle || .int32x4Shuffle:
        final resultReg = outputFPReg(instr);
        final valueReg = inputFPReg(instr, 0);
        final mask = instr.constantShuffleMask;
        if (mask != null) {
          switch (mask) {
            case 0x00: // xxxx
              _asm.dup(resultReg, VectorElement(valueReg, 0, .s32));
            case 0x55: // yyyy
              _asm.dup(resultReg, VectorElement(valueReg, 1, .s32));
            case 0xAA: // zzzz
              _asm.dup(resultReg, VectorElement(valueReg, 2, .s32));
            case 0xFF: // wwww
              _asm.dup(resultReg, VectorElement(valueReg, 3, .s32));
            case 0xE4: // xyzw
              if (resultReg != valueReg) {
                _asm.vmov(resultReg, valueReg);
              }
            case 0xB1: // yxwz
              _asm.vrev64(resultReg, valueReg, .s32);
            case 0x39: // yzwx
              _asm.vext(resultReg, valueReg, valueReg, 4);
            case 0x4E: // zwxy
              _asm.vext(resultReg, valueReg, valueReg, 8);
            case 0x93: // wxyz
              _asm.vext(resultReg, valueReg, valueReg, 12);
            default:
              _emitConstLaneShuffle(resultReg, valueReg, valueReg, mask);
          }
        } else {
          _buildDynamicShuffleTableIndices(
            fpTempReg,
            inputReg(instr, 1),
            temporaryReg(instr, 0),
            temporaryReg(instr, 1),
          );
          _asm.vtbl1(resultReg, valueReg, fpTempReg);
        }
      case .float32x4ShuffleMix || .int32x4ShuffleMix:
        final resultReg = outputFPReg(instr);
        final leftReg = inputFPReg(instr, 0);
        final rightReg = inputFPReg(instr, 1);
        final mask = instr.constantShuffleMask;
        if (mask != null) {
          switch (mask) {
            case 0x4E: // zwxy
              _asm.vext(resultReg, leftReg, rightReg, 8);
            case 0xE4: // xyzw
              if (resultReg == rightReg) {
                if (resultReg != leftReg) {
                  _asm.ins(
                    VectorElement(resultReg, 0, .s64),
                    VectorElement(leftReg, 0, .s64),
                  );
                }
              } else {
                if (resultReg != leftReg) {
                  _asm.vmov(resultReg, leftReg);
                }
                _asm.ins(
                  VectorElement(resultReg, 1, .s64),
                  VectorElement(rightReg, 1, .s64),
                );
              }
            default:
              _emitConstLaneShuffle(resultReg, leftReg, rightReg, mask);
          }
        } else {
          final indicesReg = tempFPReg(instr, 2);
          _buildDynamicShuffleTableIndices(
            indicesReg,
            inputReg(instr, 2),
            temporaryReg(instr, 0),
            temporaryReg(instr, 1),
          );
          // Read rightReg first so resultReg == rightReg is preserved.
          _asm.vtbl1(fpTempReg, rightReg, indicesReg);
          _asm.vtbl1(resultReg, leftReg, indicesReg);
          _asm.ins(
            VectorElement(resultReg, 1, .s64),
            VectorElement(fpTempReg, 1, .s64),
          );
        }
      case .float64x2Factory:
        final resultReg = outputFPReg(instr);
        // No need to insert operand 0 if it is allocated to the same register.
        if (inputFPReg(instr, 1) == resultReg) {
          _asm.ins(
            VectorElement(resultReg, 1, .s64),
            VectorElement(resultReg, 0, .s64),
          );
        }
        for (var i = 0; i < 2; ++i) {
          final operandReg = inputFPReg(instr, i);
          if (operandReg != resultReg) {
            _asm.ins(
              VectorElement(resultReg, i, .s64),
              VectorElement(operandReg, 0, .s64),
            );
          }
        }
      case .float64x2Splat:
        _asm.dup(
          outputFPReg(instr),
          VectorElement(inputFPReg(instr, 0), 0, .s64),
        );
      case .float64x2FromFloat32x4:
        final resultReg = outputFPReg(instr);
        final operandReg = inputFPReg(instr, 0);
        // Convert lane 1 first into fpTempReg before writing resultReg,
        // so operandReg == resultReg works without clobbering lane 1.
        _asm.ins(
          VectorElement(fpTempReg, 0, .s32),
          VectorElement(operandReg, 1, .s32),
        );
        _asm.fcvt(fpTempReg, fpTempReg, .s32, .s64);
        _asm.fcvt(resultReg, operandReg, .s32, .s64);
        _asm.ins(
          VectorElement(resultReg, 1, .s64),
          VectorElement(fpTempReg, 0, .s64),
        );
      case .float64x2Add:
        _asm.vfadd(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s64,
        );
      case .float64x2Sub:
        _asm.vfsub(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s64,
        );
      case .float64x2Mul:
        _asm.vfmul(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s64,
        );
      case .float64x2Div:
        _asm.vfdiv(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s64,
        );
      case .float64x2Negate:
        _asm.vfneg(outputFPReg(instr), inputFPReg(instr, 0), .s64);
      case .float64x2Abs:
        _asm.vfabs(outputFPReg(instr), inputFPReg(instr, 0), .s64);
      case .float64x2Sqrt:
        _asm.vfsqrt(outputFPReg(instr), inputFPReg(instr, 0), .s64);
      case .float64x2Scale:
        final resultReg = outputFPReg(instr);
        final leftReg = inputFPReg(instr, 0);
        final rightReg = inputFPReg(instr, 1);
        _asm.dup(fpTempReg, VectorElement(rightReg, 0, .s64));
        _asm.vfmul(resultReg, leftReg, fpTempReg, .s64);
      case .float64x2Min:
        _asm.vfmin(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s64,
        );
      case .float64x2Max:
        _asm.vfmax(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s64,
        );
      case .float64x2GetX || .float64x2GetY:
        final resultReg = outputFPReg(instr);
        final operandReg = inputFPReg(instr, 0);
        final index = instr.op.laneIndex;
        if (index != 0 || resultReg != operandReg) {
          _asm.ins(
            VectorElement(resultReg, 0, .s64),
            VectorElement(operandReg, index, .s64),
          );
        }
      case .float64x2GetSignMask:
        final resultReg = outputReg(instr);
        final operandReg = inputFPReg(instr, 0);
        _asm.umov(resultReg, VectorElement(operandReg, 0, .s64));
        _asm.lsr(resultReg, resultReg, 63);
        _asm.umov(tempReg, VectorElement(operandReg, 1, .s64));
        _asm.lsr(tempReg, tempReg, 63);
        _asm.orr(resultReg, resultReg, ShiftedRegOperand(tempReg, .LSL, 1));
      case .float64x2WithX || .float64x2WithY:
        final resultReg = outputFPReg(instr);
        final valueReg = inputFPReg(instr, 0);
        final laneReg = inputFPReg(instr, 1);
        final index = instr.op.laneIndex;
        if (resultReg == valueReg) {
          if (index != 0 || resultReg != laneReg) {
            _asm.ins(
              VectorElement(resultReg, index, .s64),
              VectorElement(laneReg, 0, .s64),
            );
          }
        } else if (resultReg == laneReg) {
          if (index == 0) {
            _asm.ins(
              VectorElement(resultReg, 1, .s64),
              VectorElement(valueReg, 1, .s64),
            );
          } else {
            _asm.ins(
              VectorElement(resultReg, 1, .s64),
              VectorElement(resultReg, 0, .s64),
            );
            _asm.ins(
              VectorElement(resultReg, 0, .s64),
              VectorElement(valueReg, 0, .s64),
            );
          }
        } else {
          _asm.vmov(resultReg, valueReg);
          _asm.ins(
            VectorElement(resultReg, index, .s64),
            VectorElement(laneReg, 0, .s64),
          );
        }
      case .int32x4Factory:
        final resultReg = outputFPReg(instr);
        for (var i = 0; i < 4; ++i) {
          _asm.ins(VectorElement(resultReg, i, .s32), inputReg(instr, i));
        }
      case .int32x4BoolFactory:
        final resultReg = outputFPReg(instr);
        final boolValueBit = boolValueBitPosition(log2wordSize);
        for (var i = 0; i < 4; ++i) {
          // boolValueBit is 0 for true and 1 for false -> subtracting 1 gives -1 / 0.
          _asm.ubfx(tempReg, inputReg(instr, i), boolValueBit, 1);
          _asm.sub(tempReg, tempReg, Immediate(1));
          _asm.ins(VectorElement(resultReg, i, .s32), tempReg);
        }
      case .int32x4Splat:
        _asm.dup(outputFPReg(instr), inputReg(instr, 0), elemSz: .s32);
      case .int32x4Add:
        _asm.vadd(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .int32x4Sub:
        _asm.vsub(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .int32x4Mul:
        _asm.vmul(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .int32x4BitAnd:
        _asm.vand(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
        );
      case .int32x4BitOr:
        _asm.vorr(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
        );
      case .int32x4BitXor:
        _asm.veor(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
        );
      case .int32x4AndNot:
        _asm.vbic(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
        );
      case .int32x4Not:
        _asm.vnot(outputFPReg(instr), inputFPReg(instr, 0));
      case .int32x4Negate:
        _asm.vneg(outputFPReg(instr), inputFPReg(instr, 0), .s32);
      case .int32x4Abs:
        _asm.vabs(outputFPReg(instr), inputFPReg(instr, 0), .s32);
      case .int32x4Shl || .int32x4ShrS || .int32x4ShrU:
        final resultReg = outputFPReg(instr);
        final valueReg = inputFPReg(instr, 0);
        final count = instr.constantShiftCount;
        if (count != null) {
          if (count == 0) {
            if (resultReg != valueReg) {
              _asm.vmov(resultReg, valueReg);
            }
          } else {
            switch (instr.op) {
              case .int32x4Shl:
                _asm.vshl(resultReg, valueReg, count, .s32);
              case .int32x4ShrS:
                _asm.vsshr(resultReg, valueReg, count, .s32);
              case .int32x4ShrU:
                _asm.vushr(resultReg, valueReg, count, .s32);
              default:
                throw 'Unexpected shift op ${instr.op}';
            }
          }
        } else {
          final shiftReg = inputReg(instr, 1);
          _asm.and(tempReg, shiftReg, Immediate(31));
          if (instr.op != .int32x4Shl) {
            // SSHL and USHL shift right when the per-lane count is negative.
            _asm.neg(tempReg, tempReg);
          }
          _asm.dup(fpTempReg, tempReg, elemSz: .s32);
          if (instr.op == .int32x4ShrU) {
            _asm.vushl(resultReg, valueReg, fpTempReg, .s32);
          } else {
            _asm.vsshl(resultReg, valueReg, fpTempReg, .s32);
          }
        }
      case .int32x4Min:
        _asm.vsmin(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .int32x4Max:
        _asm.vsmax(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .int32x4Equal:
        _asm.vcmeq(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .int32x4NotEqual:
        final resultReg = outputFPReg(instr);
        _asm.vcmeq(resultReg, inputFPReg(instr, 0), inputFPReg(instr, 1), .s32);
        _asm.vnot(resultReg, resultReg);
      case .int32x4GreaterThan:
        _asm.vcmgt(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .int32x4GreaterThanOrEqual:
        _asm.vcmge(
          outputFPReg(instr),
          inputFPReg(instr, 0),
          inputFPReg(instr, 1),
          .s32,
        );
      case .int32x4LessThan:
        _asm.vcmgt(
          outputFPReg(instr),
          inputFPReg(instr, 1),
          inputFPReg(instr, 0),
          .s32,
        );
      case .int32x4LessThanOrEqual:
        _asm.vcmge(
          outputFPReg(instr),
          inputFPReg(instr, 1),
          inputFPReg(instr, 0),
          .s32,
        );
      case .int32x4GetX || .int32x4GetY || .int32x4GetZ || .int32x4GetW:
        final resultReg = outputReg(instr);
        _asm.smov(
          resultReg,
          VectorElement(inputFPReg(instr, 0), instr.op.laneIndex, .s32),
        );
      case .int32x4GetFlagX ||
          .int32x4GetFlagY ||
          .int32x4GetFlagZ ||
          .int32x4GetFlagW:
        final resultReg = outputReg(instr);
        _asm.umov(
          resultReg,
          VectorElement(inputFPReg(instr, 0), instr.op.laneIndex, .s32),
        );
        _asm.tst(resultReg, resultReg);
        _asm.loadConstant(resultReg, ConstantValue.fromBool(true));
        _asm.loadConstant(tempReg, ConstantValue.fromBool(false));
        _asm.csel(resultReg, tempReg, resultReg, .equal);
      case .int32x4AnyTrue:
        final resultReg = outputReg(instr);
        final operandReg = inputFPReg(instr, 0);
        _asm.vumaxp(fpTempReg, operandReg, operandReg, .s32);
        _asm.umov(resultReg, VectorElement(fpTempReg, 0, .s64));
        _asm.tst(resultReg, resultReg);
        _asm.loadConstant(resultReg, ConstantValue.fromBool(true));
        _asm.loadConstant(tempReg, ConstantValue.fromBool(false));
        _asm.csel(resultReg, tempReg, resultReg, .equal);
      case .int32x4AllTrue:
        final resultReg = outputReg(instr);
        final operandReg = inputFPReg(instr, 0);
        _asm.vuminv(fpTempReg, operandReg, .s32);
        _asm.umov(resultReg, VectorElement(fpTempReg, 0, .s32));
        _asm.tst(resultReg, resultReg);
        _asm.loadConstant(resultReg, ConstantValue.fromBool(true));
        _asm.loadConstant(tempReg, ConstantValue.fromBool(false));
        _asm.csel(resultReg, tempReg, resultReg, .equal);
      case .int32x4WithX || .int32x4WithY || .int32x4WithZ || .int32x4WithW:
        final resultReg = outputFPReg(instr);
        final valueReg = inputFPReg(instr, 0);
        final laneReg = inputReg(instr, 1);
        if (resultReg != valueReg) {
          _asm.vmov(resultReg, valueReg);
        }
        _asm.ins(VectorElement(resultReg, instr.op.laneIndex, .s32), laneReg);
      case .int32x4WithFlagX ||
          .int32x4WithFlagY ||
          .int32x4WithFlagZ ||
          .int32x4WithFlagW:
        final resultReg = outputFPReg(instr);
        final valueReg = inputFPReg(instr, 0);
        final flagReg = inputReg(instr, 1);
        if (resultReg != valueReg) {
          _asm.vmov(resultReg, valueReg);
        }
        _asm.ubfx(tempReg, flagReg, boolValueBitPosition(log2wordSize), 1);
        _asm.sub(tempReg, tempReg, Immediate(1));
        _asm.ins(VectorElement(resultReg, instr.op.laneIndex, .s32), tempReg);
      case .int32x4Select:
        final resultReg = outputFPReg(instr);
        final maskReg = inputFPReg(instr, 0);
        final trueValReg = inputFPReg(instr, 1);
        final falseValReg = inputFPReg(instr, 2);
        final temp = tempFPReg(instr, 0);
        // Compute both halves into temps so any input aliasing resultReg is safe.
        _asm.vand(temp, maskReg, trueValReg);
        _asm.vbic(fpTempReg, falseValReg, maskReg);
        _asm.vorr(resultReg, temp, fpTempReg);
    }
  }

  @override
  void visitBinaryIntOp(BinaryIntOp instr) {
    final leftReg = inputReg(instr, 0);
    final right = instr.right;
    final resultReg = outputReg(instr);
    switch (instr.op) {
      case .add:
      case .sub:
        final (rightOperand, negated) = _generateAddSubRightOperand(
          instr,
          right,
          isUnboxed: true,
        );
        if ((instr.op == .sub) == negated) {
          _asm.add(resultReg, leftReg, rightOperand);
        } else {
          _asm.sub(resultReg, leftReg, rightOperand);
        }
        break;
      case .mul:
        Register rightReg;
        if (right is Constant) {
          rightReg = tempReg;
          _asm.loadConstant(rightReg, right.value);
        } else {
          rightReg = inputReg(instr, 1);
        }
        _asm.mul(resultReg, leftReg, rightReg);
        break;
      case .truncatingDiv:
      case .mod:
      case .rem:
        final rightReg = inputReg(instr, 1);
        if (instr.right.canBeZero) {
          final Label slowPath = addSlowPath(() {
            assert(stackFrame.maxArgumentsStackSlots >= 1);
            _asm.str(
              nullReg, // Space for result.
              RegOffsetAddress(stackPointerReg, 0),
            );
            _callRuntime(RuntimeEntry.IntegerDivisionByZeroException, 0);
            _asm.breakpoint();
          });
          _asm.cbz(rightReg, slowPath);
        }
        switch (instr.op) {
          case .truncatingDiv:
            // TODO: convert division by constant to multiplication.
            _asm.sdiv(resultReg, leftReg, rightReg);
          case .rem:
            _asm.sdiv(tempReg, leftReg, rightReg);
            _asm.msub(resultReg, tempReg, rightReg, leftReg);
          case .mod:
            final scratch1Reg = (resultReg == rightReg)
                ? temporaryReg(instr, 0)
                : resultReg;
            _asm.sdiv(tempReg, leftReg, rightReg);
            _asm.msub(scratch1Reg, tempReg, rightReg, leftReg);
            final done = Label();
            final Label slowPath = addSlowPath(() {
              _asm.cmp(rightReg, ZR);
              _asm.cneg(tempReg, rightReg, .less);
              _asm.add(resultReg, scratch1Reg, tempReg);
              _asm.b(done);
            });
            _asm.tbnz(scratch1Reg, 63, slowPath);
            if (scratch1Reg != resultReg) {
              _asm.mov(resultReg, scratch1Reg);
            }
            _asm.bind(done);
          default:
            throw "Unexpected division op ${instr.op}";
        }
        break;
      case .bitOr:
      case .bitAnd:
      case .bitXor:
        final rightOperand = _generateLogicalRightOperand(instr, right);
        switch (instr.op) {
          case .bitOr:
            _asm.orr(resultReg, leftReg, rightOperand);
            break;
          case .bitAnd:
            _asm.and(resultReg, leftReg, rightOperand);
            break;
          case .bitXor:
            _asm.eor(resultReg, leftReg, rightOperand);
            break;
          default:
            throw "Unexpected logical op ${instr.op}";
        }
        break;
      case .shiftLeft:
      case .shiftRight:
      case .unsignedShiftRight:
        final done = Label();
        late final Label slowPath = addSlowPath(() {
          final bool canBeNegative = right.canBeNegative;
          Register rightReg;
          if (right is Constant) {
            assert(canBeNegative);
            _asm.loadImmediate(tempReg, right.value.intValue);
            rightReg = tempReg;
          } else {
            rightReg = inputReg(instr, 1);
            final isNegative = Label();
            if (canBeNegative) {
              _asm.tbnz(rightReg, 63, isNegative);
            }
            if (instr.op == .shiftRight) {
              _asm.asr(resultReg, leftReg, 63);
            } else {
              _asm.mov(resultReg, ZR);
            }
            _asm.b(done);
            _asm.bind(isNegative);
          }
          if (canBeNegative) {
            _asm.str(
              rightReg,
              _asm.address(
                threadReg,
                vmOffsets.Thread_unboxed_runtime_arg_offset,
              ),
            );
            assert(stackFrame.maxArgumentsStackSlots >= 1);
            _asm.str(
              nullReg, // Space for result.
              RegOffsetAddress(stackPointerReg, 0),
            );
            _callRuntime(RuntimeEntry.ArgumentErrorUnboxedInt64, 0);
            _asm.breakpoint();
          }
        });
        if (right is Constant) {
          final shift = right.value.intValue;
          if (shift < 0) {
            _asm.b(slowPath);
          } else if (shift > 0 && shift < 64) {
            switch (instr.op) {
              case .shiftLeft:
                _asm.lsl(resultReg, leftReg, shift);
                break;
              case .shiftRight:
                _asm.asr(resultReg, leftReg, shift);
                break;
              case .unsignedShiftRight:
                _asm.lsr(resultReg, leftReg, shift);
                break;
              default:
                throw "Unexpected shift op ${instr.op}";
            }
          } else {
            // Guaranteed by simplification pass.
            throw 'Unexpected shift amount $shift';
          }
        } else {
          final rightReg = inputReg(instr, 1);
          _asm.cmp(rightReg, Immediate(63));
          _asm.b(slowPath, .unsignedGreater);
          switch (instr.op) {
            case .shiftLeft:
              _asm.lslv(resultReg, leftReg, rightReg);
              break;
            case .shiftRight:
              _asm.asrv(resultReg, leftReg, rightReg);
              break;
            case .unsignedShiftRight:
              _asm.lsrv(resultReg, leftReg, rightReg);
              break;
            default:
              throw "Unexpected shift op ${instr.op}";
          }
        }
        _asm.bind(done);
        break;
    }
  }

  void _generateIntHash(
    Register resultReg,
    Register operandReg,
    Register scratch1,
    Register scratch2,
  ) {
    _asm.loadImmediate(scratch1, 0x2d51);
    _asm.mul(scratch2, operandReg, scratch1);
    _asm.umulh(resultReg, operandReg, scratch1);
    _asm.eor(resultReg, resultReg, scratch2);
    _asm.eor(resultReg, resultReg, ShiftedRegOperand(resultReg, .LSR, 32));
    _asm.ubfm(resultReg, resultReg, 63, 29);
  }

  @override
  void visitUnaryIntOp(UnaryIntOp instr) {
    final operandReg = inputReg(instr, 0);
    switch (instr.op) {
      case .neg:
        _asm.neg(outputReg(instr), operandReg);
      case .bitNot:
        _asm.mvn(outputReg(instr), operandReg);
      case .toDouble:
        _asm.scvtf(outputFPReg(instr), operandReg);
      case .hash:
        final scratch = temporaryReg(instr, 0);
        final resultReg = outputReg(instr);
        _generateIntHash(resultReg, operandReg, scratch, tempReg);
      case .bitLength:
        final resultReg = outputReg(instr);
        // XOR with sign bit to complement bits if value is negative.
        _asm.eor(
          resultReg,
          operandReg,
          ShiftedRegOperand(operandReg, .ASR, 63),
        );
        _asm.clz(resultReg, resultReg);
        _asm.loadImmediate(tempReg, 64);
        _asm.sub(resultReg, tempReg, resultReg);
      case .abs:
        _asm.cmp(operandReg, ZR);
        _asm.cneg(outputReg(instr), operandReg, .less);
      case .sign:
        // tmp = x < 0 ? -1 : 0
        _asm.asr(tempReg, operandReg, 63);
        _asm.cmp(operandReg, ZR);
        // result = x > 0 ? tmp + 1 : tmp
        _asm.cinc(outputReg(instr), tempReg, .greater);
    }
  }

  @override
  void visitBinaryDoubleOp(BinaryDoubleOp instr) {
    final leftReg = inputFPReg(instr, 0);
    final rightReg = inputFPReg(instr, 1);
    switch (instr.op) {
      case .add:
        _asm.fadd(outputFPReg(instr), leftReg, rightReg);
      case .sub:
        _asm.fsub(outputFPReg(instr), leftReg, rightReg);
      case .mul:
        _asm.fmul(outputFPReg(instr), leftReg, rightReg);
      case .div:
        _asm.fdiv(outputFPReg(instr), leftReg, rightReg);
      case .pow:
        final done = Label();
        final callPow = Label();
        // pow(x, 0.0) == 1.0
        final rightIsZero = addSlowPath(() {
          _asm.loadDoubleImmediate(outputFPReg(instr), 1.0);
          _asm.b(done);
        });
        _asm.fcmp(rightReg, Immediate(0));
        _asm.b(rightIsZero, .equal);
        // pow(x, 1.0) == x
        assert(outputFPReg(instr) == leftReg);
        _asm.loadDoubleImmediate(fpTempReg, 1.0);
        _asm.fcmp(rightReg, fpTempReg);
        _asm.b(done, .equal);
        // pow(1.0, x) == 1.0
        _asm.fcmp(leftReg, fpTempReg);
        _asm.b(done, .equal);
        // pow(x, 2.0) == x*x
        final rightIsTwo = addSlowPath(() {
          _asm.fmul(outputFPReg(instr), leftReg, leftReg);
          _asm.b(done);
        });
        _asm.loadDoubleImmediate(fpTempReg, 2.0);
        _asm.fcmp(rightReg, fpTempReg);
        _asm.b(rightIsTwo, .equal);
        // pow(x, 3.0) == x*x*x
        final rightIsThree = addSlowPath(() {
          _asm.fmul(fpTempReg, leftReg, leftReg);
          _asm.fmul(outputFPReg(instr), fpTempReg, leftReg);
          _asm.b(done);
        });
        _asm.loadDoubleImmediate(fpTempReg, 3.0);
        _asm.fcmp(rightReg, fpTempReg);
        _asm.b(rightIsThree, .equal);
        // pow(x, 0.5) when (x != -inf && x != 0.0) == sqrt(x)
        final rightIsHalf = addSlowPath(() {
          _asm.loadDoubleImmediate(fpTempReg, double.negativeInfinity);
          _asm.fcmp(leftReg, fpTempReg);
          _asm.b(callPow, .equal);
          _asm.fcmp(leftReg, Immediate(0));
          _asm.b(callPow, .equal);
          _asm.fsqrt(outputFPReg(instr), leftReg);
          _asm.b(done);
        });
        _asm.loadDoubleImmediate(fpTempReg, 0.5);
        _asm.fcmp(rightReg, fpTempReg);
        _asm.b(rightIsHalf, .equal);
        // default case - call pow()
        _asm.bind(callPow);
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcPow);
        _asm.bind(done);
      case .mod:
        _asm.callLeafRuntime(LeafRuntimeEntry.DartModulo);
      case .rem:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcFmod);
      case .atan2:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcAtan2);
    }
  }

  @override
  void visitUnaryDoubleOp(UnaryDoubleOp instr) {
    final operandReg = inputFPReg(instr, 0);
    switch (instr.op) {
      case .neg:
        _asm.fneg(outputFPReg(instr), operandReg);
      case .abs:
        _asm.fabs(outputFPReg(instr), operandReg);
      case .square:
        _asm.fmul(outputFPReg(instr), operandReg, operandReg);
      case .sqrt:
        _asm.fsqrt(outputFPReg(instr), operandReg);
      case .isNegative:
        final resultReg = outputReg(instr);
        final notZero = Label();
        _asm.fcmp(operandReg, Immediate(0));
        _asm.b(notZero, .notEqual);
        _asm.fmov(tempReg, operandReg);
        _asm.cmp(tempReg, ZR);
        _asm.bind(notZero);
        _asm.loadConstant(resultReg, ConstantValue.fromBool(true));
        _asm.loadConstant(tempReg, ConstantValue.fromBool(false));
        _asm.csel(resultReg, resultReg, tempReg, .negative);
      case .isInfinite:
        final resultReg = outputReg(instr);
        _asm.fmov(tempReg, operandReg);
        _asm.lsl(tempReg, tempReg, 1); // Shift out sign bit.
        _asm.cmpImmediate(tempReg, 0xFFE0000000000000);
        _asm.loadConstant(resultReg, ConstantValue.fromBool(true));
        _asm.loadConstant(tempReg, ConstantValue.fromBool(false));
        _asm.csel(resultReg, resultReg, tempReg, .equal);
      case .round:
      case .floor:
      case .ceil:
      case .truncate:
        final resultReg = outputReg(instr);
        final Label slowPath = addSlowPath(() {
          assert(stackFrame.maxArgumentsStackSlots >= 2);
          _asm.loadConstant(
            tempReg,
            ConstantValue.fromString('Infinity or NaN toInt'),
          );
          _asm.stp(
            tempReg,
            nullReg, // Space for result.
            RegOffsetAddress(stackPointerReg, 0),
          );
          _callRuntime(RuntimeEntry.UnsupportedError, 1);
          _asm.breakpoint();
        });
        // Check for NaN or Infinity.
        _asm.fmov(tempReg, operandReg);
        _asm.ubfx(tempReg, tempReg, 52, 11); // Extract exponent.
        _asm.cmpImmediate(tempReg, 0x7FF);
        _asm.b(slowPath, .equal);
        switch (instr.op) {
          case .round:
            _asm.fcvtas(resultReg, operandReg);
          case .floor:
            _asm.fcvtms(resultReg, operandReg);
          case .ceil:
            _asm.fcvtps(resultReg, operandReg);
          case .truncate:
            _asm.fcvtzs(resultReg, operandReg);
          default:
            throw 'Unexpected double-to-int conversion ${instr.op}';
        }
      case .roundToDouble:
        _asm.frinta(outputFPReg(instr), operandReg);
      case .floorToDouble:
        _asm.frintm(outputFPReg(instr), operandReg);
      case .ceilToDouble:
        _asm.frintp(outputFPReg(instr), operandReg);
      case .truncateToDouble:
        _asm.frintz(outputFPReg(instr), operandReg);
      case .hash:
        final scratch = temporaryReg(instr, 0);
        final resultReg = outputReg(instr);
        final hashInt = Label();
        _asm.fcvtzs(resultReg, operandReg);
        _asm.scvtf(fpTempReg, resultReg);
        _asm.fcmp(operandReg, fpTempReg);
        _asm.b(hashInt, .equal);
        _asm.fmov(resultReg, operandReg);
        _asm.bind(hashInt);
        _generateIntHash(resultReg, resultReg, scratch, tempReg);
      case .sin:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcSin);
      case .cos:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcCos);
      case .tan:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcTan);
      case .asin:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcAsin);
      case .acos:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcAcos);
      case .atan:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcAtan);
      case .exp:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcExp);
      case .log:
        _asm.callLeafRuntime(LeafRuntimeEntry.LibcLog);
    }
  }

  @override
  void visitUnaryBoolOp(UnaryBoolOp instr) {
    final operandReg = inputReg(instr, 0);
    final resultReg = outputReg(instr);
    switch (instr.op) {
      case .not:
        final boolValueBit = boolValueBitPosition(log2wordSize);
        _asm.eor(resultReg, operandReg, Immediate(1 << boolValueBit));
        break;
    }
  }

  @override
  void visitEnterSuspendableFunction(EnterSuspendableFunction instr) {
    final asyncMarker = graph.function.asyncMarker;
    final stub = switch (asyncMarker) {
      .Async => StubCode.InitAsync,
      .AsyncStar => StubCode.InitAsyncStar,
      .SyncStar => StubCode.InitSyncStar,
      .Sync => throw 'Unexpected async marker',
    };
    _asm.callPlatformStub(stubFactory.getPlatformStub(stub));
    // Suspend async* and sync* functions at the beginning.
    if (asyncMarker == .AsyncStar) {
      _asm.mov(SuspendStub.argumentReg, nullReg);
      _asm.callPlatformStub(stubFactory.getPlatformStub(.YieldAsyncStar));
    } else if (asyncMarker == .SyncStar) {
      _asm.mov(SuspendStub.argumentReg, nullReg);
      _asm.callPlatformStub(
        stubFactory.getPlatformStub(.SuspendSyncStarAtStart),
      );
    }
  }

  @override
  void visitSuspend(Suspend instr) {
    assert(graph.function.isSuspendable);
    void loadFunctionData(Register dst) {
      _asm.ldr(
        tempReg,
        _asm.address(FP, Arm64StackFrame.suspendStateOffsetFromFP),
      );
      _asm.ldr(
        dst,
        _asm.fieldAddress(tempReg, vmOffsets.SuspendState_function_data_offset),
      );
    }

    switch (instr.op) {
      case .await:
        _asm.callPlatformStub(stubFactory.getPlatformStub(.Await));
        break;
      case .awaitWithTypeCheck:
        _asm.callPlatformStub(stubFactory.getPlatformStub(.AwaitWithTypeCheck));
        break;
      case .asyncYield || .asyncYieldStar:
        // Load controller from suspend state.
        loadFunctionData(tempReg);
        // Call controller.add or addStream.
        assert(stackFrame.maxArgumentsStackSlots >= 2);
        _asm.stp(
          SuspendStub.argumentReg,
          tempReg,
          RegOffsetAddress(stackPointerReg, 0),
        );
        recordOutgoingArgumentsAtSafepoint(.dartCall, 2);
        _callFunction(
          instr.op == .asyncYield
              ? _asyncStarStreamControllerAdd
              : _asyncStarStreamControllerAddStream,
        );
        // It returns true if subscription was canceled.
        final done = Label();
        _asm.branchIfBoolIs(returnReg, true, done);
        // Suspend.
        _asm.mov(SuspendStub.argumentReg, nullReg);
        _asm.callPlatformStub(stubFactory.getPlatformStub(.YieldAsyncStar));
        _asm.bind(done);
        break;
      case .syncYield || .syncYieldStar:
        // Load iterator from suspend state.
        final iteratorReg = temporaryReg(instr, 0);
        final scratch1Reg = temporaryReg(instr, 1);
        final scratch2Reg = temporaryReg(instr, 2);
        loadFunctionData(iteratorReg);
        // Set _SyncStarIterator._current or _yieldStarIterable.
        _storeFieldWithWriteBarrier(
          SuspendStub.argumentReg,
          iteratorReg,
          objectLayout.getFieldOffset(
            instr.op == .syncYield
                ? _syncStarIteratorCurrent
                : _syncStarIteratorYieldStarIterable,
          ),
          scratch1Reg,
          scratch2Reg,
          valueCanBeSmi: _canBeSmi(instr.operand),
        );
        // Suspend.
        _asm.loadConstant(
          SuspendStub.argumentReg,
          ConstantValue.fromBool(true),
        );
        _asm.callPlatformStub(
          stubFactory.getPlatformStub(.SuspendSyncStarAtYield),
        );
        break;
    }
  }

  @override
  Location getMoveTempRegister(RegisterClass registerClass) =>
      switch (registerClass) {
        .cpu => tempReg,
        .fpu => fpTempReg,
      };

  @override
  void generateMove(Location from, Location to) {
    switch (from) {
      case Register():
        switch (to) {
          case Register():
            _asm.mov(to, from);
            return;
          case StackLocation():
            assert(to is! SimdSpillSlot);
            _asm.str(from, _asm.address(FP, stackFrame.offsetFromFP(to)));
            return;
          default:
            break;
        }
      case SimdSpillSlot():
        switch (to) {
          case FPRegister():
            _asm.fldr(
              to,
              _asm.address(FP, stackFrame.offsetFromFP(from), .simd128),
              .simd128,
            );
            return;
          case SimdSpillSlot():
            // Use LR so this does not clobber tempReg or fpTempReg which may
            // be occupied while breaking a cycle in ParallelMove.
            final fromOffset = stackFrame.offsetFromFP(from);
            final toOffset = stackFrame.offsetFromFP(to);
            _asm.ldr(LR, _asm.address(FP, fromOffset));
            _asm.str(LR, _asm.address(FP, toOffset));
            _asm.ldr(LR, _asm.address(FP, fromOffset + wordSize));
            _asm.str(LR, _asm.address(FP, toOffset + wordSize));
            return;
          default:
            break;
        }
      case StackLocation():
        switch (to) {
          case Register():
            _asm.ldr(to, _asm.address(FP, stackFrame.offsetFromFP(from)));
            return;
          case FPRegister():
            _asm.fldr(to, _asm.address(FP, stackFrame.offsetFromFP(from)));
            return;
          case StackLocation():
            assert(to is! SimdSpillSlot);
            // Use LR so this does not clobber tempReg which may be occupied
            // while breaking a cycle in ParallelMove.
            _asm.ldr(LR, _asm.address(FP, stackFrame.offsetFromFP(from)));
            _asm.str(LR, _asm.address(FP, stackFrame.offsetFromFP(to)));
            return;
          default:
            break;
        }
      case FPRegister():
        switch (to) {
          case FPRegister():
            // TODO: distinguish between SIMD and double values.
            _asm.vmov(to, from, .simd128);
            return;
          case SimdSpillSlot():
            _asm.fstr(
              from,
              _asm.address(FP, stackFrame.offsetFromFP(to), .simd128),
              .simd128,
            );
            return;
          case StackLocation():
            _asm.fstr(from, _asm.address(FP, stackFrame.offsetFromFP(to)));
            return;
          default:
            break;
        }
      default:
        break;
    }
    throw 'Unexpected move ${from.runtimeType} $from -> ${to.runtimeType} $to';
  }

  @override
  void generateLoadConstant(ConstantValue value, Location to) {
    switch (to) {
      case Register():
        _asm.loadConstant(to, value);
        return;
      case FPRegister():
        assert(value.isDouble && value.isUnboxed);
        _asm.loadDoubleImmediate(to, value.doubleValue);
        return;
      case StackLocation():
        _asm.loadConstant(tempReg, value);
        _asm.str(tempReg, _asm.address(FP, stackFrame.offsetFromFP(to)));
        return;
    }
  }
}

extension on ComparisonOpcode {
  Condition get conditionCode => switch (this) {
    .equal => Condition.equal,
    .notEqual => Condition.notEqual,
    .identical => Condition.equal,
    .notIdentical => Condition.notEqual,
    .intEqual => Condition.equal,
    .intNotEqual => Condition.notEqual,
    .intLess => Condition.less,
    .intLessOrEqual => Condition.lessOrEqual,
    .intGreater => Condition.greater,
    .intGreaterOrEqual => Condition.greaterOrEqual,
    .intTestIsZero => Condition.equal,
    .intTestIsNotZero => Condition.notEqual,
    .doubleEqual => Condition.equal,
    .doubleNotEqual => Condition.notEqual,
    .doubleLess => Condition.unsignedLess, // LO
    .doubleLessOrEqual => Condition.unsignedLessOrEqual, // LS
    .doubleGreater => Condition.greater, // GT
    .doubleGreaterOrEqual => Condition.greaterOrEqual, // GE
  };
}

extension on ArrayKind {
  OperandSize elementSize(ObjectLayout objectLayout) => switch (this) {
    .fixedLengthList || .record =>
      (objectLayout.compressedWordSize == 8
          ? .s64
          : ((objectLayout.compressedWordSize == 4)
                ? .s32
                : (throw 'Unexpected compressedWordSize ${objectLayout.compressedWordSize}'))),
    .oneByteString => .u8,
    .twoByteString => .u16,
    .int8List || .int8ListView || .int8ByteData => .s8,
    .uint8List || .uint8ListView || .uint8ByteData => .u8,
    .uint8ClampedList || .uint8ClampedListView => .u8,
    .int16List || .int16ListView || .int16ByteData => .s16,
    .uint16List || .uint16ListView || .uint16ByteData => .u16,
    .int32List || .int32ListView || .int32ByteData => .s32,
    .uint32List || .uint32ListView || .uint32ByteData => .u32,
    .int64List || .int64ListView || .int64ByteData => .s64,
    .uint64List || .uint64ListView || .uint64ByteData => .u64,
    .float32List || .float32ListView || .float32ByteData => .u32,
    .float64List || .float64ListView || .float64ByteData => .u64,
    .float32x4List || .float32x4ListView || .float32x4ByteData => .simd128,
    .float64x2List || .float64x2ListView || .float64x2ByteData => .simd128,
    .int32x4List || .int32x4ListView || .int32x4ByteData => .simd128,
  };

  /// Returns true if array elements should be accessed indirectly through `data` field.
  bool get indirectElements => switch (this) {
    .fixedLengthList ||
    .record ||
    .oneByteString ||
    .twoByteString ||
    .int8List ||
    .uint8List ||
    .uint8ClampedList ||
    .int16List ||
    .uint16List ||
    .int32List ||
    .uint32List ||
    .int64List ||
    .uint64List ||
    .float32List ||
    .float64List ||
    .float32x4List ||
    .float64x2List ||
    .int32x4List => false,
    .int8ListView ||
    .uint8ListView ||
    .uint8ClampedListView ||
    .int16ListView ||
    .uint16ListView ||
    .int32ListView ||
    .uint32ListView ||
    .int64ListView ||
    .uint64ListView ||
    .float32ListView ||
    .float64ListView ||
    .float32x4ListView ||
    .float64x2ListView ||
    .int32x4ListView ||
    .int8ByteData ||
    .uint8ByteData ||
    .int16ByteData ||
    .uint16ByteData ||
    .int32ByteData ||
    .uint32ByteData ||
    .int64ByteData ||
    .uint64ByteData ||
    .float32ByteData ||
    .float64ByteData ||
    .float32x4ByteData ||
    .float64x2ByteData ||
    .int32x4ByteData => true,
  };

  /// Returns true if this array uses unscaled offset in bytes for indexing.
  bool get unscaledIndex => switch (this) {
    .fixedLengthList ||
    .record ||
    .oneByteString ||
    .twoByteString ||
    .int8List ||
    .uint8List ||
    .uint8ClampedList ||
    .int16List ||
    .uint16List ||
    .int32List ||
    .uint32List ||
    .int64List ||
    .uint64List ||
    .float32List ||
    .float64List ||
    .float32x4List ||
    .float64x2List ||
    .int32x4List ||
    .int8ListView ||
    .uint8ListView ||
    .uint8ClampedListView ||
    .int16ListView ||
    .uint16ListView ||
    .int32ListView ||
    .uint32ListView ||
    .int64ListView ||
    .uint64ListView ||
    .float32ListView ||
    .float64ListView ||
    .float32x4ListView ||
    .float64x2ListView ||
    .int32x4ListView => false,
    .int8ByteData ||
    .uint8ByteData ||
    .int16ByteData ||
    .uint16ByteData ||
    .int32ByteData ||
    .uint32ByteData ||
    .int64ByteData ||
    .uint64ByteData ||
    .float32ByteData ||
    .float64ByteData ||
    .float32x4ByteData ||
    .float64x2ByteData ||
    .int32x4ByteData => true,
  };

  /// Offset of the array elements from the beginning of the array object.
  /// Should be used only if array allows direct access to its elements.
  int dataOffset(VMOffsets vmOffsets) => switch (this) {
    .fixedLengthList => vmOffsets.Array_data_offset,
    .record => vmOffsets.Record_elementsStartOffset,
    .oneByteString => vmOffsets.OneByteString_data_offset,
    .twoByteString => vmOffsets.TwoByteString_data_offset,
    .int8List ||
    .uint8List ||
    .uint8ClampedList ||
    .int16List ||
    .uint16List ||
    .int32List ||
    .uint32List ||
    .int64List ||
    .uint64List ||
    .float32List ||
    .float64List ||
    .float32x4List ||
    .float64x2List ||
    .int32x4List => vmOffsets.TypedData_payload_offset,
    .int8ListView ||
    .uint8ListView ||
    .uint8ClampedListView ||
    .int16ListView ||
    .uint16ListView ||
    .int32ListView ||
    .uint32ListView ||
    .int64ListView ||
    .uint64ListView ||
    .float32ListView ||
    .float64ListView ||
    .float32x4ListView ||
    .float64x2ListView ||
    .int32x4ListView ||
    .int8ByteData ||
    .uint8ByteData ||
    .int16ByteData ||
    .uint16ByteData ||
    .int32ByteData ||
    .uint32ByteData ||
    .int64ByteData ||
    .uint64ByteData ||
    .float32ByteData ||
    .float64ByteData ||
    .float32x4ByteData ||
    .float64x2ByteData ||
    .int32x4ByteData => throw "Array ${this} doesn't have payload",
  };

  int lengthFieldOffset(VMOffsets vmOffsets) => switch (this) {
    .fixedLengthList => vmOffsets.Array_length_offset,
    .record => throw "Record doesn't have length field",
    .oneByteString || .twoByteString => vmOffsets.String_length_offset,
    .int8List ||
    .uint8List ||
    .uint8ClampedList ||
    .int16List ||
    .uint16List ||
    .int32List ||
    .uint32List ||
    .int64List ||
    .uint64List ||
    .float32List ||
    .float64List ||
    .float32x4List ||
    .float64x2List ||
    .int32x4List ||
    .int8ListView ||
    .uint8ListView ||
    .uint8ClampedListView ||
    .int16ListView ||
    .uint16ListView ||
    .int32ListView ||
    .uint32ListView ||
    .int64ListView ||
    .uint64ListView ||
    .float32ListView ||
    .float64ListView ||
    .float32x4ListView ||
    .float64x2ListView ||
    .int32x4ListView ||
    .int8ByteData ||
    .uint8ByteData ||
    .int16ByteData ||
    .uint16ByteData ||
    .int32ByteData ||
    .uint32ByteData ||
    .int64ByteData ||
    .uint64ByteData ||
    .float32ByteData ||
    .float64ByteData ||
    .float32x4ByteData ||
    .float64x2ByteData ||
    .int32x4ByteData => vmOffsets.TypedDataBase_length_offset,
  };

  /// Offset of the `data` field which provides indirect access to array elements.
  int? dataFieldOffset(VMOffsets vmOffsets) => switch (this) {
    .fixedLengthList ||
    .record ||
    .oneByteString ||
    .twoByteString => null, // No 'data' field.
    .int8List ||
    .uint8List ||
    .uint8ClampedList ||
    .int16List ||
    .uint16List ||
    .int32List ||
    .uint32List ||
    .int64List ||
    .uint64List ||
    .float32List ||
    .float64List ||
    .float32x4List ||
    .float64x2List ||
    .int32x4List ||
    .int8ListView ||
    .uint8ListView ||
    .uint8ClampedListView ||
    .int16ListView ||
    .uint16ListView ||
    .int32ListView ||
    .uint32ListView ||
    .int64ListView ||
    .uint64ListView ||
    .float32ListView ||
    .float64ListView ||
    .float32x4ListView ||
    .float64x2ListView ||
    .int32x4ListView ||
    .int8ByteData ||
    .uint8ByteData ||
    .int16ByteData ||
    .uint16ByteData ||
    .int32ByteData ||
    .uint32ByteData ||
    .int64ByteData ||
    .uint64ByteData ||
    .float32ByteData ||
    .float64ByteData ||
    .float32x4ByteData ||
    .float64x2ByteData ||
    .int32x4ByteData => vmOffsets.PointerBase_data_offset,
  };

  int maxNewSpaceElements(ObjectLayout objectLayout) {
    final vmOffsets = objectLayout.vmOffsets;
    final elemSize = elementSize(objectLayout);
    return (vmOffsets.Heap_kNewAllocatableSize - dataOffset(vmOffsets)) >>
        elemSize.log2sizeInBytes;
  }

  ClassId get classId => switch (this) {
    .fixedLengthList => ClassId.ArrayCid,
    .record => ClassId.RecordCid,
    .oneByteString => ClassId.OneByteStringCid,
    .twoByteString => ClassId.TwoByteStringCid,
    .int8List => ClassId.TypedDataInt8ArrayCid,
    .uint8List => ClassId.TypedDataUint8ArrayCid,
    .uint8ClampedList => ClassId.TypedDataUint8ClampedArrayCid,
    .int16List => ClassId.TypedDataInt16ArrayCid,
    .uint16List => ClassId.TypedDataUint16ArrayCid,
    .int32List => ClassId.TypedDataInt32ArrayCid,
    .uint32List => ClassId.TypedDataUint32ArrayCid,
    .int64List => ClassId.TypedDataInt64ArrayCid,
    .uint64List => ClassId.TypedDataUint64ArrayCid,
    .float32List => ClassId.TypedDataFloat32ArrayCid,
    .float64List => ClassId.TypedDataFloat64ArrayCid,
    .float32x4List => ClassId.TypedDataFloat32x4ArrayCid,
    .float64x2List => ClassId.TypedDataFloat64x2ArrayCid,
    .int32x4List => ClassId.TypedDataInt32x4ArrayCid,
    .int8ListView ||
    .uint8ListView ||
    .uint8ClampedListView ||
    .int16ListView ||
    .uint16ListView ||
    .int32ListView ||
    .uint32ListView ||
    .int64ListView ||
    .uint64ListView ||
    .float32ListView ||
    .float64ListView ||
    .float32x4ListView ||
    .float64x2ListView ||
    .int32x4ListView ||
    .int8ByteData ||
    .uint8ByteData ||
    .int16ByteData ||
    .uint16ByteData ||
    .int32ByteData ||
    .uint32ByteData ||
    .int64ByteData ||
    .uint64ByteData ||
    .float32ByteData ||
    .float64ByteData ||
    .float32x4ByteData ||
    .float64x2ByteData ||
    .int32x4ByteData => throw 'Unexpected array kind ${this}',
  };
}

extension on SimdOpcode {
  int get laneIndex => switch (this) {
    .float32x4GetX ||
    .float32x4WithX ||
    .float64x2GetX ||
    .float64x2WithX ||
    .int32x4GetX ||
    .int32x4GetFlagX ||
    .int32x4WithX ||
    .int32x4WithFlagX => 0,
    .float32x4GetY ||
    .float32x4WithY ||
    .float64x2GetY ||
    .float64x2WithY ||
    .int32x4GetY ||
    .int32x4GetFlagY ||
    .int32x4WithY ||
    .int32x4WithFlagY => 1,
    .float32x4GetZ ||
    .float32x4WithZ ||
    .int32x4GetZ ||
    .int32x4GetFlagZ ||
    .int32x4WithZ ||
    .int32x4WithFlagZ => 2,
    .float32x4GetW ||
    .float32x4WithW ||
    .int32x4GetW ||
    .int32x4GetFlagW ||
    .int32x4WithW ||
    .int32x4WithFlagW => 3,
    _ => throw 'No lane index for $this',
  };
}

extension on SimdType {
  ClassId get classId => switch (this) {
    Float32x4Type() => ClassId.Float32x4Cid,
    Float64x2Type() => ClassId.Float64x2Cid,
    Int32x4Type() => ClassId.Int32x4Cid,
  };

  int unalignedInstanceSize(VMOffsets vmOffsets) => switch (this) {
    Float32x4Type() => vmOffsets.Float32x4_InstanceSize,
    Float64x2Type() => vmOffsets.Float64x2_InstanceSize,
    Int32x4Type() => vmOffsets.Int32x4_InstanceSize,
  };

  int valueOffset(VMOffsets vmOffsets) => switch (this) {
    Float32x4Type() => vmOffsets.Float32x4_value_offset,
    Float64x2Type() => vmOffsets.Float64x2_value_offset,
    Int32x4Type() => vmOffsets.Int32x4_value_offset,
  };
}

extension on FieldStorageType {
  OperandSize get operandSize => switch (this) {
    .uint32 => .u32,
    .int64 => .s64,
  };
}

extension on FfiType {
  OperandSize get operandSize => switch (this) {
    .int8 || .uint8 || .boolean => .u8,
    .int16 || .uint16 => .u16,
    .int32 || .uint32 => .u32,
    .int64 || .uint64 || .pointer => .u64,
    .float32 => .s32,
    .float64 => .s64,
    .handle || .compound || .voidType => throw 'Unknown operand size for $this',
  };
}
