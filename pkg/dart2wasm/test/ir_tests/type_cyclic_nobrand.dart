// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// typeFilter=Tree
// compilerOption=-O0
// compilerOption=--no-unique-types

// `TreeA` and `TreeB` each form a recursion group with the array type of
// their `children`. The two groups have the same structure, so they are the
// same types and one definition of the group is enough.

import 'dart:_wasm';

void main() {
  print(TreeA(WasmArray<TreeA?>(0)).children.length);
  print(TreeB(WasmArray<TreeB?>(0)).children.length);
}

class TreeA {
  final WasmArray<TreeA?> children;
  TreeA(this.children);
}

class TreeB {
  final WasmArray<TreeB?> children;
  TreeB(this.children);
}
