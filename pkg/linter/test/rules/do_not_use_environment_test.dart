// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DoNotUseEnvironmentTest);
  });
}

@reflectiveTest
class DoNotUseEnvironmentTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.do_not_use_environment;

  test_annotation() async {
    await assertDiagnosticsFromMarkup(r'''
@[!bool.fromEnvironment!]('key')
void f() {}
''');
  }

  test_annotation_hasEnvironment() async {
    await assertDiagnosticsFromMarkup(r'''
@[!bool.hasEnvironment!]('key')
void f() {}
''');
  }

  test_annotation_intFromEnvironment() async {
    await assertDiagnosticsFromMarkup(r'''
@[!int.fromEnvironment!]('key')
void f() {}
''');
  }

  test_annotation_noArguments() async {
    await assertDiagnostics(
      r'''
@bool.fromEnvironment
void f() {}
''',
      [error(diag.noAnnotationConstructorArguments, 0, 21)],
    );
  }

  test_annotation_notConstructor() async {
    await assertNoDiagnostics(r'''
@deprecated
void f() {}
''');
  }

  test_annotation_notEnvironmentType() async {
    await assertNoDiagnostics(r'''
class A {
  const factory A.fromEnvironment(String name) = A._;
  const A._(String name);
}

@A.fromEnvironment('key')
void f() {}
''');
  }

  test_annotation_notFactory() async {
    await assertNoDiagnostics(r'''
class A {
  const A.fromEnvironment(String name);
}

@A.fromEnvironment('key')
void f() {}
''');
  }

  test_annotation_prefixed() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:core' as core;

@[!core.bool.fromEnvironment!]('key')
void f() {}
''');
  }

  test_annotation_stringFromEnvironment() async {
    await assertDiagnosticsFromMarkup(r'''
@[!String.fromEnvironment!]('key')
void f() {}
''');
  }

  test_annotation_unnamedFactory() async {
    await assertNoDiagnostics(r'''
class A {
  const factory A(String name) = A._;
  const A._(String name);
}

@A('key')
void f() {}
''');
  }

  test_bool() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!bool.fromEnvironment!]('key');
}
''');
  }

  test_dotShorthand_fromEnvironment() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  bool x = .[!fromEnvironment!]('key');
}
''');
  }

  test_dotShorthand_hasEnvironment() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  bool x = .[!hasEnvironment!]('key');
}
''');
  }

  test_hasEnvironment() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!bool.hasEnvironment!]('key');
}
''');
  }

  test_int() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!int.fromEnvironment!]('key');
}
''');
  }

  test_string() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!String.fromEnvironment!]('key');
}
''');
  }
}
