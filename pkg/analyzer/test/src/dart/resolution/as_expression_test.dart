// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AsExpressionResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class AsExpressionResolutionTest extends PubPackageResolutionTest {
  test_expression_constVariable() async {
    var result = await resolveTestCodeWithDiagnostics('''
const num a = 1.2;
const int b = a as int;
//            ^^^^^^^^
// [diag.constEvalThrowsException] Evaluation of this constant expression throws an exception.
''');

    var node = result.findNode.asExpression('as int');
    assertResolvedNodeText(node, r'''
AsExpression
  expression2: UnqualifiedNameExpression
    name: a
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::a
      type: num
    staticType: num
  expression(v1): SimpleIdentifier
    token: a
    element: <testLibrary>::@getter::a
    staticType: num
  asOperator: as
  type: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  staticType: int
''');
  }

  test_expression_localVariable() async {
    var result = await resolveTestCodeWithDiagnostics('''
void f() {
  num v = 42;
  v as int;
}
''');

    var node = result.findNode.singleAsExpression;
    assertResolvedNodeText(node, r'''
AsExpression
  expression2: UnqualifiedNameExpression
    name: v
    resolution: VariableReadResolution
      element: v@17
      type: num
    staticType: num
  expression(v1): SimpleIdentifier
    token: v
    element: v@17
    staticType: num
  asOperator: as
  type: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  staticType: int
''');
  }

  test_expression_super() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  void f() {
    super as T;
//  ^^^^^
// [diag.missingAssignableSelector] Missing selector such as '.identifier' or '[0]'.
  }
}
''');

    var node = result.findNode.singleAsExpression;
    assertResolvedNodeText(node, r'''
AsExpression
  expression2: InvalidSuperExpression
    superReference: SuperReference
      superKeyword: super
    staticType: InvalidType
  expression(v1): SuperExpression
    superKeyword: super
    staticType: A<T>
  asOperator: as
  type: NamedType
    name: T
    element: #E0 T
    type: T
  staticType: T
''');
  }

  test_expression_switchExpression() async {
    var result = await resolveTestCodeWithDiagnostics('''
void f(Object? x) {
  (switch (x) {
    _ => 0,
  } as double);
}
''');

    var node = result.findNode.singleAsExpression;
    assertResolvedNodeText(node, r'''
AsExpression
  expression2: SwitchExpression
    switchKeyword: switch
    leftParenthesis: (
    expression2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: Object?
      staticType: Object?
    expression(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: Object?
    rightParenthesis: )
    leftBracket: {
    cases
      SwitchExpressionCase
        guardedPattern: GuardedPattern
          pattern: WildcardPattern
            name: _
            matchedValueType: Object?
        arrow: =>
        expression2: IntegerLiteral
          literal: 0
          staticType: int
    rightBracket: }
    staticType: int
  asOperator: as
  type: NamedType
    name: double
    element: dart:core::@class::double
    type: double
  staticType: double
''');
  }

  test_type_annotationInType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  const A(int _);
}

void f(Object o) {
  o as (@A(0) int,);
}
''');

    var node = result.findNode.singleAsExpression;
    assertResolvedNodeText(node, r'''
AsExpression
  expression2: UnqualifiedNameExpression
    name: o
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::o
      type: Object
    staticType: Object
  expression(v1): SimpleIdentifier
    token: o
    element: <testLibrary>::@function::f::@formalParameter::o
    staticType: Object
  asOperator: as
  type: RecordTypeAnnotation
    leftParenthesis: (
    positionalFields
      RecordTypeAnnotationPositionalField
        metadata
          Annotation
            atSign: @
            expression: TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                typeReference: ConstructorTypeReference
                  name: A
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: (
                arguments2
                  IntegerLiteral
                    literal: 0
                    correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::_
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
                IntegerLiteral
                  literal: 0
                  correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::_
                  staticType: int
              rightParenthesis: )
            element: <testLibrary>::@class::A::@constructor::new
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
    rightParenthesis: )
    type: (int,)
  staticType: (int,)
''');
  }

  test_type_annotationInType_writeInAnnotation() async {
    // The annotation is invalid, but the write in it is still visited by flow
    // analysis, after the expression, matching the flow analysis pre-pass.
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  const C(Object? _);
}

void f(Object o, int? x) {
  x = 0;
  o as (@C(x = null) int,);
//         ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
  x;
}
''');

    var node = result.findNode.expressionStatement('x;');
    assertResolvedNodeText(node, r'''
ExpressionStatement
  expression2: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: int?
    staticType: int?
  expression(v1): SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: int?
  semicolon: ;
''');
  }
}
