// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ImportLibraryPrefixPriorityTest);
    defineReflectiveTests(ImportLibraryPrefixTest);
  });
}

@reflectiveTest
class ImportLibraryPrefixPriorityTest extends FixPriorityTest {
  @override
  bool get addFlutterPackageDep => true;

  Future<void> test_dartUi() async {
    await resolveTestCode('''
import 'dart:ui' as ui;

void f(Size size) {}
''');
    await assertFixPriorityOrder([
      DartFixKind.importLibraryPrefix,
      DartFixKind.importLibrarySdk,
      DartFixKind.importLibrarySdkShow,
    ]);
  }
}

@reflectiveTest
class ImportLibraryPrefixTest extends FixProcessorForBuiltInDiagnosticTest {
  @override
  FixKind get kind => DartFixKind.importLibraryPrefix;

  Future<void> test_annotation_constructor() async {
    newFile('$testPackageLibPath/a.dart', '''
class MyAnnotation {
  const MyAnnotation();
}
''');
    await resolveTestCode('''
import 'a.dart' as a;
@other.MyAnnotation()
void f() {}
''');
    await assertHasFix('''
import 'a.dart' as a;
@a.MyAnnotation()
void f() {}
''');
  }

  Future<void> test_annotation_variable() async {
    newFile('$testPackageLibPath/a.dart', '''
const myAnnotation = 42;
''');
    await resolveTestCode('''
import 'a.dart' as a;
@other.myAnnotation
void f() {}
''');
    await assertHasFix('''
import 'a.dart' as a;
@a.myAnnotation
void f() {}
''');
  }

  Future<void> test_double_with_showCombinator() async {
    newFile('$testPackageLibPath/lib1.dart', '''
class A {}
class B {}
''');
    newFile('$testPackageLibPath/lib2.dart', '''
class C {}
''');
    await resolveTestCode(r'''
import 'lib1.dart' as lib show A;
import 'lib2.dart' as lib show C;
void f(lib.C c) {
  lib.A? a;
  B b;
  print('$a $b');
}
''');
    await assertHasFix(r'''
import 'lib1.dart' as lib show A, B;
import 'lib2.dart' as lib show C;
void f(lib.C c) {
  lib.A? a;
  lib.B b;
  print('$a $b');
}
''');
  }

  Future<void> test_prefixed_invocation() async {
    newFile('$testPackageLibPath/lib.dart', '''
int fn(int a) => a;
''');
    await resolveTestCode('''
import 'lib.dart' as lib;

void f() {
  other.fn();
}
''');
    await assertHasFix('''
import 'lib.dart' as lib;

void f() {
  lib.fn();
}
''');
  }

  Future<void> test_with_hideCombinator() async {
    newFile('$testPackageLibPath/lib.dart', '''
class A {}
class B {}
''');
    await resolveTestCode(r'''
import 'lib.dart' as lib hide A;
void f() {
  lib.A? a;
  lib.B b;
  print('$a $b');
}
''');
    await assertHasFix(
      r'''
import 'lib.dart' as lib;
void f() {
  lib.A? a;
  lib.B b;
  print('$a $b');
}
''',
      filter: (error) {
        return error.diagnosticCode == diag.undefinedClass;
      },
    );
  }

  Future<void> test_with_hideCombinator_differentPrefix() async {
    newFile('$testPackageLibPath/lib.dart', '''
class A {}
class B {}
''');
    await resolveTestCode(r'''
import 'lib.dart' as lib hide A;
void f() {
  lib2.A? a;
  lib.B b;
  print('$a $b');
}
''');
    await assertHasFix(
      r'''
import 'lib.dart' as lib;
void f() {
  lib.A? a;
  lib.B b;
  print('$a $b');
}
''',
      filter: (error) {
        return error.diagnosticCode == diag.undefinedClass;
      },
    );
  }

  Future<void> test_with_showCombinator() async {
    newFile('$testPackageLibPath/lib.dart', '''
class A {}
class B {}
''');
    await resolveTestCode(r'''
import 'lib.dart' as lib show A;
void f() {
  lib.A? a;
  B b;
  print('$a $b');
}
''');
    await assertHasFix(r'''
import 'lib.dart' as lib show A, B;
void f() {
  lib.A? a;
  lib.B b;
  print('$a $b');
}
''');
  }

  Future<void> test_with_showCombinator_differentPrefix() async {
    newFile('$testPackageLibPath/lib.dart', '''
class A {}
class B {}
''');
    await resolveTestCode(r'''
import 'lib.dart' as lib show A;
void f() {
  lib.A? a;
  lib2.B b;
  print('$a $b');
}
''');
    await assertHasFix(r'''
import 'lib.dart' as lib show A, B;
void f() {
  lib.A? a;
  lib.B b;
  print('$a $b');
}
''');
  }

  Future<void> test_withAnnotation() async {
    newFile('$testPackageLibPath/a.dart', '''
class MyAnnotation {
  const MyAnnotation();
}
''');
    await resolveTestCode('''
// ignore: unused_import
import 'a.dart' as prefix;

@MyAnnotation()
class B {}
''');
    await assertHasFix('''
// ignore: unused_import
import 'a.dart' as prefix;

@prefix.MyAnnotation()
class B {}
''');
  }

  Future<void> test_withClass() async {
    await resolveTestCode('''
import 'dart:collection' as prefix;

void f(prefix.HashMap a, HashMap b) {}
''');
    await assertHasFix('''
import 'dart:collection' as prefix;

void f(prefix.HashMap a, prefix.HashMap b) {}
''');
  }

  Future<void> test_withClass_importInLibrary() async {
    newFile('$testPackageLibPath/main.dart', '''
import 'dart:collection' as prefix;
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
void f(prefix.HashMap a, HashMap b) {}
''');
    await assertHasFix('''
part of 'main.dart';
void f(prefix.HashMap a, prefix.HashMap b) {}
''');
  }

  Future<void> test_withClass_prefixShadowedInPart() async {
    newFile('$testPackageLibPath/main.dart', '''
import 'dart:collection' as prefix;
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:async' deferred as prefix;
void f(HashMap b) {}
''');
    await assertNoFix();
  }

  Future<void> test_withExtension() async {
    newFile('$testPackageLibPath/a.dart', '''
extension E on int {
  static int foo() => 0;
}
''');
    await resolveTestCode('''
import 'a.dart' as prefix;

void f() {
  prefix.E.foo();
  E.foo();
}
''');
    await assertHasFix('''
import 'a.dart' as prefix;

void f() {
  prefix.E.foo();
  prefix.E.foo();
}
''');
  }

  Future<void> test_withExtensionType() async {
    newFile('$testPackageLibPath/a.dart', '''
extension type ET(int it) {}
''');
    await resolveTestCode('''
import 'a.dart' as prefix;

void f() {
  prefix.ET(7);
  ET(7);
}
''');
    await assertHasFix('''
import 'a.dart' as prefix;

void f() {
  prefix.ET(7);
  prefix.ET(7);
}
''');
  }

  Future<void> test_withTopLevelVariable() async {
    await resolveTestCode('''
import 'dart:math' as prefix;

void f() {
  prefix.e;
  pi;
}
''');
    await assertHasFix('''
import 'dart:math' as prefix;

void f() {
  prefix.e;
  prefix.pi;
}
''');
  }

  Future<void> test_withTypedef() async {
    newFile('$testPackageLibPath/a.dart', '''
typedef T = int;
''');
    await resolveTestCode('''
import 'a.dart' as prefix;

void f(num n) {
  n is prefix.T;
  n is T;
}
''');
    await assertHasFix('''
import 'a.dart' as prefix;

void f(num n) {
  n is prefix.T;
  n is prefix.T;
}
''');
  }
}
