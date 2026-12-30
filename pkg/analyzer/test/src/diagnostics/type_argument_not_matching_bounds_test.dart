// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(TypeArgumentNotMatchingBoundsTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class TypeArgumentNotMatchingBoundsTest extends PubPackageResolutionTest {
  test_classTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
mixin C {}
class G<E extends A> {}
class D = G<B> with C;
//          ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {
  const G();
}
f() { return const G<B>(); }
//                   ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_const_matching() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B extends A {}
class G<E extends A> {
  const G();
}
f() { return const G<B>(); }
''');
  }

  test_constructorInvocation_recordTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef R<T extends num> = (T,);

void f() {
  R<String>.toString();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
//          ^^^^^^^^
// [diag.newWithUndefinedConstructorNoConstructors] The type alias 'R' doesn't have a constructor named 'toString'.
}
''');

    var node = result.findNode.singleExpressionStatement.expression2;
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    qualifier: ConstructorQualifier
      name: R
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@typeAlias::R
      type: (String,)
        alias: <testLibrary>::@typeAlias::R
          typeArguments
            String
    selector: ConstructorSelector
      period: .
      name2: toString
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: R
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@typeAlias::R
      type: (String,)
        alias: <testLibrary>::@typeAlias::R
          typeArguments
            String
    period: .
    name: SimpleIdentifier
      token: toString
      element: <null>
      staticType: null
    element: <null>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: InvalidType
''');
  }

  test_constructorInvocation_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  A.named();
}

typedef X<T extends num> = A<T>;

void f() {
  X<String>();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_constructorInvocation_typeAlias_superBoundedAliasedType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {
  const A();
  const A.named();
}

typedef Id<T> = T;
typedef X = Id<A<dynamic>>;

void f() {
  X();
//^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
  X.named();
//^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
  const X();
//      ^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_constructorInvocation_typeAlias_superBoundedAliasedType_fBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}

typedef Id<T> = T;
typedef X = Id<A>;

void f() {
  X();
//^
// [diag.typeArgumentNotMatchingBounds] 'A<dynamic>' doesn't conform to the bound 'A<A<dynamic>>' of the type parameter 'T'.
}
''');
  }

  test_constructorInvocation_typeAlias_superBoundedAliasedType_functionTypeWithNever() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends void Function(int)> {}

typedef Id<T> = T;
typedef X = Id<A<void Function(Never)>>;

void f() {
  X();
//^
// [diag.typeArgumentNotMatchingBounds] 'void Function(Never)' doesn't conform to the bound 'void Function(int)' of the type parameter 'T'.
}
''');
  }

  test_constructorInvocation_typeAlias_superBoundedAliasedType_generic() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {
  const A();
  const A.named();
}

typedef Id<T> = T;
typedef X<T> = Id<A<dynamic>>;

void f() {
  X();
//^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
  X<int>();
//^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
  X<int>.named();
//^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_constructorInvocation_typeAlias_undefinedConstructor() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  A.named();
}

typedef X<T extends num> = A<T>;

void f() {
  X<String>.foo();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
//          ^^^
// [diag.newWithUndefinedConstructor] The class 'X' doesn't have a constructor named 'foo'.
}
''');
  }

  test_constructorTearOff_class_nested() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {}

class C<T> {
  C.named();
}

void f() {
  C<A<String>>.named;
//  ^^^^^^^^^
// [context 1] The inverted type 'A<String>' is also not regular-bounded, so the type is not well-bounded.
//    ^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');

    var node = result.findNode.singleExpressionStatement.expression2;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: C
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: A
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: String
                element: dart:core::@class::String
                type: String
            rightBracket: >
          element: <testLibrary>::@class::A
          type: A<String>
      rightBracket: >
    element: <testLibrary>::@class::C
    type: C<A<String>>
  selector: ConstructorSelector
    period: .
    name2: named
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::C::@constructor::named
    substitution: {T: A<String>}
  staticType: C<A<String>> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: C
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: A
            typeArguments: TypeArgumentList
              leftBracket: <
              arguments
                NamedType
                  name: String
                  element: dart:core::@class::String
                  type: String
              rightBracket: >
            element: <testLibrary>::@class::A
            type: A<String>
        rightBracket: >
      element: <testLibrary>::@class::C
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::C::@constructor::named
        substitution: {T: A<String>}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::C::@constructor::named
      substitution: {T: A<String>}
  staticType: C<A<String>> Function()
''');
  }

  test_constructorTearOff_class_undefined() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C<T extends num> {}

void f() {
  C<String>.foo;
//^^^^^^^^^^^^^
// [diag.classInstantiationAccessToUnknownMember] The class 'C' doesn't have a constructor named 'foo'.
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');

    var node = result.findNode.singleExpressionStatement.expression2;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: C
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: String
          element: dart:core::@class::String
          type: String
      rightBracket: >
    element: <testLibrary>::@class::C
    type: C<String>
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <null>
  staticType: InvalidType
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: C
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@class::C
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
''');
  }

  test_constructorTearOff_classTypeAlias_undefined() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef L<T extends num> = List<T>;

void f() {
  L<String>.foo;
//^^^^^^^^^^^^^
// [diag.classInstantiationAccessToUnknownMember] The class 'List' doesn't have a constructor named 'foo'.
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');

    var node = result.findNode.singleExpressionStatement.expression2;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: L
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: String
          element: dart:core::@class::String
          type: String
      rightBracket: >
    element: <testLibrary>::@typeAlias::L
    type: List<String>
      alias: <testLibrary>::@typeAlias::L
        typeArguments
          String
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <null>
  staticType: InvalidType
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: L
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@typeAlias::L
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
''');
  }

  test_constructorTearOff_functionTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef F<T extends num> = void Function(T);

void f() {
  F<String>.foo;
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
//          ^^^
// [diag.classInstantiationAccessToMemberNoConstructors] The type alias 'F' doesn't have a constructor named 'foo'.
}
''');

    var node = result.findNode.singleExpressionStatement.expression2;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: F
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: String
          element: dart:core::@class::String
          type: String
      rightBracket: >
    element: <testLibrary>::@typeAlias::F
    type: void Function(String)
      alias: <testLibrary>::@typeAlias::F
        typeArguments
          String
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <null>
  staticType: InvalidType
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: F
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@typeAlias::F
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
''');
  }

  test_constructorTearOff_recordTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef R<T extends num> = (T,);

void f() {
  R<String>.foo;
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
//          ^^^
// [diag.classInstantiationAccessToMemberNoConstructors] The type alias 'R' doesn't have a constructor named 'foo'.
}
''');

    var node = result.findNode.singleExpressionStatement.expression2;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: R
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: String
          element: dart:core::@class::String
          type: String
      rightBracket: >
    element: <testLibrary>::@typeAlias::R
    type: (String,)
      alias: <testLibrary>::@typeAlias::R
        typeArguments
          String
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <null>
  staticType: InvalidType
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: R
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@typeAlias::R
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
''');
  }

  test_constructorTearOff_recordTypeAlias_assignmentTarget() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef R<T extends num> = (T,);

void f() {
  R<String>.foo = 0;
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
//          ^^^
// [diag.classInstantiationAccessToMemberNoConstructors] The type alias 'R' doesn't have a constructor named 'foo'.
}
''');

    var node = result.findNode.singleExpressionStatement.expression2;
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: InvalidExpressionAssignmentTarget
    expression: ConstructorTearOff
      qualifier: ConstructorQualifier
        name: R
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: String
              element: dart:core::@class::String
              type: String
          rightBracket: >
        element: <testLibrary>::@typeAlias::R
        type: (String,)
          alias: <testLibrary>::@typeAlias::R
            typeArguments
              String
      selector: ConstructorSelector
        period: .
        name2: foo
      element: <null>
      staticType: InvalidType
    write: InvalidWriteResolution
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <null>
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: ConstructorReference
    constructorName: ConstructorName
      type: NamedType
        name: R
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: String
              element: dart:core::@class::String
              type: String
          rightBracket: >
        element: <testLibrary>::@typeAlias::R
        type: null
      period: .
      name: SimpleIdentifier
        token: foo
        element: <null>
        staticType: null
      element: <null>
    staticType: InvalidType
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <null>
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <null>
  writeType: InvalidType
  element: <null>
  staticType: int
''');
  }

  test_constructorTearOff_recordTypeAlias_nested() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {}

typedef R<T> = (T,);

void f() {
  R<A<String>>.foo;
//  ^^^^^^^^^
// [context 1] The inverted type 'A<String>' is also not regular-bounded, so the type is not well-bounded.
//    ^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
//             ^^^
// [diag.classInstantiationAccessToMemberNoConstructors] The type alias 'R' doesn't have a constructor named 'foo'.
}
''');

    var node = result.findNode.singleExpressionStatement.expression2;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: R
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: A
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: String
                element: dart:core::@class::String
                type: String
            rightBracket: >
          element: <testLibrary>::@class::A
          type: A<String>
      rightBracket: >
    element: <testLibrary>::@typeAlias::R
    type: (A<String>,)
      alias: <testLibrary>::@typeAlias::R
        typeArguments
          A<String>
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <null>
  staticType: InvalidType
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: R
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: A
            typeArguments: TypeArgumentList
              leftBracket: <
              arguments
                NamedType
                  name: String
                  element: dart:core::@class::String
                  type: String
              rightBracket: >
            element: <testLibrary>::@class::A
            type: A<String>
        rightBracket: >
      element: <testLibrary>::@typeAlias::R
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
''');
  }

  test_constructorTearOff_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  A.named();
}

typedef X<T extends num> = A<T>;

void f() {
  X<String>.named;
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_constructorTearOff_typeAlias_superBoundedAliasedType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {
  const A();
  const A.named();
}

typedef Id<T> = T;
typedef X = Id<A<dynamic>>;
typedef Y<T> = Id<A<dynamic>>;

void f() {
  X.new;
//^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
  X.named;
//^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
  Y<int>.named;
//^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_enum_inferred() async {
    await resolveTestCodeWithDiagnostics('''
enum E<T extends int> {
  v('');
//  ^^
// [diag.argumentTypeNotAssignable] The argument type 'String' can't be assigned to the parameter type 'int'.
// [diag.constConstructorParamTypeMismatch] A value of type 'String' can't be assigned to a parameter of type 'int' in a const constructor.
  const E(T t);
}
''');
  }

  test_enum_superBounded() async {
    await resolveTestCodeWithDiagnostics('''
enum E<T extends E<T>> {
  v<Never>()
}
''');
  }

  test_enum_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics('''
enum E<T extends int> {
  v<String>()
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'int' of the type parameter 'T'.
}
''');
  }

  test_extends() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
class C extends G<B>{}
//                ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_extends_regressionInIssue18468Fix() async {
    // https://code.google.com/p/dart/issues/detail?id=18628
    await resolveTestCodeWithDiagnostics(r'''
class X<T extends Type> {}
class Y<U> extends X<U> {}
//                   ^
// [diag.typeArgumentNotMatchingBounds] 'U' doesn't conform to the bound 'Type' of the type parameter 'T'.
''');
  }

  test_extension_constructorInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T extends num> on A<T> {
  factory named() => throw 0;
}

void f() {
  E<String>.named();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_extension_constructorInvocation_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
extension E<T extends num> on int {
  static void foo() {}
}

void f() {
  E<String>.foo();
//^
// [diag.newWithNonType] The name 'E' isn't a class.
}
''');
  }

  test_extension_constructorInvocation_boundOfClass() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<U extends List<num>> {}

extension E<T extends num> on A<List<T>> {
  factory named() => throw 0;
}

void f() {
  E<int>.named();
}
''');
  }

  test_extension_constructorInvocation_superBoundedOnType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<U extends A<U>> {}

extension E on A<dynamic> {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<dynamic>' can't declare constructors.
}

void f() {
  E.named();
}
''');
  }

  test_extension_constructorInvocation_undefinedConstructor() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T extends num> on A<T> {
  factory named() => throw 0;
}

void f() {
  E<String>.foo();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
//          ^^^
// [diag.newWithUndefinedConstructorInExtension] The extension 'E' doesn't have a constructor named 'foo'.
}
''');
  }

  test_extension_constructorTearOff() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T extends num> on A<T> {
  factory named() => throw 0;
}

void f() {
  E<String>.named;
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_extension_redirectingFactory() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A._();
  factory A.redirected() = E<String>.named;
//                           ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}

extension E<T extends num> on A {
  factory named() => A._();
}
''');
  }

  test_extensionOverride_hasTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
extension E<T extends num> on int {
  void foo() {}
}

void f() {
  E<String>(0).foo();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_extensionOverride_hasTypeArguments_call() async {
    await resolveTestCodeWithDiagnostics(r'''
extension E<T extends num> on int {
  void call() {}
}

void f() {
  E<String>(0)();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_extensionType_superBounded() async {
    await resolveTestCodeWithDiagnostics('''
extension type A<T extends A<T>>(int it) {}

void f(A a) {}
//     ^
// [context 1] The raw type was instantiated as 'A<A<dynamic>>', and is not regular-bounded.
// [diag.typeArgumentNotMatchingBounds][context 1] 'A<dynamic>' doesn't conform to the bound 'A<A<dynamic>>' of the type parameter 'T'.
''');
  }

  test_extensionType_superBounded_contravariant_viaTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<in T>(Object? it) {}
typedef F<T> = A<T>;
class B<X extends F<num>> {}

void f(B<F<Never>> ok) {
  B<F<Never>>();
//  ^^^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'F<Never>' doesn't conform to the bound 'F<num>' of the type parameter 'X'.
}
''');
  }

  test_extensionType_superBounded_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<inout T>(Object? it) {}
class B<X extends A<num>> {}
class C<X extends A<Never>> {}

void f(B<A<Object?>> bad, C<A<Object?>> ok) {
//     ^^^^^^^^^^^^^
// [context 1] The inverted type 'B<A<Never>>' is also not regular-bounded, so the type is not well-bounded.
//       ^^^^^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'A<Never>' doesn't conform to the bound 'A<num>' of the type parameter 'X'.
  C<A<Object?>>();
//  ^^^^^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'A<Object?>' doesn't conform to the bound 'A<Never>' of the type parameter 'X'.
}
''');
  }

  test_extensionType_variance_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<in T>(Object? it) {}
class B<X extends A<num>> {}

void f(B<A<Object>> ok, B<A<int>> bad) {}
//                      ^^^^^^^^^
// [context 1] The inverted type 'B<A<int>>' is also not regular-bounded, so the type is not well-bounded.
//                        ^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'A<int>' doesn't conform to the bound 'A<num>' of the type parameter 'X'.
''');
  }

  test_extensionType_variance_covariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<out T>(Object? it) {}
class B<X extends A<num>> {}

void f(B<A<int>> ok, B<A<Object>> bad) {}
//                   ^^^^^^^^^^^^
// [context 1] The inverted type 'B<A<Object>>' is also not regular-bounded, so the type is not well-bounded.
//                     ^^^^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'A<Object>' doesn't conform to the bound 'A<num>' of the type parameter 'X'.
''');
  }

  test_extensionType_variance_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<inout T>(Object? it) {}
class B<X extends A<num>> {}

void f(B<A<num>> ok, B<A<int>> bad1, B<A<Object>> bad2) {}
//                   ^^^^^^^^^
// [context 1] The inverted type 'B<A<int>>' is also not regular-bounded, so the type is not well-bounded.
//                     ^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'A<int>' doesn't conform to the bound 'A<num>' of the type parameter 'X'.
//                                   ^^^^^^^^^^^^
// [context 2] The inverted type 'B<A<Object>>' is also not regular-bounded, so the type is not well-bounded.
//                                     ^^^^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 2] 'A<Object>' doesn't conform to the bound 'A<num>' of the type parameter 'X'.
''');
  }

  test_extensionType_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics('''
extension type A<T extends num>(int it) {}

void f(A<String> a) {}
//       ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
''');
  }

  test_fieldFormalParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
class C {
  var f;
  C(G<B> this.f) {}
//  ^^^^
// [context 1] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//    ^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
}
''');
  }

  test_functionExpressionInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
void f() {
  (<T extends num>() {})<String>();
//                       ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_functionExpressionInvocation_implicitCall() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  void call<T extends num>() {}
}

void f(C c) {
  c<String>();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_functionExpressionInvocation_typeParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
void f<X extends void Function<T extends num>()>(X x) {
  x<String>();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_functionReference() async {
    await resolveTestCodeWithDiagnostics('''
void foo<T extends num>(T a) {}
void bar() {
  foo<String>;
//    ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_functionReference_matching() async {
    await resolveTestCodeWithDiagnostics('''
void foo<T extends num>(T a) {}
void bar() {
  foo<int>;
}
''');
  }

  test_functionReference_regularBounded() async {
    await resolveTestCodeWithDiagnostics('''
void foo<T>(T a) {}
void bar() {
  foo<String>;
}
''');
  }

  test_functionReturnType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
G<B> f() => throw 0;
// [context 1][column 1][length 4] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_functionTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {}
class B {}
class G<E extends A> {}
typedef G<B> f();
//      ^^^^
// [context 1] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//        ^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_functionTypedFormalParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {}
class B {}
class G<E extends A> {}
f(G<B> h()) {}
//^^^^
// [context 1] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//  ^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_genericFunctionTypeArgument_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
typedef F = T Function<T>(T);
typedef FB<T extends F> = S Function<S extends T>(S);
class CB<T extends F> {}
void f(CB<FB<F>> a) {}
//     ^^^^^^^^^
// [context 1] The inverted type 'CB<S Function<S extends T Function<T>(T)>(S)>' is also not regular-bounded, so the type is not well-bounded.
//        ^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'FB<F>' doesn't conform to the bound 'F' of the type parameter 'T'.
''');
  }

  test_genericFunctionTypeArgument_regularBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
typedef F1 = T Function<T>(T);
typedef F2 = S Function<S>(S);
class CB<T extends F1> {}
void f(CB<F2> a) {}
''');
  }

  test_implements() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
class C implements G<B>{}
//                   ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_is() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
var b = 1 is G<B>;
//           ^^^^
// [context 1] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//             ^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_metadata_beforeGenericMetadata() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: generic-metadata
class A<T extends int> {
  const A();
}

@A()
void f() {}
''');
  }

  test_metadata_matching() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {
  const A();
}

@A<int>()
void f() {}
''');
  }

  test_metadata_notMatching() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {
  const A();
}

@A<String>()
// ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
void f() {}
''');
  }

  test_metadata_notMatching_viaTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  const A();
}

typedef B<T extends num> = A<T>;

@B<String>()
// ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
void f() {}
''');
  }

  test_metadata_superBoundedAliasedType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {
  const A();
  const A.named();
}

typedef Id<T> = T;
typedef X = Id<A<dynamic>>;

@X()
// [diag.typeArgumentNotMatchingBounds][column 2][length 1] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
void f() {}
''');
  }

  test_methodInvocation_functionTypeCall() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(void Function<T extends num>() x) {
  x.call<String>();
//       ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_functionTypeCall_cascade() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(void Function<T extends num>() x) {
  x..call<String>();
//        ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_functionTypeCall_cascade_nullAware() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(void Function<T extends num>()? x) {
  x?..call<String>();
//         ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_functionTypeCall_dependentBound() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(void Function<T extends Comparable<T>>() x) {
  x.call<Object>();
//       ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'Object' doesn't conform to the bound 'Comparable<Object>' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_functionTypeCall_matching() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(void Function<T extends num>() x) {
  x.call<int>();
}
''');
  }

  test_methodInvocation_functionTypeCall_nullAware() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(void Function<T extends num>()? x) {
  x?.call<String>();
//        ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_functionTypeCall_ofTopLevelFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
void f<T extends num>() {}

void g() {
  f.call<String>();
//       ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_functionTypeCall_typeParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
void f<X extends void Function<T extends num>()>(X x) {
  x.call<String>();
//       ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_functionTypeCall_unqualified() async {
    await resolveTestCodeWithDiagnostics(r'''
extension E on void Function<T extends num>() {
  void f() {
    call<String>();
//       ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
  }
}
''');
  }

  test_methodInvocation_genericFunctionTypeArgument_match() async {
    await resolveTestCodeWithDiagnostics(r'''
typedef F = void Function<T extends num>();
void f<T extends void Function<X extends num>()>() {}
void g() {
  f<F>();
}
''');
  }

  test_methodInvocation_genericFunctionTypeArgument_mismatch() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
typedef F = void Function<T extends A>();
void f<T extends void Function<U extends B>()>() {}
void g() {
  f<F>();
//  ^
// [diag.typeArgumentNotMatchingBounds] 'F' doesn't conform to the bound 'void Function<U extends B>()' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_localFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
class Point<T extends num> {
  Point(T x, T y);
}

main() {
  Point<T> f<T extends num>(T x, T y) {
    return new Point<T>(x, y);
  }
  print(f<String>('hello', 'world'));
//        ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_method() async {
    await resolveTestCodeWithDiagnostics(r'''
class Point<T extends num> {
  Point(T x, T y);
}

class PointFactory {
  Point<T> point<T extends num>(T x, T y) {
    return new Point<T>(x, y);
  }
}

f(PointFactory factory) {
  print(factory.point<String>('hello', 'world'));
//                    ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodInvocation_topLevelFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
class Point<T extends num> {
  Point(T x, T y);
}

Point<T> f<T extends num>(T x, T y) {
  return new Point<T>(x, y);
}

main() {
  print(f<String>('hello', 'world'));
//        ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_methodReturnType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
class C {
  G<B> m() => throw 0;
//^^^^
// [context 1] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//  ^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
}
''');
  }

  test_new() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
f() { return new G<B>(); }
//                 ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_new_matching() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B extends A {}
class G<E extends A> {}
f() { return new G<B>(); }
''');
  }

  test_new_superTypeOfUpperBound() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B extends A {}
class C extends B {}
class G<E extends B> {}
f() { return new G<A>(); }
//                 ^
// [diag.typeArgumentNotMatchingBounds] 'A' doesn't conform to the bound 'B' of the type parameter 'E'.
''');
  }

  test_nonFunctionTypeAlias_body_typeArgument_mismatch() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<T extends A> {}
typedef X = G<B>;
//            ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'T'.
''');
  }

  test_nonFunctionTypeAlias_body_typeArgument_regularBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B extends A {}
class G<T extends A> {}
typedef X = G<B>;
''');
  }

  test_nonFunctionTypeAlias_body_typeArgument_superBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
typedef X = List<A>;
''');
  }

  test_nonFunctionTypeAlias_interfaceType_body_mismatch() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<T extends A> {}
typedef X = G<B>;
//            ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'T'.
''');
  }

  test_nonFunctionTypeAlias_interfaceType_body_regularBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
typedef X<T> = A;
''');
  }

  test_nonFunctionTypeAlias_interfaceType_body_superBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
typedef X<T> = A;
//             ^
// [context 1] The raw type was instantiated as 'A<A<dynamic>>', and is not regular-bounded.
// [diag.typeArgumentNotMatchingBounds][context 1] 'A<dynamic>' doesn't conform to the bound 'A<A<dynamic>>' of the type parameter 'T'.
''');
  }

  test_nonFunctionTypeAlias_interfaceType_declaredBeforeClass_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
typedef A<X extends num> = C<X>;
class C<in T extends num> {}
void f(A<Object?> a) {}
//     ^^^^^^^^^^
// [context 1] The inverted type 'A<Object?>' is also not regular-bounded, so the type is not well-bounded.
//       ^^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'Object?' doesn't conform to the bound 'num' of the type parameter 'X'.
''');
  }

  test_nonFunctionTypeAlias_interfaceType_parameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
typedef X<T extends A> = Map<int, T>;
void f(X<String> a) {}
//     ^^^^^^^^^
// [context 1] The inverted type 'X<String>' is also not regular-bounded, so the type is not well-bounded.
//       ^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'String' doesn't conform to the bound 'A' of the type parameter 'T'.
''');
  }

  test_nonFunctionTypeAlias_interfaceType_parameter_regularBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B extends A {}
typedef X<T extends A> = Map<int, T>;
void f(X<B> a) {}
''');
  }

  Future<void> test_nonFunctionTypeAlias_parameter() async {
    await resolveTestCodeWithDiagnostics('''
class A {}
class B extends A {}
class D<T> {}
typedef Alias<T extends B> = D<T>;
main() {
  D d = Alias<A>();
//  ^
// [diag.unusedLocalVariable] The value of the local variable 'd' isn't used.
//            ^
// [diag.typeArgumentNotMatchingBounds] 'A' doesn't conform to the bound 'B' of the type parameter 'T'.
}
''');
  }

  test_not_matching_bounds() async {
    // There should be an error, because Bar's type argument T is Foo, which
    // doesn't extends Foo<T>.
    var result = await resolveTestCodeWithDiagnostics('''
class Foo<T> {}
class Bar<T extends Foo<T>> {}
class Baz extends Bar {}
//                ^^^
// [context 1] The raw type was instantiated as 'Bar<Foo<dynamic>>', and is not regular-bounded.
// [diag.typeArgumentNotMatchingBounds][context 1] 'Foo<dynamic>' doesn't conform to the bound 'Foo<Foo<dynamic>>' of the type parameter 'T'.
void main() {}
''');
    // Instantiate-to-bounds should have instantiated "Bar" to "Bar<Foo>".
    assertType(result.findElement.class_('Baz').supertype, 'Bar<Foo<dynamic>>');
  }

  test_notRegularBounded_notSuperBounded_parameter_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
typedef A<X> = X Function(X);
typedef G<X extends A<X>> = void Function<Y extends X>();
foo(G g) {}
//  ^
// [context 1] The raw type was instantiated as 'G<dynamic Function(dynamic)>', and is not regular-bounded.
// [context 2] The inverted type 'G<Never Function(Never)>' is also not regular-bounded, so the type is not well-bounded.
// [diag.typeArgumentNotMatchingBounds][context 1][context 2] 'A<Never>' doesn't conform to the bound 'A<A<Never>>' of the type parameter 'X'.
''');
  }

  test_ofFunctionTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {}
class B {}
typedef F<T extends A>();
F<B> fff = (throw 42);
// [context 1][column 1][length 4] The inverted type 'F<B>' is also not regular-bounded, so the type is not well-bounded.
//^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'T'.
''');
  }

  test_ofFunctionTypeAlias_hasBound2_matching() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class MyClass<T> {}
typedef MyFunction<T, P extends MyClass<T>>();
class A<T, P extends MyClass<T>> {
  MyFunction<T, P> f = (throw 0);
}
''');
  }

  test_ofFunctionTypeAlias_hasBound_matching() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {}
class B extends A {}
typedef F<T extends A>();
F<A> fa = (throw 0);
F<B> fb = (throw 0);
''');
  }

  test_ofFunctionTypeAlias_noBound_matching() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
typedef F<T>();
F<int> f1 = (throw 0);
F<String> f2 = (throw 0);
''');
  }

  test_onDeclaration_constructorInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {}

extension E<T extends num> on A<T> {
  factory named() => throw 0;
}

void f() {
  A<String>.named();
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_onDeclaration_redirectingFactory() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

class B<T extends num> implements A {}

extension E1<T extends num> on B<T> {
  factory named() => throw 0;
}

extension E2 on A {
  factory redirected() = B<String>.named;
//                         ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_parameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
f(G<B> g) {}
//^^^^
// [context 1] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//  ^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_redirectingConstructor() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class X<T extends A> {
  X(int x, int y) {}
  factory X.name(int x, int y) = X<B>;
//                               ^^^^
// [diag.redirectToInvalidReturnType] The return type 'X<B>' of the redirected constructor isn't a subtype of 'X<T>'.
//                                 ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'T'.
}
''');
  }

  test_redirectingFactory_class() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
  factory A.named() = B<int>;
}

class B<T extends num> extends A {}

class C {
  C();
  factory C.named() = D<String>;
//                      ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}

class D<T extends num> extends C {}
''');
  }

  test_redirectingFactory_typeAlias_superBoundedAliasedType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> implements B {}

typedef Id<T> = T;
typedef X = Id<A<dynamic>>;

class B {
  factory B() = X;
//              ^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');
  }

  test_regression_42196() async {
    await resolveTestCodeWithDiagnostics(r'''
typedef G<X> = Function(X);
class A<X extends G<A<X,Y>>, Y extends X> {}

test<X>() { print("OK"); }

main() {
  test<A<G<A<Never, Never>>, dynamic>>();
}
''');
  }

  test_regression_42196_object() async {
    await resolveTestCodeWithDiagnostics(r'''
typedef G<X> = Function(X);
class A<X extends G<A<X, Y>>, Y extends Never> {}

test<X>() { print("OK"); }

main() {
  test<A<G<A<Never, Never>>, Object?>>();
}
''');
  }

  test_regression_42196_void() async {
    await resolveTestCodeWithDiagnostics(r'''
typedef G<X> = Function(X);
class A<X extends G<A<X, Y>>, Y extends Never> {}

test<X>() { print("OK"); }

main() {
  test<A<G<A<Never, Never>>, void>>();
}
''');
  }

  test_superBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<X extends A<X>> {}

A get foo => throw 0;
''');
  }

  test_superBounded_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Contra<in T> {}
class G<X extends Contra<X>> {}
G<Contra<Never>>? g;
''');
  }

  test_superBounded_contravariant_classTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin M {}
class Contra<in T> = Object with M;
class G<X extends Contra<X>> {}
G<Contra<Never>>? g;
''');
  }

  test_superBounded_contravariant_contravariantOuter() async {
    await resolveTestCodeWithDiagnostics(r'''
class Contra<in T> {}
class G<X extends int Function(Contra<int>)> {}
G<int Function(Contra<Object?>)>? g;
''');
  }

  test_superBounded_contravariant_enum() async {
    await resolveTestCodeWithDiagnostics(r'''
enum Contra<in T> { v }
class G<X extends Contra<X>> {}
G<Contra<Never>>? g;
''');
  }

  test_superBounded_contravariant_extensionType() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type Contra<in T>(Object? it) {}
class G<X extends Contra<X>> {}
G<Contra<Never>>? g;
''');
  }

  test_superBounded_contravariant_mixin() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin Contra<in T> {}
class G<X extends Contra<X>> {}
G<Contra<Never>>? g;
''');
  }

  test_superBounded_contravariant_top() async {
    await resolveTestCodeWithDiagnostics(r'''
class Contra<in T extends num> {}
Contra<Object?>? c;
// [context 1][column 1][length 16] The inverted type 'Contra<Object?>' is also not regular-bounded, so the type is not well-bounded.
//     ^^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'Object?' doesn't conform to the bound 'num' of the type parameter 'T'.
''');
  }

  test_superBounded_invariant_contravariantOuter_bottom() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class G<X extends int Function(Inv<Object?>)> {}
G<int Function(Inv<Never>)>? g;
// [context 1][column 1][length 28] The inverted type 'G<int Function(Inv<Never>)>' is also not regular-bounded, so the type is not well-bounded.
//^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'int Function(Inv<Never>)' doesn't conform to the bound 'int Function(Inv<Object?>)' of the type parameter 'X'.
''');
  }

  // Uses `int` instead of `void` as the return type so only the parameter
  // flips.
  test_superBounded_invariant_contravariantOuter_top() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class G<X extends int Function(Inv<Never>)> {}
G<int Function(Inv<Object?>)>? g;
''');
  }

  test_superBounded_recordType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends (num, {num f})> {}
A<(dynamic, {Object? f})>? a;
''');
  }

  test_superBounded_recordType_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends void Function((num,))> {}
A<void Function((Never,))>? a;
''');
  }

  test_superBounded_recordType_fBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends (A<T>?,)> {}
A<(dynamic,)>? a;
A? b;
''');
  }

  test_superBounded_recordType_notTop() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends (num, num)> {}
A<(dynamic, String)>? a;
// [context 1][column 1][length 21] The inverted type 'A<(Never, String)>' is also not regular-bounded, so the type is not well-bounded.
//^^^^^^^^^^^^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] '(Never, String)' doesn't conform to the bound '(num, num)' of the type parameter 'T'.
''');
  }

  test_typeArgumentList() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class C<E> {}
class D<E extends A> {}
C<D<B>> c = (throw 0);
//^^^^
// [context 1] The inverted type 'D<B>' is also not regular-bounded, so the type is not well-bounded.
//  ^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_typeLiteral_class() async {
    await resolveTestCodeWithDiagnostics('''
class C<T extends int> {}
var t = C<String>;
//      ^^^^^^^^^
// [context 1] The inverted type 'C<String>' is also not regular-bounded, so the type is not well-bounded.
//        ^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'String' doesn't conform to the bound 'int' of the type parameter 'T'.
''');
  }

  test_typeLiteral_functionTypeAlias() async {
    await resolveTestCodeWithDiagnostics('''
typedef Cb<T extends int> = void Function();
var t = Cb<String>;
//      ^^^^^^^^^^
// [context 1] The inverted type 'Cb<String>' is also not regular-bounded, so the type is not well-bounded.
//         ^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'String' doesn't conform to the bound 'int' of the type parameter 'T'.
''');
  }

  test_typeLiteral_typeAlias() async {
    await resolveTestCodeWithDiagnostics('''
class C {}
typedef D<T extends int> = C;
var t = D<String>;
//      ^^^^^^^^^
// [context 1] The inverted type 'D<String>' is also not regular-bounded, so the type is not well-bounded.
//        ^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'String' doesn't conform to the bound 'int' of the type parameter 'T'.
''');
  }

  test_typeParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class C {}
class G<E extends A> {}
class D<F extends G<B>> {}
//                ^^^^
// [context 1] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//                  ^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_variableDeclaration() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
class G<E extends A> {}
G<B> g = (throw 0);
// [context 1][column 1][length 4] The inverted type 'G<B>' is also not regular-bounded, so the type is not well-bounded.
//^
// [diag.typeArgumentNotMatchingBounds][context 1] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }

  test_with() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class B {}
mixin G<E extends A> {}
class C extends Object with G<B>{}
//                            ^
// [diag.typeArgumentNotMatchingBounds] 'B' doesn't conform to the bound 'A' of the type parameter 'E'.
''');
  }
}
