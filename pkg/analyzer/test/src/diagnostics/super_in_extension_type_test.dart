// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SuperInExtensionTypeTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class SuperInExtensionTypeTest extends PubPackageResolutionTest {
  test_binaryOperator() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  void f() {
    super + 0;
//  ^^^^^
// [diag.superInExtensionType] The 'super' keyword can't be used in an extension type because an extension type doesn't have a superclass.
  }
}
''');

    var node = result.findNode.singleBinaryOperatorInvocation;
    assertResolvedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: SuperReference
    superKeyword: super
  operator: +
  rightOperand: IntegerLiteral
    literal: 0
    correspondingParameter: <null>
    staticType: int
  binaryOperator: add
  element: <null>
  staticType: InvalidType
V1: BinaryExpression
  leftOperand: SuperExpression
    superKeyword: super
    staticType: A
  operator: +
  rightOperand: IntegerLiteral
    literal: 0
    correspondingParameter: <null>
    staticType: int
  element: <null>
  staticInvokeType: null
  staticType: InvalidType
''');
  }

  test_call() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  void f() {
    super();
//  ^^^^^
// [diag.superInExtensionType] The 'super' keyword can't be used in an extension type because an extension type doesn't have a superclass.
  }
}
''');

    var node = result.findNode.singleCallInvocation;
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: SuperReference
    superKeyword: super
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: SuperExpression
    superKeyword: super
    staticType: A
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_index() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  void f() {
    super[0];
//  ^^^^^
// [diag.superInExtensionType] The 'super' keyword can't be used in an extension type because an extension type doesn't have a superclass.
  }
}
''');

    var node = result.findNode.singleReceiverIndexExpression;
    assertResolvedNodeText(node, r'''
ReceiverIndexExpression
  receiver: SuperReference
    superKeyword: super
  leftBracket: [
  index: IntegerLiteral
    literal: 0
    correspondingParameter: <null>
    staticType: int
  rightBracket: ]
  resolution: InvalidIndexReadResolution
    recoveryElement: <null>
  staticType: InvalidType
V1: IndexExpression
  target: SuperExpression
    superKeyword: super
    staticType: A
  leftBracket: [
  index: IntegerLiteral
    literal: 0
    correspondingParameter: <null>
    staticType: int
  rightBracket: ]
  element: <null>
  staticType: InvalidType
''');
  }

  test_methodInvocation() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  void f() {
    super.foo();
//  ^^^^^
// [diag.superInExtensionType] The 'super' keyword can't be used in an extension type because an extension type doesn't have a superclass.
  }
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_prefixOperator() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  void f() {
    -super;
//   ^^^^^
// [diag.superInExtensionType] The 'super' keyword can't be used in an extension type because an extension type doesn't have a superclass.
  }
}
''');

    var node = result.findNode.singleUnaryOperatorInvocation;
    assertResolvedNodeText(node, r'''
UnaryOperatorInvocation
  operator: -
  operand: SuperReference
    superKeyword: super
  unaryOperator: negate
  element: <null>
  staticType: InvalidType
V1: PrefixExpression
  operator: -
  operand: SuperExpression
    superKeyword: super
    staticType: A
  element: <null>
  staticType: InvalidType
''');
  }

  test_propertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  void f() {
    super.foo;
//  ^^^^^
// [diag.superInExtensionType] The 'super' keyword can't be used in an extension type because an extension type doesn't have a superclass.
  }
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  resolution: InvalidNamedReadResolution
    recoveryElement: <null>
  staticType: InvalidType
V1: PropertyAccess
  target: SuperExpression
    superKeyword: super
    staticType: A
  operator: .
  propertyName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  staticType: InvalidType
''');
  }
}
