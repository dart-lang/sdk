// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:expect/expect.dart';
import 'package:ffi/ffi.dart';

@ffi.Native<ffi.Int Function(ffi.Pointer<ffi.Char>, ffi.Int)>()
external int mkfifo(ffi.Pointer<ffi.Char> pathname, int mode);

void main() {
  if (!Platform.isLinux) {
    return;
  }
  final tmp = Directory.systemTemp.createTempSync('append-non-seekable');
  try {
    final fifo = '${tmp.path}/fifo';
    using((arena) {
      // 438 => rw-rw-rw-
      if (mkfifo(fifo.toNativeUtf8(allocator: arena).cast(), 438) == -1) {
        throw FileSystemException('mkfifo failed');
      }
    });
    final before = _openFdCount();
    const attempts = 64;
    for (var i = 0; i < attempts; i++) {
      Expect.throws(() {
        File(fifo).openSync(mode: FileMode.append);
      }, (error) => error is FileSystemException);
    }
    final after = _openFdCount();
    // A leaked descriptor per attempt would land well above this slack.
    Expect.isTrue(after <= before + 8);
  } finally {
    tmp.deleteSync(recursive: true);
  }
}

int _openFdCount() => Directory('/proc/self/fd').listSync().length;
