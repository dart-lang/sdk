// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Conventions for tests written using `package:test_reflective_loader` aren't
// compatible with the `non_constant_identifier_names` lint.
// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/src/analysis_rule/pub_package_resolution.dart';
import 'package:analyzer_testing/src/spelunker.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SpelunkerTest);
  });
}

@reflectiveTest
class SpelunkerTest extends PubPackageResolutionTest {
  void test_spelunk_source() {
    var buffer = StringBuffer();
    Spelunker('class C {} void f() { C(); }', sink: buffer).spelunk();
    expect(buffer.toString(), contains('MethodInvocationImpl [C()]'));
  }

  Future<void> test_spelunkUnit_resolvedAst() async {
    await assertNoDiagnostics('''
class C {}
void f() {
  C();
}
''');
    var buffer = StringBuffer();
    Spelunker.spelunkUnit(result.unit, sink: buffer);
    expect(buffer.toString(), contains('InstanceCreationExpressionImpl [C()]'));
    expect(buffer.toString(), isNot(contains('MethodInvocationImpl')));
  }
}
