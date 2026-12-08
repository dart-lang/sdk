// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies that FFI callback trampoline pages are mapped from the snapshot
// file instead of being filled by copying when --ffi_callbacks_must_remap is
// set. The flag only has an effect in AOT mode on Linux and Android, where the
// VM fails if the pages can't be mapped.

// VMOptions=--ffi_callbacks_must_remap=procquery
// VMOptions=--ffi_callbacks_must_remap=procmaps

import 'dart:ffi';
import 'dart:io';

import 'package:expect/config.dart';
import 'package:expect/expect.dart';

typedef NativeCallback = IntPtr Function(IntPtr);
typedef DartCallback = int Function(int);

// Exceeds FfiCallbackMetadata::NumCallbackTrampolinesPerPage() on all
// architectures, so that more than one trampoline page is allocated.
const int kCallbackCount = 8500;

String? mappingPath(int address) {
  for (final line in File('/proc/self/maps').readAsLinesSync()) {
    final fields = line.split(RegExp(r'\s+'));
    final range = fields[0].split('-');
    final start = int.parse(range[0], radix: 16);
    final end = int.parse(range[1], radix: 16);
    if (start <= address && address < end) {
      return fields.length > 5 ? fields.sublist(5).join(' ') : null;
    }
  }
  throw 'No mapping contains ${address.toRadixString(16)}';
}

void main() {
  final callables = <NativeCallable<NativeCallback>>[];
  try {
    for (var i = 0; i < kCallbackCount; i++) {
      final addend = i;
      callables.add(
        NativeCallable<NativeCallback>.isolateLocal(
          (int x) => x + addend,
          exceptionalReturn: -1,
        ),
      );
    }
    final first = callables.first.nativeFunction;
    final last = callables.last.nativeFunction;
    Expect.equals(10, first.asFunction<DartCallback>()(10));
    Expect.equals(10 + kCallbackCount - 1, last.asFunction<DartCallback>()(10));

    if ((Platform.isLinux || Platform.isAndroid) && isVmAotConfiguration) {
      for (final address in [first.address, last.address]) {
        final path = mappingPath(address);
        Expect.isTrue(
          path != null && path.startsWith('/'),
          'Trampoline at ${address.toRadixString(16)} is not mapped from a '
          'file: $path',
        );
      }
    }
  } finally {
    for (final c in callables) {
      c.close();
    }
  }
}
