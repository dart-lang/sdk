// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data';

import 'package:cfg/ir/constant_value.dart';
import 'package:cfg/utils/misc.dart';
import 'package:native_compiler/back_end/arm64/assembler.dart';
import 'package:native_compiler/back_end/assembler.dart';
import 'package:native_compiler/back_end/code.dart';
import 'package:native_compiler/back_end/object_pool.dart';
import 'package:native_compiler/runtime/object_layout.dart';
import 'package:native_compiler/runtime/vm_defs.dart';
import 'package:test/test.dart';

import 'disassembler.dart' show Disassembler;

void main() {
  final vmOffsets = Arm64VMOffsets();
  final objectLayout = ObjectLayout(
    vmOffsets,
    wordSize: wordSize,
    compressedWordSize: wordSize,
  );
  final objectPoolBase = vmOffsets.ObjectPool_elementOffset(0);
  late Arm64Assembler asm;

  setUp(() {
    asm = Arm64Assembler(vmOffsets, null, objectLayout);
  });

  void expectDisassembly(String expected) {
    final bytes = asm.bytes;
    final actual = Disassembler.decodeInstructions(
      Uint32List.view(bytes.buffer, 0, bytes.length >> 2),
    );
    expect(actual, equals(expected));
  }

  void expectThrows(void Function() actual) {
    expect(actual, throwsA(anything));
  }

  test('simple', () {
    asm.add(R0, ZR, ZR);
    asm.add(R0, R0, Immediate(42));
    asm.ret();
    expectDisassembly(
      'add r0, zr, zr\n'
      'add r0, r0, #0x2a\n'
      'ret\n',
    );
  });

  // Negative test cases require enabled assertions.
  test('check assertions enabled', () {
    expectThrows(() {
      assert(false);
    });
  });

  group('macro-instruction', () {
    test('address', () {
      asm.ldr(R0, asm.address(R0, -256));
      asm.str(R1, asm.address(R0, 0x7ff8));
      asm.ldr(R2, asm.address(R0, -257));
      asm.str(R3, asm.address(R0, 257));
      asm.ldr(R4, asm.address(R0, 0x8002, .u16), .u16);
      expectDisassembly(
        'ldr r0, [r0, #-256]\n'
        'str r1, [r0, #32760]\n'
        'sub r17, r0, #0x200\n'
        'ldr r2, [r17, #255]\n'
        'add r17, r0, #0x100\n'
        'str r3, [r17, #1]\n'
        'add r17, r0, #0x8000\n'
        'ldrh r4, [r17, #2]\n',
      );
    });
    test('pairAddress', () {
      asm.ldp(R1, R2, asm.pairAddress(R0, -0x200));
      asm.stp(R1, R2, asm.pairAddress(R0, 0x1f8));
      asm.ldp(R1, R2, asm.pairAddress(R0, 3));
      asm.stp(R1, R2, asm.pairAddress(R0, -1));
      asm.ldp(R1, R2, asm.pairAddress(R0, -0x208));
      asm.stp(R1, R2, asm.pairAddress(R0, 0x204, .s32), .s32);
      expectDisassembly(
        'ldp r1, r2, [r0, #-512]\n'
        'stp r1, r2, [r0, #504]\n'
        'add r17, r0, #0x3\n'
        'ldp r1, r2, [r17, #0]\n'
        'sub r17, r0, #0x1\n'
        'stp r1, r2, [r17, #0]\n'
        'sub r17, r0, #0x400\n'
        'ldp r1, r2, [r17, #504]\n'
        'add r17, r0, #0x200\n'
        'stpw r1, r2, [r17, #4]\n',
      );
    });
    test('fieldAddress', () {
      asm.ldr(R1, asm.fieldAddress(R0, 42), .s32);
      asm.ldr(R1, asm.fieldAddress(R0, 42), .u32);
      expectDisassembly(
        'ldrsw r1, [r0, #41]\n'
        'ldrw r1, [r0, #41]\n',
      );
    });
    test('enterDartFrame', () {
      asm.enterDartFrame();
      expectDisassembly(
        'stp fp, lr, [sp, #-16]!\n'
        'mov fp, sp\n'
        'add pp, pp, #0x1\n'
        'stp pp, code, [sp, #-16]!\n'
        'ldr pp, [code, #${vmOffsets.Code_object_pool_offset - heapObjectTag}]\n'
        'sub pp, pp, #0x1\n',
      );
    });
    test('leaveDartFrame', () {
      asm.leaveDartFrame();
      expectDisassembly(
        'ldr pp, [fp, #-16]\n'
        'sub pp, pp, #0x1\n'
        'mov sp, fp\n'
        'ldp fp, lr, [sp], #16 !\n',
      );
    });
    test('push', () {
      asm.push(R0);
      asm.push(ZR);
      expectThrows(() {
        asm.push(SP);
      });
      expectDisassembly(
        'str r0, [sp, #-8]!\n'
        'str zr, [sp, #-8]!\n',
      );
    });
    test('pop', () {
      asm.pop(R1);
      asm.pop(ZR);
      expectThrows(() {
        asm.push(SP);
      });
      expectDisassembly(
        'ldr r1, [sp], #8 !\n'
        'ldr zr, [sp], #8 !\n',
      );
    });
    test('pushPair', () {
      asm.pushPair(R0, R1);
      asm.pushPair(FP, LR);
      asm.pushPair(R0, R0);
      asm.pushPair(R2, ZR);
      expectThrows(() {
        asm.pushPair(stackPointerReg, R0);
      });
      expectThrows(() {
        asm.pushPair(R0, SP);
      });
      expectDisassembly(
        'stp r0, r1, [sp, #-16]!\n'
        'stp fp, lr, [sp, #-16]!\n'
        'stp r0, r0, [sp, #-16]!\n'
        'stp r2, zr, [sp, #-16]!\n',
      );
    });
    test('popPair', () {
      asm.popPair(R0, R1);
      asm.popPair(FP, LR);
      asm.popPair(ZR, R2);
      expectThrows(() {
        asm.popPair(R0, stackPointerReg);
      });
      expectThrows(() {
        asm.popPair(SP, R1);
      });
      expectDisassembly(
        'ldp r0, r1, [sp], #16 !\n'
        'ldp fp, lr, [sp], #16 !\n'
        'ldp zr, r2, [sp], #16 !\n',
      );
    });
    test('loadFromPool', () {
      asm.loadFromPool(R0, ConstantValue.fromString('abc') as Object);
      asm.loadFromPool(R1, ConstantValue.fromString('def') as Object);
      asm.loadFromPool(R2, ConstantValue.fromString('abc') as Object);
      expectDisassembly(
        'ldr r0, [pp, #${objectPoolBase}]\n'
        'ldr r1, [pp, #${objectPoolBase + 8}]\n'
        'ldr r2, [pp, #${objectPoolBase}]\n',
      );
    });
    test('loadFromPool - large offset', () {
      final expected = StringBuffer();
      for (var offs = objectPoolBase; offs < 32768; offs += 8) {
        asm.loadFromPool(R0, ConstantValue.fromString('$offs') as Object);
        expected.write('ldr r0, [pp, #$offs]\n');
      }
      asm.loadFromPool(R0, ConstantValue.fromString('oops1') as Object);
      expected.write(
        'add r17, pp, #0x8000\n'
        'ldr r0, [r17]\n',
      );
      asm.loadFromPool(R0, ConstantValue.fromString('oops2') as Object);
      expected.write(
        'add r17, pp, #0x8000\n'
        'ldr r0, [r17, #8]\n',
      );
      expectDisassembly(expected.toString());
    });
    test('loadConstant', () {
      asm.loadConstant(R0, ConstantValue.fromString('abc'));
      asm.loadConstant(R1, ConstantValue(UnboxedIntConstant(42)));
      asm.loadConstant(R2, ConstantValue.fromInt(42));
      asm.loadConstant(R3, ConstantValue.fromInt(0x7fffffff_ffffffff));
      asm.loadConstant(R4, ConstantValue.fromNull());
      asm.loadConstant(R5, ConstantValue.fromBool(true));
      asm.loadConstant(R6, ConstantValue.fromBool(false));
      expectDisassembly(
        'ldr r0, [pp, #${objectPoolBase}]\n'
        'movz r1, #0x2a\n'
        'movz r2, #0x54\n'
        'ldr r3, [pp, #${objectPoolBase + 8}]\n'
        'mov r4, null\n'
        'add r5, null, #${trueOffsetFromNull(wordSize).toHexString()}\n'
        'add r6, null, #${falseOffsetFromNull(wordSize).toHexString()}\n',
      );
    });
    test('loadImmediate', () {
      asm.loadImmediate(R0, 0);
      asm.loadImmediate(R1, 1);
      asm.loadImmediate(R2, -1);
      asm.loadImmediate(R3, 42);
      asm.loadImmediate(R0, -42);
      asm.loadImmediate(LR, 0xaabb);
      asm.loadImmediate(LR, 0xaabbccdd);
      asm.loadImmediate(R1, 0xffffffff_ffffaabb);
      asm.loadImmediate(R1, 0xffffffff_aabbccdd);
      asm.loadImmediate(R2, 0x11223344_55667788);
      asm.loadImmediate(R2, 0xaabbccdd_eeff0011);
      asm.loadImmediate(R3, 0xfefefefe);
      asm.loadImmediate(R4, 0xfefefefe_fefefefe);
      asm.loadImmediate(R5, 0xff00ff00_ff00ff00);
      expectDisassembly(
        'movz r0, #0x0\n'
        'movz r1, #0x1\n'
        'movn r2, #0x0\n'
        'movz r3, #0x2a\n'
        'movn r0, #0x29\n'
        'movz lr, #0xaabb\n'
        'movz lr, #0xccdd\n'
        'movk lr, #0xaabb lsl 16\n'
        'movn r1, #0x5544\n'
        'movn r1, #0x3322\n'
        'movk r1, #0xaabb lsl 16\n'
        'movz r2, #0x7788\n'
        'movk r2, #0x5566 lsl 16\n'
        'movk r2, #0x3344 lsl 32\n'
        'movk r2, #0x1122 lsl 48\n'
        'movz r2, #0x11\n'
        'movk r2, #0xeeff lsl 16\n'
        'movk r2, #0xccdd lsl 32\n'
        'movk r2, #0xaabb lsl 48\n'
        'movz r3, #0xfefe\n'
        'movk r3, #0xfefe lsl 16\n'
        'mov r4, 0xfefefefefefefefe\n'
        'mov r5, 0xff00ff00ff00ff00\n',
      );
    });
    test('loadDoubleImmediate', () {
      asm.loadDoubleImmediate(V0, 1.0);
      asm.loadDoubleImmediate(V31, -3.5);
      asm.loadDoubleImmediate(V1, 0.0);
      asm.loadDoubleImmediate(V2, 0.123456789);
      asm.loadDoubleImmediate(V3, double.nan);
      expectDisassembly(
        'fmovd v0, 1.0\n'
        'fmovd v31, -3.5\n'
        'fmovdr v1, zr\n'
        'fldrd v2, [pp, #${objectPoolBase}]\n'
        'fldrd v3, [pp, #${objectPoolBase + 8}]\n',
      );
    });
    test('addImmediate', () {
      asm.addImmediate(R0, R0, 0);
      asm.addImmediate(R1, R2, 0);
      asm.addImmediate(R1, R2, 0, .s32);
      asm.addImmediate(R1, R2, 0xabc);
      asm.addImmediate(R1, R2, -0xabc);
      asm.addImmediate(R1, R2, 0xabc000);
      asm.addImmediate(R1, R2, -0xabc000);
      asm.addImmediate(R1, R2, 0x11223344_55667788);
      asm.addImmediate(SP, FP, 0x11223344_55667788);
      expectDisassembly(
        'mov r1, r2\n'
        'movw r1, r2\n'
        'add r1, r2, #0xabc\n'
        'sub r1, r2, #0xabc\n'
        'add r1, r2, #0xabc000\n'
        'sub r1, r2, #0xabc000\n'
        'movz r17, #0x7788\n'
        'movk r17, #0x5566 lsl 16\n'
        'movk r17, #0x3344 lsl 32\n'
        'movk r17, #0x1122 lsl 48\n'
        'add r1, r2, r17\n'
        'movz r17, #0x7788\n'
        'movk r17, #0x5566 lsl 16\n'
        'movk r17, #0x3344 lsl 32\n'
        'movk r17, #0x1122 lsl 48\n'
        'add csp, fp, r17 uxtx 0\n',
      );
    });
    test('subImmediate', () {
      asm.subImmediate(R3, R3, 0);
      asm.subImmediate(SP, FP, 0);
      asm.subImmediate(R1, R2, 0, .u32);
      asm.subImmediate(R1, R2, 0xabc);
      asm.subImmediate(R1, R2, -0xabc);
      asm.subImmediate(R1, R2, 0xabc000);
      asm.subImmediate(R1, R2, -0xabc000);
      asm.subImmediate(R1, R2, 0x11223344_55667788);
      asm.subImmediate(SP, FP, 0x11223344_55667788);
      expectDisassembly(
        'mov csp, fp\n'
        'movw r1, r2\n'
        'sub r1, r2, #0xabc\n'
        'add r1, r2, #0xabc\n'
        'sub r1, r2, #0xabc000\n'
        'add r1, r2, #0xabc000\n'
        'movz r17, #0x7788\n'
        'movk r17, #0x5566 lsl 16\n'
        'movk r17, #0x3344 lsl 32\n'
        'movk r17, #0x1122 lsl 48\n'
        'sub r1, r2, r17\n'
        'movz r17, #0x7788\n'
        'movk r17, #0x5566 lsl 16\n'
        'movk r17, #0x3344 lsl 32\n'
        'movk r17, #0x1122 lsl 48\n'
        'sub csp, fp, r17 uxtx 0\n',
      );
    });
    test('cmpImmediate', () {
      asm.cmpImmediate(R1, 0);
      asm.cmpImmediate(R3, 0xabc);
      asm.cmpImmediate(R4, 0xabc000);
      asm.cmpImmediate(R0, 0x1001);
      asm.cmpImmediate(R6, 0x11223344_55667788);
      asm.cmpImmediate(FP, -1);
      asm.cmpImmediate(R4, -0xabc);
      asm.cmpImmediate(R5, -0xabc000);
      asm.cmpImmediate(R7, -0x1001);
      expectDisassembly(
        'cmp r1, #0x0\n'
        'cmp r3, #0xabc\n'
        'cmp r4, #0xabc000\n'
        'movz r17, #0x1001\n'
        'cmp r0, r17\n'
        'movz r17, #0x7788\n'
        'movk r17, #0x5566 lsl 16\n'
        'movk r17, #0x3344 lsl 32\n'
        'movk r17, #0x1122 lsl 48\n'
        'cmp r6, r17\n'
        'cmn fp, #0x1\n'
        'cmn r4, #0xabc\n'
        'cmn r5, #0xabc000\n'
        'movn r17, #0x1000\n'
        'cmp r7, r17\n',
      );
    });
    test('andImmediate', () {
      asm.andImmediate(R1, R2, 0);
      asm.andImmediate(R1, R2, 0, .u32);
      asm.andImmediate(R1, R2, -1);
      asm.andImmediate(R1, R2, -1, .u32);
      asm.andImmediate(R1, R2, 0xff);
      asm.andImmediate(R1, R2, 0x11223344_55667788);
      expectDisassembly(
        'movz r1, #0x0\n'
        'movz r1, #0x0\n'
        'mov r1, r2\n'
        'movw r1, r2\n'
        'and r1, r2, 0xff\n'
        'movz r17, #0x7788\n'
        'movk r17, #0x5566 lsl 16\n'
        'movk r17, #0x3344 lsl 32\n'
        'movk r17, #0x1122 lsl 48\n'
        'and r1, r2, r17\n',
      );
    });
    test('orImmediate', () {
      asm.orImmediate(R1, R2, 0);
      asm.orImmediate(R1, R2, 0, .u32);
      asm.orImmediate(R1, R2, -1);
      asm.orImmediate(R1, R2, -1, .u32);
      asm.orImmediate(R1, R2, 0xff);
      asm.orImmediate(R1, R2, 0x11223344_55667788);
      expectDisassembly(
        'mov r1, r2\n'
        'movw r1, r2\n'
        'movn r1, #0x0\n'
        'movnw r1, #0x0\n'
        'orr r1, r2, 0xff\n'
        'movz r17, #0x7788\n'
        'movk r17, #0x5566 lsl 16\n'
        'movk r17, #0x3344 lsl 32\n'
        'movk r17, #0x1122 lsl 48\n'
        'orr r1, r2, r17\n',
      );
    });
    test('copyMemoryWords', () {
      asm.copyMemoryWords(R5, R6, R2, R1);
      expectDisassembly(
        'cbz r2, +20\n'
        'ldr r1, [r5], #8 !\n'
        'str r1, [r6], #8 !\n'
        'subs r2, r2, #0x8\n'
        'bne -12\n',
      );
    });
    test('callRuntime', () {
      asm.callRuntime(RuntimeEntry.AllocateObject, 2);
      expectDisassembly(
        'ldr r5, [thr, #${vmOffsets.Thread_runtime_entry_offset(RuntimeEntry.AllocateObject, wordSize)}]\n'
        'movz r4, #0x2\n'
        'ldr lr, [thr, #${vmOffsets.Thread_call_to_runtime_entry_point_offset}]\n'
        'blr lr\n',
      );
    });
    test('callStub', () {
      final stub = Code('<stub>', null, Uint8List(0), ObjectPool());
      asm.callStub(stub);
      expectDisassembly(
        'ldr code, [pp, #${objectPoolBase}]\n'
        'ldr lr, [code, #${vmOffsets.Code_entry_point_offset.first - heapObjectTag}]\n'
        'blr lr\n',
      );
    });
    test('breakpoint', () {
      asm.breakpoint();
      expectDisassembly('brk #0x0\n');
    });
    test('smiTag / smiUntag', () {
      asm.smiTag(R0, R1);
      asm.smiTag(R2);
      asm.smiUntag(R3, R4);
      asm.smiUntag(R5);
      expectDisassembly(
        'lsl r0, r1, #${smiShift}\n'
        'lsl r2, r2, #${smiShift}\n'
        'asr r3, r4, #${smiShift}\n'
        'asr r5, r5, #${smiShift}\n',
      );
    });
    test('branchIfSmi / branchIfNotSmi', () {
      final label1 = Label();
      final label2 = Label();
      asm.branchIfSmi(R0, label1);
      asm.branchIfNotSmi(R1, label2);
      asm.bind(label1);
      asm.bind(label2);
      expectDisassembly(
        'tbzw r0, #${smiBit}, +8\n'
        'tbnzw r1, #${smiBit}, +4\n',
      );
    });
    test('inlineAllocation - object size 16', () {
      final slowPath = Label();
      asm.inlineAllocation(
        R0,
        R1,
        R2,
        R3,
        16,
        slowPath,
        initializeFields: true,
      );
      asm.bind(slowPath);
      expectDisassembly(
        'ldp r0, r2, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'add r3, r0, #0x10\n'
        'cmp r2, r3\n'
        'bls +20\n'
        'str r3, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'str r1, [r0]\n'
        'str null, [r0, #8]\n'
        'add r0, r0, #0x1\n',
      );
    });
    test('inlineAllocation - object size 16, no field initialization', () {
      final slowPath = Label();
      asm.inlineAllocation(
        R0,
        R1,
        R2,
        R3,
        16,
        slowPath,
        initializeFields: false,
      );
      asm.bind(slowPath);
      expectDisassembly(
        'ldp r0, r2, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'add r3, r0, #0x10\n'
        'cmp r2, r3\n'
        'bls +16\n'
        'str r3, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'str r1, [r0]\n'
        'add r0, r0, #0x1\n',
      );
    });
    test('inlineAllocation - object size 32', () {
      final slowPath = Label();
      asm.inlineAllocation(
        R0,
        R1,
        R2,
        R3,
        32,
        slowPath,
        initializeFields: true,
      );
      asm.bind(slowPath);
      expectDisassembly(
        'ldp r0, r2, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'add r3, r0, #0x20\n'
        'cmp r2, r3\n'
        'bls +24\n'
        'str r3, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'str r1, [r0]\n'
        'stp null, null, [r0, #8]\n'
        'str null, [r0, #24]\n'
        'add r0, r0, #0x1\n',
      );
    });
    test('inlineAllocation - object size 160', () {
      final slowPath = Label();
      asm.inlineAllocation(
        R0,
        R1,
        R2,
        R3,
        160,
        slowPath,
        initializeFields: true,
      );
      asm.bind(slowPath);
      expectDisassembly(
        'ldp r0, r2, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'add r3, r0, #0xa0\n'
        'cmp r2, r3\n'
        'bls +36\n'
        'str r3, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'str r1, [r0]\n'
        'str null, [r0, #8]\n'
        'add r2, r0, #0x10\n'
        'stp null, null, [r2], #16 !\n'
        'cmp r2, r3\n'
        'bcc -8\n'
        'add r0, r0, #0x1\n',
      );
    });
    test('inlineArrayAllocation', () {
      final slowPath = Label();
      asm.inlineArrayAllocation(
        R0,
        R1,
        R2,
        R3,
        R4,
        slowPath,
        initializeFields: true,
        lengthFieldOffset: vmOffsets.TypedDataBase_length_offset,
        dataFieldOffset: vmOffsets.PointerBase_data_offset,
        headerSize: vmOffsets.TypedData_payload_offset,
        lengthReg: R5,
        initValueReg: ZR,
      );
      asm.bind(slowPath);
      expectDisassembly(
        'ldp r0, r3, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'adds r4, r0, r2\n'
        'bcs +60\n'
        'cmp r3, r4\n'
        'bls +52\n'
        'str r4, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'str r1, [r0]\n'
        'str r5, [r0, #${vmOffsets.TypedDataBase_length_offset}]\n'
        'add r3, r0, #${vmOffsets.TypedData_payload_offset.toHexString()}\n'
        'str r3, [r0, #${vmOffsets.PointerBase_data_offset}]\n'
        'str zr, [r3], #8 !\n'
        'cmp r3, r4\n'
        'beq +16\n'
        'stp zr, zr, [r3], #16 !\n'
        'cmp r3, r4\n'
        'bcc -8\n'
        'add r0, r0, #0x1\n',
      );
    });
    test('inlineArrayAllocation - no field initialization', () {
      final slowPath = Label();
      asm.inlineArrayAllocation(
        R0,
        R1,
        R2,
        R3,
        R4,
        slowPath,
        initializeFields: false,
      );
      asm.bind(slowPath);
      expectDisassembly(
        'ldp r0, r3, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'adds r4, r0, r2\n'
        'bcs +24\n'
        'cmp r3, r4\n'
        'bls +16\n'
        'str r4, [thr, #${vmOffsets.Thread_top_offset}]\n'
        'str r1, [r0]\n'
        'add r0, r0, #0x1\n',
      );
    });
    test('branchIfRemembered', () {
      final rememberObject = Label();
      asm.branchIfRemembered(R0, rememberObject, tempReg);
      asm.bind(rememberObject);
      expectDisassembly(
        'and tmp, r0, ${vmOffsets.Page_kPageMask.toHexString()}\n'
        'ldr tmp, [tmp, #${vmOffsets.Page_survivor_end_offset}]\n'
        'cmp r0, tmp\n'
        'bcc +4\n',
      );
    });
    test('loadClassId', () {
      asm.loadClassId(R0, R0, canBeSmi: false);
      asm.loadClassId(R1, R5, canBeSmi: false);
      asm.loadClassId(R0, R0, canBeSmi: false, asTagged: true);
      asm.loadClassId(R1, R0, canBeSmi: true);
      asm.loadClassId(R0, R0, canBeSmi: true);
      asm.loadClassId(R1, R2, canBeSmi: true, asTagged: true);
      asm.loadClassId(R1, R1, canBeSmi: true, scratch: R2);
      asm.loadClassId(R3, R3, canBeSmi: true, asTagged: true, scratch: R2);
      final lowBit = vmOffsets.UntaggedObject_kClassIdTagPos;
      final highBit =
          vmOffsets.UntaggedObject_kClassIdTagPos +
          vmOffsets.UntaggedObject_kClassIdTagSize -
          1;
      expectDisassembly(
        // R0, R0, canBeSmi: false
        'ldr r0, [r0, #${vmOffsets.Object_tags_offset - heapObjectTag}]\n'
        'ubfm r0, r0, #$lowBit, #$highBit\n'
        // R1, R5, canBeSmi: false
        'ldr r1, [r5, #${vmOffsets.Object_tags_offset - heapObjectTag}]\n'
        'ubfm r1, r1, #$lowBit, #$highBit\n'
        // R0, R0, canBeSmi: false, asTagged: true
        'ldr r0, [r0, #${vmOffsets.Object_tags_offset - heapObjectTag}]\n'
        'ubfm r0, r0, #$lowBit, #$highBit\n'
        'lsl r0, r0, #${smiShift}\n'
        // R1, R0, canBeSmi: true
        'movz r1, #${ClassId.SmiCid.index.toHexString()}\n'
        'tbzw r0, #${smiBit}, +12\n'
        'ldr r1, [r0, #${vmOffsets.Object_tags_offset - heapObjectTag}]\n'
        'ubfm r1, r1, #$lowBit, #$highBit\n'
        // R0, R0, canBeSmi: true
        'mov r17, r0\n'
        'movz r0, #${ClassId.SmiCid.index.toHexString()}\n'
        'tbzw r17, #${smiBit}, +12\n'
        'ldr r0, [r17, #${vmOffsets.Object_tags_offset - heapObjectTag}]\n'
        'ubfm r0, r0, #$lowBit, #$highBit\n'
        // R1, R2, canBeSmi: true, asTagged: true
        'movz r1, #${(ClassId.SmiCid.index << smiShift).toHexString()}\n'
        'tbzw r2, #${smiBit}, +16\n'
        'ldr r1, [r2, #${vmOffsets.Object_tags_offset - heapObjectTag}]\n'
        'ubfm r1, r1, #$lowBit, #$highBit\n'
        'lsl r1, r1, #${smiShift}\n'
        // R1, R1, canBeSmi: true, scratch: R2
        'mov r2, r1\n'
        'movz r1, #${ClassId.SmiCid.index.toHexString()}\n'
        'tbzw r2, #${smiBit}, +12\n'
        'ldr r1, [r2, #${vmOffsets.Object_tags_offset - heapObjectTag}]\n'
        'ubfm r1, r1, #$lowBit, #$highBit\n'
        // R3, R3, canBeSmi: true, asTagged: true, scratch: R2
        'mov r2, r3\n'
        'movz r3, #${(ClassId.SmiCid.index << smiShift).toHexString()}\n'
        'tbzw r2, #${smiBit}, +16\n'
        'ldr r3, [r2, #${vmOffsets.Object_tags_offset - heapObjectTag}]\n'
        'ubfm r3, r3, #$lowBit, #$highBit\n'
        'lsl r3, r3, #${smiShift}\n',
      );
    });
    test('loadIsolateGroup', () {
      asm.loadIsolateGroup(R2);
      expectDisassembly(
        'ldr r2, [thr, #${vmOffsets.Thread_isolate_group_offset}]\n',
      );
    });
    test('loadClassById', () {
      asm.loadClassById(R2, R1);
      expectDisassembly(
        'ldr r2, [thr, #${vmOffsets.Thread_isolate_group_offset}]\n'
        'ldr r2, [r2, #${vmOffsets.IsolateGroup_cached_class_table_table_offset}]\n'
        'ldr r2, [r2, r1 uxtx scaled]\n',
      );
    });
    test('loadIndexed', () {
      asm.loadIndexed(R2, R1, R3, 0, OperandSize.s32);
      asm.loadIndexed(R2, R1, R3, 42, OperandSize.s32);
      asm.loadIndexed(R2, R1, R3, 4231, OperandSize.s32);
      asm.loadIndexed(R2, R1, R3, 0, OperandSize.s64);
      asm.loadIndexed(R2, R1, R3, 42, OperandSize.s64);
      asm.loadIndexed(R2, R1, R3, 4231, OperandSize.s64);
      expectDisassembly(
        'ldrsw r2, [r1, r3 uxtx scaled]\n'
        'add r2, r1, r3 lsl #2\n'
        'ldrsw r2, [r2, #42]\n'
        'add r2, r1, r3 lsl #2\n'
        'add r17, r2, #0x1000\n'
        'ldrsw r2, [r17, #135]\n'
        'ldr r2, [r1, r3 uxtx scaled]\n'
        'add r2, r1, r3 lsl #3\n'
        'ldr r2, [r2, #42]\n'
        'add r2, r1, r3 lsl #3\n'
        'add r17, r2, #0x1000\n'
        'ldr r2, [r17, #135]\n',
      );
    });
    test('loadAcquire', () {
      asm.loadAcquire(R2, R1, 0, OperandSize.s32);
      asm.loadAcquire(R2, R1, 42, OperandSize.s32);
      asm.loadAcquire(R2, R1, 4231, OperandSize.s32);
      asm.loadAcquire(R2, R1, 0, OperandSize.s64);
      asm.loadAcquire(R2, R1, 42, OperandSize.s64);
      asm.loadAcquire(R2, R1, 4231, OperandSize.s64);
      asm.loadAcquire(R2, R1, 0, OperandSize.s32, R3);
      asm.loadAcquire(R2, R1, 42, OperandSize.s32, R3);
      asm.loadAcquire(R2, R1, 4231, OperandSize.s32, R3);
      asm.loadAcquire(R2, R1, 0, OperandSize.s64, R3);
      asm.loadAcquire(R2, R1, 42, OperandSize.s64, R3);
      asm.loadAcquire(R2, R1, 4231, OperandSize.s64, R3);
      expectDisassembly(
        'ldarw r2, [r1]\n'
        'add r17, r1, #0x2a\n'
        'ldarw r2, [r17]\n'
        'movz r17, #0x1087\n'
        'add r17, r1, r17\n'
        'ldarw r2, [r17]\n'
        'ldar r2, [r1]\n'
        'add r17, r1, #0x2a\n'
        'ldar r2, [r17]\n'
        'movz r17, #0x1087\n'
        'add r17, r1, r17\n'
        'ldar r2, [r17]\n'
        'ldarw r2, [r1]\n'
        'add r3, r1, #0x2a\n'
        'ldarw r2, [r3]\n'
        'movz r3, #0x1087\n'
        'add r3, r1, r3\n'
        'ldarw r2, [r3]\n'
        'ldar r2, [r1]\n'
        'add r3, r1, #0x2a\n'
        'ldar r2, [r3]\n'
        'movz r3, #0x1087\n'
        'add r3, r1, r3\n'
        'ldar r2, [r3]\n',
      );
    });
    test('storeRelease', () {
      asm.storeRelease(R2, R1, 0, OperandSize.s32);
      asm.storeRelease(R2, R1, 42, OperandSize.s32);
      asm.storeRelease(R2, R1, 4231, OperandSize.s32);
      asm.storeRelease(R2, R1, 0, OperandSize.s64);
      asm.storeRelease(R2, R1, 42, OperandSize.s64);
      asm.storeRelease(R2, R1, 4231, OperandSize.s64);
      asm.storeRelease(R2, R1, 0, OperandSize.s32, R3);
      asm.storeRelease(R2, R1, 42, OperandSize.s32, R3);
      asm.storeRelease(R2, R1, 4231, OperandSize.s32, R3);
      asm.storeRelease(R2, R1, 0, OperandSize.s64, R3);
      asm.storeRelease(R2, R1, 42, OperandSize.s64, R3);
      asm.storeRelease(R2, R1, 4231, OperandSize.s64, R3);
      expectDisassembly(
        'stlrw r2, [r1]\n'
        'add r17, r1, #0x2a\n'
        'stlrw r2, [r17]\n'
        'movz r17, #0x1087\n'
        'add r17, r1, r17\n'
        'stlrw r2, [r17]\n'
        'stlr r2, [r1]\n'
        'add r17, r1, #0x2a\n'
        'stlr r2, [r17]\n'
        'movz r17, #0x1087\n'
        'add r17, r1, r17\n'
        'stlr r2, [r17]\n'
        'stlrw r2, [r1]\n'
        'add r3, r1, #0x2a\n'
        'stlrw r2, [r3]\n'
        'movz r3, #0x1087\n'
        'add r3, r1, r3\n'
        'stlrw r2, [r3]\n'
        'stlr r2, [r1]\n'
        'add r3, r1, #0x2a\n'
        'stlr r2, [r3]\n'
        'movz r3, #0x1087\n'
        'add r3, r1, r3\n'
        'stlr r2, [r3]\n',
      );
    });
    test('combineHashes', () {
      asm.combineHashes(R0, R7);
      expectDisassembly(
        'addw r0, r0, r7\n'
        'addw r0, r0, r0 lsl #10\n'
        'eorw r0, r0, r0 lsr #6\n',
      );
    });
    test('finalizeHash', () {
      asm.finalizeHash(30, R0);
      expectDisassembly(
        'addw r0, r0, r0 lsl #3\n'
        'eorw r0, r0, r0 lsr #11\n'
        'addw r0, r0, r0 lsl #15\n'
        'andws r0, r0, 0x3fffffff\n'
        'cinc r0, r0, eq\n',
      );
    });
    test('finalizeHash - 32 bits', () {
      asm.finalizeHash(32, R0);
      expectDisassembly(
        'addw r0, r0, r0 lsl #3\n'
        'eorw r0, r0, r0 lsr #11\n'
        'addws r0, r0, r0 lsl #15\n'
        'cinc r0, r0, eq\n',
      );
    });
  });

  group('instruction', () {
    test('add', () {
      asm.add(R0, R0, R1);
      asm.add(R0, R0, ShiftedRegOperand(R1, .LSL, 1));
      asm.add(R2, ZR, ShiftedRegOperand(R1, .LSR, 8));
      asm.add(R0, R0, ShiftedRegOperand(R1, .ASR, 63));
      asm.add(R1, ZR, ShiftedRegOperand(R1, .LSL, 3), .s32);
      asm.addw(R0, R0, ShiftedRegOperand(R1, .ASR, 3));
      asm.add(R0, R0, ExtRegOperand(R1, .SXTW, 0));
      asm.add(R0, R1, ExtRegOperand(R1, .UXTX, 3));
      asm.add(R0, SP, ExtRegOperand(R1, .UXTX, 0));
      asm.add(R0, R1, Immediate(42));
      asm.add(SP, SP, Immediate(16));
      expectDisassembly(
        'add r0, r0, r1\n'
        'add r0, r0, r1 lsl #1\n'
        'add r2, zr, r1 lsr #8\n'
        'add r0, r0, r1 asr #63\n'
        'addw r1, zr, r1 lsl #3\n'
        'addw r0, r0, r1 asr #3\n'
        'add r0, r0, r1 sxtw\n'
        'add r0, r1, r1 uxtx 3\n'
        'add r0, csp, r1 uxtx 0\n'
        'add r0, r1, #0x2a\n'
        'add csp, csp, #0x10\n',
      );
      expectThrows(() {
        asm.add(R0, R0, SP);
      });
      expectThrows(() {
        asm.add(R0, R0, ShiftedRegOperand(SP, .LSL, 1));
      });
      expectThrows(() {
        asm.add(R0, R0, ShiftedRegOperand(R1, .LSL, 64));
      });
      expectThrows(() {
        asm.add(R0, R0, ShiftedRegOperand(R1, .LSL, 32), .s32);
      });
      expectThrows(() {
        asm.add(R0, R0, ShiftedRegOperand(R1, .LSL, -1));
      });
      expectThrows(() {
        asm.add(R0, R0, ExtRegOperand(SP, .UXTX, 0));
      });
      expectThrows(() {
        asm.add(R0, R0, ExtRegOperand(R1, .UXTX, 5));
      });
      expectThrows(() {
        asm.add(R0, R0, ExtRegOperand(R1, .UXTX, -1));
      });
      expectThrows(() {
        asm.add(R0, ZR, ExtRegOperand(R1, .UXTX, 0));
      });
      expectThrows(() {
        asm.add(R0, R0, Immediate(4097));
      });
      expectThrows(() {
        asm.add(R0, R0, Immediate(-1));
      });
      expectThrows(() {
        asm.add(R0, R0, R1, .s8);
      });
    });

    test('adds', () {
      asm.adds(tempReg, R2, R1);
      asm.adds(tempReg, R2, R1, .s32);
      expectDisassembly(
        'adds tmp, r2, r1\n'
        'addws tmp, r2, r1\n',
      );
      expectThrows(() {
        asm.adds(R0, R0, SP);
      });
      expectThrows(() {
        asm.adds(SP, R0, ExtRegOperand(R1, .UXTX, 0));
      });
    });

    test('sub', () {
      asm.sub(R3, R0, R1);
      asm.sub(R3, ZR, R0);
      asm.sub(R1, ZR, ShiftedRegOperand(R1, .LSL, 1), .s32);
      asm.sub(R0, R0, ExtRegOperand(R1, .UXTB, 0));
      asm.subw(R0, R1, Immediate(42));
      asm.sub(SP, SP, Immediate(16));
      expectDisassembly(
        'sub r3, r0, r1\n'
        'neg r3, r0\n'
        'negw r1, r1 lsl #1\n'
        'sub r0, r0, r1 uxtb\n'
        'subw r0, r1, #0x2a\n'
        'sub csp, csp, #0x10\n',
      );
    });

    test('subs', () {
      asm.subs(tempReg, R2, R0);
      asm.subs(R1, R1, R1, .s32);
      expectDisassembly(
        'subs tmp, r2, r0\n'
        'subws r1, r1, r1\n',
      );
    });

    test('cmp', () {
      asm.cmp(R0, ExtRegOperand(R0, .SXTW, 0));
      expectDisassembly('cmp r0, r0 sxtw\n');
    });

    test('cmn', () {
      asm.cmn(SP, Immediate(32));
      expectDisassembly('cmn csp, #0x20\n');
    });

    test('adc', () {
      asm.adc(R1, R2, R3);
      asm.adc(tempReg, ZR, R0, .s32);
      expectDisassembly(
        'adc r1, r2, r3\n'
        'adcw tmp, zr, r0\n',
      );
      expectThrows(() {
        asm.adds(R0, R0, SP);
      });
      expectThrows(() {
        asm.adds(R0, R0, R1, .u16);
      });
    });

    test('adcs', () {
      asm.adcs(tempReg, R2, R0);
      asm.adcsw(R0, ZR, R1);
      expectDisassembly(
        'adcs tmp, r2, r0\n'
        'adcws r0, zr, r1\n',
      );
    });

    test('sbc', () {
      asm.sbc(R0, R1, R2);
      asm.sbc(tempReg, R0, ZR, .s32);
      expectDisassembly(
        'sbc r0, r1, r2\n'
        'sbcw tmp, r0, zr\n',
      );
    });

    test('sbcs', () {
      asm.sbcs(tempReg, R0, R0);
      asm.sbcs(R1, ZR, R0, .s32);
      expectDisassembly(
        'sbcs tmp, r0, r0\n'
        'sbcws r1, zr, r0\n',
      );
    });

    test('madd', () {
      asm.madd(R0, R1, R2, R3);
      asm.madd(R0, R0, R0, R0, .s32);
      expectDisassembly(
        'madd r0, r1, r2, r3\n'
        'maddw r0, r0, r0, r0\n',
      );
      expectThrows(() {
        asm.madd(SP, R1, R2, R3);
      });
      expectThrows(() {
        asm.madd(R0, SP, R2, R3);
      });
      expectThrows(() {
        asm.madd(R0, R1, SP, R3);
      });
      expectThrows(() {
        asm.madd(R0, R1, R2, SP);
      });
    });

    test('mul', () {
      asm.mul(R1, R2, R3);
      asm.mul(R0, R0, R1, .u32);
      expectDisassembly(
        'mul r1, r2, r3\n'
        'mulw r0, r0, r1\n',
      );
      expectThrows(() {
        asm.mul(SP, R2, R3);
      });
      expectThrows(() {
        asm.mul(R1, SP, R3);
      });
      expectThrows(() {
        asm.mul(R1, R2, SP);
      });
    });

    test('msub', () {
      asm.msub(R0, R1, R2, R3);
      asm.msub(R0, R0, R0, R0, .s32);
      expectDisassembly(
        'msub r0, r1, r2, r3\n'
        'msubw r0, r0, r0, r0\n',
      );
      expectThrows(() {
        asm.msub(SP, R1, R2, R3);
      });
      expectThrows(() {
        asm.msub(R0, SP, R2, R3);
      });
      expectThrows(() {
        asm.msub(R0, R1, SP, R3);
      });
      expectThrows(() {
        asm.msub(R0, R1, R2, SP);
      });
    });

    test('umulh', () {
      asm.umulh(R1, R2, R3);
      asm.umulh(R0, R0, R0);
      expectDisassembly(
        'umulh r1, r2, r3\n'
        'umulh r0, r0, r0\n',
      );
      expectThrows(() {
        asm.umulh(SP, R2, R3);
      });
      expectThrows(() {
        asm.umulh(R1, SP, R3);
      });
      expectThrows(() {
        asm.umulh(R1, R2, SP);
      });
    });

    test('csel', () {
      asm.csel(R0, R1, R2, .greater);
      asm.csel(R1, ZR, R0, .unsignedLessOrEqual);
      asm.csel(R1, R1, R3, .notEqual, .s32);
      expectDisassembly(
        'csel r0, r1, r2, gt\n'
        'csel r1, zr, r0, ls\n'
        'cselw r1, r1, r3, ne\n',
      );
      expectThrows(() {
        asm.csel(SP, R1, R2, .greater);
      });
      expectThrows(() {
        asm.csel(R0, SP, R2, .greater);
      });
      expectThrows(() {
        asm.csel(R0, R1, SP, .greater);
      });
    });

    test('csinc', () {
      asm.csinc(R0, R1, R2, .less);
      asm.csinc(R1, ZR, R0, .noOverflow);
      asm.csinc(R1, R1, R3, .unsignedGreater, .s32);
      expectDisassembly(
        'csinc r0, r1, r2, lt\n'
        'csinc r1, zr, r0, vc\n'
        'csincw r1, r1, r3, hi\n',
      );
      expectThrows(() {
        asm.csinc(SP, R1, R2, .less);
      });
      expectThrows(() {
        asm.csinc(R0, SP, R2, .less);
      });
      expectThrows(() {
        asm.csinc(R0, R1, SP, .less);
      });
    });

    test('cinc', () {
      asm.cinc(R0, R1, .equal);
      asm.cinc(R2, R3, .less);
      asm.cinc(R4, R4, .notEqual, .s32);
      expectDisassembly(
        'cinc r0, r1, eq\n'
        'cinc r2, r3, lt\n'
        'cincw r4, r4, ne\n',
      );
      expectThrows(() {
        asm.cinc(SP, R1, .equal);
      });
      expectThrows(() {
        asm.cinc(R0, SP, .equal);
      });
      expectThrows(() {
        asm.cinc(R0, R1, .unconditional);
      });
    });

    test('cset', () {
      asm.cset(R0, .greater);
      asm.cset(R1, .unsignedLessOrEqual);
      asm.cset(R2, .equal, .s32);
      expectDisassembly(
        'cset r0, gt\n'
        'cset r1, ls\n'
        'csetw r2, eq\n',
      );
      expectThrows(() {
        asm.cset(SP, .greater);
      });
      expectThrows(() {
        asm.cset(R0, .greater, .u8);
      });
      expectThrows(() {
        asm.cset(R0, .unconditional);
      });
    });

    test('csinv', () {
      asm.csinv(R5, R6, R7, .negative);
      asm.csinv(R1, ZR, R0, .equal);
      asm.csinv(R1, R1, R3, .lessOrEqual, .s32);
      expectDisassembly(
        'csinv r5, r6, r7, mi\n'
        'csinv r1, zr, r0, eq\n'
        'csinvw r1, r1, r3, le\n',
      );
      expectThrows(() {
        asm.csinv(SP, R1, R2, .negative);
      });
      expectThrows(() {
        asm.csinv(R0, SP, R2, .negative);
      });
      expectThrows(() {
        asm.csinv(R0, R1, SP, .negative);
      });
    });

    test('csetm', () {
      asm.csetm(R0, .greater);
      asm.csetm(R1, .unsignedLessOrEqual);
      asm.csetm(R2, .noOverflow, .s32);
      expectDisassembly(
        'csetm r0, gt\n'
        'csetm r1, ls\n'
        'csetmw r2, vc\n',
      );
      expectThrows(() {
        asm.csetm(SP, .greater);
      });
      expectThrows(() {
        asm.csetm(R0, .greater, .u8);
      });
      expectThrows(() {
        asm.csetm(R0, .unconditional);
      });
    });

    test('csneg', () {
      asm.csneg(R5, R6, R7, .greaterOrEqual);
      asm.csneg(R1, ZR, R0, .unsignedLess);
      asm.csneg(R1, R1, R3, .positiveOrZero, .s32);
      expectDisassembly(
        'csneg r5, r6, r7, ge\n'
        'csneg r1, zr, r0, cc\n'
        'csnegw r1, r1, r3, pl\n',
      );
      expectThrows(() {
        asm.csneg(SP, R1, R2, .negative);
      });
      expectThrows(() {
        asm.csneg(R0, SP, R2, .negative);
      });
      expectThrows(() {
        asm.csneg(R0, R1, SP, .negative);
      });
    });

    test('cneg', () {
      asm.cneg(R5, R6, .less);
      asm.cneg(R0, R0, .unsignedGreater, .s32);
      expectDisassembly(
        'cneg r5, r6, lt\n'
        'cnegw r0, r0, hi\n',
      );
      expectThrows(() {
        asm.cneg(SP, R0, .less);
      });
      expectThrows(() {
        asm.cneg(R0, SP, .less);
      });
      expectThrows(() {
        asm.cneg(R0, R0, .unconditional);
      });
    });

    test('ubfx', () {
      asm.ubfx(R0, R1, 4, 8);
      expectDisassembly('ubfm r0, r1, #4, #11\n');
      expectThrows(() {
        asm.ubfx(R0, R1, -1, 8);
      });
      expectThrows(() {
        asm.ubfx(R0, R1, 62, 3);
      });
    });

    test('sbfx', () {
      asm.sbfx(R0, R1, 4, 8);
      expectDisassembly('sbfm r0, r1, #4, #11\n');
      expectThrows(() {
        asm.sbfx(R0, R1, 0, -1);
      });
    });

    test('bfi', () {
      asm.bfi(R0, R1, 12, 5);
      expectDisassembly('bfm r0, r1, #52, #4\n');
      expectThrows(() {
        asm.bfi(R0, R1, 12, 65);
      });
    });

    test('ubfiz', () {
      asm.ubfiz(R0, R1, 1, 30);
      asm.ubfiz(R0, R1, 0, 32);
      expectDisassembly(
        'ubfm r0, r1, #63, #29\n'
        'ubfm r0, r1, #0, #31\n',
      );
      expectThrows(() {
        asm.ubfiz(R0, R1, 3, 34, .s32);
      });
    });

    test('bfxil', () {
      asm.bfxil(R0, R1, 4, 8);
      expectDisassembly('bfm r0, r1, #4, #11\n');
      expectThrows(() {
        asm.bfxil(R0, SP, 4, 8);
      });
    });

    test('sbfiz', () {
      asm.sbfiz(R0, R1, 4, 12);
      expectDisassembly('sbfm r0, r1, #60, #11\n');
    });

    test('sxtb', () {
      asm.sxtb(R1, R2);
      expectDisassembly('sxtb r1, r2\n');
      expectThrows(() {
        asm.sxtb(SP, R2);
      });
    });

    test('sxth', () {
      asm.sxth(R1, R2);
      expectDisassembly('sxth r1, r2\n');
      expectThrows(() {
        asm.sxtb(R1, SP);
      });
    });

    test('sxtw', () {
      asm.sxtw(R1, R2);
      expectDisassembly('sxtw r1, r2\n');
    });

    test('uxtb', () {
      asm.uxtb(R1, R2);
      expectDisassembly('uxtb r1, r2\n');
    });

    test('uxth', () {
      asm.uxth(R1, R2);
      expectDisassembly('uxth r1, r2\n');
    });

    test('asr', () {
      asm.asr(R0, R1, 0);
      asm.asr(R0, R1, 0, .s32);
      asm.asr(R1, R2, 1);
      asm.asr(R1, R2, 1, .s32);
      asm.asr(R4, R2, 31, .s32);
      asm.asr(R4, R2, 63);
      expectDisassembly(
        'mov r0, r1\n'
        'movw r0, r1\n'
        'asr r1, r2, #1\n'
        'asrw r1, r2, #1\n'
        'asrw r4, r2, #31\n'
        'asr r4, r2, #63\n',
      );
      expectThrows(() {
        asm.asr(R4, R2, -1);
      });
      expectThrows(() {
        asm.asr(R4, R2, 64);
      });
      expectThrows(() {
        asm.asr(R4, R2, 32, .s32);
      });
      expectThrows(() {
        asm.asr(SP, R2, 1);
      });
      expectThrows(() {
        asm.asr(R4, SP, 1);
      });
    });

    test('lsl', () {
      asm.lsl(R0, R1, 0);
      asm.lsl(R0, R1, 0, .s32);
      asm.lsl(R1, R2, 1);
      asm.lsl(R1, R2, 1, .s32);
      asm.lsl(R4, R2, 31, .s32);
      asm.lsl(R4, R2, 63);
      expectDisassembly(
        'mov r0, r1\n'
        'movw r0, r1\n'
        'lsl r1, r2, #1\n'
        'lslw r1, r2, #1\n'
        'lslw r4, r2, #31\n'
        'lsl r4, r2, #63\n',
      );
      expectThrows(() {
        asm.lsl(R4, R2, -1);
      });
      expectThrows(() {
        asm.lsl(R4, R2, 64);
      });
      expectThrows(() {
        asm.lsl(R4, R2, 32, .s32);
      });
      expectThrows(() {
        asm.lsl(SP, R2, 1);
      });
      expectThrows(() {
        asm.lsl(R4, SP, 1);
      });
    });

    test('lsr', () {
      asm.lsr(R0, R1, 0);
      asm.lsr(R0, R1, 0, .s32);
      asm.lsr(R1, R2, 1);
      asm.lsr(R1, R2, 1, .s32);
      asm.lsr(R4, R2, 31, .s32);
      asm.lsr(R4, R2, 63);
      expectDisassembly(
        'mov r0, r1\n'
        'movw r0, r1\n'
        'lsr r1, r2, #1\n'
        'lsrw r1, r2, #1\n'
        'lsrw r4, r2, #31\n'
        'lsr r4, r2, #63\n',
      );
      expectThrows(() {
        asm.lsr(R4, R2, -1);
      });
      expectThrows(() {
        asm.lsr(R4, R2, 64);
      });
      expectThrows(() {
        asm.lsr(R4, R2, 32, .s32);
      });
      expectThrows(() {
        asm.lsr(SP, R2, 1);
      });
      expectThrows(() {
        asm.lsr(R4, SP, 1);
      });
    });

    test('asrv', () {
      asm.asrv(R0, R1, R2);
      asm.asrv(R3, R4, R5, .s32);
      expectDisassembly(
        'asr r0, r1, r2\n'
        'asrw r3, r4, r5\n',
      );
      expectThrows(() {
        asm.asrv(SP, R1, R2);
      });
      expectThrows(() {
        asm.asrv(R0, SP, R2);
      });
      expectThrows(() {
        asm.asrv(R0, R1, SP);
      });
    });

    test('lslv', () {
      asm.lslv(R0, R1, R2);
      asm.lslv(R3, R4, R5, .s32);
      expectDisassembly(
        'lsl r0, r1, r2\n'
        'lslw r3, r4, r5\n',
      );
      expectThrows(() {
        asm.lslv(SP, R1, R2);
      });
      expectThrows(() {
        asm.lslv(R0, SP, R2);
      });
      expectThrows(() {
        asm.lslv(R0, R1, SP);
      });
    });

    test('lsrv', () {
      asm.lsrv(R0, R1, R2);
      asm.lsrv(R3, R4, R5, .s32);
      expectDisassembly(
        'lsr r0, r1, r2\n'
        'lsrw r3, r4, r5\n',
      );
      expectThrows(() {
        asm.lsrv(SP, R1, R2);
      });
      expectThrows(() {
        asm.lsrv(R0, SP, R2);
      });
      expectThrows(() {
        asm.lsrv(R0, R1, SP);
      });
    });

    test('sdiv', () {
      asm.sdiv(R0, R1, R2);
      asm.sdiv(R3, R4, R5, .s32);
      expectDisassembly(
        'sdiv r0, r1, r2\n'
        'sdivw r3, r4, r5\n',
      );
      expectThrows(() {
        asm.sdiv(SP, R1, R2);
      });
      expectThrows(() {
        asm.sdiv(R0, SP, R2);
      });
      expectThrows(() {
        asm.sdiv(R0, R1, SP);
      });
    });

    test('clz', () {
      asm.clz(R0, R0);
      asm.clz(R1, R2, .s32);
      expectDisassembly(
        'clz r0, r0\n'
        'clzw r1, r2\n',
      );
      expectThrows(() {
        asm.clz(SP, R0);
      });
      expectThrows(() {
        asm.clz(R0, SP);
      });
      expectThrows(() {
        asm.clz(R0, R0, .s8);
      });
    });

    test('and', () {
      asm.and(R0, R1, R2);
      asm.and(R0, R0, Immediate(-512));
      asm.andw(R0, R0, Immediate(-512));
      asm.and(SP, R0, Immediate(-16));
      expectDisassembly(
        'and r0, r1, r2\n'
        'and r0, r0, 0xfffffffffffffe00\n'
        'andw r0, r0, 0xfffffe00\n'
        'and csp, r0, 0xfffffffffffffff0\n',
      );
      expectThrows(() {
        asm.and(R0, R1, Immediate(0));
      });
      expectThrows(() {
        asm.and(R0, R1, Immediate(0x1101111));
      });
    });

    test('ands', () {
      asm.ands(ZR, R1, R2);
      asm.ands(R0, R0, Immediate(-512));
      asm.ands(R0, R0, Immediate(-512), .s32);
      expectDisassembly(
        'tst r1, r2\n'
        'ands r0, r0, 0xfffffffffffffe00\n'
        'andws r0, r0, 0xfffffe00\n',
      );
      expectThrows(() {
        asm.ands(SP, R0, Immediate(-16));
      });
    });

    test('eor', () {
      asm.eor(R0, R1, R2);
      asm.eor(R0, R0, Immediate(0xff00));
      asm.eor(R0, R0, Immediate(0xff00), .s32);
      expectDisassembly(
        'eor r0, r1, r2\n'
        'eor r0, r0, 0xff00\n'
        'eorw r0, r0, 0xff00\n',
      );
    });

    test('orr', () {
      asm.orr(R0, R1, R2);
      asm.orr(R0, R0, Immediate(0xff00));
      expectDisassembly(
        'orr r0, r1, r2\n'
        'orr r0, r0, 0xff00\n',
      );
    });

    test('bic', () {
      asm.bic(R0, R1, ZR);
      asm.bic(R0, R1, ShiftedRegOperand(R1, .LSR, 3));
      asm.bicw(R0, R1, ZR);
      expectDisassembly(
        'bic r0, r1, zr\n'
        'bic r0, r1, r1 lsr #3\n'
        'bicw r0, r1, zr\n',
      );
    });

    test('bics', () {
      asm.bics(R0, ZR, R0);
      asm.bics(R0, R1, ShiftedRegOperand(R0, .ASR, 16));
      expectDisassembly(
        'bics r0, zr, r0\n'
        'bics r0, r1, r0 asr #16\n',
      );
    });

    test('eon', () {
      asm.eon(R0, R0, R1);
      asm.eon(R0, R0, ShiftedRegOperand(R1, .LSL, 15));
      asm.eon(R0, R0, ShiftedRegOperand(R1, .LSL, 15), .s32);
      expectDisassembly(
        'eon r0, r0, r1\n'
        'eon r0, r0, r1 lsl #15\n'
        'eonw r0, r0, r1 lsl #15\n',
      );
    });

    test('orn', () {
      asm.orn(R3, R2, R1);
      asm.ornw(R3, R2, R1);
      asm.orn(R3, R2, ShiftedRegOperand(R4, .ROR, 2));
      expectDisassembly(
        'orn r3, r2, r1\n'
        'ornw r3, r2, r1\n'
        'orn r3, r2, r4 ror #2\n',
      );
    });

    test('mov', () {
      asm.mov(R1, R0);
      asm.mov(R0, R1, .s32);
      asm.mov(R0, ZR);
      expectDisassembly(
        'mov r1, r0\n'
        'movw r0, r1\n'
        'mov r0, zr\n',
      );
      expectThrows(() {
        asm.mov(R1, R0, .s8);
      });
    });

    test('movz', () {
      asm.movz(R0, 42, 0);
      asm.movz(R0, 42, 16);
      asm.movz(R0, 42, 32);
      asm.movz(R0, 42, 48);
      asm.movz(R0, 0x8000, 0);
      expectDisassembly(
        'movz r0, #0x2a\n'
        'movz r0, #0x2a lsl 16\n'
        'movz r0, #0x2a lsl 32\n'
        'movz r0, #0x2a lsl 48\n'
        'movz r0, #0x8000\n',
      );
      expectThrows(() {
        asm.movz(R0, 42, 15);
      });
      expectThrows(() {
        asm.movz(R0, -1, 0);
      });
      expectThrows(() {
        asm.movz(R0, 0x10000, 0);
      });
      expectThrows(() {
        asm.movz(SP, 42, 0);
      });
    });

    test('movn', () {
      asm.movn(R0, 42, 0);
      asm.movn(R0, 42, 16);
      asm.movn(R0, 42, 32);
      asm.movn(R0, 42, 48);
      expectDisassembly(
        'movn r0, #0x2a\n'
        'movn r0, #0x2a lsl 16\n'
        'movn r0, #0x2a lsl 32\n'
        'movn r0, #0x2a lsl 48\n',
      );
    });

    test('movk', () {
      asm.movk(R0, 42, 0);
      asm.movk(R0, 42, 16);
      asm.movk(R0, 42, 32);
      asm.movk(R0, 42, 48);
      expectDisassembly(
        'movk r0, #0x2a\n'
        'movk r0, #0x2a lsl 16\n'
        'movk r0, #0x2a lsl 32\n'
        'movk r0, #0x2a lsl 48\n',
      );
    });

    test('ldr', () {
      asm.ldr(R0, RegOffsetAddress(R1, 7));
      asm.ldr(R0, RegOffsetAddress(R1, 7), .u32);
      asm.ldr(R0, RegOffsetAddress(R1, 7), .s32);
      asm.ldr(R0, RegOffsetAddress(R1, 7), .u16);
      asm.ldr(R0, RegOffsetAddress(R1, 7), .s16);
      asm.ldr(R0, RegOffsetAddress(R1, 7), .u8);
      asm.ldr(R0, RegOffsetAddress(R1, 7), .s8);
      asm.ldr(R0, RegOffsetAddress(SP, 4096));
      asm.ldr(R0, WritebackRegOffsetAddress(R1, 16, isPostIndexed: true));
      asm.ldr(R0, WritebackRegOffsetAddress(R1, -8, isPostIndexed: false));
      asm.ldr(R0, RegExtRegAddress(R0, R1, .UXTX, scaled: true));
      asm.ldr(R0, RegExtRegAddress(SP, R1, .SXTW, scaled: true), .s32);
      asm.ldr(R0, RegExtRegAddress(R2, R3, .UXTW, scaled: false), .u16);
      asm.ldr(R1, RegExtRegAddress(R5, R4, .SXTX, scaled: false), .s8);
      expectDisassembly(
        'ldr r0, [r1, #7]\n'
        'ldrw r0, [r1, #7]\n'
        'ldrsw r0, [r1, #7]\n'
        'ldrh r0, [r1, #7]\n'
        'ldrsh r0, [r1, #7]\n'
        'ldrb r0, [r1, #7]\n'
        'ldrsb r0, [r1, #7]\n'
        'ldr r0, [csp, #4096]\n'
        'ldr r0, [r1], #16 !\n'
        'ldr r0, [r1, #-8]!\n'
        'ldr r0, [r0, r1 uxtx scaled]\n'
        'ldrsw r0, [csp, r1 sxtw scaled]\n'
        'ldrh r0, [r2, r3 uxtw]\n'
        'ldrsb r1, [r5, r4 sxtx]\n',
      );
      expectThrows(() {
        asm.ldr(R0, RegOffsetAddress(R1, 32768));
      });
      expectThrows(() {
        asm.ldr(R0, RegOffsetAddress(R1, 4097));
      });
      expectThrows(() {
        asm.ldr(R0, RegOffsetAddress(R1, -512));
      });
      expectThrows(() {
        asm.ldr(SP, RegOffsetAddress(R1, 8));
      });
      expectThrows(() {
        asm.ldr(R0, WritebackRegOffsetAddress(R1, 512, isPostIndexed: true));
      });
      expectThrows(() {
        asm.ldr(R0, WritebackRegOffsetAddress(R1, -513, isPostIndexed: false));
      });
      expectThrows(() {
        asm.ldr(R0, WritebackRegOffsetAddress(R0, 8, isPostIndexed: false));
      });
      expectThrows(() {
        asm.ldr(R0, WritebackRegOffsetAddress(R0, 8, isPostIndexed: true));
      });
      expectThrows(() {
        asm.ldr(R0, RegOffsetAddress(R1, 0), .simd128);
      });
      expectThrows(() {
        asm.ldr(SP, RegExtRegAddress(R0, R1, .UXTX, scaled: true));
      });
      expectThrows(() {
        asm.ldr(R0, RegExtRegAddress(R0, SP, .UXTX, scaled: true));
      });
      expectThrows(() {
        asm.ldr(R0, RegExtRegAddress(R0, R1, .UXTB, scaled: true));
      });
    });

    test('str', () {
      asm.str(ZR, RegOffsetAddress(SP, -8));
      asm.str(R1, RegOffsetAddress(R0, 7));
      asm.str(R0, RegOffsetAddress(R1, 7), .s32);
      asm.str(R0, RegOffsetAddress(R1, 7), .s16);
      asm.str(R0, RegOffsetAddress(R1, 7), .s8);
      asm.str(R0, WritebackRegOffsetAddress(R1, -32, isPostIndexed: true));
      asm.str(R0, WritebackRegOffsetAddress(R1, 8, isPostIndexed: false));
      expectDisassembly(
        'str zr, [csp, #-8]\n'
        'str r1, [r0, #7]\n'
        'strw r0, [r1, #7]\n'
        'strh r0, [r1, #7]\n'
        'strb r0, [r1, #7]\n'
        'str r0, [r1], #-32 !\n'
        'str r0, [r1, #8]!\n',
      );
      expectThrows(() {
        asm.str(R0, RegOffsetAddress(R1, 32768));
      });
      expectThrows(() {
        asm.str(R0, RegOffsetAddress(R1, 4097));
      });
      expectThrows(() {
        asm.str(R0, RegOffsetAddress(R1, -512));
      });
      expectThrows(() {
        asm.str(SP, RegOffsetAddress(R1, 8));
      });
      expectThrows(() {
        asm.str(R0, RegOffsetAddress(ZR, 8));
      });
      expectThrows(() {
        asm.str(R0, WritebackRegOffsetAddress(R1, 512, isPostIndexed: true));
      });
      expectThrows(() {
        asm.str(R0, WritebackRegOffsetAddress(R1, -513, isPostIndexed: false));
      });
      expectThrows(() {
        asm.str(R0, WritebackRegOffsetAddress(R0, 8, isPostIndexed: false));
      });
      expectThrows(() {
        asm.str(R0, WritebackRegOffsetAddress(R0, 8, isPostIndexed: true));
      });
      expectThrows(() {
        asm.str(R0, RegOffsetAddress(R1, 0), .simd128);
      });
    });

    test('ldar', () {
      asm.ldar(R0, R1);
      asm.ldar(R2, SP);
      asm.ldar(R3, R4, .u32);
      asm.ldar(R4, SP, .u16);
      asm.ldar(R5, R0, .u8);
      expectDisassembly(
        'ldar r0, [r1]\n'
        'ldar r2, [csp]\n'
        'ldarw r3, [r4]\n'
        'ldarh r4, [csp]\n'
        'ldarb r5, [r0]\n',
      );
      expectThrows(() {
        asm.ldar(R0, ZR);
      });
      expectThrows(() {
        asm.ldar(R0, R1, .simd128);
      });
    });

    test('stlr', () {
      asm.stlr(R0, R1);
      asm.stlr(R2, SP);
      asm.stlr(R3, R4, .s32);
      asm.stlr(R4, SP, .u16);
      asm.stlr(R5, R0, .u8);
      expectDisassembly(
        'stlr r0, [r1]\n'
        'stlr r2, [csp]\n'
        'stlrw r3, [r4]\n'
        'stlrh r4, [csp]\n'
        'stlrb r5, [r0]\n',
      );
      expectThrows(() {
        asm.stlr(R0, ZR);
      });
      expectThrows(() {
        asm.stlr(R0, R1, .simd128);
      });
    });

    test('ldxr', () {
      asm.ldxr(R0, R1);
      asm.ldxr(R2, SP);
      asm.ldxr(R3, R4, .u32);
      asm.ldxr(R0, R1, .u16);
      asm.ldxr(R2, R3, .u8);
      expectDisassembly(
        'ldxr r0, [r1]\n'
        'ldxr r2, [csp]\n'
        'ldxrw r3, [r4]\n'
        'ldxrh r0, [r1]\n'
        'ldxrb r2, [r3]\n',
      );
      expectThrows(() {
        asm.ldxr(SP, R1);
      });
      expectThrows(() {
        asm.ldxr(R0, ZR);
      });
      expectThrows(() {
        asm.ldxr(R0, R1, .s32);
      });
      expectThrows(() {
        asm.ldxr(R0, R1, .s16);
      });
      expectThrows(() {
        asm.ldxr(R0, R1, .s8);
      });
    });

    test('stxr', () {
      asm.stxr(R0, R1, R2);
      asm.stxr(R3, R4, SP);
      asm.stxr(ZR, R4, SP);
      asm.stxr(R0, R1, R2, .u32);
      asm.stxr(R0, R1, R2, .s16);
      asm.stxr(R0, R1, R2, .u8);
      expectDisassembly(
        'stxr r0, r1, [r2]\n'
        'stxr r3, r4, [csp]\n'
        'stxr zr, r4, [csp]\n'
        'stxrw r0, r1, [r2]\n'
        'stxrh r0, r1, [r2]\n'
        'stxrb r0, r1, [r2]\n',
      );
      expectThrows(() {
        asm.stxr(SP, R1, R2);
      });
      expectThrows(() {
        asm.stxr(R0, SP, R2);
      });
      expectThrows(() {
        asm.stxr(R0, R1, ZR);
      });
      expectThrows(() {
        asm.stxr(R0, R0, R2);
      });
      expectThrows(() {
        asm.stxr(R0, R1, R0);
      });
    });

    test('clrex', () {
      asm.clrex();
      expectDisassembly('clrex\n');
    });

    test('fldr', () {
      asm.fldr(V0, RegOffsetAddress(R1, 7));
      asm.fldr(V1, RegOffsetAddress(R1, 7), .s16);
      asm.fldr(V2, RegOffsetAddress(R1, 32), .s32);
      asm.fldr(V3, RegOffsetAddress(R1, -5), .s64);
      asm.fldr(V4, RegOffsetAddress(SP, 32768), .simd128);
      asm.fldr(V0, RegExtRegAddress(R0, R1, .UXTX, scaled: true));
      asm.fldr(V31, RegExtRegAddress(SP, R0, .SXTW, scaled: false), .s32);
      asm.fldr(V5, WritebackRegOffsetAddress(R1, 16, isPostIndexed: true));
      asm.fldr(
        V6,
        WritebackRegOffsetAddress(R1, -8, isPostIndexed: false),
        .simd128,
      );
      asm.fldr(V0, WritebackRegOffsetAddress(R0, 8, isPostIndexed: true), .s32);
      expectDisassembly(
        'fldrd v0, [r1, #7]\n'
        'fldrh v1, [r1, #7]\n'
        'fldrs v2, [r1, #32]\n'
        'fldrd v3, [r1, #-5]\n'
        'fldrq v4, [csp, #32768]\n'
        'fldrd v0, [r0, r1 uxtx scaled]\n'
        'fldrs v31, [csp, r0 sxtw]\n'
        'fldrd v5, [r1], #16 !\n'
        'fldrq v6, [r1, #-8]!\n'
        'fldrs v0, [r0], #8 !\n',
      );
      expectThrows(() {
        asm.fldr(V0, RegOffsetAddress(R1, 32768));
      });
      expectThrows(() {
        asm.fldr(V0, RegOffsetAddress(R1, 4097));
      });
      expectThrows(() {
        asm.fldr(V0, RegOffsetAddress(R1, -512));
      });
      expectThrows(() {
        asm.fldr(V0, RegExtRegAddress(R0, SP, .UXTX, scaled: true));
      });
      expectThrows(() {
        asm.fldr(V0, WritebackRegOffsetAddress(R1, 512, isPostIndexed: true));
      });
      expectThrows(() {
        asm.fldr(V0, WritebackRegOffsetAddress(R1, -513, isPostIndexed: false));
      });
    });

    test('fstr', () {
      asm.fstr(V0, RegOffsetAddress(R1, 7));
      asm.fstr(V1, RegOffsetAddress(R1, 7), .s16);
      asm.fstr(V2, RegOffsetAddress(R1, 32), .s32);
      asm.fstr(V3, RegOffsetAddress(R1, -5), .s64);
      asm.fstr(V4, RegOffsetAddress(SP, 32768), .simd128);
      asm.fstr(V0, RegExtRegAddress(R0, R1, .UXTX, scaled: true));
      asm.fstr(V31, RegExtRegAddress(SP, R0, .SXTW, scaled: false), .simd128);
      asm.fstr(V5, WritebackRegOffsetAddress(R1, 16, isPostIndexed: true));
      asm.fstr(
        V6,
        WritebackRegOffsetAddress(R1, -8, isPostIndexed: false),
        .simd128,
      );
      asm.fstr(V0, WritebackRegOffsetAddress(R0, 8, isPostIndexed: true), .s32);
      expectDisassembly(
        'fstrd v0, [r1, #7]\n'
        'fstrh v1, [r1, #7]\n'
        'fstrs v2, [r1, #32]\n'
        'fstrd v3, [r1, #-5]\n'
        'fstrq v4, [csp, #32768]\n'
        'fstrd v0, [r0, r1 uxtx scaled]\n'
        'fstrq v31, [csp, r0 sxtw]\n'
        'fstrd v5, [r1], #16 !\n'
        'fstrq v6, [r1, #-8]!\n'
        'fstrs v0, [r0], #8 !\n',
      );
      expectThrows(() {
        asm.fstr(V0, RegOffsetAddress(R1, 32768));
      });
      expectThrows(() {
        asm.fstr(V0, RegOffsetAddress(R1, 4097));
      });
      expectThrows(() {
        asm.fstr(V0, RegOffsetAddress(R1, -512));
      });
      expectThrows(() {
        asm.fstr(V0, RegExtRegAddress(R0, SP, .UXTX, scaled: true));
      });
      expectThrows(() {
        asm.fstr(V0, WritebackRegOffsetAddress(R1, 512, isPostIndexed: true));
      });
      expectThrows(() {
        asm.fstr(V0, WritebackRegOffsetAddress(R1, -513, isPostIndexed: false));
      });
    });

    test('ldp', () {
      asm.ldp(R0, R1, RegOffsetAddress(R2, -512));
      asm.ldp(R0, R1, RegOffsetAddress(R2, 16), .u32);
      asm.ldp(R0, R1, RegOffsetAddress(R2, 252), .s32);
      asm.ldp(R3, R1, RegOffsetAddress(SP, 256));
      asm.ldp(R2, R0, WritebackRegOffsetAddress(R1, 16, isPostIndexed: true));
      asm.ldp(R0, R4, WritebackRegOffsetAddress(R1, -8, isPostIndexed: false));
      expectDisassembly(
        'ldp r0, r1, [r2, #-512]\n'
        'ldpw r0, r1, [r2, #16]\n'
        'ldpsw r0, r1, [r2, #252]\n'
        'ldp r3, r1, [csp, #256]\n'
        'ldp r2, r0, [r1], #16 !\n'
        'ldp r0, r4, [r1, #-8]!\n',
      );
      expectThrows(() {
        asm.ldp(R0, R1, RegOffsetAddress(R2, 1));
      });
      expectThrows(() {
        asm.ldp(R0, R1, RegOffsetAddress(R2, 512));
      });
      expectThrows(() {
        asm.ldp(R0, R1, RegOffsetAddress(R2, -520));
      });
      expectThrows(() {
        asm.ldp(R0, R1, RegOffsetAddress(R2, 256), .s32);
      });
      expectThrows(() {
        asm.ldp(R0, R1, RegOffsetAddress(R2, -260), .u32);
      });
      expectThrows(() {
        asm.ldp(R0, R1, WritebackRegOffsetAddress(R0, 8, isPostIndexed: true));
      });
      expectThrows(() {
        asm.ldp(
          R0,
          R1,
          WritebackRegOffsetAddress(R1, -8, isPostIndexed: false),
        );
      });
      expectThrows(() {
        asm.ldp(
          R0,
          R1,
          WritebackRegOffsetAddress(R2, 512, isPostIndexed: true),
        );
      });
      expectThrows(() {
        asm.ldp(
          R0,
          R1,
          WritebackRegOffsetAddress(R2, -520, isPostIndexed: false),
        );
      });
    });

    test('stp', () {
      asm.stp(R0, R1, RegOffsetAddress(R2, 16));
      asm.stp(R0, R1, RegOffsetAddress(R2, 4), .u32);
      asm.stp(R0, R1, RegOffsetAddress(R2, -256), .s32);
      asm.stp(R3, R1, RegOffsetAddress(SP, 256));
      asm.stp(R2, R0, WritebackRegOffsetAddress(R1, 16, isPostIndexed: true));
      asm.stp(R0, R4, WritebackRegOffsetAddress(R1, -8, isPostIndexed: false));
      expectDisassembly(
        'stp r0, r1, [r2, #16]\n'
        'stpw r0, r1, [r2, #4]\n'
        'stpw r0, r1, [r2, #-256]\n'
        'stp r3, r1, [csp, #256]\n'
        'stp r2, r0, [r1], #16 !\n'
        'stp r0, r4, [r1, #-8]!\n',
      );
      expectThrows(() {
        asm.stp(R0, R1, RegOffsetAddress(R2, 4));
      });
      expectThrows(() {
        asm.stp(R0, R1, RegOffsetAddress(R2, 512));
      });
      expectThrows(() {
        asm.stp(R0, R1, RegOffsetAddress(R2, -520));
      });
      expectThrows(() {
        asm.stp(R0, R1, WritebackRegOffsetAddress(ZR, 8, isPostIndexed: true));
      });
      expectThrows(() {
        asm.stp(R0, R1, WritebackRegOffsetAddress(R0, 8, isPostIndexed: true));
      });
      expectThrows(() {
        asm.stp(
          R0,
          R1,
          WritebackRegOffsetAddress(R1, -8, isPostIndexed: false),
        );
      });
      expectThrows(() {
        asm.stp(
          R0,
          R1,
          WritebackRegOffsetAddress(R2, 512, isPostIndexed: true),
        );
      });
      expectThrows(() {
        asm.stp(
          R0,
          R1,
          WritebackRegOffsetAddress(R2, -520, isPostIndexed: false),
        );
      });
    });

    test('fldp', () {
      asm.fldp(V0, V1, RegOffsetAddress(R2, -512));
      asm.fldp(V0, V1, RegOffsetAddress(R2, 16), .s32);
      asm.fldp(V0, V1, RegOffsetAddress(R2, 512), .simd128);
      asm.fldp(V3, V1, RegOffsetAddress(SP, 256));
      asm.fldp(V2, V0, WritebackRegOffsetAddress(R1, 16, isPostIndexed: true));
      asm.fldp(V0, V4, WritebackRegOffsetAddress(R1, -8, isPostIndexed: false));
      expectDisassembly(
        'fldpd v0, v1, [r2, #-512]\n'
        'fldps v0, v1, [r2, #16]\n'
        'fldpq v0, v1, [r2, #512]\n'
        'fldpd v3, v1, [csp, #256]\n'
        'fldpd v2, v0, [r1], #16 !\n'
        'fldpd v0, v4, [r1, #-8]!\n',
      );
      expectThrows(() {
        asm.fldp(V0, V0, RegOffsetAddress(SP, 16));
      });
      expectThrows(() {
        asm.fldp(V0, V1, RegOffsetAddress(R2, 1));
      });
      expectThrows(() {
        asm.fldp(V0, V1, RegOffsetAddress(R2, 512));
      });
      expectThrows(() {
        asm.fldp(V0, V1, RegOffsetAddress(R2, -520));
      });
      expectThrows(() {
        asm.fldp(V0, V1, RegOffsetAddress(R2, 256), .s32);
      });
      expectThrows(() {
        asm.fldp(V0, V1, RegOffsetAddress(R2, -1040), .simd128);
      });
      expectThrows(() {
        asm.fldp(V0, V1, RegOffsetAddress(R2, 16), .s16);
      });
      expectThrows(() {
        asm.fldp(V0, V1, WritebackRegOffsetAddress(ZR, 8, isPostIndexed: true));
      });
      expectThrows(() {
        asm.fldp(
          V0,
          V1,
          WritebackRegOffsetAddress(R2, 512, isPostIndexed: true),
        );
      });
      expectThrows(() {
        asm.fldp(
          V0,
          V1,
          WritebackRegOffsetAddress(R2, -520, isPostIndexed: false),
        );
      });
    });

    test('fstp', () {
      asm.fstp(V0, V0, RegOffsetAddress(R2, 16));
      asm.fstp(V0, V1, RegOffsetAddress(R2, 4), .s32);
      asm.fstp(V0, V1, RegOffsetAddress(R2, -1024), .simd128);
      asm.fstp(V3, V1, RegOffsetAddress(SP, 256));
      asm.fstp(V2, V0, WritebackRegOffsetAddress(R1, 16, isPostIndexed: true));
      asm.fstp(V0, V4, WritebackRegOffsetAddress(R1, -8, isPostIndexed: false));
      expectDisassembly(
        'fstpd v0, v0, [r2, #16]\n'
        'fstps v0, v1, [r2, #4]\n'
        'fstpq v0, v1, [r2, #-1024]\n'
        'fstpd v3, v1, [csp, #256]\n'
        'fstpd v2, v0, [r1], #16 !\n'
        'fstpd v0, v4, [r1, #-8]!\n',
      );
      expectThrows(() {
        asm.fstp(V0, V1, RegOffsetAddress(R2, 4));
      });
      expectThrows(() {
        asm.fstp(V0, V1, RegOffsetAddress(R2, 512));
      });
      expectThrows(() {
        asm.fstp(V0, V1, RegOffsetAddress(R2, -520));
      });
      expectThrows(() {
        asm.fstp(V0, V1, RegOffsetAddress(R2, 16), .s16);
      });
      expectThrows(() {
        asm.fstp(V0, V1, WritebackRegOffsetAddress(ZR, 8, isPostIndexed: true));
      });
      expectThrows(() {
        asm.fstp(
          V0,
          V1,
          WritebackRegOffsetAddress(R2, 512, isPostIndexed: true),
        );
      });
      expectThrows(() {
        asm.fstp(
          V0,
          V1,
          WritebackRegOffsetAddress(R2, -520, isPostIndexed: false),
        );
      });
    });

    test('nop', () {
      asm.nop();
      expectDisassembly('nop\n');
    });

    test('b', () {
      final loop = Label();
      final done = Label();
      asm.movz(R0, 1);
      asm.bind(loop);
      asm.cmp(R0, Immediate(10));
      asm.b(done, .greaterOrEqual);
      asm.add(R0, R0, Immediate(1));
      asm.b(loop);
      asm.bind(done);
      expectDisassembly(
        'movz r0, #0x1\n'
        'cmp r0, #0xa\n'
        'bge +12\n'
        'add r0, r0, #0x1\n'
        'b -12\n',
      );
    });

    test('b - large offset', () {
      final target0 = Label();
      final target1 = Label();
      final target2 = Label();
      asm.bind(target0);
      asm.nop();
      asm.b(target2);
      asm.b(target1);
      for (var i = 0; i < (1 << 25) - 3; ++i) {
        asm.nop();
      }
      asm.b(target0);
      asm.bind(target1);
      // TODO: support far jumps
      expectThrows(() {
        asm.b(target0);
      });
      expectThrows(() {
        asm.bind(target2);
      });
    });

    test('b.cond - large offset', () {
      final target0 = Label();
      final target1 = Label();
      final target2 = Label();
      asm.bind(target0);
      asm.nop();
      asm.b(target2, .less);
      asm.b(target1, .equal);
      for (var i = 0; i < (1 << 18) - 3; ++i) {
        asm.nop();
      }
      asm.b(target0, .notZero);
      asm.bind(target1);
      // TODO: support far jumps
      expectThrows(() {
        asm.b(target0, .notZero);
      });
      expectThrows(() {
        asm.bind(target2);
      });
    });

    test('cbz/cbnz', () {
      final loop = Label();
      final done = Label();
      asm.movz(R0, 10);
      asm.bind(loop);
      asm.sub(R0, R0, Immediate(1));
      asm.cbz(R0, done);
      asm.cbnz(R0, loop);
      asm.bind(done);
      expectDisassembly(
        'movz r0, #0xa\n'
        'sub r0, r0, #0x1\n'
        'cbz r0, +8\n'
        'cbnz r0, -8\n',
      );
    });

    test('cbz/cbnz - large offset', () {
      final target0 = Label();
      final target1 = Label();
      final target2 = Label();
      asm.bind(target0);
      asm.nop();
      asm.cbz(R0, target2);
      asm.cbz(R1, target1);
      for (var i = 0; i < (1 << 18) - 3; ++i) {
        asm.nop();
      }
      asm.cbnz(R0, target0);
      asm.bind(target1);
      // TODO: support far jumps
      expectThrows(() {
        asm.cbnz(R0, target0);
      });
      expectThrows(() {
        asm.bind(target2);
      });
    });

    test('tbz/tbnz', () {
      final loop = Label();
      final isEven = Label();
      asm.movz(R0, 0xff);
      asm.bind(loop);
      asm.sub(R0, R0, Immediate(1));
      asm.tbz(R0, 0, isEven);
      asm.sub(R0, R0, Immediate(1));
      asm.bind(isEven);
      asm.tbnz(R0, 40, loop);
      expectDisassembly(
        'movz r0, #0xff\n'
        'sub r0, r0, #0x1\n'
        'tbzw r0, #0, +8\n'
        'sub r0, r0, #0x1\n'
        'tbnz r0, #40, -12\n',
      );
    });

    test('tbz/tbnz - large offset', () {
      final target0 = Label();
      final target1 = Label();
      final target2 = Label();
      asm.bind(target0);
      asm.nop();
      asm.tbnz(R0, 31, target2);
      asm.tbz(R1, 63, target1);
      for (var i = 0; i < (1 << 13) - 3; ++i) {
        asm.nop();
      }
      asm.tbz(R1, 0, target0);
      asm.bind(target1);
      // TODO: support far jumps
      expectThrows(() {
        asm.tbz(R1, 0, target0);
      });
      expectThrows(() {
        asm.bind(target2);
      });
    });

    test('br', () {
      asm.br(R4);
      expectDisassembly('br r4\n');
    });

    test('blr', () {
      asm.blr(R0);
      expectDisassembly('blr r0\n');
    });

    test('ret', () {
      asm.ret();
      asm.ret(R1);
      expectDisassembly(
        'ret\n'
        'ret r1\n',
      );
    });
    test('brk', () {
      asm.brk(0x1234);
      expectDisassembly('brk #0x1234\n');
      expectThrows(() {
        asm.brk(-1);
      });
      expectThrows(() {
        asm.brk(0x10000);
      });
    });
    test('scvtf', () {
      asm.scvtf(V0, R0);
      asm.scvtf(V1, R2, .s32);
      asm.scvtf(V3, ZR);
      expectDisassembly(
        'scvtfd v0, r0\n'
        'scvtfdw v1, r2\n'
        'scvtfd v3, zr\n',
      );
      expectThrows(() {
        asm.scvtf(V0, R0, .s16);
      });
      expectThrows(() {
        asm.scvtf(V0, R0, .s64, .s8);
      });
      expectThrows(() {
        asm.scvtf(V0, R0, .s64, .simd128);
      });
      expectThrows(() {
        asm.scvtf(V0, SP);
      });
    });
    test('fcvt', () {
      asm.fcvt(V0, V0, .s32, .s64);
      asm.fcvt(V1, V2, .s64, .s32);
      // TODO: extend disassembler to handle half precision.
      expectDisassembly(
        'fcvtds v0, v0\n'
        'fcvtsd v1, v2\n',
      );
      expectThrows(() {
        asm.fcvt(V0, V0, .s64, .s64);
      });
      expectThrows(() {
        asm.fcvt(V0, V0, .s32, .u32);
      });
      expectThrows(() {
        asm.fcvt(V0, V0, .s64, .simd128);
      });
    });
    test('fcvtas', () {
      asm.fcvtas(R0, V0);
      asm.fcvtas(R2, V31, .s64, .s32);
      asm.fcvtas(ZR, V1);
      expectDisassembly(
        'fcvtas r0, v0\n'
        'fcvtasw r2, v31\n'
        'fcvtas zr, v1\n',
      );
      expectThrows(() {
        asm.fcvtas(R0, V0, .s8);
      });
      expectThrows(() {
        asm.fcvtas(R0, V0, .s16, .s16);
      });
      expectThrows(() {
        asm.fcvtas(R0, V0, .simd128, .s64);
      });
      expectThrows(() {
        asm.fcvtas(SP, V0);
      });
    });
    test('fcvtzs', () {
      asm.fcvtzs(R0, V0);
      asm.fcvtzs(R2, V31, .s64, .s32);
      asm.fcvtzs(ZR, V1);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fcvtzs r0, v0\n'
        'fcvtzsw r2, v31\n'
        'fcvtzs zr, v1\n',
      );
      expectThrows(() {
        asm.fcvtzs(R0, V0, .s8);
      });
      expectThrows(() {
        asm.fcvtzs(R0, V0, .s16, .s16);
      });
      expectThrows(() {
        asm.fcvtzs(R0, V0, .simd128, .s64);
      });
      expectThrows(() {
        asm.fcvtzs(SP, V0);
      });
    });
    test('fcvtms', () {
      asm.fcvtms(R0, V0);
      asm.fcvtms(R2, V31, .s64, .s32);
      asm.fcvtms(ZR, V1);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fcvtms r0, v0\n'
        'fcvtmsw r2, v31\n'
        'fcvtms zr, v1\n',
      );
      expectThrows(() {
        asm.fcvtms(R0, V0, .s8);
      });
      expectThrows(() {
        asm.fcvtms(R0, V0, .s16, .s16);
      });
      expectThrows(() {
        asm.fcvtms(R0, V0, .simd128, .s64);
      });
      expectThrows(() {
        asm.fcvtms(SP, V0);
      });
    });
    test('fcvtps', () {
      asm.fcvtps(R0, V0);
      asm.fcvtps(R2, V31, .s64, .s32);
      asm.fcvtps(ZR, V1);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fcvtps r0, v0\n'
        'fcvtpsw r2, v31\n'
        'fcvtps zr, v1\n',
      );
      expectThrows(() {
        asm.fcvtps(R0, V0, .s8);
      });
      expectThrows(() {
        asm.fcvtps(R0, V0, .s16, .s16);
      });
      expectThrows(() {
        asm.fcvtps(R0, V0, .simd128, .s64);
      });
      expectThrows(() {
        asm.fcvtps(SP, V0);
      });
    });
    test('fmov', () {
      asm.fmov(V0, R0);
      asm.fmov(V2, ZR);
      asm.fmov(V3, R2, .s32);
      asm.fmov(V0, Immediate(doubleToIntBits(1.0)));
      asm.fmov(V1, Immediate(doubleToIntBits(2.0)));
      asm.fmov(V31, Immediate(doubleToIntBits(-0.25)));
      asm.fmov(R0, V0);
      asm.fmov(ZR, V31);
      asm.fmov(R1, V2, .s32);
      expectDisassembly(
        'fmovdr v0, r0\n'
        'fmovdr v2, zr\n'
        'fmovsrw v3, r2\n'
        'fmovd v0, 1.0\n'
        'fmovd v1, 2.0\n'
        'fmovd v31, -0.25\n'
        'fmovrd r0, v0\n'
        'fmovrd zr, v31\n'
        'fmovrsw r1, v2\n',
      );
      expectThrows(() {
        asm.fmov(V0, Immediate(doubleToIntBits(0.0)));
      });
      expectThrows(() {
        asm.fmov(V1, Immediate(doubleToIntBits(1.23456789)));
      });
      expectThrows(() {
        asm.fmov(SP, V0);
      });
    });

    test('smov', () {
      asm.smov(R3, VectorElement(V5, 1, .s32));
      asm.smov(R0, VectorElement(V0, 5, .s8));
      asm.smov(R1, VectorElement(V31, 0, .s16), .s32);
      expectDisassembly(
        'smovrd r3, v5[1]\n'
        'smovrd r0, v0[5]\n'
        'smovrs r1, v31[0]\n',
      );
      expectThrows(() {
        asm.smov(SP, VectorElement(V5, 1, .s32));
      });
      expectThrows(() {
        asm.smov(R3, VectorElement(V5, 1, .s8), .s16);
      });
      expectThrows(() {
        asm.smov(R3, VectorElement(V5, 1, .s64));
      });
    });

    test('umov', () {
      asm.umov(R3, VectorElement(V5, 1, .s32));
      asm.umov(R0, VectorElement(V0, 0, .s64));
      asm.umov(R1, VectorElement(V31, 1, .s64));
      expectDisassembly(
        'vmovrs r3, v5[1]\n'
        'vmovrd r0, v0[0]\n'
        'vmovrd r1, v31[1]\n',
      );
      expectThrows(() {
        asm.umov(SP, VectorElement(V5, 1, .s32));
      });
    });

    test('ins', () {
      asm.ins(VectorElement(V0, 0, .s64), VectorElement(V0, 1, .s64));
      asm.ins(VectorElement(V1, 3, .s32), VectorElement(V0, 2, .s32));
      asm.ins(VectorElement(V2, 0, .s32), R0);
      asm.ins(VectorElement(V3, 1, .s64), ZR);
      expectDisassembly(
        'vinsd v0[0], v0[1]\n'
        'vinss v1[3], v0[2]\n'
        'vinss v2[0], r0\n'
        'vinsd v3[1], zr\n',
      );
      expectThrows(() {
        asm.ins(VectorElement(V0, 0, .s64), VectorElement(V0, 1, .s32));
      });
      expectThrows(() {
        asm.ins(VectorElement(V0, 2, .s64), VectorElement(V0, 1, .s64));
      });
      expectThrows(() {
        asm.ins(VectorElement(V0, 0, .simd128), VectorElement(V0, 0, .simd128));
      });
      expectThrows(() {
        asm.ins(VectorElement(V0, 0, .s64), SP);
      });
    });

    test('dup', () {
      asm.dup(V0, VectorElement(V1, 2, .s32));
      asm.dup(V2, VectorElement(V3, 1, .s64));
      asm.dup(V4, R5, elemSz: .s32);
      asm.dup(V6, R7, elemSz: .s64);
      expectDisassembly(
        'vdups v0, v1[2]\n'
        'vdupd v2, v3[1]\n'
        'vdups v4, r5\n'
        'vdupd v6, r7\n',
      );
      expectThrows(() {
        asm.dup(V0, VectorElement(V1, 0, .s64), vecSz: .s64);
      });
      expectThrows(() {
        asm.dup(V0, R1, elemSz: .s64, vecSz: .s64);
      });
      expectThrows(() {
        asm.dup(V0, R1);
      });
      expectThrows(() {
        asm.dup(V0, SP, elemSz: .s32);
      });
    });

    test('vand', () {
      asm.vand(V0, V1, V2);
      asm.vand(V31, V30, V29);
      expectDisassembly(
        'vand v0, v1, v2\n'
        'vand v31, v30, v29\n',
      );
      expectThrows(() {
        asm.vand(V0, V1, V2, .s32);
      });
    });

    test('vbic', () {
      asm.vbic(V0, V1, V2);
      asm.vbic(V31, V30, V29);
      expectDisassembly(
        'vbic v0, v1, v2\n'
        'vbic v31, v30, v29\n',
      );
      expectThrows(() {
        asm.vbic(V0, V1, V2, .s32);
      });
    });

    test('vorr', () {
      asm.vorr(V0, V1, V2);
      asm.vorr(V4, V0, V0);
      // TODO: extend disassembler to handle 64-bit variant.
      expectDisassembly(
        'vorr v0, v1, v2\n'
        'vorr v4, v0, v0\n',
      );
      expectThrows(() {
        asm.vorr(V0, V1, V2, .s32);
      });
    });

    test('veor', () {
      asm.veor(V0, V1, V2);
      asm.veor(V4, V4, V4);
      expectDisassembly(
        'veor v0, v1, v2\n'
        'veor v4, v4, v4\n',
      );
      expectThrows(() {
        asm.veor(V0, V1, V2, .s32);
      });
    });

    test('vmov', () {
      asm.vmov(V0, V31);
      // TODO: extend disassembler to handle 64-bit variant.
      expectDisassembly('vorr v0, v31, v31\n');
      expectThrows(() {
        asm.vmov(V0, V1, .s16);
      });
    });

    test('vadd', () {
      asm.vadd(V0, V1, V2, .s32);
      asm.vadd(V3, V4, V5, .s64);
      expectDisassembly(
        'vaddw v0, v1, v2\n'
        'vaddx v3, v4, v5\n',
      );
      expectThrows(() {
        asm.vadd(V0, V1, V2, .simd128);
      });
    });

    test('vsub', () {
      asm.vsub(V0, V1, V2, .s32);
      asm.vsub(V3, V4, V5, .s64);
      expectDisassembly(
        'vsubw v0, v1, v2\n'
        'vsubx v3, v4, v5\n',
      );
    });

    test('vmul', () {
      asm.vmul(V0, V1, V2, .s32);
      expectDisassembly('vmulw v0, v1, v2\n');
      expectThrows(() {
        asm.vmul(V0, V1, V2, .s64);
      });
    });

    test('vcmeq', () {
      asm.vcmeq(V0, V1, V2, .s32);
      expectDisassembly('vceqw v0, v1, v2\n');
    });

    test('vcmgt', () {
      asm.vcmgt(V0, V1, V2, .s32);
      expectDisassembly('vcgtw v0, v1, v2\n');
    });

    test('vcmge', () {
      asm.vcmge(V0, V1, V2, .s32);
      expectDisassembly('vcgew v0, v1, v2\n');
    });

    test('vsmax', () {
      asm.vsmax(V0, V1, V2, .s32);
      expectDisassembly('vsmaxw v0, v1, v2\n');
      expectThrows(() {
        asm.vsmax(V0, V1, V2, .s64);
      });
    });

    test('vsmin', () {
      asm.vsmin(V0, V1, V2, .s32);
      expectDisassembly('vsminw v0, v1, v2\n');
      expectThrows(() {
        asm.vsmin(V0, V1, V2, .s64);
      });
    });

    test('vumaxp', () {
      asm.vumaxp(V0, V1, V2, .s32);
      expectDisassembly('vumaxp v0, v1, v2\n');
      expectThrows(() {
        asm.vumaxp(V0, V1, V2, .s64);
      });
    });

    test('vsshl', () {
      asm.vsshl(V0, V1, V2, .s32);
      asm.vsshl(V3, V4, V5, .s64);
      expectDisassembly(
        'vsshlw v0, v1, v2\n'
        'vsshlx v3, v4, v5\n',
      );
    });

    test('vushl', () {
      asm.vushl(V0, V1, V2, .s32);
      expectDisassembly('vushlw v0, v1, v2\n');
    });

    test('vfadd', () {
      asm.vfadd(V0, V1, V2, .s32);
      asm.vfadd(V3, V4, V5, .s64);
      expectDisassembly(
        'vadds v0, v1, v2\n'
        'vaddd v3, v4, v5\n',
      );
      expectThrows(() {
        asm.vfadd(V0, V1, V2, .s16);
      });
    });

    test('vfsub', () {
      asm.vfsub(V0, V1, V2, .s32);
      asm.vfsub(V3, V4, V5, .s64);
      expectDisassembly(
        'vsubs v0, v1, v2\n'
        'vsubd v3, v4, v5\n',
      );
    });

    test('vfmul', () {
      asm.vfmul(V0, V1, V2, .s32);
      asm.vfmul(V3, V4, V5, .s64);
      expectDisassembly(
        'vmuls v0, v1, v2\n'
        'vmuld v3, v4, v5\n',
      );
    });

    test('vfdiv', () {
      asm.vfdiv(V0, V1, V2, .s32);
      asm.vfdiv(V3, V4, V5, .s64);
      expectDisassembly(
        'vdivs v0, v1, v2\n'
        'vdivd v3, v4, v5\n',
      );
    });

    test('vfcmeq', () {
      asm.vfcmeq(V0, V1, V2, .s32);
      asm.vfcmeq(V3, V4, V5, .s64);
      expectDisassembly(
        'vceqs v0, v1, v2\n'
        'vceqd v3, v4, v5\n',
      );
    });

    test('vfcmge', () {
      asm.vfcmge(V0, V1, V2, .s32);
      asm.vfcmge(V3, V4, V5, .s64);
      expectDisassembly(
        'vcges v0, v1, v2\n'
        'vcged v3, v4, v5\n',
      );
    });

    test('vfcmgt', () {
      asm.vfcmgt(V0, V1, V2, .s32);
      asm.vfcmgt(V3, V4, V5, .s64);
      expectDisassembly(
        'vcgts v0, v1, v2\n'
        'vcgtd v3, v4, v5\n',
      );
    });

    test('vfmax', () {
      asm.vfmax(V0, V1, V2, .s32);
      asm.vfmax(V3, V4, V5, .s64);
      expectDisassembly(
        'vmaxs v0, v1, v2\n'
        'vmaxd v3, v4, v5\n',
      );
    });

    test('vfmin', () {
      asm.vfmin(V0, V1, V2, .s32);
      asm.vfmin(V3, V4, V5, .s64);
      expectDisassembly(
        'vmins v0, v1, v2\n'
        'vmind v3, v4, v5\n',
      );
    });

    test('vfrecps', () {
      asm.vfrecps(V0, V1, V2, .s32);
      expectDisassembly('vrecpss v0, v1, v2\n');
    });

    test('vfrsqrts', () {
      asm.vfrsqrts(V0, V1, V2, .s32);
      expectDisassembly('vrsqrts v0, v1, v2\n');
    });

    test('vnot', () {
      asm.vnot(V0, V1);
      asm.vnot(V31, V31);
      expectDisassembly(
        'vnot v0, v1\n'
        'vnot v31, v31\n',
      );
    });

    test('vrev64', () {
      asm.vrev64(V0, V1, .s32);
      expectDisassembly('vrev64s v0, v1\n');
      expectThrows(() {
        asm.vrev64(V0, V1, .s64);
      });
    });

    test('vabs', () {
      asm.vabs(V0, V1, .s32);
      expectDisassembly('vabsw v0, v1\n');
    });

    test('vneg', () {
      asm.vneg(V0, V1, .s32);
      expectDisassembly('vnegw v0, v1\n');
    });

    test('vfabs', () {
      asm.vfabs(V0, V1, .s32);
      asm.vfabs(V2, V3, .s64);
      expectDisassembly(
        'vabss v0, v1\n'
        'vabsd v2, v3\n',
      );
    });

    test('vfneg', () {
      asm.vfneg(V0, V1, .s32);
      asm.vfneg(V2, V3, .s64);
      expectDisassembly(
        'vnegs v0, v1\n'
        'vnegd v2, v3\n',
      );
    });

    test('vfsqrt', () {
      asm.vfsqrt(V0, V1, .s32);
      asm.vfsqrt(V2, V3, .s64);
      expectDisassembly(
        'vsqrts v0, v1\n'
        'vsqrtd v2, v3\n',
      );
    });

    test('vfrecpe', () {
      asm.vfrecpe(V0, V1, .s32);
      expectDisassembly('vrecpes v0, v1\n');
    });

    test('vfrsqrte', () {
      asm.vfrsqrte(V0, V1, .s32);
      expectDisassembly('vrsqrtes v0, v1\n');
    });

    test('vuminv', () {
      asm.vuminv(V0, V1, .s32);
      expectDisassembly('vuminv v0, v1\n');
      expectThrows(() {
        asm.vuminv(V0, V1, .s32, .s64);
      });
      expectThrows(() {
        asm.vuminv(V0, V1, .s64);
      });
    });

    test('vext', () {
      asm.vext(V0, V1, V2, 4);
      asm.vext(V3, V4, V5, 8);
      asm.vext(V6, V7, V8, 12);
      expectDisassembly(
        'vext v0, v1, v2, #4\n'
        'vext v3, v4, v5, #8\n'
        'vext v6, v7, v8, #12\n',
      );
      expectThrows(() {
        asm.vext(V0, V1, V2, 16);
      });
      expectThrows(() {
        asm.vext(V0, V1, V2, -1);
      });
    });

    test('vtbl1', () {
      asm.vtbl1(V0, V1, V2);
      asm.vtbl1(V31, V0, V31);
      expectDisassembly(
        'vtbl1 v0, v1, v2\n'
        'vtbl1 v31, v0, v31\n',
      );
      expectThrows(() {
        asm.vtbl1(V0, V1, V2, .s32);
      });
    });

    test('vshl', () {
      asm.vshl(V0, V1, 0, .s32);
      asm.vshl(V2, V3, 5, .s32);
      asm.vshl(V31, V0, 31, .s32);
      expectDisassembly(
        'vshls v0, v1, #0\n'
        'vshls v2, v3, #5\n'
        'vshls v31, v0, #31\n',
      );
      expectThrows(() {
        asm.vshl(V0, V1, -1, .s32);
      });
      expectThrows(() {
        asm.vshl(V0, V1, 32, .s32);
      });
    });

    test('vsshr', () {
      asm.vsshr(V0, V1, 1, .s32);
      asm.vsshr(V2, V3, 5, .s32);
      asm.vsshr(V31, V0, 31, .s32);
      asm.vsshr(V4, V5, 32, .s32);
      expectDisassembly(
        'vsshrs v0, v1, #1\n'
        'vsshrs v2, v3, #5\n'
        'vsshrs v31, v0, #31\n'
        'vsshrs v4, v5, #32\n',
      );
      expectThrows(() {
        asm.vsshr(V0, V1, 0, .s32);
      });
      expectThrows(() {
        asm.vsshr(V0, V1, 33, .s32);
      });
    });

    test('vushr', () {
      asm.vushr(V0, V1, 1, .s32);
      asm.vushr(V2, V3, 5, .s32);
      asm.vushr(V31, V0, 31, .s32);
      asm.vushr(V4, V5, 32, .s32);
      expectDisassembly(
        'vushrs v0, v1, #1\n'
        'vushrs v2, v3, #5\n'
        'vushrs v31, v0, #31\n'
        'vushrs v4, v5, #32\n',
      );
      expectThrows(() {
        asm.vushr(V0, V1, 0, .s32);
      });
      expectThrows(() {
        asm.vushr(V0, V1, 33, .s32);
      });
    });

    test('fabs', () {
      asm.fabs(V0, V1);
      asm.fabs(V31, V31);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fabsd v0, v1\n'
        'fabsd v31, v31\n',
      );
    });

    test('fneg', () {
      asm.fneg(V0, V0);
      asm.fneg(V31, V30);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fnegd v0, v0\n'
        'fnegd v31, v30\n',
      );
    });

    test('fsqrt', () {
      asm.fsqrt(V1, V1);
      asm.fsqrt(V0, V31);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fsqrtd v1, v1\n'
        'fsqrtd v0, v31\n',
      );
    });

    test('frintp', () {
      asm.frintp(V0, V0);
      asm.frintp(V31, V3);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'frintp v0, v0\n'
        'frintp v31, v3\n',
      );
    });

    test('frintm', () {
      asm.frintm(V1, V1);
      asm.frintm(V0, V30);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'frintm v1, v1\n'
        'frintm v0, v30\n',
      );
    });

    test('frintz', () {
      asm.frintz(V15, V16);
      asm.frintz(V0, V31);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'frintz v15, v16\n'
        'frintz v0, v31\n',
      );
    });

    test('frinta', () {
      asm.frinta(V1, V2);
      asm.frinta(V31, V31);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'frinta v1, v2\n'
        'frinta v31, v31\n',
      );
    });

    test('fadd', () {
      asm.fadd(V0, V1, V2);
      asm.fadd(V31, V30, V29);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'faddd v0, v1, v2\n'
        'faddd v31, v30, v29\n',
      );
    });

    test('fsub', () {
      asm.fsub(V0, V1, V2);
      asm.fsub(V31, V30, V29);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fsubd v0, v1, v2\n'
        'fsubd v31, v30, v29\n',
      );
    });

    test('fmul', () {
      asm.fmul(V0, V1, V2);
      asm.fmul(V31, V30, V29);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fmuld v0, v1, v2\n'
        'fmuld v31, v30, v29\n',
      );
    });

    test('fdiv', () {
      asm.fdiv(V0, V1, V2);
      asm.fdiv(V31, V30, V29);
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fdivd v0, v1, v2\n'
        'fdivd v31, v30, v29\n',
      );
    });

    test('fcmp', () {
      asm.fcmp(V0, V1);
      asm.fcmp(V31, V30);
      asm.fcmp(V0, Immediate(0));
      asm.fcmp(V5, Immediate(0));
      // TODO: extend disassembler to handle single and half precision.
      expectDisassembly(
        'fcmpd v0, v1\n'
        'fcmpd v31, v30\n'
        'fcmpd v0, #0.0\n'
        'fcmpd v5, #0.0\n',
      );
      expectThrows(() {
        asm.fcmp(V0, Immediate(1));
      });
      expectThrows(() {
        asm.fcmp(V0, R0);
      });
    });
  });
}

extension on int {
  String toHexString() {
    if (this < 0) {
      // Print in two halves to avoid printing value as signed "0x-123".
      return '0x${(this >>> 32).toRadixString(16)}${(this & 0xffffffff).toRadixString(16).padLeft(8, '0')}';
    } else {
      return '0x${toRadixString(16)}';
    }
  }
}
