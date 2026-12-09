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
    defineReflectiveTests(ChangeToTest);
  });
}

@reflectiveTest
class ChangeToTest extends FixProcessorForBuiltInDiagnosticTest {
  @override
  FixKind get kind => DartFixKind.changeTo;

  Future<void> test_annotation_constructor() async {
    await resolveTestCode('''
@MyCalss()
void f() {}

class MyClass {
  const MyClass();
}
''');
    await assertHasFix('''
@MyClass()
void f() {}

class MyClass {
  const MyClass();
}
''');
  }

  Future<void> test_annotation_staticConst_class() async {
    await resolveTestCode('''
class A {
  static const myValue = 0;
  final int myValeus = 0;
  @myValeu
  void m() {}
}
''');
    await assertHasFix('''
class A {
  static const myValue = 0;
  final int myValeus = 0;
  @myValue
  void m() {}
}
''');
  }

  Future<void> test_annotation_staticConst_class_inherited() async {
    await resolveTestCode('''
class A {
  static const myValue = 0;
}

class B extends A {
  @myValeu
  void m() {}
}
''');
    await assertNoFix();
  }

  Future<void> test_annotation_staticConst_class_localFunction() async {
    await resolveTestCode('''
class A {
  static const myValue = 0;
  void m() {
    @myValeu
    void g() {}
    g();
  }
}
''');
    await assertHasFix('''
class A {
  static const myValue = 0;
  void m() {
    @myValue
    void g() {}
    g();
  }
}
''');
  }

  Future<void> test_annotation_staticConst_class_metadata() async {
    await resolveTestCode('''
@myValeu
class A {
  static const myValue = 0;
}
''');
    await assertNoFix();
  }

  Future<void> test_annotation_staticConst_enum() async {
    await resolveTestCode('''
enum E {
  v;
  static const myValue = 0;
  @myValeu
  void m() {}
}
''');
    await assertHasFix('''
enum E {
  v;
  static const myValue = 0;
  @myValue
  void m() {}
}
''');
  }

  Future<void> test_annotation_staticConst_enum_constant() async {
    await resolveTestCode('''
enum E {
  @myValeu
  v;
  static const myValue = 0;
}
''');
    await assertHasFix('''
enum E {
  @myValue
  v;
  static const myValue = 0;
}
''');
  }

  Future<void> test_annotation_staticConst_extension() async {
    await resolveTestCode('''
extension E on int {
  static const myValue = 0;
  @myValeu
  void m() {}
}
''');
    await assertHasFix('''
extension E on int {
  static const myValue = 0;
  @myValue
  void m() {}
}
''');
  }

  Future<void> test_annotation_staticConst_extensionType() async {
    await resolveTestCode('''
extension type E(int it) {
  static const myValue = 0;
  @myValeu
  void m() {}
}
''');
    await assertHasFix('''
extension type E(int it) {
  static const myValue = 0;
  @myValue
  void m() {}
}
''');
  }

  Future<void> test_annotation_staticConst_importPrefixed_class() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  static const myValue = 0;
  static int myValeus = 0;
}
''');
    await resolveTestCode('''
import 'a.dart' as p;

class C {
  static const myValeuu = 0;
  @p.A.myValeu
  void m() {}
}
''');
    await assertHasFix('''
import 'a.dart' as p;

class C {
  static const myValeuu = 0;
  @p.A.myValue
  void m() {}
}
''');
  }

  Future<void> test_annotation_staticConst_importPrefixed_typeAlias() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  static const myValue = 0;
  static int myValeus = 0;
}

typedef B = A;
''');
    await resolveTestCode('''
import 'a.dart' as p;

@p.B.myValeu
void f() {}
''');
    await assertHasFix('''
import 'a.dart' as p;

@p.B.myValue
void f() {}
''');
  }

  Future<void> test_annotation_staticConst_mixin() async {
    await resolveTestCode('''
mixin M {
  static const myValue = 0;
  @myValeu
  void m() {}
}
''');
    await assertHasFix('''
mixin M {
  static const myValue = 0;
  @myValue
  void m() {}
}
''');
  }

  Future<void> test_annotation_staticConst_prefixed_class() async {
    await resolveTestCode('''
class A {
  static const myValue = 0;
  static int myValeus = 0;
}

@A.myValeu
void f() {}
''');
    await assertHasFix('''
class A {
  static const myValue = 0;
  static int myValeus = 0;
}

@A.myValue
void f() {}
''');
  }

  Future<void> test_annotation_staticConst_prefixed_extension() async {
    await resolveTestCode('''
extension E on int {
  static const myValue = 0;
  static int myValeus = 0;
}

@E.myValeu
void f() {}
''');
    await assertHasFix('''
extension E on int {
  static const myValue = 0;
  static int myValeus = 0;
}

@E.myValue
void f() {}
''');
  }

  Future<void> test_annotation_staticConst_prefixed_typeAlias() async {
    await resolveTestCode('''
class A {
  static const myValue = 0;
  static int myValeus = 0;
}

typedef B = A;

@B.myValeu
void f() {}
''');
    await assertHasFix('''
class A {
  static const myValue = 0;
  static int myValeus = 0;
}

typedef B = A;

@B.myValue
void f() {}
''');
  }

  @failingTest
  Future<void> test_annotation_variable() async {
    // TODO(brianwilkerson): Add support for suggesting similar top-level
    //  variables.
    await resolveTestCode('''
const annotation = '';
@anontation
void f() {}
''');
    await assertHasFix('''
const annotation = '';
@annotation
void f() {}
''');
  }

  Future<void> test_class_extends() async {
    await resolveTestCode('''
class MyClass extends BaseClssa {}

class BaseClass {}
''');
    await assertHasFix('''
class MyClass extends BaseClass {}

class BaseClass {}
''');
  }

  Future<void> test_class_fromImport() async {
    await resolveTestCode('''
void f() {
  Stirng s = 'abc';
  print(s);
}
''');
    await assertHasFix('''
void f() {
  String s = 'abc';
  print(s);
}
''');
  }

  Future<void> test_class_fromThisLibrary() async {
    await resolveTestCode('''
class MyClass {}
void f() {
  MyCalss v = null;
  print(v);
}
''');
    await assertHasFix('''
class MyClass {}
void f() {
  MyClass v = null;
  print(v);
}
''');
  }

  Future<void> test_class_implements() async {
    await resolveTestCode('''
class MyClass implements BaseClssa {}

class BaseClass {}
''');
    await assertHasFix('''
class MyClass implements BaseClass {}

class BaseClass {}
''');
  }

  Future<void> test_class_importInPart() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:math';
void f() {
  Randon v = Random();
  print(v);
}
''');
    await assertHasFix('''
part of 'main.dart';
import 'dart:math';
void f() {
  Random v = Random();
  print(v);
}
''');
  }

  Future<void> test_class_importInSiblingPart() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'other.dart';
part 'test.dart';
''');
    newFile(join(testPackageLibPath, 'other.dart'), '''
part of 'main.dart';
import 'dart:math';
''');
    await resolveTestCode('''
part of 'main.dart';
void f() {
  Randon v;
  print(v);
}
''');
    await assertNoFix();
  }

  Future<void> test_class_prefixed() async {
    await resolveTestCode('''
import 'dart:async' as c;
void f() {
  c.Fture v = null;
  print(v);
}
''');
    await assertHasFix('''
import 'dart:async' as c;
void f() {
  c.Future v = null;
  print(v);
}
''');
  }

  Future<void> test_class_prefixed_importInParentPart() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'parent.dart';
''');
    newFile(join(testPackageLibPath, 'parent.dart'), '''
part of 'main.dart';
import 'dart:math' as m;
part 'test.dart';
''');
    await resolveTestCode('''
part of 'parent.dart';
void f() {
  m.Randon v = m.Random();
  print(v);
}
''');
    await assertHasFix('''
part of 'parent.dart';
void f() {
  m.Random v = m.Random();
  print(v);
}
''');
  }

  Future<void> test_class_prefixed_importInPart() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:math' as m;
void f() {
  m.Randon v = m.Random();
  print(v);
}
''');
    await assertHasFix('''
part of 'main.dart';
import 'dart:math' as m;
void f() {
  m.Random v = m.Random();
  print(v);
}
''');
  }

  Future<void> test_class_prefixed_parentDeferred_partNotDeferred() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
import 'dart:math' deferred as m;
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:async' as m;
void f() {
  m.Randon v;
  print(v);
}
''');
    await assertNoFix();
  }

  Future<void> test_class_prefixed_parentPrefixShadowedByDeferred() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
import 'dart:math' as m;
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:async' deferred as m;
void f() {
  m.Randon v;
  print(v);
}
''');
    await assertNoFix(filter: (e) => e.diagnosticCode == diag.undefinedClass);
  }

  Future<void> test_class_with() async {
    await resolveTestCode('''
class MyClass with BaseClssa {}

class BaseClass {}
''');
    await assertHasFix('''
class MyClass with BaseClass {}

class BaseClass {}
''');
  }

  Future<void> test_constant_staticConst() async {
    await resolveTestCode('''
class A {
  static const value = 0;
  static const x = vaule;
}
''');
    await assertHasFix('''
class A {
  static const value = 0;
  static const x = value;
}
''');
  }

  Future<void> test_enum_constant() async {
    await resolveTestCode('''
enum E { ONE }

E e() {
  return E.OEN;
}
''');
    await assertHasFix('''
enum E { ONE }

E e() {
  return E.ONE;
}
''');
  }

  Future<void> test_enum_constant_dotShorthand() async {
    await resolveTestCode('''
enum E { ONE }

E e() {
  return .OEN;
}
''');
    await assertHasFix('''
enum E { ONE }

E e() {
  return .ONE;
}
''');
  }

  Future<void> test_enum_constant_dotShorthand_constant() async {
    await resolveTestCode('''
enum E { ONE }

const E e = .OEN;
''');
    await assertHasFix('''
enum E { ONE }

const E e = .ONE;
''');
  }

  Future<void> test_enum_getter() async {
    await resolveTestCode('''
enum E { ONE }

void f() {
  E.ONE.indxe;
}
''');
    await assertHasFix('''
enum E { ONE }

void f() {
  E.ONE.index;
}
''');
  }

  Future<void> test_enum_method() async {
    await resolveTestCode('''
enum E { ONE }

void f() {
  E.ONE.toStrong();
}
''');
    await assertHasFix('''
enum E { ONE }

void f() {
  E.ONE.toString();
}
''');
  }

  Future<void> test_fieldFormalParameter_external() async {
    await resolveTestCode('''
class C {
  external int one;
  C(this.oen);
}
''');
    await assertNoFix();
  }

  Future<void> test_fieldFormalParameter_getter() async {
    await resolveTestCode('''
class C {
  int get one => 1;
  C(this.oen);
}
''');
    await assertNoFix();
  }

  Future<void> test_fieldFormalParameter_initializer() async {
    await resolveTestCode('''
class C {
  int one;
  C(this.oen): one = 1;
}
''');
    await assertNoFix();
  }

  Future<void> test_fieldFormalParameter_used() async {
    await resolveTestCode('''
class C {
  int one;
  C(this.one, this.oen);
}
''');
    await assertNoFix();
  }

  Future<void> test_fieldFormalParameter_withoutType() async {
    await resolveTestCode('''
class C {
  var one;
  C(this.oen);
}
''');
    await assertHasFix('''
class C {
  var one;
  C(this.one);
}
''');
  }

  Future<void> test_fieldFormalParameter_withType() async {
    await resolveTestCode('''
class C {
  int one = 1;
  var done = '';
  C(String this.on);
}
''');
    await assertHasFix('''
class C {
  int one = 1;
  var done = '';
  C(String this.done);
}
''');
  }

  Future<void> test_function_fromImport() async {
    await resolveTestCode('''
void f() {
  pritn(0);
}
''');
    await assertHasFix('''
void f() {
  print(0);
}
''');
  }

  Future<void> test_function_importInParentPart() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'parent.dart';
''');
    newFile(join(testPackageLibPath, 'parent.dart'), '''
part of 'main.dart';
import 'dart:math';
part 'test.dart';
''');
    await resolveTestCode('''
part of 'parent.dart';
void f() {
  sqr(4);
}
''');
    await assertHasFix('''
part of 'parent.dart';
void f() {
  sqrt(4);
}
''');
  }

  Future<void> test_function_importInPart() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:math';
void f() {
  sqr(4);
}
''');
    await assertHasFix('''
part of 'main.dart';
import 'dart:math';
void f() {
  sqrt(4);
}
''');
  }

  Future<void> test_function_prefixed_fromImport() async {
    await resolveTestCode('''
import 'dart:core' as c;
void f() {
  c.prnt(42);
}
''');
    await assertHasFix('''
import 'dart:core' as c;
void f() {
  c.print(42);
}
''');
  }

  Future<void> test_function_prefixed_ignoreLocal() async {
    await resolveTestCode('''
import 'dart:async' as c;
void f() {
  c.f();
}
''');
    await assertNoFix();
  }

  Future<void> test_function_prefixed_importInPart() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:math' as m;
void f() {
  m.sqr(4);
}
''');
    await assertHasFix('''
part of 'main.dart';
import 'dart:math' as m;
void f() {
  m.sqrt(4);
}
''');
  }

  Future<void>
  test_function_prefixed_parentPartPrefixShadowedByDeferred() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'parent.dart';
''');
    newFile(join(testPackageLibPath, 'parent.dart'), '''
part of 'main.dart';
import 'dart:math' as m;
part 'test.dart';
''');
    await resolveTestCode('''
part of 'parent.dart';
import 'dart:async' deferred as m;
void f() {
  m.sqr(4);
}
''');
    await assertNoFix();
  }

  Future<void> test_function_prefixed_parentPrefixShadowedByDeferred() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
import 'dart:math' as m;
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:async' deferred as m;
void f() {
  m.sqr(4);
}
''');
    await assertNoFix();
  }

  Future<void> test_function_prefixed_reference_fromImport() async {
    await resolveTestCode('''
import 'dart:core' as c;
void f() {
  c.prnt;
}
''');
    await assertHasFix('''
import 'dart:core' as c;
void f() {
  c.print;
}
''');
  }

  Future<void> test_function_prefixed_reference_ignoreLocal() async {
    await resolveTestCode('''
import 'dart:async' as c;
void myFunction() {}
void f() {
  c.myFuntcion;
}
''');
    await assertNoFix();
  }

  Future<void> test_function_prefixed_reference_ignoreUnprefixedImport() async {
    newFile('$testPackageLibPath/a.dart', '''
void myFunction() {}
''');
    await resolveTestCode('''
import 'dart:async' as c;
import 'a.dart';
void f() {
  c.myFuntcion;
}
''');
    await assertNoFix();
  }

  Future<void> test_function_prefixed_reference_importInPart() async {
    newFile(join(testPackageLibPath, 'main.dart'), '''
part 'test.dart';
''');
    await resolveTestCode('''
part of 'main.dart';
import 'dart:math' as m;
void f() {
  print(m.sqr);
}
''');
    await assertHasFix('''
part of 'main.dart';
import 'dart:math' as m;
void f() {
  print(m.sqrt);
}
''');
  }

  Future<void> test_function_thisLibrary() async {
    await resolveTestCode('''
myFunction() {}
void f() {
  myFuntcion();
}
''');
    await assertHasFix('''
myFunction() {}
void f() {
  myFunction();
}
''');
  }

  Future<void> test_function_unqualified_annotation() async {
    await resolveTestCode('''
void myFunction() {}

@myFuntcion
void f() {}
''');
    await assertNoFix();
  }

  Future<void> test_function_unqualified_compoundAssignment() async {
    await resolveTestCode('''
void myFunction() {}

void f() {
  myFuntcion += 1;
}
''');
    await assertNoFix();
  }

  Future<void> test_function_unqualified_postfixIncrement() async {
    await resolveTestCode('''
void myFunction() {}

void f() {
  myFuntcion++;
}
''');
    await assertNoFix();
  }

  Future<void> test_function_unqualified_reference() async {
    await resolveTestCode('''
void myFunction() {}

void f() {
  myFuntcion;
}
''');
    await assertHasFix('''
void myFunction() {}

void f() {
  myFunction;
}
''');
  }

  Future<void> test_getter_hint() async {
    await resolveTestCode('''
class A {
  int myField = 0;
}
void f(A a) {
  var x = a;
  print(x.myFild);
}
''');
    await assertHasFix('''
class A {
  int myField = 0;
}
void f(A a) {
  var x = a;
  print(x.myField);
}
''');
  }

  Future<void> test_getter_override() async {
    await resolveTestCode('''
extension E on int {
  int get myGetter => 0;
}
void f() {
  E(1).myGeter;
}
''');
    await assertHasFix('''
extension E on int {
  int get myGetter => 0;
}
void f() {
  E(1).myGetter;
}
''');
  }

  Future<void> test_getter_qualified() async {
    await resolveTestCode('''
class A {
  int myField = 0;
}
void f(A a) {
  print(a.myFild);
}
''');
    await assertHasFix('''
class A {
  int myField = 0;
}
void f(A a) {
  print(a.myField);
}
''');
  }

  Future<void> test_getter_qualified_invoked_functionType() async {
    await resolveTestCode('''
class A {
  void Function() callback = () {};
}
void f(A a) {
  a.callbak();
}
''');
    await assertHasFix('''
class A {
  void Function() callback = () {};
}
void f(A a) {
  a.callback();
}
''');
  }

  Future<void> test_getter_qualified_invoked_notInvocable() async {
    await resolveTestCode('''
class A {
  int count = 0;
}
void f(A a) {
  a.coun();
}
''');
    await assertNoFix();
  }

  Future<void> test_getter_qualified_invoked_targetIsNotThis() async {
    await resolveTestCode('''
class A {}
class B {
  void Function() callback = () {};
  void f(A a) {
    a.callbak();
  }
}
''');
    await assertNoFix();
  }

  Future<void> test_getter_qualified_static() async {
    await resolveTestCode('''
class A {
  static int MY_NAME = 1;
}
void f() {
  A.MY_NAM;
}
''');
    await assertHasFix('''
class A {
  static int MY_NAME = 1;
}
void f() {
  A.MY_NAME;
}
''');
  }

  Future<void> test_getter_qualified_static_dotShorthand() async {
    await resolveTestCode('''
class A {
  static int MY_NAME = 1;
}
A f() {
  return .MY_NAM;
}
''');
    await assertHasFix('''
class A {
  static int MY_NAME = 1;
}
A f() {
  return .MY_NAME;
}
''');
  }

  Future<void> test_getter_static() async {
    await resolveTestCode('''
extension E on int {
  static int get myGetter => 0;
}
void f() {
  E.myGeter;
}
''');
    await assertHasFix('''
extension E on int {
  static int get myGetter => 0;
}
void f() {
  E.myGetter;
}
''');
  }

  Future<void> test_getter_unqualified() async {
    await resolveTestCode('''
class A {
  int myField = 0;
  void f() {
    print(myFild);
  }
}
''');
    await assertHasFix('''
class A {
  int myField = 0;
  void f() {
    print(myField);
  }
}
''');
  }

  Future<void> test_getter_unqualified_invoked_callMethod() async {
    await resolveTestCode('''
class A {
  B handler = B();
  void f() {
    handlr();
  }
}
class B {
  void call() {}
}
''');
    await assertHasFix('''
class A {
  B handler = B();
  void f() {
    handler();
  }
}
class B {
  void call() {}
}
''');
  }

  Future<void> test_getter_unqualified_invoked_functionType() async {
    await resolveTestCode('''
class A {
  void Function() get callback => () {};
  void f() {
    callbak();
  }
}
''');
    await assertHasFix('''
class A {
  void Function() get callback => () {};
  void f() {
    callback();
  }
}
''');
  }

  Future<void> test_getter_unqualified_invoked_notInvocable() async {
    await resolveTestCode('''
class A {
  int count = 0;
  void f() {
    coun();
  }
}
''');
    await assertNoFix();
  }

  Future<void> test_getter_unqualified_invoked_nullableFunctionType() async {
    await resolveTestCode('''
class A {
  void Function()? callback;
  void f() {
    callbak();
  }
}
''');
    await assertNoFix();
  }

  Future<void> test_getterSetter_qualified() async {
    await resolveTestCode('''
class A {
  int get foo => 0;
  set foo(int _) {}
}

void f(A a) {
  a.foo2 += 2;
}
''');
    await assertHasFix('''
class A {
  int get foo => 0;
  set foo(int _) {}
}

void f(A a) {
  a.foo += 2;
}
''');
  }

  Future<void> test_getterSetter_qualified_static() async {
    await resolveTestCode('''
class A {
  static int get foo => 0;
  static set foo(int _) {}
}

void f() {
  A.foo2 += 2;
}
''');
    await assertHasFix('''
class A {
  static int get foo => 0;
  static set foo(int _) {}
}

void f() {
  A.foo += 2;
}
''');
  }

  Future<void> test_getterSetter_unqualified() async {
    await resolveTestCode('''
class A {
  int get foo => 0;
  set foo(int _) {}

  void f() {
    foo2 += 2;
  }
}
''');
    await assertHasFix('''
class A {
  int get foo => 0;
  set foo(int _) {}

  void f() {
    foo += 2;
  }
}
''');
  }

  Future<void> test_method_ignoreOperators() async {
    await resolveTestCode('''
void f(Object object) {
  object.then();
}
''');
    await assertNoFix();
  }

  Future<void> test_method_override() async {
    await resolveTestCode('''
extension E on int {
  int myMethod() => 0;
}
void f() {
  E(1).myMetod();
}
''');
    await assertHasFix('''
extension E on int {
  int myMethod() => 0;
}
void f() {
  E(1).myMethod();
}
''');
  }

  Future<void> test_method_qualified() async {
    await resolveTestCode('''
class A {
  myMethod() {}
}
void f() {
  A a = new A();
  a.myMehtod();
}
''');
    await assertHasFix('''
class A {
  myMethod() {}
}
void f() {
  A a = new A();
  a.myMethod();
}
''');
  }

  Future<void> test_method_static() async {
    await resolveTestCode('''
extension E on int {
  static int myMethod() => 0;
}
void f() {
  E.myMetod();
}
''');
    await assertHasFix('''
extension E on int {
  static int myMethod() => 0;
}
void f() {
  E.myMethod();
}
''');
  }

  Future<void> test_method_static_dotShorthand_class() async {
    await resolveTestCode('''
class E {
  static E myMethod() => E();
}
E f() {
  return .myMehod();
}
''');
    await assertHasFix('''
class E {
  static E myMethod() => E();
}
E f() {
  return .myMethod();
}
''');
  }

  Future<void> test_method_static_dotShorthand_extensionType() async {
    await resolveTestCode('''
extension type E(int x) {
  static E myMethod() => E(1);
}
E f() {
  return .myMehod();
}
''');
    await assertHasFix('''
extension type E(int x) {
  static E myMethod() => E(1);
}
E f() {
  return .myMethod();
}
''');
  }

  Future<void> test_method_unqualified_superClass() async {
    await resolveTestCode('''
class A {
  myMethod() {}
}
class B extends A {
  void f() {
    myMehtod();
  }
}
''');
    await assertHasFix('''
class A {
  myMethod() {}
}
class B extends A {
  void f() {
    myMethod();
  }
}
''');
  }

  Future<void> test_method_unqualified_thisClass() async {
    await resolveTestCode('''
class A {
  myMethod() {}
  void f() {
    myMehtod();
  }
}
''');
    await assertHasFix('''
class A {
  myMethod() {}
  void f() {
    myMethod();
  }
}
''');
  }

  Future<void> test_setter_hint() async {
    await resolveTestCode('''
class A {
  int myField = 0;
}
void f(A a) {
  var x = a;
  x.myFild = 42;
}
''');
    await assertHasFix('''
class A {
  int myField = 0;
}
void f(A a) {
  var x = a;
  x.myField = 42;
}
''');
  }

  Future<void> test_setter_override() async {
    await resolveTestCode('''
extension E on int {
  void set mySetter(int i) {}
}
void f() {
  E(1).mySeter = 0;
}
''');
    await assertHasFix('''
extension E on int {
  void set mySetter(int i) {}
}
void f() {
  E(1).mySetter = 0;
}
''');
  }

  Future<void> test_setter_qualified() async {
    await resolveTestCode('''
class A {
  int myField = 0;
}
void f(A a) {
  a.myFild = 42;
}
''');
    await assertHasFix('''
class A {
  int myField = 0;
}
void f(A a) {
  a.myField = 42;
}
''');
  }

  Future<void> test_setter_static() async {
    await resolveTestCode('''
extension E on int {
  static void set mySetter(int i) {}
}
void f() {
  E.mySeter = 0;
}
''');
    await assertHasFix('''
extension E on int {
  static void set mySetter(int i) {}
}
void f() {
  E.mySetter = 0;
}
''');
  }

  Future<void> test_setter_unqualified() async {
    await resolveTestCode('''
class A {
  int myField = 0;
  void f() {
    myFild = 42;
  }
}
''');
    await assertHasFix('''
class A {
  int myField = 0;
  void f() {
    myField = 42;
  }
}
''');
  }

  Future<void> test_super_formal_parameter() async {
    await resolveTestCode('''
class A {
  A({int? one});
}

class B extends A {
  B({super.oen});
}
''');
    await assertHasFix('''
class A {
  A({int? one});
}

class B extends A {
  B({super.one});
}
''');
  }

  Future<void> test_super_formal_parameter_initializer() async {
    await resolveTestCode('''
class A {
  A.n1({int? one});
}

class B extends A {
  B.n2({super.oen}) : super.n1();
}
''');
    await assertHasFix('''
class A {
  A.n1({int? one});
}

class B extends A {
  B.n2({super.one}) : super.n1();
}
''');
  }

  Future<void> test_super_formal_parameter_initializer_named() async {
    await resolveTestCode('''
class A {
  A(int? one, {int? done});
}

class B extends A {
  B.n({super.ne}) : super(1);
}
''');
    await assertHasFix('''
class A {
  A(int? one, {int? done});
}

class B extends A {
  B.n({super.done}) : super(1);
}
''');
  }

  Future<void> test_super_formal_parameter_name_empty() async {
    await resolveTestCode('''
class A {
  A(int? one, {int? done});
}

class B extends A {
  B(super.one, {super.ne});
}
''');
    await assertHasFix('''
class A {
  A(int? one, {int? done});
}

class B extends A {
  B(super.one, {super.done});
}
''');
  }

  Future<void> test_super_formal_parameter_named() async {
    await resolveTestCode('''
class A {
  A({int? one});
}

class B extends A {
  B.n({super.oen});
}
''');
    await assertHasFix('''
class A {
  A({int? one});
}

class B extends A {
  B.n({super.one});
}
''');
  }

  Future<void> test_super_formal_parameter_used() async {
    await resolveTestCode('''
class A {
  A({int? one, int? done});
}

class B extends A {
  B({super.one, super.ne});
}
''');
    await assertHasFix('''
class A {
  A({int? one, int? done});
}

class B extends A {
  B({super.one, super.done});
}
''');
  }
}
