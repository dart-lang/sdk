// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65252:
// AllocationSinking crashed on a StoreIndexed targeting an AllocateObject
// for a typed data view.

import 'dart:typed_data';

import 'package:expect/expect.dart';

@pragma('vm:prefer-inline')
Uint8List asU8(Iterable<int> data) {
  if (data is TypedData) {
    final td = data as TypedData;
    if (td.elementSizeInBytes == 1) {
      return Uint8List.view(td.buffer, td.offsetInBytes, td.lengthInBytes);
    }
  }
  return toU8(data);
}

@pragma('vm:prefer-inline')
Uint8List toU8(Iterable<int> data) {
  if (data is TypedData) {
    final td = data as TypedData;
    if (td.elementSizeInBytes == 1) {
      final n = data.length;
      return Uint8List(n)..setRange(0, n, data);
    }
  }
  throw data;
}

Uint32List toU32(Iterable<int> data) {
  final bytes = toU8(data);
  return Uint32List.view(bytes.buffer, 0, bytes.length >>> 2);
}

@pragma('vm:never-inline')
Int8List a() {
  final signed = Int8List(5);
  for (final List<int> list in [signed]) {
    asU8(list);
  }
  final view = asU8(Int8List.sublistView(signed, 1, 3));
  view[0] = 0x11;
  return signed;
}

@pragma('vm:never-inline')
int b() {
  final words = toU32(Uint8List(8));
  return words.buffer.lengthInBytes;
}

void main() {
  final signed = a();
  Expect.listEquals([0, 0x11, 0, 0, 0], signed);
  Expect.equals(8, b());
}
