// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:_internal'
    show
        patch,
        unsafeCast,
        unsafeCastOpaque,
        exportWasmFunction,
        useInModuleCopyMemory;
import 'dart:_js_helper' show JS;
import 'dart:_js_types' show JSArrayBase, JSDataViewImpl;
import 'dart:js_interop';
import 'dart:_string';
import 'dart:_typed_data';
import 'dart:_wasm';
import 'dart:typed_data';

@patch
@pragma('wasm:prefer-inline')
JSStringImpl jsStringFromDartString(String s) => unsafeCast<JSStringImpl>(s);

/// Copies [length] bytes from [wasmArray] (starting at [wasmOffset]) to
/// [jsTypedArray] (starting at [jsOffset]).
///
/// [jsTypedArray] has to be a JS typed array with 1-byte elements: a JS
/// `Int8Array`, `Uint8Array` or `Uint8ClampedArray` (not a JS `Array`).
void _copyFromWasmI8Array(
  WasmExternRef jsTypedArray,
  int jsOffset,
  WasmArray<WasmI8> wasmArray,
  int wasmOffset,
  int length,
) {
  if (length <= 0) return;

  // The offset is passed to JS as an i32, which would truncate a larger value.
  if (jsOffset > 0x7fffffff) {
    throw RangeError.value(jsOffset, 'jsOffset');
  }

  // For a few bytes a JS loop is faster than `set()` with a new view.
  JS<WasmExternRef?>(
    """(helper, jsTypedArray, jsOffset, wasmArray, wasmArrayOffset, length) => {
          if (length <= 24) {
            helper.fromArray(wasmArray, wasmArrayOffset, length);
            const buffer = helper.buffer;
            for (let i = 0; i < length; i++) {
              jsTypedArray[jsOffset + i] = buffer[i];
            }
            return;
          }
          for (let i = 0; i < length; i += 65536) {
            const n = Math.min(length - i, 65536);
            helper.fromArray(wasmArray, wasmArrayOffset + i, n);
            jsTypedArray.set(helper.buffer.subarray(0, n), jsOffset + i);
          }
        }""",
    _copyHelper,
    jsTypedArray,
    jsOffset.toWasmI32(),
    // NOTE: Has to be passed as a `WasmArray<WasmI8>` (not as an `externref`):
    // That keeps the array type on the module boundary, so Binaryen's
    // closed-world optimizations leave it alone and the cast to it in the
    // copy helper module succeeds (see `buildTypedDataCopyHelperModule`).
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

/// Copies [length] bytes from [jsTypedArray] (starting at [jsOffset]) to
/// [wasmArray] (starting at [wasmOffset]).
///
/// [jsTypedArray] has to be a JS typed array with 1-byte elements: a JS
/// `Int8Array`, `Uint8Array` or `Uint8ClampedArray` (not a JS `Array`).
void copyToWasmI8Array(
  WasmExternRef jsTypedArray,
  int jsOffset,
  WasmArray<WasmI8> wasmArray,
  int wasmOffset,
  int length,
) {
  if (length <= 0) return;

  // The offset is passed to JS as an i32, which would truncate a larger value.
  if (jsOffset > 0x7fffffff) {
    throw RangeError.value(jsOffset, 'jsOffset');
  }

  // For a few bytes a JS loop is faster than `set()`.
  JS<WasmExternRef?>(
    """(helper, jsTypedArray, jsOffset, wasmArray, wasmArrayOffset, length) => {
          if (length <= 24) {
            const buffer = helper.buffer;
            for (let i = 0; i < length; i++) {
              buffer[i] = jsTypedArray[jsOffset + i];
            }
            helper.toArray(wasmArray, wasmArrayOffset, length);
            return;
          }
          for (let i = 0; i < length; i += 65536) {
            const start = jsOffset + i;
            const n = Math.min(length - i, 65536);
            // Avoid allocating a view when copying a whole (small) array.
            const whole = start === 0 && n === jsTypedArray.length;
            helper.buffer.set(
              whole ? jsTypedArray : jsTypedArray.subarray(start, start + n),
            );
            helper.toArray(wasmArray, wasmArrayOffset + i, n);
          }
        }""",
    _copyHelper,
    jsTypedArray,
    jsOffset.toWasmI32(),
    // NOTE: Has to be passed as a `WasmArray<WasmI8>` (not as an `externref`):
    // That keeps the array type on the module boundary, so Binaryen's
    // closed-world optimizations leave it alone and the cast to it in the
    // copy helper module succeeds (see `buildTypedDataCopyHelperModule`).
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@pragma('wasm:prefer-inline')
void _copyFromWasmI16Array(
  WasmExternRef jsArray,
  int jsArrayOffset,
  WasmArray<WasmI16> wasmArray,
  int wasmOffset,
  int length,
) {
  JS<WasmExternRef?>(
    """(jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
          const getValue = dartInstance.exports.\$wasmI16ArrayGet;
          for (let i = 0; i < length; i++) {
            jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
          }
        }""",
    jsArray,
    jsArrayOffset.toWasmI32(),
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@pragma('wasm:prefer-inline')
void copyToWasmI16Array(
  WasmExternRef jsArray,
  int jsArrayOffset,
  WasmArray<WasmI16> wasmArray,
  int wasmOffset,
  int length,
) {
  JS<WasmExternRef?>(
    """(jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
          const setValue = dartInstance.exports.\$wasmI16ArraySet;
          for (let i = 0; i < length; i++) {
            setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
          }
        }""",
    jsArray,
    jsArrayOffset.toWasmI32(),
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@pragma('wasm:prefer-inline')
void _copyFromWasmI32Array(
  WasmExternRef jsArray,
  int jsArrayOffset,
  WasmArray<WasmI32> wasmArray,
  int wasmOffset,
  int length,
) {
  // This will make TFA retain [_wasmI32ArrayGet] which will then cause the
  // backend to export it to JS (due to `@pragma('wasm:weak-export', ...)`)
  exportWasmFunction(_wasmI32ArrayGet);

  JS<WasmExternRef?>(
    """(jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
          const getValue = dartInstance.exports.\$wasmI32ArrayGet;
          for (let i = 0; i < length; i++) {
            jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
          }
        }""",
    jsArray,
    jsArrayOffset.toWasmI32(),
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@pragma('wasm:prefer-inline')
void copyToWasmI32Array(
  WasmExternRef jsArray,
  int jsArrayOffset,
  WasmArray<WasmI32> wasmArray,
  int wasmOffset,
  int length,
) {
  // This will make TFA retain [_wasmI32ArraySet] which will then cause the
  // backend to export it to JS (due to `@pragma('wasm:weak-export', ...)`)
  exportWasmFunction(_wasmI32ArraySet);

  JS<WasmExternRef?>(
    """(jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
          const setValue = dartInstance.exports.\$wasmI32ArraySet;
          for (let i = 0; i < length; i++) {
            setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
          }
        }""",
    jsArray,
    jsArrayOffset.toWasmI32(),
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@pragma('wasm:prefer-inline')
void _copyFromWasmF32Array(
  WasmExternRef jsArray,
  int jsArrayOffset,
  WasmArray<WasmF32> wasmArray,
  int wasmOffset,
  int length,
) {
  // This will make TFA retain [_wasmF32ArrayGet] which will then cause the
  // backend to export it to JS (due to `@pragma('wasm:weak-export', ...)`)
  exportWasmFunction(_wasmF32ArrayGet);

  JS<WasmExternRef?>(
    """(jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
          const getValue = dartInstance.exports.\$wasmF32ArrayGet;
          for (let i = 0; i < length; i++) {
            jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
          }
        }""",
    jsArray,
    jsArrayOffset.toWasmI32(),
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@pragma('wasm:prefer-inline')
void copyToWasmF32Array(
  WasmExternRef jsArray,
  int jsArrayOffset,
  WasmArray<WasmF32> wasmArray,
  int wasmOffset,
  int length,
) {
  // This will make TFA retain [_wasmF32ArraySet] which will then cause the
  // backend to export it to JS (due to `@pragma('wasm:weak-export', ...)`)
  exportWasmFunction(_wasmF32ArraySet);

  JS<WasmExternRef?>(
    """(jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
          const setValue = dartInstance.exports.\$wasmF32ArraySet;
          for (let i = 0; i < length; i++) {
            setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
          }
        }""",
    jsArray,
    jsArrayOffset.toWasmI32(),
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@pragma('wasm:prefer-inline')
void _copyFromWasmF64Array(
  WasmExternRef jsArray,
  int jsArrayOffset,
  WasmArray<WasmF64> wasmArray,
  int wasmOffset,
  int length,
) {
  // This will make TFA retain [_wasmF64ArrayGet] which will then cause the
  // backend to export it to JS (due to `@pragma('wasm:weak-export', ...)`)
  exportWasmFunction(_wasmF64ArrayGet);

  JS<WasmExternRef?>(
    """(jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
          const getValue = dartInstance.exports.\$wasmF64ArrayGet;
          for (let i = 0; i < length; i++) {
            jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
          }
        }""",
    jsArray,
    jsArrayOffset.toWasmI32(),
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@pragma('wasm:prefer-inline')
void copyToWasmF64Array(
  WasmExternRef jsArray,
  int jsArrayOffset,
  WasmArray<WasmF64> wasmArray,
  int wasmOffset,
  int length,
) {
  // This will make TFA retain [_wasmF64ArraySet] which will then cause the
  // backend to export it to JS (due to `@pragma('wasm:weak-export', ...)`)
  exportWasmFunction(_wasmF64ArraySet);

  JS<WasmExternRef?>(
    """(jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
          const setValue = dartInstance.exports.\$wasmF64ArraySet;
          for (let i = 0; i < length; i++) {
            setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
          }
        }""",
    jsArray,
    jsArrayOffset.toWasmI32(),
    wasmArray,
    wasmOffset.toWasmI32(),
    length.toWasmI32(),
  );
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsInt8ArrayFromDartInt8List(Int8List l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSInt8Array.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is I8List) {
    _copyFromWasmI8Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }
  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsUint8ArrayFromDartUint8List(Uint8List l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSUint8Array.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is U8List) {
    _copyFromWasmI8Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }

  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsUint8ClampedArrayFromDartUint8ClampedList(Uint8ClampedList l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSUint8ClampedArray.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is U8ClampedList) {
    _copyFromWasmI8Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }
  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsInt16ArrayFromDartInt16List(Int16List l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSInt16Array.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is I16List) {
    _copyFromWasmI16Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }
  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsUint16ArrayFromDartUint16List(Uint16List l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSUint16Array.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is U16List) {
    _copyFromWasmI16Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }
  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsInt32ArrayFromDartInt32List(Int32List l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSInt32Array.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is I32List) {
    _copyFromWasmI32Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }

  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsUint32ArrayFromDartUint32List(Uint32List l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSUint32Array.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is U32List) {
    _copyFromWasmI32Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }
  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsFloat32ArrayFromDartFloat32List(Float32List l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSFloat32Array.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is F32List) {
    _copyFromWasmF32Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }
  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsFloat64ArrayFromDartFloat64List(Float64List l) {
  assert(l is! JSArrayBase);
  final length = l.length;

  final jsArray = JSFloat64Array.withLength(length);
  final jsArrayRef = (jsArray as JSValue).toExternRef!;
  if (l is F64List) {
    _copyFromWasmF64Array(jsArrayRef, 0, l.data, l.offsetInElements, length);
  } else {
    jsArray.toDart.setRange(0, length, l);
  }
  return jsArrayRef;
}

@patch
@pragma('wasm:prefer-inline')
WasmExternRef jsDataViewFromDartByteData(ByteData l, int length) {
  assert(l is! JSDataViewImpl);

  final jsArrayBuffer = JSArrayBuffer(length);
  final jsArray = JSUint8Array(jsArrayBuffer, 0, length);
  if (l is I8ByteData) {
    _copyFromWasmI8Array(
      (jsArray as JSValue).toExternRef!,
      0,
      l.data,
      l.offsetInBytes,
      length,
    );
  } else {
    jsArray.toDart.setRange(0, length, Uint8List.sublistView(l, 0, length));
  }

  return (JSDataView(jsArrayBuffer, 0, length) as JSValue).toExternRef!;
}

@pragma("wasm:weak-export", "\$wasmI8ArrayGet")
WasmI32 _wasmI8ArrayGet(WasmExternRef? ref, WasmI32 index) {
  final array = unsafeCastOpaque<WasmArray<WasmI8>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  return array.readUnsigned(index.toIntUnsigned()).toWasmI32();
}

@pragma("wasm:export", "\$wasmI16ArrayGet")
WasmI32 _wasmI16ArrayGet(WasmExternRef? ref, WasmI32 index) {
  final array = unsafeCastOpaque<WasmArray<WasmI16>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  return array.readUnsigned(index.toIntUnsigned()).toWasmI32();
}

@pragma("wasm:export", "\$wasmI16ArraySet")
WasmVoid _wasmI16ArraySet(WasmExternRef? ref, WasmI32 index, WasmI32 value) {
  final array = unsafeCastOpaque<WasmArray<WasmI16>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  array.write(index.toIntUnsigned(), value.toIntUnsigned());
  return WasmVoid();
}

@pragma("wasm:weak-export", "\$wasmI32ArrayGet")
WasmI32 _wasmI32ArrayGet(WasmExternRef? ref, WasmI32 index) {
  final array = unsafeCastOpaque<WasmArray<WasmI32>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  return array.readUnsigned(index.toIntUnsigned()).toWasmI32();
}

@pragma("wasm:weak-export", "\$wasmI32ArraySet")
WasmVoid _wasmI32ArraySet(WasmExternRef? ref, WasmI32 index, WasmI32 value) {
  final array = unsafeCastOpaque<WasmArray<WasmI32>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  array.write(index.toIntUnsigned(), value.toIntUnsigned());
  return WasmVoid();
}

@pragma("wasm:weak-export", "\$wasmF32ArrayGet")
WasmF32 _wasmF32ArrayGet(WasmExternRef? ref, WasmI32 index) {
  final array = unsafeCastOpaque<WasmArray<WasmF32>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  return array[index.toIntUnsigned()];
}

@pragma("wasm:weak-export", "\$wasmF32ArraySet")
WasmVoid _wasmF32ArraySet(WasmExternRef? ref, WasmI32 index, WasmF32 value) {
  final array = unsafeCastOpaque<WasmArray<WasmF32>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  array[index.toIntUnsigned()] = value;
  return WasmVoid();
}

@pragma("wasm:weak-export", "\$wasmF64ArrayGet")
WasmF64 _wasmF64ArrayGet(WasmExternRef? ref, WasmI32 index) {
  final array = unsafeCastOpaque<WasmArray<WasmF64>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  return array[index.toIntUnsigned()];
}

@pragma("wasm:weak-export", "\$wasmF64ArraySet")
WasmVoid _wasmF64ArraySet(WasmExternRef? ref, WasmI32 index, WasmF64 value) {
  final array = unsafeCastOpaque<WasmArray<WasmF64>>(
    unsafeCast<WasmExternRef>(ref).internalize(),
  );
  array[index.toIntUnsigned()] = value;
  return WasmVoid();
}

/// JS object for copying bytes between JS typed arrays and `WasmArray<WasmI8>`
/// via a 64 KB linear memory staging buffer, which avoids a JS <-> Wasm call
/// per byte:
///
///     {
///       buffer,    // `Uint8Array` view of the linear memory
///       toArray,   // (array, offset, length): memory[0..length) -> array
///       fromArray, // (array, offset, length): array -> memory[0..length)
///     }
///
/// If the main module is not expected to have another linear memory
/// ([useInModuleCopyMemory]), it contains the staging memory and the copy
/// functions itself, so no Wasm code has to be compiled at runtime.
///
/// Otherwise (e.g. Flutter's skwasm with `--import-shared-memory`, FFI, or
/// experimental Wasm interop) they live in a tiny helper module that is
/// instantiated on first use, so the main module stays single-memory for
/// browsers without Wasm multi-memory support (such as Safari <= 26.x).
final WasmExternRef _copyHelper = useInModuleCopyMemory
    ? _createInModuleCopyHelper()
    : _instantiateCopyHelperModule();

WasmExternRef _createInModuleCopyHelper() {
  // This will make TFA retain the copy functions which will then cause the
  // backend to export them to JS (due to `@pragma('wasm:weak-export', ...)`),
  // along with the linear memory they use (`$copyMemory`).
  exportWasmFunction(_copyMemoryToWasmI8Array);
  exportWasmFunction(_copyWasmI8ArrayToMemory);

  return JS<WasmExternRef>(r"""() => ({
          buffer: new Uint8Array(dartInstance.exports.$copyMemory.buffer),
          toArray: dartInstance.exports.$copyMemoryToWasmI8Array,
          fromArray: dartInstance.exports.$copyWasmI8ArrayToMemory,
        })""");
}

WasmExternRef _instantiateCopyHelperModule() {
  // This will make TFA retain [_wasmI8ArrayGet] which will then cause the
  // backend to export it to JS (due to `@pragma('wasm:weak-export', ...)`)
  exportWasmFunction(_wasmI8ArrayGet);

  final moduleBytes = _copyHelperModuleBytes();
  return JS<WasmExternRef>(
    r"""(moduleBytes, length) => {
          const getByte = dartInstance.exports.$wasmI8ArrayGet;
          const bytes = Uint8Array.from(
            { length },
            (_, i) => getByte(moduleBytes, i),
          );
          const { memory, toArray, fromArray } = new WebAssembly.Instance(
            new WebAssembly.Module(bytes),
          ).exports;
          return { buffer: new Uint8Array(memory.buffer), toArray, fromArray };
        }""",
    moduleBytes,
    moduleBytes.length.toWasmI32(),
  );
}

/// Copies bytes from [memory] to [array].
@pragma('wasm:weak-export', '\$copyMemoryToWasmI8Array')
@pragma('wasm:intrinsic')
external WasmVoid _copyMemoryToWasmI8Array(
  WasmExternRef? array,
  WasmI32 arrayOffset,
  WasmI32 length,
);

/// Copies bytes from [array] to [memory].
@pragma('wasm:weak-export', '\$copyWasmI8ArrayToMemory')
@pragma('wasm:intrinsic')
external WasmVoid _copyWasmI8ArrayToMemory(
  WasmExternRef? array,
  WasmI32 arrayOffset,
  WasmI32 length,
);

/// The bytes of the helper module
///
/// See `buildTypedDataCopyHelperModule` in
/// pkg/dart2wasm/lib/js/typed_data_copy_module.dart
@pragma('wasm:intrinsic')
external WasmArray<WasmI8> _copyHelperModuleBytes();
