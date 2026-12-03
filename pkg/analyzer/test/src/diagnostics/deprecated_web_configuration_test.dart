// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DeprecatedWebConfigurationTest);
  });
}

@reflectiveTest
class DeprecatedWebConfigurationTest extends PubPackageResolutionTest {
  test_deprecatedConfiguration_export() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
export 'src/hw_none.dart'
    if (dart.library.html) 'src/hw_web.dart';
//      ^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:html' is deprecated and shouldn't be used as an import/export configuration.
''');
  }

  test_deprecatedConfiguration_import() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.html) 'src/hw_web.dart';
//      ^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:html' is deprecated and shouldn't be used as an import/export configuration.
''');
  }

  test_deprecatedConfiguration_import_afterExemptDirective() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.js_interop) 'src/hw_web.dart'
    if (dart.library.html) 'src/hw_web.dart'
    as a;
import 'src/hw_none.dart'
    if (dart.library.html) 'src/hw_web.dart'
//      ^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:html' is deprecated and shouldn't be used as an import/export configuration.
    as b;
''');
  }

  test_deprecatedConfiguration_import_multiple() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.html) 'src/hw_web.dart'
//      ^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:html' is deprecated and shouldn't be used as an import/export configuration.
    if (dart.library.js) 'src/hw_web.dart';
//      ^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:js' is deprecated and shouldn't be used as an import/export configuration.
''');
  }

  test_deprecatedConfiguration_import_withJsInterop_after() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.isolate) 'src/hw_io.dart'
    if (dart.library.js_util) 'src/hw_js.dart'
//      ^^^^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:js_util' is deprecated and shouldn't be used as an import/export configuration.
    if (dart.library.js_interop) 'src/hw_wasm.dart';
''');
  }

  test_deprecatedConfiguration_import_withJsInterop_false() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.js_interop == 'false') 'src/hw_none.dart'
    if (dart.library.html) 'src/hw_web.dart';
//      ^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:html' is deprecated and shouldn't be used as an import/export configuration.
''');
  }

  test_deprecatedConfiguration_import_withJsInterop_otherValue() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.js_interop == 'other') 'src/hw_none.dart'
    if (dart.library.html) 'src/hw_web.dart';
//      ^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:html' is deprecated and shouldn't be used as an import/export configuration.
''');
  }

  test_deprecatedConfiguration_import_withJsInteropUnsafe_false() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.js_interop_unsafe == 'false') 'src/hw_none.dart'
    if (dart.library.js_util) 'src/hw_web.dart';
//      ^^^^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:js_util' is deprecated and shouldn't be used as an import/export configuration.
''');
  }

  test_deprecatedConfiguration_import_withUiWeb_false() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.ui_web == 'false') 'src/hw_none.dart'
    if (dart.library.html) 'src/hw_web.dart';
//      ^^^^^^^^^^^^^^^^^
// [diag.deprecatedWebConfiguration] 'dart:html' is deprecated and shouldn't be used as an import/export configuration.
''');
  }

  test_notDeprecatedConfiguration_export_withJsInterop() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
export 'src/hw_none.dart'
    if (dart.library.js_interop) 'src/hw_web.dart'
    if (dart.library.js) 'src/hw_web.dart';
''');
  }

  test_notDeprecatedConfiguration_import() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.js_interop) 'src/hw_web.dart';
''');
  }

  test_notDeprecatedConfiguration_import_withJsInterop_before() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.js_interop) 'src/hw_web.dart'
    if (dart.library.html) 'src/hw_web.dart';
''');
  }

  test_notDeprecatedConfiguration_import_withJsInterop_true() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.js_interop == 'true') 'src/hw_web.dart'
    if (dart.library.html) 'src/hw_web.dart'
    if (dart.library.js) 'src/hw_web.dart';
''');
  }

  test_notDeprecatedConfiguration_import_withJsInteropUnsafe() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.js_interop_unsafe) 'src/hw_web.dart'
    if (dart.library.js_util) 'src/hw_web.dart';
''');
  }

  test_notDeprecatedConfiguration_import_withUiWeb() async {
    await resolveTestCodeWithDiagnostics(r'''
// ignore_for_file: uri_does_not_exist
import 'src/hw_none.dart'
    if (dart.library.ui_web) 'src/hw_web.dart'
    if (dart.library.html) 'src/hw_web.dart';
''');
  }
}
