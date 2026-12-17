// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../dart/resolution/node_text_expectations.dart';
import '../pubspec_test_support.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DeprecatedPackageLanguageVersionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class DeprecatedPackageLanguageVersionTest extends PubspecDiagnosticTest {
  test_caret_deprecated() {
    assertDiagnostics('''
name: sample
environment:
  sdk: ^2.19.0
//     ^^^^^^^
// [diag.deprecatedPackageLanguageVersion] The SDK constraint sets the package language version to 2.19, which is deprecated.
''');
  }

  test_caret_notDeprecated() {
    assertDiagnostics('''
name: sample
environment:
  sdk: ^3.0.0
''');
  }

  test_environment_notMap() {
    assertDiagnostics('''
name: sample
environment: 2.19.0
''');
  }

  test_exactVersion_deprecated() {
    assertDiagnostics('''
name: sample
environment:
  sdk: 2.19.0
//     ^^^^^^
// [diag.deprecatedPackageLanguageVersion] The SDK constraint sets the package language version to 2.19, which is deprecated.
''');
  }

  test_exactVersion_notDeprecated() {
    assertDiagnostics('''
name: sample
environment:
  sdk: 3.0.0
''');
  }

  test_noEnvironment() {
    assertDiagnostics('''
name: sample
''');
  }

  test_noLowerBound_any() {
    assertDiagnostics('''
name: sample
environment:
  sdk: any
//     ^^^
// [diag.deprecatedPackageLanguageVersion] The SDK constraint sets the package language version to 2.7, which is deprecated.
''');
  }

  test_noLowerBound_upperBound() {
    assertDiagnostics('''
name: sample
environment:
  sdk: <4.0.0
//     ^^^^^^
// [diag.deprecatedPackageLanguageVersion] The SDK constraint sets the package language version to 2.7, which is deprecated.
''');
  }

  test_noSdk() {
    assertDiagnostics('''
name: sample
environment:
  flutter: ^3.0.0
''');
  }

  test_range_deprecated_greatest() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=2.19.0 <4.0.0'
//     ^^^^^^^^^^^^^^^^^
// [diag.deprecatedPackageLanguageVersion] The SDK constraint sets the package language version to 2.19, which is deprecated.
''');
  }

  test_range_deprecated_least() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=2.12.0 <3.0.0'
//     ^^^^^^^^^^^^^^^^^
// [diag.deprecatedPackageLanguageVersion] The SDK constraint sets the package language version to 2.12, which is deprecated.
''');
  }

  test_range_deprecated_preRelease() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=2.19.0-0 <4.0.0'
//     ^^^^^^^^^^^^^^^^^^^
// [diag.deprecatedPackageLanguageVersion] The SDK constraint sets the package language version to 2.19, which is deprecated.
''');
  }

  test_range_deprecated_unsupported() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=2.9.0 <3.0.0'
//     ^^^^^^^^^^^^^^^^
// [diag.deprecatedPackageLanguageVersion] The SDK constraint sets the package language version to 2.9, which is deprecated.
''');
  }

  test_range_empty_lowerBoundEqualsUpperBound() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=3.0.0 <3.0.0'
''');
  }

  test_range_empty_lowerBoundGreaterThanUpperBound() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=3.5.0 <3.4.0'
''');
  }

  test_range_notDeprecated() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=3.0.0 <4.0.0'
''');
  }

  test_range_notDeprecated_preRelease() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=3.0.0-0 <4.0.0'
''');
  }

  test_sdk_invalidConstraint() {
    assertDiagnostics('''
name: sample
environment:
  sdk: '>=two'
''');
  }

  test_sdk_notString() {
    assertDiagnostics('''
name: sample
environment:
  sdk: 3
''');
  }
}
