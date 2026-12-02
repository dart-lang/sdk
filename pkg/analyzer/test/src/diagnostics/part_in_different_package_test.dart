// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer/src/dart/analysis/experiments.dart';
import 'package:analyzer_testing/experiments/experiments.dart';
import 'package:analyzer_testing/package_config_file_builder.dart';
import 'package:analyzer_testing/utilities/utilities.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PartInDifferentPackageBasicTest);
    defineReflectiveTests(PartInDifferentPackageBlazeTest);
    defineReflectiveTests(PartInDifferentPackagePubTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class PartInDifferentPackageBasicTest extends ContextResolutionTest {
  @override
  List<String> get collectionIncludedPaths => ['/home/test'];

  @override
  File get testFile => getFile('/home/test/test.dart');

  @override
  void setUp() {
    super.setUp();
    newAnalysisOptionsYamlFile(
      '/home',
      analysisOptionsContent(
        experimentalFeatures: experimentalFeaturesForTests,
      ),
    );
    fileForContextSelection = testFile;
  }

  test_inLibrary_different_packageConfig() async {
    packageConfigFile = newFile(
      '/packages/package_config.json',
      (PackageConfigFileBuilder()
            ..add(name: 'aaa', rootFolder: getFolder('/home/test/aaa'))
            ..add(name: 'bbb', rootFolder: getFolder('/home/test/bbb')))
          .toContent(),
    );

    var libraryFile = getFile('/home/test/aaa/tool/a.dart');
    fileForContextSelection = libraryFile;
    await resolveFilesWithDiagnostics({
      libraryFile: r'''
part '../../bbb/tool/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('/home/test/bbb/tool/part.dart'): r'''
part of '../../aaa/tool/a.dart';
''',
    });

    assertBasicWorkspaceFor(libraryFile);
  }

  test_inLibrary_same_insideIncludedFolder() async {
    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';
''',
      getFile('/home/test/part.dart'): r'''
part of 'test.dart';
''',
    });

    assertBasicWorkspaceFor(testFile);
  }

  test_inLibrary_same_outsideIncludedFolder() async {
    await resolveFilesWithDiagnostics({
      testFile: r'''
part '../part.dart';
''',
      getFile('/home/part.dart'): r'''
part of 'test/test.dart';
''',
    });

    assertBasicWorkspaceFor(testFile);
  }
}

@reflectiveTest
class PartInDifferentPackageBlazeTest extends BlazeWorkspaceResolutionTest {
  @override
  void setUp() {
    super.setUp();
    newAnalysisOptionsYamlFile(
      workspaceRootPath,
      analysisOptionsContent(
        experimentalFeatures: experimentalFeaturesForTests,
      ),
    );
  }

  test_different_nestedBuild() async {
    newFile('$myPackageLibPath/src/BUILD', '');

    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'src/part.dart';
//   ^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$myPackageLibPath/src/part.dart'): r'''
part of '../my.dart';
''',
    });
  }

  test_different_nestedBuild_packageConfig_blazeLanguageVersion() async {
    _newLanguageBzl();
    newFile('$myPackageLibPath/src/BUILD', '');
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'dart.my', rootFolder: getFolder(myPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'src/part.dart';
//   ^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$myPackageLibPath/src/part.dart'): r'''
part of '../my.dart';
''',
    });
  }

  test_different_package() async {
    newFile('$workspaceRootPath/dart/other/BUILD', '');

    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'package:dart.other/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$workspaceRootPath/dart/other/lib/part.dart'): r'''
part of 'package:dart.my/my.dart';
''',
    });
  }

  test_same_generated() async {
    newFolder('$workspaceRootPath/blaze-bin');

    newFile('$workspaceRootPath/blaze-bin/dart/my/lib/my.g.dart', r'''
part of 'my.dart';
''');

    await resolveTestCodeWithDiagnostics(r'''
part 'my.g.dart';
''');
  }

  test_same_nestedBuild_packageConfig() async {
    newFile('$myPackageLibPath/src/BUILD', '');
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'dart.my', rootFolder: getFolder(myPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'src/part.dart';
''',
      getFile('$myPackageLibPath/src/part.dart'): r'''
part of '../my.dart';
''',
    });
  }

  test_same_otherDirectory() async {
    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'src/part.dart';
''',
      getFile('$myPackageLibPath/src/part.dart'): r'''
part of '../my.dart';
''',
    });
  }

  /// Makes the workspace provide the current language version.
  void _newLanguageBzl() {
    var version = ExperimentStatus.currentVersion;
    newFile('$workspaceRootPath/dart/build_defs/bzl/language.bzl', '''
_version = "${version.major}.${version.minor}"
''');
  }

  /// Uses [config] for the context, as a build action that is given a
  /// package config file does.
  void _newPackageConfig(PackageConfigFileBuilder config) {
    packageConfigFile = newFile(
      '/packages/package_config.json',
      config.toContent(),
    );
  }
}

@reflectiveTest
class PartInDifferentPackagePubTest extends ContextResolutionTest {
  @override
  List<String> get collectionIncludedPaths => [workspaceRootPath];

  String get otherPackageRootPath => '$workspaceRootPath/other';

  @override
  File get testFile => getFile('$testPackageLibPath/test.dart');

  String get testPackageLibPath => '$testPackageRootPath/lib';

  String get testPackageRootPath => '$workspaceRootPath/test';

  String get workspaceRootPath => '/home';

  @override
  void setUp() {
    super.setUp();
    newAnalysisOptionsYamlFile(
      workspaceRootPath,
      analysisOptionsContent(
        experimentalFeatures: experimentalFeaturesForTests,
      ),
    );
  }

  test_inLibrary_different_lib() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath))
        ..add(name: 'other', rootFolder: getFolder(otherPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'package:other/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$otherPackageRootPath/lib/part.dart'): r'''
part of 'package:test/test.dart';
''',
    });
  }

  test_inLibrary_different_lib_beforeEnhancedParts() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath))
        ..add(name: 'other', rootFolder: getFolder(otherPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      testFile: r'''
// %before-language-feature: enhanced-parts
part 'package:other/part.dart';
''',
      getFile('$otherPackageRootPath/lib/part.dart'): r'''
// %before-language-feature: enhanced-parts
part of 'package:test/test.dart';
''',
    });
  }

  test_inLibrary_different_libraryInNoPackage() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      getFile('$workspaceRootPath/tool/test.dart'): r'''
part '../test/tool/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$testPackageRootPath/tool/part.dart'): r'''
part of '../../tool/test.dart';
''',
    });
  }

  test_inLibrary_different_nestedPackage() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath))
        ..add(
          name: 'inner',
          rootFolder: getFolder('$testPackageRootPath/inner'),
        ),
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../inner/tool/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$testPackageRootPath/inner/tool/part.dart'): r'''
part of '../../tool/test.dart';
''',
    });
  }

  test_inLibrary_different_partInNoPackage() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../../tool/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$workspaceRootPath/tool/part.dart'): r'''
part of '../test/tool/test.dart';
''',
    });
  }

  test_inLibrary_different_rootPackage() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: '_', rootFolder: getFolder(workspaceRootPath))
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../../tool/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$workspaceRootPath/tool/part.dart'): r'''
part of '../test/tool/test.dart';
''',
    });
  }

  test_inLibrary_different_tool() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath))
        ..add(name: 'other', rootFolder: getFolder(otherPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../../other/tool/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$otherPackageRootPath/tool/part.dart'): r'''
part of '../../test/tool/test.dart';
''',
    });
  }

  /// The part crosses both the package boundary and `lib`; the package
  /// boundary is reported.
  test_inLibrary_different_tool_lib_fileUris() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath))
        ..add(name: 'other', rootFolder: getFolder(otherPackageRootPath)),
    );

    var library = getFile('$testPackageRootPath/tool/test.dart');
    await resolveFilesWithDiagnostics({
      library: r'''
part 'package:other/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$otherPackageRootPath/lib/part.dart'):
          '''
part of '${toUriStr(library.path)}';
''',
    });
  }

  /// The part crosses both the package boundary and `lib`; the package
  /// boundary is reported. The `part of` URI is relative to
  /// `package:other/part.dart`, and cannot leave the `other` package, so it
  /// is `package:other/test/tool/test.dart`, and not the library.
  test_inLibrary_different_tool_lib_relativeUris() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath))
        ..add(name: 'other', rootFolder: getFolder(otherPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../../other/lib/part.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$otherPackageRootPath/lib/part.dart'): r'''
part of '../../test/tool/test.dart';
''',
    });
  }

  test_inLibrary_same_generated_lib() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );

    newFile(
      '$workspaceRootPath/.dart_tool/build/generated/test/lib/test.g.dart',
      r'''
part of 'test.dart';
''',
    );

    await resolveTestCodeWithDiagnostics(r'''
part 'test.g.dart';
''');
  }

  test_inLibrary_same_generated_tool() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );
    newPubspecYamlFile(testPackageRootPath, 'name: test');

    newFile(
      '$workspaceRootPath/.dart_tool/build/generated/test/tool/test.g.dart',
      r'''
part of 'test.dart';
''',
    );

    await resolveFileWithDiagnostics(
      getFile('$testPackageRootPath/tool/test.dart'),
      r'''
part 'test.g.dart';
''',
    );
  }

  test_inLibrary_same_lib() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';
''',
      getFile('$testPackageLibPath/part.dart'): r'''
part of 'test.dart';
''',
    });
  }

  test_inLibrary_same_nestedPubspec() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );

    newPubspecYamlFile('$testPackageRootPath/inner', 'name: inner');

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../inner/tool/part.dart';
''',
      getFile('$testPackageRootPath/inner/tool/part.dart'): r'''
part of '../../tool/test.dart';
''',
    });
  }

  test_inLibrary_same_tool() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part '../bin/part.dart';
''',
      getFile('$testPackageRootPath/bin/part.dart'): r'''
part of '../tool/test.dart';
''',
    });
  }

  test_inPart_different_tool() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath))
        ..add(name: 'other', rootFolder: getFolder(otherPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part 'part.dart';
''',
      getFile('$testPackageRootPath/tool/part.dart'): r'''
part of 'test.dart';
part '../../other/tool/subpart.dart';
//   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.partInDifferentPackage] The included file must be in the same package as the file that includes it.
''',
      getFile('$otherPackageRootPath/tool/subpart.dart'): r'''
part of '../../test/tool/part.dart';
''',
    });
  }

  test_inPart_same_tool() async {
    _newPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'test', rootFolder: getFolder(testPackageRootPath)),
    );

    await resolveFilesWithDiagnostics({
      getFile('$testPackageRootPath/tool/test.dart'): r'''
part 'part.dart';
''',
      getFile('$testPackageRootPath/tool/part.dart'): r'''
part of 'test.dart';
part 'subpart.dart';
''',
      getFile('$testPackageRootPath/tool/subpart.dart'): r'''
part of 'part.dart';
''',
    });
  }

  void _newPackageConfig(PackageConfigFileBuilder config) {
    newPackageConfigJsonFile(workspaceRootPath, config.toContent());
  }
}
