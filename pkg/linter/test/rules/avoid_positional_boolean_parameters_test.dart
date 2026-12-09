// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidPositionalBooleanParametersTest);
  });
}

@reflectiveTest
class AvoidPositionalBooleanParametersTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.avoid_positional_boolean_parameters;

  test_anonymousFunction() async {
    await assertNoDiagnostics(r'''
void f(List<bool> list) {
  list.where((bool e) => e);
}
''');
  }

  test_augmentationConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
part 'test.dart';

class A {
  A(bool b);
}
''');

    await assertNoDiagnostics(r'''
part of 'a.dart';

augment class A {
  augment A(bool b);
}
''');
  }

  test_augmentationFunction() async {
    newFile('$testPackageLibPath/a.dart', r'''
part 'test.dart';

void f(bool b) { }
''');

    await assertNoDiagnostics(r'''
part of 'a.dart';

augment void f(bool b);
''');
  }

  test_augmentationMethod() async {
    newFile('$testPackageLibPath/a.dart', r'''
part 'test.dart';

class A {
  void f(bool p1, bool p2) { }
}
''');

    await assertNoDiagnostics(r'''
part of 'a.dart';

augment class A {
  augment void f(bool p1, bool p2);
}
''');
  }

  test_constructor_fieldFormalParameter_named() async {
    await assertNoDiagnostics(r'''
class C {
  bool p;
  C.named({this.p = false});
}
''');
  }

  test_constructor_fieldFormalParameter_positional() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  bool p2;
  C.named(bool p1, [!this.p2!]);
}
''');
  }

  test_constructor_named_withDefault() async {
    await assertNoDiagnostics(r'''
class C {
  C.named({bool p = false}) {
  }
}
''');
  }

  test_constructor_positional() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  C.named(bool p1, [!bool p2!]) {
  }
}
''');
  }

  test_constructor_positional_multiple() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  C.named(bool p1, [!bool p2!], bool p3) {
  }
}
''');
  }

  test_constructor_primary_declaringParameter() async {
    await assertDiagnosticsFromMarkup(r'''
class C(bool p1, [!final bool p2!]);
''');
  }

  test_constructorPrivate_positionalOptional() async {
    await assertNoDiagnostics(r'''
class C {
  // ignore: unused_element_parameter
  C._named(bool p1, [bool p2 = false]);
}
''');
  }

  test_extensionMethod() async {
    await assertDiagnosticsFromMarkup(r'''
extension Ext on int {
  void f(bool p1, [[!bool p2 = false!]]) {}
}
''');
  }

  test_extensionMethod_unnamed() async {
    await assertDiagnosticsFromMarkup(r'''
extension on int {
  // ignore: unused_element, unused_element_parameter
  void f(bool p1, [[!bool p2 = false!]]) {}
}
''');
  }

  test_getter_functionType() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  bool Function(bool, [!bool!]) get g => (a, b) => a;
}
''');
  }

  test_getter_overrideExtends_functionType() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  bool Function(bool, [!bool!]) get g => (a, b) => a;
}
class B extends A {
  @override
  bool Function(bool, bool) get g => (a, b) => a;
}
''');
  }

  test_instanceMethod_functionTypedParameter() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  void m(void Function(bool p1, [!bool p2!]) callback) {}
}
''');
  }

  test_instanceMethod_named() async {
    await assertNoDiagnostics(r'''
class C {
  void m({bool p = true}) {}
}
''');
  }

  test_instanceMethod_overrideExtends_functionTypedParameter() async {
    await assertNoDiagnostics(r'''
class C<T> {
  void m(void Function(T p1, T p2) callback) {}
}
class D extends C<bool> {
  @override
  void m(void Function(bool p1, bool p2) callback) {}
}
''');
  }

  test_instanceMethod_overrideExtends_positionalOptional() async {
    // TODO(srawlins): Test where the parameter in the override is _not found_
    // in the parent interface.
    // TODO(srawlins): Test where the parameter is renamed.
    await assertDiagnosticsFromMarkup(r'''
class C {
  void m(bool p1, [[!bool p2 = false!]]) {}
}
class D extends C {
  @override
  void m(bool p1, [bool p2 = false]) {}
}
''');
  }

  test_instanceMethod_overrideImplements_positionalOptional() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  void m(bool p1, [[!bool p2 = false!]]) {}
}
abstract class D implements C {
  @override
  void m(bool p1, [bool p2 = false]) {}
}
''');
  }

  test_instanceMethod_positional() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  void m(bool p1, [!bool p2!]) {}
}
''');
  }

  test_instanceMethod_positional_multiple() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  void m(bool p1, [!bool p2!], bool p3) {}
}
''');
  }

  test_instanceMethod_positionalOptional() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  void m(bool p1, [[!bool p2 = false!]]) {}
}
''');
  }

  test_instanceSetter() async {
    await assertNoDiagnostics(r'''
class C {
  set m(bool p) {}
}
''');
  }

  test_localFunction_positional_multiple() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  // ignore: unused_element
  void g(bool a, [!bool b!]) {}
}
''');
  }

  test_localFunctionPrivate_positional_multiple() async {
    await assertNoDiagnostics(r'''
void f() {
  // ignore: unused_element
  void _g(bool a, bool b) {}
}
''');
  }

  test_operator_indexAssignment() async {
    await assertNoDiagnostics(r'''
class C {
  void operator []=(int index, bool value) {}
}
''');
  }

  test_operator_minus() async {
    await assertNoDiagnostics(r'''
class C {
  void operator -(bool value) {}
}
''');
  }

  test_operator_overrideExtends_functionType() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  A operator +(bool Function(bool, [!bool!]) v) => this;
}
class B extends A {
  @override
  A operator +(bool Function(bool, bool) v) => this;
}
''');
  }

  test_operator_plus() async {
    await assertNoDiagnostics(r'''
class C {
  void operator +(bool value) {
  }
}
''');
  }

  test_setter_overrideExtends_functionType() async {
    // Known false positive: the formal parameter type of `B.g` is fixed by the
    // overridden setter `A.g`, but the function type in it is still reported.
    // See https://github.com/dart-lang/sdk/issues/64219.
    await assertDiagnostics(
      r'''
class A {
  set g(bool Function(bool, bool) v) {}
}
class B extends A {
  @override
  set g(bool Function(bool, bool) v) {}
}
''',
      [lint(38, 4), lint(112, 4)],
    );
  }

  test_staticMethod_namedWithDefault() async {
    await assertNoDiagnostics(r'''
class B {
  static void m({bool p = false}) {}
}
''');
  }

  test_staticMethod_positional() async {
    await assertDiagnosticsFromMarkup(r'''
class B {
  static void m(bool p1, [!bool p2!]) {}
}
''');
  }

  test_topLevel_namedParameter() async {
    await assertNoDiagnostics(r'''
void f({bool p = false}) {}
''');
  }

  test_topLevel_namedParameter_defaultValue() async {
    await assertNoDiagnostics(r'''
void f({bool p = false}) {}
''');
  }

  test_topLevel_positionalParameter() async {
    await assertDiagnosticsFromMarkup(r'''
void f(bool p1, [!bool p2!]) {}
''');
  }

  test_topLevelPrivate() async {
    await assertNoDiagnostics(r'''
// ignore: unused_element
void _f(bool p) {}
''');
  }

  test_topLevelSetter_positional_multiple() async {
    await assertDiagnostics(
      r'''
set f(bool a, bool b) {}
''',
      [error(diag.wrongNumberOfParametersForSetter, 4, 1)],
    );
  }

  test_typedef_named() async {
    await assertNoDiagnostics(r'''
typedef T = Function({bool p});
''');
  }

  test_typedef_positional() async {
    await assertDiagnosticsFromMarkup(r'''
typedef T = Function(bool p1, [!bool p2!]);
''');
  }
}
