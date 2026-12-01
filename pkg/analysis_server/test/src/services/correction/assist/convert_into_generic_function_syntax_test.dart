// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/assist.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'assist_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConvertIntoGenericFunctionSyntaxTest);
  });
}

@reflectiveTest
class ConvertIntoGenericFunctionSyntaxTest extends BuiltInAssistProcessorTest {
  @override
  AssistKind get kind => DartAssistKind.convertIntoGenericFunctionSyntax;

  Future<void> test_functionTypeAlias_insideParameterList() async {
    await resolveTestCode('''
// @dart = 3.14
typedef String F(int ^x, int y);
''');
    await assertNoAssist();
  }

  Future<void> test_functionTypeAlias_nested() async {
    await resolveTestCode('''
// @dart = 3.14
type^def void F(int f(String s));
''');
    await assertHasAssist('''
// @dart = 3.14
typedef F = void Function(int Function(String s) f);
''');
  }

  Future<void> test_functionTypeAlias_noParameterTypes() async {
    await resolveTestCode('''
// @dart = 3.14
type^def String F(x);
''');
    await assertHasAssist('''
// @dart = 3.14
typedef F = String Function(dynamic x);
''');
  }

  Future<void> test_functionTypeAlias_noReturnType_noTypeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
type^def String F(int x);
''');
    await assertHasAssist('''
// @dart = 3.14
typedef F = String Function(int x);
''');
  }

  Future<void> test_functionTypeAlias_noReturnType_typeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
type^def F<P, R>(P x);
''');
    await assertHasAssist('''
// @dart = 3.14
typedef F<P, R> = Function(P x);
''');
  }

  Future<void> test_functionTypeAlias_returnType_noTypeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
type^def String F(int x);
''');
    await assertHasAssist('''
// @dart = 3.14
typedef F = String Function(int x);
''');
  }

  Future<void> test_functionTypeAlias_returnType_typeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
type^def R F<P, R>(P x);
''');
    await assertHasAssist('''
// @dart = 3.14
typedef F<P, R> = R Function(P x);
''');
  }

  Future<void> test_functionTypedParameter_declaring_defaultValue() async {
    await resolveTestCode('''
// @dart = 3.14
int _zero(String _) => 0;

class C({final int ^f(String s) = _zero}) {}
''');
    await assertHasAssist('''
// @dart = 3.14
int _zero(String _) => 0;

class C({final int Function(String s) f = _zero}) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_final() async {
    await resolveTestCode('''
// @dart = 3.14
class E(final int ^f(String s)) {}
''');
    await assertHasAssist('''
// @dart = 3.14
class E(final int Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_var() async {
    await resolveTestCode('''
// @dart = 3.14
class E(var ^f(String s)) {}
''');
    await assertHasAssist('''
// @dart = 3.14
class E(var Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_insideParameterList() async {
    await resolveTestCode('''
// @dart = 3.14
g(String f(int ^x, int y)) {}
''');
    await assertNoAssist();
  }

  Future<void> test_functionTypedParameter_nested() async {
    await resolveTestCode('''
// @dart = 3.14
g(String ^f(int h(bool b))) {}
''');
    await assertHasAssist('''
// @dart = 3.14
g(String Function(int Function(bool b) h) f) {}
''');
  }

  Future<void> test_functionTypedParameter_nested_inner() async {
    await resolveTestCode('''
// @dart = 3.14
g(String f(int ^h(bool b))) {}
''');
    await assertHasAssist('''
// @dart = 3.14
g(String f(int Function(bool b) h)) {}
''');
  }

  Future<void> test_functionTypedParameter_noParameterTypes() async {
    await resolveTestCode('''
// @dart = 3.14
g(String ^f(x)) {}
''');
    await assertHasAssist('''
// @dart = 3.14
g(String Function(dynamic x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_noParameterTypes_optional() async {
    await resolveTestCode('''
// @dart = 3.14
g(String ^f(x, [y]), h({required a, b})) {}
''');
    await assertHasAssist('''
// @dart = 3.14
g(String Function(dynamic x, [dynamic y]) f, h({required a, b})) {}
''');
  }

  Future<void>
  test_functionTypedParameter_noReturnType_noTypeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
g(^f(int x)) {}
''');
    await assertHasAssist('''
// @dart = 3.14
g(Function(int x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_primaryConstructor() async {
    await resolveTestCode('''
// @dart = 3.14
class C(String ^f(int x)) {}
''');
    await assertHasAssist('''
// @dart = 3.14
class C(String Function(int x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_returnType() async {
    await resolveTestCode('''
// @dart = 3.14
g(String ^f(int x)) {}
''');
    await assertHasAssist('''
// @dart = 3.14
g(String Function(int x) f) {}
''');
  }
}
