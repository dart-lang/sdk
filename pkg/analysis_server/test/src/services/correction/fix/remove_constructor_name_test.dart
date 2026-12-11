// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test/expect.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RemoveConstructorNameBulkTest);
    defineReflectiveTests(RemoveConstructorNameInFileTest);
    defineReflectiveTests(RemoveConstructorNameTest);
  });
}

@reflectiveTest
class RemoveConstructorNameBulkTest extends BulkFixProcessorTest {
  @override
  String get lintCode => LintNames.unnecessary_constructor_name;

  Future<void> test_singleFile() async {
    await resolveTestCode(r'''
class A {
  A.new(int x) {
    print('new: $x');
  }
}
var a = A.new(3);
''');
    await assertHasFix(r'''
class A {
  A(int x) {
    print('new: $x');
  }
}
var a = A(3);
''');
  }
}

@reflectiveTest
class RemoveConstructorNameInFileTest extends FixInFileProcessorTest {
  @override
  List<String> get lintCodes => [LintNames.unnecessary_constructor_name];

  Future<void> test_File() async {
    await resolveTestCode(r'''
class A {
  A.new(int x) {
    print('new: $x');
  }
}
var a = A.new(3);
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, r'''
class A {
  A(int x) {
    print('new: $x');
  }
}
var a = A(3);
''');
  }
}

@reflectiveTest
class RemoveConstructorNameTest extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.removeConstructorName;

  @override
  String get lintCode => LintNames.unnecessary_constructor_name;

  Future<void> test_annotation() async {
    await resolveTestCode(r'''
class A {
  const A();
}

@A.new()
void f() {}
''');
    await assertHasFix(r'''
class A {
  const A();
}

@A()
void f() {}
''');
  }

  Future<void> test_annotation_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A();
}
''');
    await resolveTestCode(r'''
import 'a.dart' as p;

@p.A.new()
void f() {}
''');
    await assertHasFix(r'''
import 'a.dart' as p;

@p.A()
void f() {}
''');
  }

  Future<void> test_annotation_typeArguments() async {
    await resolveTestCode(r'''
class A<T> {
  const A();
}

@A<int>.new()
void f() {}
''');
    await assertHasFix(r'''
class A<T> {
  const A();
}

@A<int>()
void f() {}
''');
  }

  Future<void> test_declaration_inBody() async {
    await resolveTestCode(r'''
class A {
  A.new(int x) {
    print('new: $x');
  }
}
''');
    await assertHasFix(r'''
class A {
  A(int x) {
    print('new: $x');
  }
}
''');
  }

  Future<void> test_declaration_primary() async {
    await resolveTestCode(r'''
class C.new(int x);
''');
    await assertHasFix(r'''
class C(int x);
''');
  }

  Future<void> test_invocation() async {
    await resolveTestCode(r'''
class A { }
var a = A.new();
''');
    await assertHasFix(r'''
class A { }
var a = A();
''');
  }
}
