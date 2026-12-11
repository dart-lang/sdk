// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(
      UnnecessaryNullAwareOperatorOnExtensionOnNullableTest,
    );
    defineReflectiveTests(
      UnnecessaryNullAwareOperatorOnExtensionOnNullableAnonymousMethodsTest,
    );
  });
}

@reflectiveTest
class UnnecessaryNullAwareOperatorOnExtensionOnNullableAnonymousMethodsTest
    extends LintRuleTest {
  @override
  List<Feature> get experimentalFeatures => [
    ...super.experimentalFeatures,
    // ignore: experimental_member_use
    Feature.anonymous_methods,
  ];

  @override
  String get lintRule =>
      LintNames.unnecessary_null_aware_operator_on_extension_on_nullable;

  test_cascade_anonymousMethod_laterSection() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i?..foo()..{ this.abs(); };
}
''');
  }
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

  test_cascade_getter_chainedIndex() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  List<int> get foo => [];
}
void f(int? i) {
  i[!?..!]foo[0];
}
''');
  }

  test_cascade_getter_chainedMethod() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i) {
  i[!?..!]foo.abs();
}
''');
  }

  test_cascade_getter_chainedSetter() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  int x = 0;
}
extension E on int? {
  A get foo => A();
}
void f(int? i) {
  i[!?..!]foo.x = 1;
}
''');
  }

  test_cascade_getter_laterSectionNeedsNonNull() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i) {
  i?..foo..abs();
}
''');
  }

  test_cascade_getter_noGetter() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  set foo(int v) {}
}
void f(int? i) {
  i?..foo;
}
''',
      [error(diag.undefinedInstanceMemberReadSetterOnly, 67, 3)],
    );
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

  test_cascade_getter_nullCheck() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int? get foo => 1;
}
void f(int? i) {
  i[!?..!]foo!.abs();
}
''');
  }

  test_cascade_getter_nullCheck_laterSectionNeedsNonNull() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  int? get foo => 1;
}
void f(int? i) {
  i?..foo!.abs()..abs();
}
''');
  }

  test_cascade_getter_nullCheck_secondSection() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void bar() {}
  int? get foo => 1;
}
void f(int? i) {
  i[!?..!]bar()..foo!.abs();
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

  test_cascade_indexOperator_laterSectionNeedsNonNull() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int? i) {
  i?..[0]..abs();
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

  test_cascade_indexOperator_nullCheck() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int? operator [](int i) => 1;
}
void f(int? i) {
  i[!?..!][0]!.abs();
}
''');
  }

  test_cascade_indexOperator_secondSection() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  String operator [](int i) => '';
}
void f(int? i) {
  i?..abs()..[0];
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

  test_cascade_method_chainedCall() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void Function() foo() => () {};
}
void f(int? i) {
  i[!?..!]foo()();
}
''');
  }

  test_cascade_method_laterGetterNeedsNonNull() async {
    await assertNoDiagnostics(r'''
class C {
  int get bar => 0;
}
extension E on C? {
  void foo() {}
}
void f(C? c) {
  c?..foo()..bar;
}
''');
  }

  test_cascade_method_laterIndexNeedsNonNull() async {
    await assertNoDiagnostics(r'''
class C {
  int operator [](int i) => 0;
}
extension E on C? {
  void foo() {}
}
void f(C? c) {
  c?..foo()..[0];
}
''');
  }

  test_cascade_method_laterSectionNeedsNonNull() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i?..foo()..abs();
}
''');
  }

  test_cascade_method_laterSectionNonNullableExtension() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  void foo() {}
}
extension F on int {
  void bar() {}
}
void f(int? i) {
  i?..foo()..bar();
}
''');
  }

  test_cascade_method_laterSectionObjectMember() async {
    // Members of `Object` would also work on `null`, but the `?..` is
    // reported only if every section uses an extension on the nullable type.
    await assertNoDiagnostics(r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i?..foo()..toString();
}
''');
  }

  test_cascade_method_laterSectionUnresolved() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i?..foo()..zzz();
}
''',
      [error(diag.undefinedInstanceMemberReadNotFound, 70, 3)],
    );
  }

  test_cascade_method_laterSetterNeedsNonNull() async {
    await assertNoDiagnostics(r'''
class C {
  set bar(int v) {}
}
extension E on C? {
  void foo() {}
}
void f(C? c) {
  c?..foo()..bar = 0;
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

  test_cascade_method_nullCheck() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int? foo() => 1;
}
void f(int? i) {
  i[!?..!]foo()!.abs();
}
''');
  }

  test_cascade_method_secondSection() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i[!?..!]foo()..foo();
}
''');
  }

  test_cascade_method_typeArguments() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  void foo<T>() {}
}
void f(int? i) {
  i[!?..!]foo<int>;
}
''');
  }

  test_cascade_nonNullableTarget() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  void foo() {}
}
void f(int i) {
  i?..foo();
}
''',
      [error(diag.invalidNullAwareOperator, 59, 3)],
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

  test_cascade_setter_laterSectionNeedsNonNull() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  set foo(int v) {}
}
void f(int? i) {
  i?..foo = 1..abs();
}
''');
  }

  test_cascade_setter_noSetter() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  int get foo => 0;
}
void f(int? i) {
  i?..foo = 1;
}
''',
      [error(diag.undefinedInstanceMemberWriteGetterOnly, 67, 3)],
    );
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

  test_cascade_twoSections() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  String operator [](int i) => '';
  void foo() {}
}
void f(int? i) {
  i[!?..!][0]..foo();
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

  test_extensionOverride_indexAssignment_increment_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int operator [](int i) => 1;
  void operator []=(int i, int v) {}
}
void f(int? i) {
  E(i)[!?!][0]++;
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

  test_extensionOverride_setter_increment_nullAware() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
  set foo(int v) {}
}
void f(int? i) {
  E(i)[!?.!]foo++;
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

  test_getter_noGetter() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  set foo(int v) {}
}
void f(int? i) {
  i?.foo;
}
''',
      [error(diag.undefinedInstanceMemberReadSetterOnly, 66, 3)],
    );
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

  test_getter_nullCheck() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int? get foo => 1;
}
void f(int? i) {
  i[!?.!]foo!;
}
''');
  }

  test_getter_prefixOperator() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int? get foo => 1;
  int operator -() => 0;
}
void f(int? i) {
  -i[!?.!]foo;
}
''');
  }

  test_getter_valueOfAssignment() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
}
void f(int? i, int? j) {
  j = i[!?.!]foo;
}
''');
  }

  test_getter_valueOfAssignment_noGetter() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  set foo(int v) {}
}
void f(int? i, int? j) {
  j = i?.foo;
}
''',
      [error(diag.undefinedInstanceMemberReadSetterOnly, 78, 3)],
    );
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

  test_indexAssignment_increment() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int operator [](int i) => 1;
  void operator []=(int i, int v) {}
}
void f(int? i) {
  i[!?!][0]++;
}
''');
  }

  test_indexAssignment_increment_valueOfAssignment() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  set foo(int? v) {}
}
void f(int? i, List<int>? list) {
  i.foo = list?[0]++;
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

  test_indexAssignment_prefixIncrement() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int operator [](int i) => 1;
  void operator []=(int i, int v) {}
}
void f(int? i) {
  ++i[!?!][0];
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

  test_setter_compoundAssignment() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
  set foo(int v) {}
}
void f(int? i) {
  i[!?.!]foo += 1;
}
''');
  }

  test_setter_decrement() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
  set foo(int v) {}
}
void f(int? i) {
  i[!?.!]foo--;
}
''');
  }

  test_setter_ifNullAssignment() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int? get foo => 1;
  set foo(int? v) {}
}
void f(int? i) {
  i[!?.!]foo ??= 1;
}
''');
  }

  test_setter_increment() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
  set foo(int v) {}
}
void f(int? i) {
  i[!?.!]foo++;
}
''');
  }

  test_setter_increment_noSetter() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  int get foo => 0;
}
void f(int? i) {
  i?.foo++;
}
''',
      [error(diag.undefinedInstanceMemberWriteGetterOnly, 66, 3)],
    );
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

  test_setter_nullAware_method() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  void foo() {}
}
void f(int? i) {
  i?.foo = 0;
}
''',
      [error(diag.undefinedInstanceMemberWriteWrongKind, 62, 3)],
    );
  }

  test_setter_nullAware_noSetter() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  int get foo => 0;
}
void f(int? i) {
  i?.foo = 1;
}
''',
      [error(diag.undefinedInstanceMemberWriteGetterOnly, 66, 3)],
    );
  }

  test_setter_prefixDecrement() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
  set foo(int v) {}
}
void f(int? i) {
  --i[!?.!]foo;
}
''');
  }

  test_setter_prefixIncrement() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on int? {
  int get foo => 1;
  set foo(int v) {}
}
void f(int? i) {
  ++i[!?.!]foo;
}
''');
  }

  test_setter_prefixIncrement_noSetter() async {
    await assertDiagnostics(
      r'''
extension E on int? {
  int get foo => 0;
}
void f(int? i) {
  ++i?.foo;
}
''',
      [error(diag.undefinedInstanceMemberWriteGetterOnly, 68, 3)],
    );
  }

  test_setter_valueOfAssignment_notExtension() async {
    await assertNoDiagnostics(r'''
extension E on int? {
  set foo(int? v) {}
}
void f(int? i, String? s) {
  i.foo = s?.length;
}
''');
  }
}
