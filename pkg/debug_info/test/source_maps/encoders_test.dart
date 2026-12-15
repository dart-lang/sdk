// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:debug_info/src/source_maps/mappings_encoder.dart';
import 'package:debug_info/src/source_maps/ranges_encoder.dart';
import 'package:debug_info/src/source_maps/scopes_encoder.dart';
import 'package:debug_info/src/source_maps/vlq.dart';
import 'package:expect/expect.dart';

void main() {
  testVlqEncoding();
  testMappingsEncoder();
  testScopesEncoder();
  testRangesEncoder();
}

void testVlqEncoding() {
  String unsigned(int value) {
    final buffer = StringBuffer();
    encodeUnsignedVlq(buffer, value);
    return buffer.toString();
  }

  String signed(int value) {
    final buffer = StringBuffer();
    encodeSignedVlq(buffer, value);
    return buffer.toString();
  }

  Expect.equals('A', unsigned(0));
  Expect.equals('B', unsigned(1));
  Expect.equals('f', unsigned(31));
  Expect.equals('gB', unsigned(32));

  Expect.equals('A', signed(0));
  Expect.equals('C', signed(1));
  Expect.equals('D', signed(-1));
  Expect.equals('gB', signed(16));
  Expect.equals('hB', signed(-16));
}

void testMappingsEncoder() {
  final encoder = MappingsEncoder()
    ..addMapping(0, 0, 0, 0, 0)
    ..addMapping(2, 0, 0, 2)
    ..newLine()
    ..addMapping(0, 0, 1, 2)
    ..addMapping(3, 0, 1, 5, 1)
    ..newLine()
    ..newLine()
    ..addMapping(2, 1, 0, 10)
    ..addUnmapped(3);

  Expect.equals('AAAAA,EAAE;AACA,GAAGC;;ECDK,C', encoder.toString());
}

void testScopesEncoder() {
  final encoder = ScopesEncoder()
    ..startScope(
      startLine: 10,
      startColumn: 0,
      nameIndex: 1,
      kindIndex: 2,
      isStackFrame: true,
    )
    ..endScope(endLine: 30, endColumn: 0);

  Expect.equals('BHKACE,CUA', encoder.toString());
}

void testRangesEncoder() {
  final encoder = RangesEncoder();
  Expect.isTrue(encoder.isEmpty);
  Expect.isFalse(encoder.isNotEmpty);

  encoder
    ..startRange(
      column: 0,
      definitionSourceIndex: 0,
      definitionScopeIndex: 0,
      isStackFrame: true,
    )
    ..startRange(
      column: 10,
      definitionSourceIndex: 1,
      definitionScopeIndex: 0,
      isStackFrame: false,
    )
    ..addCallSite(sourceIndex: 0, line: 12, column: 4)
    ..endRange(column: 20)
    ..endRange(column: 30);

  Expect.isFalse(encoder.isEmpty);
  Expect.isTrue(encoder.isNotEmpty);
  Expect.equals('EGAAA,ECKCA,IAME,FK,FK', encoder.toString());
}
