// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConstructorTearOffResolutionTest);
    defineReflectiveTests(ConstructorTearOffResolutionTest_TypeArgs);
    defineReflectiveTests(
      ConstructorTearOffResolutionTest_BeforeConstructorTearoffs,
    );
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ConstructorTearOffResolutionTest extends PubPackageResolutionTest {
  test_abstractClass_factory() async {
    var result = await resolveTestCodeWithDiagnostics('''
abstract class A {
  factory A() => A2();
}

class A2 implements A {}

foo() {
  A.new;
}
''');

    var node = result.findNode.constructorTearOff('A.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
''');
  }

  test_abstractClass_generative() async {
    var result = await resolveTestCodeWithDiagnostics('''
abstract class A {
  A();
}

foo() {
  A.new;
//^^^^^
// [diag.tearoffOfGenerativeConstructorOfAbstractClass] A generative constructor of an abstract class can't be torn off.
}
''');

    var node = result.findNode.constructorTearOff('A.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
''');
  }

  test_abstractClass_redirecting() async {
    var result = await resolveTestCodeWithDiagnostics('''
abstract class A {
  A(): this.two();

  A.two();
}

foo() {
  A.new;
//^^^^^
// [diag.tearoffOfGenerativeConstructorOfAbstractClass] A generative constructor of an abstract class can't be torn off.
}
''');

    var node = result.findNode.constructorTearOff('A.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
''');
  }

  test_class_generic_inferFromContext_never() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T extends num> {
  A.foo();
}

A<String> Function() bar() {
// [context 1][column 1][length 9] The inverted type 'A<String>' is also not regular-bounded, so the type is not well-bounded.
//^^^^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
  return A.foo;
}
''');

    var node = result.findNode.singleImplicitFunctionInstantiation;
    assertResolvedNodeText(node, r'''
ImplicitFunctionInstantiation
  operand: ConstructorTearOff
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<num>
    selector: ConstructorSelector
      period: .
      name2: foo
    element: <testLibrary>::@class::A::@constructor::foo
    staticType: A<T> Function<T extends num>()
  staticType: A<Never> Function()
  typeArgumentTypes
    Never
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: Never}
      staticType: null
      tearOffTypeArgumentTypes
        Never
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: Never}
  staticType: A<Never> Function()
''');
  }

  test_class_generic_named_inferTypeFromContext() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.foo();
}

A<int> Function() bar() {
  return A.foo;
}
''');

    var node = result.findNode.implicitFunctionInstantiation('A.foo;');
    assertResolvedNodeText(node, r'''
ImplicitFunctionInstantiation
  operand: ConstructorTearOff
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<dynamic>
    selector: ConstructorSelector
      period: .
      name2: foo
    element: <testLibrary>::@class::A::@constructor::foo
    staticType: A<T> Function<T>()
  staticType: A<int> Function()
  typeArgumentTypes
    int
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: int}
      staticType: null
      tearOffTypeArgumentTypes
        int
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_class_generic_named_uninstantiated() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.foo();
}

void bar() {
  A.foo;
}
''');

    var node = result.findNode.constructorTearOff('A.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A<dynamic>
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <testLibrary>::@class::A::@constructor::foo
  staticType: A<T> Function<T>()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
  staticType: A<T> Function<T>()
''');
  }

  test_class_generic_named_uninstantiated_bound() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T extends num> {
  A.foo();
}

void bar() {
  A.foo;
}
''');

    var node = result.findNode.constructorTearOff('A.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A<num>
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <testLibrary>::@class::A::@constructor::foo
  staticType: A<T> Function<T extends num>()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
  staticType: A<T> Function<T extends num>()
''');
  }

  test_class_generic_wrongNumberOfTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.named();
}

void f() {
  A<int, int>.named;
//^^^^^^^^^^^
// [diag.wrongNumberOfTypeArguments] The type 'A' is declared with 1 type parameters, but 2 type arguments were given.
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: <testLibrary>::@class::A
    type: A<InvalidType>
  selector: ConstructorSelector
    period: .
    name2: named
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: InvalidType}
  staticType: A<InvalidType> Function()
V1: ConstructorReference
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
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: InvalidType}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: InvalidType}
  staticType: A<InvalidType> Function()
''');
  }

  test_class_nonGeneric_const() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  const A();
}

const a1 = A.new;
''');

    var node = result.findNode.constructorTearOff('A.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
''');
  }

  test_class_nonGeneric_named() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.foo();
}

void bar() {
  A.foo;
}
''');

    var node = result.findNode.constructorTearOff('A.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <testLibrary>::@class::A::@constructor::foo
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
  staticType: A Function()
''');
  }

  test_class_nonGeneric_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A();
}

bar() {
  A.new;
}
''');

    var node = result.findNode.constructorTearOff('A.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
  staticType: A Function()
''');
  }

  test_extension_beforeStaticExtensions_named() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}

extension E on A {
  factory named(int a) => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}

void f() {
  E.named;
//  ^^^^^
// [diag.undefinedStaticMemberReadNotFound] The extension 'E' doesn't have a static member named 'named'.
}
''');
  }

  test_extension_beforeStaticExtensions_named_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}

extension E on A {
  factory named(int a) => throw 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  E.named;
//  ^^^^^
// [diag.undefinedStaticMemberReadNotFound] The extension 'E' doesn't have a static member named 'named'.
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
  E<int>.named;
//^
// [diag.disallowedTypeInstantiationExpression] Only a generic type, generic function, generic instance method, or generic constructor can have type arguments.
}
''');
  }

  test_extension_beforeStaticExtensions_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}

extension E on A {
  factory () => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}

void f() {
  E.new;
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The extension 'E' doesn't have a static member named 'new'.
}
''');
  }

  test_extension_generic_named_inferTypeFromContext() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

A<List<int>> Function(int) f() => E.named;
''');

    var node = result.findNode.singleImplicitFunctionInstantiation;
    assertResolvedNodeText(node, r'''
ImplicitFunctionInstantiation
  operand: ConstructorTearOff
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<List<dynamic>>
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: A<List<T>> Function<T>(T)
  staticType: A<List<int>> Function(int)
  typeArgumentTypes
    int
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
      tearOffTypeArgumentTypes
        int
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
  staticType: A<List<int>> Function(int)
''');
  }

  test_extension_generic_named_inferTypeFromContext_never() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T extends num> on A<T> {
  factory named() => throw 0;
}

A<String> Function() f() => E.named;
''');

    var node = result.findNode.singleImplicitFunctionInstantiation;
    assertResolvedNodeText(node, r'''
ImplicitFunctionInstantiation
  operand: ConstructorTearOff
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A<num>
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: A<T> Function<T extends num>()
  staticType: A<Never> Function()
  typeArgumentTypes
    Never
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: Never}
      staticType: null
      tearOffTypeArgumentTypes
        Never
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: Never}
  staticType: A<Never> Function()
''');
  }

  test_extension_generic_named_onNotGenericClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E<T> on A {
  factory named(T t) => throw 0;
}

void f() {
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function<T>(T)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function<T>(T)
''');
  }

  test_extension_generic_named_onTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

typedef B<V> = A<List<V>>;

extension E<T> on B<T> {
  factory named(T t) => throw 0;
}

void f() {
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A<List<dynamic>>
      alias: <testLibrary>::@typeAlias::B
        typeArguments
          dynamic
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A<List<T>> Function<T>(T)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A<List<T>> Function<T>(T)
''');
  }

  test_extension_generic_named_uninstantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A<List<dynamic>>
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A<List<T>> Function<T>(T)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A<List<T>> Function<T>(T)
''');
  }

  test_extension_generic_named_uninstantiated_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: E
    element: package:test/a.dart::@extension::E
    type: A<List<dynamic>>
  selector: ConstructorSelector
    period: .
    name2: named
  element: package:test/a.dart::@extension::E::@constructor::named
  staticType: A<List<T>> Function<T>(T)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: E
      element: package:test/a.dart::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  staticType: A<List<T>> Function<T>(T)
''');
  }

  test_extension_generic_named_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E<int>.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A<List<int>> Function(int)
V1: ConstructorReference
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
      type: null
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
  staticType: A<List<int>> Function(int)
''');
  }

  test_extension_generic_named_withTypeArguments_assignmentTarget() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E<int>.named = 0;
//       ^^^^^
// [diag.undefinedStaticMemberWriteWrongKind] The constructor 'named' in the extension 'E' can't be assigned to.
}
''');

    var node = result.findNode.singleDirectAssignment;
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: InvalidExpressionAssignmentTarget
    expression: ConstructorTearOff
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
      staticType: A<List<int>> Function(int)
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
        type: null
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
    staticType: A<List<int>> Function(int)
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

  test_extension_generic_named_withTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.E<int>.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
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
  staticType: A<List<int>> Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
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
      type: null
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
  staticType: A<List<int>> Function(int)
''');
  }

  test_extension_generic_named_withTypeArguments_nestedPropertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E<int>.named.hashCode;
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: ConstructorTearOff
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
    staticType: A<List<int>> Function(int)
  operator: .
  name: hashCode
  resolution: GetterInvocationResolution
    element: dart:core::@class::Object::@getter::hashCode
    type: int
  staticType: int
V1: PropertyAccess
  target: ConstructorReference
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
        type: null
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
    staticType: A<List<int>> Function(int)
  operator: .
  propertyName: SimpleIdentifier
    token: hashCode
    element: dart:core::@class::Object::@getter::hashCode
    staticType: int
  staticType: int
''');
  }

  test_extension_generic_unnamed_uninstantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}

void f() {
  E.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A<List<dynamic>>
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@extension::E::@constructor::new
  staticType: A<List<T>> Function<T>(T)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  staticType: A<List<T>> Function<T>(T)
''');
  }

  test_extension_generic_unnamed_uninstantiated_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.E.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: E
    element: package:test/a.dart::@extension::E
    type: A<List<dynamic>>
  selector: ConstructorSelector
    period: .
    name2: new
  element: package:test/a.dart::@extension::E::@constructor::new
  staticType: A<List<T>> Function<T>(T)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: E
      element: package:test/a.dart::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  staticType: A<List<T>> Function<T>(T)
''');
  }

  test_extension_generic_unnamed_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}

void f() {
  E<int>.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A<List<int>> Function(int)
V1: ConstructorReference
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
      type: null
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
  staticType: A<List<int>> Function(int)
''');
  }

  test_extension_generic_unnamed_withTypeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory (T t) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.E<int>.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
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
  staticType: A<List<int>> Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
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
      type: null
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
  staticType: A<List<int>> Function(int)
''');
  }

  test_extension_generic_wrongNumberOfTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

void f() {
  E<int, int>.named;
// ^^^^^^^^^^
// [diag.wrongNumberOfTypeArgumentsExtension] The extension 'E' is declared with 1 type parameters, but 2 type arguments were given.
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: <testLibrary>::@extension::E
    type: A<List<InvalidType>>
  selector: ConstructorSelector
    period: .
    name2: named
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@extension::E::@constructor::named
    substitution: {T: InvalidType}
  staticType: A<List<InvalidType>> Function(InvalidType)
V1: ConstructorReference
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
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: InvalidType}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: InvalidType}
  staticType: A<List<InvalidType>> Function(InvalidType)
''');
  }

  test_extension_notGeneric_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named(int a) => throw 0;
}

void f() {
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function(int)
''');
  }

  test_extension_notGeneric_named_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}

extension E on A {
  factory named(int a) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: E
    element: package:test/a.dart::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: package:test/a.dart::@extension::E::@constructor::named
  staticType: A Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: E
      element: package:test/a.dart::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  staticType: A Function(int)
''');
  }

  test_extension_notGeneric_named_invokeCall() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named(int a) => throw 0;
}

void f() {
  E.named.call(0);
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ConstructorTearOff
    qualifier: ConstructorQualifier
      name: E
      element: <testLibrary>::@extension::E
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: A Function(int)
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: A Function(int)
    invokeType: A Function(int)
    type: A
  staticType: A
V1: MethodInvocation
  target: ConstructorReference
    constructorName: ConstructorName
      type: NamedType
        name: E
        element: <testLibrary>::@extension::E
        type: null
      period: .
      name: SimpleIdentifier
        token: named
        element: <testLibrary>::@extension::E::@constructor::named
        staticType: null
      element: <testLibrary>::@extension::E::@constructor::named
    staticType: A Function(int)
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: A Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: A Function(int)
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
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: InvalidType
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: InvalidType Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: InvalidType Function()
''');
  }

  test_extension_notGeneric_named_onAbstractClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
''');
  }

  test_extension_notGeneric_named_onEnum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A { v }

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
''');
  }

  test_extension_notGeneric_named_onExtensionType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
''');
  }

  test_extension_notGeneric_named_onMixin() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  E.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
''');
  }

  test_extension_notGeneric_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory (int a) => throw 0;
}

void f() {
  E.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: E
    element: <testLibrary>::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@extension::E::@constructor::new
  staticType: A Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: E
      element: <testLibrary>::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  staticType: A Function(int)
''');
  }

  test_extension_notGeneric_unnamed_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}

extension E on A {
  factory (int a) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.E.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: E
    element: package:test/a.dart::@extension::E
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: package:test/a.dart::@extension::E::@constructor::new
  staticType: A Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: E
      element: package:test/a.dart::@extension::E
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  staticType: A Function(int)
''');
  }

  test_functionTypeAlias_instantiated_getter() async {
    var result = await resolveTestCodeWithDiagnostics('''
typedef Fn<T> = void Function(T);

void bar() {
  Fn<int>.foo;
//        ^^^
// [diag.classInstantiationAccessToMemberNoConstructors] The type alias 'Fn' doesn't have a constructor named 'foo'.
}

extension E on Type {
  int get foo => 1;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: InvalidType
V1: ConstructorReference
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

  test_onDeclaration_abstractClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_named() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A._();
}

extension E on A {
  factory named(int a) => throw 0;
  factory (int a) => throw 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  A.named;
//  ^^^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'named'.
}
''');
  }

  test_onDeclaration_class_beforeStaticExtensions_named_withTypeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
import 'a.dart';

void f() {
  A<num, int>.named;
//^^^^^^^^^^^^^^^^^
// [diag.classInstantiationAccessToUnknownMember] The class 'A' doesn't have a constructor named 'named'.
}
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
  X.named;
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: X
    element: <testLibrary>::@typeAlias::X
    type: A<dynamic, int>
      alias: <testLibrary>::@typeAlias::X
        typeArguments
          dynamic
  selector: ConstructorSelector
    period: .
    name2: named
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@extension::E::@constructor::named
    substitution: {V1: InvalidType, V2: InvalidType}
  staticType: InvalidType
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: null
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
  staticType: InvalidType
''');
  }

  test_onDeclaration_class_generic_named_genericTypeAlias_properRename() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V1, V2> on A<V1, V2> {
  factory named(V1 v1, V2 v2) => throw 0;
}

typedef X<T, U> = A<T, U>;

void f() {
  X.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: X
    element: <testLibrary>::@typeAlias::X
    type: A<dynamic, dynamic>
      alias: <testLibrary>::@typeAlias::X
        typeArguments
          dynamic
          dynamic
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A<V1, V2> Function<V1, V2>(V1, V2)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A<V1, V2> Function<V1, V2>(V1, V2)
''');
  }

  test_onDeclaration_class_generic_named_genericTypeAlias_properRename_inferTypeFromContext() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, V> {
  factory named() => throw 0;
}

typedef X<T, U> = A<T, U>;

A<int, int> Function() f() => X.named;
''');

    var node = result.findNode.singleImplicitFunctionInstantiation;
    assertResolvedNodeText(node, r'''
ImplicitFunctionInstantiation
  operand: ConstructorTearOff
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A<dynamic, dynamic>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            dynamic
            dynamic
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: A<V, V> Function<V>()
  staticType: A<int, int> Function()
  typeArgumentTypes
    int
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
      tearOffTypeArgumentTypes
        int
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  staticType: A<int, int> Function()
''');
  }

  test_onDeclaration_class_generic_named_inferTypeFromContext() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

A<int, int> Function(int) f() => A.named;
''');

    var node = result.findNode.singleImplicitFunctionInstantiation;
    assertResolvedNodeText(node, r'''
ImplicitFunctionInstantiation
  operand: ConstructorTearOff
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<dynamic, dynamic>
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: A<V, V> Function<V>(V)
  staticType: A<int, int> Function(int)
  typeArgumentTypes
    int
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: int}
      staticType: null
      tearOffTypeArgumentTypes
        int
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: int}
  staticType: A<int, int> Function(int)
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
  X.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: X
    element: <testLibrary>::@typeAlias::X
    type: A<num, int>
      alias: <testLibrary>::@typeAlias::X
  selector: ConstructorSelector
    period: .
    name2: named
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@extension::E::@constructor::named
    substitution: {V: int}
  staticType: A<num, int> Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: null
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
  staticType: A<num, int> Function(int)
''');
  }

  test_onDeclaration_class_generic_named_uninstantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A<dynamic, dynamic>
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A<V, V> Function<V>(V)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A<V, V> Function<V>(V)
''');
  }

  test_onDeclaration_class_generic_named_uninstantiated_importPrefix() async {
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
  p.A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: A
    element: package:test/a.dart::@class::A
    type: A<dynamic, dynamic>
  selector: ConstructorSelector
    period: .
    name2: named
  element: package:test/a.dart::@extension::E::@constructor::named
  staticType: A<V, V> Function<V>(V)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  staticType: A<V, V> Function<V>(V)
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
  A<num, int>.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A<num, int> Function(int)
V1: ConstructorReference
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
      type: null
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
  staticType: A<num, int> Function(int)
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments_assignmentTarget() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A<num, int>.named = 0;
//            ^^^^^
// [diag.undefinedStaticMemberWriteWrongKind] The constructor 'named' in the extension 'E' can't be assigned to.
}
''');

    var node = result.findNode.singleDirectAssignment;
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: InvalidExpressionAssignmentTarget
    expression: ConstructorTearOff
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
      staticType: A<num, int> Function(int)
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
        type: null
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
    staticType: A<num, int> Function(int)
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

  test_onDeclaration_class_generic_named_withTypeArguments_genericTypeAlias_nullable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
}

typedef X<T, U> = A<T, U>?;

void f() {
  X<num, int>.named;
//^^^^^^^^^^^^^^^^^
// [diag.classInstantiationAccessToUnknownMember] The class 'A' doesn't have a constructor named 'named'.
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: InvalidType
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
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
  p.A<num, int>.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A<num, int> Function(int)
V1: ConstructorReference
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
      type: null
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
  staticType: A<num, int> Function(int)
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments_insideExtension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;

  void foo() {
    A<V, V>.named;
  }
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: V
          element: #E0 V
          type: V
        NamedType
          name: V
          element: #E0 V
          type: V
      rightBracket: >
    element: <testLibrary>::@class::A
    type: A<V, V>
  selector: ConstructorSelector
    period: .
    name2: named
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@extension::E::@constructor::named
    substitution: {V: V}
  staticType: A<V, V> Function(V)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: V
            element: #E0 V
            type: V
          NamedType
            name: V
            element: #E0 V
            type: V
        rightBracket: >
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: V}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: V}
  staticType: A<V, V> Function(V)
''');
  }

  test_onDeclaration_class_generic_named_withTypeArguments_nestedPropertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A<num, int>.named.hashCode;
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: ConstructorTearOff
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
    staticType: A<num, int> Function(int)
  operator: .
  name: hashCode
  resolution: GetterInvocationResolution
    element: dart:core::@class::Object::@getter::hashCode
    type: int
  staticType: int
V1: PropertyAccess
  target: ConstructorReference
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
        type: null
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
    staticType: A<num, int> Function(int)
  operator: .
  propertyName: SimpleIdentifier
    token: hashCode
    element: dart:core::@class::Object::@getter::hashCode
    staticType: int
  staticType: int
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
  A<int>.named;
//^^^^^^
// [diag.wrongNumberOfTypeArguments] The type 'A' is declared with 2 type parameters, but 1 type arguments were given.
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A<InvalidType, InvalidType> Function(InvalidType)
V1: ConstructorReference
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
      type: null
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
  staticType: A<InvalidType, InvalidType> Function(InvalidType)
''');
  }

  test_onDeclaration_class_generic_unnamed_uninstantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
  factory (V v) => throw 0;
}

void f() {
  A.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A<dynamic, dynamic>
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@extension::E::@constructor::new
  staticType: A<V, V> Function<V>(V)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  staticType: A<V, V> Function<V>(V)
''');
  }

  test_onDeclaration_class_generic_unnamed_uninstantiated_importPrefix() async {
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
  p.A.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: A
    element: package:test/a.dart::@class::A
    type: A<dynamic, dynamic>
  selector: ConstructorSelector
    period: .
    name2: new
  element: package:test/a.dart::@extension::E::@constructor::new
  staticType: A<V, V> Function<V>(V)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  staticType: A<V, V> Function<V>(V)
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
  A<num, int>.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A<num, int> Function(int)
V1: ConstructorReference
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
      type: null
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
  staticType: A<num, int> Function(int)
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
  p.A<num, int>.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A<num, int> Function(int)
V1: ConstructorReference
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
      type: null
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
  staticType: A<num, int> Function(int)
''');
  }

  test_onDeclaration_class_notGeneric_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A._();
}

extension E on A {
  factory named(int a) => throw 0;
  factory (int a) => throw 0;
}

void f() {
  A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function(int)
''');
  }

  test_onDeclaration_class_notGeneric_named_genericExtension_typeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E<V> on A {
  factory named(V v) => throw 0;
}

typedef X = A;

void f() {
  X.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: X
    element: <testLibrary>::@typeAlias::X
    type: A
      alias: <testLibrary>::@typeAlias::X
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function<V>(V)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function<V>(V)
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
  X<int>.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
      alias: <testLibrary>::@typeAlias::X
        typeArguments
          int
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function<V>(V)
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function<V>(V)
''');
  }

  test_onDeclaration_class_notGeneric_named_genericTypeAlias_withTypeArguments_inferTypeFromContext() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E<V> on A {
  factory named(V v) => throw 0;
}

typedef X<T> = A;

A Function(String) f() => X<int>.named;
''');

    var node = result.findNode.singleImplicitFunctionInstantiation;
    assertResolvedNodeText(node, r'''
ImplicitFunctionInstantiation
  operand: ConstructorTearOff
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
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            int
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: A Function<V>(V)
  staticType: A Function(String)
  typeArgumentTypes
    String
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {V: String}
      staticType: null
      tearOffTypeArgumentTypes
        String
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {V: String}
  staticType: A Function(String)
''');
  }

  test_onDeclaration_class_notGeneric_named_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A._();
}

extension E on A {
  factory named(int a) => throw 0;
  factory (int a) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: package:test/a.dart::@extension::E::@constructor::named
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::named
  staticType: A Function(int)
''');
  }

  test_onDeclaration_class_notGeneric_named_invokeCall() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A._();
}

extension E on A {
  factory named(int a) => throw 0;
  factory (int a) => throw 0;
}

void f() {
  A.named.call(0);
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ConstructorTearOff
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: A Function(int)
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: A Function(int)
    invokeType: A Function(int)
    type: A
  staticType: A
V1: MethodInvocation
  target: ConstructorReference
    constructorName: ConstructorName
      type: NamedType
        name: A
        element: <testLibrary>::@class::A
        type: null
      period: .
      name: SimpleIdentifier
        token: named
        element: <testLibrary>::@extension::E::@constructor::named
        staticType: null
      element: <testLibrary>::@extension::E::@constructor::named
    staticType: A Function(int)
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: A Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: A Function(int)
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
  A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::#0::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::#0::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::#0::@constructor::named
  staticType: A Function()
''');
  }

  test_onDeclaration_class_notGeneric_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A._();
}

extension E on A {
  factory named(int a) => throw 0;
  factory (int a) => throw 0;
}

void f() {
  A.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: <testLibrary>::@extension::E::@constructor::new
  staticType: A Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
  staticType: A Function(int)
''');
  }

  test_onDeclaration_class_notGeneric_unnamed_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A._();
}

extension E on A {
  factory named(int a) => throw 0;
  factory (int a) => throw 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A.new;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
  staticType: A Function(int)
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@extension::E::@constructor::new
      staticType: null
    element: package:test/a.dart::@extension::E::@constructor::new
  staticType: A Function(int)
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
  A.foo;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <testLibrary>::@class::A::@constructor::foo
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
  staticType: A Function()
''');
  }

  test_onDeclaration_class_sameName_instanceGetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int get foo => 0;
}

extension E on A {
  factory foo() => throw 0;
}

void f() {
  A.foo;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <testLibrary>::@extension::E::@constructor::foo
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@constructor::foo
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::foo
  staticType: A Function()
''');
  }

  test_onDeclaration_class_sameName_staticGetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static int get foo => 0;
}

extension E on A {
  factory foo() => throw 0;
}

void f() {
  A.foo;
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@class::A::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: int
  element: <testLibrary>::@class::A::@getter::foo
  staticType: int
''');
  }

  test_onDeclaration_enum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A { v }

extension E on A {
  factory named() => throw 0;
}

void f() {
  A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@enum::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@enum::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
''');
  }

  test_onDeclaration_extensionType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@extensionType::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@extensionType::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
''');
  }

  test_onDeclaration_mixin() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin A {}

extension E on A {
  factory named() => throw 0;
}

void f() {
  A.named;
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@mixin::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: named
  element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@mixin::A
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
  staticType: A Function()
''');
  }

  test_prefixedAlias_nonGeneric_named() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  A.foo();
}
typedef TA = A;
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;
bar() {
  a.TA.foo;
}
''');

    var node = result.findNode.constructorTearOff('a.TA.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: a
      period: .
      element: <testLibraryFragment>::@prefix::a
    name: TA
    element: package:test/a.dart::@typeAlias::TA
    type: A
      alias: package:test/a.dart::@typeAlias::TA
  selector: ConstructorSelector
    period: .
    name2: foo
  element: package:test/a.dart::@class::A::@constructor::foo
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
      name: TA
      element: package:test/a.dart::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: package:test/a.dart::@class::A::@constructor::foo
      staticType: null
    element: package:test/a.dart::@class::A::@constructor::foo
  staticType: A Function()
''');
  }

  test_prefixedAlias_nonGeneric_unnamed() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  A();
}
typedef TA = A;
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;
bar() {
  a.TA.new;
}
''');

    var node = result.findNode.constructorTearOff('a.TA.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: a
      period: .
      element: <testLibraryFragment>::@prefix::a
    name: TA
    element: package:test/a.dart::@typeAlias::TA
    type: A
      alias: package:test/a.dart::@typeAlias::TA
  selector: ConstructorSelector
    period: .
    name2: new
  element: package:test/a.dart::@class::A::@constructor::new
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
      name: TA
      element: package:test/a.dart::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@class::A::@constructor::new
      staticType: null
    element: package:test/a.dart::@class::A::@constructor::new
  staticType: A Function()
''');
  }

  test_prefixedClass_nonGeneric_named() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  A.foo();
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;
bar() {
  a.A.foo;
}
''');

    var node = result.findNode.constructorTearOff('a.A.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: a
      period: .
      element: <testLibraryFragment>::@prefix::a
    name: A
    element: package:test/a.dart::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: foo
  element: package:test/a.dart::@class::A::@constructor::foo
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
      name: A
      element: package:test/a.dart::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: package:test/a.dart::@class::A::@constructor::foo
      staticType: null
    element: package:test/a.dart::@class::A::@constructor::foo
  staticType: A Function()
''');
  }

  test_prefixedClass_nonGeneric_unnamed() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  A();
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;
bar() {
  a.A.new;
}
''');

    var node = result.findNode.constructorTearOff('a.A.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: a
      period: .
      element: <testLibraryFragment>::@prefix::a
    name: A
    element: package:test/a.dart::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: new
  element: package:test/a.dart::@class::A::@constructor::new
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
      name: A
      element: package:test/a.dart::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: package:test/a.dart::@class::A::@constructor::new
      staticType: null
    element: package:test/a.dart::@class::A::@constructor::new
  staticType: A Function()
''');
  }

  test_typeAlias_generic_const() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  const A();
}
typedef TA<T> = A<T>;

const a = TA.new;
''');

    var node = result.findNode.constructorTearOff('TA.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    element: <testLibrary>::@typeAlias::TA
    type: A<dynamic>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          dynamic
  selector: ConstructorSelector
    period: .
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: T}
  staticType: A<T> Function<T>()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: T}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: T}
  staticType: A<T> Function<T>()
''');
  }

  test_typeAlias_generic_named_uninstantiated() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T, U> {
  A.foo();
}
typedef TA<U> = A<String, U>;

bar() {
  TA.foo;
}
''');

    var node = result.findNode.constructorTearOff('TA.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    element: <testLibrary>::@typeAlias::TA
    type: A<String, dynamic>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          dynamic
  selector: ConstructorSelector
    period: .
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::foo
    substitution: {T: String, U: U}
  staticType: A<String, U> Function<U>()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: String, U: U}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: String, U: U}
  staticType: A<String, U> Function<U>()
''');
  }

  test_typeAlias_generic_wrongNumberOfTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.named();
}

typedef X<V> = A<List<V>>;

void f() {
  X<int, int>.named;
//^^^^^^^^^^^
// [diag.wrongNumberOfTypeArguments] The type 'X' is declared with 1 type parameters, but 2 type arguments were given.
}
''');

    var node = result.findNode.singleConstructorTearOff;
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: <testLibrary>::@typeAlias::X
    type: A<List<InvalidType>>
      alias: <testLibrary>::@typeAlias::X
        typeArguments
          InvalidType
  selector: ConstructorSelector
    period: .
    name2: named
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: List<InvalidType>}
  staticType: A<List<InvalidType>> Function()
V1: ConstructorReference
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
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::X
      type: null
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: List<InvalidType>}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: List<InvalidType>}
  staticType: A<List<InvalidType>> Function()
''');
  }

  test_typeAlias_instantiated_const() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  const A();
}
typedef TA = A<int>;

const a = TA.new;
''');

    var node = result.findNode.constructorTearOff('TA.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    element: <testLibrary>::@typeAlias::TA
    type: A<int>
      alias: <testLibrary>::@typeAlias::TA
  selector: ConstructorSelector
    period: .
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_typeAlias_instantiated_named() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.foo();
}
typedef TA = A<int>;

bar() {
  TA.foo;
}
''');

    var node = result.findNode.constructorTearOff('TA.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    element: <testLibrary>::@typeAlias::TA
    type: A<int>
      alias: <testLibrary>::@typeAlias::TA
  selector: ConstructorSelector
    period: .
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::foo
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_typeArguments_nestedPropertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C<T> {}
var x = C<int>.new.hashCode;
''');

    var node = result.findNode.singleTopLevelVariable.initializer!;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: ConstructorTearOff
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
      name2: new
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::C::@constructor::new
      substitution: {T: int}
    staticType: C<int> Function()
  operator: .
  name: hashCode
  resolution: GetterInvocationResolution
    element: dart:core::@class::Object::@getter::hashCode
    type: int
  staticType: int
V1: PropertyAccess
  target: ConstructorReference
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
        type: null
      period: .
      name: SimpleIdentifier
        token: new
        element: SubstitutedConstructorElementImpl
          baseElement: <testLibrary>::@class::C::@constructor::new
          substitution: {T: int}
        staticType: null
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::C::@constructor::new
        substitution: {T: int}
    staticType: C<int> Function()
  operator: .
  propertyName: SimpleIdentifier
    token: hashCode
    element: dart:core::@class::Object::@getter::hashCode
    staticType: int
  staticType: int
''');
  }
}

@reflectiveTest
class ConstructorTearOffResolutionTest_BeforeConstructorTearoffs
    extends PubPackageResolutionTest
    with BeforeConstructorTearoffsMixin {
  test_class_generic_nonConstructor() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  static int i = 1;
}

void bar() {
  A<int>.i;
// ^^^^^
// [diag.experimentNotEnabled] This requires the 'constructor-tearoffs' language feature to be enabled.
}
''');

    var node = result.findNode.constructorTearOff('A<int>.i;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: i
  element: <null>
  staticType: InvalidType
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: i
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
''');
  }

  test_constructorTearoff() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.foo();
}

void bar() {
  A.foo;
//^^^^^
// [diag.sdkVersionConstructorTearoffs] Tearing off a constructor requires the 'constructor-tearoffs' language feature.
}
''');

    var node = result.findNode.constructorTearOff('A.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: A
    element: <testLibrary>::@class::A
    type: A
  selector: ConstructorSelector
    period: .
    name2: foo
  element: <testLibrary>::@class::A::@constructor::foo
  staticType: A Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
  staticType: A Function()
''');
  }
}

@reflectiveTest
class ConstructorTearOffResolutionTest_TypeArgs
    extends PubPackageResolutionTest {
  test_alias_generic_const() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T, U> {
  const A.foo();
}
typedef TA<T, U> = A<U, T>;

const a = TA<int, String>.foo;
''');

    var node = result.findNode.constructorTearOff('TA<int, String>.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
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
    element: <testLibrary>::@typeAlias::TA
    type: A<String, int>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          int
          String
  selector: ConstructorSelector
    period: .
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::foo
    substitution: {T: String, U: int}
  staticType: A<String, int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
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
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: String, U: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: String, U: int}
  staticType: A<String, int> Function()
''');
  }

  test_alias_generic_const_differingNumberOfTypeParameters() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T, U> {
  A.foo() {}
}
typedef TA<T> = A<T, String>;

const x = TA<int>.foo;
''');

    var node = result.findNode.constructorTearOff('TA<int>.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: <testLibrary>::@typeAlias::TA
    type: A<int, String>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          int
  selector: ConstructorSelector
    period: .
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::foo
    substitution: {T: int, U: String}
  staticType: A<int, String> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: int, U: String}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: int, U: String}
  staticType: A<int, String> Function()
''');
  }

  test_alias_generic_named() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T, U> {
  A.foo();
}
typedef TA<T, U> = A<U, T>;

void bar() {
  TA<int, String>.foo;
}
''');

    var node = result.findNode.constructorTearOff('TA<int, String>.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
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
    element: <testLibrary>::@typeAlias::TA
    type: A<String, int>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          int
          String
  selector: ConstructorSelector
    period: .
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::foo
    substitution: {T: String, U: int}
  staticType: A<String, int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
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
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: String, U: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: String, U: int}
  staticType: A<String, int> Function()
''');
  }

  test_alias_generic_uninstantiated_const() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T, U> {
  const A.foo();
}
typedef TA<T, U> = A<U, T>;

const a = TA.foo;
''');

    var node = result.findNode.constructorTearOff('TA.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    element: <testLibrary>::@typeAlias::TA
    type: A<dynamic, dynamic>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          dynamic
          dynamic
  selector: ConstructorSelector
    period: .
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::foo
    substitution: {T: U, U: T}
  staticType: A<U, T> Function<T, U>()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: U, U: T}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: U, U: T}
  staticType: A<U, T> Function<T, U>()
''');
  }

  test_alias_generic_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A();
}
typedef TA<T> = A<T>;

void bar() {
  TA<int>.new;
}
''');

    var node = result.findNode.constructorTearOff('TA<int>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: <testLibrary>::@typeAlias::TA
    type: A<int>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          int
  selector: ConstructorSelector
    period: .
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_alias_generic_with_inferred_type_parameter() async {
    await resolveTestCodeWithDiagnostics('''
class C<T> {
  final T x;
  C(this.x);
}
typedef Direct<T> = C<T>;
void main() {
  var x = const <C<int> Function(int)>[Direct.new];
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'x' isn't used.
}
''');
  }

  test_alias_genericWithBound_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A();
}
typedef TA<T extends num> = A<T>;

void bar() {
  TA<int>.new;
}
''');

    var node = result.findNode.constructorTearOff('TA<int>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: <testLibrary>::@typeAlias::TA
    type: A<int>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          int
  selector: ConstructorSelector
    period: .
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_alias_genericWithBound_unnamed_badBound() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A();
}
typedef TA<T extends num> = A<T>;

void bar() {
  TA<String>.new;
//   ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');

    var node = result.findNode.constructorTearOff('TA<String>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    name: TA
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: String
          element: dart:core::@class::String
          type: String
      rightBracket: >
    element: <testLibrary>::@typeAlias::TA
    type: A<String>
      alias: <testLibrary>::@typeAlias::TA
        typeArguments
          String
  selector: ConstructorSelector
    period: .
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: String}
  staticType: A<String> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      name: TA
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
            element: dart:core::@class::String
            type: String
        rightBracket: >
      element: <testLibrary>::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: String}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: String}
  staticType: A<String> Function()
''');
  }

  test_class_generic_const() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  const A();
}

const a = A<int>.new;
''');

    var node = result.findNode.constructorTearOff('A<int>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_class_generic_named() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.foo();
}

void bar() {
  A<int>.foo;
}
''');

    var node = result.findNode.constructorTearOff('A<int>.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::foo
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_class_generic_named_cascade() async {
    await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.foo();
}

void bar() {
  A<int>..foo;
// ^
// [diag.undefinedOperator] The operator '<' isn't defined for the type 'Type'.
//     ^
// [diag.equalityCannotBeEqualityOperand] A comparison expression can't be an operand of another comparison expression.
//      ^^
// [diag.missingIdentifier] Expected an identifier.
}
''');
    // The parser produces nonsense here because the `<` disambiguates as a
    // relational operator, so no need to assert anything about analysis
    // results.
  }

  test_class_generic_named_nullAware() async {
    await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.foo();
}

void bar() {
  A<int>?.foo;
// ^
// [diag.undefinedOperator] The operator '<' isn't defined for the type 'Type'.
//     ^
// [diag.equalityCannotBeEqualityOperand] A comparison expression can't be an operand of another comparison expression.
//      ^^
// [diag.missingIdentifier] Expected an identifier.
}
''');
    // The parser produces nonsense here because the `<` disambiguates as a
    // relational operator, so no need to assert anything about analysis
    // results.
  }

  test_class_generic_named_typeArgs() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.foo();
}

void bar() {
  A<int>.foo<int>;
//          ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'A.foo' doesn't have type parameters.
}
''');

    var node = result.findNode.constructorTearOff('A<int>.foo<int>;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::foo
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::foo
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::foo
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_class_generic_new_typeArgs() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.new();
}

void bar() {
  A<int>.new<int>;
//          ^^^^^
// [diag.wrongNumberOfTypeArgumentsConstructor] The constructor 'A.new' doesn't have type parameters.
}
''');

    var node = result.findNode.constructorTearOff('A<int>.new<int>;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_class_generic_nonConstructor() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  static int i = 1;
}

void bar() {
  A<int>.i;
//^^^^^^^^
// [diag.classInstantiationAccessToStaticMember] The static member 'i' can't be accessed on a class instantiation.
}
''');

    var node = result.findNode.constructorTearOff('A<int>.i;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: i
  element: <null>
  staticType: InvalidType
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: i
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
''');
  }

  test_class_generic_nothing_hasNamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A.foo();
}

void bar() {
  A<int>.;
//       ^
// [diag.missingIdentifier] Expected an identifier.
}
''');

    var node = result.findNode.constructorTearOff('A<int>.;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: <empty> <synthetic>
  element: <null>
  staticType: InvalidType
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: <empty> <synthetic>
      element: <null>
      staticType: null
    element: <null>
  staticType: InvalidType
''');
  }

  test_class_generic_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A();
}

void bar() {
  A<int>.new;
}
''');

    var node = result.findNode.constructorTearOff('A<int>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_class_generic_unnamed_partOfPropertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  A();
}

void bar() {
  A<int>.new.runtimeType;
}
''');

    var node = result.findNode.constructorTearOff('A<int>.new');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_class_genericWithBound_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T extends num> {
  A();
}

void bar() {
  A<int>.new;
}
''');

    var node = result.findNode.constructorTearOff('A<int>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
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
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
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
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_class_genericWithBound_unnamed_badBound() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T extends num> {
  A();
}

void bar() {
  A<String>.new;
//  ^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'String' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');

    var node = result.findNode.constructorTearOff('A<String>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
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
  selector: ConstructorSelector
    period: .
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: String}
  staticType: A<String> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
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
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: String}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: String}
  staticType: A<String> Function()
''');
  }

  test_prefixedAlias_generic_named() async {
    newFile('$testPackageLibPath/a.dart', '''
class C<T, U> {
  C.named(T first, U second);
}
typedef A<V> = C<int, V>;
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

var x = p.A<String>.named;
''');

    assertResolvedNodeText(
      result.findNode.constructorTearOff('p.A<String>.named'),
      r'''
ConstructorTearOff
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
      alias: package:test/a.dart::@typeAlias::A
        typeArguments
          String
  selector: ConstructorSelector
    period: .
    name2: named
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::C::@constructor::named
    substitution: {T: int, U: String}
  staticType: C<int, String> Function(int, String)
V1: ConstructorReference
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
      type: null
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
  staticType: C<int, String> Function(int, String)
''',
    );
  }

  test_prefixedAlias_generic_unnamed() async {
    newFile('$testPackageLibPath/a.dart', '''
class A<T> {
  A();
}
typedef TA<T> = A<T>;
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;
void bar() {
  a.TA<int>.new;
}
''');

    var node = result.findNode.constructorTearOff('a.TA<int>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: a
      period: .
      element: <testLibraryFragment>::@prefix::a
    name: TA
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: package:test/a.dart::@typeAlias::TA
    type: A<int>
      alias: package:test/a.dart::@typeAlias::TA
        typeArguments
          int
  selector: ConstructorSelector
    period: .
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
      name: TA
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: package:test/a.dart::@typeAlias::TA
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_prefixedClass_generic_named() async {
    newFile('$testPackageLibPath/a.dart', '''
class A<T> {
  A.foo();
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;
void bar() {
  a.A<int>.foo;
}
''');

    var node = result.findNode.constructorTearOff('a.A<int>.foo;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: a
      period: .
      element: <testLibraryFragment>::@prefix::a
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
    name2: foo
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::A::@constructor::foo
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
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
      type: null
    period: .
    name: SimpleIdentifier
      token: foo
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::foo
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::foo
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_prefixedClass_generic_targetOfFunctionCall() async {
    newFile('$testPackageLibPath/a.dart', '''
class A<T> {
  A();
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;
extension on Function {
  void m() {}
}
void bar() {
  a.A<int>.new.m();
}
''');

    var node = result.findNode.constructorTearOff('a.A<int>.new');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: a
      period: .
      element: <testLibraryFragment>::@prefix::a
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
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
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
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }

  test_prefixedClass_generic_unnamed() async {
    newFile('$testPackageLibPath/a.dart', '''
class A<T> {
  A();
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as a;
void bar() {
  a.A<int>.new;
}
''');

    var node = result.findNode.constructorTearOff('a.A<int>.new;');
    assertResolvedNodeText(node, r'''
ConstructorTearOff
  qualifier: ConstructorQualifier
    importPrefix: ImportPrefixReference
      name: a
      period: .
      element: <testLibraryFragment>::@prefix::a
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
    name2: new
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::A::@constructor::new
    substitution: {T: int}
  staticType: A<int> Function()
V1: ConstructorReference
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: a
        period: .
        element: <testLibraryFragment>::@prefix::a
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
      type: null
    period: .
    name: SimpleIdentifier
      token: new
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::new
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::new
      substitution: {T: int}
  staticType: A<int> Function()
''');
  }
}
