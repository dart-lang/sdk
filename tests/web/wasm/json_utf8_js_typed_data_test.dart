// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:expect/expect.dart';

void main() {
  final expected = {
    'greeting': 'café',
    'emoji': '😀',
    'nums': [1, 2.5, -3],
  };
  final expectedJson = jsonEncode(expected);
  final raw = Uint8List.fromList(utf8.encode(expectedJson));

  // JSUint8ArrayImpl (with cached _arrayRef and without _arrayRef).
  final jsU8 = raw.toJS.toDart;
  testValidUnsignedBytes(jsU8, expected, expectedJson, 'JSUint8Array');
  testValidUnsignedBytes(
    jsU8.asUnmodifiableView(),
    expected,
    expectedJson,
    'UnmodifiableJSUint8Array',
  );
  final paddedU8 = Uint8List.fromList([0x78, 0x79, ...raw, 0x7A]).toJS.toDart;
  testValidUnsignedBytes(
    Uint8List.view(paddedU8.buffer, 2, raw.length),
    expected,
    expectedJson,
    'JSUint8Array.view',
  );
  Expect.deepEquals(
    expected,
    decodeJsonChunked(paddedU8, start: 2, end: 2 + raw.length),
  );
  Expect.equals(
    expectedJson,
    decodeUtf8Chunked(paddedU8, start: 2, end: 2 + raw.length),
    'JSUint8Array utf8 chunked non-zero start',
  );

  // JSUint8ClampedArrayImpl (with cached _arrayRef and without _arrayRef).
  final jsClamped = Uint8ClampedList.fromList(raw).toJS.toDart;
  testValidUnsignedBytes(
    jsClamped,
    expected,
    expectedJson,
    'JSUint8ClampedArray',
  );
  testValidUnsignedBytes(
    jsClamped.asUnmodifiableView(),
    expected,
    expectedJson,
    'UnmodifiableJSUint8ClampedArray',
  );
  final paddedClamped = Uint8ClampedList.fromList([0x78, 0x79, ...raw, 0x7A])
      .toJS
      .toDart;
  testValidUnsignedBytes(
    Uint8ClampedList.view(paddedClamped.buffer, 2, raw.length),
    expected,
    expectedJson,
    'JSUint8ClampedArray.view',
  );
  Expect.deepEquals(
    expected,
    decodeJsonChunked(paddedClamped, start: 2, end: 2 + raw.length),
  );
  Expect.equals(
    expectedJson,
    decodeUtf8Chunked(paddedClamped, start: 2, end: 2 + raw.length),
    'JSUint8ClampedArray utf8 chunked non-zero start',
  );

  // Invalid UTF-8 error offset and allowMalformed behavior on unsigned JS byte
  // arrays for both chunked UTF-8 and fused JSON decoders.
  final badJsU8 = Uint8List.fromList([0x61, 0x62, 0x63, 0xFF, 0x64])
      .toJS
      .toDart;
  final badJsClamped = Uint8ClampedList.fromList([0x61, 0x62, 0x63, 0xFF, 0x64])
      .toJS
      .toDart;
  for (final bad in [badJsU8, badJsClamped]) {
    Expect.throws<FormatException>(
      () => decodeUtf8Chunked(bad, start: 1, end: 5),
      (e) => e.offset == 3,
    );
    Expect.equals(
      'bc\uFFFDd',
      decodeUtf8Chunked(bad, start: 1, end: 5, allowMalformed: true),
    );
  }

  final badJsonJsU8 = Uint8List.fromList([0x22, 0x61, 0xFF, 0x22]).toJS.toDart;
  final badJsonJsClamped = Uint8ClampedList.fromList([0x22, 0x61, 0xFF, 0x22])
      .toJS
      .toDart;
  for (final badJson in [badJsonJsU8, badJsonJsClamped]) {
    Expect.throwsFormatException(
      () => utf8.decoder.fuse(json.decoder).convert(badJson),
    );
    Expect.throwsFormatException(() => decodeJsonChunked(badJson));
    Expect.equals(
      'a\uFFFD',
      const Utf8Decoder(allowMalformed: true)
          .fuse(json.decoder)
          .convert(badJson),
    );
    Expect.equals('a\uFFFD', decodeJsonChunked(badJson, allowMalformed: true));
  }

  // JSInt8ArrayImpl: ASCII (0..127) succeeds, negative bytes must be rejected
  // rather than truncated to valid UTF-8.
  final asciiJsI8 = Int8List.fromList([0x22, 0x61, 0x62, 0x22]).toJS.toDart;
  Expect.equals('ab', utf8.decoder.fuse(json.decoder).convert(asciiJsI8));
  Expect.equals('"ab"', decodeUtf8Chunked(asciiJsI8));

  final negativeJsI8 = Int8List.fromList([0x22, 0xC3, 0xA9, 0x22]).toJS.toDart;
  for (final list in [negativeJsI8, negativeJsI8.asUnmodifiableView()]) {
    Expect.throwsFormatException(
      () => utf8.decoder.fuse(json.decoder).convert(list),
    );
    Expect.throwsFormatException(() => decodeJsonChunked(list));
    Expect.throwsFormatException(() => decodeUtf8Chunked(list));
    Expect.equals(
      '"\uFFFD\uFFFD"',
      decodeUtf8Chunked(list, allowMalformed: true),
    );
  }
}

void testValidUnsignedBytes(
  List<int> bytes,
  Map<String, Object?> expected,
  String expectedJson,
  String description,
) {
  Expect.deepEquals(expected, utf8.decoder.fuse(json.decoder).convert(bytes));
  Expect.deepEquals(expected, json.fuse(utf8).decode(bytes));
  Expect.deepEquals(expected, decodeJsonChunked(bytes));
  Expect.equals(
    expectedJson,
    decodeUtf8Chunked(bytes),
    '$description utf8 chunked',
  );

  // Empty slice followed by split slices across a multi-byte UTF-8 character.
  Object? chunkedResult;
  final sink = json.decoder
      .startChunkedConversion(
        ChunkedConversionSink<Object?>.withCallback(
          (v) => chunkedResult = v.single,
        ),
      )
      .asUtf8Sink(false);
  final split = bytes.indexOf(0xC3) + 1;
  Expect.isTrue(split > 0);
  sink.addSlice(bytes, 0, 0, false);
  sink.addSlice(bytes, 0, split, false);
  sink.addSlice(bytes, split, split, false);
  sink.addSlice(bytes, split, bytes.length, true);
  Expect.deepEquals(expected, chunkedResult);
}

Object? decodeJsonChunked(
  List<int> bytes, {
  int? start,
  int? end,
  bool allowMalformed = false,
}) {
  Object? result;
  final sink = json.decoder
      .startChunkedConversion(
        ChunkedConversionSink<Object?>.withCallback((v) => result = v.single),
      )
      .asUtf8Sink(allowMalformed);
  if (start == null && end == null) {
    sink.add(bytes);
    sink.close();
  } else {
    sink.addSlice(bytes, start!, end!, true);
  }
  return result;
}

String decodeUtf8Chunked(
  List<int> bytes, {
  int? start,
  int? end,
  bool allowMalformed = false,
}) {
  final buffer = StringBuffer();
  final sink = Utf8Decoder(allowMalformed: allowMalformed)
      .startChunkedConversion(StringConversionSink.fromStringSink(buffer));
  if (start == null && end == null) {
    sink.add(bytes);
    sink.close();
  } else {
    sink.addSlice(bytes, start!, end!, true);
  }
  return buffer.toString();
}
