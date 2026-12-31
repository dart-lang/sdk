// Copyright (c) 2014, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/refactoring/legacy/refactoring.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/utilities.dart';
import 'package:analyzer_plugin/protocol/protocol_common.dart';
import 'package:linter/src/lint_names.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'abstract_rename.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RenameConstructorClassTest);
    defineReflectiveTests(RenameConstructorEnumTest);
    defineReflectiveTests(RenameConstructorExtensionTypeTest);
  });
}

@reflectiveTest
class RenameConstructorClassTest extends _RenameConstructorTest {
  Future<void> test_annotation_named() async {
    await indexTestUnit('''
@Foo.foo^()
class const Foo.foo();
''');
    _createAnnotationRefactoring();
    refactoring.newName = '';
    await assertSuccessfulRefactoring('''
@Foo()
class const Foo();
''');
  }

  Future<void> test_annotation_named_prefixed() async {
    await indexTestUnit('''
import '' as self;
@self.Foo.foo^()
class const Foo.foo();
''');
    _createAnnotationRefactoring();
    refactoring.newName = '';
    await assertSuccessfulRefactoring('''
import '' as self;
@self.Foo()
class const Foo();
''');
  }

  Future<void> test_annotation_unnamed() async {
    await indexTestUnit('''
@Foo()
class Foo {
  const new^();
}
''');
    _createConstructorDeclarationRefactoring();
    refactoring.newName = 'newName';
    await assertSuccessfulRefactoring('''
@Foo.newName()
class Foo {
  const new newName();
}
''');
  }

  Future<void> test_annotation_unnamed_prefixed() async {
    await indexTestUnit('''
import '' as self;
@self.Foo()
class Foo {
  const new^();
}
''');
    _createConstructorDeclarationRefactoring();
    refactoring.newName = 'newName';
    await assertSuccessfulRefactoring('''
import '' as self;
@self.Foo.newName()
class Foo {
  const new newName();
}
''');
  }

  Future<void> test_checkInitialConditions_inSDK() async {
    await indexTestUnit('''
void f() {
  new String.^fromCharCodes([]);
}
''');
    createRenameRefactoring();
    // check status
    refactoring.newName = 'newName';
    var status = await refactoring.checkInitialConditions();
    assertRefactoringStatus(
      status,
      RefactoringProblemSeverity.FATAL,
      expectedMessage: "The constructor 'String.fromCharCodes' is defined in the SDK, so cannot be renamed.",
    );
  }

  Future<void> test_checkNewName() async {
    await indexTestUnit('''
class A {
  A.^test() {}
}
''');
    createRenameRefactoring();
    expect(refactoring.oldName, 'test');
    // same
    refactoring.newName = 'test';
    assertRefactoringStatus(
      refactoring.checkNewName(),
      RefactoringProblemSeverity.FATAL,
      expectedMessage: 'The new name must be different than the current name.',
    );
    // empty
    refactoring.newName = '';
    assertRefactoringStatusOK(refactoring.checkNewName());
    // OK
    refactoring.newName = 'newName';
    assertRefactoringStatusOK(refactoring.checkNewName());
  }

  Future<void> test_checkNewName_hasMember_constructor() async {
    await indexTestUnit('''
class A {
  A.^test() {}
  A.[!newName!]() {}
}
''');
    _createConstructorDeclarationRefactoring();
    // check status
    refactoring.newName = 'newName';
    var status = refactoring.checkNewName();
    assertRefactoringStatus(
      status,
      RefactoringProblemSeverity.ERROR,
      expectedMessage:
          "Class 'A' already declares constructor with name 'newName'.",
      rangeIndex: 0,
    );
  }

  Future<void> test_checkNewName_hasMember_method() async {
    await indexTestUnit('''
class A {
  A.^test() {}
  [!newName!]() {}
}
''');
    _createConstructorDeclarationRefactoring();
    // check status
    refactoring.newName = 'newName';
    var status = refactoring.checkNewName();
    assertRefactoringStatus(
      status,
      RefactoringProblemSeverity.ERROR,
      expectedMessage: "Class 'A' already declares method with name 'newName'.",
      rangeIndex: 0,
    );
  }

  Future<void> test_commentReference_prefixed_add() async {
    await indexTestUnit('''
import '' as self;
/// [self.A.new]
class A {
  A^();
}
''');
    _createConstructorDeclarationRefactoring();
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
import '' as self;
/// [self.A.newName]
class A {
  A.newName();
}
''');
  }

  Future<void> test_commentReference_prefixed_change() async {
    await indexTestUnit('''
import '' as self;
/// [self.A.test]
class A {
  A.^test();
}
''');
    _createConstructorDeclarationRefactoring();
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
import '' as self;
/// [self.A.newName]
class A {
  A.newName();
}
''');
  }

  Future<void> test_commentReference_prefixed_remove() async {
    await indexTestUnit('''
import '' as self;
/// [self.A.test]
class A {
  A.^test();
}
''');
    _createConstructorDeclarationRefactoring();
    refactoring.newName = '';
    return assertSuccessfulRefactoring('''
import '' as self;
/// [self.A.new]
class A {
  A();
}
''');
  }

  Future<void> test_createChange_add() async {
    await indexTestUnit('''
/// Documentation for [A.new]
class A {
  A^() {}
  factory A._() = A;
}
class B extends A {
  B() : super() {}
}
void f() {
  new A();
  A.new;
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// Documentation for [A.newName]
class A {
  A.newName() {}
  factory A._() = A.newName;
}
class B extends A {
  B() : super.newName() {}
}
void f() {
  new A.newName();
  A.newName;
}
''');
  }

  Future<void> test_createChange_add_toSynthetic() async {
    await indexTestUnit('''
/// Documentation for [A.new]
class A {
  int field = 0;
}
class B extends A {
  B() : super() {}
}
void f() {
  new ^A();
  A.new;
}
''');
    // configure refactoring
    _createConstructorInvocationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// Documentation for [A.newName]
class A {
  int field = 0;

  new newName();
}
class B extends A {
  B() : super.newName() {}
}
void f() {
  new A.newName();
  A.newName;
}
''');
  }

  Future<void> test_createChange_augmentationInPart() async {
    var a = '$testPackageLibPath/a.dart';
    await indexUnit(a, '''
part of 'test.dart';

augment class B {
  augment void foo() {
    A.test();
  }
}
''');
    // The offset of the invocation in the part is the offset of the comment in
    // this file, so there would be a wrong node.
    await indexTestUnit('''
part 'a.dart';

class A {
  // ........................................................................
  A.test^();
}

class B {
  void foo();
}
''');
    _createConstructorDeclarationRefactoring();
    refactoring.newName = 'newName';
    await assertSuccessfulRefactoring('''
part 'a.dart';

class A {
  // ........................................................................
  A.newName();
}

class B {
  void foo();
}
''');
    assertFileChangeResult(a, '''
part of 'test.dart';

augment class B {
  augment void foo() {
    A.newName();
  }
}
''');
  }

  Future<void> test_createChange_change_inBody_factory() async {
    await indexTestUnit('''
/// Documentation for [A.test]
class A {
  new () {}
  factory ^test() = A;
}
void f() {
  new A.test();
  A.test;
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// Documentation for [A.newName]
class A {
  new () {}
  factory newName() = A;
}
void f() {
  new A.newName();
  A.newName;
}
''');
  }

  Future<void> test_createChange_change_inBody_full() async {
    await indexTestUnit('''
/// Documentation for [A.test]
class A {
  A.^test() {}
  factory A._() = A.test;
}
class B extends A {
  B() : super.test() {}
}
void f() {
  new A.test();
  A.test;
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// Documentation for [A.newName]
class A {
  A.newName() {}
  factory A._() = A.newName;
}
class B extends A {
  B() : super.newName() {}
}
void f() {
  new A.newName();
  A.newName;
}
''');
  }

  Future<void> test_createChange_change_inBody_new() async {
    await indexTestUnit('''
/// Documentation for [A.test]
class A {
  new ^test() {}
  factory A._() = A.test;
}
class B extends A {
  B() : super.test() {}
}
void f() {
  new A.test();
  A.test;
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// Documentation for [A.newName]
class A {
  new newName() {}
  factory A._() = A.newName;
}
class B extends A {
  B() : super.newName() {}
}
void f() {
  new A.newName();
  A.newName;
}
''');
  }

  Future<void> test_createChange_change_primary() async {
    await indexTestUnit('''
/// Documentation for [A.test]
class A.^test() {
  factory A._() = A.test;
}
class B extends A {
  B() : super.test() {}
}
void f() {
  new A.test();
  A.test;
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// Documentation for [A.newName]
class A.newName() {
  factory A._() = A.newName;
}
class B extends A {
  B() : super.newName() {}
}
void f() {
  new A.newName();
  A.newName;
}
''');
  }

  Future<void>
  test_createChange_implicitlyInvoked_hasConstructor_hasInitializers() async {
    await indexTestUnit('''
class A {
  ^A();
}

class B extends A {
  var field;
  B() : field = 0;
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
class A {
  A.newName();
}

class B extends A {
  var field;
  B() : field = 0, super.newName();
}
''');
  }

  Future<void>
  test_createChange_implicitlyInvoked_hasConstructor_noInitializers() async {
    await indexTestUnit('''
class A {
  ^A();
}

class B extends A {
  B();
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
class A {
  A.newName();
}

class B extends A {
  B() : super.newName();
}
''');
  }

  Future<void> test_createChange_implicitlyInvoked_noBody() async {
    await indexTestUnit('''
class A {
  ^A();
}

class B extends A;
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
class A {
  A.newName();
}

class B extends A {
  B() : super.newName();
}
''');
  }

  Future<void> test_createChange_implicitlyInvoked_noConstructor() async {
    await indexTestUnit('''
class A {
  ^A();
}

class B extends A {
  void foo() {}
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
class A {
  A.newName();
}

class B extends A {
  B() : super.newName();
  void foo() {}
}
''');
  }

  Future<void> test_createChange_lint_sortConstructorsFirst() async {
    createAnalysisOptionsFile(lints: [LintNames.sort_constructors_first]);
    await indexTestUnit('''
class A {
  int field = 0;
}
void f() {
  n^ew A();
}
''');
    // configure refactoring
    _createConstructorInvocationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
class A {
  new newName();

  int field = 0;
}
void f() {
  new A.newName();
}
''');
  }

  Future<void> test_createChange_remove() async {
    await indexTestUnit('''
/// Documentation for [A.test]
class A {
  A.^test() {}
  factory A._() = A.test;
}
class B extends A {
  B() : super.test() {}
}
void f() {
  new A.test();
  A.test;
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = '';
    return assertSuccessfulRefactoring('''
/// Documentation for [A.new]
class A {
  A() {}
  factory A._() = A;
}
class B extends A {
  B() : super() {}
}
void f() {
  new A();
  A.new;
}
''');
  }

  Future<void> test_dotShorthandConstructor_tearoff() async {
    // This is wrong, but we should handle it anyway.
    verifyNoTestUnitErrors = false;
    await indexTestUnit('''
class A {
  A^();
}
A a = .new;
''');
    createRenameRefactoring();
    expect(refactoring.oldName, '');
    refactoring.newName = 'newName';
    await assertSuccessfulRefactoring('''
class A {
  A.newName();
}
A a = .newName;
''');
  }

  Future<void> test_dotShorthandConstructor_tearoff_removeName() async {
    // This is wrong, but we should handle it anyway.
    verifyNoTestUnitErrors = false;
    await indexTestUnit('''
class A {
  A.^name();
}
A a = .name;
''');
    createRenameRefactoring();
    expect(refactoring.oldName, 'name');
    refactoring.newName = '';
    await assertSuccessfulRefactoring('''
class A {
  A();
}
A a = .new;
''');
  }

  Future<void> test_dotShorthandConstructorInvocation() async {
    await indexTestUnit('''
class A {
  A^();
}
A a = .new();
''');
    createRenameRefactoring();
    expect(refactoring.oldName, '');
    refactoring.newName = 'newName';
    await assertSuccessfulRefactoring('''
class A {
  A.newName();
}
A a = .newName();
''');
  }

  Future<void> test_dotShorthandConstructorInvocation_removeName() async {
    await indexTestUnit('''
class A {
  A.^name();
}
A a = .name();
''');
    createRenameRefactoring();
    expect(refactoring.oldName, 'name');
    refactoring.newName = '';
    await assertSuccessfulRefactoring('''
class A {
  A();
}
A a = .new();
''');
  }

  Future<void> test_memberWithSameName() async {
    await indexTestUnit('''
class Foo {
  Foo.^bar() {
    bar();
  }
  void bar() {
    var _ = Foo.bar();
  }
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'bar');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
class Foo {
  Foo.newName() {
    bar();
  }
  void bar() {
    var _ = Foo.newName();
  }
}
''');
  }

  Future<void> test_newInstance_nullElement() async {
    await indexTestUnit('');
    var workspace = RefactoringWorkspace([driverFor(testFile)], searchEngine);
    var refactoring = RenameRefactoring.create(
      workspace,
      testAnalysisResult,
      null,
    );
    expect(refactoring, isNull);
  }
}

@reflectiveTest
class RenameConstructorEnumTest extends _RenameConstructorTest {
  Future<void> test_checkNewName() async {
    await indexTestUnit('''
enum E {
  v.test();
  const E.^test();
}
''');
    createRenameRefactoring();
    expect(refactoring.oldName, 'test');
    // same
    refactoring.newName = 'test';
    assertRefactoringStatus(
      refactoring.checkNewName(),
      RefactoringProblemSeverity.FATAL,
      expectedMessage: 'The new name must be different than the current name.',
    );
    // empty
    refactoring.newName = '';
    assertRefactoringStatusOK(refactoring.checkNewName());
    // OK
    refactoring.newName = 'newName';
    assertRefactoringStatusOK(refactoring.checkNewName());
  }

  Future<void> test_checkNewName_hasMember_constructor() async {
    await indexTestUnit('''
enum E {
  v.test();
  const E.test^();
  const E.[!newName!]();
}
''');
    _createConstructorDeclarationRefactoring();
    // check status
    refactoring.newName = 'newName';
    var status = refactoring.checkNewName();
    assertRefactoringStatus(
      status,
      RefactoringProblemSeverity.ERROR,
      expectedMessage:
          "Enum 'E' already declares constructor with name 'newName'.",
      rangeIndex: 0,
    );
  }

  Future<void> test_checkNewName_hasMember_method() async {
    await indexTestUnit('''
enum E {
  v.test();
  const E.^test();
  void [!newName!]() {}
}
''');
    _createConstructorDeclarationRefactoring();
    // check status
    refactoring.newName = 'newName';
    var status = refactoring.checkNewName();
    assertRefactoringStatus(
      status,
      RefactoringProblemSeverity.ERROR,
      expectedMessage: "Enum 'E' already declares method with name 'newName'.",
      rangeIndex: 0,
    );
  }

  Future<void> test_createChange_add() async {
    await indexTestUnit('''
/// [E.new]
enum E {
  v1(), v2.new(), v3, v4.other();
  const E^();
  const E.other() : this();
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
enum E {
  v1.newName(), v2.newName(), v3.newName(), v4.other();
  const E.newName();
  const E.other() : this.newName();
}
''');
  }

  Future<void> test_createChange_add_toSynthetic_hasConstructor() async {
    await indexTestUnit('''
/// [E.new]
enum E {
  v1^(), v2.new(), v3;

  factory E.other() => throw 0;
}
''');
    // configure refactoring
    _createEnumConstantRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
enum E {
  v1.newName(), v2.newName(), v3.newName();

  factory E.other() => throw 0;

  const new newName();
}
''');
  }

  Future<void> test_createChange_add_toSynthetic_hasField() async {
    await indexTestUnit('''
/// [E.new]
enum E {
  v1^(), v2.new(), v3;

  final int foo = 0;
}
''');
    // configure refactoring
    _createEnumConstantRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
enum E {
  v1.newName(), v2.newName(), v3.newName();

  final int foo = 0;

  const new newName();
}
''');
  }

  Future<void> test_createChange_add_toSynthetic_hasMethod() async {
    await indexTestUnit('''
/// [E.new]
enum E {
  v1^(), v2.new(), v3;

  void foo() {}
}
''');
    // configure refactoring
    _createEnumConstantRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
enum E {
  v1.newName(), v2.newName(), v3.newName();

  const new newName();

  void foo() {}
}
''');
  }

  Future<void> test_createChange_add_toSynthetic_hasSemicolon() async {
    await indexTestUnit('''
/// [E.new]
enum E {
  v1^(), v2.new(), v3;
}
''');
    // configure refactoring
    _createEnumConstantRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
enum E {
  v1.newName(), v2.newName(), v3.newName();

  const new newName();
}
''');
  }

  Future<void> test_createChange_add_toSynthetic_noSemicolon() async {
    await indexTestUnit('''
/// [E.new]
enum E {
  v1^(), v2.new(), v3
}
''');
    // configure refactoring
    _createEnumConstantRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
enum E {
  v1.newName(), v2.newName(), v3.newName();

  const new newName();
}
''');
  }

  Future<void> test_createChange_change() async {
    await indexTestUnit('''
/// [E.test]
enum E {
  v1.test(), v2.other();
  const E.^test();
  const E.other() : this.test();
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
enum E {
  v1.newName(), v2.other();
  const E.newName();
  const E.other() : this.newName();
}
''');
  }

  Future<void> test_createChange_remove() async {
    await indexTestUnit('''
/// [E]
enum E {
  v1.test(), v2.other();
  const ^E.test();
  const E.other() : this.test();
}
''');
    // configure refactoring
    _createConstructorDeclarationRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = '';
    return assertSuccessfulRefactoring('''
/// [E]
enum E {
  v1(), v2.other();
  const E();
  const E.other() : this();
}
''');
  }

  void _createEnumConstantRefactoring({int index = 0, bool range = false}) {
    var node = _searchWith<EnumConstantDeclaration>(index: index, range: range);
    if (node == null) {
      return;
    }
    var element = node.constructorElement;
    createRenameRefactoringForElement2(element);
  }
}

@reflectiveTest
class RenameConstructorExtensionTypeTest extends _RenameConstructorTest {
  Future<void> test_checkNewName() async {
    await indexTestUnit('''
extension type E.^test(int it) {}
''');
    createRenameRefactoring();
    expect(refactoring.oldName, 'test');
    // same
    refactoring.newName = 'test';
    assertRefactoringStatus(
      refactoring.checkNewName(),
      RefactoringProblemSeverity.FATAL,
      expectedMessage: 'The new name must be different than the current name.',
    );
    // empty
    refactoring.newName = '';
    assertRefactoringStatusOK(refactoring.checkNewName());
    // OK
    refactoring.newName = 'newName';
    assertRefactoringStatusOK(refactoring.checkNewName());
  }

  Future<void> test_checkNewName_hasMember_constructor() async {
    await indexTestUnit('''
extension type E.^test(int it) {
  E.[!newName!]() : this.test(0);
}
''');
    createRenameRefactoring();
    // check status
    refactoring.newName = 'newName';
    var status = refactoring.checkNewName();
    assertRefactoringStatus(
      status,
      RefactoringProblemSeverity.ERROR,
      expectedMessage:
          "Extension type 'E' already declares constructor with name "
          "'newName'.",
      rangeIndex: 0,
    );
  }

  Future<void> test_checkNewName_hasMember_method() async {
    await indexTestUnit('''
extension type E.^test(int it) {
  void [!newName!]() {}
}
''');
    createRenameRefactoring();
    // check status
    refactoring.newName = 'newName';
    var status = refactoring.checkNewName();
    assertRefactoringStatus(
      status,
      RefactoringProblemSeverity.ERROR,
      expectedMessage:
          "Extension type 'E' already declares method with name 'newName'.",
      rangeIndex: 0,
    );
  }

  Future<void> test_createChange_constructor_withFactoryKeyword_add() async {
    await indexTestUnit('''
/// [C.new]
class C {
  new _();
  factory() => C._();
}

void f() {
  C();
  C.n^ew;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [C.newName]
class C {
  new _();
  factory newName() => C._();
}

void f() {
  C.newName();
  C.newName;
}
''');
  }

  Future<void> test_createChange_constructor_withFactoryKeyword_change() async {
    await indexTestUnit('''
/// [C.oldName]
class C {
  new _();
  factory oldName() => C._();
}

void f() {
  C.oldName();
  C.oldN^ame;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'oldName');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [C.newName]
class C {
  new _();
  factory newName() => C._();
}

void f() {
  C.newName();
  C.newName;
}
''');
  }

  Future<void> test_createChange_constructor_withFactoryKeyword_remove() async {
    await indexTestUnit('''
/// [C.oldName]
class C {
  new _();
  factory oldName() => C._();
}

void f() {
  C.oldName();
  C.oldN^ame;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'oldName');
    // validate change
    refactoring.newName = '';
    return assertSuccessfulRefactoring('''
/// [C.new]
class C {
  new _();
  factory() => C._();
}

void f() {
  C();
  C.new;
}
''');
  }

  Future<void> test_createChange_constructor_withNewKeyword_add() async {
    await indexTestUnit('''
/// [C.new]
class C {
  new();
}

void f() {
  C();
  C.n^ew;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [C.newName]
class C {
  new newName();
}

void f() {
  C.newName();
  C.newName;
}
''');
  }

  Future<void> test_createChange_constructor_withNewKeyword_change() async {
    await indexTestUnit('''
/// [C.oldName]
class C {
  new oldName();
}

void f() {
  C.oldName();
  C.oldN^ame;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'oldName');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [C.newName]
class C {
  new newName();
}

void f() {
  C.newName();
  C.newName;
}
''');
  }

  Future<void> test_createChange_constructor_withNewKeyword_remove() async {
    await indexTestUnit('''
/// [C.oldName]
class C {
  new oldName();
}

void f() {
  C.oldName();
  C.oldN^ame;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'oldName');
    // validate change
    refactoring.newName = '';
    return assertSuccessfulRefactoring('''
/// [C.new]
class C {
  new();
}

void f() {
  C();
  C.new;
}
''');
  }

  Future<void> test_createChange_constructor_withTypeName_add() async {
    await indexTestUnit('''
/// [C.new]
class C {
  C();
}

void f() {
  C();
  C.n^ew;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [C.newName]
class C {
  C.newName();
}

void f() {
  C.newName();
  C.newName;
}
''');
  }

  Future<void> test_createChange_constructor_withTypeName_change() async {
    await indexTestUnit('''
/// [C.oldName]
class C {
  C.oldName();
}

void f() {
  C.oldName();
  C.oldN^ame;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'oldName');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [C.newName]
class C {
  C.newName();
}

void f() {
  C.newName();
  C.newName;
}
''');
  }

  Future<void> test_createChange_constructor_withTypeName_remove() async {
    await indexTestUnit('''
/// [C.oldName]
class C {
  C.oldName();
}

void f() {
  C.oldName();
  C.oldN^ame;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'oldName');
    // validate change
    refactoring.newName = '';
    return assertSuccessfulRefactoring('''
/// [C.new]
class C {
  C();
}

void f() {
  C();
  C.new;
}
''');
  }

  Future<void> test_createChange_inBody_add() async {
    await indexTestUnit('''
/// [E.new]
extension type E.named(int it) {
  ^E() : this.named(0);
  E.other() : this();
}

void f() {
  E();
  E.new;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
extension type E.named(int it) {
  E.newName() : this.named(0);
  E.other() : this.newName();
}

void f() {
  E.newName();
  E.newName;
}
''');
  }

  Future<void> test_createChange_inBody_change() async {
    await indexTestUnit('''
/// [E.test]
extension type E(int it) {
  E.^test() : this(0);
  E.other() : this.test();
}

void f() {
  E.test();
  E.test;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
extension type E(int it) {
  E.newName() : this(0);
  E.other() : this.newName();
}

void f() {
  E.newName();
  E.newName;
}
''');
  }

  Future<void> test_createChange_inBody_remove() async {
    await indexTestUnit('''
/// [E.test]
extension type E.named(int it) {
  ^E.test() : this.named(0);
  E.other() : this.test();
}

void f() {
  E.test();
  E.test;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = '';
    return assertSuccessfulRefactoring('''
/// [E.new]
extension type E.named(int it) {
  E() : this.named(0);
  E.other() : this();
}

void f() {
  E();
  E.new;
}
''');
  }

  Future<void> test_createChange_primary_add() async {
    await indexTestUnit('''
/// [E.new]
extension type E(int it) {
  E.other() : this(0);
}

void f() {
  E(0);
  E.n^ew;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, '');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
extension type E.newName(int it) {
  E.other() : this.newName(0);
}

void f() {
  E.newName(0);
  E.newName;
}
''');
  }

  Future<void> test_createChange_primary_change() async {
    await indexTestUnit('''
/// [E.test]
extension type E.^test(int it) {
  E.other() : this.test(0);
}

void f() {
  E.test(0);
  E.test;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = 'newName';
    return assertSuccessfulRefactoring('''
/// [E.newName]
extension type E.newName(int it) {
  E.other() : this.newName(0);
}

void f() {
  E.newName(0);
  E.newName;
}
''');
  }

  Future<void> test_createChange_primary_remove() async {
    await indexTestUnit('''
/// [E.test]
extension type E.^test(int it) {
  E.other() : this.test(0);
}

void f() {
  E.test(0);
  E.test;
}
''');
    // configure refactoring
    createRenameRefactoring();
    expect(refactoring.refactoringName, 'Rename Constructor');
    expect(refactoring.elementKindName, 'constructor');
    expect(refactoring.oldName, 'test');
    // validate change
    refactoring.newName = '';
    return assertSuccessfulRefactoring('''
/// [E.new]
extension type E(int it) {
  E.other() : this(0);
}

void f() {
  E(0);
  E.new;
}
''');
  }
}

class _RenameConstructorTest extends RenameRefactoringTest {
  void _createAnnotationRefactoring({int index = 0, bool range = false}) {
    var node = _searchWith<Annotation>(index: index, range: range);
    if (node == null) {
      return;
    }
    var element = node.element;
    createRenameRefactoringForElement2(element);
  }

  void _createConstructorDeclarationRefactoring({
    int index = 0,
    bool range = false,
  }) {
    var node = _searchWith<ConstructorDeclaration>(index: index, range: range);
    if (node == null) {
      var primaryNode = _searchWith<PrimaryConstructorDeclaration>(
        index: index,
        range: range,
      );
      if (primaryNode == null) {
        return;
      }
      var element = primaryNode.declaredFragment?.element;
      createRenameRefactoringForElement2(element);
    } else {
      var element = node.declaredFragment?.element;
      createRenameRefactoringForElement2(element);
    }
  }

  void _createConstructorInvocationRefactoring({
    int index = 0,
    bool range = false,
  }) {
    var node = _searchWith<InstanceCreationExpression>(
      index: index,
      range: range,
    );
    if (node == null) {
      return;
    }
    var element = node.constructorName.element;
    createRenameRefactoringForElement2(element);
  }

  T? _searchWith<T extends AstNode>({required int index, required bool range}) {
    if (range) {
      setRange(index);
    } else {
      setPositionOrRange(index);
    }
    return NodeLocator(
      offset,
      offset + length,
    ).searchWithin(testUnit)?.thisOrAncestorOfType<T>();
  }
}
