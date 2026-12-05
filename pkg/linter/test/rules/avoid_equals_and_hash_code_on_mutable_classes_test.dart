// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidEqualsAndHashCodeOnMutableClassesTest);
  });
}

@reflectiveTest
class AvoidEqualsAndHashCodeOnMutableClassesTest extends LintRuleTest {
  @override
  bool get addMetaPackageDep => true;
  @override
  String get lintRule =>
      LintNames.avoid_equals_and_hash_code_on_mutable_classes;

  test_enums() async {
    await assertDiagnostics(
      r'''
enum E {
  e(1), f(2), g(3);
  final int key;
  const E(this.key);
  bool operator ==(Object other) => other is E && other.key == key;
  int get hashCode => key.hashCode;
}
''',
      [
        error(diag.illegalConcreteEnumMemberDeclaration, 83, 2),
        error(diag.illegalConcreteEnumMemberDeclaration, 145, 8),
        // No lint.
      ],
    );
  }

  test_immutableClass() async {
    await assertNoDiagnostics(r'''
import 'package:meta/meta.dart';

@immutable
class A {
  final String key;
  const A(this.key);
  @override
  operator ==(other) => other is A && other.key == key;
  @override
  int get hashCode => key.hashCode;
}
''');
  }

  test_immutableClass_augmented() async {
    var a = newFile('$testPackageLibPath/a.dart', r'''
part 'b.dart';

class A {}
''');

    var b = newFile('$testPackageLibPath/b.dart', r'''
part of 'a.dart';

import 'package:meta/meta.dart';

augment class A {
  @override
  int get hashCode => 0;
}

@immutable
augment class A { }
''');

    await assertNoDiagnosticsInFile(a.path);
    await assertNoDiagnosticsInFile(b.path);
  }

  test_mutableClass() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  final String key;
  const A(this.key);
  @override
  /*[0*/operator/*0]*/ ==(other) => other is A && other.key == key;
  @override
  /*[1*/int/*1]*/ get hashCode => key.hashCode;
}
''');
  }

  test_mutableClass_augmentationMethod() async {
    newFile('$testPackageLibPath/a.dart', r'''
part 'test.dart';

class A {
  @override
  int get hashCode => 0;
}
''');

    await assertNoDiagnostics(r'''
part of 'a.dart';

augment class A {
  augment int get hashCode;
}
''');
  }

  test_mutableClass_augmented() async {
    newFile('$testPackageLibPath/a.dart', r'''
part 'test.dart';

class A {}
''');

    await assertDiagnosticsFromMarkup(r'''
part of 'a.dart';

augment class A {
  @override
  [!int!] get hashCode => 0;
}
''');
  }

  test_mutableClass_hashCodeMethod() async {
    await assertDiagnostics(
      r'''
class A {
  void hashCode() {}
}
''',
      [lint(12, 4), error(diag.conflictingMethodAndField, 17, 8)],
    );
  }

  test_mutableClass_hashCodeSetter() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  [!set!] hashCode(int value) {}
}
''');
  }

  test_subtypeOfImmutableClass() async {
    await assertNoDiagnostics(r'''
import 'package:meta/meta.dart';

@immutable
class A {
  const A();
}

class B extends A {
  final String key;
  const B(this.key);
  @override
  operator ==(other) => other is B && other.key == key;
  @override
  int get hashCode => key.hashCode;
}
''');
  }
}
