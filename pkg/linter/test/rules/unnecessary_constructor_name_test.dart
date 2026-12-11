// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UnnecessaryConstructorNameTest);
  });
}

@reflectiveTest
class UnnecessaryConstructorNameTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.unnecessary_constructor_name;

  test_annotation_named() async {
    await assertNoDiagnostics(r'''
class A {
  const A.named();
}

@A.named()
var x = 0;
''');
  }

  test_annotation_new() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A();
}

@A.[!new!]()
var x = 0;
''');
  }

  test_annotation_new_afterNamedConstructor() async {
    await assertDiagnostics(
      r'''
class A {
  const A.named();
}

@A.named.new()
void f() {}
''',
      [error(diag.constWithNonType, 33, 7), lint(41, 3)],
    );
  }

  test_annotation_new_noArguments() async {
    await assertDiagnostics(
      r'''
class A {
  const A();
}

@A.new
var x = 0;
''',
      [error(diag.noAnnotationConstructorArguments, 26, 6)],
    );
  }

  test_annotation_new_noArguments_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A();
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

@p.A.new
void f() {}
''',
      [error(diag.noAnnotationConstructorArguments, 23, 8)],
    );
  }

  test_annotation_new_notType() async {
    await assertDiagnostics(
      r'''
const x = 0;

@x.new()
void f() {}
''',
      [error(diag.prefixShadowedByLocalDeclaration, 15, 1)],
    );
  }

  test_annotation_new_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A();
}
''');
    await assertDiagnosticsFromMarkup(r'''
import 'a.dart' as p;

@p.A.[!new!]()
var x = 0;
''');
  }

  test_annotation_new_prefixed_unresolved() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A.named();
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

@p.A.new()
void f() {}
''',
      [error(diag.constWithUndefinedConstructor, 28, 3), lint(28, 3)],
    );
  }

  test_annotation_new_threeNames_variable() async {
    await assertDiagnostics(
      r'''
const x = 0;

@x.y.new()
void f() {}
''',
      [error(diag.prefixShadowedByLocalDeclaration, 15, 1), lint(19, 3)],
    );
  }

  test_annotation_new_typeAlias() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A();
}

typedef B = A;

@B.[!new!]()
void f() {}
''');
  }

  test_annotation_new_typeAlias_functionType() async {
    await assertDiagnostics(
      r'''
typedef F = void Function();

@F.new()
void f() {}
''',
      [error(diag.constWithNonType, 31, 1), lint(33, 3)],
    );
  }

  test_annotation_new_typeArguments() async {
    await assertDiagnosticsFromMarkup(r'''
class A<T> {
  const A();
}

@A<int>.[!new!]()
var x = 0;
''');
  }

  test_annotation_new_typeArguments_unresolved() async {
    await assertDiagnostics(
      r'''
class A<T> {
  const A.named();
}

@A<int>.new()
void f() {}
''',
      [error(diag.constWithUndefinedConstructor, 43, 3), lint(43, 3)],
    );
  }

  test_annotation_new_undefined() async {
    await assertDiagnostics(
      r'''
@Missing.new()
void f() {}
''',
      [error(diag.undefinedUnqualifiedNameReadNotFound, 1, 7)],
    );
  }

  test_annotation_new_unresolved() async {
    await assertDiagnostics(
      r'''
class A {
  const A.named();
}

@A.new()
void f() {}
''',
      [error(diag.constWithUndefinedConstructor, 35, 3), lint(35, 3)],
    );
  }

  test_annotation_notConstructor() async {
    await assertNoDiagnostics(r'''
@deprecated
var x = 0;
''');
  }

  test_annotation_unnamed() async {
    await assertNoDiagnostics(r'''
class A {
  const A();
}

@A()
var x = 0;
''');
  }

  test_constructorDeclaration_named() async {
    await assertNoDiagnostics(r'''
class A {
  A.ok();
}
''');
  }

  test_constructorDeclaration_new() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  A.[!new!]();
}
''');
  }

  test_constructorDeclaration_new_alreadyDefined() async {
    await assertDiagnostics(
      r'''
class A {
  A();
  A.new();
}
''',
      [
        error(diag.duplicateConstructorDefault, 19, 5),
        // No lint, since we're already producing a compilation error.
      ],
    );
  }

  test_constructorTearoff_new() async {
    await assertNoDiagnostics(r'''
class A {}
var makeA = A.new;
''');
  }

  test_extensionTypeDeclaration() async {
    await assertDiagnostics(
      r'''
extension type E(int i) {
  E.new(this.i);
}
''',
      [
        // No lint.
        error(diag.duplicateConstructorDefault, 28, 5),
      ],
    );
  }

  test_extensionTypeDeclaration_primaryNamed() async {
    await assertDiagnosticsFromMarkup(r'''
extension type E.a(int i) {
  E.[!new!](this.i);
}
''');
  }

  test_extensionTypeDeclaration_primaryNamedNew() async {
    await assertDiagnosticsFromMarkup(r'''
extension type E.[!new!](int i) { }
''');
  }

  test_instanceCreation_named() async {
    await assertNoDiagnostics(r'''
class A {
  A.ok();
}
var aaa = A.ok();
''');
  }

  test_instanceCreation_new() async {
    await assertDiagnosticsFromMarkup(r'''
class A {}
var a = A.[!new!]();
''');
  }

  test_instanceCreation_unnamed() async {
    await assertNoDiagnostics(r'''
class A {}
var aa = A();
''');
  }

  test_newSyntax() async {
    await assertNoDiagnostics(r'''
class A {
  new();
}
''');
  }

  test_primaryConstructorDeclaration_new() async {
    await assertDiagnosticsFromMarkup(r'''
class A.[!new!]();
''');
  }
}
