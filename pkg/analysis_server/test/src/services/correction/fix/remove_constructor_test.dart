// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RemoveConstructorTest_extension);
    defineReflectiveTests(RemoveConstructorTest_mixin);
  });
}

@reflectiveTest
class RemoveConstructorTest_extension
    extends FixProcessorForBuiltInDiagnosticTest {
  @override
  FixKind get kind => DartFixKind.removeConstructor;

  Future<void> test_betweenFields_preStaticExtensions() async {
    await resolveTestCode('''
// @dart=3.14
extension E on int {
  static int foo = 0;

  E();

  static int bar = 0;
}
''');
    await assertHasFix('''
// @dart=3.14
extension E on int {
  static int foo = 0;

  static int bar = 0;
}
''');
  }

  Future<void> test_betweenMethods_preStaticExtensions() async {
    await resolveTestCode('''
// @dart=3.14
extension E on int {
  void foo() {}

  E();

  void bar() {}
}
''');
    await assertHasFix('''
// @dart=3.14
extension E on int {
  void foo() {}

  void bar() {}
}
''');
  }

  Future<void> test_factory_named_preStaticExtensions() async {
    await resolveTestCode('''
// @dart=3.14
extension E on int {
  factory E.named() => throw 0;
}
''');
    await assertHasFix('''
// @dart=3.14
extension E on int {
}
''');
  }

  Future<void> test_factory_unnamed_preStaticExtensions() async {
    await resolveTestCode('''
// @dart=3.14
extension E on int {
  factory E() => throw 0;
}
''');
    await assertHasFix('''
// @dart=3.14
extension E on int {
}
''');
  }

  Future<void> test_generative_named_preStaticExtensions() async {
    await resolveTestCode('''
// @dart=3.14
extension E on int {
  E.named();
}
''');
    await assertHasFix('''
// @dart=3.14
extension E on int {
}
''');
  }

  Future<void> test_generative_unnamed_preStaticExtensions() async {
    await resolveTestCode('''
// @dart=3.14
extension E on int {
  E();
}
''');
    await assertHasFix('''
// @dart=3.14
extension E on int {
}
''');
  }

  Future<void> test_primaryConstructor() async {
    await resolveTestCode('''
extension E() on int;
''');
    await assertHasFix('''
extension E on int;
''');
  }

  Future<void> test_primaryConstructor_withTypeParameters() async {
    await resolveTestCode('''
extension E<T>() on int;
''');
    await assertHasFix('''
extension E<T> on int;
''');
  }
}

@reflectiveTest
class RemoveConstructorTest_mixin extends FixProcessorForBuiltInDiagnosticTest {
  @override
  FixKind get kind => DartFixKind.removeConstructor;

  Future<void> test_betweenFields() async {
    await resolveTestCode('''
mixin M {
  static int foo = 0;

  M();

  static int bar = 0;
}
''');
    await assertHasFix('''
mixin M {
  static int foo = 0;

  static int bar = 0;
}
''');
  }

  Future<void> test_betweenMethods() async {
    await resolveTestCode('''
mixin M {
  void foo() {}

  M();

  void bar() {}
}
''');
    await assertHasFix('''
mixin M {
  void foo() {}

  void bar() {}
}
''');
  }

  Future<void> test_factory_named() async {
    await resolveTestCode('''
mixin M {
  factory M.named() => throw 0;
}
''');
    await assertHasFix('''
mixin M {
}
''');
  }

  Future<void> test_factory_unnamed() async {
    await resolveTestCode('''
mixin M {
  factory M() => throw 0;
}
''');
    await assertHasFix('''
mixin M {
}
''');
  }

  Future<void> test_generative_named() async {
    await resolveTestCode('''
mixin M {
  M.named();
}
''');
    await assertHasFix('''
mixin M {
}
''');
  }

  Future<void> test_generative_unnamed() async {
    await resolveTestCode('''
mixin M {
  M();
}
''');
    await assertHasFix('''
mixin M {
}
''');
  }

  Future<void> test_primaryConstructor_emptyBody() async {
    await resolveTestCode('''
mixin M() {}
''');
    await assertHasFix('''
mixin M {}
''');
  }

  Future<void> test_primaryConstructor_implements() async {
    await resolveTestCode('''
mixin M() implements Object {}
''');
    await assertHasFix('''
mixin M implements Object {}
''');
  }

  Future<void> test_primaryConstructor_semicolon() async {
    await resolveTestCode('''
mixin M();
''');
    await assertHasFix('''
mixin M;
''');
  }

  Future<void> test_primaryConstructor_withOnClause() async {
    await resolveTestCode('''
mixin M() on Object {}
''');
    await assertHasFix('''
mixin M on Object {}
''');
  }

  Future<void> test_primaryConstructor_withTypeParameters() async {
    await resolveTestCode('''
mixin M<T>() {}
''');
    await assertHasFix('''
mixin M<T> {}
''');
  }
}
