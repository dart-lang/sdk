// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../../client/completion_driver_test.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SymbolTest);
  });
}

@reflectiveTest
class SymbolTest extends AbstractCompletionDriverTest with SymbolTestCases {}

mixin SymbolTestCases on AbstractCompletionDriverTest {
  // https://github.com/dart-lang/sdk/issues/39003
  Future<void> test_afterHash_atEndOfFile() async {
    await computeSuggestions('''
f() { #^
''');

    assertResponse(r'''
suggestions
''');
  }

  // https://github.com/dart-lang/sdk/issues/39003
  Future<void> test_afterHash_beforeQuote_atEndOfFile() async {
    await computeSuggestions('''
f() { #^'
''');

    assertResponse(r'''
suggestions
''');
  }

  Future<void> test_afterHash_inBlock() async {
    await computeSuggestions('''
f() {
  #^
}
''');

    assertResponse(r'''
suggestions
''');
  }
}
