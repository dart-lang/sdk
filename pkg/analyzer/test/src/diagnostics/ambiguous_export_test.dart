// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AmbiguousExportTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class AmbiguousExportTest extends PubPackageResolutionTest {
  test_library_class() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'A' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.
''');
  }

  test_library_extensions_bothExported() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
extension E on String {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
extension E on String {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'E' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.
''');
  }

  test_library_extensions_localAndExported() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
extension E on String {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';

extension E on String {}
''');
  }

  // By the specification, there should be no error.
  // See https://github.com/dart-lang/language/issues/504
  test_library_sameBasename_class_exportedVariables() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
int A = 0;
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
int A = 0;
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'A=' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.

class A {}
''');
  }

  // By the specification, there should be no error.
  // See https://github.com/dart-lang/language/issues/504
  test_library_sameBasename_finalVariable_exportedVariables() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
int foo = 0;
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
int foo = 0;
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'foo=' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.

final int foo = 0;
''');
  }

  // By the specification, there should be no error.
  // See https://github.com/dart-lang/language/issues/504
  test_library_sameBasename_getter_exportedSetters() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
set foo(int _) {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
set foo(int _) {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'foo=' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.

int get foo => 0;
''');
  }

  // By the specification, there should be no error.
  // See https://github.com/dart-lang/language/issues/504
  test_library_sameBasename_setter_exportedGetters() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
int get foo => 0;
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
int get foo => 0;
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'foo' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.

set foo(int _) {}
''');
  }

  test_library_shadowed_class() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

class A {}
''');
  }

  test_library_shadowed_class_exportedFunctions() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
void A() {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
void A() {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

class A {}
''');
  }

  test_library_shadowed_enum() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
enum A { v }
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
enum A { v }
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

enum A { v }
''');
  }

  test_library_shadowed_extension() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
extension A on String {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
extension A on String {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

extension A on String {}
''');
  }

  test_library_shadowed_extensionType() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
extension type A(int it) {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
extension type A(int it) {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

extension type A(int it) {}
''');
  }

  test_library_shadowed_function() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
void foo() {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
void foo() {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

void foo() {}
''');
  }

  test_library_shadowed_function_exportedClasses() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

void A() {}
''');
  }

  test_library_shadowed_getter() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
int get foo => 0;
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
int get foo => 0;
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

int get foo => 0;
''');
  }

  test_library_shadowed_mixin() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
mixin A {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
mixin A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

mixin A {}
''');
  }

  test_library_shadowed_otherName() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
class B {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
class A {}
class B {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'B' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.

class A {}
''');
  }

  test_library_shadowed_setter() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
set foo(int _) {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
set foo(int _) {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

set foo(int _) {}
''');
  }

  test_library_shadowed_typeAlias() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
typedef A = int;
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
typedef A = int;
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

typedef A = int;
''');
  }

  test_library_shadowed_variable() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
int foo = 0;
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
int foo = 0;
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

int foo = 0;
''');
  }

  test_library_shadowed_variable_exportedClassAndFunction() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/lib2.dart', r'''
void A() {}
''');
    await resolveTestCodeWithDiagnostics(r'''
export 'lib1.dart';
export 'lib2.dart';

int A = 0;
''');
  }

  test_part_library() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
''');

    newFile('$testPackageLibPath/lib2.dart', r'''
class A {}
''');

    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
export 'lib1.dart';
part 'b.dart';
''',
      b: r'''
part of 'a.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'A' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.
''',
    });
  }

  test_part_part() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
''');

    newFile('$testPackageLibPath/lib2.dart', r'''
class A {}
''');

    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');
    var c = getFile('$testPackageLibPath/c.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
part 'c.dart';
''',
      b: r'''
part of 'a.dart';
export 'lib1.dart';
''',
      c: r'''
part of 'a.dart';
export 'lib2.dart';
//     ^^^^^^^^^^^
// [diag.ambiguousExport] The name 'A' is defined in the libraries 'package:test/lib1.dart' and 'package:test/lib2.dart'.
''',
    });
  }

  test_part_shadowed_inLibrary() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
''');

    newFile('$testPackageLibPath/lib2.dart', r'''
class A {}
''');

    await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part1.dart';
part 'part2.dart';

class A {}
''',
      getFile('$testPackageLibPath/part1.dart'): r'''
part of 'test.dart';
export 'lib1.dart';
''',
      getFile('$testPackageLibPath/part2.dart'): r'''
part of 'test.dart';
export 'lib2.dart';
''',
    });
  }

  test_part_shadowed_inPart() async {
    newFile('$testPackageLibPath/lib1.dart', r'''
class A {}
''');

    newFile('$testPackageLibPath/lib2.dart', r'''
class A {}
''');

    await resolveFilesWithDiagnostics({
      testFile: r'''
export 'lib1.dart';
export 'lib2.dart';
part 'part.dart';
''',
      getFile('$testPackageLibPath/part.dart'): r'''
part of 'test.dart';

class A {}
''',
    });
  }
}
