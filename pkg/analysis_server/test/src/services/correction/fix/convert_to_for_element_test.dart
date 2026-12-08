// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConvertToForElementBulkTest);
    defineReflectiveTests(ConvertToForElementTest);
  });
}

@reflectiveTest
class ConvertToForElementBulkTest extends BulkFixProcessorTest {
  @override
  String get lintCode => LintNames.prefer_for_elements_to_map_fromiterable;

  Future<void> test_singleFile() async {
    await resolveTestCode('''
f(Iterable<int> i) {
  var k = 3;
  return Map.fromIterable(i, key: (k) => k * 2, value: (v) => k);
}

f2(Iterable<int> i) {
  return Map.fromIterable(i, key: (k) => k * 2, value: (v) => 0);
}
''');
    await assertHasFix('''
f(Iterable<int> i) {
  var k = 3;
  return { for (var e in i) e * 2 : k };
}

f2(Iterable<int> i) {
  return { for (var k in i) k * 2 : 0 };
}
''');
  }
}

@reflectiveTest
class ConvertToForElementTest extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.convertToForElement;

  @override
  String get lintCode => LintNames.prefer_for_elements_to_map_fromiterable;

  Future<void> test_dotShorthand() async {
    await resolveTestCode('''
Map<int, int> f(Iterable<int> i) =>
    .fromIterable(i, key: (k) => k * 2, value: (v) => 0);
''');
    await assertHasFix('''
Map<int, int> f(Iterable<int> i) =>
    { for (var k in i) k * 2 : 0 };
''');
  }

  /// More coverage in the `convert_to_for_element_line_test.dart` assist test.
  Future<void>
  test_mapFromIterable_differentParameterNames_usedInKey_conflictInValue() async {
    await resolveTestCode('''
f(Iterable<int> i) {
  var k = 3;
  return Map.fromIterable(i, key: (k) => k * 2, value: (v) => k);
}
''');
    await assertHasFix('''
f(Iterable<int> i) {
  var k = 3;
  return { for (var e in i) e * 2 : k };
}
''');
  }
}
