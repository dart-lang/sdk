// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidParenthesesInCommentReferencesTest);
  });
}

@reflectiveTest
class AvoidParenthesesInCommentReferencesTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.avoid_parentheses_in_comment_references;

  test_arguments() async {
    await assertDiagnosticsFromMarkup(r'''
/// [foo[!(a, b)!]]
void foo() {}
''');
  }

  test_class() async {
    await assertDiagnosticsFromMarkup(r'''
/// [A[!()!]]
class A {}
''');
  }

  test_empty() async {
    await assertDiagnosticsFromMarkup(r'''
/// [foo[!()!]]
void foo() {}
''');
  }

  test_linkReferenceDefinition() async {
    // TODO(scheglov): Not reported after
    // https://github.com/dart-lang/sdk/issues/65241 is fixed.
    await assertDiagnosticsFromMarkup(r'''
/// See [foo[!()!]].
///
/// [foo()]: https://dart.dev
void foo() {}
''');
  }

  test_noParentheses() async {
    await assertNoDiagnostics(r'''
/// [foo]
void foo() {}
''');
  }

  test_spaceBefore() async {
    await assertDiagnosticsFromMarkup(r'''
/// [foo  [!(a)!]]
void foo() {}
''');
  }

  test_unresolved() async {
    await assertDiagnosticsFromMarkup(r'''
/// [foo[!()!]]
void f() {}
''');
  }
}
