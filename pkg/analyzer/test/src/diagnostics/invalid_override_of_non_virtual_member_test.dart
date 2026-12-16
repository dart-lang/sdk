// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(InvalidOverrideOfNonVirtualMemberTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class InvalidOverrideOfNonVirtualMemberTest extends PubPackageResolutionTest {
  @override
  void setUp() {
    super.setUp();
    writeTestPackageConfigWithMeta();
  }

  test_class_abstractField_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  int f = 0;
}

abstract class B extends A {
  @override
  abstract int f;
}
''');
  }

  test_class_abstractGetter_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  int get f => 0;
}

abstract class B extends A {
  @override
  int get f;
}
''');
  }

  test_class_abstractMethod_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

abstract class B extends A {
  @override
  void f();
}
''');
  }

  test_class_abstractSetter_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  set f(int v) {}
}

abstract class B extends A {
  @override
  set f(int v);
}
''');
  }

  test_class_extends_indirectSubclass_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

class B extends A {
  @override
  void f() {}
//     ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'A' and can't be overridden in subclasses.
}

class C extends B {
  @override
  void f() {}
//     ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'A' and can't be overridden in subclasses.
}
''');
  }

  test_class_extends_withMixin_abstractField() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Father {
  @nonVirtual
  int g = 0;
}

mixin Neighbor {
  abstract int g;
}

class Son extends Father with Neighbor {}
''');
  }

  test_class_extends_withMixin_abstractMethod() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Father {
  @nonVirtual
  void doSomething() {}
}

mixin Neighbor {
  void doSomething();
}

class Son extends Father with Neighbor {}
''');
  }

  test_class_extends_withMixin_abstractMethod_overriddenInSubclass() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Father {
  @nonVirtual
  void doSomething() {}
}

mixin Neighbor {
  void doSomething();
}

class Son extends Father with Neighbor {
  @override
  void doSomething() {}
//     ^^^^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.
}
''');
  }

  test_class_extends_withMixin_field() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Father {
  @nonVirtual
  int g = 0;
}

mixin Neighbor {
  int g = 1;
}

class Son extends Father with Neighbor {}
//                            ^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'Father' and can't be overridden in subclasses.
''');
  }

  test_class_extends_withMixin_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

base class Father {
  @nonVirtual
  void doSomething() {}
}

mixin Neighbor {
  @mustCallSuper
  void doSomething() {}
}

base class Son extends Father with Neighbor {}
//                                 ^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.
''');
  }

  test_class_extends_withMixin_method_andSubclassOverrides() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

base class Father {
  @nonVirtual
  void doSomething() {}
}

mixin Neighbor {
  @mustCallSuper
  void doSomething() {}
}

base class Son extends Father with Neighbor {
//                                 ^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.
  @override
  void doSomething() {
//     ^^^^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.
    super.doSomething();
  }
}
''');
  }

  test_class_extends_withMixin_method_otherLibraryPrivate() async {
    newFile('$testPackageLibPath/a.dart', r'''
mixin Neighbor {
  void _doSomething() {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
import 'a.dart';

class Father {
  @nonVirtual
  void _doSomething() {}
}

class Son extends Father with Neighbor {
  void _doSomething() {}
//     ^^^^^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member '_doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.
}

void f(Father father, Son son) {
  father._doSomething();
  son._doSomething();
}
''');
  }

  test_class_extends_withMixin_method_sameLibraryPrivate() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Father {
  @nonVirtual
  void _doSomething() {}
}

mixin Neighbor {
  void _doSomething() {}
}

class Son extends Father with Neighbor {}
//                            ^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member '_doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.

void f(Father father, Son son) {
  father._doSomething();
  son._doSomething();
}
''');
  }

  test_class_extends_withMixin_mixinClass() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Father {
  @nonVirtual
  void doSomething() {}
}

mixin class Neighbor {
  void doSomething() {}
}

class Son extends Father with Neighbor {}
//                            ^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.
''');
  }

  test_class_extends_withMixin_mixinClassApplication() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Father {
  @nonVirtual
  void doSomething() {}
}

mixin M {
  void doSomething() {}
}

mixin class Neighbor = Object with M;

class Son extends Father with Neighbor {}
//                            ^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.
''');
  }

  test_class_extends_withMixin_mixinClassApplication_subclassOverrides() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M {
  @nonVirtual
  void doSomething() {}
}

mixin class Neighbor = Object with M;

class Son with Neighbor {
  @override
  void doSomething() {}
//     ^^^^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'doSomething' is declared non-virtual in 'M' and can't be overridden in subclasses.
}
''');
  }

  test_class_extends_withMultipleMixins() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M1 {
  @nonVirtual
  void f() {}
}

mixin M2 {
  void f() {}
}

class B with M1, M2 {}
//               ^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'M1' and can't be overridden in subclasses.
''');
  }

  test_class_extends_withMultipleMixins_reversed_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M1 {
  @nonVirtual
  void f() {}
}

mixin M2 {
  void f() {}
}

class B with M2, M1 {}
''');
  }

  test_class_extends_withSameMixinTwice_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M {
  @nonVirtual
  void f() {}
}

class A with M {}

class B extends A with M {}
''');
  }

  test_class_field() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  int g = 0;
}

class B extends C  {
  @override
  int g = 0;
//    ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_field_2() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  int g = 0;
}

class B extends C  {
  int g = 0, h = 1;
//    ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_field_overriddenByGetter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  int g = 0;
}

class B extends C  {
  @override
  int get g => 0;
//        ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_field_overriddenBySetter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  int g = 0;
}

class B extends C  {
  @override
  set g(int v) {}
//    ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_getter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  int get g => 0;
}

class B extends C  {
  @override
  int get g => 0;
//        ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_getter_overriddenByField() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  int get g => 0;
}

class B extends C  {
  @override
  int g = 0;
//    ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_implements_getter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  int get g => 0;
}

class B implements C  {
  @override
  int get g => 0; //OK
}
''');
  }

  test_class_implements_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  void f() {}
}

class B implements C  {
  @override
  void f() {} //OK
}
''');
  }

  test_class_implements_thenExtends_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

class B implements A {
  @override
  void f() {}
}

class C extends B {
  @override
  void f() {}
}
''');
  }

  test_class_implements_withMixinOn_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

class B implements A {
  @override
  void f() {}
}

mixin M on A {}

class C extends B with M {
  @override
  void f() {}
}
''');
  }

  test_class_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  void f() {}
}

class B extends C  {
  @override
  void f() {}
//     ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_method_covariantInInterface() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void foo(int x) {}
}

abstract class I {
  void foo(covariant num x);
}

class B extends A implements I {}

class C extends B {
  @override
  void foo(int x) {}
//     ^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'foo' is declared non-virtual in 'A' and can't be overridden in subclasses.
}
''');
  }

  test_class_operator_unaryMinus() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  C operator -() => this;
}

class B extends C {
  @override
  B operator -() => this;
//           ^
// [diag.invalidOverrideOfNonVirtualMember] The member '-' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_operator_unaryMinus_binaryMinusOk() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  C operator -() => this;
}

class B extends C {
  B operator -(int other) => this;
}
''');
  }

  test_class_primaryConstructor_declaringParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  final int g = 0;
}

class B(final int g) extends C;
//                ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
''');
  }

  test_class_primaryConstructor_declaringParameter_finalSetter_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  set g(int v) {}
}

class B(final int g) extends C;
''');
  }

  test_class_primaryConstructor_declaringParameter_varSetter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  set g(int v) {}
}

class B(var int g) extends C;
//              ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
''');
  }

  test_class_setter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  set g(int v) {}
}

class B extends C  {
  @override
  set g(int v) {}
//    ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_setter_overriddenByField() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  set g(int v) {}
}

class B extends C  {
  @override
  int g = 0;
//    ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'C' and can't be overridden in subclasses.
}
''');
  }

  test_class_setter_overriddenByFinalField_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @nonVirtual
  set g(int v) {}
}

class B extends C {
  final int g = 0;
}
''');
  }

  test_classTypeAlias_extends_withMixin() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Father {
  @nonVirtual
  void doSomething() {}
}

mixin Neighbor {
  void doSomething() {}
}

class Son = Father with Neighbor;
//                      ^^^^^^^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'doSomething' is declared non-virtual in 'Father' and can't be overridden in subclasses.
''');
  }

  test_enum_withMixin_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M {
  @nonVirtual
  void f() {}
}

enum E with M {
  a;

  @override
  void f() {}
//     ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'M' and can't be overridden in subclasses.
}
''');
  }

  test_enum_withMultipleMixins() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M1 {
  @nonVirtual
  void f() {}
}

mixin M2 {
  void f() {}
}

enum E with M1, M2 { a; }
//              ^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'M1' and can't be overridden in subclasses.
''');
  }

  test_extensionType_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

extension type E(A a) implements A {
  void f() {}
}
''');
  }

  test_mixin_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M {
  @nonVirtual
  void f() {}
}

class B with M {
  @override
  void f() {}
//     ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'M' and can't be overridden in subclasses.
}
''');
  }

  test_mixin_on_class_method_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

mixin M on A {
  @override
  void f() {}
}
''');
  }

  test_mixin_on_class_method_withMixin() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

mixin M on A {
  @override
  void f() {}
}

class B extends A with M {}
//                     ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'A' and can't be overridden in subclasses.
''');
  }

  test_mixin_on_class_method_withMixin_implements_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

class B implements A {
  @override
  void f() {}
}

mixin M on A {
  @override
  void f() {}
}

class C extends B with M {}
''');
  }

  test_mixin_on_class_method_withMixin_otherLibrary() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageLibPath/a.dart'): r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

mixin M on A {
  @override
  void f() {}
}
''',
      testFile: r'''
import 'a.dart';

class B extends A with M {}
//                     ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'A' and can't be overridden in subclasses.
''',
    });
  }

  test_mixin_on_indirectClass_method_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @nonVirtual
  void f() {}
}

abstract class B extends A {}

mixin M on B {
  @override
  void f() {}
}
''');
  }

  test_mixin_on_mixin_method_ok() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M1 {
  @nonVirtual
  void f() {}
}

mixin M2 on M1 {
  @override
  void f() {}
}
''');
  }

  test_mixin_on_mixin_method_withMixin() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M1 {
  @nonVirtual
  void f() {}
}

mixin M2 on M1 {
  @override
  void f() {}
}

class C with M1, M2 {}
//               ^^
// [diag.invalidOverrideOfNonVirtualMember] The member 'f' is declared non-virtual in 'M1' and can't be overridden in subclasses.
''');
  }

  test_mixin_setter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

mixin M {
  @nonVirtual
  set g(int v) {}
}

class B with M {
  @override
  set g(int v) {}
//    ^
// [diag.invalidOverrideOfNonVirtualMember] The member 'g' is declared non-virtual in 'M' and can't be overridden in subclasses.
}
''');
  }
}
