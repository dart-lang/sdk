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
typedef String F(int ^x, int y);
''');
    await assertNoAssist();
  }

  Future<void> test_functionTypeAlias_nested() async {
    await resolveTestCode('''
type^def void F(int f(String s));
''');
    await assertHasAssist('''
typedef F = void Function(int Function(String s) f);
''');
  }

  Future<void> test_functionTypeAlias_noParameterTypes() async {
    await resolveTestCode('''
type^def String F(x);
''');
    await assertHasAssist('''
typedef F = String Function(dynamic x);
''');
  }

  Future<void> test_functionTypeAlias_noReturnType_noTypeParameters() async {
    await resolveTestCode('''
type^def String F(int x);
''');
    await assertHasAssist('''
typedef F = String Function(int x);
''');
  }

  Future<void> test_functionTypeAlias_noReturnType_typeParameters() async {
    await resolveTestCode('''
type^def F<P, R>(P x);
''');
    await assertHasAssist('''
typedef F<P, R> = Function(P x);
''');
  }

  Future<void> test_functionTypeAlias_returnType_noTypeParameters() async {
    await resolveTestCode('''
type^def String F(int x);
''');
    await assertHasAssist('''
typedef F = String Function(int x);
''');
  }

  Future<void> test_functionTypeAlias_returnType_typeParameters() async {
    await resolveTestCode('''
type^def R F<P, R>(P x);
''');
    await assertHasAssist('''
typedef F<P, R> = R Function(P x);
''');
  }

  Future<void> test_functionTypedParameter_declaring_defaultValue() async {
    await resolveTestCode('''
int _zero(String _) => 0;

class C({final int ^f(String s) = _zero}) {}
''');
    await assertHasAssist('''
int _zero(String _) => 0;

class C({final int Function(String s) f = _zero}) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_final() async {
    await resolveTestCode('''
class E(final int ^f(String s)) {}
''');
    await assertHasAssist('''
class E(final int Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_var() async {
    await resolveTestCode('''
class E(var ^f(String s)) {}
''');
    await assertHasAssist('''
class E(var Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_insideParameterList() async {
    await resolveTestCode('''
g(String f(int ^x, int y)) {}
''');
    await assertNoAssist();
  }

  Future<void> test_functionTypedParameter_nested() async {
    await resolveTestCode('''
g(String ^f(int h(bool b))) {}
''');
    await assertHasAssist('''
g(String Function(int Function(bool b) h) f) {}
''');
  }

  Future<void> test_functionTypedParameter_nested_inner() async {
    await resolveTestCode('''
g(String f(int ^h(bool b))) {}
''');
    await assertHasAssist('''
g(String f(int Function(bool b) h)) {}
''');
  }

  Future<void> test_functionTypedParameter_noParameterTypes() async {
    await resolveTestCode('''
g(String ^f(x)) {}
''');
    await assertHasAssist('''
g(String Function(dynamic x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_noParameterTypes_optional() async {
    await resolveTestCode('''
g(String ^f(x, [y]), h({required a, b})) {}
''');
    await assertHasAssist('''
g(String Function(dynamic x, [dynamic y]) f, h({required a, b})) {}
''');
  }

  Future<void>
  test_functionTypedParameter_noReturnType_noTypeParameters() async {
    await resolveTestCode('''
g(^f(int x)) {}
''');
    await assertHasAssist('''
g(Function(int x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_primaryConstructor() async {
    await resolveTestCode('''
class C(String ^f(int x)) {}
''');
    await assertHasAssist('''
class C(String Function(int x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_returnType() async {
    await resolveTestCode('''
g(String ^f(int x)) {}
''');
    await assertHasAssist('''
g(String Function(int x) f) {}
''');
  }
}
