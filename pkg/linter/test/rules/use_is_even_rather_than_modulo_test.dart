// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UseIsEvenRatherThanModuloTest);
  });
}

@reflectiveTest
class UseIsEvenRatherThanModuloTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.use_is_even_rather_than_modulo;

  test_assertInitializer_class_inBody_const() async {
    await assertNoDiagnostics(r'''
class C {
  const C(int x) : assert(x % 2 == 0);
}
''');
  }

  test_assertInitializer_class_inBody_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  C(int x) : assert([!x % 2 == 0!]);
}
''');
  }

  test_assertInitializer_class_primary_const() async {
    await assertNoDiagnostics(r'''
class const C(int x) {
  this : assert(x % 2 == 0);
}
''');
  }

  test_assertInitializer_class_primary_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
class C(int x) {
  this : assert([!x % 2 == 0!]);
}
''');
  }

  test_assertInitializer_enum_inBody_const() async {
    await assertNoDiagnostics(r'''
enum E {
  a(0);
  const E(int x) : assert(x % 2 == 0);
}
''');
  }

  test_assertInitializer_enum_inBody_noConstKeyword() async {
    await assertNoDiagnostics(r'''
enum E {
  a(0);
  E(int x) : assert(x % 2 == 0);
}
''');
  }

  test_assertInitializer_enum_primary_const() async {
    await assertNoDiagnostics(r'''
enum const E(int x) {
  a(0);
  this : assert(x % 2 == 0);
}
''');
  }

  test_assertInitializer_enum_primary_noConstKeyword() async {
    await assertNoDiagnostics(r'''
enum E(int x) {
  a(0);
  this : assert(x % 2 == 0);
}
''');
  }

  test_assertInitializer_extensionType_inBody_const() async {
    await assertNoDiagnostics(r'''
extension type const E(int it) {
  const E.named(this.it) : assert(it % 2 == 0);
}
''');
  }

  test_assertInitializer_extensionType_inBody_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
extension type E(int it) {
  E.named(this.it) : assert([!it % 2 == 0!]);
}
''');
  }

  test_assertInitializer_extensionType_primary_const() async {
    await assertNoDiagnostics(r'''
extension type const E(int it) {
  this : assert(it % 2 == 0);
}
''');
  }

  test_assertInitializer_extensionType_primary_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
extension type E(int it) {
  this : assert([!it % 2 == 0!]);
}
''');
  }

  test_constructorFieldInitializer_class_inBody_const() async {
    await assertNoDiagnostics(r'''
class C {
  final bool b;
  const C(int x) : b = x % 2 == 0;
}
''');
  }

  test_constructorFieldInitializer_class_inBody_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  final bool b;
  C(int x) : b = [!x % 2 == 0!];
}
''');
  }

  test_constructorFieldInitializer_class_primary_const() async {
    await assertNoDiagnostics(r'''
class const C(int x) {
  final bool b;
  this : b = x % 2 == 0;
}
''');
  }

  test_constructorFieldInitializer_class_primary_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
class C(int x) {
  final bool b;
  this : b = [!x % 2 == 0!];
}
''');
  }

  test_constructorFieldInitializer_enum_inBody_noConstKeyword() async {
    await assertNoDiagnostics(r'''
enum E {
  a(0);
  final bool b;
  E(int x) : b = x % 2 == 0;
}
''');
  }

  test_defaultValue_named() async {
    await assertNoDiagnostics(r'''
const k = 3;
void f({bool b = k % 2 == 0}) {}
''');
  }

  test_defaultValue_positional() async {
    await assertNoDiagnostics(r'''
const k = 3;
void f([bool b = k % 2 == 0]) {}
''');
  }

  test_fieldInitializer_class_constConstructor() async {
    await assertNoDiagnostics(r'''
class C {
  final bool b = 3 % 2 == 0;
  const C();
}
''');
  }

  test_fieldInitializer_class_constFactoryConstructor() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  final bool b = [!3 % 2 == 0!];
  C();
  const factory C.d() = D;
}

class D implements C {
  @override
  bool get b => true;
  const D();
}
''');
  }

  test_fieldInitializer_class_noConstConstructor() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  final bool b = [!3 % 2 == 0!];
}
''');
  }

  test_fieldInitializer_class_primary_const() async {
    await assertNoDiagnostics(r'''
class const C() {
  final bool b = 3 % 2 == 0;
}
''');
  }

  test_fieldInitializer_class_static() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  static final bool b = [!3 % 2 == 0!];
  const C();
}
''');
  }

  test_fieldInitializer_enum() async {
    await assertNoDiagnostics(r'''
enum E {
  a;
  final bool b = 3 % 2 == 0;
}
''');
  }

  test_isEven() async {
    await assertNoDiagnostics(r'''
var a = 1.isEven;
''');
  }

  test_isOdd() async {
    await assertNoDiagnostics(r'''
var a = 2.isOdd;
''');
  }

  test_mapPatternEntry_key() async {
    await assertNoDiagnostics(r'''
const k = 3;
void f(Map<bool, int> m) {
  if (m case {k % 2 == 0: _}) {}
}
''');
  }

  test_moduloThree_intTypedExpression() async {
    await assertNoDiagnostics(r'''
var a = 3;
var b = a % 3 == 1;
''');
  }

  test_moduloTwoEqualEqualOne_inConstContext() async {
    await assertNoDiagnostics(r'''
const a = 3;
const b = a % 2 == 0;
''');
  }

  test_moduloTwoEqualEqualOne_intTypedExpression() async {
    await assertDiagnosticsFromMarkup(r'''
var a = 3;
var b = [!a % 2 == 0!];
''');
  }

  test_moduloTwoEqualEqualOne_literalInt() async {
    await assertDiagnosticsFromMarkup(r'''
var a = [!13 % 2 == 1!];
''');
  }

  test_moduloTwoEqualEqualThree() async {
    await assertNoDiagnostics(r'''
var a = 1 % 2 == 3 - 3;
''');
  }

  test_moduloTwoEqualEqualTwo_literalInt() async {
    await assertNoDiagnostics(r'''
var a = 1 % 2 == 2;
''');
  }

  test_moduloTwoEqualEqualZero_literalInt() async {
    await assertDiagnosticsFromMarkup(r'''
var a = [!1 % 2 == 0!];
''');
  }

  test_moduloTwoGreaterOrEqualZero_literalInt() async {
    await assertNoDiagnostics(r'''
  bool a = 1 % 2 >= 0;
''');
  }

  test_moduloTwoNotEqualZero_intTypedExpression() async {
    await assertNoDiagnostics(r'''
  int number = 3;
  bool d = number % 2 != 0;
''');
  }

  test_plus_intTypedExpression() async {
    await assertNoDiagnostics(r'''
var a = 3;
var b = a + 2 == 0;
''');
  }

  test_redirectingConstructorInvocation_const() async {
    await assertNoDiagnostics(r'''
class C {
  const C(bool b);
  const C.from(int x) : this(x % 2 == 0);
}
''');
  }

  test_redirectingConstructorInvocation_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  C(bool b);
  C.from(int x) : this([!x % 2 == 0!]);
}
''');
  }

  test_relationalPattern_operand() async {
    await assertNoDiagnostics(r'''
const k = 3;
void f(bool b) {
  if (b case == (k % 2 == 0)) {}
}
''');
  }

  test_superConstructorInvocation_inBody_const() async {
    await assertNoDiagnostics(r'''
class A {
  const A(bool b);
}

class B extends A {
  const B(int x) : super(x % 2 == 0);
}
''');
  }

  test_superConstructorInvocation_inBody_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A(bool b);
}

class B extends A {
  B(int x) : super([!x % 2 == 0!]);
}
''');
  }

  test_superConstructorInvocation_primary_const() async {
    await assertNoDiagnostics(r'''
class A {
  const A(bool b);
}

class const B(int x) extends A {
  this : super(x % 2 == 0);
}
''');
  }

  test_superConstructorInvocation_primary_notConst() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A(bool b);
}

class B(int x) extends A {
  this : super([!x % 2 == 0!]);
}
''');
  }

  test_undefinedClass() async {
    await assertDiagnostics(
      r'''
Class tmp;
bool a = tmp % 2 == 0;
''',
      [
        // No lint
        error(diag.undefinedClass, 0, 5),
      ],
    );
  }

  test_whenClause_expression() async {
    await assertDiagnosticsFromMarkup(r'''
void f(Object o) {
  if (o case int i when [!i % 2 == 0!]) {}
}
''');
  }
}
