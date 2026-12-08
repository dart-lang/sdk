// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(OptionalConstResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class OptionalConstResolutionTest extends PubPackageResolutionTest {
  test_instantiateToBounds_notPrefixed_named() async {
    var node = await _resolveImplicitConst('B.named()');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
      name: B
      element: package:test/a.dart::@class::B
      type: B<num>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::B::@constructor::named
      substitution: {T: num}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: B<num>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: B
      element: package:test/a.dart::@class::B
      type: B<num>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::B::@constructor::named
        substitution: {T: num}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::B::@constructor::named
      substitution: {T: num}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: B<num>
''');
  }

  test_instantiateToBounds_notPrefixed_unnamed() async {
    var node = await _resolveImplicitConst('B()');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
      name: B
      element: package:test/a.dart::@class::B
      type: B<num>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::B::@constructor::new
      substitution: {T: num}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: B<num>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      name: B
      element: package:test/a.dart::@class::B
      type: B<num>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::B::@constructor::new
      substitution: {T: num}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: B<num>
''');
  }

  test_instantiateToBounds_prefixed_named() async {
    var node = await _resolveImplicitConst('p.B.named()', prefix: 'p');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: package:test/b.dart::<fragment>::@prefix::p
      name: B
      element: package:test/a.dart::@class::B
      type: B<num>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::B::@constructor::named
      substitution: {T: num}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: B<num>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: package:test/b.dart::<fragment>::@prefix::p
      name: B
      element: package:test/a.dart::@class::B
      type: B<num>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::B::@constructor::named
        substitution: {T: num}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::B::@constructor::named
      substitution: {T: num}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: B<num>
''');
  }

  test_instantiateToBounds_prefixed_unnamed() async {
    var node = await _resolveImplicitConst('p.B()', prefix: 'p');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: package:test/b.dart::<fragment>::@prefix::p
      name: B
      element: package:test/a.dart::@class::B
      type: B<num>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::B::@constructor::new
      substitution: {T: num}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: B<num>
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: package:test/b.dart::<fragment>::@prefix::p
      name: B
      element: package:test/a.dart::@class::B
      type: B<num>
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::B::@constructor::new
      substitution: {T: num}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: B<num>
''');
  }

  test_notPrefixed_named() async {
    var node = await _resolveImplicitConst('A.named()');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: package:test/a.dart::@class::A::@constructor::named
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
      token: named
      element: package:test/a.dart::@class::A::@constructor::named
      staticType: null
    element: package:test/a.dart::@class::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_notPrefixed_unnamed() async {
    var node = await _resolveImplicitConst('A()');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@class::A::@constructor::new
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
    element: package:test/a.dart::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_prefixed_named() async {
    var node = await _resolveImplicitConst('p.A.named()', prefix: 'p');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: package:test/b.dart::<fragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: package:test/a.dart::@class::A::@constructor::named
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: package:test/b.dart::<fragment>::@prefix::p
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
    rightParenthesis: )
  staticType: A
''');
  }

  test_prefixed_unnamed() async {
    var node = await _resolveImplicitConst('p.A()', prefix: 'p');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: package:test/b.dart::<fragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
V1: InstanceCreationExpression
  constructorName: ConstructorName
    type: NamedType
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: package:test/b.dart::<fragment>::@prefix::p
      name: A
      element: package:test/a.dart::@class::A
      type: A
    element: package:test/a.dart::@class::A::@constructor::new
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: A
''');
  }

  test_prefixed_unnamed_generic() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C<T> {
  const C();
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

const x = p.C<int>();
''');

    var node = result.findNode.constructorInvocation('p.C<int>()');
    assertResolvedNodeText(node, r'''
TypeQualifiedConstructorInvocation
  constructorReference: ConstructorReference2
    typeReference: ConstructorTypeReference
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
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::C::@constructor::new
      substitution: {T: int}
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
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::C::@constructor::new
      substitution: {T: int}
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticType: C<int>
''');
  }

  Future<TypeQualifiedConstructorInvocation> _resolveImplicitConst(
    String expr, {
    String? prefix,
  }) async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  const A();
  const A.named();
}
class B<T extends num> {
  const B();
  const B.named();
}
''');

    if (prefix != null) {
      newFile('$testPackageLibPath/b.dart', '''
import 'a.dart' as $prefix;
const a = $expr;
''');
    } else {
      newFile('$testPackageLibPath/b.dart', '''
import 'a.dart';
const a = $expr;
''');
    }

    var result = await resolveTestCode(r'''
import 'b.dart';
var v = a;
''');

    var resolution =
        result.findNode.unqualifiedNameExpression('a;').resolution
            as NamedReadResolutionWithElement;
    var vg = resolution.element as PropertyAccessorElementImpl;
    var variable = vg.variable;

    // The initializer of an imported variable is in the element model.
    nodeTextConfiguration.withCheckingTokenStream = false;
    return variable.constantInitializer2 as TypeQualifiedConstructorInvocation;
  }
}
