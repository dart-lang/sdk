// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(IllegalLanguageVersionOverrideTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class IllegalLanguageVersionOverrideTest extends PubPackageResolutionTest {
  test_hasOverride_equal() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.12
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.12 is deprecated.
void f() {}
''');
  }

  test_hasOverride_greater() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.14
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.14 is deprecated.
void f() {}
''');
  }

  test_hasOverride_less() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.9
// [diag.illegalLanguageVersionOverride][column 1][length 14] The language version must be >=2.12.0.
int a = 0;
''');
  }

  test_hasOverride_multiple_first_less() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.9
// [diag.illegalLanguageVersionOverride][column 1][length 14] The language version must be >=2.12.0.
// @dart = 3.0
void f() {}
''');
  }

  test_hasOverride_multiple_first_notLess() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 3.0
// @dart = 2.9
void f() {}
''');
  }

  test_hasPackageLanguage_less_hasOverride_greater() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.14
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.14 is deprecated.
void f() {}
''');
  }

  test_noOverride() async {
    await resolveTestCodeWithDiagnostics(r'''
void f() {}
''');
  }
}
