// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/assist.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'assist_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(InlineTypedefTest);
  });
}

@reflectiveTest
class InlineTypedefTest extends BuiltInAssistProcessorTest {
  @override
  AssistKind get kind => DartAssistKind.inlineTypedef;

  Future<void> test_generic_multipleReferences() async {
    await resolveTestCode('''
typedef ^_F = void Function();
void g(_F f, _F g) {}
''');
    await assertNoAssist();
  }

  Future<void> test_generic_parameter_optionalNamed() async {
    await resolveTestCode('''
typedef ^_F = Function({int i});
void g(_F f) {}
''');
    await assertHasAssist('''
void g(Function({int i}) f) {}
''');
  }

  Future<void> test_generic_parameter_optionalPositional_withName() async {
    await resolveTestCode('''
typedef ^_F = Function([int i]);
void g(_F f) {}
''');
    await assertHasAssist('''
void g(Function([int]) f) {}
''');
  }

  Future<void> test_generic_parameter_optionalPositional_withoutName() async {
    await resolveTestCode('''
typedef ^_F = Function([int]);
void g(_F f) {}
''');
    await assertHasAssist('''
void g(Function([int]) f) {}
''');
  }

  Future<void> test_generic_parameter_requiredNamed() async {
    await resolveTestCode('''
typedef ^_F = Function({required int i});
void g(_F f) {}
''');
    await assertHasAssist('''
void g(Function({required int i}) f) {}
''');
  }

  Future<void> test_generic_parameter_requiredPositional_withName() async {
    await resolveTestCode('''
typedef ^_F = Function(int i);
void g(_F f) {}
''');
    await assertHasAssist('''
void g(Function(int) f) {}
''');
  }

  Future<void> test_generic_parameter_requiredPositional_withoutName() async {
    await resolveTestCode('''
typedef ^_F = Function(int);
void g(_F f) {}
''');
    await assertHasAssist('''
void g(Function(int) f) {}
''');
  }

  Future<void> test_generic_returnType() async {
    await resolveTestCode('''
typedef ^_F = void Function();
void g(_F f) {}
''');
    await assertHasAssist('''
void g(void Function() f) {}
''');
  }

  Future<void> test_generic_typeParameters() async {
    await resolveTestCode('''
typedef ^_F = Function<T>(T);
void g(_F f) {}
''');
    await assertHasAssist('''
void g(Function<T>(T) f) {}
''');
  }

  Future<void> test_generic_typeParametersOnAlias() async {
    await resolveTestCode('''
typedef ^_F<T> = void Function(T);
void g(_F<int> f) {}
''');
    await assertNoAssist();
  }

  Future<void> test_nonGeneric_parameter_requiredNamed() async {
    await resolveTestCode('''
// @dart = 3.14
typedef ^_F({required int i});
void g(_F f) {}
''');
    await assertHasAssist('''
// @dart = 3.14
void g(Function({required int i}) f) {}
''');
  }

  Future<void> test_nonGeneric_parameter_requiredPositional_typed() async {
    await resolveTestCode('''
// @dart = 3.14
typedef ^_F(int i);
void g(_F f) {}
''');
    await assertHasAssist('''
// @dart = 3.14
void g(Function(int) f) {}
''');
  }

  Future<void> test_nonGeneric_parameter_requiredPositional_untyped() async {
    await resolveTestCode('''
// @dart = 3.14
typedef ^_F(i);
void g(_F f) {}
''');
    await assertHasAssist('''
// @dart = 3.14
void g(Function(dynamic) f) {}
''');
  }

  Future<void> test_nonGeneric_returnType() async {
    await resolveTestCode('''
// @dart = 3.14
typedef void ^_F();
void g(_F f) {}
''');
    await assertHasAssist('''
// @dart = 3.14
void g(void Function() f) {}
''');
  }

  Future<void> test_nonGeneric_typeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
typedef ^_F<T>(T t);
void g(_F f) {}
''');
    await assertHasAssist('''
// @dart = 3.14
void g(Function<T>(T) f) {}
''');
  }
}
