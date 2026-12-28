// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(WrongNumberOfTypeArgumentsExtensionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class WrongNumberOfTypeArgumentsExtensionTest extends PubPackageResolutionTest {
  test_constructorInvocation_notGeneric() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E<int>.named();
// ^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 0 type parameters, but 1 type arguments were given.
}
''');
  }

  test_constructorInvocation_tooMany() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E<int, int>.named(0);
// ^^^^^^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 1 type parameters, but 2 type arguments were given.
}
''');
  }

  test_constructorInvocation_tooMany_undefinedConstructor() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E<int, int>.foo();
// ^^^^^^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 1 type parameters, but 2 type arguments were given.
//            ^^^
// [diag.newWithUndefinedConstructorInExtension] The extension 'E' doesn't have a constructor named 'foo'.
}
''');
  }

  test_constructorTearOff_notGeneric() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named(int a) => throw 0;
}

void f() {
  E<int>.named;
// ^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 0 type parameters, but 1 type arguments were given.
}
''');
  }

  test_notGeneric() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E on int {
  void foo() {}
}

void f() {
  E<int>(0).foo();
// ^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 0 type parameters, but 1 type arguments were given.
}
''');

    var node = result.findNode.extensionOverride2('E<int>');
    assertResolvedNodeText(node, r'''
ExtensionOverride2
  name: E
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@extension::E
  extendedType: int
''');
  }

  test_redirection() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.other();
  factory A.redirected() = E<T, T>.named;
//                          ^^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 1 type parameters, but 2 type arguments were given.
}

extension E<T> on A<T> {
  factory named() => throw 0;
  factory () => throw 0;
}
''');
  }

  test_tooFew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E<S, T> on int {
  void foo() {}
}

void f() {
  E<bool>(0).foo();
// ^^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 2 type parameters, but 1 type arguments were given.
}
''');

    var node = result.findNode.extensionOverride2('E<bool>');
    assertResolvedNodeText(node, r'''
ExtensionOverride2
  name: E
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: bool
        element: dart:core::@class::bool
        type: bool
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@extension::E
  extendedType: int
  typeArgumentTypes
    dynamic
    dynamic
''');
  }

  test_tooMany() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E<T> on int {
  void foo() {}
}

void f() {
  E<bool, int>(0).foo();
// ^^^^^^^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 1 type parameters, but 2 type arguments were given.
}
''');

    var node = result.findNode.extensionOverride2('E<bool, int>');
    assertResolvedNodeText(node, r'''
ExtensionOverride2
  name: E
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: bool
        element: dart:core::@class::bool
        type: bool
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@extension::E
  extendedType: int
  typeArgumentTypes
    dynamic
''');
  }
}
