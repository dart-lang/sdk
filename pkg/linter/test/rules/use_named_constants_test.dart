// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UseNamedConstantsTest);
  });
}

@reflectiveTest
class UseNamedConstantsTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.use_named_constants;

  test_annotation_argument() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A();
  static const a = A();
}

class B {
  const B(A a);
}

@B([!A()!])
void f() {}
''');
  }

  test_annotation_matchingConstant() async {
    // Known false negative: annotations are not visited, so `@A()` is not
    // reported, although `@A.a` could be used instead.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class A {
  const A();
  static const a = A();
}

@A()
void f() {}
''');
  }

  /// https://github.com/dart-lang/linter/issues/4201
  test_constantPattern_ifCase() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A(this.value);
  final int value;

  static const zero = A(0);
}

void f(A a) {
  if (a case const [!A(0)!]) {}
}
''');
  }

  /// https://github.com/dart-lang/linter/issues/4201
  test_constantPattern_switch() async {
    await assertDiagnostics(
      r'''
class A {
  const A(this.value);
  final int value;

  static const zero = A(0);
  static const one = A(1);
}

void f(A a) {
  switch (a) {
    case const A(1):
  }
}
''',
      [lint(155, 4, correctionContains: "'A.one'")],
    );
  }

  test_dotShorthand() async {
    await assertDiagnostics(
      r'''
void f() {
  const A a = .new(0);
}
class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(25, 7, correctionContains: "'.zero'")],
    );
  }

  test_dotShorthand_const() async {
    await assertDiagnostics(
      r'''
void f() {
  A a = const .new(0);
}
class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(19, 13, correctionContains: "'.zero'")],
    );
  }

  test_dotShorthand_named() async {
    await assertDiagnostics(
      r'''
void f() {
  A a = const .named(0);
  a;
}
class A {
  const A.named(int value);
  static const zero = A.named(0);
}
''',
      [lint(19, 15, correctionContains: "'.zero'")],
    );
  }

  test_duplicate_inDefinition() async {
    await assertNoDiagnostics(r'''
class A {
  const A(int value);
  static const zero = A(0);
  static const zeroAgain = A(0);
}
''');
  }

  test_extensionType() async {
    await assertDiagnostics(
      r'''
void f() {
  const a = A(0);
}
extension type const A(int i) {
  static const zero = A(0);
}
''',
      [lint(23, 4, correctionContains: "'A.zero'")],
    );
  }

  test_namedConstructor() async {
    await assertDiagnostics(
      r'''
void f() {
  const a = A.named(0);
}
class A {
  const A.named(int value);
  static const zero = A.named(0);
}
''',
      [lint(23, 10, correctionContains: "'A.zero'")],
    );
  }

  test_namedConstructor_explicitConst() async {
    await assertDiagnostics(
      r'''
void f() {
  const A.named(0);
}
class A {
  const A.named(int value);
  static const zero = A.named(0);
}
''',
      [lint(13, 16, correctionContains: "'A.zero'")],
    );
  }

  test_namedConstructor_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A.named(int value);
  static const zero = A.named(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

void f() {
  const p.A.named(0);
}
''',
      [lint(36, 18, correctionContains: "'p.A.zero'")],
    );
  }

  test_notConst() async {
    await assertDiagnostics(
      r'''
class C {
  final int i;
  const C(this.i) : assert(i >= 0);
  static const broken = C(-1);
}

void f() {
  C(1);
  C c = .new(1);
  c;
}
''',
      [error(diag.constEvalThrowsException, 85, 5)],
    );
  }

  test_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A(int value);
  static const zero = A(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

void f() {
  const a = p.A(0);
}
''',
      [lint(46, 6, correctionContains: "'p.A.zero'")],
    );
  }

  test_prefixed_typeAlias_generic() async {
    newFile('$testPackageLibPath/a.dart', r'''
typedef B<T> = A<T>;

class A<T> {
  const A(int value);
  static const zero = A<int>(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

void f() {
  const a = p.B<int>(0);
}
''',
      [lint(46, 11, correctionContains: "'p.B.zero'")],
    );
  }

  test_prefixed_typeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  const A(int value);
  static const zero = A<int>(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

void f() {
  const a = p.A<int>(0);
}
''',
      [lint(46, 11, correctionContains: "'p.A.zero'")],
    );
  }

  test_reconstructed_sameAsPrivateName() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!const A(1)!];
}
class A {
  const A(int value);
  // ignore: unused_field
  static const _zero = A(0);
}
''');
  }

  test_reconstructed_sameAsPublicName_explicitConst() async {
    await assertDiagnostics(
      r'''
void f() {
  const A(0);
}
class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(13, 10, correctionContains: "'A.zero'")],
    );
  }

  test_reconstructed_sameAsPublicName_implicitConst() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  const a = [!A(0)!];
}
class A {
  const A(int value);
  static const zero = A(0);
}
''');
  }

  test_typeAlias() async {
    await assertDiagnostics(
      r'''
typedef B = A;

void f() {
  const a = B(0);
}
class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(39, 4, correctionContains: "'B.zero'")],
    );
  }

  test_typeAlias_generic() async {
    await assertDiagnostics(
      r'''
typedef B<T> = A<T>;

void f() {
  const a = B<int>(0);
}
class A<T> {
  const A(int value);
  static const zero = A<int>(0);
}
''',
      [lint(45, 9, correctionContains: "'B.zero'")],
    );
  }

  test_usesNamed() async {
    await assertNoDiagnostics(r'''
void f() {
  A.zero;
}
class A {
  const A(int value);
  static const zero = A(0);
}
''');
  }
}
