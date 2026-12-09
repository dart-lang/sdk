// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoSelfAssignmentsTest);
  });
}

@reflectiveTest
class NoSelfAssignmentsTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.no_self_assignments;

  test_cascadeTarget() async {
    // Known false negative: the rule only compares two `Identifier`s by name;
    // the cascade section `..x` is a `PropertyAccess`, so the self assignment
    // `c..x = c.x` is not reported.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  int x = 0;
}

void f(C c) {
  c..x = c.x;
}
''');
  }

  test_classMemberAssignment() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  static String foo = "foo";
}

void main() {
  [!C.foo = C.foo!];
}
''');
  }

  test_classMemberAssignmentUnrelated() async {
    await assertNoDiagnostics(r'''
class C {
  static String foo = "foo";
}

void main() {
  String foo;
  foo = C.foo; // OK
  print(foo);
}
''');
  }

  test_fieldAssignment() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int x = 5;

  C(int x) {
    [!x = x!];
  }
}
''');
  }

  test_fieldAssignmentDifferentTargets() async {
    await assertNoDiagnostics(r'''
class C {
  String hello = 'ok';
}

void test(C one, C two) {
  one.hello = two.hello;
}
''');
  }

  test_fieldAssignmentDifferentVar() async {
    await assertNoDiagnostics(r'''
class C {
  int x = 5;

  C(int y) {
    x = y;
  }
}
''');
  }

  test_fieldAssignmentExplicit() async {
    await assertNoDiagnostics(r'''
class C {
  int x = 5;

  C(int x) {
    this.x = x;
  }
}
''');
  }

  test_fieldAssignmentExplicitSameVar() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int x = 5;

  void update(C other) {
    [!other.x = other.x!];
  }
}
''');
  }

  test_fieldAssignmentThisAndDifferentTarget() async {
    await assertNoDiagnostics(r'''
class C {
  int x = 5;

  void update(C other) {
    this.x = other.x;
  }
}
''');
  }

  test_fieldInitialization() async {
    await assertNoDiagnostics(r'''
class C {
  int x;

  C(int x) : x = x;
}
''');
  }

  test_importPrefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
int x = 0;
''');
    await assertDiagnosticsFromMarkup(r'''
import 'a.dart' as prefix;

void f() {
  [!prefix.x = prefix.x!];
}
''');
  }

  test_propertyAssignment() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int _x = 5;

  int get x => _x;

  set x(int x) {
    _x = x;
  }

  void example() {
    [!x = x!];
  }
}
''');
  }

  test_propertyOfLocal() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int x = 0;
}

void f(C c) {
  [!c.x = c.x!];
}
''');
  }

  test_propertyOfProperty() async {
    // Known false negative: the rule only compares two `Identifier`s by name;
    // `c.c.x` is a `PropertyAccess`, so this self assignment is not reported,
    // while `c.x = c.x` is.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  int x = 0;
  late C c;
}

void f(C c) {
  c.c.x = c.c.x;
}
''');
  }
}
