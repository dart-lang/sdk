// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreferFinalParametersBeforePrimaryConstructorsTest);
    defineReflectiveTests(PreferFinalParametersTest);
    // TODO(srawlins): Add tests of abstract functions.
  });
}

@reflectiveTest
class PreferFinalParametersBeforePrimaryConstructorsTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.prefer_final_parameters;

  test_blockBody_reassigned() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f(String p) {
  p = 'Lint away!';
}
''');
  }

  test_closure() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
var f = ([!Object p!]) {
  print(p);
};
''');
  }

  test_closure_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f(final List<int> x) {
  x.forEach((final int e) => print(e + 4));
}
''');
  }

  test_closure_final_untyped() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f(final List<int> x) {
  x.forEach((final e) => print(e + 4));
}
''');
  }

  test_closure_untyped() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
void f(final List<int> x) {
  x.forEach(([!e!]) => print(e + 4));
}
''');
  }

  test_closure_wildcard() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
var f = (Object _) { };
''');
  }

  test_constructor_unused_wildcard() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  C(String _);
}
''');
  }

  test_constructor_usedInBody() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
class C {
  int x = 0;
  C([!String p!]) {
    x = p.length;
  }
}
''');
  }

  test_constructor_usedInInitializer() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
class C {
  String x = '';
  C([!String x!]): this.x = x;
}
''');
  }

  test_constructor_usedInInitializer_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  int x = 0;
  C(final int x): x = x;
}
''');
  }

  test_expressionBody_reassigned() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f(int p) => p = 3;
''');
  }

  test_getter() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  int _f = 0;
  int get f => _f;
}
''');
  }

  test_initializingFormal_named() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  String f;
  C({required this.f});
}
''');
  }

  test_initializingFormal_positional() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  String f;
  C(this.f);
}
''');
  }

  test_listPattern_destructured() async {
    await assertNoDiagnostics('''
// @dart=3.12
void f(int p) {
  [_, p, _] = [1, 2, 3];
}
''');
  }

  test_localFunction() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
void f() {
  void g([!int a!]) {}
  g(1);
}
''');
  }

  test_localFunction_reassigned() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f() {
  void g(int a) {
    a++;
  }

  g(1);
}
''');
  }

  test_method() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
class C {
  void m([!String p!]) {
    print(p);
  }
}
''');
  }

  test_method_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  void m(final String p) {
    print(p);
  }
}
''');
  }

  test_method_wildcard() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  void m(String _) { }
}
''');
  }

  test_method_wildcard_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  void m(final String _) { }
}
''');
  }

  test_operator() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
class C {
  C operator +([!C other!]) {
    return other;
  }
}
''');
  }

  test_operator_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  C operator +(final C other) {
    return other;
  }
}
''');
  }

  test_operator_wildcard() async {
    await assertNoDiagnostics(r'''
class C {
  C operator +(C _) {
    return this;
  }
}
''');
  }

  test_recordPattern_destructured() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f(int a, int b) {
  (a, b) = (1, 2);
}
''');
  }

  test_setter() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
class C {
  int x = 0;
  void set f([!int y!]) => x = y;
}
''');
  }

  test_setter_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  int x = 0;
  void set f(final int y) => x = y;
}
''');
  }

  test_setter_wildcard() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
class C {
  void set f(int _) { }
}
''');
  }

  test_superParameter() async {
    await assertNoDiagnostics('''
// @dart=3.12
class D {
  D(final int superParameter);
}

class E extends D {
  E(super.superParameter);
}
''');
  }

  test_superParameter_optional() async {
    await assertNoDiagnostics('''
// @dart=3.12
class A {
  final String? a;
  A({this.a});
}

class B extends A {
  B({super.a});
}
''');
  }

  test_topLevelFunction() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
void f([!int p!]) => print(p);
''');
  }

  test_topLevelFunction_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f(final int p) => print(p);
''');
  }

  test_topLevelFunction_final_multiple() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f(final String p, final String p2) {
  print(p);
  print(p2);
}
''');
  }

  test_topLevelFunction_named() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
void f({[!String? p!]}) {
  print(p);
}
''');
  }

  test_topLevelFunction_named_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f({final String? p}) {
  print(p);
}
''');
  }

  test_topLevelFunction_named_wildcard() async {
    await assertDiagnostics(
      r'''
// @dart=3.12
void f({final String? _}) { }
''',
      [
        // No lint.
        // https://github.com/dart-lang/language/blob/main/working/wildcards/feature-specification.md#declarations-that-are-capable-of-declaring-a-wildcard
        error(diag.privateNamedNonFieldParameter, 36, 1),
      ],
    );
  }

  test_topLevelFunction_namedRequired() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
void f({[!required String p!]}) {
  print(p);
}
''');
  }

  test_topLevelFunction_namedRequired_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f({required final String p}) {
  print(p);
}
''');
  }

  test_topLevelFunction_namedRequired_wildcard() async {
    await assertDiagnostics(
      r'''
// @dart=3.12
void f({required String _}) { }
''',
      [
        // No lint.
        // https://github.com/dart-lang/language/blob/main/working/wildcards/feature-specification.md#declarations-that-are-capable-of-declaring-a-wildcard
        error(diag.privateNamedNonFieldParameter, 38, 1),
      ],
    );
  }

  test_topLevelFunction_optional() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
void f([[!String? p!]]) {
  print(p);
}
''');
  }

  test_topLevelFunction_optional_final() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f([final String? p]) {
  print(p);
}
''');
  }

  test_topLevelFunction_optional_wildcard() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f([String? _]) { }
''');
  }

  test_topLevelFunction_wildcard() async {
    await assertNoDiagnostics(r'''
// @dart=3.12
void f(int _){ }
''');
  }

  test_topLevelSetter() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart=3.12
set s([!int v!]) {}
''');
  }
}

@reflectiveTest
class PreferFinalParametersTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.prefer_final_parameters;

  test_basicFunction() async {
    await assertNoDiagnostics(r'''
void f(String p) {
  print(p);
}
''');
  }
}
