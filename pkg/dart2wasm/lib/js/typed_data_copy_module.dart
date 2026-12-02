// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data';

import 'package:wasm_builder/wasm_builder.dart' as w;

/// Builds a standalone Wasm module that copies bytes between a
/// `WasmArray<WasmI8>` and its own 64 KB linear memory. It exports:
///
///   * "memory"    : One 64 KB page of linear memory.
///   * "toArray"   : Copies from linear memory to Wasm GC array
///   * "fromArray" : Copies from Wasm GC array to linear memory
///
/// The actual dart2wasm compiled app will include the bytes of this wasm module
/// and compile & instantiate it at runtime.
///
/// This approach is only used if the app may already use a linear memory (e.g.
/// skwasm's ffi memory) and we don't have a guarantee that the runtime supports
/// multiple memories.
///
/// Both app module as well as helper module use `(array (mut i8))` to represent
/// the Wasm GC array. The functions take the array as an `externref` and cast
/// it to that type, which is the same type in both modules.
///
/// See sdk/lib/_internal/wasm/js/js_helper_patch.dart how this is used.
Uint8List buildTypedDataCopyHelperModule() {
  final module = w.ModuleBuilder('', null);
  final memory = module.memories.define(false, 1, 1);
  module.exports.export('memory', memory);

  final arrayType = module.types.defineArray(
    '',
    elementType: w.FieldType(w.PackedType.i8, mutable: true),
  );
  final functionType = module.types.defineFunction([
    w.RefType.extern(nullable: true),
    w.NumType.i32,
    w.NumType.i32,
  ], const []);

  for (final toArray in [true, false]) {
    final function = module.functions.define(functionType);
    final [externArray, arrayOffset, length] = function.locals;
    emitCopyBetweenMemoryAndI8Array(
      function.body,
      memory,
      arrayType,
      externArray,
      arrayOffset,
      length,
      toArray: toArray,
    );
    function.body.end();
    module.exports.export(toArray ? 'toArray' : 'fromArray', function.build());
  }

  final serializer = w.Serializer();
  module.build().serialize(serializer);
  return serializer.data;
}

/// Emits code that copies between Wasm GC array <-> Linear Memory.
///
/// The code is either usedby the app itself or in a helper module (see above in
/// [buildTypedDataCopyHelperModule]).
///
/// If `toArray` is true it copies from [memory] to the array, otherwise from
/// the array to [memory].
///
/// The array is passed as an `externref` ([externArray]) and cast here, rather
/// than as a `(ref $arrayType)`: JS calls these functions, and some engines
/// (e.g. SpiderMonkey) have a much slower JS -> Wasm call path for functions
/// with GC reference parameters, which matters for small copies.
///
/// Wasm has no instruction for copying between a linear memory and a GC array,
/// so this emits an (unrolled) loop that copies byte by byte.
///
/// Modifies [arrayOffset]. The caller has to ensure both ranges are in bounds.
void emitCopyBetweenMemoryAndI8Array(
  w.InstructionsBuilder b,
  w.Memory memory,
  w.ArrayType arrayType,
  w.Local externArray,
  w.Local arrayOffset,
  w.Local length, {
  required bool toArray,
}) {
  const unrollFactor = 16;
  final arrayRefType = w.RefType.def(arrayType, nullable: false);
  final array = b.addLocal(arrayRefType);
  final memoryOffset = b.addLocal(w.NumType.i32);
  final unrolledLength = b.addLocal(w.NumType.i32);

  void pushArrayAndIndex(int i) {
    b.local_get(array);
    b.local_get(arrayOffset);
    if (i != 0) {
      b.i32_const(i);
      b.i32_add();
    }
  }

  b.local_get(externArray);
  b.any_convert_extern();
  b.ref_cast(arrayRefType);
  b.local_set(array);

  b.local_get(length);
  b.i32_const(-unrollFactor);
  b.i32_and();
  b.local_set(unrolledLength);

  // First copy [unrollFactor] bytes per iteration, then the remaining bytes
  // one by one.
  //
  // NOTE: We intentionally do byte accesses on the linear memory instead of
  // multi-byte accesses as this is empirically faster on most engines.
  for (final (end, step) in [(unrolledLength, unrollFactor), (length, 1)]) {
    final loop = b.loop();
    b.local_get(memoryOffset);
    b.local_get(end);
    b.i32_lt_u();
    b.if_();
    for (int i = 0; i < step; i++) {
      if (toArray) {
        pushArrayAndIndex(i);
        b.local_get(memoryOffset);
        b.i32_load8_u(memory, i);
        b.array_set(arrayType);
      } else {
        b.local_get(memoryOffset);
        pushArrayAndIndex(i);
        b.array_get_u(arrayType);
        b.i32_store8(memory, i);
      }
    }
    for (final offset in [memoryOffset, arrayOffset]) {
      b.local_get(offset);
      b.i32_const(step);
      b.i32_add();
      b.local_set(offset);
    }
    b.br(loop);
    b.end();
    b.end();
  }
}
