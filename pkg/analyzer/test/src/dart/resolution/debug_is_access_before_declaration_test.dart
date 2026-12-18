// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/resolver/flow_analysis_visitor.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DebugIsAccessBeforeDeclarationTest);
  });
}

/// Tests of `FlowAnalysisHelper.debugIsAccessBeforeDeclaration`.
///
/// Each test resolves some code, finds a read of the local variable `y`, and
/// checks whether the helper considers the read to come before `y`'s
/// declaration. (If it wrongly returns `true` for a read of a variable that's
/// in scope, flow analysis's assertion that the variable is declared is
/// silently skipped.)
@reflectiveTest
class DebugIsAccessBeforeDeclarationTest extends PubPackageResolutionTest {
  test_false_closure_inLocalVariableInitializer() async {
    await _check(
      '''
void f() {
  var a = () {
    var y = 0;
    return y;
  };
}
''',
      'y;\n  };',
      isBeforeDeclaration: false,
    );
  }

  test_false_forElement_inLocalVariableInitializer() async {
    await _check(
      '''
void f() {
  var a = [for (var y = 0; y < 1; y++) y];
}
''',
      'y];',
      isBeforeDeclaration: false,
    );
  }

  test_false_forInElement_inForInIterable() async {
    await _check(
      '''
void f(List<int> list) {
  for (var a in [for (var y in list) y]) {}
}
''',
      'y]) {}',
      isBeforeDeclaration: false,
    );
  }

  test_false_guard() async {
    await _check(
      '''
void f(Object? o) {
  if (o case int y when y > 0) {}
}
''',
      'y > 0',
      isBeforeDeclaration: false,
    );
  }

  test_false_ifCaseElement_inLocalVariableInitializer() async {
    await _check(
      '''
void f(Object? o) {
  var a = [if (o case int y) y];
}
''',
      'y];',
      isBeforeDeclaration: false,
    );
  }

  test_false_switchExpression_inLocalVariableInitializer() async {
    await _check(
      '''
void f(Object? o) {
  var a = switch (o) { int y => y, _ => 0 };
}
''',
      'y, _',
      isBeforeDeclaration: false,
    );
  }

  test_false_switchExpression_inPatternVariableDeclaration() async {
    await _check(
      '''
void f(Object? o) {
  var (a,) = (switch (o) { int y => y, _ => 0 },);
}
''',
      'y, _',
      isBeforeDeclaration: false,
    );
  }

  test_true_beforeDeclaration() async {
    await _check(
      '''
void f() {
  y;
  var y = 0;
}
''',
      'y;',
      isBeforeDeclaration: true,
    );
  }

  test_true_closure_inPatternVariableDeclaration() async {
    await _check(
      '''
void f() {
  var (y,) = (() => y,);
}
''',
      'y,);',
      isBeforeDeclaration: true,
    );
  }

  test_true_forInLoopVariableMetadata() async {
    await _check(
      '''
class C {
  const C(Object? o);
}

void f() {
  for (@C(y) var y in [1]) {}
}
''',
      'y) var',
      isBeforeDeclaration: true,
    );
  }

  test_true_guardedPattern() async {
    await _check(
      '''
void f(Object? o) {
  if (o case [int y, == y]) {}
}
''',
      'y]',
      isBeforeDeclaration: true,
    );
  }

  test_true_patternVariableDeclaration() async {
    await _check(
      '''
void f() {
  var (y,) = (y,);
}
''',
      'y,);',
      isBeforeDeclaration: true,
    );
  }

  /// Resolves [code], finds the read of a variable at [search], and checks
  /// whether `debugIsAccessBeforeDeclaration` returns [isBeforeDeclaration].
  Future<void> _check(
    String code,
    String search, {
    required bool isBeforeDeclaration,
  }) async {
    var result = await resolveTestCode(code);
    var node = result.findNode.unqualifiedNameExpression(search);
    var resolution = node.resolution as VariableReadResolutionImpl;
    var variable = resolution.element as PromotableElementImpl;
    expect(variable.name, 'y');
    expect(
      FlowAnalysisHelper.debugIsAccessBeforeDeclaration(node, variable),
      isBeforeDeclaration,
    );
  }
}
