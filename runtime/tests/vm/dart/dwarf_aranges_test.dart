// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65213: verify
// that gen_snapshot splits DWARF .debug_info into bounded compilation units
// with per-CU .debug_line programs and emits valid .debug_aranges for ELF,
// Mach-O, and assembly snapshots.

import 'dart:io';
import 'dart:math' show min;

import 'package:expect/expect.dart';
import 'package:native_stack_traces/native_stack_traces.dart';
import 'package:native_stack_traces/src/dwarf_container.dart'
    show DwarfContainer;
import 'package:native_stack_traces/src/elf.dart' show Elf;
import 'package:native_stack_traces/src/macho.dart' show MachO, SegmentCommand;
import 'package:native_stack_traces/src/reader.dart' show Reader;
import 'package:path/path.dart' as path;

import 'use_dwarf_stack_traces_flag_helper.dart' show skipAssembly;
import 'use_flag_test_helper.dart';

Future<void> main() async {
  if (!isAOTRuntime) {
    return; // Running in JIT: AOT binaries not available.
  }

  if (Platform.isAndroid) {
    return; // SDK tree and gen_snapshot not available on the test device.
  }

  if (!await testExecutable(genSnapshot)) {
    throw 'Cannot run test as $genSnapshot not available';
  }
  if (!File(platformDill).existsSync()) {
    throw 'Cannot run test as $platformDill does not exist';
  }

  await withTempDir('dwarf-aranges-test', (tempDir) async {
    final script = path.join(
      sdkDir,
      'runtime',
      'tests',
      'vm',
      'dart',
      'use_dwarf_stack_traces_flag_program.dart',
    );
    final scriptDill = path.join(tempDir, 'program.dill');

    await run(genKernel, <String>[
      '--aot',
      '--platform=$platformDill',
      '-o',
      scriptDill,
      script,
    ]);

    // Check unstripped ELF snapshot and separate ELF debugging info.
    final elfPath = path.join(tempDir, 'snapshot.so');
    final debugInfoPath = path.join(tempDir, 'debug_info.so');
    await run(genSnapshot, <String>[
      '--dwarf-stack-traces',
      '--save-debugging-info=$debugInfoPath',
      '--snapshot-kind=app-aot-elf',
      '--elf=$elfPath',
      scriptDill,
    ]);
    await checkElf(elfPath);
    await checkElf(debugInfoPath);

    // Check Mach-O dylib snapshot.
    if (!isSimulator) {
      final machoPath = path.join(tempDir, 'snapshot.dylib');
      await run(genSnapshot, <String>[
        '--dwarf-stack-traces',
        '--snapshot-kind=app-aot-macho-dylib',
        '--macho=$machoPath',
        scriptDill,
      ]);
      await checkMachO(machoPath);
    }

    // Check assembled snapshot on platforms that emit DWARF in assembly.
    if (!Platform.isWindows && skipAssembly == false) {
      final asmPath = path.join(tempDir, 'snapshot.S');
      final asmSoPath = path.join(tempDir, 'snapshot_asm.so');
      await run(genSnapshot, <String>[
        '--dwarf-stack-traces',
        '--snapshot-kind=app-aot-assembly',
        '--assembly=$asmPath',
        scriptDill,
      ]);
      await assembleSnapshot(asmPath, asmSoPath, debug: true);
      if (Platform.isMacOS) {
        // dsymutil rewrites .debug_info/.debug_aranges (per-CU abbrev tables,
        // DW_FORM_strp, per-function tuples), so only verify symbolization and
        // llvm-dwarfdump here.
        final dsymPath = MachO.handleDSYM('$asmSoPath.dSYM');
        checkDsymSymbolization(dsymPath);
        await verifyWithLlvmDwarfdump(dsymPath);
      } else {
        await checkElf(asmSoPath);
        await checkLinkedWithPriorDebugInfo(tempDir, asmPath);
      }
    }
  });
}

void checkMainSymbolization(
  String filePath,
  DwarfContainer container,
  Dwarf dwarf, {
  bool stripLeadingUnderscore = false,
}) {
  final isolateStart = container.isolateStartAddress!;
  var foundProgramMain = false;
  for (final sym in container.staticSymbols) {
    final name = stripLeadingUnderscore && sym.name.startsWith('_')
        ? sym.name.substring(1)
        : sym.name;
    if (name != 'main' && !name.startsWith('main (')) continue;
    final pcOffset = PCOffset(
      sym.value - isolateStart,
      InstructionsSection.isolate,
    );
    final callInfo = dwarf.callInfoForPCOffset(pcOffset);
    if (callInfo == null) continue;
    for (final frame in callInfo.whereType<DartCallInfo>()) {
      if (frame.function == 'main' &&
          frame.filename.endsWith('use_dwarf_stack_traces_flag_program.dart') &&
          frame.line == 17) {
        foundProgramMain = true;
      }
    }
  }
  Expect.isTrue(
    foundProgramMain,
    'Expected main at use_dwarf_stack_traces_flag_program.dart:17 in $filePath',
  );
}

void checkDsymSymbolization(String filePath) {
  final reader = Reader.fromFile(filePath);
  final macho = MachO.fromReader(reader);
  Expect.isNotNull(macho);
  final dwarf = Dwarf.fromFile(filePath)!;
  // Darwin assembly symbols are prefixed with '_' unless they already start
  // with one.
  checkMainSymbolization(filePath, macho!, dwarf, stripLeadingUnderscore: true);
}

Future<void> checkElf(String filePath) async {
  final reader = Reader.fromFile(filePath);
  final elf = Elf.fromReader(reader);
  Expect.isNotNull(elf);
  final arangesSections = elf!.namedSections('.debug_aranges').toList();
  Expect.equals(1, arangesSections.length);
  checkAranges(filePath, elf, reader, arangesSections.single.shrink(reader));
  await verifyWithLlvmDwarfdump(filePath);
}

Future<void> checkMachO(String filePath) async {
  final reader = Reader.fromFile(filePath);
  final macho = MachO.fromReader(reader);
  Expect.isNotNull(macho);
  final dwarfSegment = macho!.commandsWhereType<SegmentCommand>().singleWhere(
    (s) => s.segname == '__DWARF',
  );
  final arangesSection = dwarfSegment.sections['__debug_aranges'];
  Expect.isNotNull(arangesSection);
  checkAranges(filePath, macho, reader, arangesSection!.shrink(reader));
  await verifyWithLlvmDwarfdump(filePath);
}

// Verify ELF assembly section-relative relocations survive linking after
// another object that contributes its own DWARF sections.
Future<void> checkLinkedWithPriorDebugInfo(
  String tempDir,
  String asmPath,
) async {
  final clangDir = clangBuildToolsDir;
  if (!Platform.isLinux || clangDir == null) return;
  final cc = path.join(clangDir, 'clang');
  final otherC = path.join(tempDir, 'other.c');
  final combinedSo = path.join(tempDir, 'snapshot_combined.so');
  File(otherC).writeAsStringSync('int dummy_c_func(int x) { return x + 1; }\n');

  final ccFlags = <String>['-fPIC', '-g', '-gdwarf-4', '-nostdlib', '-shared'];
  if (buildDir.endsWith('ARM') || buildDir.endsWith('SIMARM_X64')) {
    ccFlags.add('--target=armv7-linux-gnueabihf');
  } else if (buildDir.endsWith('ARM64')) {
    ccFlags.add('--target=aarch64-linux-gnu');
  } else if (buildDir.endsWith('X64')) {
    ccFlags.add('--target=x86_64-linux-gnu');
  } else if (buildDir.endsWith('RISCV64')) {
    ccFlags.add('--target=riscv64-linux-gnu');
  }

  await run(cc, <String>[...ccFlags, '-o', combinedSo, otherC, asmPath]);
  await verifyWithLlvmDwarfdump(combinedSo);
}

Future<void> verifyWithLlvmDwarfdump(String filePath) async {
  final dwarfdump = llvmTool('llvm-dwarfdump');
  if (dwarfdump == null) return;

  final arangesResult = await Process.run(dwarfdump, <String>[
    '--debug-aranges',
    filePath,
  ]);
  Expect.equals(
    0,
    arangesResult.exitCode,
    'llvm-dwarfdump --debug-aranges failed on $filePath:\n'
    '${arangesResult.stdout}\n${arangesResult.stderr}',
  );
  final arangesOut = arangesResult.stdout as String;
  Expect.isTrue(
    arangesOut.contains('Address Range Header:'),
    'Missing aranges header in llvm-dwarfdump output for $filePath',
  );

  final verifyResult = await Process.run(dwarfdump, <String>[
    '--verify',
    '--error-display=details',
    filePath,
  ]);
  Expect.equals(
    0,
    verifyResult.exitCode,
    'llvm-dwarfdump --verify failed on $filePath:\n'
    '${verifyResult.stdout}\n${verifyResult.stderr}',
  );
}

void checkAranges(
  String filePath,
  DwarfContainer container,
  Reader containerReader,
  Reader arangesReader,
) {
  final debugInfoReader = container.debugInfoReader(containerReader)!;
  final cus = <({int offset, int lowPC, int highPC, int stmtList})>[];
  final allStmtLists = <int>{};
  var abstractCuCount = 0;
  while (!debugInfoReader.done) {
    final start = debugInfoReader.offset;
    final length = debugInfoReader.readBytes(4);
    if (length == 0) break;
    final version = debugInfoReader.readBytes(2);
    Expect.equals(4, version);
    final abbrevOffset = debugInfoReader.readBytes(4);
    Expect.equals(0, abbrevOffset);
    final addressSize = debugInfoReader.readByte();
    Expect.equals(containerReader.wordSize, addressSize);

    // Read the DW_TAG_compile_unit DIE attributes written by Dwarf::WriteDebugInfo.
    // Keep abbreviation codes (1 = kCompilationUnit, 2 = kAbstractCompilationUnit)
    // in sync with Dwarf in runtime/vm/dwarf.h.
    final abbrevCode = debugInfoReader.readLEB128EncodedInteger();
    debugInfoReader.readNullTerminatedString(); // DW_AT_name
    debugInfoReader.readNullTerminatedString(); // DW_AT_producer
    debugInfoReader.readNullTerminatedString(); // DW_AT_comp_dir
    if (abbrevCode == 2) {
      // Dedicated abstract-only compilation unit (no low_pc/high_pc).
      final stmtList = debugInfoReader.readBytes(4);
      allStmtLists.add(stmtList);
      abstractCuCount++;
    } else {
      Expect.equals(1, abbrevCode);
      final lowPC = debugInfoReader.readBytes(addressSize);
      final highPC = debugInfoReader.readBytes(addressSize);
      final stmtList = debugInfoReader.readBytes(4);
      allStmtLists.add(stmtList);
      cus.add((
        offset: start,
        lowPC: lowPC,
        highPC: highPC,
        stmtList: stmtList,
      ));
    }

    debugInfoReader.seek(start + 4 + length, absolute: true);
  }
  Expect.equals(1, abstractCuCount);
  Expect.isTrue(
    cus.length > 1,
    'Expected multiple compilation units in $filePath, got ${cus.length}',
  );

  // Each compilation unit must have its own .debug_line program.
  Expect.equals(cus.length + abstractCuCount, allStmtLists.length);

  final parsedRanges = <({int cuOffset, int start, int end})>[];
  while (!arangesReader.done) {
    final setStart = arangesReader.offset;
    final unitLength = arangesReader.readBytes(4);
    Expect.isTrue(unitLength > 0);
    final setEnd = setStart + 4 + unitLength;

    final version = arangesReader.readBytes(2);
    Expect.equals(2, version);
    final debugInfoOffset = arangesReader.readBytes(4);
    final addressSize = arangesReader.readByte();
    Expect.equals(containerReader.wordSize, addressSize);
    final segmentSize = arangesReader.readByte();
    Expect.equals(0, segmentSize);

    // Header is 12 bytes; tuples must start at a multiple of 2 * addressSize.
    final tupleSize = 2 * addressSize;
    final headerEnd = arangesReader.offset - setStart;
    final padBytes = (tupleSize - (headerEnd % tupleSize)) % tupleSize;
    for (var i = 0; i < padBytes; i++) {
      Expect.equals(0, arangesReader.readByte());
    }
    Expect.equals(0, (arangesReader.offset - setStart) % tupleSize);

    // Read tuples until (0, 0).
    var tupleCount = 0;
    while (true) {
      final addr = arangesReader.readBytes(addressSize);
      final len = arangesReader.readBytes(addressSize);
      if (addr == 0 && len == 0) break;
      Expect.isTrue(len > 0);
      parsedRanges.add((
        cuOffset: debugInfoOffset,
        start: addr,
        end: addr + len,
      ));
      tupleCount++;
    }
    Expect.equals(1, tupleCount);
    Expect.equals(setEnd, arangesReader.offset);
  }

  Expect.equals(cus.length, parsedRanges.length);
  for (var i = 0; i < parsedRanges.length; i++) {
    Expect.equals(cus[i].offset, parsedRanges[i].cuOffset);
    Expect.equals(cus[i].lowPC, parsedRanges[i].start);
    Expect.equals(cus[i].highPC, parsedRanges[i].end);
    Expect.isTrue(parsedRanges[i].start < parsedRanges[i].end);
    if (i > 0) {
      Expect.isTrue(
        parsedRanges[i - 1].end <= parsedRanges[i].start,
        'Overlapping or unsorted aranges at $i: '
        '${parsedRanges[i - 1]} vs ${parsedRanges[i]}',
      );
    }
  }

  // Verify symbolization works for functions in the first, middle, and last CU.
  final dwarf = Dwarf.fromFile(filePath)!;
  checkMainSymbolization(filePath, container, dwarf);

  final isolateStart = container.isolateStartAddress!;
  final symbols = container.staticSymbols.toList()
    ..sort((a, b) => a.value.compareTo(b.value));

  // Verify that every CU's line number program covers every concrete function
  // entry (including non-throwing functions in product mode whose CodeSourceMap
  // is empty, which must get a fallback line-0 row instead of leaving a gap).
  var symCursor = 0;
  for (var cuIndex = 0; cuIndex < parsedRanges.length; cuIndex++) {
    final range = parsedRanges[cuIndex];
    while (symCursor < symbols.length &&
        symbols[symCursor].value < range.start) {
      symCursor++;
    }
    var foundConcreteEntry = false;
    while (symCursor < symbols.length && symbols[symCursor].value < range.end) {
      final sym = symbols[symCursor++];
      final pcOffset = PCOffset(
        sym.value - isolateStart,
        InstructionsSection.isolate,
      );
      final callInfo = dwarf.callInfoForPCOffset(
        pcOffset,
        includeInternalFrames: true,
      );
      if (callInfo == null) continue;
      final dartFrames = callInfo.whereType<DartCallInfo>().toList();
      if (dartFrames.isEmpty) continue;
      foundConcreteEntry = true;
      for (final frame in dartFrames) {
        Expect.isTrue(
          frame.filename.isNotEmpty && frame.filename != '<unknown file>',
          'Missing .debug_line file info for ${sym.name} '
          '(0x${sym.value.toRadixString(16)}) in CU $cuIndex of $filePath: '
          '$frame',
        );
      }
    }
    Expect.isTrue(
      foundConcreteEntry,
      'No concrete function entry found in CU $cuIndex of $filePath',
    );
  }

  final checkIndices = <int>{
    0,
    parsedRanges.length ~/ 2,
    parsedRanges.length - 1,
  };
  for (final cuIndex in checkIndices) {
    final range = parsedRanges[cuIndex];
    // Find a static function symbol inside this CU's range with source info.
    var verifiedInCu = false;
    for (var i = 0; i < symbols.length && !verifiedInCu; i++) {
      final sym = symbols[i];
      if (sym.value < range.start ||
          sym.value >= range.end ||
          sym.name.startsWith('stub ') ||
          sym.name.startsWith('assert type is ') ||
          sym.name == '_kDartIsolateSnapshotInstructions') {
        continue;
      }
      // Function prologues usually have no source position, so probe every
      // PC up to the next symbol instead of just the entry point.
      final end = i + 1 < symbols.length
          ? min(symbols[i + 1].value, range.end)
          : range.end;
      for (var pc = sym.value; pc < end; pc++) {
        final pcOffset = PCOffset(
          pc - isolateStart,
          InstructionsSection.isolate,
        );
        final callInfo = dwarf.callInfoForPCOffset(pcOffset);
        if (callInfo == null) continue;
        if (callInfo.whereType<DartCallInfo>().any(
          (f) =>
              f.filename.isNotEmpty &&
              f.filename != '<unknown file>' &&
              f.line > 0,
        )) {
          verifiedInCu = true;
          break;
        }
      }
    }
    Expect.isTrue(
      verifiedInCu,
      'No function with file and line info in CU $cuIndex of $filePath',
    );
  }
}
