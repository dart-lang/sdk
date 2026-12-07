// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidFunctionLiteralsInForeachCalls);
  });
}

@reflectiveTest
class AvoidFunctionLiteralsInForeachCalls extends LintRuleTest {
  @override
  String get lintRule => LintNames.avoid_function_literals_in_foreach_calls;

  test_expectedIdentifier() async {
    await assertDiagnostics(
      r'''
void f(dynamic iter) => iter?.forEach(...);
''',
      [
        // No lint
        error(diag.missingIdentifier, 38, 3),
      ],
    );
  }

  test_functionExpression_nullableTarget() async {
    await assertNoDiagnostics(r'''
void f(List<String>? people) {
  people?.forEach((person) => print('$person!'));
}
''');
  }

  test_functionExpression_nullAwareChain() async {
    await assertNoDiagnostics(r'''
void f(Map<String, int>? people) {
  people?.keys.forEach((person) => print('$person!'));
}
''');
  }

  test_functionExpression_targetDoesNotHaveMethodChain() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<List<String>> people) {
  people
      .first
      .[!forEach!]((person) => print('$person!'));
}
''');
  }

  test_functionExpression_targetHasCascade() async {
    await assertNoDiagnostics(r'''
void f(List<List<List<String>>> lists) {
  final lists2 = lists..first.forEach((list) {
    list.add('y');
  });
}
''');
  }

  test_functionExpression_targetHasCascadeAndNullAssert() async {
    await assertNoDiagnostics(r'''
class C {
  List<String>? items;
}

void f(C obj) {
  final result = obj..items!.forEach((s) {
    print(s);
  });
}
''');
  }

  test_functionExpression_targetHasImportPrefixedMethodChain() async {
    newFile('$testPackageLibPath/a.dart', r'''
List<int> g() => [];
''');
    await assertNoDiagnostics(r'''
import 'a.dart' as a;
void f() {
  a.g().forEach((e) => print(e));
}
''');
  }

  test_functionExpression_targetHasMethodChain() async {
    await assertNoDiagnostics(r'''
void f(List<String> people) {
  people
      .map((person) => person.toUpperCase())
      .forEach((person) => print('$person!'));
}
''');
  }

  test_functionExpression_targetHasUnqualifiedMethodChain() async {
    await assertNoDiagnostics(r'''
List<int> g() => [];
void f() {
  g().forEach((e) => print(e));
}
''');
  }

  test_functionExpression_targetInIrrelevantNestedCascade() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<List<List<String>>> lists) {
  final lists2 = lists..forEach((list) {
    list.[!forEach!]((item) {
      print(item);
    });
  });
}
''');
  }

  test_functionExpression_targetIsSuper() async {
    await assertDiagnosticsFromMarkup(r'''
abstract class A implements Iterable<int> {
  void forEach(void Function(int) action) {}
}
abstract class C extends A {
  void f() {
    super.[!forEach!]((e) => print(e));
  }
}
''');
  }

  test_functionExpressionWithBlockBody() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<String> people) {
  people.[!forEach!]((person) {
    print('$person!');
  });
}
''');
  }

  test_functionExpressionWithExpressionBody() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<String> people) {
  people.[!forEach!]((person) => print('$person!'));
}
''');
  }

  test_nonFunctionExpression() async {
    await assertNoDiagnostics(r'''
void f(List<String> people) {
  people.forEach(print);
}
''');
  }

  test_nonFunctionExpression_targetHasMethodChain() async {
    await assertNoDiagnostics(r'''
void f(List<String> people) {
  people
      .map((person) => person.toUpperCase())
      .forEach(print);
}
''');
  }
}
