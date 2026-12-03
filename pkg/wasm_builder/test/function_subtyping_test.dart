// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart';
import 'package:wasm_builder/wasm_builder.dart';

void main() {
  testDefineFunctionKeyIncludesSuperType();
  testCallRefSubtyping();
}

void testDefineFunctionKeyIncludesSuperType() {
  final types = TypesBuilder();
  final base = types.defineFunction(const [], const []);
  final sub = types.defineFunction(const [], const [], superType: base);
  final subAgain = types.defineFunction(const [], const [], superType: base);
  final subSub = types.defineFunction(const [], const [], superType: sub);

  Expect.notIdentical(base, sub);
  Expect.identical(sub, subAgain);
  Expect.notIdentical(sub, subSub);
  Expect.identical(base, sub.superType);
  Expect.identical(sub, subSub.superType);
}

void testCallRefSubtyping() {
  final mod = ModuleBuilder('test', null);

  void callRef(HeapType callee, FunctionType target) {
    InstructionsBuilder(mod, const [], target.outputs)
      ..ref_null(callee)
      ..call_ref(target)
      ..end();
  }

  // Accepts a proper subtype (narrower return type) and `nofunc`.
  final base = mod.types.defineFunction(const [], const [
    RefType.any(nullable: true),
  ]);
  final sub = mod.types.defineFunction(const [], const [
    RefType.any(nullable: false),
  ], superType: base);
  callRef(sub, base);
  callRef(HeapType.nofunc, base);

  // Rejects a structurally equal non-subtype (supertype where subtype expected).
  final superFn = mod.types.defineFunction(const [], const []);
  final childFn = mod.types.defineFunction(
    const [],
    const [],
    superType: superFn,
  );
  assert(() {
    Expect.throws<ValidationError>(() => callRef(superFn, childFn));
    return true;
  }());
}
