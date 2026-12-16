// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test/expect.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CommentReferenceParenthesesBulkTest);
    defineReflectiveTests(RemoveCommentReferenceParenthesesInFileTest);
    defineReflectiveTests(RemoveCommentReferenceParenthesesTest);
    defineReflectiveTests(ReplaceCommentReferenceParenthesesWithNewTest);
  });
}

@reflectiveTest
class CommentReferenceParenthesesBulkTest extends BulkFixProcessorTest {
  @override
  String get lintCode => LintNames.avoid_parentheses_in_comment_references;

  Future<void> test_bulk() async {
    await resolveTestCode('''
/// See [foo()], and [A()] to create one, and [foo(a)].
void foo() {}

class A {}
''');
    await assertHasFix('''
/// See [foo], and [A.new] to create one, and [foo(a)].
void foo() {}

class A {}
''');
  }
}

@reflectiveTest
class RemoveCommentReferenceParenthesesInFileTest
    extends FixInFileProcessorTest {
  @override
  List<String> get lintCodes => [
    LintNames.avoid_parentheses_in_comment_references,
  ];

  Future<void> test_file() async {
    createAnalysisOptionsFile(
      lints: [LintNames.avoid_parentheses_in_comment_references],
    );
    await resolveTestCode('''
/// See [foo()] and [bar()], but not [foo(a)].
void foo() {}

void bar() {}
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, '''
/// See [foo] and [bar], but not [foo(a)].
void foo() {}

void bar() {}
''');
  }

  Future<void> test_file_new() async {
    createAnalysisOptionsFile(
      lints: [LintNames.avoid_parentheses_in_comment_references],
    );
    await resolveTestCode('''
/// See [A()] and [B()].
class A {}

class B {}
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, '''
/// See [A.new] and [B.new].
class A {}

class B {}
''');
  }
}

@reflectiveTest
class RemoveCommentReferenceParenthesesTest
    extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.removeCommentReferenceParentheses;

  @override
  String get lintCode => LintNames.avoid_parentheses_in_comment_references;

  Future<void> test_arguments() async {
    await resolveTestCode('''
/// See [foo(a, b)].
void foo() {}
''');
    await assertHasFix('''
/// See [foo].
void foo() {}
''');
  }

  Future<void> test_class() async {
    await resolveTestCode('''
/// See [A()].
class A {}
''');
    await assertNoFix();
  }

  Future<void> test_class_arguments() async {
    await resolveTestCode('''
/// See [A(0)].
class A {
  A(int a);
}
''');
    await assertHasFix('''
/// See [A].
class A {
  A(int a);
}
''');
  }

  Future<void> test_class_noUnnamedConstructor() async {
    await resolveTestCode('''
/// See [A()].
class A {
  A.named();
}
''');
    await assertHasFix('''
/// See [A].
class A {
  A.named();
}
''');
  }

  Future<void> test_constructor_named() async {
    await resolveTestCode('''
/// See [A.named()].
class A {
  A.named();
}
''');
    await assertHasFix('''
/// See [A.named].
class A {
  A.named();
}
''');
  }

  Future<void> test_constructor_unnamed() async {
    await resolveTestCode('''
/// See [A.new()].
class A {}
''');
    await assertHasFix('''
/// See [A.new].
class A {}
''');
  }

  Future<void> test_enum() async {
    await resolveTestCode('''
/// See [E()].
enum E { v }
''');
    await assertHasFix('''
/// See [E].
enum E { v }
''');
  }

  Future<void> test_function() async {
    await resolveTestCode('''
/// See [foo()].
void foo() {}
''');
    await assertHasFix('''
/// See [foo].
void foo() {}
''');
  }

  Future<void> test_mixin() async {
    await resolveTestCode('''
/// See [M()].
mixin M {}
''');
    await assertHasFix('''
/// See [M].
mixin M {}
''');
  }

  Future<void> test_spaceBefore() async {
    await resolveTestCode('''
/// See [foo ()].
void foo() {}
''');
    await assertHasFix('''
/// See [foo].
void foo() {}
''');
  }

  Future<void> test_unresolved() async {
    await resolveTestCode('''
/// See [foo()].
void f() {}
''');
    await assertHasFix('''
/// See [foo].
void f() {}
''');
  }
}

@reflectiveTest
class ReplaceCommentReferenceParenthesesWithNewTest
    extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.replaceCommentReferenceParenthesesWithNew;

  @override
  String get lintCode => LintNames.avoid_parentheses_in_comment_references;

  Future<void> test_class() async {
    await resolveTestCode('''
/// See [A()].
class A {}
''');
    await assertHasFix('''
/// See [A.new].
class A {}
''');
  }

  Future<void> test_class_arguments() async {
    await resolveTestCode('''
/// See [A(0)].
class A {
  A(int a);
}
''');
    await assertNoFix();
  }

  Future<void> test_class_noUnnamedConstructor() async {
    await resolveTestCode('''
/// See [A()].
class A {
  A.named();
}
''');
    await assertNoFix();
  }

  Future<void> test_class_typeArguments() async {
    await resolveTestCode('''
/// See [A<int>()].
class A<T> {}
''');
    await assertHasFix('''
/// See [A<int>.new].
class A<T> {}
''');
  }

  Future<void> test_enum() async {
    await resolveTestCode('''
/// See [E()].
enum E { v }
''');
    await assertNoFix();
  }

  Future<void> test_extensionType() async {
    await resolveTestCode('''
/// See [E()].
extension type E(int it) {}
''');
    await assertHasFix('''
/// See [E.new].
extension type E(int it) {}
''');
  }

  Future<void> test_typeAlias() async {
    await resolveTestCode('''
/// See [B()].
typedef B = A;

class A {}
''');
    await assertHasFix('''
/// See [B.new].
typedef B = A;

class A {}
''');
  }

  Future<void> test_typeAlias_notInterfaceType() async {
    await resolveTestCode('''
/// See [F()].
typedef F = void Function();
''');
    await assertNoFix();
  }
}
