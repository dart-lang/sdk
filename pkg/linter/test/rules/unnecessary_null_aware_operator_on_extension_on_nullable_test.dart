// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(
      UnnecessaryNullAwareOperatorOnExtensionOnNullableTest,
    );
  });
}

@reflectiveTest
class UnnecessaryNullAwareOperatorOnExtensionOnNullableTest
    extends LintRuleTest {
  @override
  String get lintRule =>
      LintNames.unnecessary_null_aware_operator_on_extension_on_nullable;

  test_cascade_getter() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i) {
  i[!?..!]foo;
}
''');
  }

  test_cascade_getter_notNullAware() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i) {
  i..foo;
}
''');
  }

  test_cascade_indexAssignment() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void operator []=(int i, String v) {}
}
void f(int? i) {
  i[!?..!][0] = '';
}
''');
  }

  test_cascade_indexAssignment_notNullAware() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void operator []=(int i, String v) {}
}
void f(int? i) {
  i..[0] = '';
}
''');
  }

  test_cascade_indexOperator() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int? i) {
  i[!?..!][0];
}
''');
  }

  test_cascade_indexOperator_notNullAware() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int? i) {
  i..[0];
}
''');
  }

  test_cascade_method() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i[!?..!]foo();
}
''');
  }

  test_cascade_method_notNullAware() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i..foo();
}
''');
  }

  test_cascade_method_secondSection() async {
    // Known false positive: the plain `..` of the second section is also
    // reported.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertDiagnostics(
      r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i?..foo()..foo();
}
''',
      [lint(60, 3), lint(68, 2)],
    );
  }

  test_cascade_setter() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  set foo(int v) {}
}
void f(int? i) {
  i[!?..!]foo = 1;
}
''');
  }

  test_cascade_setter_notNullAware() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  set foo(int v) {}
}
void f(int? i) {
  i..foo = 1;
}
''');
  }

  test_extensionOverride_getter() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i) {
  E(i).foo;
}
''');
  }

  test_extensionOverride_getter_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i) {
  E(i)[!?.!]foo;
}
''');
  }

  test_extensionOverride_indexAssignment() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void operator []=(int i, String v) {}
}
void f(int? i) {
  E(i)[0] = '';
}
''');
  }

  test_extensionOverride_indexAssignment_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void operator []=(int i, String v) {}
}
void f(int? i) {
  E(i)[!?!][0] = '';
}
''');
  }

  test_extensionOverride_indexOperator() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int? i) {
  E(i)[0];
}
''');
  }

  test_extensionOverride_indexOperator_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int? i) {
  E(i)[!?!][0];
}
''');
  }

  test_extensionOverride_methodCall() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  int m() => 1;
}
void f(int? i) {
  E(i).m();
}
''');
  }

  test_extensionOverride_methodCall_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int m() => 1;
}
void f(int? i) {
  E(i)[!?.!]m();
}
''');
  }

  test_extensionOverride_setter() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void set foo(int v) {}
}
void f(int? i) {
  E(i).foo = 1;
}
''');
  }

  test_extensionOverride_setter_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void set foo(int v) {}
}
void f(int? i) {
  E(i)[!?.!]foo = 1;
}
''');
  }

  test_getter() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i) {
  i.foo;
}
''');
  }

  test_getter_nonNullableTarget() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  int get foo => 1;
}
void f(int i) {
  i?.foo;
}
''',
      [error(diag.invalidNullAwareOperator, 63, 2)],
    );
  }

  test_getter_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i) {
  i[!?.!]foo;
}
''');
  }

  test_index_nonNullableTarget() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int i) {
  i?[0];
}
''',
      [error(diag.invalidNullAwareOperator, 78, 2)],
    );
  }

  test_indexAssignment() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void operator []=(int i, String v) {}
}
void f(int? i) {
  i[0] = '';
}
''');
  }

  test_indexAssignment_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void operator []=(int i, String v) {}
}
void f(int? i) {
  i[!?!][0] = '';
}
''');
  }

  test_indexOperator() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int? i) {
  i[0];
}
''');
  }

  test_indexOperator_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int? i) {
  i[!?!][0];
}
''');
  }

  test_method_nonNullableTarget() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  int m() => 1;
}
void f(int i) {
  i?.m();
}
''',
      [error(diag.invalidNullAwareOperator, 59, 2)],
    );
  }

  test_methodCall() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  int m() => 1;
}
void f(int? i) {
  i.m();
}
''');
  }

  test_methodCall_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int m() => 1;
}
void f(int? i) {
  i[!?.!]m();
}
''');
  }

  test_setter() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void set foo(int v) {}
}
void f(int? i) {
  i.foo = 1;
}
''');
  }

  test_setter_nonNullableTarget() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  void set foo(int v) {}
}
void f(int i) {
  i?.foo = 1;
}
''',
      [error(diag.invalidNullAwareOperator, 68, 2)],
    );
  }

  test_setter_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void set foo(int v) {}
}
void f(int? i) {
  i[!?.!]foo = 1;
}
''');
  }
}
