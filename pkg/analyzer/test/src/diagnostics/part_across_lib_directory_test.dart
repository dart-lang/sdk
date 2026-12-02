// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer_testing/utilities/utilities.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PartAcrossLibDirectoryTest);
    defineReflectiveTests(PartAcrossLibDirectoryBlazeTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class PartAcrossLibDirectoryBlazeTest extends BlazeWorkspaceResolutionTest {
  @override
  void setUp() {
    super.setUp();
    newAnalysisOptionsYamlFile(
      workspaceRootPath,
      analysisOptionsContent(experimentalFeatures: [Feature.enhanced_parts]),
    );
  }

  test_inLibrary_lib_test_fileUri() async {
    var part = getFile('$myPackageRootPath/test/part.dart');
    // The length of the URI depends on the platform.
    var uri = "'${toUriStr(part.path)}'";
    await resolveFilesWithDiagnostics({
      getFile('$myPackageRootPath/lib/my.dart'):
          '''
part $uri;
//   ${'^' * uri.length}
// [diag.partAcrossLibDirectory] The included file and the file that includes it must both be inside 'lib', or both outside of it.
''',
      part: r'''
part of 'package:dart.my/my.dart';
''',
    });
  }
}

@reflectiveTest
class PartAcrossLibDirectoryTest extends PubPackageResolutionTest {
  test_inLibrary_lib_lib() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/lib/test.dart'): r'''
part 'part.dart';
''',
      getFile('$testPackageRootPath/lib/part.dart'): r'''
part of 'test.dart';
''',
    });
  }

  /// The generated part is outside of `lib`, but has a `package:` URI.
  test_inLibrary_lib_libGenerated() async {
    newPubspecYamlFile(testPackageRootPath, 'name: test');
    newFile(
      '$testPackageRootPath/.dart_tool/build/generated/test/lib/test.g.dart',
      r'''
part of 'test.dart';
''',
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/lib/test.dart'): r'''
part 'test.g.dart';
''',
    });
  }

  test_inLibrary_lib_tool_fileUris() async {
    var part = getFile('$testPackageRootPath/tool/part.dart');
    // The length of the URI depends on the platform.
    var uri = "'${toUriStr(part.path)}'";
    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/lib/test.dart'):
          '''
part $uri;
//   ${'^' * uri.length}
// [diag.partAcrossLibDirectory] The included file and the file that includes it must both be inside 'lib', or both outside of it.
''',
      part: r'''
part of 'package:test/test.dart';
''',
    });
  }

  /// The URI of the part is relative to `package:test/test.dart`, so it is
  /// `package:test/tool/part.dart`, which does not exist.
  test_inLibrary_lib_tool_relativeUris() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/lib/test.dart'): r'''
part '../tool/part.dart';
//   ^^^^^^^^^^^^^^^^^^^
// [diag.uriDoesNotExist] Target of URI doesn't exist: 'package:test/tool/part.dart'.
''',
      getFile('$testPackageRootPath/tool/part.dart'): r'''
part of '../lib/test.dart';
''',
    });
  }

  test_inLibrary_tool_lib_fileUris() async {
    var library = getFile('$testPackageRootPath/tool/test.dart');
    await resolveFilesWithDiagnostics({
      library: r'''
part 'package:test/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partAcrossLibDirectory] The included file and the file that includes it must both be inside 'lib', or both outside of it.
''',
      getFile('$testPackageRootPath/lib/part.dart'):
          '''
part of '${toUriStr(library.path)}';
''',
    });
  }

  test_inLibrary_tool_lib_fileUris_beforeEnhancedParts() async {
    var library = getFile('$testPackageRootPath/tool/test.dart');
    await resolveFilesWithDiagnostics({
      library: r'''
// %before-language-feature: enhanced-parts
part 'package:test/part.dart';
''',
      getFile('$testPackageRootPath/lib/part.dart'):
          '''
// %before-language-feature: enhanced-parts
part of '${toUriStr(library.path)}';
''',
    });
  }

  /// The `part of` URI is relative to `package:test/part.dart`, so it is
  /// `package:test/tool/test.dart`, and not the library.
  test_inLibrary_tool_lib_relativeUris() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../lib/part.dart';
//   ^^^^^^^^^^^^^^^^^^
// [diag.partAcrossLibDirectory] The included file and the file that includes it must both be inside 'lib', or both outside of it.
''',
      getFile('$testPackageRootPath/lib/part.dart'): r'''
part of '../tool/test.dart';
''',
    });
  }

  test_inLibrary_tool_lib_relativeUris_beforeEnhancedParts() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
// %before-language-feature: enhanced-parts
part '../lib/part.dart';
//   ^^^^^^^^^^^^^^^^^^
// [diag.partOfDifferentLibrary] The part-of directive of the included file refers to 'package:test/tool/test.dart', not 'file:///home/test/tool/test.dart'.
''',
      getFile('$testPackageRootPath/lib/part.dart'): r'''
// %before-language-feature: enhanced-parts
part of '../tool/test.dart';
''',
    });
  }

  test_inLibrary_tool_test_relativeUris() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../test/part.dart';
''',
      getFile('$testPackageRootPath/test/part.dart'): r'''
part of '../tool/test.dart';
''',
    });
  }

  test_inLibrary_tool_testGenerated() async {
    newPubspecYamlFile(testPackageRootPath, 'name: test');
    newFile(
      '$testPackageRootPath/.dart_tool/build/generated/test/tool/test.g.dart',
      r'''
part of 'test.dart';
''',
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part 'test.g.dart';
''',
    });
  }

  test_inLibrary_tool_tool() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part 'part.dart';
''',
      getFile('$testPackageRootPath/tool/part.dart'): r'''
part of 'test.dart';
''',
    });
  }

  test_inPart_tool_lib_fileUris() async {
    var part = getFile('$testPackageRootPath/tool/part.dart');
    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part 'part.dart';
''',
      part: r'''
part of 'test.dart';
part 'package:test/subpart.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partAcrossLibDirectory] The included file and the file that includes it must both be inside 'lib', or both outside of it.
''',
      getFile('$testPackageRootPath/lib/subpart.dart'):
          '''
part of '${toUriStr(part.path)}';
''',
    });
  }
}
