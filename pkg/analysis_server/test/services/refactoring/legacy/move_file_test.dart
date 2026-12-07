// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/protocol_server.dart';
import 'package:analysis_server/src/services/refactoring/legacy/refactoring.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'abstract_refactoring.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MoveFileTest);
  });
}

@reflectiveTest
class MoveFileTest extends RefactoringTest {
  @override
  late MoveFileRefactoring refactoring;

  /// Here we make `testFilePath` writable for each test case. Many test
  /// cases are testing different test locations, and choose a different test
  /// file path.
  @override
  late String testFilePath;

  Future<void> analyzeTestPackageFiles() async {
    var analysisContext = contextFor2(testFile);
    var files = analysisContext.contextRoot.analyzedFiles().toList();
    for (var path in files) {
      await analysisContext.applyPendingFileChanges();
      await analysisContext.currentSession.getResolvedUnit(path);
    }
  }

  @override
  void setUp() {
    testFilePath = convertPath('$testPackageLibPath/test.dart');
    super.setUp();
  }

  Future<void> test_file_containing_imports_exports_parts() async {
    var root = '/home/test/000/1111';
    testFilePath = convertPath('$root/test.dart');
    newFile('/absolute/uri.dart', '');
    var fileA = newFile('$root/a.dart', 'part of lib;');
    var fileB = newFile('$root/b.dart', "import 'test.dart';");
    var fileC = newFile('$root/22/c.dart', '');
    verifyNoTestUnitErrors = false;
    await resolveTestCode('''
library lib;
import 'dart:math';
import '22/c.dart';
export '333/d.dart';
part 'a.dart';
part '${toUriStr('/absolute/uri.dart')}';
''');
    await analyzeTestPackageFiles();
    // perform refactoring
    _createRefactoring('/home/test/000/1111/22/new_name.dart');
    await _assertSuccessfulRefactoring();
    assertNoFileChange(fileA.path);
    assertFileChangeResult(fileB.path, "import '22/new_name.dart';");
    assertNoFileChange(fileC.path);
    assertFileChangeResult(testFile.path, '''
library lib;
import 'dart:math';
import 'c.dart';
export '../333/d.dart';
part '../a.dart';
part '${toUriStr('/absolute/uri.dart')}';
''');
  }

  Future<void> test_file_imported_with_package_uri_down() async {
    var file = newFile('$testPackageLibPath/old_name.dart', '');
    addTestSource(r'''
import 'package:test/old_name.dart';
''');
    await analyzeTestPackageFiles();

    // Since the file being refactored isn't the test source, we resolve it
    // manually here.
    await getResolvedUnit(file);

    _createRefactoring(
      '$testPackageLibPath/222/new_name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import 'package:test/222/new_name.dart';
''');
  }

  @failingTest
  Future<void> test_file_imported_with_package_uri_lib_change() async {
    // The current testing stack does not support creating such Blaze roots
    var file = newFile('/home/test0/test1/test2/lib/111/name.dart', '');
    addTestSource(r'''
import 'package:test0.test1.test2/111/name.dart';
''');

    // Since the file being refactored isn't the test source, we resolve it
    // manually here.
    await getResolvedUnit(file);

    _createRefactoring(
      '/home/test0/test1/test3/lib/111/name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import 'package:test0.test1.test3/111/name.dart';
''');
  }

  @failingTest
  Future<void> test_file_imported_with_package_uri_lib_change_down() async {
    // The current testing stack does not support creating such Blaze roots
    var file = newFile('/home/test0/test1/test2/lib/111/name.dart', '');
    addTestSource(r'''
import 'package:test0.test1.test2/111/name.dart';
''');

    // Since the file being refactored isn't the test source, we resolve it
    // manually here.
    await getResolvedUnit(file);

    _createRefactoring(
      '/home/test0/test1/test2/test3/lib/111/name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import 'package:test0.test1.test2.test3/111/name.dart';
''');
  }

  @failingTest
  Future<void> test_file_imported_with_package_uri_lib_change_up() async {
    // The current testing stack does not support creating such Blaze roots
    var file = newFile('/home/test0/test1/test2/lib/111/name.dart', '');
    addTestSource(r'''
import 'package:test0.test1.test2/111/name.dart';
''');

    // Since the file being refactored isn't the test source, we resolve it
    // manually here.
    await getResolvedUnit(file);

    _createRefactoring(
      '/home/test0/test1/lib/111/name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import 'package:test0.test1/111/name.dart';
''');
  }

  Future<void> test_file_imported_with_package_uri_sideways() async {
    var file = newFile('$testPackageLibPath/111/old_name.dart', '');
    addTestSource(r'''
import 'package:test/111/old_name.dart';
''');
    await analyzeTestPackageFiles();

    // Since the file being refactored isn't the test source, we resolve it
    // manually here.
    await getResolvedUnit(file);

    _createRefactoring(
      '$testPackageLibPath/222/new_name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import 'package:test/222/new_name.dart';
''');
  }

  Future<void> test_file_imported_with_package_uri_up() async {
    var file = newFile('$testPackageLibPath/222/old_name.dart', '');
    addTestSource(r'''
import 'package:test/222/old_name.dart';
''');
    await analyzeTestPackageFiles();

    // Since the file being refactored isn't the test source, we resolve it
    // manually here.
    await getResolvedUnit(file);

    _createRefactoring('$testPackageLibPath/new_name.dart', oldFile: file.path);
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import 'package:test/new_name.dart';
''');
  }

  Future<void> test_file_imported_with_relative_uri_down() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
import 'test.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestCode('');

    // perform refactoring
    _createRefactoring('/home/test/000/1111/22/new_name.dart');
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(pathA, '''
import '22/new_name.dart';
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> test_file_imported_with_relative_uri_same_folder() async {
    // https://github.com/dart-lang/sdk/issues/45593
    testFilePath = convertPath('/home/test/bin/aaa.dart');
    var pathB = convertPath('/home/test/bin/bbb.dart');
    newFile(pathB, '');
    await resolveTestCode("import 'bbb.dart';");
    await analyzeTestPackageFiles();

    _createRefactoring('/home/test/bin/new_aaa.dart');
    await _assertSuccessfulRefactoring();

    assertNoFileChange(testFile.path);
    assertNoFileChange(pathB);
  }

  Future<void> test_file_imported_with_relative_uri_sideways() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/sub/folder/test.dart');
    newFile(pathA, '''
import 'sub/folder/test.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestCode('');
    // perform refactoring
    _createRefactoring('/home/test/000/new/folder/name/new_name.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
import '../new/folder/name/new_name.dart';
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> test_file_imported_with_relative_uri_up() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/22/test.dart');
    newFile(pathA, '''
import '22/test.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestCode('');
    // perform refactoring
    _createRefactoring('/home/test/000/1111/new_name.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
import 'new_name.dart';
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> test_file_moveOutOfLib() async {
    var binMainPath = convertPath('/home/test/bin/main.dart');
    newFile(binMainPath, '''
import 'package:test/test.dart';

void f() {
  var a = new Foo();
}
''');
    await resolveTestCode('''
class Foo {}
''');
    // perform refactoring
    _createRefactoring('/home/test/bin/test.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(binMainPath, '''
import 'test.dart';

void f() {
  var a = new Foo();
}
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> test_file_quotes_double() async {
    var file = newFile('$testPackageLibPath/old_name.dart', '');
    addTestSource(r'''
import "package:test/old_name.dart";
''');
    await analyzeTestPackageFiles();
    await getResolvedUnit(file);

    _createRefactoring(
      '$testPackageLibPath/222/new_name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import "package:test/222/new_name.dart";
''');
  }

  Future<void> test_file_quotes_doubleRaw() async {
    var file = newFile('$testPackageLibPath/old_name.dart', '');
    addTestSource(r'''
import r"package:test/old_name.dart";
''');
    await analyzeTestPackageFiles();
    await getResolvedUnit(file);

    _createRefactoring(
      '$testPackageLibPath/222/new_name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import r"package:test/222/new_name.dart";
''');
  }

  Future<void> test_file_quotes_raw() async {
    var file = newFile('$testPackageLibPath/old_name.dart', '');
    addTestSource(r'''
import r'package:test/old_name.dart';
''');
    await analyzeTestPackageFiles();
    await getResolvedUnit(file);

    _createRefactoring(
      '$testPackageLibPath/222/new_name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, '''
import r'package:test/222/new_name.dart';
''');
  }

  Future<void> test_file_quotes_triple() async {
    var file = newFile('$testPackageLibPath/old_name.dart', '');
    addTestSource(r"""
import '''package:test/old_name.dart''';
""");
    await analyzeTestPackageFiles();
    await getResolvedUnit(file);

    _createRefactoring(
      '$testPackageLibPath/222/new_name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, """
import '''package:test/222/new_name.dart''';
""");
  }

  Future<void> test_file_quotes_tripleRaw() async {
    var file = newFile('$testPackageLibPath/old_name.dart', '');
    addTestSource(r"""
import r'''package:test/old_name.dart''';
""");
    await analyzeTestPackageFiles();
    await getResolvedUnit(file);

    _createRefactoring(
      '$testPackageLibPath/222/new_name.dart',
      oldFile: file.path,
    );
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(testFile.path, """
import r'''package:test/222/new_name.dart''';
""");
  }

  Future<void> test_file_referenced_by_export_in_part() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    var pathB = convertPath('/home/test/000/1111/b.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part 'b.dart';
''');
    newFile(pathB, '''
part of 'a.dart';
export 'test.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestCode('');

    _createRefactoring('/home/test/000/1111/22/new_name.dart');
    await _assertSuccessfulRefactoring();

    assertNoFileChange(pathA);
    assertFileChangeResult(pathB, '''
part of 'a.dart';
export '22/new_name.dart';
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> test_file_referenced_by_import_in_part() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    var pathB = convertPath('/home/test/000/1111/b.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part 'b.dart';
''');
    newFile(pathB, '''
part of 'a.dart';
import 'test.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestCode('');

    _createRefactoring('/home/test/000/1111/22/new_name.dart');
    await _assertSuccessfulRefactoring();

    assertNoFileChange(pathA);
    assertFileChangeResult(pathB, '''
part of 'a.dart';
import '22/new_name.dart';
''');
    assertNoFileChange(testFile.path);
  }

  @failingTest
  Future<void> test_file_referenced_by_multiple_libraries() async {
    // This test fails because the search index doesn't support multiple uris for
    // a library, so only one of them is updated.
    var pathA = convertPath('/home/test/000/1111/a.dart');
    var pathB = convertPath('/home/test/000/b.dart');
    testFilePath = convertPath('/home/test/000/1111/22/test.dart');
    newFile(pathA, '''
library lib;
part '22/test.dart';
''');
    newFile(pathB, '''
library lib;
part '1111/22/test.dart';
''');
    await resolveTestCode('''
part of lib;
''');
    // perform refactoring
    _createRefactoring('/home/test/000/1111/22/new_name.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
library lib;
part '22/new_name.dart';
''');
    assertFileChangeResult(pathB, '''
library lib;
part '1111/22/new_name.dart';
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> test_file_referenced_by_part() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/22/test.dart');
    newFile(pathA, '''
part '22/test.dart';
''');
    addTestSource('''
part of '../a.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestFile();
    // perform refactoring
    _createRefactoring('/home/test/000/1111/22/new_name.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
part '22/new_name.dart';
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> test_folder_inside_project() async {
    var pathA = convertPath('/home/test/lib/old/a.dart');
    var pathB = convertPath('/home/test/lib/old/b.dart');
    var pathC = convertPath('/home/test/lib/old/nested/c.dart');
    var pathD = convertPath('/home/test/lib/old/nested/d.dart');
    testFilePath = convertPath('/home/test/lib/test.dart');
    newFile(pathA, '');
    newFile(pathB, '');
    newFile(pathC, '');
    newFile(pathD, '');
    verifyNoTestUnitErrors = false;
    await resolveTestCode('''
import 'old/a.dart';
import 'package:test/old/b.dart';
import 'old/nested/c.dart';
import 'package:test/old/nested/d.dart';
''');
    // Rename the whole 'old' folder to 'new''.
    _createRefactoring('/home/test/lib/new', oldFile: '/home/test/lib/old');
    await _assertSuccessfulRefactoring();
    assertNoFileChange(pathA);
    assertNoFileChange(pathB);
    assertFileChangeResult(testFile.path, '''
import 'new/a.dart';
import 'package:test/new/b.dart';
import 'new/nested/c.dart';
import 'package:test/new/nested/d.dart';
''');
  }

  Future<void> test_folder_outside_workspace_returns_failure() async {
    await resolveTestFile();
    _createRefactoring('/tmp-new', oldFile: '/tmp');
    // TODO(dantup): These paths should all use convertPath so they're as expected
    // on Windows.
    await _assertFailedRefactoring(
      RefactoringProblemSeverity.FATAL,
      expectedMessage:
          '${convertPath('/tmp')} does not belong to an analysis root.',
    );
  }

  Future<void> test_folder_siblingFiles() async {
    testFilePath = convertPath('/home/test/lib/old/a.dart');
    var pathB = convertPath('/home/test/lib/old/b.dart');
    newFile(pathB, '');
    await resolveTestCode('''
import 'b.dart';
''');
    // Rename the whole 'old' folder to 'new''.
    _createRefactoring('/home/test/lib/new', oldFile: '/home/test/lib/old');
    await _assertSuccessfulRefactoring();
    // No changes, because import was a relative path and both files are inside
    // the renamed folder.
    assertNoFileChange(testFile.path);
    assertNoFileChange(pathB);
  }

  Future<void> test_library_with_subpart() async {
    var pathB = convertPath('/home/test/000/1111/b.dart');
    var pathC = convertPath('/home/test/000/1111/c.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathB, '''
part of 'test.dart';
part 'c.dart';
''');
    newFile(pathC, '''
part of 'b.dart';
''');
    addTestSource('''
part 'b.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestFile();
    _createRefactoring('/home/test/000/1111/22/test.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathB, '''
part of '22/test.dart';
part 'c.dart';
''');
    assertNoFileChange(pathC);
  }

  Future<void> test_nonexistent_file_returns_failure() async {
    await resolveTestFile();
    _createRefactoring(
      convertPath('/home/test/test_missing_new.dart'),
      oldFile: convertPath('/home/test/test_missing.dart'),
    );
    await _assertFailedRefactoring(
      RefactoringProblemSeverity.FATAL,
      expectedMessage:
          '${convertPath('/home/test/test_missing.dart')} does not exist.',
    );
  }

  Future<void> test_part_containing_export() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    var pathB = convertPath('/home/test/000/1111/b.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part 'test.dart';
''');
    newFile(pathB, '');
    addTestSource('''
part of 'a.dart';
export 'b.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestFile();

    _createRefactoring('/home/test/000/1111/22/test.dart');
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(pathA, '''
part '22/test.dart';
''');
    assertNoFileChange(pathB);
    assertFileChangeResult(testFile.path, '''
part of '../a.dart';
export '../b.dart';
''');
  }

  Future<void> test_part_containing_import() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    var pathB = convertPath('/home/test/000/1111/b.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part 'test.dart';
''');
    newFile(pathB, '');
    addTestSource('''
part of 'a.dart';
import 'b.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestFile();

    _createRefactoring('/home/test/000/1111/22/test.dart');
    await _assertSuccessfulRefactoring();

    assertFileChangeResult(pathA, '''
part '22/test.dart';
''');
    assertNoFileChange(pathB);
    assertFileChangeResult(testFile.path, '''
part of '../a.dart';
import '../b.dart';
''');
  }

  Future<void> test_part_with_subpart() async {
    var pathA = convertPath('/home/test/000/1111/a.dart');
    var pathC = convertPath('/home/test/000/1111/c.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part 'test.dart';
''');
    newFile(pathC, '''
part of 'test.dart';
''');
    addTestSource('''
part of 'a.dart';
part 'c.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestFile();
    _createRefactoring('/home/test/000/1111/22/test.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
part '22/test.dart';
''');
    assertFileChangeResult(testFile.path, '''
part of '../a.dart';
part '../c.dart';
''');
    assertFileChangeResult(pathC, '''
part of '22/test.dart';
''');
  }

  @failingTest
  Future<void> test_project_folder_ancestor() {
    // For this, we need the project to not be at top level (/project) so we can
    // rename an ancestor folder.
    fail('Not yet implemented/tested');
  }

  Future<void> test_projectFolder() async {
    await resolveTestFile();
    _createRefactoring('/home/test2', oldFile: '/home/test');
    await _assertFailedRefactoring(
      RefactoringProblemSeverity.FATAL,
      expectedMessage:
          'Renaming an analysis root is not supported '
          '(${convertPath('/home/test')})',
    );
  }

  Future<void> test_renaming_part_that_uses_uri_in_part_of() async {
    // If the file is a part in a library, and the part-of directive uses a URI
    // rather than a library name, that will need updating too (if the relative
    // path to the parent changes).
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/22/test.dart');
    newFile(pathA, '''
library lib;
part '22/test.dart';
''');
    addTestSource('''
part of '../a.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestFile();
    // perform refactoring
    _createRefactoring('/home/test/000/1111/22/33/test.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
library lib;
part '22/33/test.dart';
''');
    assertFileChangeResult(testFile.path, '''
part of '../../a.dart';
''');
  }

  Future<void> test_renaming_part_that_uses_uri_in_part_of_2() async {
    // If the file is a part in a library, and the part-of directive uses a URI
    // rather than a library name, that will need updating too (if the relative
    // path to the parent changes).
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part of 'test.dart';
''');
    await resolveTestCode('''
part 'a.dart';
''');
    // perform refactoring
    _createRefactoring('/home/test/000/1111/22/test.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
part of '22/test.dart';
''');
    assertFileChangeResult(testFile.path, '''
part '../a.dart';
''');
  }

  Future<void> test_renaming_part_that_uses_uri_in_part_of_3() async {
    // If the file is a part in a library, and the part-of directive uses a URI
    // rather than a library name, that will need updating too (if the relative
    // path to the parent changes).
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part of 'test.dart';
''');
    await resolveTestCode('''
part 'a.dart';
''');
    // perform refactoring
    _createRefactoring('/home/test/000/1111/test2.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
part of 'test2.dart';
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> test_renaming_part_that_uses_uri_in_part_of_4() async {
    // If the file is a part in a library, and the part-of directive uses a URI
    // rather than a library name, that will need updating too (if the relative
    // path to the parent changes).
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part 'test.dart';
''');
    addTestSource('''
part of 'a.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestFile();
    // perform refactoring
    _createRefactoring('/home/test/000/1111/22/test.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
part '22/test.dart';
''');
    assertFileChangeResult(testFile.path, '''
part of '../a.dart';
''');
  }

  Future<void> test_renaming_part_that_uses_uri_in_part_of_5() async {
    // If the file is a part in a library, and the part-of directive uses a URI
    // rather than a library name, that will need updating too (if the relative
    // path to the parent changes).
    var pathA = convertPath('/home/test/000/1111/a.dart');
    testFilePath = convertPath('/home/test/000/1111/test.dart');
    newFile(pathA, '''
part 'test.dart';
''');
    addTestSource('''
part of 'a.dart';
''');
    await analyzeTestPackageFiles();
    await resolveTestFile();
    // perform refactoring
    _createRefactoring('/home/test/000/1111/test2.dart');
    await _assertSuccessfulRefactoring();
    assertFileChangeResult(pathA, '''
part 'test2.dart';
''');
    assertNoFileChange(testFile.path);
  }

  Future<void> _assertFailedRefactoring(
    RefactoringProblemSeverity expectedSeverity, {
    String? expectedMessage,
  }) async {
    var status = await refactoring.checkAllConditions();
    assertRefactoringStatus(
      status,
      expectedSeverity,
      expectedMessage: expectedMessage,
    );
  }

  /// Checks that all conditions are OK.
  Future<void> _assertSuccessfulRefactoring() async {
    await assertRefactoringConditionsOK();
    refactoringChange = await refactoring.createChange();
  }

  void _createRefactoring(String newFile, {String? oldFile}) {
    var refactoringWorkspace = RefactoringWorkspace([
      driverFor(testFile),
    ], searchEngine);
    // Allow passing an oldName for when we don't want to rename testSource,
    // but otherwise fall back to testSource.fullname
    oldFile = convertPath(oldFile ?? testFile.path);
    refactoring = MoveFileRefactoring(
      resourceProvider,
      refactoringWorkspace,
      oldFile,
    );
    refactoring.newFile = convertPath(newFile);
  }
}
