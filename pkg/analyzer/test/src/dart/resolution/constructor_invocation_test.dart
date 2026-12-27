// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConstructorInvocationResolutionTest);
    defineReflectiveTests(
      ConstructorInvocationResolutionTest_beforeConstructorTearoffs,
    );
    defineReflectiveTests(
      ConstructorInvocationResolutionTest_BeforePrivateNamedParameters,
    );
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ConstructorInvocationResolutionTest extends PubPackageResolutionTest
    with ConstructorInvocationTestCases {
  test_error_wrongNumberOfTypeArgumentsConstructor_implicitNew_instantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Foo<X> {
  Foo.bar();
}

void f() {
  Foo<int>.bar<int>();
//            ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'Foo.bar' doesn't have type parameters.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: Foo
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::Foo
      type: Foo<int>
    selector: ConstructorSelector
      period: .
      name2: bar
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::bar
      substitution: {X: int}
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
    rightParenthesis: )
  staticType: Foo<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: Foo
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::Foo
      type: Foo<int>
    period: .
    name: SimpleIdentifier
      token: bar
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::Foo::@constructor::bar
        substitution: {X: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::bar
      substitution: {X: int}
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
    rightParenthesis: )
  staticType: Foo<int>
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_implicitNew_instantiated_prefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class Foo<X> {
  Foo.bar();
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.Foo<int>.bar<int>();
//              ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'p.Foo.bar' doesn't have type parameters.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: Foo
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::Foo
      type: Foo<int>
    selector: ConstructorSelector
      period: .
      name2: bar
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::Foo::@constructor::bar
      substitution: {X: int}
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
    rightParenthesis: )
  staticType: Foo<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: Foo
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::Foo
      type: Foo<int>
    period: .
    name: SimpleIdentifier
      token: bar
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::Foo::@constructor::bar
        substitution: {X: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::Foo::@constructor::bar
      substitution: {X: int}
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
    rightParenthesis: )
  staticType: Foo<int>
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_implicitNew_instantiated_typeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Foo<X> {
  Foo.bar();
}

typedef A<X> = Foo<X>;

void f() {
  A<int>.bar<int>();
//          ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'A.bar' doesn't have type parameters.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::A
      type: Foo<int>
    selector: ConstructorSelector
      period: .
      name2: bar
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::bar
      substitution: {X: int}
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
    rightParenthesis: )
  staticType: Foo<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::A
      type: Foo<int>
    period: .
    name: SimpleIdentifier
      token: bar
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::Foo::@constructor::bar
        substitution: {X: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::bar
      substitution: {X: int}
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
    rightParenthesis: )
  staticType: Foo<int>
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_implicitNew_instantiated_typeExtension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Foo<X> {}

extension on Type {
  void bar<T>() {}
//     ^^^
// [diag.unusedElement] The declaration 'bar' isn't referenced.
}

void f() {
  Foo<int>.bar<int>();
//         ^^^
// [diag.newWithUndefinedConstructor] The class 'Foo' doesn't have a constructor named 'bar'.
//            ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'Foo.bar' doesn't have type parameters.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: Foo
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::Foo
      type: Foo<int>
    selector: ConstructorSelector
      period: .
      name2: bar
    element: <null>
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
    rightParenthesis: )
  staticType: Foo<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: Foo
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::Foo
      type: Foo<int>
    period: .
    name: SimpleIdentifier
      token: bar
      element: <null>
      staticType: null
    element: <null>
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
    rightParenthesis: )
  staticType: Foo<int>
''');
  }

  test_functionTypeAlias_noPrefix_instantiated() async {
    var result = await resolveTestCodeWithDiagnostics('''
typedef Fn<T> = void Function(T);

void bar() {
  Fn<int>.foo();
//        ^^^
// [diag.newWithUndefinedConstructorNoConstructors] The type alias 'Fn' doesn't have a constructor named 'foo'.
}

extension E on Type {
  void foo() {}
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: Fn
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::Fn
      type: void Function(int)
        alias: <testLibrary>::@typeAlias::Fn
          typeArguments
            int
    selector: ConstructorSelector
      period: .
      name2: foo
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: Fn
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::Fn
      type: void Function(int)
        alias: <testLibrary>::@typeAlias::Fn
          typeArguments
            int
    period: .
    name: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_functionTypeAlias_withPrefix_instantiated() async {
    newFile('$testPackageLibPath/a.dart', '''
typedef Fn<T> = void Function(T);
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;

void bar() {
  a.Fn<int>.foo();
//          ^^^
// [diag.newWithUndefinedConstructorNoConstructors] The type alias 'a.Fn' doesn't have a constructor named 'foo'.
}

extension E on Type {
  void foo() {}
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
      name: Fn
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@typeAlias::Fn
      type: void Function(int)
        alias: package:test/a.dart::@typeAlias::Fn
          typeArguments
            int
    selector: ConstructorSelector
      period: .
      name2: foo
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
      name: Fn
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@typeAlias::Fn
      type: void Function(int)
        alias: package:test/a.dart::@typeAlias::Fn
          typeArguments
            int
    period: .
    name: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_onDeclaration_class_abstract_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A {
  A._();
}

extension E on A {
  factory named() => throw 0;
  factory () => throw 0;
}

void f() {
  A.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_abstract_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A {
  A._();
}

extension E on A {
  factory named() => throw 0;
  factory () => throw 0;
}

void f() {
  A();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_generic_named_genericTypeAlias() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

typedef X<T> = A<T, int>;

void f() {
  X.named(0);
//  ^^^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'named'.
}
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_generic_named_withTypeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  A<num, int>.named(0);
//            ^^^^^
// [diag.newWithUndefinedConstructor] The class 'A' doesn't have a constructor named 'named'.
}
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_named() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  A.named(0);
//  ^^^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'named'.
}
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_named_explicitConst() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  const A.named(0);
//        ^^^^^
// [diag.constWithUndefinedConstructor] The class 'A' doesn't have a constant constructor 'named'.
}
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_named_explicitNew() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  new A.named(0);
//      ^^^^^
// [diag.newWithUndefinedConstructor] The class 'A' doesn't have a constructor named 'named'.
}
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_unnamed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  A(0);
//^
// [diag.newWithUndefinedConstructorDefault] The class 'A' doesn't have an unnamed constructor.
}
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_unnamedViaNew() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  A.new(0);
//  ^^^
// [diag.newWithUndefinedConstructorDefault] The class 'A' doesn't have an unnamed constructor.
}
''');
  }

  test_onDeclaration_class_generic_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, List<V>> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<int, List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<int, List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
''');
  }

  test_onDeclaration_class_generic_named_contextType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, List<V>> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

A<num, List<num>> f() => A.named(0);
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<num, List<num>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: num}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: num}
        staticType: int
    rightParenthesis: )
  staticType: A<num, List<num>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<num, List<num>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: num}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: num}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: num}
        staticType: int
    rightParenthesis: )
  staticType: A<num, List<num>>
''');
  }

  test_onDeclaration_class_generic_named_genericTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V1, V2> on A<V1, V2> {
  factory named(V1 v1, V2 v2) => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X.named('', 0);
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: InvalidType
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V1: InvalidType, V2: InvalidType}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      SimpleStringLiteral
        literal: ''
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v2
          substitution: {V1: InvalidType, V2: InvalidType}
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: InvalidType
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V1: InvalidType, V2: InvalidType}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V1: InvalidType, V2: InvalidType}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleStringLiteral
        literal: ''
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v2
          substitution: {V1: InvalidType, V2: InvalidType}
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_onDeclaration_class_generic_named_genericTypeAlias_properRename() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, List<V>> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

typedef X<T, U> = A<T, U>;

void f() {
  X.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A<int, List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A<int, List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
''');
  }

  test_onDeclaration_class_generic_named_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, List<V>> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A<int, List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A<int, List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
''');
  }

  test_onDeclaration_class_generic_named_notGenericTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

typedef X = A<num, int>;

void f() {
  X.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A<num, int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A<num, int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A<num, int>.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num, int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num, int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments_contextType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

A<Object, Object> f() => A<num, int>.named(0);
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num, int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num, int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments_genericTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

typedef X<T, U> = A<U, T>;

void f() {
  X<int, num>.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A<num, int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A<num, int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments_genericTypeAlias_nullable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
}

typedef X<T, U> = A<T, U>?;

void f() {
  X<num, int>.named(0);
//            ^^^^^
// [diag.newWithUndefinedConstructor] The class 'X' doesn't have a constructor named 'named'.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A<num, int>?
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            num
            int
    selector: ConstructorSelector
      period: .
      name2: named
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>?
    alias: <testLibrary>::@typeAlias::X
      typeArguments
        num
        int
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A<num, int>?
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            num
            int
    period: .
    name: SimpleIdentifier
      token: named
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>?
    alias: <testLibrary>::@typeAlias::X
      typeArguments
        num
        int
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A<num, int>.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<num, int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<num, int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments_notGenericExtension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E on A<int> {
  factory named() => throw 0;
}

void f() {
  A<num>.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num>
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<num>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num>
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<num>
''');
  }

  test_onDeclaration_class_generic_named_wrongNumberOfTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A<int>.named(0);
//^^^^^^
// [diag.wrongNumberOfTypeArguments] The type 'A' is declared with 2 type parameters, but 1 type arguments were given.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<InvalidType, InvalidType>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: InvalidType}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: InvalidType}
        staticType: int
    rightParenthesis: )
  staticType: A<InvalidType, InvalidType>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<InvalidType, InvalidType>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: InvalidType}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: InvalidType}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
          substitution: {V: InvalidType}
        staticType: int
    rightParenthesis: )
  staticType: A<InvalidType, InvalidType>
''');
  }

  test_onDeclaration_class_generic_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, List<V>> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<int, List<int>>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<int, List<int>>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
''');
  }

  test_onDeclaration_class_generic_unnamed_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, List<V>> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A<int, List<int>>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A<int, List<int>>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
''');
  }

  test_onDeclaration_class_generic_unnamed_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A<num, int>(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num, int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num, int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_generic_unnamed_withTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A<num, int>(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<num, int>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<num, int>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_generic_unnamedViaNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, List<V>> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<int, List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<int, List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::new
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
''');
  }

  test_onDeclaration_class_generic_unnamedViaNew_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, List<V>> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A<int, List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A<int, List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::new
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int, List<int>>
''');
  }

  test_onDeclaration_class_generic_unnamedViaNew_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A<num, int>.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num, int>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<num, int>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::new
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_generic_unnamedViaNew_withTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A<num, int>.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<num, int>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: num
            element: dart:core::@class::num
            type: num
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<num, int>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::new
        substitution: {V: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {V: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::v
          substitution: {V: int}
        staticType: int
    rightParenthesis: )
  staticType: A<num, int>
''');
  }

  test_onDeclaration_class_notGeneric_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_explicitConst() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  const A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_explicitConst_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  const p.A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  new A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_explicitNew_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  new p.A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_genericExtension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E<T> on A {
  factory named(T t) => throw 0;
}

void f() {
  A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_genericTypeAlias_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E<V> on A {
  factory named(V v) => throw 0;
}

typedef X<T> = A;

void f() {
  X<int>.named('');
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      SimpleStringLiteral
        literal: ''
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: String}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleStringLiteral
        literal: ''
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_typeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

typedef X = A;

void f() {
  X.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_named_unnamedExtension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension on A {
  factory named() => throw 0;
}

void f() {
  A.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::#0::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::#0::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::#0::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamed_explicitConst() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  const A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamed_explicitConst_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  const p.A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamed_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  new A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamed_explicitNew_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  new p.A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamed_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamedViaNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  A.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamedViaNew_explicitConst() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  const A.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamedViaNew_explicitConst_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  const p.A.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamedViaNew_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}

void f() {
  new A.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamedViaNew_explicitNew_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  new p.A.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_notGeneric_unnamedViaNew_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A._();
}

class B implements A {
  const B(int a);
}

extension E on A {
  const factory named(int a) = B;
  const factory (int a) = B;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_sameName_constructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.foo();
}

extension E on A {
  factory foo() => throw 0;
}

void f() {
  A.foo();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: foo
    element: <testLibrary>::@class::A::@constructor::foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_sameName_constructor_privateInOtherLibrary() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A._foo();
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';

extension E on A {
  factory _foo() => throw 0;
}

void f() {
  A._foo();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: _foo
    element: <testLibrary>::@extension::E::@constructor::_foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: _foo
      element: <testLibrary>::@extension::E::@constructor::_foo
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::_foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_sameName_instanceMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

extension E on A {
  factory foo() => throw 0;
}

void f() {
  A.foo();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: foo
    element: <testLibrary>::@extension::E::@constructor::foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@constructor::foo
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_class_sameName_staticMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static void foo() {}
}

extension E on A {
  factory foo() => throw 0;
}

void f() {
  A.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_onDeclaration_enum_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A { v }

extension E on A {
  factory named() => throw 0;
}

void f() {
  A.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@enum::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@enum::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_extensionType_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A._(int it) {}

extension E on A {
  factory named() => throw 0;
  factory () => throw 0;
}

void f() {
  A.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_extensionType_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A._(int it) {}

extension E on A {
  factory named() => throw 0;
  factory () => throw 0;
}

void f() {
  A();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_mixin_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin A {}

extension E on A {
  factory named() => throw 0;
  factory () => throw 0;
}

void f() {
  A.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@mixin::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@mixin::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_onDeclaration_mixin_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin A {}

extension E on A {
  factory named() => throw 0;
  factory () => throw 0;
}

void f() {
  A();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@mixin::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@mixin::A
      type: A
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }
}

@reflectiveTest
class ConstructorInvocationResolutionTest_beforeConstructorTearoffs
    extends PubPackageResolutionTest
    with BeforeConstructorTearoffsMixin {
  test_unnamedViaNew() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A(int a);
}

void f() {
  A.new(0);
//  ^^^
// [diag.experimentNotEnabled] This requires the 'constructor-tearoffs' language feature to be enabled.
}
''');

    // Resolution should continue even though the experiment is not enabled.
    var node = result.findNode.constructorInvocation('A.new(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }
}

@reflectiveTest
class ConstructorInvocationResolutionTest_BeforePrivateNamedParameters
    extends PubPackageResolutionTest
    with BeforePrivateNamedParametersMixin {
  test_beforePrivateNamedParameters() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  int? _x;
//     ^^
// [diag.unusedField] The value of the field '_x' isn't used.
  C({this._x});
//        ^^
// [diag.experimentNotEnabled] This requires the 'private-named-parameters' language feature to be enabled.
}

main() {
  C(x: 123);
//  ^
// [diag.undefinedNamedParameter] The named parameter 'x' isn't defined.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: C
      element: <testLibrary>::@class::C
      type: C
    element: <testLibrary>::@class::C::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: x
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 123
          staticType: int
        correspondingParameter: <null>
    rightParenthesis: )
  staticType: C
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: C
      element: <testLibrary>::@class::C
      type: C
    element: <testLibrary>::@class::C::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: x
        colon: :
        argumentExpression: IntegerLiteral
          literal: 123
          staticType: int
        correspondingParameter: <null>
    rightParenthesis: )
  staticType: C
''');
  }
}

mixin ConstructorInvocationTestCases on PubPackageResolutionTest {
  test_arguments_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int a, {required bool b, required double c});
}

void f() {
  A(0, b: true, c: 1.2);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
      NamedArgument
        name: b
        colon: :
        argumentExpression2: BooleanLiteral
          literal: true
          staticType: bool
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
      NamedArgument
        name: c
        colon: :
        argumentExpression2: DoubleLiteral
          literal: 1.2
          staticType: double
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::c
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
      NamedArgument
        name: b
        colon: :
        argumentExpression: BooleanLiteral
          literal: true
          staticType: bool
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
      NamedArgument
        name: c
        colon: :
        argumentExpression: DoubleLiteral
          literal: 1.2
          staticType: double
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::c
    rightParenthesis: )
  staticType: A
''');
  }

  test_class_generic_named_inferTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.named(T t);
}

void f() {
  A.named(0);
}
''');

    var node = result.findNode.constructorInvocation('A.named(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_class_generic_named_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.named();
}

void f() {
  A<int>.named();
}
''');

    var node = result.findNode.constructorInvocation('A<int>');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_class_generic_unnamed_genericFunctionTypeArgument_beforeGenericMetadata() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: generic-metadata
class A<T> {}

void f() {
  new A<void Function<U>()>();
//      ^^^^^^^^^^^^^^^^^^
// [diag.genericFunctionTypeCannotBeTypeArgument] A generic function type can't be a type argument.
}
''');
  }

  test_class_generic_unnamed_inferTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A(T t);
}

void f() {
  A(0);
}
''');

    var node = result.findNode.constructorInvocation('A(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_class_generic_unnamed_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

void f() {
  A<int>();
}
''');

    var node = result.findNode.constructorInvocation('A<int>');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_class_notGeneric_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.named(int a);
}

void f() {
  A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@class::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@class::A::@constructor::named
      staticType: null
    element: <testLibrary>::@class::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_class_notGeneric_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int a);
}

void f() {
  A(0);
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_class_notGeneric_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void f() {
  new A.unresolved(0);
//      ^^^^^^^^^^
// [diag.newWithUndefinedConstructor] The class 'A' doesn't have a constructor named 'unresolved'.
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: unresolved
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: unresolved
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_demoteType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A(T t);
}

void f<S>(S s) {
  if (s is int) {
    A(s);
  }
}

''');

    var node = result.findNode.constructorInvocation('A(s)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<S>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: S}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: s
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::s
          type: S & int
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: S}
        staticType: S & int
    rightParenthesis: )
  staticType: A<S>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<S>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: S}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: s
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: S}
        element: <testLibrary>::@function::f::@formalParameter::s
        staticType: S & int
    rightParenthesis: )
  staticType: A<S>
''');
  }

  test_error_named_missingName_typeArguments_implicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C<T> {
  const C.named();
}

const x = C<int>.();
//        ^^^^^^^^^
// [diag.constInitializedWithNonConstantValue] Const variables must be initialized with a constant value.
//               ^
// [diag.missingIdentifier] Expected an identifier.
''');

    var node = result.findNode.singleTopLevelVariable.initializer!;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: C
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::C
      type: C<int>
    selector: ConstructorSelector
      period: .
      name2: <empty> <synthetic>
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: C<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: C
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::C
      type: C<int>
    period: .
    name: SimpleIdentifier
      token: <empty> <synthetic>
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: C<int>
''');
  }

  test_error_newWithInvalidTypeParameters_implicitNew_inference_top() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
final foo = Map<int>();
//          ^^^^^^^^
// [diag.wrongNumberOfTypeArguments] The type 'Map' is declared with 2 type parameters, but 1 type arguments were given.
''');

    var node = result.findNode.constructorInvocation('Map<int>');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: Map
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: dart:core::@class::Map
      type: Map<dynamic, dynamic>
    element: SubstitutedConstructorElementImpl
      baseElement: dart:core::@class::Map::@constructor::new
      substitution: {K: dynamic, V: dynamic}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: Map<dynamic, dynamic>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: Map
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: dart:core::@class::Map
      type: Map<dynamic, dynamic>
    element: SubstitutedConstructorElementImpl
      baseElement: dart:core::@class::Map::@constructor::new
      substitution: {K: dynamic, V: dynamic}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: Map<dynamic, dynamic>
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Foo<X> {
  Foo.bar();
}

main() {
  new Foo.bar<int>();
//           ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'Foo.bar' doesn't have type parameters.
}
''');

    var node = result.findNode.constructorInvocation('Foo.bar<int>');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: Foo
      element: <testLibrary>::@class::Foo
      type: Foo<dynamic>
    selector: ConstructorSelector
      period: .
      name2: bar
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::bar
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: Foo
      element: <testLibrary>::@class::Foo
      type: Foo<dynamic>
    period: .
    name: SimpleIdentifier
      token: bar
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::Foo::@constructor::bar
        substitution: {X: dynamic}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::bar
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_explicitNew_new() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Foo<X> {
  Foo.new();
}

main() {
  new Foo.new<int>();
//           ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'Foo.new' doesn't have type parameters.
}
''');

    var node = result.findNode.constructorInvocation('Foo.new<int>');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: Foo
      element: <testLibrary>::@class::Foo
      type: Foo<dynamic>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::new
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: Foo
      element: <testLibrary>::@class::Foo
      type: Foo<dynamic>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::Foo::@constructor::new
        substitution: {X: dynamic}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::new
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_explicitNew_prefix() async {
    newFile('$testPackageLibPath/a.dart', '''
class Foo<X> {
  Foo.bar();
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

main() {
  new p.Foo.bar<int>();
//          ^^^
// [diag.constructorWithTypeArguments] A constructor invocation can't have type arguments after the constructor name.
}
''');

    // TODO(brianwilkerson): Test this more carefully after we can re-write the
    // AST to reflect the expected structure.
    var node = result.findNode.constructorInvocation('Foo.bar<int>');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: Foo
      element: package:test/a.dart::@class::Foo
      type: Foo<dynamic>
    selector: ConstructorSelector
      period: .
      name2: bar
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::Foo::@constructor::bar
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: Foo
      element: package:test/a.dart::@class::Foo
      type: Foo<dynamic>
    period: .
    name: SimpleIdentifier
      token: bar
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::Foo::@constructor::bar
        substitution: {X: dynamic}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::Foo::@constructor::bar
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_implicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Foo<X> {
  Foo.bar();
}

main() {
  Foo.bar<int>();
//       ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'Foo.bar' doesn't have type parameters.
}
''');

    var node = result.findNode.constructorInvocation('Foo.bar<int>');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: Foo
      element: <testLibrary>::@class::Foo
      type: Foo<dynamic>
    selector: ConstructorSelector
      period: .
      name2: bar
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::bar
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: Foo
      element: <testLibrary>::@class::Foo
      type: Foo<dynamic>
    period: .
    name: SimpleIdentifier
      token: bar
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::Foo::@constructor::bar
        substitution: {X: dynamic}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::Foo::@constructor::bar
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_implicitNew_extension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named<int>();
//       ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'E.named' doesn't have type parameters.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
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
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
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
    rightParenthesis: )
  staticType: A
''');
  }

  test_error_wrongNumberOfTypeArgumentsConstructor_implicitNew_prefix() async {
    newFile('$testPackageLibPath/a.dart', '''
class Foo<X> {
  Foo.bar();
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

main() {
  p.Foo.bar<int>();
//         ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'p.Foo.bar' doesn't have type parameters.
}
''');

    var node = result.findNode.constructorInvocation('Foo.bar<int>');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: Foo
      element: package:test/a.dart::@class::Foo
      type: Foo<dynamic>
    selector: ConstructorSelector
      period: .
      name2: bar
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::Foo::@constructor::bar
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: Foo
      element: package:test/a.dart::@class::Foo
      type: Foo<dynamic>
    period: .
    name: SimpleIdentifier
      token: bar
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::Foo::@constructor::bar
        substitution: {X: dynamic}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::Foo::@constructor::bar
      substitution: {X: dynamic}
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
    rightParenthesis: )
  staticType: Foo<dynamic>
''');
  }

  test_extension_beforeStaticExtensions_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T extends num> on A<List<T>> {
  factory named(T t) => throw 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  E<int>.named('').foo();
//^
// [diag.newWithNonType] The name 'E' isn't a class.
  E<String>.named('').foo();
//^
// [diag.newWithNonType] The name 'E' isn't a class.
}
''');
  }

  test_extension_beforeStaticExtensions_named() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}

extension E on A {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}

void f() {
  E.named();
//  ^^^^^
// [diag.undefinedStaticMemberReadNotFound] The extension 'E' doesn't have a static member named 'named'.
}
''');
  }

  test_extension_beforeStaticExtensions_named_explicitNew() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}

extension E on A {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}

void f() {
  new E.named();
//    ^
// [diag.prefixShadowedByLocalDeclaration] The prefix 'E' can't be used here because it's shadowed by a local declaration.
}
''');
  }

  test_extension_beforeStaticExtensions_named_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}

void f() {
  E<int>.named(0);
//^
// [diag.newWithNonType] The name 'E' isn't a class.
}
''');
  }

  test_extension_beforeStaticExtensions_unnamedViaNew() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}

extension E on A {
  factory () => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}

void f() {
  E.new();
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The extension 'E' doesn't have a static member named 'new'.
}
''');
  }

  test_extension_explicitNew_named_selector() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  new E.named.foo();
//    ^^^^^^^
// [diag.newWithNonType] The name 'named' isn't a class.
}
''');
  }

  test_extension_explicitNew_named_typeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  new E.named<int>();
//           ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'E.named' doesn't have type parameters.
}
''');
  }

  test_extension_generic_named_inferTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_inferTypeArguments_contextType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named() => throw 0;
}

A<List<int>> f() => E.named();
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_inferTypeArguments_explicitConst() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {
  const A(Object? o);
}

extension E<T> on A<List<T>> {
  const factory named(T t) = A<List<T>>;
}

void f() {
  const E.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_inferTypeArguments_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  new E.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_inferTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.E.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_inferTypeArguments_importPrefix_explicitNew() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  new prefix.E.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_onNotGenericClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E<T> on A {
  factory named(T t) => throw 0;
}

void f() {
  E.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_generic_named_onTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

typedef X<V> = A<List<V>>;

extension E<T> on X<T> {
  factory named(T t) => throw 0;
}

void f() {
  E.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            int
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
    alias: <testLibrary>::@typeAlias::X
      typeArguments
        int
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            int
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
    alias: <testLibrary>::@typeAlias::X
      typeArguments
        int
''');
  }

  test_extension_generic_named_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E<int>.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_withTypeArguments_explicitConst() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {
  const A(Object? o);
}

extension E<T> on A<List<T>> {
  const factory named(T t) = A<List<T>>;
}

void f() {
  const E<int>.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_withTypeArguments_explicitConst_typeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {
  const A();
}

extension E<T> on A<T> {
  const factory named() = A<T>;
}

void f<S>() {
  const E<S>.named();
//        ^
// [diag.constWithTypeParameters] A constant creation can't use a type parameter as a type argument.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: S
            element: #E0 S
            type: S
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<S>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: S}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<S>
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: S
            element: #E0 S
            type: S
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<S>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: S}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: S}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A<S>
''');
  }

  test_extension_generic_named_withTypeArguments_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  new E<int>.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_withTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.E<int>.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_named_withTypeArguments_importPrefix_explicitNew() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  new prefix.E<int>.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_unnamedViaNew_inferTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}

void f() {
  E.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_unnamedViaNew_inferTypeArguments_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}

void f() {
  new E.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_unnamedViaNew_inferTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.E.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_unnamedViaNew_inferTypeArguments_importPrefix_explicitNew() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  new prefix.E.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_unnamedViaNew_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}

void f() {
  E<int>.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_unnamedViaNew_withTypeArguments_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}

void f() {
  new E<int>.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_unnamedViaNew_withTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.E<int>.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_generic_unnamedViaNew_withTypeArguments_importPrefix_explicitNew() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  new prefix.E<int>.new(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    selector: ConstructorSelector
      period: .
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@extension::E
      type: A<List<int>>
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@extension::E::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@extension::E::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@extension::E::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<List<int>>
''');
  }

  test_extension_notGeneric_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_named_explicitConst() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

extension E on A {
  const factory named() = A;
}

void f() {
  const E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_named_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  new E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_named_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}

extension E on A {
  factory named() => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_named_importPrefix_explicitNew() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}

extension E on A {
  factory named() => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  new prefix.E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_named_noOnDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A? {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
}

void f() {
  E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: InvalidType
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: InvalidType
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_extension_notGeneric_named_onAbstractClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_named_onEnum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A { v }

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_named_onExtensionType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_named_onMixin() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_unnamed_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory () => throw 0;
}

void f() {
  new E();
//    ^
// [diag.newWithNonType] The name 'E' isn't a class.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: InvalidType
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: InvalidType
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_extension_notGeneric_unnamedViaNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory () => throw 0;
}

void f() {
  E.new();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_unnamedViaNew_explicitConst() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

extension E on A {
  const factory () = A;
}

void f() {
  const E.new();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: const
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: const
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_unnamedViaNew_explicitNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory () => throw 0;
}

void f() {
  new E.new();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_unnamedViaNew_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}

extension E on A {
  factory () => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.E.new();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extension_notGeneric_unnamedViaNew_importPrefix_explicitNew() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}

extension E on A {
  factory () => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  new prefix.E.new();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: E
      element: package:test/a.dart::@extension::E
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_extensionType_generic_primary_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A<T>(T it) {}

void f() {
  A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extensionType::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extensionType::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_extensionType_generic_secondary_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A<T>.named(T it) {
  A(this.it);
}

void f() {
  A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extensionType::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extensionType::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_extensionType_notGeneric_primary_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A.named(int it) {}

void f() {
  A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extensionType::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::named::@formalParameter::it
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extensionType::A::@constructor::named
      staticType: null
    element: <testLibrary>::@extensionType::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::named::@formalParameter::it
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_extensionType_notGeneric_primary_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}

void f() {
  A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    element: <testLibrary>::@extensionType::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    element: <testLibrary>::@extensionType::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_extensionType_notGeneric_secondary_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  A.named(this.it);
}

void f() {
  A.named(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extensionType::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::named::@formalParameter::it
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extensionType::A::@constructor::named
      staticType: null
    element: <testLibrary>::@extensionType::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::named::@formalParameter::it
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_extensionType_notGeneric_secondary_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A.named(int it) {
  A(this.it);
}

void f() {
  A(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    element: <testLibrary>::@extensionType::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    element: <testLibrary>::@extensionType::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_extensionType_notGeneric_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}

void f() {
  new A.named(0);
//      ^^^^^
// [diag.newWithUndefinedConstructor] The class 'A' doesn't have a constructor named 'named'.
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as prefix;

void f() {
  new prefix(0);
//    ^^^^^^
// [diag.newWithNonType] The name 'prefix' isn't a class.
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: prefix
      element: <testLibraryFragment>::@prefix::prefix
      type: InvalidType
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: prefix
      element: <testLibraryFragment>::@prefix::prefix
      type: InvalidType
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_importPrefix_class_named() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A.named(int a);
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.A.named(0);
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: package:test/a.dart::@class::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@class::A::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@class::A::@constructor::named
      staticType: null
    element: package:test/a.dart::@class::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@class::A::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_importPrefix_class_typeArguments_missingName() async {
    newFile('$testPackageLibPath/a.dart', '''
class C<T> {
  const C.named();
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

const x = p.C<int>.();
//        ^^^^^^^^^^^
// [diag.constInitializedWithNonConstantValue] Const variables must be initialized with a constant value.
//                 ^
// [diag.missingIdentifier] Expected an identifier.
''');

    assertResolvedNodeText(
      result.findNode.singleTopLevelVariable.initializer!,
      r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: C
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::C
      type: C<int>
    selector: ConstructorSelector
      period: .
      name2: <empty> <synthetic>
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: C<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: C
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::C
      type: C<int>
    period: .
    name: SimpleIdentifier
      token: <empty> <synthetic>
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: C<int>
''',
    );
  }

  test_importPrefix_class_typeArguments_named() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  A.named(int a);
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.A<int>.named(0);
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@constructor::named::@formalParameter::a
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@constructor::named::@formalParameter::a
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_importPrefix_class_typeArguments_unnamed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  A(int a);
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.A<int>(0);
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@constructor::new::@formalParameter::a
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@class::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@constructor::new::@formalParameter::a
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_importPrefix_class_unnamed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A(int a);
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.A(0);
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_importPrefix_class_unresolved() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  new prefix.A.foo(0);
//             ^^^
// [diag.newWithUndefinedConstructor] The class 'prefix.A' doesn't have a constructor named 'foo'.
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: foo
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      element: package:test/a.dart::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_importPrefix_unresolved_identifier() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as prefix;

void f() {
  new prefix.Foo.bar(0);
//           ^^^
// [diag.newWithNonType] The name 'Foo' isn't a class.
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: Foo
      element: <null>
      type: InvalidType
    selector: ConstructorSelector
      period: .
      name2: bar
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: Foo
      element: <null>
      type: InvalidType
    period: .
    name: SimpleIdentifier
      token: bar
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_namedArgument_anywhere() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}
class B {}
class C {}
class D {}

class X {
  X(A a, B b, {C? c, D? d});
}

T g1<T>() => throw 0;
T g2<T>() => throw 0;
T g3<T>() => throw 0;
T g4<T>() => throw 0;

void f() {
  X(g1(), c: g3(), g2(), d: g4());
}
''');

    var node = result.findNode.constructorInvocation('X(g');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@class::X
      type: X
    element: <testLibrary>::@class::X::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedFunctionInvocation
        name: g1
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::g1
          invokeType: A Function()
          type: A
        correspondingParameter: <testLibrary>::@class::X::@constructor::new::@formalParameter::a
        staticType: A
        typeArgumentTypes
          A
      NamedArgument
        name: c
        colon: :
        argumentExpression2: UnqualifiedFunctionInvocation
          name: g3
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          resolution: ExecutableInvocationResolution
            element: <testLibrary>::@function::g3
            invokeType: C? Function()
            type: C?
          staticType: C?
          typeArgumentTypes
            C?
        correspondingParameter: <testLibrary>::@class::X::@constructor::new::@formalParameter::c
      UnqualifiedFunctionInvocation
        name: g2
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::g2
          invokeType: B Function()
          type: B
        correspondingParameter: <testLibrary>::@class::X::@constructor::new::@formalParameter::b
        staticType: B
        typeArgumentTypes
          B
      NamedArgument
        name: d
        colon: :
        argumentExpression2: UnqualifiedFunctionInvocation
          name: g4
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          resolution: ExecutableInvocationResolution
            element: <testLibrary>::@function::g4
            invokeType: D? Function()
            type: D?
          staticType: D?
          typeArgumentTypes
            D?
        correspondingParameter: <testLibrary>::@class::X::@constructor::new::@formalParameter::d
    rightParenthesis: )
  staticType: X
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@class::X
      type: X
    element: <testLibrary>::@class::X::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        methodName: SimpleIdentifier
          token: g1
          element: <testLibrary>::@function::g1
          staticType: T Function<T>()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@class::X::@constructor::new::@formalParameter::a
        staticInvokeType: A Function()
        staticType: A
        typeArgumentTypes
          A
      NamedArgument
        name: c
        colon: :
        argumentExpression: MethodInvocation
          methodName: SimpleIdentifier
            token: g3
            element: <testLibrary>::@function::g3
            staticType: T Function<T>()
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          staticInvokeType: C? Function()
          staticType: C?
          typeArgumentTypes
            C?
        correspondingParameter: <testLibrary>::@class::X::@constructor::new::@formalParameter::c
      MethodInvocation
        methodName: SimpleIdentifier
          token: g2
          element: <testLibrary>::@function::g2
          staticType: T Function<T>()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@class::X::@constructor::new::@formalParameter::b
        staticInvokeType: B Function()
        staticType: B
        typeArgumentTypes
          B
      NamedArgument
        name: d
        colon: :
        argumentExpression: MethodInvocation
          methodName: SimpleIdentifier
            token: g4
            element: <testLibrary>::@function::g4
            staticType: T Function<T>()
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          staticInvokeType: D? Function()
          staticType: D?
          typeArgumentTypes
            D?
        correspondingParameter: <testLibrary>::@class::X::@constructor::new::@formalParameter::d
    rightParenthesis: )
  staticType: X
''');
  }

  test_privateNamedParameter_privateNamedArgument() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  int? _x;
//     ^^
// [diag.unusedField] The value of the field '_x' isn't used.
  C({this._x});
}

main() {
  C(_x: 123);
//  ^^
// [diag.useOfPrivateParameterName] The named parameter '_x' should use the corresponding public name 'x' at the callsite.
}
''');

    var node = result.findNode.constructorInvocation('C(_x');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: C
      element: <testLibrary>::@class::C
      type: C
    element: <testLibrary>::@class::C::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: _x
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 123
          staticType: int
        correspondingParameter: <null>
    rightParenthesis: )
  staticType: C
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: C
      element: <testLibrary>::@class::C
      type: C
    element: <testLibrary>::@class::C::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: _x
        colon: :
        argumentExpression: IntegerLiteral
          literal: 123
          staticType: int
        correspondingParameter: <null>
    rightParenthesis: )
  staticType: C
''');
  }

  test_privateNamedParameter_publicNamedArgument() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  int? _x;
//     ^^
// [diag.unusedField] The value of the field '_x' isn't used.
  C({this._x});
}

main() {
  C(x: 123);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: C
      element: <testLibrary>::@class::C
      type: C
    element: <testLibrary>::@class::C::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: x
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 123
          staticType: int
        correspondingParameter: <testLibrary>::@class::C::@constructor::new::@formalParameter::x
    rightParenthesis: )
  staticType: C
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: C
      element: <testLibrary>::@class::C
      type: C
    element: <testLibrary>::@class::C::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: x
        colon: :
        argumentExpression: IntegerLiteral
          literal: 123
          staticType: int
        correspondingParameter: <testLibrary>::@class::C::@constructor::new::@formalParameter::x
    rightParenthesis: )
  staticType: C
''');
  }

  test_typeAlias_generic_class_generic_named_explicit_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', '''
class C<T, U> {
  C.named(T first, U second);
}
typedef A<V> = C<int, V>;
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

var x = p.A<String>.named(0, 's');
''');

    assertResolvedNodeText(
      result.findNode.constructorInvocation("p.A<String>.named(0, 's')"),
      r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: package:test/a.dart::@typeAlias::A
      type: C<int, String>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::C::@constructor::named
      substitution: {T: int, U: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::C::@constructor::named::@formalParameter::first
          substitution: {T: int, U: String}
        staticType: int
      SimpleStringLiteral
        literal: 's'
    rightParenthesis: )
  staticType: C<int, String>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: package:test/a.dart::@typeAlias::A
      type: C<int, String>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::C::@constructor::named
        substitution: {T: int, U: String}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::C::@constructor::named
      substitution: {T: int, U: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::C::@constructor::named::@formalParameter::first
          substitution: {T: int, U: String}
        staticType: int
      SimpleStringLiteral
        literal: 's'
    rightParenthesis: )
  staticType: C<int, String>
''',
    );
  }

  test_typeAlias_generic_class_generic_named_infer_all() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.named(T t);
}

typedef B<U> = A<U>;

void f() {
  B.named(0);
}
''');

    var node = result.findNode.constructorInvocation('B.named(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<int>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<int>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_typeAlias_generic_class_generic_named_infer_partial() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A.named(T t, U u);
}

typedef B<V> = A<V, String>;

void f() {
  B.named(0, '');
}
''');

    var node = result.findNode.constructorInvocation('B.named(0, ');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<int, String>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int, U: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: int, U: String}
        staticType: int
      SimpleStringLiteral
        literal: ''
    rightParenthesis: )
  staticType: A<int, String>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<int, String>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int, U: String}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int, U: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: int, U: String}
        staticType: int
      SimpleStringLiteral
        literal: ''
    rightParenthesis: )
  staticType: A<int, String>
''');
  }

  test_typeAlias_generic_class_generic_unnamed_infer_all() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A(T t);
}

typedef B<U> = A<U>;

void f() {
  B(0);
}
''');

    var node = result.findNode.constructorInvocation('B(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_typeAlias_generic_class_generic_unnamed_infer_partial() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A(T t, U u);
}

typedef B<V> = A<V, String>;

void f() {
  B(0, '');
}
''');

    var node = result.findNode.constructorInvocation('B(0, ');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<int, String>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int, U: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int, U: String}
        staticType: int
      SimpleStringLiteral
        literal: ''
    rightParenthesis: )
  staticType: A<int, String>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<int, String>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int, U: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int, U: String}
        staticType: int
      SimpleStringLiteral
        literal: ''
    rightParenthesis: )
  staticType: A<int, String>
''');
  }

  test_typeAlias_generic_class_generic_unnamed_unusedTypeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A(T t);
}

typedef X<U, V> = A<U>;

void f() {
  X<int, String>(0);
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticType: A<int>
''');
  }

  test_typeAlias_generic_class_notGeneric_unnamed_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

typedef X<T> = A;

void f() {
  X();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_typeAlias_generic_class_notGeneric_unnamed_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

typedef X<T> = A;

void f() {
  X<int>();
}
''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: X
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_typeAlias_notGeneric_class_generic_named_argumentTypeMismatch() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.named(T t);
}

typedef B = A<String>;

void f() {
  B.named(0);
//        ^
// [diag.argumentTypeNotAssignable] The argument type 'int' can't be assigned to the parameter type 'String'.
}
''');

    var node = result.findNode.constructorInvocation('B.named(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<String>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: String}
        staticType: int
    rightParenthesis: )
  staticType: A<String>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<String>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: String}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: String}
        staticType: int
    rightParenthesis: )
  staticType: A<String>
''');
  }

  test_typeAlias_notGeneric_class_generic_unnamed_argumentTypeMismatch() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A(T t);
}

typedef B = A<String>;

void f() {
  B(0);
//  ^
// [diag.argumentTypeNotAssignable] The argument type 'int' can't be assigned to the parameter type 'String'.
}
''');

    var node = result.findNode.constructorInvocation('B(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<String>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: String}
        staticType: int
    rightParenthesis: )
  staticType: A<String>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: B
      element: <testLibrary>::@typeAlias::B
      type: A<String>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: String}
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: String}
        staticType: int
    rightParenthesis: )
  staticType: A<String>
''');
  }

  test_unnamed_declaredNew() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.new(int a);
}

void f() {
  A(0);
}

''');

    var node = result.findNode.constructorInvocation('A(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_unnamedViaNew_declaredNew() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.new(int a);
}

void f() {
  A.new(0);
}

''');

    var node = result.findNode.constructorInvocation('A.new(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_unnamedViaNew_declaredUnnamed() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A(int a);
}

void f() {
  A.new(0);
}

''');

    var node = result.findNode.constructorInvocation('A.new(0)');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: new
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticType: A
''');
  }

  test_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  new Unresolved(0);
//    ^^^^^^^^^^
// [diag.newWithNonType] The name 'Unresolved' isn't a class.
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: Unresolved
      element: <null>
      type: InvalidType
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      name: Unresolved
      element: <null>
      type: InvalidType
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_unresolved_identifier() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  new Unresolved.named(0);
//    ^^^^^^^^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'Unresolved'.
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: Unresolved
        period: .
        element: <null>
      name: named
      element: <null>
      type: InvalidType
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: Unresolved
        period: .
        element: <null>
      name: named
      element: <null>
      type: InvalidType
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_unresolved_identifier_identifier() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  new unresolved.Foo.bar(0);
//    ^^^^^^^^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'unresolved'.
}

''');

    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  keyword: new
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      importPrefix: ImportPrefixReference
        name: unresolved
        period: .
        element: <null>
      name: Foo
      element: <null>
      type: InvalidType
    selector: ConstructorSelector
      period: .
      name2: bar
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  keyword: new
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: unresolved
        period: .
        element: <null>
      name: Foo
      element: <null>
      type: InvalidType
    period: .
    name: SimpleIdentifier
      token: bar
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticType: InvalidType
''');
  }
}
