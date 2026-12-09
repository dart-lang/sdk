// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CascadeInvocationsTest);
  });
}

@reflectiveTest
class CascadeInvocationsTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.cascade_invocations;

  test_assignmentDependsOnTarget() async {
    await assertNoDiagnostics(r'''
class C {
  Object d = D();
}
class D {
  D d = D();
}
void f(C c) {
  var d = c.d as D;
  d.d = d;
}
''');
  }

  test_assignmentThenMethodCall() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<int> list) {
  list = [];
  [!list.clear();!]
}
''');
  }

  test_assignmentToField_thenMethodCall() async {
    // Known false negative: the left-hand side of a write to a field through
    // implicit `this` has no element, so it does not match the getter `list`
    // in the next statement. A formal parameter is reported, see
    // `test_assignmentToLocalVariable_thenMethodCall`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  List<int> list = [];
  void f(List<int> other) {
    list = other;
    list.clear();
  }
}
''');
  }

  test_assignmentToLocalVariable_thenMethodCall() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<int> list, List<int> other) {
  list = other;
  [!list.clear();!]
}
''');
  }

  test_consecutiveMethodCalls_thenDifferentTarget() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  late D parent;
  late D d;

  void m() {
    d.toString();
    [!d.toString();!]
    parent.c.m();
  }
}

abstract class D {
  C get c;
}
''');
  }

  test_consecutivePropertyAccess() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<int> list) {
  list.first;
  [!list.last;!]
}
''');
  }

  test_consecutivePropertyAccess_nonSimpleTarget() async {
    await assertNoDiagnostics(r'''
class A {
  B get b => B();
}
class B {
  int get x => 0;
  int get y => 0;
}
void f(A a) {
  a.b.x;
  a.b.y;
}
''');
  }

  test_consecutivePropertyAccess_nonSimpleTarget_generic() async {
    await assertNoDiagnostics(r'''
void f(List<List<int>> list) {
  list.first.first;
  list.first.last;
}
''');
  }

  test_constInstantiation() async {
    await assertNoDiagnostics(r'''
class A {
  const A();
}

void f() {
  const a = A();
  a.toString();
}
''');
  }

  test_invocationAssignsTargetVariable() async {
    await assertNoDiagnostics(r'''
void f(List<int> list, List<int> other) {
  list.clear();
  list.addAll(list = other);
}
''');
  }

  test_invocationReferencesClosure_localVariable() async {
    await assertNoDiagnostics(r'''
void f() {
  var b = B();
  b.callback(() {
    print(b);
  });
  b.toString();
}

class B {
  void callback(_) {}
}
''');
  }

  test_invocationReferencesClosure_parameter() async {
    await assertNoDiagnostics(r'''
void f(B b) {
  b = B();
  b.callback(() {
    print(b);
  });
  b.toString();
}

class B {
  void callback(_) {}
}
''');
  }

  test_invocationReferencesClosure_topLevelVariable() async {
    await assertNoDiagnostics(r'''
late B b;
void f() {
  b = B();
  b.callback(() {
    print(b);
  });
  b.toString();
}

class B {
  void callback(_) {}
}
''');
  }

  test_invocationReferencesMethod_instanceField() async {
    await assertNoDiagnostics(r'''
class A {
  late B _b;

  Foo() {
    _b = B();
    _b.callback(_handle);
    _b.toString();
  }

  void _handle() {
    print(_b);
  }
}

class B {
  void callback(_) {}
}
''');
  }

  test_invocationReferencesMethod_staticField() async {
    await assertNoDiagnostics(r'''
class A {
  static late B _b;

  Foo() {
    _b = B();
    _b.callback(_handle);
    _b.toString();
  }

  void _handle() {
    print(_b);
  }
}

class B {
  void callback(_) {}
}
''');
  }

  test_invocationReferencesNamedConstructor_instanceField() async {
    // A reference to any executable element of the class that declares the
    // field `list` is treated as a dependency. The identifier `named` resolves
    // to the constructor `C.named`, so it is one. Compare with
    // `test_invocationReferencesUnnamedConstructor_instanceField`.
    await assertNoDiagnostics(r'''
class C {
  List<Object> list = [];
  C.named();
  void f() {
    list.clear();
    list.add(C.named());
  }
}
''');
  }

  test_invocationReferencesUnnamedConstructor_instanceField() async {
    // Unlike `C.named()`, `C()` has no constructor name identifier, and the
    // type name `C` resolves to the class, not to an executable element. So it
    // is not treated as a dependency. Compare with
    // `test_invocationReferencesNamedConstructor_instanceField`.
    await assertDiagnosticsFromMarkup(r'''
class C {
  List<Object> list = [];
  void f() {
    list.clear();
    [!list.add(C());!]
  }
}
''');
  }

  test_methodCallDependsOnTarget() async {
    await assertNoDiagnostics(r'''
class C {
  Object d = D();
}
class D {
  void foo(D d) {}
}
void f(C c) {
  var d = c.d as D;
  d.foo(d);
}
''');
  }

  test_methodCallThenNullAwareAccess() async {
    await assertNoDiagnostics(r'''
void f(C c) {
  c.m();
  c?.m(); // ignore: invalid_null_aware_operator
}
class C {
  void m() {}
}
''');
  }

  test_multipleConsecutiveMethodCalls() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<int> list) {
  list.clear();
  [!list.clear();!]
}
''');
  }

  test_multipleConsecutiveMethodCalls_cascaded() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<int> list) {
  list.clear();
  [!list.clear();
  list..clear();!]
}
''');
  }

  test_nonConsecutiveReferences() async {
    await assertNoDiagnostics(r'''
void f(Foo a, Foo, b) {
  a.foo();
  b.foo();
  a.bar;
  b.bar;
}
class Foo {
  int get bar => 5;
  void foo() {}
}
''');
  }

  test_nullAwareAccessThenConsecutiveAccess() async {
    await assertDiagnosticsFromMarkup(r'''
void f(C c) {
  c?.m(); // ignore: invalid_null_aware_operator
  c.m();
  [!c.m();!]
}
class C {
  void m() {}
}
''');
  }

  test_nullAwareAccessThenMethodCall() async {
    await assertNoDiagnostics(r'''
void f(C c) {
  c?.m(); // ignore: invalid_null_aware_operator
  c.m();
}
class C {
  void m() {}
}
''');
  }

  test_nullAwareAssignment() async {
    await assertDiagnosticsFromMarkup(r'''
void f(C? c) {
  c ??= C();
  c.foo = 1;
  [!c.bar = 2;!]
}
class C {
  int foo = 0;
  int bar = 0;
}
''');
  }

  test_oneCallIsAwaited() async {
    await assertNoDiagnostics(r'''
void f() async {
  var list = await Future.value([]);
  list.forEach(print);
}
''');
  }

  test_prefixedTopLevelFunctionCall() async {
    await assertNoDiagnostics(r'''
import 'dart:math' as math;
void f() {
  math.sin(0);
  math.cos(0);
}
''');
  }

  test_selfReferenceInsidePropertyAssignment() async {
    // https://github.com/dart-lang/linter/issues/339
    await assertNoDiagnostics(r'''
void f() {
  var c = C();
  c.a = [
    A()
      ..x = ''
      ..y = 'x_${c.hashCode}'
  ];
}
class A {
  String x = '';
  String y = '';
}
class C {
  List<A> a = [A()];
}
''');
  }

  test_staticMethods() async {
    await assertNoDiagnostics(r'''
void f() {
  C.m();
  C.n();
}
class C {
  static int m() => 0;
  static int n() => 0;
}
''');
  }

  test_staticSetters() async {
    // https://github.com/dart-lang/linter/issues/694
    await assertNoDiagnostics(r'''
void f() {
  C.bar = 2;
  C.foo = 3;
}
class C {
  static int foo = 0;
  static int bar = 1;
}
''');
  }

  test_switchCase() async {
    await assertDiagnosticsFromMarkup(r'''
void f(int x, List<int> list) {
  switch (x) {
    case 1:
      list.clear();
      [!list.clear();!]
      break;
  }
}
''');
  }

  test_switchCase_language219() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=2.19
void f(int x, List<int> list) {
  switch (x) {
    case 1:
      list.clear();
      [!list.clear();!]
      break;
  }
}
''');
  }

  test_switchDefault() async {
    await assertDiagnosticsFromMarkup(r'''
void f(int x, List<int> list) {
  switch (x) {
    default:
      list.clear();
      [!list.clear();!]
      break;
  }
}
''');
  }

  test_twoConsecutiveMethodCalls() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<int> list) {
  list.clear();
  [!list.clear();!]
}
''');
  }
}
