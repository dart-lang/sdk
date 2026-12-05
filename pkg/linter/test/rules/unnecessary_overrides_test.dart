// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UnnecessaryOverridesTest);
  });
}

@reflectiveTest
class UnnecessaryOverridesTest extends LintRuleTest {
  @override
  bool get addMetaPackageDep => true;

  @override
  String get lintRule => LintNames.unnecessary_overrides;

  test_binaryOperator_expressionFunctionBody() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  int operator +(int other) => 0;
}
class C extends A {
  @override
  int operator [!+!](int other) => super + other;
}
''');
  }

  test_class_augmentation_method_withoutOverride_noSuper() async {
    var a = newFile('$testPackageLibPath/a.dart', r'''
part 'b.dart';

class A {}
''');

    var b = newFile('$testPackageLibPath/b.dart', r'''
part of 'a.dart';

augment class A {
  void foo() {}
}
''');

    await assertNoDiagnosticsInFile(a.path);
    await assertNoDiagnosticsInFile(b.path);
  }

  test_enum_field() async {
    await assertDiagnosticsFromMarkup(r'''
enum A {
  a,b,c;
  @override
  Type get [!runtimeType!] => super.runtimeType;
}
''');
  }

  test_enum_method() async {
    await assertDiagnosticsFromMarkup(r'''
enum A {
  a,b,c;
  @override
  String [!toString!]() => super.toString();
}
''');
  }

  test_getter_blockBody_superCall() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  int get x => 0;
}

class B extends A {
  @override
  int get [!x!] {
    return super.x;
  }
}
''');
  }

  test_getter_expressionFunctionBody_otherTarget() async {
    await assertNoDiagnostics(r'''
class A {
  int get x => 7;
}
class C extends A {
  final a = A();
  @override
  int get x => a.x;
}
''');
  }

  test_getter_expressionFunctionBody_superCall() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  int get x => 0;
}
class C extends A {
  @override
  int get [!x!] => super.x;
}
''');
  }

  test_getter_returnTypeChanged() async {
    await assertNoDiagnostics(r'''
class A {
  num get g => 0;
}
class C extends A {
  @override
  int get g => super.g as int;
}
''');
  }

  test_getter_static() async {
    await assertDiagnostics(
      r'''
class A {
  int get x => 0;
}

class B extends A {
  static int get x => super.x;
}
''',
      [
        error(diag.conflictingStaticAndInstance, 68, 1),
        error(diag.superInInvalidContext, 73, 5),
      ],
    );
  }

  test_getter_static_bothStatic() async {
    await assertNoDiagnostics(r'''
class A {
  static int get x => 0;
}

class B extends A {
  static int get x => A.x;
}
''');
  }

  test_method_blockBody() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  void m() {}
}
class C extends A {
  @override
  void [!m!]() {
    super.m();
  }
}
''');
  }

  test_method_blockBody_noSuper() async {
    await assertNoDiagnostics(r'''
class A {
  void m() {}
}
class C extends A {
  @override
  void m() {
    m();
  }
}
''');
  }

  test_method_blockBody_otherStatements() async {
    await assertNoDiagnostics(r'''
class A {
  int m(int a) => 0;
}
class C extends A {
  @override
  int m(int a) {
    print("something");
    return super.m(a);
  }
}
''');
  }

  test_method_differentDocumentation() async {
    await assertNoDiagnostics(r'''
class C {
  num get g => 7;
}
class E extends C {
  /// Text.
  @override
  num get g => super.g;
}
''');
  }

  test_method_expressionFunctionBody_everythingTheSame() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  int m(int a, int b) => 0;
}
class C extends A {
  @override
  int [!m!](int a, int b) => super.m(a, b);
}
''');
  }

  test_method_expressionFunctionBody_mismatchedAguments() async {
    await assertNoDiagnostics(r'''
class A {
  int m(int a, int b) => 0;
}
class C extends A {
  @override
  int m(int a, int b) => super.m(b, a);
}
''');
  }

  test_method_expressionFunctionBody_namedParameters() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  int m({int a = 0, int b = 0}) => 0;
}
class C extends A {
  @override
  int [!m!]({int a = 0, int b = 0}) => super.m(a: a, b: b);
}
''');
  }

  test_method_expressionFunctionBody_namedParameters_mismatchedArguments() async {
    await assertNoDiagnostics(r'''
class A {
  int m({int a = 0, int b = 0}) => 0;
}
class C extends A {
  @override
  int m({int a = 0, int b = 0}) => super.m(b: a, a: b);
}
''');
  }

  test_method_expressionFunctionBody_namedParameters_outOfOrder() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  int m({int a = 0, int b = 0}) => 0;
}
class C extends A {
  @override
  int [!m!]({int a = 0, int b = 0}) => super.m(b: b, a: a);
}
''');
  }

  test_method_hasOtherAnnotations() async {
    await assertNoDiagnostics(r'''
class A {
  int m() => 7;
}
class C extends A {
  @override
  @MyAnnotation()
  int m() => super.m();
}
class MyAnnotation {
  const MyAnnotation();
}
''');
  }

  test_method_ok_commentsInBody() async {
    await assertNoDiagnostics(r'''
class A {
  void a() { }
}

class B extends A {
  @override
  void a() {
    // There's something we want to document here.
    super.a();
  }
}
''');
  }

  test_method_ok_expressionStatement_commentsInBody() async {
    await assertNoDiagnostics(r'''
class A {
  void a() { }
}

class B extends A {
  @override
  void a() =>
    // There's something we want to document here.
    super.a();
}
''');
  }

  test_method_ok_returnExpression_commentsInBody() async {
    await assertNoDiagnostics(r'''
class A {
  @override
  String toString() {
    // There's something we want to document here.
    return super.toString();
  }
}
''');
  }

  test_method_parameterAdditional_named() async {
    await assertNoDiagnostics(r'''
class A {
  num m(int v) => 7;
}
class C extends A {
  @override
  num m(int v, {int v2 = 1}) => super.m(v);
}
''');
  }

  test_method_parameterAdditional_positional() async {
    await assertNoDiagnostics(r'''
class A {
  num m(int v) => 7;
}
class C extends A {
  @override
  num m(int v, [int v2 = 1]) => super.m(v);
}
''');
  }

  test_method_parameterCovariance() async {
    await assertNoDiagnostics(r'''
class A {
  num m(num v) => 7;
}
class C extends A {
  @override
  num m(covariant int v) => super.m(v);
}
''');
  }

  test_method_parameterDefaultChanged() async {
    await assertNoDiagnostics(r'''
class A {
  num m({int v = 0}) => 7;
}
class C extends A {
  @override
  num m({int v = 10}) => super.m(v: v);
}
''');
  }

  test_method_parameterRenamed() async {
    await assertNoDiagnostics(r'''
class A {
  num m(int v) => 7;
}
class C extends A {
  @override
  num m(int v2) => super.m(v2);
}
''');
  }

  test_method_parameterTypeChanged() async {
    await assertNoDiagnostics(r'''
class A {
  num m(int v) => 0;
}
class C extends A {
  @override
  num m(num v) => super.m(v as int);
}
''');
  }

  test_method_parameterTypeChanged_named() async {
    await assertNoDiagnostics(r'''
class A {
  num m({int v = 20}) => 0;
}
class C extends A {
  @override
  num m({num v = 20}) => super.m(v: v as int);
}
''');
  }

  test_method_parameterTypeChanged_optionalPositional() async {
    await assertNoDiagnostics(r'''
class A {
  num m([int v = 20]) => 0;
}
class C extends A {
  @override
  num m([num v = 20]) => super.m(v as int);
}
''');
  }

  test_method_protectedBecomesPublic() async {
    await assertNoDiagnostics(r'''
import 'package:meta/meta.dart';
class A {
  @protected
  num m(int v) => 7;
}
class C extends A {
  @override
  num m(int v) => super.m(v);
}
''');
  }

  test_method_returnTypeChanged() async {
    await assertNoDiagnostics(r'''
class A {
  num m(int v) => 0;
}
class C extends A {
  @override
  int m(int v) => super.m(v) as int;
}
''');
  }

  test_method_static() async {
    await assertDiagnostics(
      r'''
class A {
  void m() {}
}

class B extends A {
  static void m() {
    super.m();
  }
}
''',
      [
        error(diag.conflictingStaticAndInstance, 61, 1),
        error(diag.superInInvalidContext, 71, 5),
      ],
    );
  }

  test_method_static_unrelatedClass() async {
    await assertNoDiagnostics(r'''
class A {
  void m() {}
}

class B {
  static void m() {}
}
''');
  }

  test_noSuchMethod() async {
    await assertNoDiagnostics(r'''
class A {}
class C implements A {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
''');
  }

  test_operator_parameterRenamed() async {
    await assertNoDiagnostics(r'''
class A {
  num operator +(int other) => 7;
}
class C extends A {
  @override
  num operator +(int other2) => super + other2;
}
''');
  }

  test_operator_returnTypeChanged() async {
    await assertNoDiagnostics(r'''
class A {
  num operator +(int other) => 0;
}
class C extends A {
  @override
  int operator +(int other) => super + other as int;
}
''');
  }

  test_setter_blockBody_superCall() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  set x(other) {}
}
class C extends A {
  @override
  set [!x!](other) {
    super.x = other;
  }
}
''');
  }

  test_setter_compoundAssignment() async {
    // Known false positive: the assignment operator is not checked, so
    // `super.x += value` is treated like forwarding `super.x = value`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertDiagnostics(
      r'''
class A {
  int x = 0;
}

class B extends A {
  @override
  set x(int value) {
    super.x += value;
  }
}
''',
      [lint(64, 1)],
    );
  }

  test_setter_compoundAssignment_parameterRenamed() async {
    await assertNoDiagnostics(r'''
class A {
  int x = 0;
}

class B extends A {
  @override
  set x(int v) {
    super.x += v;
  }
}
''');
  }

  test_setter_expressionFunctionBody_otherTarget() async {
    await assertNoDiagnostics(r'''
class A {
  set x(int value) {}
}
class C extends A {
  final a = A();
  @override
  set x(int value) => a.x = value;
}
''');
  }

  test_setter_ifNullAssignment() async {
    // Known false positive: the assignment operator is not checked, so
    // `super.x ??= value` is treated like forwarding `super.x = value`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertDiagnostics(
      r'''
class A {
  int? x;
}

class B extends A {
  @override
  set x(int? value) {
    super.x ??= value;
  }
}
''',
      [lint(61, 1)],
    );
  }

  test_setter_ifNullAssignment_parameterRenamed() async {
    await assertNoDiagnostics(r'''
class A {
  int? x;
}

class B extends A {
  @override
  set x(int? v) {
    super.x ??= v;
  }
}
''');
  }

  test_setter_parameterRenamed() async {
    await assertNoDiagnostics(r'''
class A {
  set s(num v) {}
}
class C extends A {
  @override
  set s(num v2) => super.s = v2 as int;
}
''');
  }

  test_setter_parameterTypeChanged() async {
    await assertNoDiagnostics(r'''
class A {
  set s(int v) {}
}
class C extends A {
  @override
  set s(num v) => super.s = v as int;
}
''');
  }

  test_setter_static() async {
    await assertNoDiagnostics(r'''
class A {
  static set x(int v) {}
}

class B extends A {
  static set x(int v) {
    A.x = v;
  }
}
''');
  }

  test_unaryOperator_expressionFunctionBody() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  A operator ~() => A();
}
class C extends A {
  @override
  A operator [!~!]() => ~super;
}
''');
  }
}
