// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:_internal' show patch, unsafeCast;
import 'dart:_js_helper' as js_helper;
import 'dart:_js_helper' hide JS;
import 'dart:_js_types' as js_types;
import 'dart:_string';
import 'dart:_wasm';
import 'dart:collection';
import 'dart:typed_data';

@patch
js_types.JSObjectType _createObjectLiteral() =>
    JSObjectType(JSValue(js_helper.newObjectRaw()));

// This should match the global context we use in our static interop lowerings.
@patch
JSObject get globalContext =>
    JSObject._(JSObjectType(JSValue(globalThisRaw())));

// Helper for working with the JSAny? top type in a backend agnostic way.
@patch
extension NullableUndefineableJSAnyExtension on JSAny? {
  // TODO(joshualitt): To support incremental migration of existing users to
  // reified `JSUndefined` and `JSNull`, we have to handle the case where
  // `this == null`. However, after migration we can remove these checks.
  @patch
  bool get isUndefined => throw UnimplementedError(
    "JS 'null' and 'undefined' are internalized as "
    "Dart null in dart2wasm. As such, they can not be differentiated and "
    "this API should not be used when compiling to Wasm.",
  );

  @patch
  bool get isNull => throw UnimplementedError(
    "JS 'null' and 'undefined' are internalized as "
    "Dart null in dart2wasm. As such, they can not be differentiated and "
    "this API should not be used when compiling to Wasm.",
  );
}

@patch
extension JSAnyUtilityExtension on JSAny? {
  @patch
  bool typeofEquals(String type) => js_helper
      .JS<WasmI32>(
        '(o, t) => typeof o === t',
        this.toExternRef,
        type.toJS.toExternRef,
      )
      .toBool();

  @patch
  bool instanceof(JSFunction constructor) => js_helper
      .JS<WasmI32>(
        '(o, c) => o instanceof c',
        toExternRef,
        constructor.toExternRef,
      )
      .toBool();

  @patch
  Object? dartify() {
    final convertedObjects = HashMap<Object?, Object?>.identity();
    Object? convert(Object? o) {
      if (convertedObjects.containsKey(o)) {
        return convertedObjects[o];
      }
      // Because [List] needs to be shallowly converted across the interop
      // boundary, we have to double check for the case where a shallowly
      // converted [List] is passed back into [dartify].
      if (o is List<Object?>) {
        final converted = <Object?>[];
        for (final item in o) {
          converted.add(convert(item));
        }
        return converted;
      }
      if (o is! JSValue) return o;
      WasmExternRef ref = o.toExternRef;
      final refType = externRefType(ref);
      // TODO(srujzs): Either handle Date and Promise, or remove them completely
      // from the conversion (preferred) across all backends.
      if (refType == ExternRefType.unknown && isJSSimpleObject(ref)) {
        final dartMap = <Object?, Object?>{};
        convertedObjects[o] = dartMap;
        // Keys will be a list of Dart [String]s.
        final keys = toDartList(
          js_helper.JS<WasmExternRef>('o => Object.keys(o)', jsifyRaw(o)),
        );
        for (int i = 0; i < keys.length; i++) {
          final key = keys[i];
          if (key != null) {
            dartMap[key] = convert(
              JSValue.box(getPropertyRaw(ref, jsifyRaw(key))),
            );
          }
        }
        return dartMap;
      }
      if (refType == ExternRefType.array) {
        final dartList = <Object?>[];
        convertedObjects[o] = dartList;
        final length = (o as JSObject)
            .getProperty<JSNumber>('length'.toJS)
            .toDartInt;
        for (int i = 0; i < length; i++) {
          dartList.add(convert(JSValue.box(objectReadIndex(ref, i))));
        }
        return dartList;
      }
      return dartifyRaw(ref, refType);
    }

    return convert(this);
  }
}

// Utility extensions for Object?.
@patch
extension NullableObjectUtilExtension on Object? {
  @patch
  JSAny? jsify() {
    // Converted values are always `JSAny?`, but use `Object?` in the map type
    // to make type checks in the methods faster.
    final convertedObjects = HashMap<Object?, Object?>.identity();
    JSValue? convert(Object? o) {
      if (o == null) {
        return null;
      }

      if (convertedObjects.containsKey(o)) {
        return unsafeCast<JSValue?>(convertedObjects[o]);
      }

      // TODO(srujzs): We do these checks again in `jsifyRaw`. We should
      // refactor this code so we don't have to, but we have to be careful about
      // the `Iterable` check below.
      if (o is num ||
          o is bool ||
          o is JSValue ||
          o is String ||
          (o is TypedData &&
              (o is Int8List ||
                  o is Uint8List ||
                  o is Uint8ClampedList ||
                  o is Int16List ||
                  o is Uint16List ||
                  o is Int32List ||
                  o is Uint32List ||
                  o is Float32List ||
                  o is Float64List ||
                  o is ByteData)) ||
          o is ByteBuffer) {
        return JSValue.box(jsifyRaw(o));
      }

      if (o is Map<Object?, Object?>) {
        final convertedMap = newObjectRaw();
        final convertedMapBox = JSValue(convertedMap);
        convertedObjects[o] = convertedMapBox;
        for (final key in o.keys) {
          final convertedKey = convert(key);
          setPropertyRaw(
            convertedMap,
            convertedKey.toExternRef,
            convert(o[key]).toExternRef,
          );
        }
        return convertedMapBox;
      } else if (o is Iterable<Object?>) {
        final convertedIterable = newArrayRaw();
        final convertedIterableBox = JSValue(convertedIterable);
        convertedObjects[o] = convertedIterableBox;
        for (final item in o) {
          js_types.arrayPush(convertedIterable, JSValue.unbox(convert(item)));
        }
        return convertedIterableBox;
      } else {
        // None of the objects left will require recursive conversions.
        return JSValue.box(jsifyRaw(o));
      }
    }

    return convert(this) as JSAny?;
  }

  @patch
  bool isA<T>() => throw UnimplementedError(
    "This should never be called. Calls to 'isA' should have been "
    'transformed by the interop transformer.',
  );
}

// -----------------------------------------------------------------------------
// JSExportedDartFunction <-> Function
@patch
extension JSExportedDartFunctionToFunction<T extends Function>
    on JSExportedDartFunction<T> {
  @patch
  T get toDart {
    final ref = toExternRef;
    if (!js_helper.isJSWrappedDartFunction(ref)) {
      throw 'Expected JS wrapped function, but got type '
          '${js_helper.typeof(ref)}.';
    }
    return unwrapJSWrappedDartFunction(ref) as T;
  }
}

@patch
extension FunctionToJSExportedDartFunction<T extends Function> on T {
  @patch
  JSExportedDartFunction<T> get toJS => throw UnimplementedError(
    "This should never be called. Calls to 'toJS' should have been "
    'transformed by the interop transformer.',
  );

  @patch
  JSExportedDartFunction<T> get toJSCaptureThis => throw UnimplementedError(
    "'toJSCaptureThis' should never directly be called. Calls to "
    "'toJSCaptureThis' should have been transformed by the interop "
    'transformer.',
  );
}

@patch
extension FunctionToJSExportedDartFunctionVarArgs<
  R extends JSAny?,
  E extends JSAny?
>
    on R Function(JSArray<E>) {
  // TODO(https://github.com/dart-lang/sdk/issues/64214) - avoid
  // double-wrapping.
  @patch
  JSExportedDartFunction<R Function(JSArray<E>)> get toJSVarArgs =>
      JSExportedDartFunction<R Function(JSArray<E>)>._(
        JSExportedDartFunctionType(
          JSValue(
            js_helper.JS<WasmExternRef>('''(f) => {
              const result = (...args) => f(args);
              finalizeWrapper(f.dartFunction, result);
              return result;
            }''', this.toJS.toExternRef),
          ),
        ),
      );
}

@patch
extension FunctionToJSExportedDartFunctionCaptureThisVarArgs<
  R extends JSAny?,
  T extends JSObject,
  E extends JSAny?
>
    on R Function(T, JSArray<E>) {
  // TODO(https://github.com/dart-lang/sdk/issues/64214) - avoid
  // double-wrapping.
  @patch
  JSExportedDartFunction<R Function(T, JSArray<E>)>
  get toJSCaptureThisVarArgs =>
      JSExportedDartFunction<R Function(T, JSArray<E>)>._(
        JSExportedDartFunctionType(
          JSValue(
            js_helper.JS<WasmExternRef>('''(f) => {
              const result = function(...args) {
                return f(this, args);
              };
              finalizeWrapper(f.dartFunction, result);
              return result;
            }''', this.toJS.toExternRef),
          ),
        ),
      );
}

// Embedded global property for wrapped Dart objects passed via JS interop.
//
// This is a Symbol so that different Dart applications don't share Dart
// objects from different Dart runtimes. We expect all JSBoxedDartObjects to
// have this Symbol.
final WasmExternRef _jsBoxedDartObjectPropertyExternRef = js_helper
    .JS<WasmExternRef>('() => Symbol("jsBoxedDartObjectProperty")');

// Returns the value of the property we embed in every `JSBoxedDartObject` in
// `any`.
WasmExternRef? _getJSBoxedDartObjectPropertyValue(JSAny any) =>
    js_helper.JS<WasmExternRef?>(
      '(o,s) => o[s]',
      any.toExternRef,
      _jsBoxedDartObjectPropertyExternRef,
    );

// Following are used in the `isA` transform.
bool _isJSAny(Object? any) => any is JSValue && !any.isExternalizedDartValue;

bool _isNullableJSAny(Object? any) => any == null || _isJSAny(any);

bool _isJSBoxedDartObject(Object? any) =>
    _isJSAny(any) &&
    !isDartNull(_getJSBoxedDartObjectPropertyValue(unsafeCast<JSAny>(any)));

bool _isNullableJSBoxedDartObject(Object? any) =>
    any == null || _isJSBoxedDartObject(any);

bool _isJSWrappedPromiseError(Object? any) =>
    any.isA<JSError>() &&
    unsafeCast<JSError>(any).hasProperty(_wrappedPromiseErrorMarker).toDart;

bool _isNullableJSWrappedPromiseError(Object? any) =>
    any == null || _isJSWrappedPromiseError(any);

bool _isJSObject(Object? any) =>
    _isJSAny(any) &&
    // No need to check for null when doing typeof check since that's handled
    // already by _isJSAny.
    js_helper.JS<WasmI32>("""(o) => {
          const typeofValue = typeof o;
          return (typeofValue === 'object') ||
              typeofValue === 'function';
        }""", unsafeCast<JSAny>(any).toExternRef).toBool();

bool _isNullableJSObject(Object? any) => any == null || _isJSObject(any);

bool _isJSExportedDartFunction<T extends Function>(Object? any) {
  if (!_isJSAny(any)) return false;
  final ref = unsafeCast<JSAny>(any).toExternRef;
  if (!js_helper.isJSWrappedDartFunction(ref)) return false;
  if (T == Function) return true;
  final function = js_helper.unwrapJSWrappedDartFunction(ref);
  return function is T;
}

bool _isNullableJSExportedDartFunction<T extends Function>(Object? any) =>
    any == null || _isJSExportedDartFunction<T>(any);

bool _isJSArray(Object? any) {
  return _isJSAny(any) &&
      js_helper
          .JS<WasmI32>(
            '(o) => Array.isArray(o) || o instanceof Array',
            unsafeCast<JSAny>(any).toExternRef,
          )
          .toBool();
}

bool _isNullableJSArray(Object? any) => any == null || _isJSArray(any);

// `TypedArray` doesn't exist as a property in JS, but rather as a superclass of
// all typed arrays. In order to do the most sensible thing here, we can use the
// prototype of some typed array type, and check that the receiver is an
// `instanceof` that prototype. See
// https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/TypedArray#description
// for more details.
bool _isJSTypedArray(Object? any) {
  return _isJSAny(any) &&
      js_helper.JS<WasmI32>("""(o) => {
          return o instanceof Object.getPrototypeOf(Int8Array);
        }""", unsafeCast<JSAny>(any).toExternRef).toBool();
}

bool _isNullableJSTypedArray(Object? any) =>
    any == null || _isJSTypedArray(any);

bool _isJSError(Object? any) {
  return _isJSAny(any) &&
      js_helper
          .JS<WasmI32>(
            // We have to fall back on `instanceof` even if `Error.isError`
            // exists because Safari's implementation is incorrect for
            // `DOMException` (see
            // https://bugs.webkit.org/show_bug.cgi?id=292727).
            '(o) => (Error.isError && Error.isError(o)) || o instanceof Error',
            unsafeCast<JSAny>(any).toExternRef,
          )
          .toBool();
}

bool _isNullableJSError(Object? any) => any == null || _isJSError(any);

// -----------------------------------------------------------------------------
// JSBoxedDartObject <-> Object
@patch
extension JSBoxedDartObjectToObject on JSBoxedDartObject {
  @patch
  Object get toDart {
    final val = _getJSBoxedDartObjectPropertyValue(this);
    if (isDartNull(val)) {
      throw 'Expected a wrapped Dart object, but got a JS object or a wrapped '
          'Dart object from a separate runtime instead.';
    }
    return jsObjectToDartObject(val);
  }
}

@patch
extension ObjectToJSBoxedDartObject on Object {
  @patch
  JSBoxedDartObject get toJSBox {
    if (this is JSValue) {
      throw 'Attempting to box non-Dart object.';
    }
    final box = JSObject();
    js_helper.JS<WasmExternRef?>(
      '(o,s,v) => o[s] = v',
      box.toExternRef,
      _jsBoxedDartObjectPropertyExternRef,
      jsObjectFromDartObject(this),
    );
    return JSBoxedDartObject._(JSBoxedDartObjectType(box._jsObject.self));
  }
}

// -----------------------------------------------------------------------------
// ExternalDartReference <-> Object
@patch
extension ExternalDartReferenceToObject<T extends Object?>
    on ExternalDartReference<T> {
  @patch
  T get toDartObject {
    // TODO(srujzs): We could do an `unsafeCast` here for performance, but
    // that can result in unsoundness for users. Alternatively, we can
    // introduce a generic version of `JSValue` which would allow us to safely
    // `unsafeCast`. However, this has its own issues where a user can't
    // do casts like `ExternalDartReference<Object> as
    // ExternalDartReference<int>` since `JSValue<Object>` is not a subtype of
    // `JSValue<int>`, even though it may be valid to do such a cast.
    final t = this._externalDartReference;
    if (t == null) return null as T;
    assert(t.isExternalizedDartValue);
    return jsObjectToDartObject(t.toExternRef) as T;
  }
}

@patch
extension ObjectToExternalDartReference<T extends Object?> on T {
  @patch
  ExternalDartReference<T> get toExternalReference {
    final t = this;
    return ExternalDartReference<T>._(
      t == null ? null : JSValue(jsObjectFromDartObject(t)),
    );
  }
}

// JSPromise -> Future
@patch
extension JSPromiseToFuture<T extends JSAny?> on JSPromise<T> {
  @patch
  Future<T> get toDart => js_helper.externPromiseToFuture(toExternRef);
}

// -----------------------------------------------------------------------------
// JSArrayBuffer <-> ByteBuffer
@patch
extension JSArrayBufferToByteBuffer on JSArrayBuffer {
  @patch
  ByteBuffer get toDart => js_types.JSArrayBufferImpl.fromRef(toExternRef);
}

@patch
extension ByteBufferToJSArrayBuffer on ByteBuffer {
  // Note: While this general style of 'test for JS backed subtype' is quite
  // common, we still specialize each case to avoid a genric `is` check.
  @patch
  JSArrayBuffer get toJS {
    final t = this;
    if (t is js_types.JSArrayBufferImpl) {
      if (!t.isArrayBuffer) {
        assert(t.isSharedArrayBuffer);
        throw StateError(
          "ByteBuffer is a wrapped 'SharedArrayBuffer'. Convert the typed list "
          "that wrapped this buffer to a JS typed array instead to access the "
          "`SharedArrayBuffer` from that JS typed array.",
        );
      }
      return JSArrayBuffer._(JSArrayBufferType(JSValue(t.wrappedExternRef)));
    } else {
      return JSArrayBuffer._(
        JSArrayBufferType(JSValue(jsArrayBufferFromDartByteBuffer(t))),
      );
    }
  }
}

// -----------------------------------------------------------------------------
// JSDataView <-> ByteData
@patch
extension JSDataViewToByteData on JSDataView {
  @patch
  ByteData get toDart => js_types.JSDataViewImpl.fromRef(toExternRef);
}

@patch
extension ByteDataToJSDataView on ByteData {
  @patch
  JSDataView get toJS {
    final t = this;
    return JSDataView._(
      JSDataViewType(
        JSValue(
          t is js_types.JSDataViewImpl
              ? t.wrappedExternRef
              : jsDataViewFromDartByteData(t, lengthInBytes),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSInt8Array <-> Int8List
@patch
extension JSInt8ArrayToInt8List on JSInt8Array {
  @patch
  Int8List get toDart => js_types.JSInt8ArrayImpl.fromRef(toExternRef);
}

@patch
extension Int8ListToJSInt8Array on Int8List {
  @patch
  JSInt8Array get toJS {
    final t = this;
    return JSInt8Array._(
      JSInt8ArrayType(
        JSValue(
          t is js_types.JSInt8ArrayImpl
              ? t.toJSArrayExternRef()
              : jsInt8ArrayFromDartInt8List(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSUint8Array <-> Uint8List
@patch
extension JSUint8ArrayToUint8List on JSUint8Array {
  @patch
  Uint8List get toDart => js_types.JSUint8ArrayImpl.fromRef(toExternRef);
}

@patch
extension Uint8ListToJSUint8Array on Uint8List {
  @patch
  JSUint8Array get toJS {
    final t = this;
    return JSUint8Array._(
      JSUint8ArrayType(
        JSValue(
          t is js_types.JSUint8ArrayImpl
              ? t.toJSArrayExternRef()
              : jsUint8ArrayFromDartUint8List(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSUint8ClampedArray <-> Uint8ClampedList
@patch
extension JSUint8ClampedArrayToUint8ClampedList on JSUint8ClampedArray {
  @patch
  Uint8ClampedList get toDart =>
      js_types.JSUint8ClampedArrayImpl.fromRef(toExternRef);
}

@patch
extension Uint8ClampedListToJSUint8ClampedArray on Uint8ClampedList {
  @patch
  JSUint8ClampedArray get toJS {
    final t = this;
    return JSUint8ClampedArray._(
      JSUint8ClampedArrayType(
        JSValue(
          t is js_types.JSUint8ClampedArrayImpl
              ? t.toJSArrayExternRef()
              : jsUint8ClampedArrayFromDartUint8ClampedList(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSInt16Array <-> Int16List
@patch
extension JSInt16ArrayToInt16List on JSInt16Array {
  @patch
  Int16List get toDart => js_types.JSInt16ArrayImpl.fromRef(toExternRef);
}

@patch
extension Int16ListToJSInt16Array on Int16List {
  @patch
  JSInt16Array get toJS {
    final t = this;
    return JSInt16Array._(
      JSInt16ArrayType(
        JSValue(
          t is js_types.JSInt16ArrayImpl
              ? t.toJSArrayExternRef()
              : jsInt16ArrayFromDartInt16List(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSUint16Array <-> Uint16List
@patch
extension JSUint16ArrayToUint16List on JSUint16Array {
  @patch
  Uint16List get toDart => js_types.JSUint16ArrayImpl.fromRef(toExternRef);
}

@patch
extension Uint16ListToJSUint16Array on Uint16List {
  @patch
  JSUint16Array get toJS {
    final t = this;
    return JSUint16Array._(
      JSUint16ArrayType(
        JSValue(
          t is js_types.JSUint16ArrayImpl
              ? t.toJSArrayExternRef()
              : jsUint16ArrayFromDartUint16List(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSInt32Array <-> Int32List
@patch
extension JSInt32ArrayToInt32List on JSInt32Array {
  @patch
  Int32List get toDart => js_types.JSInt32ArrayImpl.fromRef(toExternRef);
}

@patch
extension Int32ListToJSInt32Array on Int32List {
  @patch
  JSInt32Array get toJS {
    final t = this;
    return JSInt32Array._(
      JSInt32ArrayType(
        JSValue(
          t is js_types.JSInt32ArrayImpl
              ? t.toJSArrayExternRef()
              : jsInt32ArrayFromDartInt32List(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSUint32Array <-> Uint32List
@patch
extension JSUint32ArrayToUint32List on JSUint32Array {
  @patch
  Uint32List get toDart => js_types.JSUint32ArrayImpl.fromRef(toExternRef);
}

@patch
extension Uint32ListToJSUint32Array on Uint32List {
  @patch
  JSUint32Array get toJS {
    final t = this;
    return JSUint32Array._(
      JSUint32ArrayType(
        JSValue(
          t is js_types.JSUint32ArrayImpl
              ? t.toJSArrayExternRef()
              : jsUint32ArrayFromDartUint32List(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSFloat32Array <-> Float32List
@patch
extension JSFloat32ArrayToFloat32List on JSFloat32Array {
  @patch
  Float32List get toDart => js_types.JSFloat32ArrayImpl.fromRef(toExternRef);
}

@patch
extension Float32ListToJSFloat32Array on Float32List {
  @patch
  JSFloat32Array get toJS {
    final t = this;
    return JSFloat32Array._(
      JSFloat32ArrayType(
        JSValue(
          t is js_types.JSFloat32ArrayImpl
              ? t.toJSArrayExternRef()
              : jsFloat32ArrayFromDartFloat32List(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSFloat64Array <-> Float64List
@patch
extension JSFloat64ArrayToFloat64List on JSFloat64Array {
  @patch
  Float64List get toDart => js_types.JSFloat64ArrayImpl.fromRef(toExternRef);
}

@patch
extension Float64ListToJSFloat64Array on Float64List {
  @patch
  JSFloat64Array get toJS {
    final t = this;
    return JSFloat64Array._(
      JSFloat64ArrayType(
        JSValue(
          t is js_types.JSFloat64ArrayImpl
              ? t.toJSArrayExternRef()
              : jsFloat64ArrayFromDartFloat64List(t),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// JSArray <-> List
@patch
extension JSArrayToList<T extends JSAny?> on JSArray<T> {
  @patch
  List<T> get toDart => js_types.JSArrayImpl<T>.fromRef(toExternRef);
}

@patch
extension ListToJSArray<T extends JSAny?> on List<T> {
  JSArray<T>? get _underlyingArray {
    final t = this;
    return t is js_types.JSArrayImpl
        // Explicit cast to avoid using the extension method.
        ? JSArray<T>._(
            JSArrayType(JSValue((t as js_types.JSArrayImpl).wrappedExternRef)),
          )
        : null;
  }

  @patch
  JSArray<T> get toJS => _underlyingArray ?? toJSArray<T>(this);

  @patch
  JSArray<T> get toJSProxyOrRef =>
      _underlyingArray ?? _createJSProxyOfList<T>(this);
}

// -----------------------------------------------------------------------------
// JSNumber -> double or int
@patch
extension JSNumberToNumber on JSNumber {
  @patch
  double get toDartDouble => js_helper.toDartDouble(toExternRef);

  @patch
  int get toDartInt => js_helper.toDartInt(toExternRef);
}

@patch
extension DoubleToJSNumber on double {
  @patch
  JSNumber get toJS => JSNumber._(JSNumberType(JSValue(toJSNumber(this))));
}

// -----------------------------------------------------------------------------
// JSBoolean <-> bool
@patch
extension JSBooleanToBool on JSBoolean {
  @patch
  bool get toDart => toDartBool(toExternRef);
}

@patch
extension BoolToJSBoolean on bool {
  @patch
  JSBoolean get toJS => JSBoolean._(JSBooleanType(JSValue(toJSBoolean(this))));
}

// -----------------------------------------------------------------------------
// JSString <-> String
@patch
extension JSStringToString on JSString {
  @patch
  String get toDart => JSStringImpl.fromRef(toExternRef);
}

@patch
extension StringToJSString on String {
  @patch
  JSString get toJS {
    final t = this;
    return JSString._(
      JSStringType(JSValue(jsStringFromDartString(t).wrappedExternRef)),
    );
  }
}

// -----------------------------------------------------------------------------
// JSArray<JSNumber> <-> List<num>
@patch
extension JSArrayOfJSNumberToList on JSArray<JSNumber> {
  @patch
  List<double> get toDartDoubleList => [
    for (var i = 0; i < this.length; i++) this[i].toDartDouble,
  ];

  @patch
  List<int> get toDartIntList => [
    for (var i = 0; i < this.length; i++) this[i].toDartInt,
  ];
}

@patch
extension ListOfNumberToJSArray on List<num> {
  @patch
  JSArray<JSNumber> get toJS => [for (var value in this) value.toJS].toJS;
}

// -----------------------------------------------------------------------------
// JSArray<JSNumber?> <-> List<num?>
@patch
extension JSArrayOfNullableJSNumberToList on JSArray<JSNumber?> {
  @patch
  List<double?> get toDartDoubleList => [
    for (var i = 0; i < this.length; i++) this[i]?.toDartDouble,
  ];

  @patch
  List<int?> get toDartIntList => [
    for (var i = 0; i < this.length; i++) this[i]?.toDartInt,
  ];
}

@patch
extension ListOfNullableNumberToJSArray on List<num?> {
  @patch
  JSArray<JSNumber?> get toJS => [for (var value in this) value?.toJS].toJS;
}

// -----------------------------------------------------------------------------
// JSArray<JSString> <-> List<String>
@patch
extension JSArrayOfJSStringToList on JSArray<JSString> {
  @patch
  List<String> get toDartStringList => [
    for (var i = 0; i < this.length; i++) this[i].toDart,
  ];
}

@patch
extension ListOfStringToJSArray on List<String> {
  @patch
  JSArray<JSString> get toJS => [for (var value in this) value.toJS].toJS;
}

// -----------------------------------------------------------------------------
// JSArray<JSString?> <-> List<String?>
@patch
extension JSArrayOfNullableJSStringToList on JSArray<JSString?> {
  @patch
  List<String?> get toDartStringList => [
    for (var i = 0; i < this.length; i++) this[i]?.toDart,
  ];
}

@patch
extension ListOfNullableStringToJSArray on List<String?> {
  @patch
  JSArray<JSString?> get toJS => [for (var value in this) value?.toJS].toJS;
}

// -----------------------------------------------------------------------------
// JSArray<JSBoolean> <-> List<bool>
@patch
extension JSArrayOfJSBooleanToList on JSArray<JSBoolean> {
  @patch
  List<bool> get toDartBoolList => [
    for (var i = 0; i < this.length; i++) this[i].toDart,
  ];
}

@patch
extension ListOfBoolToJSArray on List<bool> {
  @patch
  JSArray<JSBoolean> get toJS => [for (var value in this) value.toJS].toJS;
}

// -----------------------------------------------------------------------------
// JSArray<JSBoolean?> <-> List<bool?>
@patch
extension JSArrayOfNullableJSBooleanToList on JSArray<JSBoolean?> {
  @patch
  List<bool?> get toDartBoolList => [
    for (var i = 0; i < this.length; i++) this[i]?.toDart,
  ];
}

@patch
extension ListOfNullableBoolToJSArray on List<bool?> {
  @patch
  JSArray<JSBoolean?> get toJS => [for (var value in this) value?.toJS].toJS;
}

@patch
extension JSAnyOperatorExtension on JSAny? {
  @patch
  JSAny plus(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o + a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny subtract(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o - a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny multiply(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o * a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny divide(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o / a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny modulo(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o % a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny exponentiate(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o ** a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSBoolean greaterThan(JSAny? any) => JSBoolean._(
    JSBooleanType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o > a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSBoolean greaterThanOrEqualTo(JSAny? any) => JSBoolean._(
    JSBooleanType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o >= a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSBoolean lessThan(JSAny? any) => JSBoolean._(
    JSBooleanType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o < a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSBoolean lessThanOrEqualTo(JSAny? any) => JSBoolean._(
    JSBooleanType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o <= a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSBoolean equals(JSAny? any) => JSBoolean._(
    JSBooleanType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o == a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSBoolean notEquals(JSAny? any) => JSBoolean._(
    JSBooleanType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o != a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSBoolean strictEquals(JSAny? any) => JSBoolean._(
    JSBooleanType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o === a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSBoolean strictNotEquals(JSAny? any) => JSBoolean._(
    JSBooleanType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o !== a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny leftShift(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o << a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny rightShift(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o >> a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSNumber unsignedRightShift(JSAny? any) => JSNumber._(
    JSNumberType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o >>> a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny bitwiseAnd(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o & a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny bitwiseOr(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o | a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny bitwiseXor(JSAny? any) => JSAny._(
    JSAnyType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '(o, a) => o ^ a',
          this.toExternRef,
          any.toExternRef,
        ),
      ),
    ),
  );

  @patch
  JSAny get bitwiseNot => JSAny._(
    JSAnyType(
      JSValue(js_helper.JS<WasmExternRef>('(o) => ~o', this.toExternRef)),
    ),
  );

  @patch
  JSAny? and(JSAny? any) => JSValue.box(
    js_helper.JS<WasmExternRef?>(
      '(o, a) => o && a',
      this.toExternRef,
      any.toExternRef,
    ),
  ) as JSAny?;

  @patch
  JSAny? or(JSAny? any) => JSValue.box(
    js_helper.JS<WasmExternRef?>(
      '(o, a) => o || a',
      this.toExternRef,
      any.toExternRef,
    ),
  ) as JSAny?;

  @patch
  JSBoolean get not => JSBoolean._(
    JSBooleanType(
      JSValue(js_helper.JS<WasmExternRef>('(o) => !o', this.toExternRef)),
    ),
  );

  @patch
  JSBoolean get isTruthy => JSBoolean._(
    JSBooleanType(
      JSValue(js_helper.JS<WasmExternRef>('(o) => !!o', this.toExternRef)),
    ),
  );
}

@patch
JSPromise<JSObject> importModule(JSAny moduleName) => JSPromise<JSObject>._(
  JSPromiseType(
    JSValue(
      js_helper.JS<WasmExternRef>('(m) => import(m)', moduleName.toExternRef),
    ),
  ),
);

@patch
bool jsIdentical(Object? a, Object? b) {
  if (a is JSExternWrapper && b is JSExternWrapper) {
    return js_helper
        .JS<WasmI32>(
          '(a, b) => a === b',
          a.wrappedExternRef,
          b.wrappedExternRef,
        )
        .toBool();
  }
  return identical(a, b);
}

@patch
Never jsThrow(JSAny error) =>
    js_helper.JS<WasmVoid>('(e) => { throw e; }', error.toExternRef) as Never;

@JS('Array')
@staticInterop
class _Array {
  external static JSObject get prototype;
}

@JS('Symbol')
@staticInterop
class _Symbol {
  external static JSSymbol get isConcatSpreadable;
}

// Implementation of indexing, `length`, and core handler methods.
//
// JavaScript's `Array` methods are similar to Dart's `ListMixin`, because they
// only rely on the implementation of `length` and indexing methods (and
// support for any JS operators like `in` or `delete`).
// https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Array#generic_array_methods
class _ListBackedJSArray {
  final List<JSAny?> _list;
  // The proxy that wraps this list.
  late final JSArray proxy;

  _ListBackedJSArray(this._list);

  @JSExport()
  int get length => _list.length;

  // TODO(srujzs): Resizing the list populates the list with `null`. Should we
  // instead populate it with `undefined` as JS does?
  @JSExport()
  void set length(int val) => _list.length = val;

  // []
  @JSExport()
  JSAny? _getIndex(int index) => _list[index];

  // []=
  @JSExport()
  void _setIndex(int index, JSAny? value) {
    // Need to resize the array if out of bounds.
    if (index >= length) length = index + 1;
    _list[index] = value;
  }

  // in
  @JSExport()
  bool _hasIndex(int index) => index >= 0 && index < length;

  // delete
  @JSExport()
  bool _deleteIndex(int index) {
    if (_hasIndex(index)) {
      _list.removeAt(index);
      return true;
    }
    return false;
  }
}

JSArray<T> _createJSProxyOfList<T extends JSAny?>(List<T> list) {
  final wrapper = _ListBackedJSArray(list);
  final jsExportWrapper = createJSInteropWrapper(wrapper, _Array.prototype);

  // Needed for `concat` to spread the contents of the current array instead of
  // prepending.
  // https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Symbol/isConcatSpreadable
  jsExportWrapper.setProperty(_Symbol.isConcatSpreadable, true.toJS);

  final getIndex = jsExportWrapper['_getIndex']!.toExternRef;
  final setIndex = jsExportWrapper['_setIndex']!.toExternRef;
  final hasIndex = jsExportWrapper['_hasIndex']!.toExternRef;
  final deleteIndex = jsExportWrapper['_deleteIndex']!.toExternRef;

  final proxy = JSArray<T>._(
    JSArrayType(
      JSValue(
        js_helper.JS<WasmExternRef>(
          '''
    (wrapper, getIndex, setIndex, hasIndex, deleteIndex) => new Proxy(wrapper, {
      'get': function (target, prop, receiver) {
        if (typeof prop == 'string') {
          const numProp = Number(prop);
          if (Number.isInteger(numProp)) {
            return getIndex.call(wrapper, numProp);
          }
        }
        return Reflect.get(target, prop, receiver);
      },
      'set': function (target, prop, value, receiver) {
        if (typeof prop == 'string') {
          const numProp = Number(prop);
          if (Number.isInteger(numProp)) {
            setIndex.call(wrapper, numProp, value);
            return true;
          }
        }
        // Note that handler set is required to return a bool (whether it
        // succeeded or not), so `[]=` won't return the value set.
        return Reflect.set(target, prop, value, receiver);
      },
      'has': function (target, prop) {
        if (typeof prop == 'string') {
          const numProp = Number(prop);
          if (Number.isInteger(numProp)) {
            // Array-like objects are assumed to have indices as properties.
            return hasIndex.call(wrapper, numProp);
          }
        }
        return Reflect.has(target, prop);
      },
      'deleteProperty': function (target, prop) {
        if (typeof prop == 'string') {
          const numProp = Number(prop);
          if (Number.isInteger(numProp)) {
            return deleteIndex.call(wrapper, numProp);
          }
        }
        return Reflect.deleteProperty(target, prop);
      }
    })''',
          jsExportWrapper.toExternRef,
          getIndex,
          setIndex,
          hasIndex,
          deleteIndex,
        ),
      ),
    ),
  );
  wrapper.proxy = proxy;
  return proxy;
}
