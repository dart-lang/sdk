// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies that dart2wasm-compiled apps import JS helpers (**) with specific
// wasm function signatures. This guarantees that wasm engines (e.g. V8)
// recognize those and can inline the Wasm->JS calls.
//
// (**) The JS imports for
//   * `DataView.prototype.*`
//   * `String.prototype.{toLowerCase,indexOf}`
//
// NOTE: The functions need to use `null ref extern` (aka `externref`) -- the
// non-nullable version isn't recognized by the engines.

import 'dart:io';

import 'package:expect/expect.dart';
import 'package:path/path.dart' as path;
import 'package:wasm_builder/src/ir/ir.dart' as w;
import 'package:wasm_builder/src/serialize/deserializer.dart';

import 'util.dart';

Future<void> main() async {
  if (!Platform.isLinux && !Platform.isMacOS) return;

  await withTempDir((String tempDir) async {
    final dartFile = path.join(tempDir, 'well_known_imports.dart');
    final wasmFile = path.join(tempDir, 'well_known_imports.wasm');
    File(dartFile).writeAsStringSync(_testProgram);

    await run([
      dartAotExecutable,
      dart2wasmSnapshot,
      '--platform=$platformDill',
      '-O0',
      '--no-strip-wasm',
      dartFile,
      wasmFile,
    ]);

    final module = w.Module.deserialize(
      Deserializer(File(wasmFile).readAsBytesSync()),
    );
    final definedByName = {
      for (final fn in module.functions.defined)
        if (fn.functionName != null) fn.functionName!: fn,
    };

    for (final MapEntry(key: helperName, value: expected)
        in _expectedSignatures.entries) {
      final fn = definedByName[helperName]!;

      final importedCalls = [
        for (final instr in fn.body.instructions)
          if (instr is w.Call && instr.function is w.ImportedFunction)
            instr.function as w.ImportedFunction,
      ];
      Expect.equals(1, importedCalls.length);

      final actualType = importedCalls.single.type;
      Expect.listEquals(expected.inputs, actualType.inputs);
      Expect.listEquals(expected.outputs, actualType.outputs);
    }
  });
}

const _externRef = w.RefType.extern(nullable: true);

typedef _Signature = ({List<w.ValueType> inputs, List<w.ValueType> outputs});

final Map<String, _Signature> _expectedSignatures = {
  '_dataViewByteLength': (inputs: [_externRef], outputs: [w.NumType.f64]),
  ..._dataViewBytePair('Int8'),
  ..._dataViewBytePair('Uint8'),
  ..._dataViewPair('Int16', w.NumType.i32),
  ..._dataViewPair('Uint16', w.NumType.i32),
  ..._dataViewPair('Int32', w.NumType.i32),
  ..._dataViewPair('Uint32', w.NumType.i32),
  ..._dataViewPair('BigInt64', w.NumType.i64),
  ..._dataViewPair('BigUint64', w.NumType.i64),
  ..._dataViewPair('Float32', w.NumType.f32),
  ..._dataViewPair('Float64', w.NumType.f64),
  '_jsStringToLowerCase': (inputs: [_externRef], outputs: [_externRef]),
  '_jsStringIndexOf': (
    inputs: [_externRef, _externRef, w.NumType.i32],
    outputs: [w.NumType.i32],
  ),
};

Map<String, _Signature> _dataViewBytePair(String kind) => {
  '_get$kind': (inputs: [_externRef, w.NumType.i32], outputs: [w.NumType.i32]),
  '_set$kind': (
    inputs: [_externRef, w.NumType.i32, w.NumType.i32],
    outputs: [],
  ),
};

Map<String, _Signature> _dataViewPair(String kind, w.ValueType valueType) => {
  '_get$kind': (
    inputs: [_externRef, w.NumType.i32, w.NumType.i32],
    outputs: [valueType],
  ),
  '_set$kind': (
    inputs: [_externRef, w.NumType.i32, valueType, w.NumType.i32],
    outputs: [],
  ),
};

const _testProgram = r'''
import 'dart:js_interop';
import 'dart:typed_data';

final kTrue = int.parse('1') == 1;
final kOffset = int.parse('0');
final kValue = int.parse('42');
final kDouble = double.parse('3.5');
final kString = kTrue ? 'Hello World' : 'Foo Bar';
final kPattern = kTrue ? 'World' : 'Bar';

void main() {
  final bd = JSDataView(JSArrayBuffer(16)).toDart;
  final bytes = JSUint8Array.withLength(16).toDart;
  print(bytes.lengthInBytes);

  bd.setInt8(kOffset, kValue);
  print(bd.getInt8(kOffset));
  bd.setUint8(kOffset, kValue);
  print(bd.getUint8(kOffset));
  bd.setInt16(kOffset, kValue, Endian.little);
  print(bd.getInt16(kOffset, Endian.little));
  bd.setUint16(kOffset, kValue, Endian.little);
  print(bd.getUint16(kOffset, Endian.little));
  bd.setInt32(kOffset, kValue, Endian.little);
  print(bd.getInt32(kOffset, Endian.little));
  bd.setUint32(kOffset, kValue, Endian.little);
  print(bd.getUint32(kOffset, Endian.little));
  bd.setInt64(kOffset, kValue, Endian.little);
  print(bd.getInt64(kOffset, Endian.little));
  bd.setUint64(kOffset, kValue, Endian.little);
  print(bd.getUint64(kOffset, Endian.little));
  bd.setFloat32(kOffset, kDouble, Endian.little);
  print(bd.getFloat32(kOffset, Endian.little));
  bd.setFloat64(kOffset, kDouble, Endian.little);
  print(bd.getFloat64(kOffset, Endian.little));

  print(kString.toLowerCase());
  print(kString.indexOf(kPattern, kOffset));
}
''';
