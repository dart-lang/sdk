// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UnnecessaryUnawaitedTest);
  });
}

@reflectiveTest
class UnnecessaryUnawaitedTest extends LintRuleTest {
  @override
  bool get addMetaPackageDep => true;

  @override
  String get lintRule => LintNames.unnecessary_unawaited;

  test_binaryOperator_annotated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f(C c) {
  [!unawaited!](c + c);
}
class C {
  @awaitNotRequired
  Future<void> operator +(C c) => Future.value();
}
''');
  }

  test_binaryOperator_notAnnotated() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f(C c) {
  unawaited(c + c);
}
class C {
  Future<void> operator +(C c) => Future.value();
}
''');
  }

  test_dotShorthand_ok() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f() {
  unawaited(.wait([]));
}
''');
  }

  test_function_annotated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f() {
  [!unawaited!](f2());
}
@awaitNotRequired
Future<void> f2() => Future.value();
''');
  }

  test_function_notAnnotated() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f() {
  unawaited(f2());
}
Future<void> f2() => Future.value();
''');
  }

  test_getter_annotated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f(C c) {
  [!unawaited!](c.g);
}
class C {
  @awaitNotRequired
  Future<void> get g => Future.value();
}
''');
  }

  test_getter_nested_annotated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f(D d) {
  [!unawaited!](d.c.g);
}
class C {
  @awaitNotRequired
  Future<void> get g => Future.value();
}
class D {
  C get c => C();
}
''');
  }

  test_importPrefixedFunction_annotated() async {
    newFile('$testPackageLibPath/a.dart', r'''
import 'package:meta/meta.dart';
@awaitNotRequired
Future<void> f2() => Future.value();
''');
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'a.dart' as a;
void f() {
  [!unawaited!](a.f2());
}
''');
  }

  test_importPrefixedGetter_annotated() async {
    newFile('$testPackageLibPath/a.dart', r'''
import 'package:meta/meta.dart';
@awaitNotRequired
Future<void> get g => Future.value();
''');
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'a.dart' as a;
void f() {
  [!unawaited!](a.g);
}
''');
  }

  test_method_annotated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f(C c) {
  [!unawaited!](c.m());
}
class C {
  @awaitNotRequired
  Future<void> m() => Future.value();
}
''');
  }

  test_method_notAnnotated() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f(C c) {
  unawaited(c.m());
}
class C {
  Future<void> m() => Future.value();
}
''');
  }

  test_methodNamedUnawaited() async {
    await assertNoDiagnostics(r'''
import 'package:meta/meta.dart';
class C {
  void unawaited(Future<void> f) {}
}
void f(C c) {
  c.unawaited(f2());
}
@awaitNotRequired
Future<void> f2() => Future.value();
''');
  }

  test_methodNamedUnawaited_cascade() async {
    await assertNoDiagnostics(r'''
import 'package:meta/meta.dart';
class C {
  void unawaited(Future<void> f) {}
}
void f(C c) {
  c..unawaited(f2());
}
@awaitNotRequired
Future<void> f2() => Future.value();
''');
  }

  test_methodNamedUnawaited_libraryNamedDartAsync() async {
    await assertNoDiagnostics(r'''
library dart.async;

import 'package:meta/meta.dart';
class C {
  void unawaited(Future<void> f) {}
}
void f(C c) {
  c.unawaited(f2());
}
@awaitNotRequired
Future<void> f2() => Future.value();
''');
  }

  test_postfixIncrement_annotated_ok() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f(C c) {
  unawaited(c++);
}
abstract class C implements Future<void> {
  @awaitNotRequired
  C operator +(int i) => this;
}
''');
  }

  test_prefixIncrement_annotated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f(C c) {
  [!unawaited!](++c);
}
abstract class C implements Future<void> {
  @awaitNotRequired
  C operator +(int i) => this;
}
''');
  }

  test_topLevelVariable_annotated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f() {
  [!unawaited!](f2);
}
@awaitNotRequired
Future<void> f2 = Future.value();
''');
  }

  test_topLevelVariable_notAnnotated() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f() {
  unawaited(f2);
}
Future<void> f2 = Future.value();
''');
  }

  test_unaryOperator_annotated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async';
import 'package:meta/meta.dart';
void f(C c) {
  [!unawaited!](-c);
}
class C {
  @awaitNotRequired
  Future<void> operator -() => Future.value();
}
''');
  }

  test_unaryOperator_notAnnotated() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f(C c) {
  unawaited(-c);
}
class C {
  Future<void> operator -() => Future.value();
}
''');
  }

  test_unawaited_importPrefixed() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async' as async;
import 'package:meta/meta.dart';
void f() {
  async.[!unawaited!](f2());
}
@awaitNotRequired
Future<void> f2() => Future.value();
''');
  }
}
