// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidTypeToStringTest);
  });
}

@reflectiveTest
class AvoidTypeToStringTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.avoid_type_to_string;

  test_dotShorthand_argument() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  static C m(Object? o) => C();
}
void f(Type t) {
  C c = .m(t.[!toString!]);
  c;
}
''');
  }

  test_dynamicReceiver_afterTypeSubclass() async {
    // Known false positive: the enclosing `this` type is not reset after the
    // declaration of `Type2`, so the `dynamic` receiver in the following
    // top-level function falls back to `Type2`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertDiagnostics(
      r'''
class Type2 implements Type {}
void f(dynamic u) {
  u.toString();
}
''',
      [lint(55, 8)],
    );
  }

  test_extensionOnType_implicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
extension E on Type {
  void f() {
    [!toString!]();
  }
}
''');
  }

  test_extensionType_implicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
extension type E(int i) {
  m() {
    runtimeType.[!toString!]();
  }
}
''');
  }

  test_extensionType_instance() async {
    await assertDiagnosticsFromMarkup(r'''
extension type E(int i) {
  m() {
    E(i).runtimeType.[!toString!]();
  }
}
''');
  }

  test_invalidType_receiver() async {
    await assertDiagnostics(
      r'''
void f(Undefined u) {
  u.toString();
}
''',
      [error(diag.undefinedClass, 7, 9)],
    );
  }

  test_invalidType_receiver_inTypeSubclass() async {
    // Known false positive: a receiver whose static type is not an
    // `InterfaceType` falls back to the enclosing `this` type, which here
    // implements `Type`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertDiagnostics(
      r'''
class Type2 implements Type {
  void f(Undefined u) {
    u.toString();
  }
}
''',
      [error(diag.undefinedClass, 39, 9), lint(60, 8)],
    );
  }

  test_mixinOnType_explicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
mixin M on Type {
  late var x = this.[!toString!]();
}
''');
  }

  test_mixinOnType_implicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
mixin M on Type {
  late var x = [!toString!]();
}
''');
  }

  test_never_methodInvocation() async {
    await assertDiagnostics(
      r'''
void g(Object? o) {}
void f(Never n) {
  n.toString();
}
''',
      [error(diag.receiverOfTypeNever, 41, 1), error(diag.deadCode, 51, 3)],
    );
  }

  test_never_tearoff() async {
    await assertDiagnostics(
      r'''
void g(Object? o) {}
void f(Never n) {
  g(n.toString);
}
''',
      [error(diag.deadCode, 45, 10)],
    );
  }

  test_runtimeType() async {
    await assertDiagnosticsFromMarkup(r'''
var x = 7.runtimeType.[!toString!]();
''');
  }

  test_type_tearoff() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  foo(7.runtimeType.[!toString!]);
}
void foo(String Function() p) {}
''');
  }

  test_typeImplementsType_withToStringOverride() async {
    await assertNoDiagnostics(r'''
mixin M {
  @override
  String toString() => '';
}
class Type2 with M implements Type {
  String get x => toString();
}
''');
  }

  test_typeParameterExtendsNever_methodInvocation() async {
    await assertDiagnostics(
      r'''
void g(Object? o) {}
void f<T extends Never>(T t) {
  t.toString();
}
''',
      [error(diag.deadCode, 64, 3)],
    );
  }

  test_typeParameterExtendsNever_tearoff() async {
    await assertDiagnostics(
      r'''
void g(Object? o) {}
void f<T extends Never>(T t) {
  g(t.toString);
}
''',
      [error(diag.deadCode, 58, 10)],
    );
  }

  test_typeThatExtendsTypeThatImplementsType() async {
    await assertDiagnosticsFromMarkup(r'''
var x = Type3().[!toString!]();
class Type2 implements Type {}
class Type3 extends Type2 {}
''');
  }

  test_typeThatImplementsType() async {
    await assertDiagnosticsFromMarkup(r'''
var x = Type2().[!toString!]();
class Type2 implements Type {}
''');
  }

  test_typeThatImplementsType_cascade() async {
    await assertDiagnosticsFromMarkup(r'''
class Type2 implements Type {}
void f(Type2 t) {
  t..[!toString!]();
}
''');
  }

  test_typeThatImplementsType_explicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
class Type2 implements Type {
  late var x = this.[!toString!]();
}
''');
  }

  test_typeThatImplementsType_implicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
class Type2 implements Type {
  late var x = [!toString!]();
}
''');
  }

  test_typeThatImplementsType_super() async {
    await assertDiagnosticsFromMarkup(r'''
class Type2 implements Type {
  late var x = super.[!toString!]();
}
''');
  }

  test_typeThatImplementsType_tearoff() async {
    await assertDiagnosticsFromMarkup(r'''
class Type2 implements Type {}
void f(Type2 t) {
  foo(t.[!toString!]);
}
void foo(String Function() p) {}
''');
  }

  test_typeThatImplementsType_tearoff_explicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
class Type2 implements Type {
  void f() {
    foo(this.[!toString!]);
  }
  void foo(String Function() p) {}
}
''');
  }

  test_typeThatImplementsType_tearoff_implicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
class Type2 implements Type {
  void f() {
    foo([!toString!]);
  }
  void foo(String Function() p) {}
}
''');
  }

  test_typeThatImplementsType_tearoff_inImportPrefixedInvocation() async {
    newFile('$testPackageLibPath/a.dart', r'''
void g(Object? o) {}
''');
    await assertDiagnosticsFromMarkup(r'''
import 'a.dart' as a;
class Type2 implements Type {}
void f(Type2 t) {
  a.g(t.[!toString!]);
}
''');
  }

  test_typeThatImplementsType_tearoff_super() async {
    await assertDiagnosticsFromMarkup(r'''
class Type2 implements Type {
  void f(void Function(Object?) g) {
    g(super.[!toString!]);
  }
}
''');
  }
}
