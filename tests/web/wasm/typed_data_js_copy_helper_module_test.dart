// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// dart2wasmOptions=--extra-compiler-option=--enable-experimental-wasm-interop

// Runs `typed_data_js_copy_test.dart` with a flag that lets programs have
// linear memories of their own. The compiler then doesn't add a linear memory
// for the byte copies to the main module: they go through a separately
// instantiated helper module instead.

import 'typed_data_js_copy_test.dart' as test;

void main() => test.main();
