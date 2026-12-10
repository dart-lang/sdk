// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidCatchesWithoutOnClausesTest);
  });
}

@reflectiveTest
class AvoidCatchesWithoutOnClausesTest extends LintRuleTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  String get lintRule => LintNames.avoid_catches_without_on_clauses;

  test_hasOnClause() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} on Exception catch (e) {
    print(e);
  }
}
''');
  }

  test_missingOnClause() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  try {} [!catch!] (e) {}
}
''');
  }

  test_missingOnClause_nonRelevantUse() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  try {} [!catch!] (e) {
    print(e);
  }
}
''');
  }

  test_missingOnClause_rethrow() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} catch (e) {
    rethrow;
  }
}
''');
  }

  test_missingOnClause_unrelatedRethrow() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  try {} [!catch!] (e) {
    try {} on Exception catch (e) {
      print(e);
      rethrow;
    }
  }
}
''');
  }

  test_missingOnClause_unrelatedRethrow_inNestedFunction() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  try {} [!catch!] (e) {
    void g() {
      try {} on Exception catch (e) {
        print(e);
        rethrow;
      }
    }
  }
}
''');
  }

  test_missingOnClause_usedInCompleter_completeError() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f(Completer<void> completer) {
  try {} catch (e) {
    completer.completeError(e);
  }
}
''');
  }

  test_missingOnClause_usedInCompleter_completeError_cascade() async {
    await assertNoDiagnostics(r'''
import 'dart:async';

void f(Completer<int> completer) {
  try {} catch (e) {
    completer..completeError(e);
  }
}
''');
  }

  test_missingOnClause_usedInCompleter_completeError_super() async {
    await assertDiagnostics(
      r'''
import 'dart:async';

abstract class B extends Completer<int> {
  void g() {
    try {} catch (e) {
      super.completeError(e);
    }
  }
}
''',
      [
        error(diag.noGenerativeConstructorsInSuperclass, 47, 14),
        error(diag.abstractSuperMemberReference, 112, 13),
      ],
    );
  }

  test_missingOnClause_usedInFlutterError_reportError() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart';
void f() {
  try {} catch (e) {
    FlutterError.reportError(FlutterErrorDetails(exception: e));
  }
}
''');
  }

  test_missingOnClause_usedInFlutterError_reportError_cascade() async {
    await assertDiagnostics(
      r'''
import 'package:flutter/foundation.dart';

void f() {
  try {} catch (e) {
    FlutterError..reportError(FlutterErrorDetails(exception: e));
  }
}
''',
      [lint(63, 5), error(diag.undefinedInstanceMemberReadNotFound, 93, 11)],
    );
  }

  test_missingOnClause_usedInFlutterError_reportError_importPrefix() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/foundation.dart' as foundation;

void f() {
  try {} catch (e) {
    foundation.FlutterError.reportError(
      foundation.FlutterErrorDetails(exception: e),
    );
  }
}
''');
  }

  test_missingOnClause_usedInFuture_error() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} catch (e) {
    Future.error(e);
  }
}
''');
  }

  test_missingOnClause_usedInFuture_error_annotation() async {
    await assertDiagnostics(
      r'''
void f() {
  try {} catch (e) {
    @Future.error(e)
    var x = 0;
  }
}
''',
      [lint(20, 5), error(diag.constWithNonConst, 37, 15)],
    );
  }

  test_missingOnClause_usedInFuture_error_dotShorthand() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} catch (e) {
    Future<void> x = .error(e);
    x;
  }
}
''');
  }

  test_missingOnClause_usedInFuture_value_dotShorthand() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  try {} [!catch!] (e) {
    Future<Object> x = .value(e);
    x;
  }
}
''');
  }

  test_missingOnClause_usedInNeverReturningFunction() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} catch (e) {
    fail(e);
  }
}
Never fail(Object e) => throw e;
''');
  }

  test_missingOnClause_usedInNeverReturningFunction_cascade() async {
    await assertNoDiagnostics(r'''
class A {
  Never fail(Object e) => throw e;
}

void f(A a) {
  try {} catch (e) {
    a..fail(e);
  }
}
''');
  }

  test_missingOnClause_usedInNeverReturningFunction_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
Never fail(Object e) => throw e;
''');
    await assertNoDiagnostics(r'''
import 'a.dart' as a;

void f() {
  try {} catch (e) {
    a.fail(e);
  }
}
''');
  }

  test_missingOnClause_usedInNeverReturningFunction_method() async {
    await assertNoDiagnostics(r'''
class A {
  Never fail(Object e) => throw e;
}

void f(A a) {
  try {} catch (e) {
    a.fail(e);
  }
}
''');
  }

  test_missingOnClause_usedInNeverReturningFunctionExpression() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} catch (e) {
    (fail)(e);
  }
}
Never fail(Object e) => throw e;
''');
  }

  test_missingOnClause_usedInThrownAssignment() async {
    await assertDiagnostics(
      r'''
void f(Object o) {
  try {} catch (e) {
    throw e = o;
  }
}
''',
      [error(diag.assignmentToFinalLocal, 50, 1)],
    );
  }

  test_missingOnClause_usedInThrownCascadedFunctionInvocation() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} catch (e) {
    throw wrapIt(e)..add(7);
  }
}
List<Object> wrapIt(Object e) => [e];
''');
  }

  test_missingOnClause_usedInThrownExtensionCall() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} catch (e) {
    throw e();
  }
}
extension on Object {
  Object call() => this;
}
''');
  }

  test_missingOnClause_usedInThrownFunctionInvocation() async {
    await assertNoDiagnostics(r'''
void f() {
  try {} catch (e) {
    throw wrapIt(e);
  }
}
Object wrapIt(Object e) => e;
''');
  }
}
