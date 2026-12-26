// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConstructorDeclarationResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ConstructorDeclarationResolutionTest extends PubPackageResolutionTest {
  test_augmentation_formalParameter_missingInAugmentation() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A(int x);
//^
// [context 1] The declaration being augmented.
}

augment class A {
  augment A() {
//          ^
// [diag.augmentationRequiredPositionalFormalParameterCount][context 1] The augmentation has 0 required positional formal parameters, but the declaration has 1.
    x;
//  ^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'x'.
  }
}
''');

    var node = result.findNode.singleUnqualifiedNameExpression;
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: x
  resolution: InvalidNamedReadResolution
    recoveryElement: <null>
  staticType: InvalidType
V1: SimpleIdentifier
  token: x
  element: <null>
  staticType: InvalidType
''');
  }

  test_augmentation_formalParameter_missingInAugmentation_initializer() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  final int f;
  A(int x);
//^
// [context 1] The declaration being augmented.
}

augment class A {
  augment A() : f = x;
//          ^
// [diag.augmentationRequiredPositionalFormalParameterCount][context 1] The augmentation has 0 required positional formal parameters, but the declaration has 1.
//                  ^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'x'.
}
''');

    var node = result.findNode.singleConstructorFieldInitializer;
    assertResolvedNodeText(node, r'''
ConstructorFieldInitializer
  fieldName2: f
  fieldName(v1): SimpleIdentifier
    token: f
    element: <testLibrary>::@class::A::@field::f
    staticType: null
  equals: =
  expression2: UnqualifiedNameExpression
    name: x
    resolution: InvalidNamedReadResolution
      recoveryElement: <null>
    staticType: InvalidType
  expression(v1): SimpleIdentifier
    token: x
    element: <null>
    staticType: InvalidType
  fieldElement: <testLibrary>::@class::A::@field::f
''');
  }

  test_augmentation_formalParameter_onlyInAugmentation() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A();
//^
// [context 1] The declaration being augmented.
}

augment class A {
  augment A([int x = 0]) {
//          ^
// [diag.augmentationOptionalPositionalFormalParameterCount][context 1] The augmentation has 1 optional positional formal parameters, but the declaration has 0.
    x;
  }
}
''');

    var node = result.findNode.singleUnqualifiedNameExpression;
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: x
  resolution: VariableReadResolution
    element: <testLibrary>::@class::A::@constructor::new::@formalParameter::x
    type: int
  staticType: int
V1: SimpleIdentifier
  token: x
  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::x
  staticType: int
''');
  }

  test_augmentation_formalParameter_onlyInAugmentation_constInitializer() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  final int f;
  const A();
//      ^
// [context 1] The declaration being augmented.
}

augment class A {
  augment const A([int x = 0]) : f = x;
//                ^
// [diag.augmentationOptionalPositionalFormalParameterCount][context 1] The augmentation has 1 optional positional formal parameters, but the declaration has 0.
}
''');

    var node = result.findNode.singleConstructorFieldInitializer;
    assertResolvedNodeText(node, r'''
ConstructorFieldInitializer
  fieldName2: f
  fieldName(v1): SimpleIdentifier
    token: f
    element: <testLibrary>::@class::A::@field::f
    staticType: null
  equals: =
  expression2: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@class::A::@constructor::new::@formalParameter::x
      type: int
    staticType: int
  expression(v1): SimpleIdentifier
    token: x
    element: <testLibrary>::@class::A::@constructor::new::@formalParameter::x
    staticType: int
  fieldElement: <testLibrary>::@class::A::@field::f
''');
  }

  test_factory_redirect_generic_instantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> implements B<T> {
  A(T a);
}
class B<U> {
  factory B(U a) = A<U>;
}

B<int> b = B(0);
''');

    nodeTextConfiguration.withRedirectedConstructors = true;

    var node = result.findNode
        .constructorInvocation('B(0)')
        .constructorReference;
    assertResolvedNodeText(node, r'''
ConstructorReference2
  qualifier: ConstructorQualifier
    name: B
    element: <testLibrary>::@class::B
    type: B<int>
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::B::@constructor::new
    substitution: {U: int}
    redirectedConstructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
      redirectedConstructor: <null>
''');
  }

  test_fieldShadowingWildcardParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  var v;
  var _;
  A(_) : v = _;
//           ^
// [diag.implicitThisReferenceInInitializer] The instance member '_' can't be accessed in an initializer.
}
''');

    var node = result.findNode.constructorFieldInitializer('v = _');
    assertResolvedNodeText(node, r'''
ConstructorFieldInitializer
  fieldName2: v
  fieldName(v1): SimpleIdentifier
    token: v
    element: <testLibrary>::@class::A::@field::v
    staticType: null
  equals: =
  expression2: UnqualifiedNameExpression
    name: _
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::_
      type: dynamic
    staticType: dynamic
  expression(v1): SimpleIdentifier
    token: _
    element: <testLibrary>::@class::A::@getter::_
    staticType: dynamic
  fieldElement: <testLibrary>::@class::A::@field::v
''');
  }

  test_formalParameterScope() async {
    var result = await resolveTestCodeWithDiagnostics('''
class a {}

class B {
  B(a a) {
    a;
  }
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('B(');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  typeName: B
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: a
          element: <testLibrary>::@class::a
          type: a
        name: a
        declaredFragment: <testLibraryFragment> a@28
          element: isPublic
            type: a
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      statements2
        ExpressionStatement
          expression2: UnqualifiedNameExpression
            name: a
            resolution: VariableReadResolution
              element: <testLibrary>::@class::B::@constructor::new::@formalParameter::a
              type: a
            staticType: a
          semicolon: ;
      rightBracket: }
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::B::@constructor::new
      type: B Function(a)
V1: ConstructorDeclaration
  typeName: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  parameters: FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: a
        element: <testLibrary>::@class::a
        type: a
      name: a
      declaredFragment: <testLibraryFragment> a@28
        element: isPublic
          type: a
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      statements
        ExpressionStatement
          expression: SimpleIdentifier
            token: a
            element: <testLibrary>::@class::B::@constructor::new::@formalParameter::a
            staticType: a
          semicolon: ;
      rightBracket: }
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::B::@constructor::new
      type: B Function(a)
''');
  }

  test_privateNamedParameter_accessInInitializer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  int? _x;
//     ^^
// [diag.unusedField] The value of the field '_x' isn't used.
  int? _y;
//     ^^
// [diag.unusedField] The value of the field '_y' isn't used.
  C({this._x}) : _y = _x;
}
''');

    var node = result.findNode.singleConstructorFieldInitializer;
    assertResolvedNodeText(node, r'''
ConstructorFieldInitializer
  fieldName2: _y
  fieldName(v1): SimpleIdentifier
    token: _y
    element: <testLibrary>::@class::C::@field::_y
    staticType: null
  equals: =
  expression2: UnqualifiedNameExpression
    name: _x
    resolution: VariableReadResolution
      element: <testLibrary>::@class::C::@constructor::new::@formalParameter::x
      type: int?
    staticType: int?
  expression(v1): SimpleIdentifier
    token: _x
    element: <testLibrary>::@class::C::@constructor::new::@formalParameter::x
    staticType: int?
  fieldElement: <testLibrary>::@class::C::@field::_y
''');
  }

  test_privateNamedParameter_fieldFormal() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  int? _x;
//     ^^
// [diag.unusedField] The value of the field '_x' isn't used.
  C({this._x});
}
''');

    var node = result.findNode.singleInBodyConstructorDeclaration;
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  typeName: C
  formalParameters: FormalParameterList
    leftParenthesis: (
    delimitedFormalParameters: DelimitedFormalParameters
      leftDelimiter: {
      formalParameters
        FieldFormalParameter
          thisKeyword: this
          period: .
          name: _x
          declaredFragment: <testLibraryFragment> x@31
            element: hasImplicitType isFinal isPublic
              type: int?
              field: <testLibrary>::@class::C::@field::_x
      rightDelimiter: }
    rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::C::@constructor::new
      type: C Function({int? x})
V1: ConstructorDeclaration
  typeName: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  parameters: FormalParameterList
    leftParenthesis: (
    leftDelimiter: {
    parameter: FieldFormalParameter
      thisKeyword: this
      period: .
      name: _x
      declaredFragment: <testLibraryFragment> x@31
        element: hasImplicitType isFinal isPublic
          type: int?
          field: <testLibrary>::@class::C::@field::_x
    rightDelimiter: }
    rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::C::@constructor::new
      type: C Function({int? x})
''');
  }

  test_privateNamedParameter_nonFieldFormal() async {
    // The user is incorrectly using a private named parameter for a non-field
    // parameter. This is erroneous, but resolve using the private name.
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  C({int? _x});
//        ^^
// [diag.privateNamedNonFieldParameter] Named parameters that don't refer to instance variables can't start with underscore.
}
''');

    var node = result.findNode.singleInBodyConstructorDeclaration;
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  typeName: C
  formalParameters: FormalParameterList
    leftParenthesis: (
    delimitedFormalParameters: DelimitedFormalParameters
      leftDelimiter: {
      formalParameters
        RegularFormalParameter
          type: NamedType
            name: int
            question: ?
            element: dart:core::@class::int
            type: int?
          name: _x
          declaredFragment: <testLibraryFragment> _x@20
            element: isPrivate
              type: int?
      rightDelimiter: }
    rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::C::@constructor::new
      type: C Function({int? _x})
V1: ConstructorDeclaration
  typeName: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  parameters: FormalParameterList
    leftParenthesis: (
    leftDelimiter: {
    parameter: RegularFormalParameter
      type: NamedType
        name: int
        question: ?
        element: dart:core::@class::int
        type: int?
      name: _x
      declaredFragment: <testLibraryFragment> _x@20
        element: isPrivate
          type: int?
    rightDelimiter: }
    rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::C::@constructor::new
      type: C Function({int? _x})
''');
  }

  test_redirectedConstructor_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A implements B {
  A.named();
}

class B {
  factory B() = A.named;
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory B');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: B
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <testLibrary>::@class::A::@constructor::named
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::B::@constructor::new
      type: B Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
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
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::B::@constructor::new
      type: B Function()
''');
  }

  test_redirectedConstructor_named_generic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> implements B<T> {
  A.named();
}

class B<U> {
  factory B() = A<U>.named;
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory B');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: B
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: U
            element: #E0 U
            type: U
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<U>
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: U}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::B::@constructor::new
      type: B<U> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: U
            element: #E0 U
            type: U
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<U>
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: U}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: U}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::B::@constructor::new
      type: B<U> Function()
''');
  }

  test_redirectedConstructor_named_inferred_typeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  factory A.redirected() = X.named;
}

class B<U> extends A<U> {
  B.named();
}

typedef X<V> = B<V>;
''');

    var node = result.findNode.inBodyConstructorDeclaration('redirected()');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: A
  period: .
  name: redirected
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B<T>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    selector: ConstructorSelector
      period: .
      name2: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::named
      substitution: {U: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  name: redirected
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B<T>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    period: .
    name: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::B::@constructor::named
        substitution: {U: T}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::named
      substitution: {U: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
''');
  }

  test_redirectedConstructor_named_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A implements B {
  A();
}

class B {
  factory B() = A.named;
//              ^^^^^^^
// [diag.redirectToMissingConstructor] The constructor 'A.named' couldn't be found in 'A'.
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory B');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: B
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    selector: ConstructorSelector
      period: .
      name2: named
    element: <null>
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::B::@constructor::new
      type: B Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    period: .
    name: SimpleIdentifier
      token: named
      element: <null>
      staticType: null
    element: <null>
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@class::B::@constructor::new
      type: B Function()
''');
  }

  test_redirectedConstructor_typeArguments_annotation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? _);
}

class B<T> implements C {}

class C {
  factory C() = B<(@A(-1) int,)>;
}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        UnaryOperatorInvocation
          operator: -
          operand: IntegerLiteral
            literal: 1
            staticType: int
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::_
          unaryOperator: negate
          element: dart:core::@class::int::@method::unary-
          staticType: int
      arguments(v1)
        PrefixExpression
          operator: -
          operand: IntegerLiteral
            literal: 1
            staticType: int
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::_
          element: dart:core::@class::int::@method::unary-
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      PrefixExpression
        operator: -
        operand: IntegerLiteral
          literal: 1
          staticType: int
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::_
        element: dart:core::@class::int::@method::unary-
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_redirectedConstructor_typeArguments_annotation_closure() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? _);
}

class B<T> implements C {}

class C {
  factory C() = B<(@A((e) => e) int,)>;
//                    ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
}
''');

    var node = result.findNode.functionExpression('(e) => e');
    assertResolvedNodeText(node, r'''
FunctionExpression
  parameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        name: e
        declaredFragment: <testLibraryFragment> e@96
          element: hasImplicitType isPublic
            type: dynamic
    rightParenthesis: )
  parameters(v1): FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      name: e
      declaredFragment: <testLibraryFragment> e@96
        element: hasImplicitType isPublic
          type: dynamic
    rightParenthesis: )
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression2: UnqualifiedNameExpression
      name: e
      resolution: VariableReadResolution
        element: e@96
        type: dynamic
      staticType: dynamic
    expression(v1): SimpleIdentifier
      token: e
      element: e@96
      staticType: dynamic
  declaredFragment: <testLibraryFragment> null@null
    element: null@null
      type: dynamic Function(dynamic)
  correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::_
  staticType: dynamic Function(dynamic)
''');
  }

  test_redirectedConstructor_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A implements B {
  A();
}

class B {
  factory B.named() = A;
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory B');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: B
  period: .
  name: named
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@55
    element: <testLibrary>::@class::B::@constructor::named
      type: B Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  period: .
  name: named
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <testLibrary>::@class::A::@constructor::new
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@55
    element: <testLibrary>::@class::B::@constructor::named
      type: B Function()
''');
  }

  test_redirectedConstructor_unnamed_generic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> implements B<T> {
  A();
}

class B<U> {
  factory B.named() = A<U>;
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory B');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: B
  period: .
  name: named
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: U
            element: #E0 U
            type: U
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<U>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: U}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@64
    element: <testLibrary>::@class::B::@constructor::named
      type: B<U> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  period: .
  name: named
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: U
            element: #E0 U
            type: U
        rightBracket: >
      element: <testLibrary>::@class::A
      type: A<U>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: U}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@64
    element: <testLibrary>::@class::B::@constructor::named
      type: B<U> Function()
''');
  }

  test_redirectedConstructor_unnamed_inferred() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> implements B<T> {
  A();
}

class B<U> {
  factory B.named() = A;
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory B');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: B
  period: .
  name: named
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<U>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: U}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@64
    element: <testLibrary>::@class::B::@constructor::named
      type: B<U> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  period: .
  name: named
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<U>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: U}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@64
    element: <testLibrary>::@class::B::@constructor::named
      type: B<U> Function()
''');
  }

  test_redirectedConstructor_unnamed_inferred_enclosingClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  factory A.redirected() = A;
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('redirected()');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: A
  period: .
  name: redirected
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<T>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  name: redirected
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<T>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
''');
  }

  test_redirectedConstructor_unnamed_inferred_extension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
}

extension E on A<int> {
  factory named() = A;
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory named');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  name: named
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@57
    element: <testLibrary>::@extension::E::@constructor::named
      type: A<int> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  name: named
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<int>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@57
    element: <testLibrary>::@extension::E::@constructor::named
      type: A<int> Function()
''');
  }

  test_redirectedConstructor_unnamed_inferred_genericExtension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
}

extension E<T> on A<T> {
  factory named() = A;
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory named');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  name: named
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A<T>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@58
    element: <testLibrary>::@extension::E::@constructor::named
      type: A<T> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  name: named
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A<T>
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@58
    element: <testLibrary>::@extension::E::@constructor::named
      type: A<T> Function()
''');
  }

  test_redirectedConstructor_unnamed_inferred_typeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  factory A.redirected() = X;
}

class B<U> extends A<U> {}

typedef X<V> = B<V>;
''');

    var node = result.findNode.inBodyConstructorDeclaration('redirected()');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: A
  period: .
  name: redirected
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B<T>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {U: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  name: redirected
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B<T>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {U: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
''');
  }

  test_redirectedConstructor_unnamed_inferred_typeAlias_enclosingClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  factory A.redirected() = X;
}

typedef X<V> = A<V>;
''');

    var node = result.findNode.inBodyConstructorDeclaration('redirected()');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: A
  period: .
  name: redirected
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A<T>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  name: redirected
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: A<T>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
''');
  }

  test_redirectedConstructor_unnamed_inferred_typeAlias_nullable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  factory A.redirected() = X;
}

class B<U> extends A<U> {}

typedef X<V> = B<V>?;
''');

    var node = result.findNode.inBodyConstructorDeclaration('redirected()');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: A
  period: .
  name: redirected
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B<T>?
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {U: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  name: redirected
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B<T>?
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {U: T}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
''');
  }

  test_redirectedConstructor_unnamed_inferred_typeAlias_typeArgument() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  factory A.redirected() = X;
}

class B2<U1, U2> extends A<U1> {}

typedef X<V> = B2<V, int>;
''');

    var node = result.findNode.inBodyConstructorDeclaration('redirected()');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: A
  period: .
  name: redirected
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B2<T, int>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B2::@constructor::new
      substitution: {U1: T, U2: int}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  name: redirected
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B2<T, int>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            T
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B2::@constructor::new
      substitution: {U1: T, U2: int}
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@32
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A<T> Function()
''');
  }

  test_redirectedConstructor_unnamed_typeAlias_notGenericClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
  factory A.redirected() = X;
}

class B extends A {}

typedef X<V> = B;
''');

    var node = result.findNode.inBodyConstructorDeclaration('redirected()');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: A
  period: .
  name: redirected
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            dynamic
    element: <testLibrary>::@class::B::@constructor::new
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@29
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  name: redirected
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: X
      element: <testLibrary>::@typeAlias::X
      type: B
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            dynamic
    element: <testLibrary>::@class::B::@constructor::new
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> redirected@29
    element: <testLibrary>::@class::A::@constructor::redirected
      type: A Function()
''');
  }

  test_redirectedConstructor_unnamed_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A implements B {
  A.named();
}

class B {
  factory B.named() = A;
//                    ^
// [diag.redirectToMissingConstructor] The constructor 'A' couldn't be found in 'A'.
}
''');

    var node = result.findNode.inBodyConstructorDeclaration('factory B');
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  factoryKeyword: factory
  typeName: B
  period: .
  name: named
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  factoryRedirectionTarget: ConstructorReference2
    qualifier: ConstructorQualifier
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <null>
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@61
    element: <testLibrary>::@class::B::@constructor::named
      type: B Function()
V1: ConstructorDeclaration
  factoryKeyword: factory
  typeName: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  period: .
  name: named
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  separator: =
  redirectedConstructor: ConstructorName
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    element: <null>
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> named@61
    element: <testLibrary>::@class::B::@constructor::named
      type: B Function()
''');
  }
}
