// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NullClosuresTest);
  });
}

@reflectiveTest
class NullClosuresTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.null_closures;

  test_annotation_ok() async {
    await assertDiagnostics(
      r'''
import 'dart:async';

@Timer(Duration.zero, null)
void f() {}
''',
      [
        error(diag.constWithNonConst, 23, 26),
        error(diag.argumentTypeNotAssignable, 44, 4),
      ],
    );
  }

  test_dotShorthand_futureNew_null() async {
    await assertDiagnostics(
      r'''
Future<int> f() => .new(null);
''',
      [error(diag.argumentTypeNotAssignable, 24, 4), lint(24, 4)],
    );
  }

  test_dotShorthand_listGenerate_null() async {
    await assertDiagnostics(
      r'''
List<int> f() => .generate(3, null);
''',
      [error(diag.argumentTypeNotAssignable, 30, 4), lint(30, 4)],
    );
  }

  test_dotShorthand_timer_null() async {
    await assertDiagnostics(
      r'''
import 'dart:async';

Timer t = .new(Duration.zero, null);
''',
      [error(diag.argumentTypeNotAssignable, 52, 4), lint(52, 4)],
    );
  }

  test_future_null() async {
    await assertDiagnostics(
      r'''
import 'dart:async';

void f() {
  Future(null);
}
''',
      [error(diag.argumentTypeNotAssignable, 42, 4), lint(42, 4)],
    );
  }

  test_futureMicrotask_null() async {
    await assertDiagnostics(
      r'''
import 'dart:async';

void f() {
  Future.microtask(null);
}
''',
      [error(diag.argumentTypeNotAssignable, 52, 4), lint(52, 4)],
    );
  }

  test_futureNew_null() async {
    await assertDiagnostics(
      r'''
void f() {
  Future.new(null);
}
''',
      [error(diag.argumentTypeNotAssignable, 24, 4), lint(24, 4)],
    );
  }

  test_futureWait_cleanUp_closure() async {
    await assertNoDiagnostics(r'''
void f() {
  Future.wait([], cleanUp: (_) => print('clean'));
}
''');
  }

  test_futureWait_cleanUp_null() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  Future.wait([], [!cleanUp: null!]);
}
''');
  }

  test_iterableFirstWhere_orElse_null() async {
    await assertDiagnosticsFromMarkup(r'''
void f(List<int> list) {
  list.firstWhere((e) => e.isEven, [!orElse: null!]);
}
''');
  }

  test_iterableSingleWhere_orElse_closure() async {
    await assertNoDiagnostics(r'''
void f(List<int?> list) {
  list.singleWhere((e) => e?.isEven ?? false, orElse: () => null);
}
''');
  }

  test_iterableSingleWhere_orElse_null() async {
    await assertDiagnosticsFromMarkup(r'''
void f(Set<int> set) {
  set.singleWhere((e) => e.isEven, [!orElse: null!]);
}
''');
  }

  test_iterableWhere_noOrElse() async {
    await assertNoDiagnostics(r'''
void f(List<int> list) {
  list.where((e) => e.isEven);
}
''');
  }

  test_listGenerate_closure() async {
    await assertNoDiagnostics(r'''
void f() {
  new List.generate(3, (_) => null);
}
''');
  }

  test_listGenerate_null() async {
    await assertDiagnostics(
      r'''
void f() {
  List.generate(3, null);
}
''',
      [error(diag.argumentTypeNotAssignable, 30, 4), lint(30, 4)],
    );
  }

  test_mapKeys() async {
    await assertNoDiagnostics(r'''
void f(Map<int, int> map) {
  map.keys;
}
''');
  }

  test_mapOtherMethod() async {
    await assertNoDiagnostics(r'''
void f(Map<int, int> map) {
  map.addAll({});
}
''');
  }

  test_mapPutIfAbsent_closure() async {
    await assertNoDiagnostics(r'''
void f(Map<int, int?> map) {
  map.putIfAbsent(7, () => null);
}
''');
  }

  test_prefixedClass_futureWait_cleanUp_null() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:async' as async;

void f() {
  async.Future.wait([], [!cleanUp: null!]);
}
''');
  }

  ///https://github.com/dart-lang/linter/issues/1414
  test_recursiveInterfaceInheritance() async {
    await assertDiagnostics(
      r'''
class A extends B {
  A(int x);
}

class B extends A {}

void test_cycle() {
  A(null);
}
''',
      [
        // No lint
        error(diag.recursiveInterfaceInheritance, 6, 1),
        error(diag.recursiveInterfaceInheritance, 41, 1),
        error(diag.argumentTypeNotAssignable, 81, 4),
      ],
    );
  }

  test_superMethod_orElse_null() async {
    await assertDiagnosticsFromMarkup(r'''
abstract class A implements Iterable<int> {
  @override
  int firstWhere(bool Function(int) test, {int Function()? orElse}) => 0;
}

abstract class B extends A {
  void f() {
    super.firstWhere((e) => e.isEven, [!orElse: null!]);
  }
}
''');
  }

  test_timer_null() async {
    await assertDiagnostics(
      r'''
import 'dart:async';

void f() {
  Timer(Duration.zero, null);
}
''',
      [error(diag.argumentTypeNotAssignable, 56, 4), lint(56, 4)],
    );
  }
}
