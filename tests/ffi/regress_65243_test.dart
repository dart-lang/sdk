// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// VMOptions=
// VMOptions=--deterministic

// Regression test for https://github.com/dart-lang/sdk/issues/65243.
//
// Verify that deoptimization correctly materializes allocation-sunk
// ExternalTypedData objects (created via Pointer.asTypedList) without
// corrupting PointerBase.data with a tagged integer.

import 'dart:ffi';
import 'dart:typed_data';

import 'package:expect/expect.dart';
import 'package:ffi/ffi.dart';

@pragma('vm:never-inline')
void writeNulTerminatedSlice(
  Pointer<Uint8> base,
  int totalBytes,
  int offset,
  Uint8List bytes,
) {
  final view = base.asTypedList(totalBytes);
  if (bytes.isNotEmpty) {
    view.setRange(offset, offset + bytes.length, bytes);
  }
  view[offset + bytes.length] = 0;
}

@pragma('vm:never-inline')
int readAndWriteInt32(Pointer<Int32> base, int count, Int32List src) {
  final view = base.asTypedList(count);
  if (src.isNotEmpty) {
    view.setRange(0, src.length, src);
  }
  return view.length + view[0];
}

void main() {
  using((arena) {
    final totalBytes = 128;
    final ptr = arena.allocate<Uint8>(totalBytes);
    final internalBytes = Uint8List.fromList(
      List<int>.generate(32, (i) => i + 1),
    );
    final backing = Uint8List.fromList(List<int>.generate(64, (i) => i + 100));
    final viewBytes = Uint8List.sublistView(backing, 8, 40);

    // Warm up with internal _Uint8List so writeNulTerminatedSlice gets
    // optimized and sinks the _ExternalUint8Array allocation.
    for (int i = 0; i < 10000; i++) {
      writeNulTerminatedSlice(ptr, totalBytes, 8, internalBytes);
    }
    Expect.listEquals(
      internalBytes,
      ptr.asTypedList(totalBytes).sublist(8, 40),
    );
    Expect.equals(0, ptr[40]);

    // Transitioning to _Uint8ArrayView triggers CheckClass deoptimization
    // inside writeNulTerminatedSlice, materializing the sunk external array.
    writeNulTerminatedSlice(ptr, totalBytes, 8, viewBytes);
    Expect.listEquals(viewBytes, ptr.asTypedList(totalBytes).sublist(8, 40));
    Expect.equals(0, ptr[40]);
  });

  using((arena) {
    final count = 16;
    final ptr = arena.allocate<Int32>(count);
    final internalList = Int32List.fromList([10, 20, 30, 40]);
    final backing = Int32List.fromList([0, 100, 200, 300, 400, 0]);
    final viewList = Int32List.sublistView(backing, 1, 5);

    for (int i = 0; i < 10000; i++) {
      Expect.equals(count + 10, readAndWriteInt32(ptr, count, internalList));
    }
    Expect.equals(count + 100, readAndWriteInt32(ptr, count, viewList));
    Expect.listEquals(viewList, ptr.asTypedList(count).sublist(0, 4));
  });
}
