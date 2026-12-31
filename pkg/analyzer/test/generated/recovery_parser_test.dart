// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../src/dart/resolution/node_text_expectations.dart';
import '../src/diagnostics/parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RecoveryParserTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

/// The class `RecoveryParserTest` defines parser tests that test the parsing of
/// invalid code sequences to ensure that the correct recovery steps are taken
/// in the parser.
@reflectiveTest
class RecoveryParserTest extends ParserDiagnosticsTest {
  void test_additiveExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = + y;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: +
  rightOperand: ParsedUnqualifiedName
    name: y
  binaryOperator: add
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: +
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_additiveExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = +;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: +
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: add
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: +
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_additiveExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x +;
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: +
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: add
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: +
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_additiveExpression_missing_RHS_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super +;
//             ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: SuperReference
    superKeyword: super
  operator: +
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: add
V1: BinaryExpression
  leftOperand: SuperExpression
    superKeyword: super
  operator: +
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_additiveExpression_precedence_multiplicative_left() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = * +;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: *
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: multiply
  operator: +
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: add
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: *
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: +
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_additiveExpression_precedence_multiplicative_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = + *;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: +
  rightOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: *
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: multiply
  binaryOperator: add
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: +
  rightOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: *
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
''');
  }

  void test_additiveExpression_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super + +;
//              ^
// [diag.missingIdentifier] Expected an identifier.
//               ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: SuperReference
      superKeyword: super
    operator: +
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: add
  operator: +
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: add
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SuperExpression
      superKeyword: super
    operator: +
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: +
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_assignableSelector() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = a.b[];
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ReceiverIndexExpression
  receiver: ParsedNameAccess
    operand: ParsedUnqualifiedName
      name: a
    operator: .
    name: b
  leftBracket: [
  index: ParsedUnqualifiedName
    name: <empty> <synthetic>
  rightBracket: ]
V1: IndexExpression
  target: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: a
    period: .
    identifier: SimpleIdentifier
      token: b
  leftBracket: [
  index: SimpleIdentifier
    token: <empty> <synthetic>
  rightBracket: ]
''');
  }

  void test_assignmentExpression_missing_compound1() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = = y = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: <empty> <synthetic>
  operator: =
  value: DirectAssignment
    target: UnqualifiedNameAssignmentTarget
      name: y
    operator: =
    value: IntegerLiteral
      literal: 0
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: <empty> <synthetic>
  operator: =
  rightHandSide: AssignmentExpression
    leftHandSide: SimpleIdentifier
      token: y
    operator: =
    rightHandSide: IntegerLiteral
      literal: 0
''');
  }

  void test_assignmentExpression_missing_compound2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x = = 0;
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: x
  operator: =
  value: DirectAssignment
    target: UnqualifiedNameAssignmentTarget
      name: <empty> <synthetic>
    operator: =
    value: IntegerLiteral
      literal: 0
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: x
  operator: =
  rightHandSide: AssignmentExpression
    leftHandSide: SimpleIdentifier
      token: <empty> <synthetic>
    operator: =
    rightHandSide: IntegerLiteral
      literal: 0
''');
  }

  void test_assignmentExpression_missing_compound3() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x = y =;
//             ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: x
  operator: =
  value: DirectAssignment
    target: UnqualifiedNameAssignmentTarget
      name: y
    operator: =
    value: ParsedUnqualifiedName
      name: <empty> <synthetic>
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: x
  operator: =
  rightHandSide: AssignmentExpression
    leftHandSide: SimpleIdentifier
      token: y
    operator: =
    rightHandSide: SimpleIdentifier
      token: <empty> <synthetic>
''');
  }

  void test_assignmentExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: <empty> <synthetic>
  operator: =
  value: IntegerLiteral
    literal: 0
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: <empty> <synthetic>
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
''');
  }

  void test_assignmentExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x =;
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: x
  operator: =
  value: ParsedUnqualifiedName
    name: <empty> <synthetic>
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: x
  operator: =
  rightHandSide: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseAndExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = & y;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: &
  rightOperand: ParsedUnqualifiedName
    name: y
  binaryOperator: bitwiseAnd
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: &
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_bitwiseAndExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = &;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: &
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseAnd
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: &
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseAndExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x &;
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: &
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseAnd
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: &
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseAndExpression_missing_RHS_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super &;
//             ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: SuperReference
    superKeyword: super
  operator: &
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseAnd
V1: BinaryExpression
  leftOperand: SuperExpression
    superKeyword: super
  operator: &
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseAndExpression_precedence_equality_left() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = == &&;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//         ^^
// [diag.missingIdentifier] Expected an identifier.
//           ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalAnd
  leftOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: ==
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: equal
  operator: &&
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: ==
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: &&
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseAndExpression_precedence_equality_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = && ==;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//         ^^
// [diag.missingIdentifier] Expected an identifier.
//           ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalAnd
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: &&
  rightOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: ==
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: equal
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: &&
  rightOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: ==
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
''');
  }

  void test_bitwiseAndExpression_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super &  &;
//               ^
// [diag.missingIdentifier] Expected an identifier.
//                ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: SuperReference
      superKeyword: super
    operator: &
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseAnd
  operator: &
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseAnd
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SuperExpression
      superKeyword: super
    operator: &
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: &
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseOrExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = | y;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: |
  rightOperand: ParsedUnqualifiedName
    name: y
  binaryOperator: bitwiseOr
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: |
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_bitwiseOrExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = |;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: |
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseOr
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: |
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseOrExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x |;
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: |
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseOr
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: |
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseOrExpression_missing_RHS_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super |;
//             ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: SuperReference
    superKeyword: super
  operator: |
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseOr
V1: BinaryExpression
  leftOperand: SuperExpression
    superKeyword: super
  operator: |
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseOrExpression_precedence_xor_left() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = ^ |;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: ^
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseXor
  operator: |
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseOr
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: ^
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: |
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseOrExpression_precedence_xor_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = | ^;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: |
  rightOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: ^
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseXor
  binaryOperator: bitwiseOr
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: |
  rightOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: ^
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
''');
  }

  void test_bitwiseOrExpression_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super |  |;
//               ^
// [diag.missingIdentifier] Expected an identifier.
//                ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: SuperReference
      superKeyword: super
    operator: |
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseOr
  operator: |
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseOr
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SuperExpression
      superKeyword: super
    operator: |
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: |
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseXorExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = ^ y;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ^
  rightOperand: ParsedUnqualifiedName
    name: y
  binaryOperator: bitwiseXor
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ^
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_bitwiseXorExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = ^;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ^
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseXor
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ^
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseXorExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x ^;
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: ^
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseXor
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: ^
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseXorExpression_missing_RHS_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super ^;
//             ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: SuperReference
    superKeyword: super
  operator: ^
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseXor
V1: BinaryExpression
  leftOperand: SuperExpression
    superKeyword: super
  operator: ^
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseXorExpression_precedence_and_left() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = & ^;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: &
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseAnd
  operator: ^
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseXor
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: &
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: ^
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_bitwiseXorExpression_precedence_and_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = ^ &;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ^
  rightOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: &
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseAnd
  binaryOperator: bitwiseXor
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ^
  rightOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: &
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
''');
  }

  void test_bitwiseXorExpression_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super ^  ^;
//               ^
// [diag.missingIdentifier] Expected an identifier.
//                ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: SuperReference
      superKeyword: super
    operator: ^
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseXor
  operator: ^
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: bitwiseXor
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SuperExpression
      superKeyword: super
    operator: ^
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: ^
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_classTypeAlias_withBody() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class A {}
class B = Object with A {}
//                    ^
// [diag.expectedToken] Expected to find ';'.
//                      ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
    ClassTypeAlias2
      classKeyword: class
      name: B
      equals: =
      superclass: NamedType
        name: Object
      withClause: WithClause
        withKeyword: with
        mixinTypes
          NamedType
            name: A
      body: SemicolonInstanceDeclarationBody
        semicolon: ; <synthetic>
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
    ClassTypeAlias
      typedefKeyword: class
      name: B
      equals: =
      superclass: NamedType
        name: Object
      withClause: WithClause
        withKeyword: with
        mixinTypes
          NamedType
            name: A
      semicolon: ; <synthetic>
''');
  }

  void test_combinator_badIdentifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import "/testB.dart" show @
//                        ^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedToken] Expected to find ';'.
//                         ^
// [diag.missingConstFinalVarOrType][column 28][length 0] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: "/testB.dart"
      combinators
        ShowCombinator
          keyword: show
          names
            CombinatorName
              name: <empty> <synthetic>
          shownNames
            SimpleIdentifier
              token: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations2
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: <empty> <synthetic>
      semicolon: ; <synthetic>
''');
  }

  void test_combinator_missingIdentifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import "/testB.dart" show ;
//                        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: "/testB.dart"
      combinators
        ShowCombinator
          keyword: show
          names
            CombinatorName
              name: <empty> <synthetic>
          shownNames
            SimpleIdentifier
              token: <empty> <synthetic>
      semicolon: ;
''');
  }

  void test_conditionalExpression_missingElse() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x ? y :;
//             ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ConditionalExpression
  condition2: ParsedUnqualifiedName
    name: x
  condition(v1): SimpleIdentifier
    token: x
  question: ?
  thenExpression2: ParsedUnqualifiedName
    name: y
  thenExpression(v1): SimpleIdentifier
    token: y
  colon: :
  elseExpression2: ParsedUnqualifiedName
    name: <empty> <synthetic>
  elseExpression(v1): SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_conditionalExpression_missingThen() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x ? : z;
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ConditionalExpression
  condition2: ParsedUnqualifiedName
    name: x
  condition(v1): SimpleIdentifier
    token: x
  question: ?
  thenExpression2: ParsedUnqualifiedName
    name: <empty> <synthetic>
  thenExpression(v1): SimpleIdentifier
    token: <empty> <synthetic>
  colon: :
  elseExpression2: ParsedUnqualifiedName
    name: z
  elseExpression(v1): SimpleIdentifier
    token: z
''');
  }

  void test_conditionalExpression_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x ? super : z;
//          ^^^^^
// [diag.missingAssignableSelector] Missing selector such as '.identifier' or '[0]'.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ConditionalExpression
  condition2: ParsedUnqualifiedName
    name: x
  condition(v1): SimpleIdentifier
    token: x
  question: ?
  thenExpression2: InvalidSuperExpression
    superReference: SuperReference
      superKeyword: super
  thenExpression(v1): SuperExpression
    superKeyword: super
  colon: :
  elseExpression2: ParsedUnqualifiedName
    name: z
  elseExpression(v1): SimpleIdentifier
    token: z
''');
  }

  void test_conditionalExpression_super2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x ? z : super;
//              ^^^^^
// [diag.missingAssignableSelector] Missing selector such as '.identifier' or '[0]'.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ConditionalExpression
  condition2: ParsedUnqualifiedName
    name: x
  condition(v1): SimpleIdentifier
    token: x
  question: ?
  thenExpression2: ParsedUnqualifiedName
    name: z
  thenExpression(v1): SimpleIdentifier
    token: z
  colon: :
  elseExpression2: InvalidSuperExpression
    superReference: SuperReference
      superKeyword: super
  elseExpression(v1): SuperExpression
    superKeyword: super
''');
  }

  void test_declarationBeforeDirective() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class foo { } import 'bar.dart';
//            ^^^^^^
// [diag.directiveAfterDeclaration] Directives must appear before any declarations.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'bar.dart'
      semicolon: ;
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: foo
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: foo
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_dotShorthand_missing_identifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = .;
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedDotShorthandExpression
  expression: DotShorthandNameExpression
    period: .
    name: <empty> <synthetic>
V1: DotShorthandPropertyAccess
  period: .
  propertyName: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_equalityExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = == y;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ==
  rightOperand: ParsedUnqualifiedName
    name: y
  binaryOperator: equal
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ==
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_equalityExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = ==;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ==
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: equal
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ==
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_equalityExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x ==;
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: ==
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: equal
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: ==
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_equalityExpression_missing_RHS_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super ==;
//              ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: SuperReference
    superKeyword: super
  operator: ==
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: equal
V1: BinaryExpression
  leftOperand: SuperExpression
    superKeyword: super
  operator: ==
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_equalityExpression_precedence_relational_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = == is;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//         ^^
// [diag.missingIdentifier] Expected an identifier.
//           ^
// [diag.expectedTypeName] Expected a type name.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ==
  rightOperand: IsExpression
    expression2: ParsedUnqualifiedName
      name: <empty> <synthetic>
    isOperator: is
    type: NamedType
      name: <empty> <synthetic>
  binaryOperator: equal
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ==
  rightOperand: IsExpression
    expression: SimpleIdentifier
      token: <empty> <synthetic>
    isOperator: is
    type: NamedType
      name: <empty> <synthetic>
''');
  }

  void test_equalityExpression_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super ==  ==;
//                ^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.equalityCannotBeEqualityOperand] A comparison expression can't be an operand of another comparison expression.
//                  ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: SuperReference
      superKeyword: super
    operator: ==
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: equal
  operator: ==
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: equal
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SuperExpression
      superKeyword: super
    operator: ==
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: ==
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_equalityExpression_superRHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = 1 == super;
//           ^^^^^
// [diag.missingAssignableSelector] Missing selector such as '.identifier' or '[0]'.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: IntegerLiteral
    literal: 1
  operator: ==
  rightOperand: InvalidSuperExpression
    superReference: SuperReference
      superKeyword: super
  binaryOperator: equal
V1: BinaryExpression
  leftOperand: IntegerLiteral
    literal: 1
  operator: ==
  rightOperand: SuperExpression
    superKeyword: super
''');
  }

  void test_expressionList_multiple_end() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = [, 2, 3, 4];
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleListLiteral;
    assertParsedNodeText(node, r'''
ListLiteral
  leftBracket: [
  elements2
    ParsedUnqualifiedName
      name: <empty> <synthetic>
    IntegerLiteral
      literal: 2
    IntegerLiteral
      literal: 3
    IntegerLiteral
      literal: 4
  elements(v1)
    SimpleIdentifier
      token: <empty> <synthetic>
    IntegerLiteral
      literal: 2
    IntegerLiteral
      literal: 3
    IntegerLiteral
      literal: 4
  rightBracket: ]
''');
  }

  void test_expressionList_multiple_middle() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = [1, 2, , 4];
//             ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleListLiteral;
    assertParsedNodeText(node, r'''
ListLiteral
  leftBracket: [
  elements2
    IntegerLiteral
      literal: 1
    IntegerLiteral
      literal: 2
    ParsedUnqualifiedName
      name: <empty> <synthetic>
    IntegerLiteral
      literal: 4
  elements(v1)
    IntegerLiteral
      literal: 1
    IntegerLiteral
      literal: 2
    SimpleIdentifier
      token: <empty> <synthetic>
    IntegerLiteral
      literal: 4
  rightBracket: ]
''');
  }

  void test_expressionList_multiple_start() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = [1, 2, 3];
''');
    var node = parseResult.findNode.singleListLiteral;
    assertParsedNodeText(node, r'''
ListLiteral
  leftBracket: [
  elements2
    IntegerLiteral
      literal: 1
    IntegerLiteral
      literal: 2
    IntegerLiteral
      literal: 3
  rightBracket: ]
''');
  }

  void test_functionExpression_in_ConstructorFieldInitializer() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class A { A() : a = (){}; var v; }
//                      ^
// [diag.expectedClassMember] Expected a class member.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: A
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            separator: :
            initializers
              ConstructorFieldInitializer
                fieldName2: a
                fieldName(v1): SimpleIdentifier
                  token: a
                equals: =
                expression2: RecordLiteral
                  leftParenthesis: (
                  rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
          FieldsDeclaration
            constFinalOrVarKeyword: var
            variables
              Field
                name: v
            semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: A
            parameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            separator: :
            initializers
              ConstructorFieldInitializer
                fieldName: SimpleIdentifier
                  token: a
                equals: =
                expression: RecordLiteral
                  leftParenthesis: (
                  rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
          FieldDeclaration
            fields: VariableDeclarationList
              keyword: var
              variables
                VariableDeclaration
                  name: v
            semicolon: ;
        rightBracket: }
''');
  }

  void test_functionExpression_named() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = m(f() => 0);;
//        ^
// [diag.namedFunctionExpression] Function expressions can't be named.
//                  ^
// [diag.unexpectedToken] Unexpected text ';'.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedValueArguments
  operand: ParsedUnqualifiedName
    name: m
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: IntegerLiteral
            literal: 0
    rightParenthesis: )
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: m
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
    rightParenthesis: )
''');
  }

  void test_ifStatement_noElse_statement() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  if (x v) f(x);
//      ^
// [diag.expectedToken] Expected to find ')'.
}
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
IfStatement
  ifKeyword: if
  leftParenthesis: (
  expression2: ParsedUnqualifiedName
    name: x
  expression(v1): SimpleIdentifier
    token: x
  rightParenthesis: )
  thenStatement2: ExpressionStatement
    expression2: ParsedValueArguments
      operand: ParsedUnqualifiedName
        name: f
      argumentList: ArgumentList
        leftParenthesis: (
        arguments2
          ParsedUnqualifiedName
            name: x
        arguments(v1)
          SimpleIdentifier
            token: x
        rightParenthesis: )
    expression(v1): MethodInvocation
      methodName: SimpleIdentifier
        token: f
      argumentList: ArgumentList
        leftParenthesis: (
        arguments
          SimpleIdentifier
            token: x
        rightParenthesis: )
    semicolon: ;
''');
  }

  void test_importDirectivePartial_as() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'b.dart' d as b;
//              ^
// [diag.unexpectedToken] Unexpected text 'd'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'b.dart'
      asKeyword: as
      prefixName: b
      semicolon: ;
      prefix: SimpleIdentifier
        token: b
''');
  }

  void test_importDirectivePartial_hide() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'b.dart' d hide foo;
//              ^
// [diag.unexpectedToken] Unexpected text 'd'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'b.dart'
      combinators
        HideCombinator
          keyword: hide
          names
            CombinatorName
              name: foo
          hiddenNames
            SimpleIdentifier
              token: foo
      semicolon: ;
''');
  }

  void test_importDirectivePartial_show() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'b.dart' d show foo;
//              ^
// [diag.unexpectedToken] Unexpected text 'd'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'b.dart'
      combinators
        ShowCombinator
          keyword: show
          names
            CombinatorName
              name: foo
          shownNames
            SimpleIdentifier
              token: foo
      semicolon: ;
''');
  }

  void test_incomplete_conditionalExpression() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x ? 0;
//           ^
// [diag.expectedToken] Expected to find ':'.
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ConditionalExpression
  condition2: ParsedUnqualifiedName
    name: x
  condition(v1): SimpleIdentifier
    token: x
  question: ?
  thenExpression2: IntegerLiteral
    literal: 0
  colon: : <synthetic>
  elseExpression2: ParsedUnqualifiedName
    name: <empty> <synthetic>
  elseExpression(v1): SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_incomplete_constructorInitializers_empty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
C() : {}
//  ^
// [diag.missingFunctionBody] A function body must be provided.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//    ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: C
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: C
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
''');
  }

  void test_incomplete_constructorInitializers_missingEquals() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
C() : x(3) {}
//  ^
// [diag.missingFunctionBody] A function body must be provided.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: C
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: x
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: <empty> <synthetic>
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: C
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
    FunctionDeclaration
      name: x
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: <empty> <synthetic>
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incomplete_constructorInitializers_this() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
C() : this {}
//  ^
// [diag.missingFunctionBody] A function body must be provided.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//    ^^^^
// [diag.expectedIdentifierButGotKeyword] 'this' can't be used as an identifier because it's a keyword.
// [diag.missingFunctionParameters] Functions must have an explicit list of parameters.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: C
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: this
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: C
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
    FunctionDeclaration
      name: this
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: ( <synthetic>
          rightParenthesis: ) <synthetic>
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incomplete_constructorInitializers_thisField() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
C() : this.g {}
//  ^
// [diag.missingFunctionBody] A function body must be provided.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//    ^^^^
// [diag.expectedIdentifierButGotKeyword] 'this' can't be used as an identifier because it's a keyword.
// [diag.missingFunctionParameters] Functions must have an explicit list of parameters.
//        ^
// [diag.missingFunctionBody] A function body must be provided.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//         ^
// [diag.missingFunctionParameters] Functions must have an explicit list of parameters.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: C
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: this
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: g
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: C
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
    FunctionDeclaration
      name: this
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: ( <synthetic>
          rightParenthesis: ) <synthetic>
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
    FunctionDeclaration
      name: g
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: ( <synthetic>
          rightParenthesis: ) <synthetic>
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incomplete_constructorInitializers_thisPeriod() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
C() : this. {}
//  ^
// [diag.missingFunctionBody] A function body must be provided.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//    ^^^^
// [diag.expectedIdentifierButGotKeyword] 'this' can't be used as an identifier because it's a keyword.
// [diag.missingFunctionParameters] Functions must have an explicit list of parameters.
//        ^
// [diag.missingFunctionBody] A function body must be provided.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//          ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: C
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: this
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: C
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
    FunctionDeclaration
      name: this
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: ( <synthetic>
          rightParenthesis: ) <synthetic>
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
''');
  }

  void test_incomplete_constructorInitializers_variable() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
C() : x {}
//  ^
// [diag.missingFunctionBody] A function body must be provided.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//    ^
// [diag.missingFunctionParameters] Functions must have an explicit list of parameters.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: C
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: x
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: C
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
    FunctionDeclaration
      name: x
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: ( <synthetic>
          rightParenthesis: ) <synthetic>
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incomplete_functionExpression() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = () a => null;
//         ^
// [diag.unexpectedToken] Unexpected text 'a'.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
FunctionExpression
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression2: NullLiteral
      literal: null
''');
  }

  void test_incomplete_functionExpression2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = () a {};
//         ^
// [diag.unexpectedToken] Unexpected text 'a'.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
FunctionExpression
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
''');
  }

  void test_incomplete_returnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
Map<Symbol, convertStringToSymbolMap(Map<String, dynamic> map) {
// [diag.missingFunctionParameters][column 1][length 3] Functions must have an explicit list of parameters.
//          ^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.expectedToken] Expected to find '>'.
  if (map == null) return null;
  Map<Symbol, dynamic> result = new Map<Symbol, dynamic>();
  map.forEach((name, value) {
    result[new Symbol(name)] = value;
  });
  return result;
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: Map
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: Symbol
          TypeParameter
            name: convertStringToSymbolMap
        rightBracket: > <synthetic>
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            IfStatement
              ifKeyword: if
              leftParenthesis: (
              expression2: BinaryOperatorInvocation
                leftOperand: ParsedUnqualifiedName
                  name: map
                operator: ==
                rightOperand: NullLiteral
                  literal: null
                binaryOperator: equal
              expression(v1): BinaryExpression
                leftOperand: SimpleIdentifier
                  token: map
                operator: ==
                rightOperand: NullLiteral
                  literal: null
              rightParenthesis: )
              thenStatement2: ReturnStatement
                returnKeyword: return
                expression2: NullLiteral
                  literal: null
                semicolon: ;
            LocalVariablesDeclarationStatement
              declaration: LocalVariablesDeclaration
                type: NamedType
                  name: Map
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: Symbol
                      NamedType
                        name: dynamic
                    rightBracket: >
                variables
                  LocalVariable
                    name: result
                    equals: =
                    initializer: TypeQualifiedConstructorInvocation
                      keyword: new
                      constructorReference: ConstructorReference2
                        qualifier: ConstructorQualifier
                          name: Map
                          typeArguments: TypeArgumentList
                            leftBracket: <
                            arguments
                              NamedType
                                name: Symbol
                              NamedType
                                name: dynamic
                            rightBracket: >
                      argumentList: ArgumentList
                        leftParenthesis: (
                        rightParenthesis: )
              semicolon: ;
            ExpressionStatement
              expression2: ParsedValueArguments
                operand: ParsedNameAccess
                  operand: ParsedUnqualifiedName
                    name: map
                  operator: .
                  name: forEach
                argumentList: ArgumentList
                  leftParenthesis: (
                  arguments2
                    FunctionExpression
                      formalParameters: FormalParameterList
                        leftParenthesis: (
                        requiredPositionalFormalParameters
                          RegularFormalParameter
                            name: name
                          RegularFormalParameter
                            name: value
                        rightParenthesis: )
                      formalParameters(v1): FormalParameterList
                        leftParenthesis: (
                        parameter: RegularFormalParameter
                          name: name
                        parameter: RegularFormalParameter
                          name: value
                        rightParenthesis: )
                      body: BlockFunctionBody
                        block: Block
                          leftBracket: {
                          statements2
                            ExpressionStatement
                              expression2: DirectAssignment
                                target: ReceiverIndexAssignmentTarget
                                  receiver: ParsedUnqualifiedName
                                    name: result
                                  leftBracket: [
                                  index: TypeQualifiedConstructorInvocation
                                    keyword: new
                                    constructorReference: ConstructorReference2
                                      qualifier: ConstructorQualifier
                                        name: Symbol
                                    argumentList: ArgumentList
                                      leftParenthesis: (
                                      arguments2
                                        ParsedUnqualifiedName
                                          name: name
                                      arguments(v1)
                                        SimpleIdentifier
                                          token: name
                                      rightParenthesis: )
                                  rightBracket: ]
                                operator: =
                                value: ParsedUnqualifiedName
                                  name: value
                              expression(v1): AssignmentExpression
                                leftHandSide: IndexExpression
                                  target: SimpleIdentifier
                                    token: result
                                  leftBracket: [
                                  index: InstanceCreationExpression
                                    keyword: new
                                    constructorName: ConstructorName
                                      type: NamedType
                                        name: Symbol
                                    argumentList: ArgumentList
                                      leftParenthesis: (
                                      arguments
                                        SimpleIdentifier
                                          token: name
                                      rightParenthesis: )
                                  rightBracket: ]
                                operator: =
                                rightHandSide: SimpleIdentifier
                                  token: value
                              semicolon: ;
                          rightBracket: }
                  rightParenthesis: )
              expression(v1): MethodInvocation
                target: SimpleIdentifier
                  token: map
                operator: .
                methodName: SimpleIdentifier
                  token: forEach
                argumentList: ArgumentList
                  leftParenthesis: (
                  arguments
                    FunctionExpression
                      formalParameters: FormalParameterList
                        leftParenthesis: (
                        parameter: RegularFormalParameter
                          name: name
                        parameter: RegularFormalParameter
                          name: value
                        rightParenthesis: )
                      body: BlockFunctionBody
                        block: Block
                          leftBracket: {
                          statements
                            ExpressionStatement
                              expression: AssignmentExpression
                                leftHandSide: IndexExpression
                                  target: SimpleIdentifier
                                    token: result
                                  leftBracket: [
                                  index: InstanceCreationExpression
                                    keyword: new
                                    constructorName: ConstructorName
                                      type: NamedType
                                        name: Symbol
                                    argumentList: ArgumentList
                                      leftParenthesis: (
                                      arguments
                                        SimpleIdentifier
                                          token: name
                                      rightParenthesis: )
                                  rightBracket: ]
                                operator: =
                                rightHandSide: SimpleIdentifier
                                  token: value
                              semicolon: ;
                          rightBracket: }
                  rightParenthesis: )
              semicolon: ;
            ReturnStatement
              returnKeyword: return
              expression2: ParsedUnqualifiedName
                name: result
              expression(v1): SimpleIdentifier
                token: result
              semicolon: ;
          statements(v1)
            IfStatement
              ifKeyword: if
              leftParenthesis: (
              expression: BinaryExpression
                leftOperand: SimpleIdentifier
                  token: map
                operator: ==
                rightOperand: NullLiteral
                  literal: null
              rightParenthesis: )
              thenStatement: ReturnStatement
                returnKeyword: return
                expression: NullLiteral
                  literal: null
                semicolon: ;
            VariableDeclarationStatement
              variables: VariableDeclarationList
                type: NamedType
                  name: Map
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: Symbol
                      NamedType
                        name: dynamic
                    rightBracket: >
                variables
                  VariableDeclaration
                    name: result
                    equals: =
                    initializer: InstanceCreationExpression
                      keyword: new
                      constructorName: ConstructorName
                        type: NamedType
                          name: Map
                          typeArguments: TypeArgumentList
                            leftBracket: <
                            arguments
                              NamedType
                                name: Symbol
                              NamedType
                                name: dynamic
                            rightBracket: >
                      argumentList: ArgumentList
                        leftParenthesis: (
                        rightParenthesis: )
              semicolon: ;
            ExpressionStatement
              expression: MethodInvocation
                target: SimpleIdentifier
                  token: map
                operator: .
                methodName: SimpleIdentifier
                  token: forEach
                argumentList: ArgumentList
                  leftParenthesis: (
                  arguments
                    FunctionExpression
                      formalParameters: FormalParameterList
                        leftParenthesis: (
                        parameter: RegularFormalParameter
                          name: name
                        parameter: RegularFormalParameter
                          name: value
                        rightParenthesis: )
                      body: BlockFunctionBody
                        block: Block
                          leftBracket: {
                          statements
                            ExpressionStatement
                              expression: AssignmentExpression
                                leftHandSide: IndexExpression
                                  target: SimpleIdentifier
                                    token: result
                                  leftBracket: [
                                  index: InstanceCreationExpression
                                    keyword: new
                                    constructorName: ConstructorName
                                      type: NamedType
                                        name: Symbol
                                    argumentList: ArgumentList
                                      leftParenthesis: (
                                      arguments
                                        SimpleIdentifier
                                          token: name
                                      rightParenthesis: )
                                  rightBracket: ]
                                operator: =
                                rightHandSide: SimpleIdentifier
                                  token: value
                              semicolon: ;
                          rightBracket: }
                  rightParenthesis: )
              semicolon: ;
            ReturnStatement
              returnKeyword: return
              expression: SimpleIdentifier
                token: result
              semicolon: ;
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: Map
      functionExpression: FunctionExpression
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: Symbol
            TypeParameter
              name: convertStringToSymbolMap
          rightBracket: > <synthetic>
        formalParameters: FormalParameterList
          leftParenthesis: ( <synthetic>
          rightParenthesis: ) <synthetic>
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              IfStatement
                ifKeyword: if
                leftParenthesis: (
                expression: BinaryExpression
                  leftOperand: SimpleIdentifier
                    token: map
                  operator: ==
                  rightOperand: NullLiteral
                    literal: null
                rightParenthesis: )
                thenStatement: ReturnStatement
                  returnKeyword: return
                  expression: NullLiteral
                    literal: null
                  semicolon: ;
              VariableDeclarationStatement
                variables: VariableDeclarationList
                  type: NamedType
                    name: Map
                    typeArguments: TypeArgumentList
                      leftBracket: <
                      arguments
                        NamedType
                          name: Symbol
                        NamedType
                          name: dynamic
                      rightBracket: >
                  variables
                    VariableDeclaration
                      name: result
                      equals: =
                      initializer: InstanceCreationExpression
                        keyword: new
                        constructorName: ConstructorName
                          type: NamedType
                            name: Map
                            typeArguments: TypeArgumentList
                              leftBracket: <
                              arguments
                                NamedType
                                  name: Symbol
                                NamedType
                                  name: dynamic
                              rightBracket: >
                        argumentList: ArgumentList
                          leftParenthesis: (
                          rightParenthesis: )
                semicolon: ;
              ExpressionStatement
                expression: MethodInvocation
                  target: SimpleIdentifier
                    token: map
                  operator: .
                  methodName: SimpleIdentifier
                    token: forEach
                  argumentList: ArgumentList
                    leftParenthesis: (
                    arguments
                      FunctionExpression
                        formalParameters: FormalParameterList
                          leftParenthesis: (
                          parameter: RegularFormalParameter
                            name: name
                          parameter: RegularFormalParameter
                            name: value
                          rightParenthesis: )
                        body: BlockFunctionBody
                          block: Block
                            leftBracket: {
                            statements
                              ExpressionStatement
                                expression: AssignmentExpression
                                  leftHandSide: IndexExpression
                                    target: SimpleIdentifier
                                      token: result
                                    leftBracket: [
                                    index: InstanceCreationExpression
                                      keyword: new
                                      constructorName: ConstructorName
                                        type: NamedType
                                          name: Symbol
                                      argumentList: ArgumentList
                                        leftParenthesis: (
                                        arguments
                                          SimpleIdentifier
                                            token: name
                                        rightParenthesis: )
                                    rightBracket: ]
                                  operator: =
                                  rightHandSide: SimpleIdentifier
                                    token: value
                                semicolon: ;
                            rightBracket: }
                    rightParenthesis: )
                semicolon: ;
              ReturnStatement
                returnKeyword: return
                expression: SimpleIdentifier
                  token: result
                semicolon: ;
            rightBracket: }
''');
  }

  void test_incomplete_topLevelFunction() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
foo();
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: foo
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: EmptyFunctionBody
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: foo
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
''');
  }

  void test_incomplete_topLevelFunction_beforeAugmentations() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: augmentations
foo();
//   ^
// [diag.missingFunctionBody] A function body must be provided.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: foo
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: EmptyFunctionBody
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: foo
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
''');
  }

  void test_incomplete_topLevelVariable() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
String
// [diag.missingConstFinalVarOrType][column 1][length 6] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: String
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: String
      semicolon: ; <synthetic>
''');
  }

  void test_incomplete_topLevelVariable_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
const
// [diag.expectedToken][column 1][length 5] Expected to find ';'.
//   ^
// [diag.missingIdentifier][column 6][length 0] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: const
        variables
          VariableDeclaration
            name: <empty> <synthetic>
      semicolon: ; <synthetic>
''');
  }

  void test_incomplete_topLevelVariable_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
final
// [diag.expectedToken][column 1][length 5] Expected to find ';'.
//   ^
// [diag.missingIdentifier][column 6][length 0] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: <empty> <synthetic>
      semicolon: ; <synthetic>
''');
  }

  void test_incomplete_topLevelVariable_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var
// [diag.expectedToken][column 1][length 3] Expected to find ';'.
// ^
// [diag.missingIdentifier][column 4][length 0] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: <empty> <synthetic>
      semicolon: ; <synthetic>
''');
  }

  void test_incompleteField_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  const
//^^^^^
// [diag.expectedToken] Expected to find ';'.
}
// [diag.missingIdentifier][column 1][length 1] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            constFinalOrVarKeyword: const
            variables
              Field
                name: <empty> <synthetic>
            semicolon: ; <synthetic>
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            fields: VariableDeclarationList
              keyword: const
              variables
                VariableDeclaration
                  name: <empty> <synthetic>
            semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_incompleteField_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  final
//^^^^^
// [diag.expectedToken] Expected to find ';'.
}
// [diag.missingIdentifier][column 1][length 1] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            constFinalOrVarKeyword: final
            variables
              Field
                name: <empty> <synthetic>
            semicolon: ; <synthetic>
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            fields: VariableDeclarationList
              keyword: final
              variables
                VariableDeclaration
                  name: <empty> <synthetic>
            semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_incompleteField_static() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  static c
//       ^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            staticKeyword: static
            variables
              Field
                name: c
            semicolon: ; <synthetic>
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            staticKeyword: static
            fields: VariableDeclarationList
              variables
                VariableDeclaration
                  name: c
            semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_incompleteField_static2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  static c x
//         ^
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            staticKeyword: static
            type: NamedType
              name: c
            variables
              Field
                name: x
            semicolon: ; <synthetic>
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            staticKeyword: static
            fields: VariableDeclarationList
              type: NamedType
                name: c
              variables
                VariableDeclaration
                  name: x
            semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_incompleteField_type() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  A
//^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            variables
              Field
                name: A
            semicolon: ; <synthetic>
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            fields: VariableDeclarationList
              variables
                VariableDeclaration
                  name: A
            semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_incompleteField_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  var
//^^^
// [diag.expectedToken] Expected to find ';'.
}
// [diag.missingIdentifier][column 1][length 1] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            constFinalOrVarKeyword: var
            variables
              Field
                name: <empty> <synthetic>
            semicolon: ; <synthetic>
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            fields: VariableDeclarationList
              keyword: var
              variables
                VariableDeclaration
                  name: <empty> <synthetic>
            semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_incompleteForEach() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (String item i) {}
//            ^^^^
// [diag.expectedToken] Expected to find ';'.
//                 ^
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
ForStatement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithDeclarations
    variables2: LocalVariablesDeclaration
      type: NamedType
        name: String
      variables
        LocalVariable
          name: item
    variables(v1): VariableDeclarationList
      type: NamedType
        name: String
      variables
        VariableDeclaration
          name: item
    leftSeparator: ; <synthetic>
    condition2: ParsedUnqualifiedName
      name: i
    condition(v1): SimpleIdentifier
      token: i
    rightSeparator: ; <synthetic>
  rightParenthesis: )
  body2: Block
    leftBracket: {
    rightBracket: }
''');
  }

  void test_incompleteForEach2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (String item i) {}
//            ^^^^
// [diag.expectedToken] Expected to find ';'.
//                 ^
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
ForStatement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithDeclarations
    variables2: LocalVariablesDeclaration
      type: NamedType
        name: String
      variables
        LocalVariable
          name: item
    variables(v1): VariableDeclarationList
      type: NamedType
        name: String
      variables
        VariableDeclaration
          name: item
    leftSeparator: ; <synthetic>
    condition2: ParsedUnqualifiedName
      name: i
    condition(v1): SimpleIdentifier
      token: i
    rightSeparator: ; <synthetic>
  rightParenthesis: )
  body2: Block
    leftBracket: {
    rightBracket: }
''');
  }

  void test_incompleteLocalVariable_atTheEndOfBlock() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  String v }
//       ^
// [diag.expectedToken] Expected to find ';'.
}
// [diag.expectedExecutable][column 1][length 1] Expected a method, getter, setter or operator declaration.
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
LocalVariablesDeclarationStatement
  declaration: LocalVariablesDeclaration
    type: NamedType
      name: String
    variables
      LocalVariable
        name: v
  semicolon: ; <synthetic>
V1: VariableDeclarationStatement
  variables: VariableDeclarationList
    type: NamedType
      name: String
    variables
      VariableDeclaration
        name: v
  semicolon: ; <synthetic>
''');
  }

  void test_incompleteLocalVariable_atTheEndOfBlock_modifierOnly() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  final }
//^^^^^
// [diag.expectedToken] Expected to find ';'.
//      ^
// [diag.missingIdentifier] Expected an identifier.
}
// [diag.expectedExecutable][column 1][length 1] Expected a method, getter, setter or operator declaration.
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
LocalVariablesDeclarationStatement
  declaration: LocalVariablesDeclaration
    constFinalOrVarKeyword: final
    variables
      LocalVariable
        name: <empty> <synthetic>
  semicolon: ; <synthetic>
V1: VariableDeclarationStatement
  variables: VariableDeclarationList
    keyword: final
    variables
      VariableDeclaration
        name: <empty> <synthetic>
  semicolon: ; <synthetic>
''');
  }

  void test_incompleteLocalVariable_beforeIdentifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  String v String v2;
//       ^
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
LocalVariablesDeclarationStatement
  declaration: LocalVariablesDeclaration
    type: NamedType
      name: String
    variables
      LocalVariable
        name: v
  semicolon: ; <synthetic>
V1: VariableDeclarationStatement
  variables: VariableDeclarationList
    type: NamedType
      name: String
    variables
      VariableDeclaration
        name: v
  semicolon: ; <synthetic>
''');
  }

  void test_incompleteLocalVariable_beforeKeyword() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  String v if (true) {}
//       ^
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
LocalVariablesDeclarationStatement
  declaration: LocalVariablesDeclaration
    type: NamedType
      name: String
    variables
      LocalVariable
        name: v
  semicolon: ; <synthetic>
V1: VariableDeclarationStatement
  variables: VariableDeclarationList
    type: NamedType
      name: String
    variables
      VariableDeclaration
        name: v
  semicolon: ; <synthetic>
''');
  }

  void test_incompleteLocalVariable_beforeNextBlock() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  String v {}
//       ^
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
LocalVariablesDeclarationStatement
  declaration: LocalVariablesDeclaration
    type: NamedType
      name: String
    variables
      LocalVariable
        name: v
  semicolon: ; <synthetic>
V1: VariableDeclarationStatement
  variables: VariableDeclarationList
    type: NamedType
      name: String
    variables
      VariableDeclaration
        name: v
  semicolon: ; <synthetic>
''');
  }

  void test_incompleteLocalVariable_parameterizedType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  List<String> v {}
//             ^
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.firstBlock.statements2[0];
    assertParsedNodeText(node, r'''
LocalVariablesDeclarationStatement
  declaration: LocalVariablesDeclaration
    type: NamedType
      name: List
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
        rightBracket: >
    variables
      LocalVariable
        name: v
  semicolon: ; <synthetic>
V1: VariableDeclarationStatement
  variables: VariableDeclarationList
    type: NamedType
      name: List
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: String
        rightBracket: >
    variables
      VariableDeclaration
        name: v
  semicolon: ; <synthetic>
''');
  }

  void test_incompleteTypeArguments_field() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  final List<int f;
//           ^^^
// [diag.expectedToken] Expected to find '>'.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            constFinalOrVarKeyword: final
            type: NamedType
              name: List
              typeArguments: TypeArgumentList
                leftBracket: <
                arguments
                  NamedType
                    name: int
                rightBracket: > <synthetic>
            variables
              Field
                name: f
            semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            fields: VariableDeclarationList
              keyword: final
              type: NamedType
                name: List
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      name: int
                  rightBracket: > <synthetic>
              variables
                VariableDeclaration
                  name: f
            semicolon: ;
        rightBracket: }
''');
  }

  void test_incompleteTypeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C<K {
//      ^
// [diag.expectedToken] Expected to find '>'.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: K
          rightBracket: > <synthetic>
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: K
          rightBracket: > <synthetic>
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_incompleteTypeParameters2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C<K extends L<T> {
//                   ^
// [diag.expectedToken] Expected to find '>'.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: K
              extendsKeyword: extends
              bound: NamedType
                name: L
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      name: T
                  rightBracket: >
          rightBracket: > <synthetic>
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: K
              extendsKeyword: extends
              bound: NamedType
                name: L
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      name: T
                  rightBracket: >
          rightBracket: > <synthetic>
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_incompleteTypeParameters3() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C<K extends L<T {
//                  ^
// [diag.expectedToken] Expected to find '>'.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: K
              extendsKeyword: extends
              bound: NamedType
                name: L
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      name: T
                  rightBracket: > <synthetic>
          rightBracket: > <synthetic>
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: K
              extendsKeyword: extends
              bound: NamedType
                name: L
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      name: T
                  rightBracket: > <synthetic>
          rightBracket: > <synthetic>
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_invalidFunctionBodyModifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() sync {}
//  ^^^^
// [diag.missingStarAfterSync] The modifier 'sync' must be followed by a star ('*').
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        keyword: sync
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          keyword: sync
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_invalidMapLiteral() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C { var f = Map<A, B> {}; }
//                ^^^
// [diag.literalWithClass] A map literal can't be prefixed by 'Map'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            constFinalOrVarKeyword: var
            variables
              Field
                name: f
                equals: =
                initializer: SetOrMapLiteral
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: A
                      NamedType
                        name: B
                    rightBracket: >
                  leftBracket: {
                  rightBracket: }
                  isMap: false
            semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            fields: VariableDeclarationList
              keyword: var
              variables
                VariableDeclaration
                  name: f
                  equals: =
                  initializer: SetOrMapLiteral
                    typeArguments: TypeArgumentList
                      leftBracket: <
                      arguments
                        NamedType
                          name: A
                        NamedType
                          name: B
                      rightBracket: >
                    leftBracket: {
                    rightBracket: }
                    isMap: false
            semicolon: ;
        rightBracket: }
''');
  }

  void test_invalidTypeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  G<int double> g;
//      ^^^^^^
// [diag.expectedToken] Expected to find ','.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          FieldsDeclaration
            type: NamedType
              name: G
              typeArguments: TypeArgumentList
                leftBracket: <
                arguments
                  NamedType
                    name: int
                  NamedType
                    name: double
                rightBracket: >
            variables
              Field
                name: g
            semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          FieldDeclaration
            fields: VariableDeclarationList
              type: NamedType
                name: G
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      name: int
                    NamedType
                      name: double
                  rightBracket: >
              variables
                VariableDeclaration
                  name: g
            semicolon: ;
        rightBracket: }
''');
  }

  void test_invalidTypeParameters_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C<X super Y> {}
//      ^
// [diag.expectedToken] Expected to find '>'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: X
          rightBracket: >
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: X
          rightBracket: >
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_isExpression_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class Bar<T extends Foo> {m(x){if (x is ) return;if (x is !)}}
//                                      ^
// [diag.expectedTypeName] Expected a type name.
//                                                         ^
// [diag.expectedTypeName] Expected a type name.
// [diag.expectedToken] Expected to find ';'.
//                                                          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Bar
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: T
              extendsKeyword: extends
              bound: NamedType
                name: Foo
          rightBracket: >
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          MethodDeclaration2
            name: m
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                statements2
                  IfStatement
                    ifKeyword: if
                    leftParenthesis: (
                    expression2: IsExpression
                      expression2: ParsedUnqualifiedName
                        name: x
                      expression(v1): SimpleIdentifier
                        token: x
                      isOperator: is
                      type: NamedType
                        name: <empty> <synthetic>
                    rightParenthesis: )
                    thenStatement2: ReturnStatement
                      returnKeyword: return
                      semicolon: ;
                  IfStatement
                    ifKeyword: if
                    leftParenthesis: (
                    expression2: IsExpression
                      expression2: ParsedUnqualifiedName
                        name: x
                      expression(v1): SimpleIdentifier
                        token: x
                      isOperator: is
                      notOperator: !
                      type: NamedType
                        name: <empty> <synthetic>
                    rightParenthesis: )
                    thenStatement2: ExpressionStatement
                      expression2: ParsedUnqualifiedName
                        name: <empty> <synthetic>
                      expression(v1): SimpleIdentifier
                        token: <empty> <synthetic>
                      semicolon: ; <synthetic>
                rightBracket: }
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Bar
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: T
              extendsKeyword: extends
              bound: NamedType
                name: Foo
          rightBracket: >
      body: BlockClassBody
        leftBracket: {
        members
          MethodDeclaration
            name: m
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                statements
                  IfStatement
                    ifKeyword: if
                    leftParenthesis: (
                    expression: IsExpression
                      expression: SimpleIdentifier
                        token: x
                      isOperator: is
                      type: NamedType
                        name: <empty> <synthetic>
                    rightParenthesis: )
                    thenStatement: ReturnStatement
                      returnKeyword: return
                      semicolon: ;
                  IfStatement
                    ifKeyword: if
                    leftParenthesis: (
                    expression: IsExpression
                      expression: SimpleIdentifier
                        token: x
                      isOperator: is
                      notOperator: !
                      type: NamedType
                        name: <empty> <synthetic>
                    rightParenthesis: )
                    thenStatement: ExpressionStatement
                      expression: SimpleIdentifier
                        token: <empty> <synthetic>
                      semicolon: ; <synthetic>
                rightBracket: }
        rightBracket: }
''');
  }

  void test_issue_34610_get() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C { get C.named => null; }
//        ^^^
// [diag.getterConstructor] Constructors can't be a getter.
//            ^
// [diag.missingMethodParameters] Methods must have an explicit list of parameters.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: C
            period: .
            name: named
            formalParameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: NullLiteral
                literal: null
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            period: .
            name: named
            parameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: NullLiteral
                literal: null
              semicolon: ;
        rightBracket: }
''');
  }

  void test_issue_34610_initializers() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C { C.named : super(); }
//        ^
// [diag.missingMethodParameters] Methods must have an explicit list of parameters.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: C
            period: .
            name: named
            formalParameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            separator: :
            initializers
              SuperConstructorInvocation
                superKeyword: super
                argumentList: ArgumentList
                  leftParenthesis: (
                  rightParenthesis: )
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            period: .
            name: named
            parameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            separator: :
            initializers
              SuperConstructorInvocation
                superKeyword: super
                argumentList: ArgumentList
                  leftParenthesis: (
                  rightParenthesis: )
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
''');
  }

  void test_issue_34610_missing_param() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C { C => null; }
//        ^
// [diag.missingMethodParameters] Methods must have an explicit list of parameters.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: C
            formalParameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: NullLiteral
                literal: null
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            parameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: NullLiteral
                literal: null
              semicolon: ;
        rightBracket: }
''');
  }

  void test_issue_34610_named_missing_param() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C { C.named => null; }
//        ^
// [diag.missingMethodParameters] Methods must have an explicit list of parameters.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: C
            period: .
            name: named
            formalParameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: NullLiteral
                literal: null
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            period: .
            name: named
            parameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: NullLiteral
                literal: null
              semicolon: ;
        rightBracket: }
''');
  }

  void test_issue_34610_set() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C { set C.named => null; }
//        ^^^
// [diag.setterConstructor] Constructors can't be a setter.
//            ^
// [diag.missingMethodParameters] Methods must have an explicit list of parameters.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: C
            period: .
            name: named
            formalParameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: NullLiteral
                literal: null
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            period: .
            name: named
            parameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: NullLiteral
                literal: null
              semicolon: ;
        rightBracket: }
''');
  }

  void test_keywordInPlaceOfIdentifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
do() {}
// [diag.expectedIdentifierButGotKeyword][column 1][length 2] 'do' can't be used as an identifier because it's a keyword.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: do
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: do
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_logicalAndExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = && y;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalAnd
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: &&
  rightOperand: ParsedUnqualifiedName
    name: y
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: &&
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_logicalAndExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = &&;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalAnd
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: &&
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: &&
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_logicalAndExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x &&;
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalAnd
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: &&
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: &&
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_logicalAndExpression_precedence_bitwiseOr_left() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = | &&;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^^
// [diag.missingIdentifier] Expected an identifier.
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalAnd
  leftOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: |
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseOr
  operator: &&
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: |
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: &&
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_logicalAndExpression_precedence_bitwiseOr_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = && |;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.missingIdentifier] Expected an identifier.
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalAnd
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: &&
  rightOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: |
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: bitwiseOr
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: &&
  rightOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: |
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
''');
  }

  void test_logicalOrExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = || y;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalOr
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ||
  rightOperand: ParsedUnqualifiedName
    name: y
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ||
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_logicalOrExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = ||;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalOr
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ||
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ||
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_logicalOrExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x ||;
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalOr
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: ||
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: ||
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_logicalOrExpression_precedence_logicalAnd_left() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = && ||;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//         ^^
// [diag.missingIdentifier] Expected an identifier.
//           ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalOr
  leftOperand: LogicalAnd
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: &&
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
  operator: ||
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: &&
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: ||
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_logicalOrExpression_precedence_logicalAnd_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = || &&;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//         ^^
// [diag.missingIdentifier] Expected an identifier.
//           ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
LogicalOr
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: ||
  rightOperand: LogicalAnd
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: &&
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: ||
  rightOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: &&
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
''');
  }

  void test_method_missingBody() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C { b() }
//            ^
// [diag.missingFunctionBody] A function body must be provided.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          MethodDeclaration2
            name: b
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: { <synthetic>
                rightBracket: } <synthetic>
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          MethodDeclaration
            name: b
            parameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: { <synthetic>
                rightBracket: } <synthetic>
        rightBracket: }
''');
  }

  void test_missing_commaInArgumentList() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = f(x: 1 y: 2);
//             ^
// [diag.expectedToken] Expected to find ','.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedValueArguments
  operand: ParsedUnqualifiedName
    name: f
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: x
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 1
      NamedArgument
        name: y
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 2
    rightParenthesis: )
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: f
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: x
        colon: :
        argumentExpression: IntegerLiteral
          literal: 1
      NamedArgument
        name: y
        colon: :
        argumentExpression: IntegerLiteral
          literal: 2
    rightParenthesis: )
''');
  }

  void test_missingComma_beforeNamedArgument() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
(a b: c)
// [diag.expectedExecutable][column 1][length 1] Expected a method, getter, setter or operator declaration.
// ^
// [diag.expectedToken] Expected to find ';'.
//  ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//    ^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
// [diag.expectedToken] Expected to find ';'.
//     ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      type: NamedType
        name: a
      variables
        TopLevelVariable
          name: b
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: c
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: NamedType
          name: a
        variables
          VariableDeclaration
            name: b
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: c
      semicolon: ; <synthetic>
''');
  }

  void test_missingGet() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int length {}
//    ^^^^^^
// [diag.missingMethodParameters] Methods must have an explicit list of parameters.
  void foo() {}
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          MethodDeclaration2
            returnType: NamedType
              name: int
            name: length
            formalParameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
          MethodDeclaration2
            returnType: NamedType
              name: void
            name: foo
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        members
          MethodDeclaration
            returnType: NamedType
              name: int
            name: length
            parameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
          MethodDeclaration
            returnType: NamedType
              name: void
            name: foo
            parameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
        rightBracket: }
''');
  }

  void test_missingIdentifier_afterAnnotation() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
@override }
//        ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
''');
  }

  void test_missingSemicolon_variableDeclarationList() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
String n x = "";
//     ^
// [diag.expectedToken] Expected to find ';'.
//       ^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      type: NamedType
        name: String
      variables
        TopLevelVariable
          name: n
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: x
          equals: =
          initializer: SimpleStringLiteral
            literal: ""
      semicolon: ;
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: NamedType
          name: String
        variables
          VariableDeclaration
            name: n
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: x
            equals: =
            initializer: SimpleStringLiteral
              literal: ""
      semicolon: ;
''');
  }

  void test_multiplicativeExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = * y;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: *
  rightOperand: ParsedUnqualifiedName
    name: y
  binaryOperator: multiply
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: *
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_multiplicativeExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = *;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: *
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: multiply
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: *
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_multiplicativeExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x *;
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: *
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: multiply
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: *
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_multiplicativeExpression_missing_RHS_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super *;
//             ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: SuperReference
    superKeyword: super
  operator: *
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: multiply
V1: BinaryExpression
  leftOperand: SuperExpression
    superKeyword: super
  operator: *
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_multiplicativeExpression_precedence_unary_left() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = -x *;
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: UnaryOperatorInvocation
    operator: -
    operand: ParsedUnqualifiedName
      name: x
    unaryOperator: negate
  operator: *
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: multiply
V1: BinaryExpression
  leftOperand: PrefixExpression
    operator: -
    operand: SimpleIdentifier
      token: x
  operator: *
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_multiplicativeExpression_precedence_unary_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = * -y;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: *
  rightOperand: UnaryOperatorInvocation
    operator: -
    operand: ParsedUnqualifiedName
      name: y
    unaryOperator: negate
  binaryOperator: multiply
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: *
  rightOperand: PrefixExpression
    operator: -
    operand: SimpleIdentifier
      token: y
''');
  }

  void test_multiplicativeExpression_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super ==  ==;
//                ^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.equalityCannotBeEqualityOperand] A comparison expression can't be an operand of another comparison expression.
//                  ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: SuperReference
      superKeyword: super
    operator: ==
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: equal
  operator: ==
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: equal
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SuperExpression
      superKeyword: super
    operator: ==
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: ==
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_namedParameterOutsideGroup() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class A { b(c: 0, Foo d: 0, e){} }
//           ^
// [diag.namedParameterOutsideGroup] Named parameters must be enclosed in curly braces ('{' and '}').
//                     ^
// [diag.namedParameterOutsideGroup] Named parameters must be enclosed in curly braces ('{' and '}').
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          MethodDeclaration2
            name: b
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: c
                  defaultClause: FormalParameterDefaultClause
                    separator: :
                    value2: IntegerLiteral
                      literal: 0
                RegularFormalParameter
                  type: NamedType
                    name: Foo
                  name: d
                  defaultClause: FormalParameterDefaultClause
                    separator: :
                    value2: IntegerLiteral
                      literal: 0
                RegularFormalParameter
                  name: e
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        members
          MethodDeclaration
            name: b
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: c
                defaultClause: FormalParameterDefaultClause
                  separator: :
                  value: IntegerLiteral
                    literal: 0
              parameter: RegularFormalParameter
                type: NamedType
                  name: Foo
                name: d
                defaultClause: FormalParameterDefaultClause
                  separator: :
                  value: IntegerLiteral
                    literal: 0
              parameter: RegularFormalParameter
                name: e
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
        rightBracket: }
''');
  }

  void test_nonStringLiteralUri_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import dart:io; class C {}
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
// [diag.expectedToken] Expected to find ';'.
//         ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//          ^^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: dart
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: io
      semicolon: ;
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: dart
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: io
      semicolon: ;
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: C
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_prefixExpression_missing_operand_minus() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = -;
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
UnaryOperatorInvocation
  operator: -
  operand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  unaryOperator: negate
V1: PrefixExpression
  operator: -
  operand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_primaryExpression_argumentDefinitionTest() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = ?a;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.expectedToken] Expected to find ':'.
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ConditionalExpression
  condition2: ParsedUnqualifiedName
    name: <empty> <synthetic>
  condition(v1): SimpleIdentifier
    token: <empty> <synthetic>
  question: ?
  thenExpression2: ParsedUnqualifiedName
    name: a
  thenExpression(v1): SimpleIdentifier
    token: a
  colon: : <synthetic>
  elseExpression2: ParsedUnqualifiedName
    name: <empty> <synthetic>
  elseExpression(v1): SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_relationalExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = is y;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
IsExpression
  expression2: ParsedUnqualifiedName
    name: <empty> <synthetic>
  expression(v1): SimpleIdentifier
    token: <empty> <synthetic>
  isOperator: is
  type: NamedType
    name: y
''');
  }

  void test_relationalExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = is;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.expectedTypeName] Expected a type name.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
IsExpression
  expression2: ParsedUnqualifiedName
    name: <empty> <synthetic>
  expression(v1): SimpleIdentifier
    token: <empty> <synthetic>
  isOperator: is
  type: NamedType
    name: <empty> <synthetic>
''');
  }

  void test_relationalExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x is;
//          ^
// [diag.expectedTypeName] Expected a type name.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
IsExpression
  expression2: ParsedUnqualifiedName
    name: x
  expression(v1): SimpleIdentifier
    token: x
  isOperator: is
  type: NamedType
    name: <empty> <synthetic>
''');
  }

  void test_relationalExpression_precedence_shift_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = << is;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//         ^^
// [diag.missingIdentifier] Expected an identifier.
//           ^
// [diag.expectedTypeName] Expected a type name.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
IsExpression
  expression2: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: <<
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: shiftLeft
  expression(v1): BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: <<
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  isOperator: is
  type: NamedType
    name: <empty> <synthetic>
''');
  }

  void test_shiftExpression_missing_LHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = << y;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: <<
  rightOperand: ParsedUnqualifiedName
    name: y
  binaryOperator: shiftLeft
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: <<
  rightOperand: SimpleIdentifier
    token: y
''');
  }

  void test_shiftExpression_missing_LHS_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = <<;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: <<
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: shiftLeft
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: <<
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_shiftExpression_missing_RHS() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = x <<;
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: x
  operator: <<
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: shiftLeft
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: x
  operator: <<
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_shiftExpression_missing_RHS_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super <<;
//              ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: SuperReference
    superKeyword: super
  operator: <<
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: shiftLeft
V1: BinaryExpression
  leftOperand: SuperExpression
    superKeyword: super
  operator: <<
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_shiftExpression_precedence_unary_left() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = + <<;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^^
// [diag.missingIdentifier] Expected an identifier.
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: +
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: add
  operator: <<
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: shiftLeft
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: +
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: <<
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_shiftExpression_precedence_unary_right() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = << +;
//      ^^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.missingIdentifier] Expected an identifier.
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: <<
  rightOperand: BinaryOperatorInvocation
    leftOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    operator: +
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: add
  binaryOperator: shiftLeft
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: <<
  rightOperand: BinaryExpression
    leftOperand: SimpleIdentifier
      token: <empty> <synthetic>
    operator: +
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
''');
  }

  void test_shiftExpression_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = super << <<;
//               ^^
// [diag.missingIdentifier] Expected an identifier.
//                 ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: BinaryOperatorInvocation
    leftOperand: SuperReference
      superKeyword: super
    operator: <<
    rightOperand: ParsedUnqualifiedName
      name: <empty> <synthetic>
    binaryOperator: shiftLeft
  operator: <<
  rightOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  binaryOperator: shiftLeft
V1: BinaryExpression
  leftOperand: BinaryExpression
    leftOperand: SuperExpression
      superKeyword: super
    operator: <<
    rightOperand: SimpleIdentifier
      token: <empty> <synthetic>
  operator: <<
  rightOperand: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_typedef_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef n
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: n
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: n
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
''');
  }

  void test_unaryPlus() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var v = +2;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ParsedUnqualifiedName
    name: <empty> <synthetic>
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
  binaryOperator: add
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: <empty> <synthetic>
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
''');
  }
}
