// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RedirectToMissingConstructorTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class RedirectToMissingConstructorTest extends PubPackageResolutionTest {
  test_extensionName() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.other();
  factory A.redirected() = E.foo;
//                         ^^^^^
// [diag.redirectToMissingConstructor] The constructor 'E.foo' couldn't be found in 'E'.
}

extension E<T> on A<T> {
  factory named() => throw 0;
  factory () => throw 0;
}
''');
  }

  test_extensionName_invalidExtendedType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A.other();
  factory A.redirected() = E.foo;
//                         ^^^^^
// [diag.redirectToMissingConstructor] The constructor 'E.foo' couldn't be found in 'E'.
}

extension E on Undefined {}
//             ^^^^^^^^^
// [diag.undefinedClass] Undefined class 'Undefined'.
''');
  }

  test_extensionName_onTypeParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A.other();
  factory A.redirected() = E.foo;
//                         ^^^^^
// [diag.redirectToMissingConstructor] The constructor 'E.foo' couldn't be found in 'E'.
}

extension E<T> on T {
  static A foo() => A.other();
}
''');
  }

  test_extensionName_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E1<V> on A<List<V>> {}

extension E2 on A<List<int>> {
  factory redirected() = E1<int>.foo;
//                       ^^^^^^^^^^^
// [diag.redirectToMissingConstructor] The constructor 'E1<int>.foo' couldn't be found in 'E1'.
}
''');
  }

  test_extensionName_withTypeArguments_invalid() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A.other();
  factory A.redirected() = E<Undefined>.foo;
//                         ^^^^^^^^^^^^^^^^
// [diag.redirectToMissingConstructor] The constructor 'E<Undefined>.foo' couldn't be found in 'E'.
//                           ^^^^^^^^^
// [diag.nonTypeAsTypeArgument] The name 'Undefined' isn't a type, so it can't be used as a type argument.
}

extension E<T> on T {}
''');
  }

  test_extensionName_withTypeArguments_wrongNumber() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.other();
  factory A.redirected() = E<int, int>.foo;
//                         ^^^^^^^^^^^^^^^
// [diag.redirectToMissingConstructor] The constructor 'E<int, int>.foo' couldn't be found in 'E'.
//                          ^^^^^^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 1 type parameters, but 2 type arguments were given.
}

extension E<T> on A<T> {}
''');
  }

  test_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A implements B{
  A() {}
}
class B {
  factory B() = A.name;
//              ^^^^^^
// [diag.redirectToMissingConstructor] The constructor 'A.name' couldn't be found in 'A'.
}''');
  }

  test_onDeclaration() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.other();
  factory A.redirected() = A<T>.foo;
//                         ^^^^^^^^
// [diag.redirectToMissingConstructor] The constructor 'A<T>.foo' couldn't be found in 'A<T>'.
}

extension E<T> on A<T> {
  factory named() => throw 0;
  factory () => throw 0;
}
''');
  }

  test_onDeclaration_staticMembers() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A.other();
  factory A.redirected() = A.foo;
//                         ^^^^^
// [diag.redirectToMissingConstructor] The constructor 'A.foo' couldn't be found in 'A'.
}

extension E1 on A {
  static int foo = 0;
}

extension E2 on A {
  static void foo() {}
}
''');
  }

  test_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A implements B{
  A.name() {}
}
class B {
  factory B() = A;
//              ^
// [diag.redirectToMissingConstructor] The constructor 'A' couldn't be found in 'A'.
}''');
  }
}
