// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UseToAndAsIfApplicableTest);
  });
}

@reflectiveTest
class UseToAndAsIfApplicableTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.use_to_and_as_if_applicable;

  test_asOther_argumentIsThis() async {
    await assertNoDiagnostics(r'''
class B {
  A asOther() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_asX_argumentIsThis() async {
    await assertNoDiagnostics(r'''
class B {
  A asA() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_asx_argumentIsThis() async {
    await assertDiagnosticsFromMarkup(r'''
class B {
  A [!asa!]() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_asX_private_argumentIsThis() async {
    await assertNoDiagnostics(r'''
class B {
  // ignore: unused_element
  A _asA() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_asx_private_argumentIsThis() async {
    await assertDiagnosticsFromMarkup(r'''
class B {
  // ignore: unused_element
  A [!_asa!]() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_getX_argumentIsOther_extends() async {
    await assertNoDiagnostics(r'''
abstract class C {
  A getA();
}
class D extends C {
  A getA() => A.from(B());
}

class A {
  A.from(B _);
}
class B {}
''');
  }

  test_getX_argumentIsOther_implements() async {
    await assertNoDiagnostics(r'''
abstract class C {
  A getA();
}
class D implements C {
  A getA() => A.from(B());
}

class A {
  A.from(B _);
}
class B {}
''');
  }

  test_getX_argumentIsOther_superConstraint() async {
    await assertNoDiagnostics(r'''
abstract class C {
  A getA();
}
mixin D on C {
  A getA() => A.from(B());
}

class A {
  A.from(B _);
}
class B {}
''');
  }

  test_namedOtherwise_argumentIsThis() async {
    await assertDiagnosticsFromMarkup(r'''
class B {
  A [!foo!]() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_namedOtherwise_argumentIsThis_dotShorthand() async {
    await assertDiagnosticsFromMarkup(r'''
class B {
  A [!foo!]() {
    return .from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_namedOtherwise_private_argumentIsThis() async {
    await assertDiagnosticsFromMarkup(r'''
class B {
  // ignore: unused_element
  A [!_foo!]() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_namedOtherwise_private_hasParameters_argumentIsThis() async {
    await assertNoDiagnostics(r'''
class B {
  // ignore: unused_element
  A _foo(int a) {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_operator_argumentIsThis() async {
    // Known false positive: an operator cannot be renamed to start with `to`
    // or `as`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertDiagnosticsFromMarkup(r'''
class B {
  A operator [!-!]() => A.from(this);
}

class A {
  A.from(B _);
}
''');
  }

  test_setter_noParameters() async {
    // There is no lint because recovery adds a synthetic formal parameter to
    // a setter without formal parameters, so the method has one.
    await assertDiagnostics(
      r'''
class B {
  set x() => A.from(this);
}

class A {
  A.from(B _);
}
''',
      [error(diag.wrongNumberOfParametersForSetter, 16, 1)],
    );
  }

  test_toOther_argumentIsThis() async {
    await assertNoDiagnostics(r'''
class B {
  A toList() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_toX_argumentIsThis() async {
    await assertNoDiagnostics(r'''
class B {
  A toA() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_tox_argumentIsThis() async {
    await assertDiagnosticsFromMarkup(r'''
class B {
  A [!toa!]() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_toX_private_argumentIsThis() async {
    await assertNoDiagnostics(r'''
class B {
  // ignore: unused_element
  A _toA() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }

  test_tox_private_argumentIsThis() async {
    await assertDiagnosticsFromMarkup(r'''
class B {
  // ignore: unused_element
  A [!_toa!]() {
    return A.from(this);
  }
}

class A {
  A.from(B _);
}
''');
  }
}
