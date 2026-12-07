// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UnnecessaryLambdasTest);
  });
}

@reflectiveTest
class UnnecessaryLambdasTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.unnecessary_lambdas;

  test_asyncLambda() async {
    await assertNoDiagnostics(r'''
var x = [].forEach((x) async => print(x));
''');
  }

  test_constructorCall_const() async {
    await assertNoDiagnostics(r'''
class C {
  const C();
}
var x = [() => const C()];
''');
  }

  test_constructorCall_explicitNew() async {
    await assertNoDiagnostics(r'''
class C {
  C(int a);
}
var x = [].map((e) => C.new(e));
''');
  }

  test_constructorCall_imported() async {
    newFile('$testPackageLibPath/b.dart', r'''
class C {}
''');
    await assertDiagnosticsFromMarkup(r'''
import 'b.dart' as b;

var x = [[!() => b.C()!]];
''');
  }

  test_constructorCall_importedDeferred() async {
    newFile('$testPackageLibPath/b.dart', r'''
class C {}
''');
    await assertNoDiagnostics(r'''
import 'b.dart' deferred as b;

var x = [() => b.C()];
''');
  }

  test_constructorCall_multipleArgs() async {
    await assertNoDiagnostics(r'''
class C {
  C(int i, int j);
}
var x = [].map((x) => C(3, x));
''');
  }

  test_constructorCall_named() async {
    await assertNoDiagnostics(r'''
class C {
  C.named(int a);
}
var x = [].map((e) => C.named(e));
''');
  }

  test_constructorCall_noArgs() async {
    await assertDiagnosticsFromMarkup(r'''
class C {}
var x = [[!() => C()!]];
''');
  }

  test_constructorCall_noParameter_oneArg() async {
    await assertNoDiagnostics(r'''
class C {
  C(int i);
}
var x = [() => C(3)];
''');
  }

  test_constructorCall_unnamed() async {
    await assertNoDiagnostics(r'''
class C {
  C(int a);
}
var x = [].map((e) => C(e));
''');
  }

  test_constructorCall_unnamed_blockBody() async {
    await assertNoDiagnostics(r'''
class C {
  C(int a);
}
var x = [].map((e) { return C(e); });
''');
  }

  test_constructorCall_unrelatedArg() async {
    await assertNoDiagnostics(r'''
class C {
  C(int i);
}
var x = [].map((x) => C(3));
''');
  }

  test_deeplyNestedVariable() async {
    await assertNoDiagnostics(r'''
void f() {
  var x = (a, b) => foo(foo(b)).foo(a, b);
}
dynamic foo(a) => 7;
''');
  }

  test_deferredPrefix_function() async {
    await assertNoDiagnostics(r'''
import 'dart:math' deferred as m;

var x = [1].map((e) => m.sqrt(e));
''');
  }

  test_dotShorthandInvocation() async {
    await assertNoDiagnostics(r'''
class C {
  static C f(int x) => C();
}

C Function(int) g = (x) => .f(x);
''');
  }

  test_emptyLambda() async {
    await assertNoDiagnostics(r'''
var f = () {};
''');
  }

  test_functionCall_explicitTypeArg() async {
    await assertNoDiagnostics(r'''
void f<T>() {}
var x = [() => f<int>()];
''');
  }

  test_functionCall_matchingArg() async {
    await assertDiagnosticsFromMarkup(r'''
var x = [].forEach([!(x) => print(x)!]);
''');
  }

  test_functionCall_singleStatement() async {
    await assertDiagnosticsFromMarkup(r'''
final f = () {};
final l = [!() {
  f();
}!];
''');
  }

  test_functionTearoff() async {
    await assertNoDiagnostics(r'''
var x = [].forEach(print);
''');
  }

  test_importedFunction() async {
    newFile('$testPackageLibPath/b.dart', r'''
bool isB(Object o) => true;
''');
    await assertDiagnosticsFromMarkup(r'''
import 'b.dart' as b;

void f() {
  [].where([!(o) => b.isB(o)!]);
}
''');
  }

  test_importedFunction_deferred() async {
    newFile('$testPackageLibPath/b.dart', r'''
bool isB(Object o) => true;
''');
    await assertNoDiagnostics(r'''
import 'b.dart' deferred as b;

void f() {
  [].where((o) => b.isB(o));
}
''');
  }

  test_importedStatic_deferred() async {
    newFile('$testPackageLibPath/b.dart', r'''
class C {
static bool isB(Object o) => true;
}
''');
    await assertNoDiagnostics(r'''
import 'b.dart' deferred as b;

void f() {
  [].where((o) => b.C.isB(o));
}

''');
  }

  test_importedTearoff_deferred() async {
    newFile('$testPackageLibPath/b.dart', r'''
bool isB(Object o) => true;
final isB2 = isB;
''');
    await assertNoDiagnostics(r'''
import 'b.dart' deferred as b;

void f() {
  [].where((o) => b.isB2(o));
}

''');
  }

  test_importPrefix_function() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:math' as m;

var x = [1].map([!(e) => m.sqrt(e)!]);
''');
  }

  test_invalidInvocation_incompatibleParameters() async {
    await assertDiagnostics(
      r'''
void take(void Function(int, [int]) cb) {}
class A {
  UndefinedType m(int x, [String y = '']) => throw 0;
}
void f(A a) {
  take((int x, [int y = 0]) => a.m(x, y));
}
''',
      [
        error(diag.undefinedClass, 55, 13),
        error(diag.argumentTypeNotAssignable, 161, 1),
      ],
    );
  }

  test_matchingArg_dynamicParameterToOtherArg_named() async {
    await assertNoDiagnostics(r'''
var x = f(fn: (s) => count(s));
int count(String s) => s.length;
void f({int Function(dynamic)? fn}) {}
''');
  }

  @FailingTest(issue: 'https://github.com/dart-lang/linter/issues/3516')
  test_matchingArg_dynamicParameterToOtherArg_positional() async {
    await assertNoDiagnostics(r'''
var x = f((s) => count(s));
int count(String s) => s.length;
void f(int Function(dynamic)? fn) {}
''');
  }

  test_methodCallOnFinalLocal_closureParameterIsPartOfTarget() async {
    await assertNoDiagnostics(r'''
void f() {
  [].where((e) => (e + e).contains(e));
}
''');
  }

  test_methodCallOnFinalLocal_closureParameterIsTarget() async {
    await assertNoDiagnostics(r'''
void f() {
  [].where((e) => e.contains(e));
}
''');
  }

  test_methodCallOnFinalLocal_matchingArg() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  final l = [];
  [].where([!(e) => l.contains(e)!]);
}
''');
  }

  test_methodCallOnLateFinalLocal_matchingArg() async {
    await assertNoDiagnostics(r'''
void f() {
  late final List<int> l;
  if (1 == 2) l = [];
  [].where((e) => l.contains(e));
}
''');
  }

  test_methodCallOnNonFinalLocal_matchingArg() async {
    await assertNoDiagnostics(r'''
void f() {
  var l = [];
  [].where((e) => l.contains(e));
}
''');
  }

  test_methodTearoffOnFinalLocal_matchingArg() async {
    await assertNoDiagnostics(r'''
void f() {
  final l = [];
  [].where(l.contains);
}
''');
  }

  test_multipleStatements() async {
    await assertNoDiagnostics(r'''
void f() {
  [].forEach((e) {
    print(e);
    print(e);
  });
}
''');
  }

  test_nonFunctionCall() async {
    await assertNoDiagnostics(r'''
void f() {
  final l = [];
  [].where((e) => l.contains(e) || e is int);
}
''');
  }

  test_noParameter_targetIsFinalField() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  final f = 1;
  Function m() {
    return [!() {
      f.toString();
    }!];
  }
}
''');
  }

  test_noParameter_targetIsGetter() async {
    await assertNoDiagnostics(r'''
class C {
  get f => 2;

  Function m() {
    return () {
      f.toString();
    };
  }
}
''');
  }

  test_sameTypeAndName_differentRequired() async {
    await assertNoDiagnostics(r'''
void main() {
  f(({String? txt}) => foo(txt: txt));
}

void f(Future<void> Function({String? txt}) p) {}

Future<void> foo({required String? txt}) async {}
''');
  }

  test_superMethod() async {
    // Known false negative: a `super` target is not considered final, although
    // `super.g` is a valid tear-off.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  void g(int x) {}
}

class D extends C {
  void m() {
    [1].forEach((e) => super.g(e));
  }
}
''');
  }

  test_targetIsFinalParameter() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart = 3.10
void f(List<String> list) {
  list.where((final e) => ([!(a) => e.contains(a)!])(e));
}
''');
  }

  test_targetIsUntypedParameter() async {
    await assertNoDiagnostics(r'''
void main(List<String> list) {
  list.where((e) => ((a) => e.contains(a))(e));
}
''');
  }

  test_thisMethod() async {
    // Known false negative: an explicit `this` target is not considered final,
    // while implicit `this` is, so `(e) => g(e)` is reported.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  void g(int x) {}

  void m() {
    [1].forEach((e) => this.g(e));
  }
}
''');
  }
}
