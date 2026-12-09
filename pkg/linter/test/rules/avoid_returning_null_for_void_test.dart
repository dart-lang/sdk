// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:linter/src/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidReturningNullForVoidTest);
  });
}

@reflectiveTest
class AvoidReturningNullForVoidTest extends LintRuleTest {
  @override
  String get lintRule => 'avoid_returning_null_for_void';

  test_closure_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
void Function() f = () {
  [!return null;!]
};
''', code: diag.avoidReturningNullForVoidFromFunction);
  }

  test_closure_nonVoid_inVoidFunction_returnNull() async {
    await assertNoDiagnostics(r'''
void f() {
  int? Function() g = () {
    return null;
  };
  g();
}
''');
  }

  test_function_async_returnsFutureVoid_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
Future<void> f3f() async {
  [!return null;!]
}
''');
  }

  test_function_async_returnsFutureVoid_expressionBody_returnNothing() async {
    await assertNoDiagnostics(r'''
Future<void> f() async => print('');
''');
  }

  test_function_async_returnsFutureVoid_expressionBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
Future<void> f() [!async => null;!]
''');
  }

  test_function_blockBody_conditional_returnNothing() async {
    await assertNoDiagnostics(r'''
void f(bool b) {
  if (b) {
    return;
  }
}
''');
  }

  test_function_blockBody_conditional_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
void f(bool b) {
  if (b) {
    [!return null;!]
  }
}
''');
  }

  test_function_blockBody_returnNothing() async {
    await assertNoDiagnostics(r'''
void f() {
  return;
}
''');
  }

  test_function_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!return null;!]
}
''');
  }

  test_function_expressionBody_returnNothing() async {
    await assertNoDiagnostics(r'''
void f() => print('');
''');
  }

  test_function_expressionBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
void f() [!=> null;!]
''');
  }

  test_function_expressionBody_returnNullExpressionResult() async {
    await assertNoDiagnostics(r'''
Null get nullFromGetter => null;
void f() => nullFromGetter;
''');
  }

  test_getter_inClass_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  void get g {
    [!return null;!]
  }
}
''', code: diag.avoidReturningNullForVoidFromMethod);
  }

  test_localFunction_async_returnsFutureVoid_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  Future<void> g() async {
    [!return null;!]
  }
}
''');
  }

  test_localFunction_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  void g() {
    [!return null;!]
  }
}
''');
  }

  test_localFunction_expressionBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  void g() [!=> null;!]
}
''');
  }

  test_localFunction_inNonVoidFunction_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
int f() {
  void g() {
    [!return null;!]
  }
  g();
  return 0;
}
''', code: diag.avoidReturningNullForVoidFromFunction);
  }

  test_localFunction_nonVoid_inVoidFunction_returnNull() async {
    await assertNoDiagnostics(r'''
void f() {
  int? g() {
    return null;
  }
  g();
}
''');
  }

  test_method_class_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  void m() {
    [!return null;!]
  }
}
''');
  }

  test_method_inClass_blockBody_async_returnsFutureVoid_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  Future<void> m() async {
    [!return null;!]
  }
}
''');
  }

  test_method_inExtension_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int {
  void f() {
    [!return null;!]
  }
}
''');
  }

  test_method_inExtensionType_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
extension type E(int i) {
  void f() {
    [!return null;!]
  }
}
''');
  }

  test_method_inMixin_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
mixin M {
  void f() {
    [!return null;!]
  }
}
''');
  }

  test_operator_inClass_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  void operator +(int other) {
    [!return null;!]
  }
}
''', code: diag.avoidReturningNullForVoidFromMethod);
  }

  test_setter_inClass_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  set s(int value) {
    [!return null;!]
  }
}
''', code: diag.avoidReturningNullForVoidFromMethod);
  }

  test_staticMethod_inClass_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  static void m() {
    [!return null;!]
  }
}
''');
  }

  test_topLevelGetter_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
void get g {
  [!return null;!]
}
''', code: diag.avoidReturningNullForVoidFromFunction);
  }

  test_topLevelSetter_blockBody_returnNull() async {
    await assertDiagnosticsFromMarkup(r'''
set s(int value) {
  [!return null;!]
}
''', code: diag.avoidReturningNullForVoidFromFunction);
  }
}
