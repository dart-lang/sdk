// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/dart/analysis/experiments.dart';
import 'package:analyzer_testing/package_config_file_builder.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DeprecatedLanguageVersionOverrideTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class DeprecatedLanguageVersionOverrideTest extends PubPackageResolutionTest {
  test_hasOverride_deprecated_greatest() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.19
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.19 is deprecated.
void f() {}
''');
  }

  test_hasOverride_deprecated_least() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.12
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.12 is deprecated.
void f() {}
''');
  }

  test_hasOverride_deprecated_packageNotDeprecated() async {
    writeTestPackageConfig(PackageConfigFileBuilder(), languageVersion: '3.0');
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.19
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.19 is deprecated.
void f() {}
''');
  }

  test_hasOverride_greaterThanLatest_packageDeprecated() async {
    writeTestPackageConfig(PackageConfigFileBuilder(), languageVersion: '2.19');
    var latest = ExperimentStatus.currentVersion;
    await resolveTestCodeWithDiagnostics('''
// @dart = ${latest.major}.${latest.minor + 1}
// [diag.invalidLanguageVersionOverrideGreater][column 1][length 15] The language version override can't specify a version greater than the latest known language version: ${latest.major}.${latest.minor}.
void f() {}
''');
  }

  test_hasOverride_multiple_first_deprecated() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.19
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.19 is deprecated.
// @dart = 3.0
void f() {}
''');
  }

  test_hasOverride_multiple_first_notDeprecated() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 3.0
// @dart = 2.19
void f() {}
''');
  }

  test_hasOverride_notDeprecated() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 3.0
void f() {}
''');
  }

  test_hasOverride_notDeprecated_packageDeprecated() async {
    writeTestPackageConfig(PackageConfigFileBuilder(), languageVersion: '2.19');
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 3.0
void f() {}
''');
  }

  test_hasOverride_overflow_major() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 99999999999999999999999999999999.0
void f() {}
''');
  }

  test_hasOverride_overflow_minor() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 3.99999999999999999999999999999999
void f() {}
''');
  }

  test_hasOverride_unsupported() async {
    await resolveTestCodeWithDiagnostics(r'''
// @dart = 2.9
// [diag.illegalLanguageVersionOverride][column 1][length 14] The language version must be >=2.12.0.
void f() {}
''');
  }

  test_inPart_hasOverride_deprecated() async {
    await resolveFilesWithDiagnostics({
      testFile: r'''
// @dart = 2.19
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.19 is deprecated.
part 'part.dart';
''',
      getFile('$testPackageLibPath/part.dart'): r'''
// @dart = 2.19
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.19 is deprecated.
part of 'test.dart';
''',
    });
  }

  test_inPart_hasOverride_deprecated_libraryNotDeprecated() async {
    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';
//   ^^^^^^^^^^^
// [diag.inconsistentLanguageVersionOverride] Parts must have exactly the same language version override as the library.
''',
      getFile('$testPackageLibPath/part.dart'): r'''
// @dart = 2.19
// [diag.deprecatedLanguageVersionOverride][column 1][length 15] The language version 2.19 is deprecated.
part of 'test.dart';
''',
    });
  }

  test_noOverride() async {
    await resolveTestCodeWithDiagnostics(r'''
void f() {}
''');
  }

  test_noOverride_packageDeprecated() async {
    writeTestPackageConfig(PackageConfigFileBuilder(), languageVersion: '2.19');
    await resolveTestCodeWithDiagnostics(r'''
void f() {}
''');
  }
}
