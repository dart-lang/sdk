// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreferGenericFunctionTypeAliasesTest);
  });
}

@reflectiveTest
class PreferGenericFunctionTypeAliasesTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.prefer_generic_function_type_aliases;

  @FailingTest(
    reason: '''
    ParserErrorCode.EXTRANEOUS_MODIFIER [27, 7, Can't have modifier 'augment' here.]
    CompileTimeErrorCode.DUPLICATE_DEFINITION [48, 1, The name 'F' is already defined.]
''',
    issue: 'https://github.com/dart-lang/linter/issues/4942',
  )
  // TODO(scheglov): implement augmentation
  test_augmentedTypeAlias() async {
    newFile('$testPackageLibPath/a.dart', r'''
part 'test.dart';

typedef void F();
''');

    await assertNoDiagnostics(r'''
part of 'a.dart';

augment typedef void F();
''');
  }

  test_classicTypedef() async {
    await assertDiagnosticsFromMarkup(r'''
// @dart = 3.14
typedef void [!F!]();
''');
  }

  test_genericFunctionType() async {
    await assertNoDiagnostics(r'''
typedef F = void Function();
''');
  }

  /// https://github.com/dart-lang/linter/issues/2777
  test_undefinedFunction() async {
    await assertDiagnostics(
      r'''
typedef Cb2
''',
      [
        // No lint
        error(diag.expectedToken, 8, 3),
        error(diag.missingTypedefParameters, 12, 0),
      ],
    );
  }
}
