// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidPrintTest);
  });
}

@reflectiveTest
class AvoidPrintTest extends LintRuleTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  String get lintRule => LintNames.avoid_print;

  test_commentReference() async {
    await assertNoDiagnostics(r'''
/// See also [print].
void f() {}
''');
  }

  test_directCall() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!print!]('ha');
}
''');
  }

  test_dotShorthand_staticMethodNamedPrint() async {
    await assertNoDiagnostics(r'''
class A {
  static A print(String s) => A();
}
A f() => .print('x');
''');
  }

  test_kDebugMode_and_left() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart';
void f(bool condition) {
  if (kDebugMode && condition) print('');
}
''');
  }

  test_kDebugMode_and_middle() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart';
void f(bool a, bool b) {
  if (a && kDebugMode && b) {
    print('');
  }
}
''');
  }

  test_kDebugMode_and_or() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart';
void f(bool a, bool b) {
  if (kDebugMode && (a || b)) print('');
}
''');
  }

  test_kDebugMode_and_right() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart';
void f(bool condition) {
  if (condition && kDebugMode) print('');
}
''');
  }

  test_kDebugMode_blockStatement() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart';
void f() {
  if (kDebugMode) {
    print('');
  }
}
''');
  }

  test_kDebugMode_caseClause() async {
    await assertDiagnosticsFromMarkup(r'''
import 'package:flutter/foundation.dart';
void f() {
  if (kDebugMode case false) [!print!]('');
}
''');
  }

  test_kDebugMode_elseBranch() async {
    await assertDiagnosticsFromMarkup(r'''
import 'package:flutter/foundation.dart';
void f(bool condition) {
  if (kDebugMode && condition) {
  } else {
    [!print!]('');
  }
}
''');
  }

  test_kDebugMode_negated() async {
    await assertDiagnosticsFromMarkup(r'''
import 'package:flutter/foundation.dart';
void f(bool condition) {
  if (!kDebugMode && condition) [!print!]('');
}
''');
  }

  test_kDebugMode_or() async {
    await assertDiagnosticsFromMarkup(r'''
import 'package:flutter/foundation.dart';
void f(bool condition) {
  if (kDebugMode || condition) [!print!]('');
}
''');
  }

  test_kDebugMode_parenthesized() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart';
void f(bool a, bool b) {
  if ((kDebugMode && a) && b) print('');
}
''');
  }

  test_kDebugMode_prefixed() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart' as foundation;
void f(bool condition) {
  if (foundation.kDebugMode && condition) print('');
}
''');
  }

  test_kDebugMode_sigleStatement() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart';
void f() {
  if (kDebugMode) print('');
}
''');
  }

  test_methodOfClass() async {
    await assertNoDiagnostics(r'''
class A {
  print() {}
}
void f(A a) {
  a.print();
}
''');
  }

  test_tearoff() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [1,2,3].forEach([!print!]);
}
''');
  }

  test_tearoff2() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  Future.value('hello').then([!print!]);
}
''');
  }

  test_tearoff_assigned_thenCalled() async {
    await assertNoDiagnostics(r'''
var x = print;
void f() {
  x('ha');
}
''');
  }

  test_tearoff_assigned_thenTornOff() async {
    await assertNoDiagnostics(r'''
var x = print;
void f() {
  [1,2,3].forEach(x);
}
''');
  }

  test_tearoff_named() async {
    await assertNoDiagnostics(r'''
void g({void Function(Object?)? log}) {}
void f() {
  g(log: print);
}
''');
  }
}
