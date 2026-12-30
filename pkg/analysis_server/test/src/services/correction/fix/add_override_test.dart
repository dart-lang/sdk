// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AddOverrideBulkTest);
    defineReflectiveTests(AddOverrideMultiTest);
    defineReflectiveTests(AddOverrideTest);
  });
}

@reflectiveTest
class AddOverrideBulkTest extends BulkFixProcessorTest {
  @override
  String get lintCode => LintNames.annotate_overrides;

  Future<void> test_multipleFields() async {
    await resolveTestCode('''
class A {
  String get path => '';
  String get absolutePath => '';
}

class B implements A {
  final String path, absolutePath;
  B(this.path, this.absolutePath);
}
''');
    await assertHasFix('''
class A {
  String get path => '';
  String get absolutePath => '';
}

class B implements A {
  @override
  final String path, absolutePath;
  B(this.path, this.absolutePath);
}
''');
  }

  Future<void> test_singleFile() async {
    await resolveTestCode('''
class A {
  void a() {}
  void aa() {}
}

class B extends A {
  void a() {}
  void aa() {}
}
''');
    await assertHasFix('''
class A {
  void a() {}
  void aa() {}
}

class B extends A {
  @override
  void a() {}
  @override
  void aa() {}
}
''');
  }
}

@reflectiveTest
class AddOverrideMultiTest extends FixInFileProcessorTest {
  @override
  List<String> get lintCodes => [LintNames.annotate_overrides];

  Future<void> test_multipleFields() async {
    await resolveTestCode('''
class A {
  String get path => '';
  String get absolutePath => '';
}

class B implements A {
  final String path, absolutePath;
  B(this.path, this.absolutePath);
}
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, '''
class A {
  String get path => '';
  String get absolutePath => '';
}

class B implements A {
  @override
  final String path, absolutePath;
  B(this.path, this.absolutePath);
}
''');
  }
}

@reflectiveTest
class AddOverrideTest extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.addOverride;

  @override
  String get lintCode => LintNames.annotate_overrides;

  Future<void> test_field() async {
    await resolveTestCode('''
abstract class Test {
  int get t;
}
class Sub extends Test {
  int t = 42;
}
''');
    await assertHasFix('''
abstract class Test {
  int get t;
}
class Sub extends Test {
  @override
  int t = 42;
}
''');
  }

  Future<void> test_getter() async {
    await resolveTestCode('''
class Test {
  int get t => 0;
}
class Sub extends Test {
  int get t => 0;
}
''');
    await assertHasFix('''
class Test {
  int get t => 0;
}
class Sub extends Test {
  @override
  int get t => 0;
}
''');
  }

  Future<void> test_method() async {
    await resolveTestCode('''
class Test {
  void t() { }
}
class Sub extends Test {
  void t() { }
}
''');
    await assertHasFix('''
class Test {
  void t() { }
}
class Sub extends Test {
  @override
  void t() { }
}
''');
  }

  Future<void> test_method_with_doc_comment() async {
    await resolveTestCode('''
class Test {
  void t() { }
}
class Sub extends Test {
  /// Doc comment.
  void t() { }
}
''');
    await assertHasFix('''
class Test {
  void t() { }
}
class Sub extends Test {
  /// Doc comment.
  @override
  void t() { }
}
''');
  }

  Future<void> test_method_with_doc_comment_2() async {
    await resolveTestCode('''
class Test {
  void t() { }
}
class Sub extends Test {
  /**
   * Doc comment.
   */
  void t() { }
}
''');
    await assertHasFix('''
class Test {
  void t() { }
}
class Sub extends Test {
  /**
   * Doc comment.
   */
  @override
  void t() { }
}
''');
  }

  Future<void> test_method_with_doc_comment_and_metadata() async {
    await resolveTestCode('''
class Test {
  void t() { }
}
class Sub extends Test {
  /// Doc comment.
  @foo
  void t() { }
}
const foo = '';
''');
    await assertHasFix('''
class Test {
  void t() { }
}
class Sub extends Test {
  /// Doc comment.
  @override
  @foo
  void t() { }
}
const foo = '';
''');
  }

  Future<void> test_method_with_non_doc_comment() async {
    await resolveTestCode('''
class Test {
  void t() { }
}
class Sub extends Test {
  // Non-doc comment.
  void t() { }
}
''');
    await assertHasFix('''
class Test {
  void t() { }
}
class Sub extends Test {
  // Non-doc comment.
  @override
  void t() { }
}
''');
  }
}
