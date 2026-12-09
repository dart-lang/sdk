// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConvertToMapLiteralBulkTest);
    defineReflectiveTests(ConvertToMapLiteralTest);
  });
}

@reflectiveTest
class ConvertToMapLiteralBulkTest extends BulkFixProcessorTest {
  @override
  String get lintCode => LintNames.prefer_collection_literals;

  Future<void> test_singleFile() async {
    await resolveTestCode('''
Map m = Map();
var m2 = Map<String, int>();
''');
    await assertHasFix('''
Map m = {};
var m2 = <String, int>{};
''');
  }
}

@reflectiveTest
class ConvertToMapLiteralTest extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.convertToMapLiteral;

  @override
  String get lintCode => LintNames.prefer_collection_literals;

  Future<void> test_default_declaredType() async {
    await resolveTestCode('''
Map m = Map();
''');
    await assertHasFix('''
Map m = {};
''');
  }

  Future<void> test_default_linkedHashMap() async {
    await resolveTestCode('''
import 'dart:collection';
var m = LinkedHashMap();
''');
    await assertHasFix('''
import 'dart:collection';
var m = {};
''');
  }

  Future<void> test_default_minimal() async {
    await resolveTestCode('''
var m = Map();
''');
    await assertHasFix('''
var m = {};
''');
  }

  Future<void> test_default_newKeyword() async {
    await resolveTestCode('''
var m = new Map();
''');
    await assertHasFix('''
var m = {};
''');
  }

  Future<void> test_default_typeArg() async {
    await resolveTestCode('''
var m = Map<String, int>();
''');
    await assertHasFix('''
var m = <String, int>{};
''');
  }

  Future<void> test_dotShorthand() async {
    await resolveTestCode('''
Map<int, int> m = .new();
''');
    await assertHasFix('''
Map<int, int> m = {};
''');
  }

  Future<void> test_dotShorthand_argument() async {
    await resolveTestCode('''
void f(Map<int, int> m) {}
void g() {
  f(.new());
}
''');
    await assertHasFix('''
void f(Map<int, int> m) {}
void g() {
  f({});
}
''');
  }

  Future<void> test_explicitNew() async {
    await resolveTestCode('''
var m = Map<int, int>.new();
''');
    await assertHasFix('''
var m = <int, int>{};
''');
  }

  Future<void> test_explicitNew_minimal() async {
    await resolveTestCode('''
var m = Map.new();
''');
    await assertHasFix('''
var m = {};
''');
  }
}
