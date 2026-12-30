// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:heap_snapshot/format.dart';

void expectEquals(Object? actual, Object? expected) {
  if (actual != expected) {
    throw StateError('Expected $expected, got $actual');
  }
}

void main() {
  testTruncateString();
  testTableUnmodifiableRow();
}

void testTruncateString() {
  expectEquals(truncateString(''), '');
  expectEquals(truncateString('\n'), '');
  expectEquals(truncateString('\r'), '');
  expectEquals(truncateString('hello\nworld'), 'hello');
  expectEquals(truncateString('hello\rworld'), 'hello');
  expectEquals(
    truncateString('012345678901234567890123456789abcdef'),
    '012345678901234567890123456789',
  );
}

void testTableUnmodifiableRow() {
  final table = Table();
  final mutableRow = ['gamma', '3'];
  table.addRow(const ['alpha', '1']);
  table.addRow(List<String>.unmodifiable(['beta', '22']));
  table.addRow(mutableRow);
  final rendered = table.asString;
  if (!rendered.contains('alpha') ||
      !rendered.contains('beta') ||
      !rendered.contains('gamma')) {
    throw StateError('Unexpected table output: $rendered');
  }
  expectEquals(mutableRow[0], 'gamma');
  expectEquals(mutableRow[1], '3');
}
