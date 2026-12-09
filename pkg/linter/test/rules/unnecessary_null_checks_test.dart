// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UnnecessaryNullChecksTest);
  });
}

@reflectiveTest
class UnnecessaryNullChecksTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.unnecessary_null_checks;

  test_assignment_await_nullableTarget() async {
    await assertDiagnostics(
      r'''
Future<void> f(int? p, int? i, Future<int?> future) async {
  i = await future!;
}
''',
      [error(diag.unnecessaryNonNullAssertion, 78, 1)],
    );
  }

  test_assignment_nullable() async {
    await assertNoDiagnostics(r'''
void f(int? v, int? i) {
  v = i!;
}
''');
  }

  test_assignment_nullable_importPrefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
int? v;
''');
    await assertDiagnosticsFromMarkup(r'''
import 'a.dart' as prefix;
void f(int? i) {
  prefix.v = i[!!!];
}
''');
  }

  test_assignment_nullable_property() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int? v;
}
void f(C c, int? i) {
  c.v = i[!!!];
}
''');
  }

  test_assignment_nullable_self() async {
    await assertNoDiagnostics(r'''
void f(int? v) {
  int? v;
  v = v!;
}
''');
  }

  test_assignment_nullable_self_importPrefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
int? v;
''');
    await assertNoDiagnostics(r'''
import 'a.dart' as prefix;
void f() {
  prefix.v = prefix.v!;
}
''');
  }

  test_assignment_nullable_self_property() async {
    await assertNoDiagnostics(r'''
class C {
  int? v;
}
void f(C c) {
  c.v = c.v!;
}
''');
  }

  test_assignment_nullable_self_staticProperty() async {
    await assertNoDiagnostics(r'''
class C {
  static int? v;
}
void f() {
  C.v = C.v!;
}
''');
  }

  test_assignment_nullable_staticProperty() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  static int? v;
}
void f(int? i) {
  C.v = i[!!!];
}
''');
  }

  test_assignment_nullableTarget() async {
    await assertDiagnosticsFromMarkup(r'''
int? j = i[!!!];
int? i;
''');
  }

  test_assignment_nullableTarget_parenthesized() async {
    await assertDiagnosticsFromMarkup(r'''
int? j2 = (i[!!!]);
int? i;
''');
  }

  test_binaryOperator_argument() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  operator +(int? p) => A() + p[!!!];
}
''');
  }

  test_completerComplete() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f(int? i) => Completer<int>().complete(i!);
''');
  }

  test_completerComplete_cascade() async {
    await assertNoDiagnostics(r'''
import 'dart:async';
void f(int? i) => Completer<int>()..complete(i!);
''');
  }

  test_compoundAssignment_promotedToNonNullable() async {
    await assertNoDiagnostics(r'''
void f(int? v, int? p) {
  v ??= 1;
  v += p!;
}
''');
  }

  test_constructorArgument_dotShorthand() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  A.value(int? p);
}

A f(int? i) => .value(i[!!!]);
''');
  }

  test_constructorCall_optionalPositionalArgument() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  A([int? p]);
}
void f(int? i) => A(i[!!!]);
''');
  }

  test_functionCall_namedArgument() async {
    await assertDiagnosticsFromMarkup(r'''
void f({int? p, int? i}) => f(p: i[!!!]);
''');
  }

  test_functionCall_positionalArgument() async {
    await assertDiagnosticsFromMarkup(r'''
int? i;
void f(int? p) => f(i[!!!]);
''');
  }

  test_functionCall_positionalArgument_parenthesized() async {
    await assertDiagnosticsFromMarkup(r'''
int? i;
void f(int? p) => f((i[!!!]));
''');
  }

  test_futureValue() async {
    await assertNoDiagnostics(r'''
void f(int? i) => Future<int>.value(i!);
''');
  }

  test_futureValue_dotShorthand() async {
    await assertNoDiagnostics(r'''
Future<int> f(int? i) => .value(i!);
''');
  }

  test_listPattern() async {
    await assertDiagnosticsFromMarkup(r'''
void f(int? a, int? b) {
  [b[!!!], ] = [a, ];
}
''');
  }

  test_nullableAssignment_nullable() async {
    await assertNoDiagnostics(r'''
void f(int? v, int? p) {
  v ??= p!;
}
''');
  }

  /// Regression test for https://github.com/dart-lang/sdk/issues/59407.
  /// In a declaration context, `!` determines the static type of the bound
  /// variable (e.g., `int` instead of `int?`), so it should not be flagged.
  test_nullAssertPattern_inDeclaration_objectPattern() async {
    await assertNoDiagnostics(r'''
class X {
  const X(this.number);
  final int? number;
}
void f(X x) {
  final (X(number: n!)) = x;
  print(n);
}
''');
  }

  /// A `!` in a for-each pattern declaration also determines bound types.
  test_nullAssertPattern_inForEach_objectPattern() async {
    await assertNoDiagnostics(r'''
class X {
  const X(this.number);
  final int? number;
}
void f(List<X> list) {
  for (final X(number: n!) in list) {
    print(n);
  }
}
''');
  }

  /// A `!` in a switch case (GuardedPattern) also determines bound types.
  test_nullAssertPattern_inSwitchCase_objectPattern() async {
    await assertNoDiagnostics(r'''
class X {
  const X(this.number);
  final int? number;
}
void f(X x) {
  if (x case X(number: final n!)) {
    print(n);
  }
}
''');
  }

  test_recordPattern() async {
    await assertDiagnosticsFromMarkup(r'''
void f(int? a, int? b) {
  (b[!!!], ) = (a, );
}
''');
  }

  test_return_closure_nullable() async {
    // Known false negative: the expected type is the closure's inferred return
    // type, which is `int` because of the `!` itself, not the context type
    // `int?`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
void f(int? i) {
  int? Function() g = () {
    return i!;
  };
  g();
}
''');
  }

  test_return_function_dynamic() async {
    // TODO(srawlins): Why does a dynamic-returning function result in a
    // diagnostic, but a dynamic-returning method does not?
    await assertDiagnosticsFromMarkup(r'''
dynamic f(int? p) {
  return p[!!!];
}
''');
  }

  test_return_list_nonNullable() async {
    await assertNoDiagnostics(r'''
List<int> f7ok(int? p) => [p!];
''');
  }

  test_return_list_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
List<int?> f7(int? p) => [p[!!/**/!]];
''');
  }

  test_return_localFunction_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
void f(int? i) {
  int? g() {
    return i[!!!];
  }
  g();
}
''');
  }

  test_return_mapKey_nonNullable() async {
    await assertNoDiagnostics(r'''
Map<int, String> f(int? p) => {p!: ''};
''');
  }

  test_return_mapKey_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
Map<int?, String> f(int? p) => {p[!!!]: ''};
''');
  }

  test_return_mapValue_forElement_nonNullable() async {
    await assertNoDiagnostics(r'''
Map<String, int> f(int? p) => {for (var a in <int>[]) '': p!};
''');
  }

  test_return_mapValue_forElement_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
Map<String, int?> f(int? p) => {for (var a in <int>[]) '': p[!!!]};
''');
  }

  test_return_mapValue_ifElement_nonNullable() async {
    await assertNoDiagnostics(r'''
Map<String, int> f(int? p) => {if (1 != 0) '': p!}; // OK
''');
  }

  test_return_mapValue_ifElement_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
Map<String, int?> f(int? p) => {if (1 != 0) '': p[!!!]};
''');
  }

  test_return_mapValue_ifElementNested_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
Map<String, int?> f(int? p) => {if (1 != 0) if (1 != 0) '': p[!!!]};
''');
  }

  test_return_mapValue_nonNullable() async {
    await assertNoDiagnostics(r'''
Map<String, int> f(int? p) => {'': p!};
''');
  }

  test_return_mapValue_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
Map<String, int?> f(int? p) => {'': p[!!!]};
''');
  }

  test_return_method_dynamic() async {
    await assertNoDiagnostics(r'''
class A {
  dynamic f(int? p) {
    return p!;
  }
}
''');
  }

  test_return_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
int? f(int? i) { return i[!!!]; }
''');
  }

  test_return_set_nonNullable() async {
    await assertNoDiagnostics(r'''
Set<int> f(int? p) => {p!};
''');
  }

  test_return_set_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
Set<int?> f(int? p) => {p[!!!]};
''');
  }

  test_return_topLevelGetter_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
int? i;
int? get g {
  return i[!!!];
}
''');
  }

  test_returnAsync_dynamic() async {
    await assertNoDiagnostics(r'''
dynamic f(int? p) async => p!;
''');
  }

  test_returnAsync_futureOfNonNullable() async {
    await assertNoDiagnostics(r'''
Future<int> f15ok(int? p) async => p!;
''');
  }

  test_returnAsync_futureOfNonNullable_await() async {
    await assertNoDiagnostics(r'''
Future<int> f(int? p) async => await p!;
''');
  }

  test_returnAsync_futureOfNonNullable_typedef() async {
    await assertNoDiagnostics(r'''
typedef F = Future<int>;
F f(int? p) async => p!;
''');
  }

  test_returnAsync_futureOfNullable() async {
    await assertDiagnosticsFromMarkup(r'''
Future<int?> f(int? p) async => p[!!!];
''');
  }

  test_returnAsync_futureOfNullable_await() async {
    await assertDiagnosticsFromMarkup(r'''
Future<int?> f(int? p) async => await p[!!!];
''');
  }

  test_returnAsync_futureOfNullable_typedef() async {
    await assertDiagnosticsFromMarkup(r'''
typedef F = Future<int?>;
F f(int? p) async => p[!!!];
''');
  }

  test_returnExpressionBody_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
int? f(int? i) => i[!!!];
''');
  }

  test_undefinedFunction() async {
    await assertDiagnostics(
      r'''
f6(int? p) {
  return B() + p!; // OK
}
''',
      [
        // No lint
        error(diag.undefinedUnqualifiedNameReadNotFound, 22, 1),
      ],
    );
  }

  test_variableDeclaration_field_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
int? i;
class C {
  int? f = i[!!!];
}
''');
  }

  test_variableDeclaration_local_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
void f(int? i) {
  int? v = i[!!!];
  v;
}
''');
  }

  test_variableDeclaration_topLevel_nullable() async {
    await assertDiagnosticsFromMarkup(r'''
int? i;
int? v = i[!!!];
''');
  }

  test_yieldAsyncStar_streamOfNonNullable() async {
    await assertNoDiagnostics(r'''
Stream<int> f13ok(int? p) async* {yield p!;}
''');
  }

  test_yieldAsyncStar_streamOfNullable() async {
    await assertDiagnosticsFromMarkup(r'''
Stream<int?> f(int? p) async* {yield p[!!!];}
''');
  }

  test_yieldSyncStar_iterableOfNonNullable() async {
    await assertNoDiagnostics(r'''
Iterable<int> f(int? p) sync* {yield p!;}
''');
  }

  test_yieldSyncStar_iterableOfNullable() async {
    await assertDiagnosticsFromMarkup(r'''
Iterable<int?> f(int? p) sync* {yield p[!!!];}
''');
  }
}
