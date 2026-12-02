// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests copying bytes between Wasm-backed and JS-backed typed data.
//
// The bytes are copied in chunks of 64 KB, so this uses lengths around that.

import 'dart:js_interop';
import 'dart:typed_data';

import 'package:expect/expect.dart';

void main() {
  for (final length in [0, 1, 17, 65535, 65536, 65537, 200000]) {
    final bytes = Uint8List(length);
    for (int i = 0; i < length; i++) {
      // 251 is prime, so the pattern doesn't repeat from one chunk to the next.
      bytes[i] = i % 251;
    }
    final signedBytes = Int8List.sublistView(bytes);

    // Wasm -> JS.
    final jsBytes = bytes.toJS.toDart;
    Expect.listEquals(bytes, jsBytes);
    final jsSignedBytes = signedBytes.toJS.toDart;
    Expect.listEquals(signedBytes, jsSignedBytes);

    // JS -> Wasm.
    Expect.listEquals(bytes, Uint8List(length)..setRange(0, length, jsBytes));
    Expect.listEquals(
      signedBytes,
      Int8List(length)..setRange(0, length, jsSignedBytes),
    );

    if (length < 10) continue;

    // The same for parts of the lists.
    Expect.listEquals(
      bytes.sublist(3),
      Uint8List.sublistView(bytes, 3).toJS.toDart,
    );
    Expect.listEquals(
      Uint8List(length)..setRange(5, length - 2, bytes, 3),
      Uint8List(length)..setRange(5, length - 2, jsBytes, 3),
    );
  }
}
