// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that in-process DWARF unwinding (backtrace()) can unwind through Dart
// AOT ELF frames via PT_GNU_EH_FRAME / .eh_frame_hdr.

import 'dart:ffi';

import 'package:expect/expect.dart';
import 'package:ffi/ffi.dart';

typedef BacktraceNative = Int Function(Pointer<Pointer<Void>>, Int);
typedef BacktraceDart = int Function(Pointer<Pointer<Void>>, int);

typedef BacktraceSymbolsNative = Pointer<Pointer<Utf8>> Function(
  Pointer<Pointer<Void>>,
  Int,
);
typedef BacktraceSymbolsDart = Pointer<Pointer<Utf8>> Function(
  Pointer<Pointer<Void>>,
  int,
);

late final BacktraceDart backtrace;
late final BacktraceDart backtraceLeaf;
late final BacktraceSymbolsDart? backtraceSymbols;

@pragma('vm:never-inline')
List<int> captureBacktrace(bool leaf) {
  const maxFrames = 64;
  final buffer = calloc<Pointer<Void>>(maxFrames);
  try {
    final count = leaf
        ? backtraceLeaf(buffer, maxFrames)
        : backtrace(buffer, maxFrames);
    print('backtrace(leaf=$leaf) returned $count frames:');
    final syms = backtraceSymbols?.call(buffer, count);
    final pcs = <int>[];
    try {
      for (int i = 0; i < count; i++) {
        final pc = buffer[i].address;
        pcs.add(pc);
        final sym = (syms != null && syms != nullptr && syms[i] != nullptr)
            ? syms[i].toDartString()
            : '';
        print('  #$i 0x${pc.toRadixString(16)} $sym');
      }
    } finally {
      if (syms != null && syms != nullptr) {
        calloc.free(syms);
      }
    }
    return pcs;
  } finally {
    calloc.free(buffer);
  }
}

@pragma('vm:never-inline')
List<int> recurse(int depth, bool leaf) {
  if (depth <= 0) {
    return captureBacktrace(leaf);
  }
  // Prevent tail-call optimization and keep each frame alive on stack.
  final res = recurse(depth - 1, leaf);
  if (res.isEmpty) {
    print(depth);
  }
  return res;
}

void checkTrace(List<int> pcs, int depth, String kind) {
  // Expect at least the recursive Dart frames + captureBacktrace + main +
  // stubs + C++ embedder frames.
  Expect.isTrue(
    pcs.length > depth + 2,
    'Expected backtrace ($kind) to unwind through all $depth Dart frames, '
    'got only ${pcs.length} frames',
  );

  // Verify that the recursive Dart frame PC actually appears repeatedly in
  // the unwound trace.
  final counts = <int, int>{};
  for (final pc in pcs) {
    counts[pc] = (counts[pc] ?? 0) + 1;
  }
  final maxRepeats = counts.values.reduce((a, b) => a > b ? a : b);
  Expect.isTrue(
    maxRepeats >= depth - 1,
    'Expected recursive Dart frame to appear at least ${depth - 1} times in '
    'backtrace ($kind), max repeated PC count was $maxRepeats',
  );
}

void main() {
  const supportedAbis = {
    Abi.linuxX64,
    Abi.linuxArm64,
    Abi.linuxRiscv32,
    Abi.linuxRiscv64,
    Abi.androidX64,
    Abi.androidArm64,
    Abi.androidRiscv64,
  };
  if (!supportedAbis.contains(Abi.current())) {
    return;
  }

  final lib = DynamicLibrary.process();
  if (!lib.providesSymbol('backtrace')) {
    print('backtrace symbol not available on this platform, skipping.');
    return;
  }

  backtrace = lib.lookupFunction<BacktraceNative, BacktraceDart>('backtrace');
  backtraceLeaf = lib.lookupFunction<BacktraceNative, BacktraceDart>(
    'backtrace',
    isLeaf: true,
  );
  if (lib.providesSymbol('backtrace_symbols')) {
    backtraceSymbols = lib
        .lookupFunction<BacktraceSymbolsNative, BacktraceSymbolsDart>(
          'backtrace_symbols',
        );
  } else {
    backtraceSymbols = null;
  }

  const depth = 10;
  checkTrace(recurse(depth, false), depth, 'non-leaf');
  checkTrace(recurse(depth, true), depth, 'leaf');
}
