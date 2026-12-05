// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SpecifyNonObviousLocalVariableTypesTest);
  });
}

@reflectiveTest
class SpecifyNonObviousLocalVariableTypesTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.specify_nonobvious_local_variable_types;

  test_as() async {
    await assertNoDiagnostics(r'''
f() {
  var d = 1 as num;
}
''');
  }

  test_as_dynamic() async {
    await assertNoDiagnostics(r'''
f() {
  var d = 1 as dynamic;
}
''');
  }

  test_cascade() async {
    await assertNoDiagnostics(r'''
f() {
  var a = A()..x..x..x;
}

class A {
  final x = 0;
}
''');
  }

  test_forEach_inferredList() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  for ([!var i!] in [1, 2, 'Hello'.length]) {
    print(i);
  }
}
''');
  }

  test_forEach_listWithNonObviousElement() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  int j = "Hello".length;
  for ([!var i!] in [j, 1, j + 1]) { }
}
''');
  }

  test_forEach_noDeclaredType() async {
    await assertNoDiagnostics(r'''
f() {
  for (var i in <int>[1, 2, 3]) { }
}
''');
  }

  test_forEach_nonObviousIterable() async {
    await assertNoDiagnostics(r'''
f() {
  for (int i in list) { }
}
var list = <int>[1, 2, 3];
''');
  }

  test_forEach_typedList() async {
    await assertNoDiagnostics(r'''
f() {
  for (int i in <int>[1, 2, 3]) { }
}
''');
  }

  test_genericInvocation_paramIsType() async {
    await assertDiagnosticsFromMarkup(r'''
String f() {
  [!final h = bar('')!];
  return h;
}

T bar<T>(T d) => d;
''');
  }

  test_genericInvocation_paramIsType_ok() async {
    await assertNoDiagnostics(r'''
String f() {
  String h = bar('');
  return h;
}

T bar<T>(T d) => d;
''');
  }

  test_genericInvocation_typeNeededForInference() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!var h = bar('')!];
  return h;
}

T bar<T>(dynamic d) => d;
''');
  }

  test_genericInvocation_typeNeededForInference_ok() async {
    await assertNoDiagnostics(r'''
String f() {
  String h = bar('');
  return h;
}

T bar<T>(dynamic d) => d;
''');
  }

  test_genericInvocation_typeParamProvided() async {
    await assertDiagnosticsFromMarkup(r'''
String f() {
  [!var h = bar<String>('')!];
  return h;
}

T bar<T>(dynamic d) => d;
''');
  }

  test_genericInvocation_typeParamProvided_ok() async {
    await assertNoDiagnostics(r'''
String f() {
  String h = bar<String>('');
  return h;
}

T bar<T>(dynamic d) => d;
''');
  }

  test_instanceCreation_generic() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!var a = A(1)!];
}

class A<X> {
  A(X x);
}
''');
  }

  test_instanceCreation_generic_ok1() async {
    await assertNoDiagnostics(r'''
f() {
  A<int> a = A<int>();
}

class A<X> {}
''');
  }

  test_instanceCreation_generic_ok2() async {
    await assertNoDiagnostics(r'''
f() {
  A<num> a = A<int>();
}

class A<X> {}
''');
  }

  test_instanceCreation_nonGeneric() async {
    await assertNoDiagnostics(r'''
f() {
  A a = A();
}

class A {}
''');
  }

  test_literal_bool() async {
    await assertNoDiagnostics(r'''
f() {
  bool b = true;
}
''');
  }

  test_literal_double() async {
    await assertNoDiagnostics(r'''
f() {
  double d = 1.5;
}
''');
  }

  test_literal_double_negated() async {
    await assertNoDiagnostics(r'''
f() {
  var d = -1.5;
}
''');
  }

  // The type is not obvious.
  test_literal_doubleTypedInt() async {
    await assertNoDiagnostics(r'''
f() {
  double d = 1;
}
''');
  }

  test_literal_int() async {
    await assertNoDiagnostics(r'''
f() {
  int i = 1;
}
''');
  }

  test_literal_int_negated() async {
    await assertNoDiagnostics(r'''
f() {
  var i = -1;
}
''');
  }

  // `Null` is not obvious, the inferred type is `dynamic`.
  test_literal_null() async {
    await assertNoDiagnostics(r'''
f() {
  Null nil = null;
}
''');
  }

  test_literal_string() async {
    await assertNoDiagnostics(r'''
f() {
  String s = "A string";
}
''');
  }

  test_literal_symbol() async {
    await assertNoDiagnostics(r'''
f() {
  Symbol s = #print;
}
''');
  }

  test_local_multiple() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  var /*[0*/a = 'a' + 'a'/*0]*/, /*[1*/b = 'b' * 2/*1]*/;
}
''');
  }

  test_local_multiple_ok() async {
    await assertNoDiagnostics(r'''
f() {
  String a = 'a' + 'a', b = 'b'.toString();
}
''');
  }

  test_local_no_promotion() async {
    await assertNoDiagnostics(r'''
f() {
  num local = 2;
  var x = local;
  return x;
}
''');
  }

  test_local_promotion() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  num local = 2;
  if (local is! int) return;
  [!var x = local!];
  return x;
}
''');
  }

  test_nonObviousType_constructor_rawGeneric() async {
    await assertDiagnosticsFromMarkup(r'''
class A<T> {}
void f() {
  [!var x = A()!];
  x;
}
''');
  }

  test_nonObviousType_hashCode_importPrefix() async {
    // Known false negative: any `x.hashCode` is treated as obvious by name,
    // so a top-level getter `hashCode` read through an import prefix is not
    // reported.
    // See https://github.com/dart-lang/sdk/issues/65178.
    newFile('$testPackageLibPath/a.dart', r'''
int get hashCode => 1;
''');
    await assertNoDiagnostics(r'''
import 'a.dart' as a;

void f() {
  var x = a.hashCode;
  x;
}
''');
  }

  test_nonObviousType_negativeVariable() async {
    await assertDiagnosticsFromMarkup(r'''
void f(int a) {
  [!var x = -a!];
  x;
}
''');
  }

  test_nonObviousType_recordNamedField() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!var x = (a: 1)!];
  x;
}
''');
  }

  test_nonObviousType_toString_importPrefix() async {
    // Known false negative: any `x.toString()` is treated as obvious by name,
    // so a top-level function `toString` invoked through an import prefix is
    // not reported.
    // See https://github.com/dart-lang/sdk/issues/65178.
    newFile('$testPackageLibPath/a.dart', r'''
String toString() => '';
''');
    await assertNoDiagnostics(r'''
import 'a.dart' as a;

void f() {
  var x = a.toString();
  x;
}
''');
  }

  test_obviousType_conditional() async {
    await assertNoDiagnostics(r'''
void f(bool b) {
  var x = b ? 1 : 2;
  x;
}
''');
  }

  test_obviousType_constructor_nonGeneric() async {
    await assertNoDiagnostics(r'''
class A {}
void f() {
  var x = A();
  x;
}
''');
  }

  test_obviousType_constructor_typeArguments() async {
    await assertNoDiagnostics(r'''
class A<T> {}
void f() {
  var x = A<int>();
  x;
}
''');
  }

  test_obviousType_equality() async {
    await assertNoDiagnostics(r'''
void f(int a) {
  var x = a == 1;
  x;
}
''');
  }

  test_obviousType_hashCode_receiver() async {
    await assertNoDiagnostics(r'''
void f(int a) {
  var x = a.hashCode;
  x;
}
''');
  }

  test_obviousType_inequality() async {
    await assertNoDiagnostics(r'''
void f(int a) {
  var x = a != 1;
  x;
}
''');
  }

  test_obviousType_list_ifElement() async {
    await assertNoDiagnostics(r'''
void f(bool b) {
  var x = [if (b) 1];
  x;
}
''');
  }

  test_obviousType_list_spread() async {
    await assertNoDiagnostics(r'''
void f() {
  var x = [...[1]];
  x;
}
''');
  }

  test_obviousType_map() async {
    await assertNoDiagnostics(r'''
void f() {
  var x = {1: 2};
  x;
}
''');
  }

  test_obviousType_negativeDouble() async {
    await assertNoDiagnostics(r'''
void f() {
  var x = -1.0;
  x;
}
''');
  }

  test_obviousType_negativeInt() async {
    await assertNoDiagnostics(r'''
void f() {
  var x = -1;
  x;
}
''');
  }

  test_obviousType_parameter() async {
    await assertNoDiagnostics(r'''
void f(int a) {
  var x = a;
  x;
}
''');
  }

  test_obviousType_toString_receiver() async {
    await assertNoDiagnostics(r'''
void f(int a) {
  var x = a.toString();
  x;
}
''');
  }

  test_obviousType_toString_unqualified() async {
    await assertNoDiagnostics(r'''
class A {
  void m() {
    var x = toString();
    x;
  }
}
''');
  }

  test_pattern_caseInIfStatementInSwitchBody() async {
    // Reported only because the switch statement case visitor descends into
    // the case body; see `test_pattern_ifCase` for the same `if-case` outside
    // of a switch.
    await assertDiagnosticsFromMarkup(r'''
void f(Object o) {
  switch (o) {
    case int():
      if (o case [!var a!]) {
        a;
      }
  }
}
''');
  }

  test_pattern_ifCase() async {
    // Known false negative: `if-case` statements are not visited.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
void f(Object o) {
  if (o case var a) {
    a;
  }
}
''');
  }

  test_pattern_list_destructured() async {
    await assertNoDiagnostics(r'''
f() {
  var [int a] = <int>[1];
}
''');
  }

  test_pattern_map_destructured() async {
    await assertNoDiagnostics(r'''
f() {
  var {'a': int a} = <String, int>{'a': 1};
}
''');
  }

  test_pattern_object_destructured() async {
    await assertNoDiagnostics(r'''
class A {
  int a;
  A(this.a);
}
f() {
  final A(a: int _b) = A(1);
}
''');
  }

  test_pattern_record_destructured() async {
    await assertNoDiagnostics(r'''
f(Object o) {
  switch (o) {
    case (int x, String s):
  }
}
''');
  }

  test_pattern_recordDeclaration() async {
    await assertDiagnosticsFromMarkup(r'''
void f((int, int) r) {
  var ([!a!], int b) = r;
  a + b;
}
''');
  }

  test_pattern_switchExpression() async {
    await assertDiagnosticsFromMarkup(r'''
int f(Object o) => switch (o) {
  [!var a!] => a.hashCode,
};
''');
  }

  test_pattern_switchStatement() async {
    await assertDiagnosticsFromMarkup(r'''
void f(Object o) {
  switch (o) {
    case [!var a!]:
      a;
  }
}
''');
  }

  test_switch_pattern_object() async {
    await assertNoDiagnostics(r'''
class A {
  int a;
  A(this.a);
}

f() {
  switch (A(1)) {
    case A(a: >0 && int b):
  }
}
''');
  }

  test_switch_pattern_record() async {
    await assertNoDiagnostics(r'''
f() {
  switch ((1, 2)) {
    case (int a, final int b):
  }
}
''');
  }
}
