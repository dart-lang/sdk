// Copyright (c) 2017, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../dart/resolution/node_text_expectations.dart';
import '../../diagnostics/parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ListLiteralTest);
    defineReflectiveTests(MapLiteralTest);
    defineReflectiveTests(MissingCodeTest);
    defineReflectiveTests(ParameterListTest);
    defineReflectiveTests(TypedefTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

/// Test how well the parser recovers when tokens are missing in a list literal.
@reflectiveTest
class ListLiteralTest extends ParserDiagnosticsTest {
  void test_extraComma() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => [a, , b];
//         ^
// [diag.missingIdentifier] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: ListLiteral
          leftBracket: [
          elements2
            ParsedUnqualifiedName
              name: a
            ParsedUnqualifiedName
              name: <empty> <synthetic>
            ParsedUnqualifiedName
              name: b
          elements(v1)
            SimpleIdentifier
              token: a
            SimpleIdentifier
              token: <empty> <synthetic>
            SimpleIdentifier
              token: b
          rightBracket: ]
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ListLiteral
            leftBracket: [
            elements
              SimpleIdentifier
                token: a
              SimpleIdentifier
                token: <empty> <synthetic>
              SimpleIdentifier
                token: b
            rightBracket: ]
          semicolon: ;
''');
  }

  void test_missingComma() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => [a, b c];
//           ^
// [diag.expectedToken] Expected to find ','.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: ListLiteral
          leftBracket: [
          elements2
            ParsedUnqualifiedName
              name: a
            ParsedUnqualifiedName
              name: b
            ParsedUnqualifiedName
              name: c
          elements(v1)
            SimpleIdentifier
              token: a
            SimpleIdentifier
              token: b
            SimpleIdentifier
              token: c
          rightBracket: ]
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ListLiteral
            leftBracket: [
            elements
              SimpleIdentifier
                token: a
              SimpleIdentifier
                token: b
              SimpleIdentifier
                token: c
            rightBracket: ]
          semicolon: ;
''');
  }

  void test_missingComma_afterIf() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => [a, if (x) b c];
//                  ^
// [diag.expectedElseOrComma] Expected 'else' or comma.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: ListLiteral
          leftBracket: [
          elements2
            ParsedUnqualifiedName
              name: a
            IfElement
              ifKeyword: if
              leftParenthesis: (
              expression2: ParsedUnqualifiedName
                name: x
              expression(v1): SimpleIdentifier
                token: x
              rightParenthesis: )
              thenElement2: ParsedUnqualifiedName
                name: b
              thenElement(v1): SimpleIdentifier
                token: b
            ParsedUnqualifiedName
              name: c
          elements(v1)
            SimpleIdentifier
              token: a
            IfElement
              ifKeyword: if
              leftParenthesis: (
              expression: SimpleIdentifier
                token: x
              rightParenthesis: )
              thenElement: SimpleIdentifier
                token: b
            SimpleIdentifier
              token: c
          rightBracket: ]
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ListLiteral
            leftBracket: [
            elements
              SimpleIdentifier
                token: a
              IfElement
                ifKeyword: if
                leftParenthesis: (
                expression: SimpleIdentifier
                  token: x
                rightParenthesis: )
                thenElement: SimpleIdentifier
                  token: b
              SimpleIdentifier
                token: c
            rightBracket: ]
          semicolon: ;
''');
  }

  void test_missingComma_afterIfElse() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => [a, if (x) b else y c];
//                         ^
// [diag.expectedToken] Expected to find ','.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: ListLiteral
          leftBracket: [
          elements2
            ParsedUnqualifiedName
              name: a
            IfElement
              ifKeyword: if
              leftParenthesis: (
              expression2: ParsedUnqualifiedName
                name: x
              expression(v1): SimpleIdentifier
                token: x
              rightParenthesis: )
              thenElement2: ParsedUnqualifiedName
                name: b
              thenElement(v1): SimpleIdentifier
                token: b
              elseKeyword: else
              elseElement2: ParsedUnqualifiedName
                name: y
              elseElement(v1): SimpleIdentifier
                token: y
            ParsedUnqualifiedName
              name: c
          elements(v1)
            SimpleIdentifier
              token: a
            IfElement
              ifKeyword: if
              leftParenthesis: (
              expression: SimpleIdentifier
                token: x
              rightParenthesis: )
              thenElement: SimpleIdentifier
                token: b
              elseKeyword: else
              elseElement: SimpleIdentifier
                token: y
            SimpleIdentifier
              token: c
          rightBracket: ]
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ListLiteral
            leftBracket: [
            elements
              SimpleIdentifier
                token: a
              IfElement
                ifKeyword: if
                leftParenthesis: (
                expression: SimpleIdentifier
                  token: x
                rightParenthesis: )
                thenElement: SimpleIdentifier
                  token: b
                elseKeyword: else
                elseElement: SimpleIdentifier
                  token: y
              SimpleIdentifier
                token: c
            rightBracket: ]
          semicolon: ;
''');
  }
}

/// Test how well the parser recovers when tokens are missing in a map literal.
@reflectiveTest
class MapLiteralTest extends ParserDiagnosticsTest {
  void test_missingComma() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => {a: b, c: d e: f};
//                 ^
// [diag.expectedToken] Expected to find ','.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: SetOrMapLiteral
          leftBracket: {
          elements2
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: a
              key(v1): SimpleIdentifier
                token: a
              separator: :
              value2: ParsedUnqualifiedName
                name: b
              value(v1): SimpleIdentifier
                token: b
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: c
              key(v1): SimpleIdentifier
                token: c
              separator: :
              value2: ParsedUnqualifiedName
                name: d
              value(v1): SimpleIdentifier
                token: d
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: e
              key(v1): SimpleIdentifier
                token: e
              separator: :
              value2: ParsedUnqualifiedName
                name: f
              value(v1): SimpleIdentifier
                token: f
          rightBracket: }
          isMap: false
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: SetOrMapLiteral
            leftBracket: {
            elements
              MapLiteralEntry
                key: SimpleIdentifier
                  token: a
                separator: :
                value: SimpleIdentifier
                  token: b
              MapLiteralEntry
                key: SimpleIdentifier
                  token: c
                separator: :
                value: SimpleIdentifier
                  token: d
              MapLiteralEntry
                key: SimpleIdentifier
                  token: e
                separator: :
                value: SimpleIdentifier
                  token: f
            rightBracket: }
            isMap: false
          semicolon: ;
''');
  }

  void test_missingComma_afterIf() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => {a: b, if (x) c: d e: f};
//                        ^
// [diag.expectedElseOrComma] Expected 'else' or comma.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: SetOrMapLiteral
          leftBracket: {
          elements2
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: a
              key(v1): SimpleIdentifier
                token: a
              separator: :
              value2: ParsedUnqualifiedName
                name: b
              value(v1): SimpleIdentifier
                token: b
            IfElement
              ifKeyword: if
              leftParenthesis: (
              expression2: ParsedUnqualifiedName
                name: x
              expression(v1): SimpleIdentifier
                token: x
              rightParenthesis: )
              thenElement2: MapLiteralEntry
                key2: ParsedUnqualifiedName
                  name: c
                key(v1): SimpleIdentifier
                  token: c
                separator: :
                value2: ParsedUnqualifiedName
                  name: d
                value(v1): SimpleIdentifier
                  token: d
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: e
              key(v1): SimpleIdentifier
                token: e
              separator: :
              value2: ParsedUnqualifiedName
                name: f
              value(v1): SimpleIdentifier
                token: f
          rightBracket: }
          isMap: false
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: SetOrMapLiteral
            leftBracket: {
            elements
              MapLiteralEntry
                key: SimpleIdentifier
                  token: a
                separator: :
                value: SimpleIdentifier
                  token: b
              IfElement
                ifKeyword: if
                leftParenthesis: (
                expression: SimpleIdentifier
                  token: x
                rightParenthesis: )
                thenElement: MapLiteralEntry
                  key: SimpleIdentifier
                    token: c
                  separator: :
                  value: SimpleIdentifier
                    token: d
              MapLiteralEntry
                key: SimpleIdentifier
                  token: e
                separator: :
                value: SimpleIdentifier
                  token: f
            rightBracket: }
            isMap: false
          semicolon: ;
''');
  }

  void test_missingComma_afterIfElse() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => {a: b, if (x) c: d else y: z e: f};
//                                  ^
// [diag.expectedToken] Expected to find ','.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: SetOrMapLiteral
          leftBracket: {
          elements2
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: a
              key(v1): SimpleIdentifier
                token: a
              separator: :
              value2: ParsedUnqualifiedName
                name: b
              value(v1): SimpleIdentifier
                token: b
            IfElement
              ifKeyword: if
              leftParenthesis: (
              expression2: ParsedUnqualifiedName
                name: x
              expression(v1): SimpleIdentifier
                token: x
              rightParenthesis: )
              thenElement2: MapLiteralEntry
                key2: ParsedUnqualifiedName
                  name: c
                key(v1): SimpleIdentifier
                  token: c
                separator: :
                value2: ParsedUnqualifiedName
                  name: d
                value(v1): SimpleIdentifier
                  token: d
              elseKeyword: else
              elseElement2: MapLiteralEntry
                key2: ParsedUnqualifiedName
                  name: y
                key(v1): SimpleIdentifier
                  token: y
                separator: :
                value2: ParsedUnqualifiedName
                  name: z
                value(v1): SimpleIdentifier
                  token: z
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: e
              key(v1): SimpleIdentifier
                token: e
              separator: :
              value2: ParsedUnqualifiedName
                name: f
              value(v1): SimpleIdentifier
                token: f
          rightBracket: }
          isMap: false
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: SetOrMapLiteral
            leftBracket: {
            elements
              MapLiteralEntry
                key: SimpleIdentifier
                  token: a
                separator: :
                value: SimpleIdentifier
                  token: b
              IfElement
                ifKeyword: if
                leftParenthesis: (
                expression: SimpleIdentifier
                  token: x
                rightParenthesis: )
                thenElement: MapLiteralEntry
                  key: SimpleIdentifier
                    token: c
                  separator: :
                  value: SimpleIdentifier
                    token: d
                elseKeyword: else
                elseElement: MapLiteralEntry
                  key: SimpleIdentifier
                    token: y
                  separator: :
                  value: SimpleIdentifier
                    token: z
              MapLiteralEntry
                key: SimpleIdentifier
                  token: e
                separator: :
                value: SimpleIdentifier
                  token: f
            rightBracket: }
            isMap: false
          semicolon: ;
''');
  }

  void test_missingKey() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => {: b};
//      ^
// [diag.missingIdentifier] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: SetOrMapLiteral
          leftBracket: {
          elements2
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: <empty> <synthetic>
              key(v1): SimpleIdentifier
                token: <empty> <synthetic>
              separator: :
              value2: ParsedUnqualifiedName
                name: b
              value(v1): SimpleIdentifier
                token: b
          rightBracket: }
          isMap: false
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: SetOrMapLiteral
            leftBracket: {
            elements
              MapLiteralEntry
                key: SimpleIdentifier
                  token: <empty> <synthetic>
                separator: :
                value: SimpleIdentifier
                  token: b
            rightBracket: }
            isMap: false
          semicolon: ;
''');
  }

  void test_missingValue_last() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => {a: };
//         ^
// [diag.missingIdentifier] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: SetOrMapLiteral
          leftBracket: {
          elements2
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: a
              key(v1): SimpleIdentifier
                token: a
              separator: :
              value2: ParsedUnqualifiedName
                name: <empty> <synthetic>
              value(v1): SimpleIdentifier
                token: <empty> <synthetic>
          rightBracket: }
          isMap: false
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: SetOrMapLiteral
            leftBracket: {
            elements
              MapLiteralEntry
                key: SimpleIdentifier
                  token: a
                separator: :
                value: SimpleIdentifier
                  token: <empty> <synthetic>
            rightBracket: }
            isMap: false
          semicolon: ;
''');
  }

  void test_missingValue_notLast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => {a: , b: c};
//         ^
// [diag.missingIdentifier] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: SetOrMapLiteral
          leftBracket: {
          elements2
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: a
              key(v1): SimpleIdentifier
                token: a
              separator: :
              value2: ParsedUnqualifiedName
                name: <empty> <synthetic>
              value(v1): SimpleIdentifier
                token: <empty> <synthetic>
            MapLiteralEntry
              key2: ParsedUnqualifiedName
                name: b
              key(v1): SimpleIdentifier
                token: b
              separator: :
              value2: ParsedUnqualifiedName
                name: c
              value(v1): SimpleIdentifier
                token: c
          rightBracket: }
          isMap: false
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: SetOrMapLiteral
            leftBracket: {
            elements
              MapLiteralEntry
                key: SimpleIdentifier
                  token: a
                separator: :
                value: SimpleIdentifier
                  token: <empty> <synthetic>
              MapLiteralEntry
                key: SimpleIdentifier
                  token: b
                separator: :
                value: SimpleIdentifier
                  token: c
            rightBracket: }
            isMap: false
          semicolon: ;
''');
  }
}

/// Test how well the parser recovers when non-paired tokens are missing.
@reflectiveTest
class MissingCodeTest extends ParserDiagnosticsTest {
  void test_ampersand() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x &
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: &
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: bitwiseAnd
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: &
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: &
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_ampersand_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator &(x) => super &
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: &
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: &
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: bitwiseAnd
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: &
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: &
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: &
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_asExpression_missingLeft() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
convert(x) => as T;
//            ^^
// [diag.expectedToken] Expected to find ';'.
//               ^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: convert
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: x
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: ParsedUnqualifiedName
          name: as
        expression(v1): SimpleIdentifier
          token: as
        semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: T
      semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: convert
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: x
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: SimpleIdentifier
            token: as
          semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: T
      semicolon: ;
''');
  }

  void test_asExpression_missingRight() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
convert(x) => x as ;
//                 ^
// [diag.expectedTypeName] Expected a type name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: convert
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: x
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: AsExpression
          expression2: ParsedUnqualifiedName
            name: x
          expression(v1): SimpleIdentifier
            token: x
          asOperator: as
          type: NamedType
            name: <empty> <synthetic>
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: convert
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: x
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: AsExpression
            expression: SimpleIdentifier
              token: x
            asOperator: as
            type: NamedType
              name: <empty> <synthetic>
          semicolon: ;
''');
  }

  void test_assignmentExpression() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() {
  var x;
  x =
//  ^
// [diag.expectedToken] Expected to find ';'.
}
// [diag.missingIdentifier][column 1][length 1] Expected an identifier.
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
        block: Block
          leftBracket: {
          statements2
            LocalVariablesDeclarationStatement
              declaration: LocalVariablesDeclaration
                constFinalOrVarKeyword: var
                variables
                  LocalVariable
                    name: x
              semicolon: ;
            ExpressionStatement
              expression2: DirectAssignment
                target: UnqualifiedNameAssignmentTarget
                  name: x
                operator: =
                value: ParsedUnqualifiedName
                  name: <empty> <synthetic>
              expression(v1): AssignmentExpression
                leftHandSide: SimpleIdentifier
                  token: x
                operator: =
                rightHandSide: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
          statements(v1)
            VariableDeclarationStatement
              variables: VariableDeclarationList
                keyword: var
                variables
                  VariableDeclaration
                    name: x
              semicolon: ;
            ExpressionStatement
              expression: AssignmentExpression
                leftHandSide: SimpleIdentifier
                  token: x
                operator: =
                rightHandSide: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              VariableDeclarationStatement
                variables: VariableDeclarationList
                  keyword: var
                  variables
                    VariableDeclaration
                      name: x
                semicolon: ;
              ExpressionStatement
                expression: AssignmentExpression
                  leftHandSide: SimpleIdentifier
                    token: x
                  operator: =
                  rightHandSide: SimpleIdentifier
                    token: <empty> <synthetic>
                semicolon: ; <synthetic>
            rightBracket: }
''');
  }

  void test_bar() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x |
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: |
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: bitwiseOr
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: |
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: |
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_bar_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator |(x) => super |
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: |
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: |
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: bitwiseOr
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: |
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: |
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: |
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_cascade_missingRight() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(x) {
  x..
// ^^
// [diag.expectedToken] Expected to find ';'.
}
// [diag.missingIdentifier][column 1][length 1] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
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
            ExpressionStatement
              expression2: CascadeExpression
                target2: ParsedUnqualifiedName
                  name: x
                target(v1): SimpleIdentifier
                  token: x
                sections
                  CascadeSection
                    operator: ..
                    body: CascadePropertyExtraction
                      name: <empty> <synthetic>
                cascadeSections
                  PropertyAccess
                    operator: ..
                    propertyName: SimpleIdentifier
                      token: <empty> <synthetic>
              semicolon: ; <synthetic>
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: x
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              ExpressionStatement
                expression: CascadeExpression
                  target: SimpleIdentifier
                    token: x
                  cascadeSections
                    PropertyAccess
                      operator: ..
                      propertyName: SimpleIdentifier
                        token: <empty> <synthetic>
                semicolon: ; <synthetic>
            rightBracket: }
''');
  }

  void test_classDeclaration_missingName() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class {}
//    ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_combinatorsBeforePrefix() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'bar.dart' deferred;
//                ^^^^^^^^
// [diag.missingPrefixInDeferredImport] Deferred imports should have a prefix.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'bar.dart'
      deferredKeyword: deferred
      semicolon: ;
''');
  }

  void test_comma_missing() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(int a int b) { }
//      ^^^
// [diag.expectedToken] Expected to find ','.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            type: NamedType
              name: int
            name: a
          RegularFormalParameter
            type: NamedType
              name: int
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: int
            name: a
          parameter: RegularFormalParameter
            type: NamedType
              name: int
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_conditionalExpression_else() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x ? y :
//           ^
// [diag.expectedToken] Expected to find ';'.
//            ^
// [diag.missingIdentifier][column 15][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: ConditionalExpression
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
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ConditionalExpression
            condition: SimpleIdentifier
              token: x
            question: ?
            thenExpression: SimpleIdentifier
              token: y
            colon: :
            elseExpression: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_conditionalExpression_then() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x ? : z
//         ^
// [diag.missingIdentifier] Expected an identifier.
//           ^
// [diag.expectedToken] Expected to find ';'.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: ConditionalExpression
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
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ConditionalExpression
            condition: SimpleIdentifier
              token: x
            question: ?
            thenExpression: SimpleIdentifier
              token: <empty> <synthetic>
            colon: :
            elseExpression: SimpleIdentifier
              token: z
          semicolon: ; <synthetic>
''');
  }

  void test_equalEqual() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x ==
//       ^^
// [diag.expectedToken] Expected to find ';'.
//         ^
// [diag.missingIdentifier][column 12][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: ==
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: equal
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: ==
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: ==
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_equalEqual_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator ==(x) => super ==
//                            ^^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: ==
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: ==
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: equal
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: ==
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: ==
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: ==
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_expressionBody_missingGt() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(x) = x;
//   ^
// [diag.missingFunctionBody] A function body must be provided.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: x
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: => <synthetic>
        expression2: ParsedUnqualifiedName
          name: x
        expression(v1): SimpleIdentifier
          token: x
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: x
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: => <synthetic>
          expression: SimpleIdentifier
            token: x
          semicolon: ;
''');
  }

  void test_expressionBody_return() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(x) return x;
//   ^^^^^^
// [diag.missingFunctionBody] A function body must be provided.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: x
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: => <synthetic>
        expression2: ParsedUnqualifiedName
          name: x
        expression(v1): SimpleIdentifier
          token: x
        semicolon: ;
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: x
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: => <synthetic>
          expression: SimpleIdentifier
            token: x
          semicolon: ;
''');
  }

  void test_greaterThan() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x >
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: >
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: greaterThan
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: >
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: >
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_greaterThan_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator >(x) => super >
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: >
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: >
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: greaterThan
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: >
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: >
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: >
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_greaterThanGreaterThan() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x >>
//       ^^
// [diag.expectedToken] Expected to find ';'.
//         ^
// [diag.missingIdentifier][column 12][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: >>
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: shiftRight
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: >>
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: >>
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_greaterThanGreaterThan_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator >>(x) => super >>
//                            ^^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: >>
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: >>
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: shiftRight
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: >>
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: >>
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: >>
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_greaterThanOrEqual() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x >=
//       ^^
// [diag.expectedToken] Expected to find ';'.
//         ^
// [diag.missingIdentifier][column 12][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: >=
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: greaterThanOrEqual
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: >=
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: >=
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_greaterThanOrEqual_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator >=(x) => super >=
//                            ^^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: >=
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: >=
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: greaterThanOrEqual
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: >=
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: >=
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: >=
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_hat() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x ^
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: ^
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: bitwiseXor
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: ^
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: ^
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_hat_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator ^(x) => super ^
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: ^
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: ^
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: bitwiseXor
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: ^
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: ^
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: ^
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_initializerList_missingComma_assert() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class Test {
  Test()
    : assert(true)
//               ^
// [diag.expectedToken] Expected to find ','.
      assert(true);
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Test
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: Test
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            separator: :
            initializers
              AssertInitializer
                assertKeyword: assert
                leftParenthesis: (
                condition2: BooleanLiteral
                  literal: true
                rightParenthesis: )
              AssertInitializer
                assertKeyword: assert
                leftParenthesis: (
                condition2: BooleanLiteral
                  literal: true
                rightParenthesis: )
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Test
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: Test
            parameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            separator: :
            initializers
              AssertInitializer
                assertKeyword: assert
                leftParenthesis: (
                condition: BooleanLiteral
                  literal: true
                rightParenthesis: )
              AssertInitializer
                assertKeyword: assert
                leftParenthesis: (
                condition: BooleanLiteral
                  literal: true
                rightParenthesis: )
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
''');
  }

  void test_initializerList_missingComma_field() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class Test {
  Test()
    : assert(true)
//               ^
// [diag.expectedToken] Expected to find ','.
      x = 2;
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Test
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: Test
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            separator: :
            initializers
              AssertInitializer
                assertKeyword: assert
                leftParenthesis: (
                condition2: BooleanLiteral
                  literal: true
                rightParenthesis: )
              ConstructorFieldInitializer
                fieldName2: x
                fieldName(v1): SimpleIdentifier
                  token: x
                equals: =
                expression2: IntegerLiteral
                  literal: 2
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Test
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: Test
            parameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            separator: :
            initializers
              AssertInitializer
                assertKeyword: assert
                leftParenthesis: (
                condition: BooleanLiteral
                  literal: true
                rightParenthesis: )
              ConstructorFieldInitializer
                fieldName: SimpleIdentifier
                  token: x
                equals: =
                expression: IntegerLiteral
                  literal: 2
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
''');
  }

  void test_initializerList_missingComma_thisField() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class Test {
  Test()
    : assert(true)
//               ^
// [diag.expectedToken] Expected to find ','.
      this.x = 2;
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Test
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          InBodyConstructorDeclaration
            typeName: Test
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            separator: :
            initializers
              AssertInitializer
                assertKeyword: assert
                leftParenthesis: (
                condition2: BooleanLiteral
                  literal: true
                rightParenthesis: )
              ConstructorFieldInitializer
                thisKeyword: this
                period: .
                fieldName2: x
                fieldName(v1): SimpleIdentifier
                  token: x
                equals: =
                expression2: IntegerLiteral
                  literal: 2
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Test
      body: BlockClassBody
        leftBracket: {
        members
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: Test
            parameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            separator: :
            initializers
              AssertInitializer
                assertKeyword: assert
                leftParenthesis: (
                condition: BooleanLiteral
                  literal: true
                rightParenthesis: )
              ConstructorFieldInitializer
                thisKeyword: this
                period: .
                fieldName: SimpleIdentifier
                  token: x
                equals: =
                expression: IntegerLiteral
                  literal: 2
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
''');
  }

  void test_isExpression_missingLeft() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() {
  if (is String) {
//    ^^
// [diag.missingIdentifier] Expected an identifier.
  }
}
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
        block: Block
          leftBracket: {
          statements2
            IfStatement
              ifKeyword: if
              leftParenthesis: (
              expression2: IsExpression
                expression2: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                expression(v1): SimpleIdentifier
                  token: <empty> <synthetic>
                isOperator: is
                type: NamedType
                  name: String
              rightParenthesis: )
              thenStatement2: Block
                leftBracket: {
                rightBracket: }
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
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
                    token: <empty> <synthetic>
                  isOperator: is
                  type: NamedType
                    name: String
                rightParenthesis: )
                thenStatement: Block
                  leftBracket: {
                  rightBracket: }
            rightBracket: }
''');
  }

  void test_isExpression_missingRight() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(x) {
  if (x is ) {}
//         ^
// [diag.expectedTypeName] Expected a type name.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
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
              thenStatement2: Block
                leftBracket: {
                rightBracket: }
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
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
                thenStatement: Block
                  leftBracket: {
                  rightBracket: }
            rightBracket: }
''');
  }

  void test_lessThan() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x <
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: lessThan
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: <
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: <
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_lessThan_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator <(x) => super <
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: <
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: <
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: lessThan
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: <
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: <
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: <
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_lessThanLessThan() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x <<
//       ^^
// [diag.expectedToken] Expected to find ';'.
//         ^
// [diag.missingIdentifier][column 12][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: <<
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: shiftLeft
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: <<
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: <<
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_lessThanLessThan_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator <<(x) => super <<
//                            ^^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: <<
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: <<
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: shiftLeft
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: <<
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: <<
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: <<
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_lessThanOrEqual() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x <=
//       ^^
// [diag.expectedToken] Expected to find ';'.
//         ^
// [diag.missingIdentifier][column 12][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: <=
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: lessThanOrEqual
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: <=
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: <=
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_lessThanOrEqual_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator <=(x) => super <=
//                            ^^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: <=
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: <=
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: lessThanOrEqual
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: <=
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: <=
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: <=
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_minus() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x -
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: -
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: subtract
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: -
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: -
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_minus_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator -(x) => super -
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: -
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: -
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: subtract
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: -
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: -
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: -
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_missingGet() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class Bar {
  int foo => 0;
//    ^^^
// [diag.missingMethodParameters] Methods must have an explicit list of parameters.
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Bar
      body: BlockInstanceDeclarationBody
        leftBracket: {
        members
          MethodDeclaration2
            returnType: NamedType
              name: int
            name: foo
            formalParameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: IntegerLiteral
                literal: 0
              semicolon: ;
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: Bar
      body: BlockClassBody
        leftBracket: {
        members
          MethodDeclaration
            returnType: NamedType
              name: int
            name: foo
            parameters: FormalParameterList
              leftParenthesis: ( <synthetic>
              rightParenthesis: ) <synthetic>
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: IntegerLiteral
                literal: 0
              semicolon: ;
        rightBracket: }
''');
  }

  void test_parameterList_leftParen() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
int f int x, int y) {}
//  ^
// [diag.expectedToken] Expected to find ';'.
//           ^^^
// [diag.expectedToken] Expected to find ';'.
//               ^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
// [diag.expectedToken] Expected to find ';'.
//                ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//                  ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      type: NamedType
        name: int
      variables
        TopLevelVariable
          name: f
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      type: NamedType
        name: int
      variables
        TopLevelVariable
          name: x
        TopLevelVariable
          name: int
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: y
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: NamedType
          name: int
        variables
          VariableDeclaration
            name: f
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: NamedType
          name: int
        variables
          VariableDeclaration
            name: x
          VariableDeclaration
            name: int
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: y
      semicolon: ; <synthetic>
''');
  }

  void test_parentheses_aroundThrow() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(x) => x ?? throw 0;
//           ^^^^^
// [diag.expectedIdentifierButGotKeyword] 'throw' can't be used as an identifier because it's a keyword.
// [diag.expectedToken] Expected to find ';'.
//                 ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//                  ^
// [diag.unexpectedToken] Unexpected text ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: x
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IfNull
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: ??
          rightOperand: ParsedUnqualifiedName
            name: throw
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: ??
          rightOperand: SimpleIdentifier
            token: throw
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: x
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: ??
            rightOperand: SimpleIdentifier
              token: throw
          semicolon: ; <synthetic>
''');
  }

  void test_percent() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x %
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: %
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: modulo
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: %
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: %
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_percent_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator %(x) => super %
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: %
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: %
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: modulo
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: %
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: %
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: %
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_period_missingName_cascade_parenthesized() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a..b.(0);
//           ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
CascadeExpression
  target2: ParsedUnqualifiedName
    name: a
  target(v1): SimpleIdentifier
    token: a
  sections
    CascadeSection
      operator: ..
      body: ParsedValueArguments
        operand: ParsedNameAccess
          operand: CascadePropertyExtraction
            name: b
          operator: .
          name: <empty> <synthetic>
        argumentList: ArgumentList
          leftParenthesis: (
          arguments2
            IntegerLiteral
              literal: 0
          rightParenthesis: )
  cascadeSections
    MethodInvocation
      target: PropertyAccess
        operator: ..
        propertyName: SimpleIdentifier
          token: b
      operator: .
      methodName: SimpleIdentifier
        token: <empty> <synthetic>
      argumentList: ArgumentList
        leftParenthesis: (
        arguments
          IntegerLiteral
            literal: 0
        rightParenthesis: )
''');
  }

  void test_period_missingName_listLiteral() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a.[0];
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedNameAccess
  operand: ParsedUnqualifiedName
    name: a
  operator: .
  name: <empty> <synthetic>
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: a
  period: .
  identifier: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_period_missingName_listLiteral_typed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a.<int>[];
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedNameAccess
  operand: ParsedUnqualifiedName
    name: a
  operator: .
  name: <empty> <synthetic>
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: a
  period: .
  identifier: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_period_missingName_parenthesized() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a.(0);
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedValueArguments
  operand: ParsedNameAccess
    operand: ParsedUnqualifiedName
      name: a
    operator: .
    name: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
    rightParenthesis: )
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
  operator: .
  methodName: SimpleIdentifier
    token: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
    rightParenthesis: )
''');
  }

  void test_period_missingName_parenthesized_empty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a.();
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedValueArguments
  operand: ParsedNameAccess
    operand: ParsedUnqualifiedName
      name: a
    operator: .
    name: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
  operator: .
  methodName: SimpleIdentifier
    token: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
''');
  }

  void test_period_missingName_parenthesized_named() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a.(0, b: 1);
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedValueArguments
  operand: ParsedNameAccess
    operand: ParsedUnqualifiedName
      name: a
    operator: .
    name: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
      NamedArgument
        name: b
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 1
    rightParenthesis: )
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
  operator: .
  methodName: SimpleIdentifier
    token: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
      NamedArgument
        name: b
        colon: :
        argumentExpression: IntegerLiteral
          literal: 1
    rightParenthesis: )
''');
  }

  void test_period_missingName_parenthesized_nullAware() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a?.(0);
//         ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedValueArguments
  operand: ParsedNameAccess
    operand: ParsedUnqualifiedName
      name: a
    operator: ?.
    name: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
    rightParenthesis: )
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
  operator: ?.
  methodName: SimpleIdentifier
    token: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
    rightParenthesis: )
''');
  }

  void test_period_missingName_parenthesized_selector() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a.b.(0).c;
//          ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedNameAccess
  operand: ParsedValueArguments
    operand: ParsedNameAccess
      operand: ParsedNameAccess
        operand: ParsedUnqualifiedName
          name: a
        operator: .
        name: b
      operator: .
      name: <empty> <synthetic>
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 0
      rightParenthesis: )
  operator: .
  name: c
V1: PropertyAccess
  target: MethodInvocation
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: a
      period: .
      identifier: SimpleIdentifier
        token: b
    operator: .
    methodName: SimpleIdentifier
      token: <empty> <synthetic>
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        IntegerLiteral
          literal: 0
      rightParenthesis: )
  operator: .
  propertyName: SimpleIdentifier
    token: c
''');
  }

  void test_period_missingName_setOrMapLiteral() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a.{};
//        ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedNameAccess
  operand: ParsedUnqualifiedName
    name: a
  operator: .
  name: <empty> <synthetic>
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: a
  period: .
  identifier: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_period_missingName_stringLiteral() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = a."s";
//        ^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.singleTopLevelVariable.initializer!;
    assertParsedNodeText(node, r'''
ParsedNameAccess
  operand: ParsedUnqualifiedName
    name: a
  operator: .
  name: <empty> <synthetic>
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: a
  period: .
  identifier: SimpleIdentifier
    token: <empty> <synthetic>
''');
  }

  void test_plus() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x +
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: +
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: add
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: +
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: +
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_plus_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator +(x) => super +
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: +
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: +
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: add
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: +
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: +
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: +
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_prefixedIdentifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() {
  var v = 'String';
  v.
// ^
// [diag.expectedToken] Expected to find ';'.
}
// [diag.missingIdentifier][column 1][length 1] Expected an identifier.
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
        block: Block
          leftBracket: {
          statements2
            LocalVariablesDeclarationStatement
              declaration: LocalVariablesDeclaration
                constFinalOrVarKeyword: var
                variables
                  LocalVariable
                    name: v
                    equals: =
                    initializer: SimpleStringLiteral
                      literal: 'String'
              semicolon: ;
            ExpressionStatement
              expression2: ParsedNameAccess
                operand: ParsedUnqualifiedName
                  name: v
                operator: .
                name: <empty> <synthetic>
              expression(v1): PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: v
                period: .
                identifier: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
          statements(v1)
            VariableDeclarationStatement
              variables: VariableDeclarationList
                keyword: var
                variables
                  VariableDeclaration
                    name: v
                    equals: =
                    initializer: SimpleStringLiteral
                      literal: 'String'
              semicolon: ;
            ExpressionStatement
              expression: PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: v
                period: .
                identifier: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              VariableDeclarationStatement
                variables: VariableDeclarationList
                  keyword: var
                  variables
                    VariableDeclaration
                      name: v
                      equals: =
                      initializer: SimpleStringLiteral
                        literal: 'String'
                semicolon: ;
              ExpressionStatement
                expression: PrefixedIdentifier
                  prefix: SimpleIdentifier
                    token: v
                  period: .
                  identifier: SimpleIdentifier
                    token: <empty> <synthetic>
                semicolon: ; <synthetic>
            rightBracket: }
''');
  }

  void test_slash() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x /
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: /
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: divide
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: /
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: /
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_slash_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator /(x) => super /
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: /
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: /
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: divide
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: /
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: /
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: /
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_star() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x *
//       ^
// [diag.expectedToken] Expected to find ';'.
//        ^
// [diag.missingIdentifier][column 11][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: *
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: multiply
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: *
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: *
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_star_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator *(x) => super *
//                           ^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: *
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: *
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: multiply
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: *
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: *
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: *
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }

  void test_stringInterpolation_unclosed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() {
  print("${42");
//           ^^^
// [diag.expectedToken] Expected to find '}'.
//             ^
// [diag.unterminatedStringLiteral] Unterminated string literal.
}
// [diag.unterminatedStringLiteral][column 1][length 1] Unterminated string literal.
// [diag.expectedToken][column 2][length 0] Expected to find ';'.
// [diag.expectedToken][column 2][length 1] Expected to find ')'.
// [diag.expectedToken][column 2][length 1] Expected to find '}'.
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
        block: Block
          leftBracket: {
          statements2
            ExpressionStatement
              expression2: ParsedValueArguments
                operand: ParsedUnqualifiedName
                  name: print
                argumentList: ArgumentList
                  leftParenthesis: (
                  arguments2
                    StringInterpolation
                      elements
                        InterpolationString
                          contents: "
                        InterpolationExpression
                          leftBracket: ${
                          expression2: IntegerLiteral
                            literal: 42
                          rightBracket: }
                        InterpolationString
                          contents: " <synthetic>
                      stringValue: null
                  rightParenthesis: ) <synthetic>
              expression(v1): MethodInvocation
                methodName: SimpleIdentifier
                  token: print
                argumentList: ArgumentList
                  leftParenthesis: (
                  arguments
                    StringInterpolation
                      elements
                        InterpolationString
                          contents: "
                        InterpolationExpression
                          leftBracket: ${
                          expression: IntegerLiteral
                            literal: 42
                          rightBracket: }
                        InterpolationString
                          contents: " <synthetic>
                      stringValue: null
                  rightParenthesis: ) <synthetic>
              semicolon: ; <synthetic>
          rightBracket: } <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              ExpressionStatement
                expression: MethodInvocation
                  methodName: SimpleIdentifier
                    token: print
                  argumentList: ArgumentList
                    leftParenthesis: (
                    arguments
                      StringInterpolation
                        elements
                          InterpolationString
                            contents: "
                          InterpolationExpression
                            leftBracket: ${
                            expression: IntegerLiteral
                              literal: 42
                            rightBracket: }
                          InterpolationString
                            contents: " <synthetic>
                        stringValue: null
                    rightParenthesis: ) <synthetic>
                semicolon: ; <synthetic>
            rightBracket: } <synthetic>
''');
  }

  void test_tildeSlash() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f() => x ~/
//       ^^
// [diag.expectedToken] Expected to find ';'.
//         ^
// [diag.missingIdentifier][column 12][length 0] Expected an identifier.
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
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: x
          operator: ~/
          rightOperand: ParsedUnqualifiedName
            name: <empty> <synthetic>
          binaryOperator: truncatingDivide
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: x
          operator: ~/
          rightOperand: SimpleIdentifier
            token: <empty> <synthetic>
        semicolon: ; <synthetic>
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: BinaryExpression
            leftOperand: SimpleIdentifier
              token: x
            operator: ~/
            rightOperand: SimpleIdentifier
              token: <empty> <synthetic>
          semicolon: ; <synthetic>
''');
  }

  void test_tildeSlash_super() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int operator ~/(x) => super ~/
//                            ^^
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
          OperatorDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: ~/
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: BinaryOperatorInvocation
                leftOperand: SuperReference
                  superKeyword: super
                operator: ~/
                rightOperand: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                binaryOperator: truncatingDivide
              expression(v1): BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: ~/
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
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
          MethodDeclaration
            returnType: NamedType
              name: int
            operatorKeyword: operator
            name: ~/
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: x
              rightParenthesis: )
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: BinaryExpression
                leftOperand: SuperExpression
                  superKeyword: super
                operator: ~/
                rightOperand: SimpleIdentifier
                  token: <empty> <synthetic>
              semicolon: ; <synthetic>
        rightBracket: }
''');
  }
}

/// Test how well the parser recovers when tokens are missing in a parameter
/// list.
@reflectiveTest
class ParameterListTest extends ParserDiagnosticsTest {
  void test_extraComma_named_last() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f({a, }) {}

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: {
          formalParameters
            RegularFormalParameter
              name: a
          rightDelimiter: }
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: {
          parameter: RegularFormalParameter
            name: a
          rightDelimiter: }
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_extraComma_named_noLast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f({a, , b}) {}
//    ^
// [diag.missingIdentifier] Expected an identifier.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: {
          formalParameters
            RegularFormalParameter
              name: a
            RegularFormalParameter
              name: <empty> <synthetic>
            RegularFormalParameter
              name: b
          rightDelimiter: }
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: {
          parameter: RegularFormalParameter
            name: a
          parameter: RegularFormalParameter
            name: <empty> <synthetic>
          parameter: RegularFormalParameter
            name: b
          rightDelimiter: }
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_extraComma_positional_last() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a, ]) {}

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
          rightDelimiter: ]
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
          rightDelimiter: ]
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_extraComma_positional_noLast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a, , b]) {}
//    ^
// [diag.missingIdentifier] Expected an identifier.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
            RegularFormalParameter
              name: <empty> <synthetic>
            RegularFormalParameter
              name: b
          rightDelimiter: ]
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
          parameter: RegularFormalParameter
            name: <empty> <synthetic>
          parameter: RegularFormalParameter
            name: b
          rightDelimiter: ]
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_extraComma_required_last() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(a, ) {}

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: a
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_extraComma_required_noLast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(a, , b) {}
//   ^
// [diag.missingIdentifier] Expected an identifier.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
          RegularFormalParameter
            name: <empty> <synthetic>
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: a
          parameter: RegularFormalParameter
            name: <empty> <synthetic>
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_fieldFormalParameter_noPeriod_last() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int f;
  C(this);
//  ^^^^
// [diag.expectedIdentifierButGotKeyword] 'this' can't be used as an identifier because it's a keyword.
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
              name: int
            variables
              Field
                name: f
            semicolon: ;
          InBodyConstructorDeclaration
            typeName: C
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: this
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
          FieldDeclaration
            fields: VariableDeclarationList
              type: NamedType
                name: int
              variables
                VariableDeclaration
                  name: f
            semicolon: ;
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: this
              rightParenthesis: )
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
''');
  }

  void test_fieldFormalParameter_noPeriod_notLast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int f;
  C(this, p);
//  ^^^^
// [diag.expectedIdentifierButGotKeyword] 'this' can't be used as an identifier because it's a keyword.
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
              name: int
            variables
              Field
                name: f
            semicolon: ;
          InBodyConstructorDeclaration
            typeName: C
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  name: this
                RegularFormalParameter
                  name: p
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
          FieldDeclaration
            fields: VariableDeclarationList
              type: NamedType
                name: int
              variables
                VariableDeclaration
                  name: f
            semicolon: ;
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                name: this
              parameter: RegularFormalParameter
                name: p
              rightParenthesis: )
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
''');
  }

  void test_fieldFormalParameter_period_last() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int f;
  C(this.);
//       ^
// [diag.missingIdentifier] Expected an identifier.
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
              name: int
            variables
              Field
                name: f
            semicolon: ;
          InBodyConstructorDeclaration
            typeName: C
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                FieldFormalParameter
                  thisKeyword: this
                  period: .
                  name: <empty> <synthetic>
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
          FieldDeclaration
            fields: VariableDeclarationList
              type: NamedType
                name: int
              variables
                VariableDeclaration
                  name: f
            semicolon: ;
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: FieldFormalParameter
                thisKeyword: this
                period: .
                name: <empty> <synthetic>
              rightParenthesis: )
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
''');
  }

  void test_fieldFormalParameter_period_notLast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {
  int f;
  C(this., p);
//       ^
// [diag.missingIdentifier] Expected an identifier.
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
              name: int
            variables
              Field
                name: f
            semicolon: ;
          InBodyConstructorDeclaration
            typeName: C
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                FieldFormalParameter
                  thisKeyword: this
                  period: .
                  name: <empty> <synthetic>
                RegularFormalParameter
                  name: p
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
          FieldDeclaration
            fields: VariableDeclarationList
              type: NamedType
                name: int
              variables
                VariableDeclaration
                  name: f
            semicolon: ;
          ConstructorDeclaration
            typeName: SimpleIdentifier
              token: C
            parameters: FormalParameterList
              leftParenthesis: (
              parameter: FieldFormalParameter
                thisKeyword: this
                period: .
                name: <empty> <synthetic>
              parameter: RegularFormalParameter
                name: p
              rightParenthesis: )
            body: EmptyFunctionBody
              semicolon: ;
        rightBracket: }
''');
  }

  void test_incorrectlyTerminatedGroup_named_none() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f({a: 0) {}
//     ^
// [diag.expectedToken] Expected to find '}'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: {
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: :
                value2: IntegerLiteral
                  literal: 0
          rightDelimiter: } <synthetic>
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: {
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: :
              value: IntegerLiteral
                literal: 0
          rightDelimiter: } <synthetic>
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incorrectlyTerminatedGroup_named_positional() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f({a: 0]) {}
//     ^
// [diag.expectedToken] Expected to find '}'.
//      ^
// [diag.expectedToken] Expected to find '}'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: {
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: :
                value2: IntegerLiteral
                  literal: 0
          rightDelimiter: } <synthetic>
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: {
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: :
              value: IntegerLiteral
                literal: 0
          rightDelimiter: } <synthetic>
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incorrectlyTerminatedGroup_none_named() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(a}) {}
// ^
// [diag.expectedToken] Expected to find ')'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: a
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incorrectlyTerminatedGroup_none_positional() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(a]) {}
// ^
// [diag.expectedToken] Expected to find ')'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: a
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incorrectlyTerminatedGroup_positional_named() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a = 0}) {}
//      ^
// [diag.expectedToken] Expected to find ']'.
//       ^
// [diag.expectedToken] Expected to find ']'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: =
                value2: IntegerLiteral
                  literal: 0
          rightDelimiter: ] <synthetic>
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value: IntegerLiteral
                literal: 0
          rightDelimiter: ] <synthetic>
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_incorrectlyTerminatedGroup_positional_none() {
    // Maybe put in paired_tokens_test.dart.
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a = 0) {}
//      ^
// [diag.expectedToken] Expected to find ']'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: =
                value2: IntegerLiteral
                  literal: 0
          rightDelimiter: ] <synthetic>
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value: IntegerLiteral
                literal: 0
          rightDelimiter: ] <synthetic>
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_missingComma() {
    // https://github.com/dart-lang/sdk/issues/22074
    var parseResult = parseTestCodeWithDiagnostics(r'''
g(a, b, c) {}
h(v1, v2, v) {
  g(v1 == v2 || v1 == v 3, true);
//                      ^
// [diag.expectedToken] Expected to find ','.
}

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: g
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
          RegularFormalParameter
            name: b
          RegularFormalParameter
            name: c
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
    TopLevelFunctionDeclaration
      name: h
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: v1
          RegularFormalParameter
            name: v2
          RegularFormalParameter
            name: v
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            ExpressionStatement
              expression2: ParsedValueArguments
                operand: ParsedUnqualifiedName
                  name: g
                argumentList: ArgumentList
                  leftParenthesis: (
                  arguments2
                    LogicalOr
                      leftOperand: BinaryOperatorInvocation
                        leftOperand: ParsedUnqualifiedName
                          name: v1
                        operator: ==
                        rightOperand: ParsedUnqualifiedName
                          name: v2
                        binaryOperator: equal
                      operator: ||
                      rightOperand: BinaryOperatorInvocation
                        leftOperand: ParsedUnqualifiedName
                          name: v1
                        operator: ==
                        rightOperand: ParsedUnqualifiedName
                          name: v
                        binaryOperator: equal
                    IntegerLiteral
                      literal: 3
                    BooleanLiteral
                      literal: true
                  arguments(v1)
                    BinaryExpression
                      leftOperand: BinaryExpression
                        leftOperand: SimpleIdentifier
                          token: v1
                        operator: ==
                        rightOperand: SimpleIdentifier
                          token: v2
                      operator: ||
                      rightOperand: BinaryExpression
                        leftOperand: SimpleIdentifier
                          token: v1
                        operator: ==
                        rightOperand: SimpleIdentifier
                          token: v
                    IntegerLiteral
                      literal: 3
                    BooleanLiteral
                      literal: true
                  rightParenthesis: )
              expression(v1): MethodInvocation
                methodName: SimpleIdentifier
                  token: g
                argumentList: ArgumentList
                  leftParenthesis: (
                  arguments
                    BinaryExpression
                      leftOperand: BinaryExpression
                        leftOperand: SimpleIdentifier
                          token: v1
                        operator: ==
                        rightOperand: SimpleIdentifier
                          token: v2
                      operator: ||
                      rightOperand: BinaryExpression
                        leftOperand: SimpleIdentifier
                          token: v1
                        operator: ==
                        rightOperand: SimpleIdentifier
                          token: v
                    IntegerLiteral
                      literal: 3
                    BooleanLiteral
                      literal: true
                  rightParenthesis: )
              semicolon: ;
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: g
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: a
          parameter: RegularFormalParameter
            name: b
          parameter: RegularFormalParameter
            name: c
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    FunctionDeclaration
      name: h
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: v1
          parameter: RegularFormalParameter
            name: v2
          parameter: RegularFormalParameter
            name: v
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              ExpressionStatement
                expression: MethodInvocation
                  methodName: SimpleIdentifier
                    token: g
                  argumentList: ArgumentList
                    leftParenthesis: (
                    arguments
                      BinaryExpression
                        leftOperand: BinaryExpression
                          leftOperand: SimpleIdentifier
                            token: v1
                          operator: ==
                          rightOperand: SimpleIdentifier
                            token: v2
                        operator: ||
                        rightOperand: BinaryExpression
                          leftOperand: SimpleIdentifier
                            token: v1
                          operator: ==
                          rightOperand: SimpleIdentifier
                            token: v
                      IntegerLiteral
                        literal: 3
                      BooleanLiteral
                        literal: true
                    rightParenthesis: )
                semicolon: ;
            rightBracket: }
''');
  }

  void test_missingDefault_named_last() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f({a: }) {}
//    ^
// [diag.missingIdentifier] Expected an identifier.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: {
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: :
                value2: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                value(v1): SimpleIdentifier
                  token: <empty> <synthetic>
          rightDelimiter: }
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: {
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: :
              value: SimpleIdentifier
                token: <empty> <synthetic>
          rightDelimiter: }
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_missingDefault_named_notLast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f({a: , b}) {}
//    ^
// [diag.missingIdentifier] Expected an identifier.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: {
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: :
                value2: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                value(v1): SimpleIdentifier
                  token: <empty> <synthetic>
            RegularFormalParameter
              name: b
          rightDelimiter: }
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: {
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: :
              value: SimpleIdentifier
                token: <empty> <synthetic>
          parameter: RegularFormalParameter
            name: b
          rightDelimiter: }
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_missingDefault_positional_last() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a = ]) {}
//     ^
// [diag.missingIdentifier] Expected an identifier.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: =
                value2: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                value(v1): SimpleIdentifier
                  token: <empty> <synthetic>
          rightDelimiter: ]
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value: SimpleIdentifier
                token: <empty> <synthetic>
          rightDelimiter: ]
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_missingDefault_positional_notLast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a = , b]) {}
//     ^
// [diag.missingIdentifier] Expected an identifier.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: =
                value2: ParsedUnqualifiedName
                  name: <empty> <synthetic>
                value(v1): SimpleIdentifier
                  token: <empty> <synthetic>
            RegularFormalParameter
              name: b
          rightDelimiter: ]
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value: SimpleIdentifier
                token: <empty> <synthetic>
          parameter: RegularFormalParameter
            name: b
          rightDelimiter: ]
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_multipleGroups_mixed() {
    // TODO(brianwilkerson): Figure out the best way to recover from this.
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a = 0], {b: 1}) {}
//       ^
// [diag.expectedToken] Expected to find ')'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: =
                value2: IntegerLiteral
                  literal: 0
          rightDelimiter: ]
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value: IntegerLiteral
                literal: 0
          rightDelimiter: ]
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_multipleGroups_mixedAndMultiple() {
    // TODO(brianwilkerson): Figure out the best way to recover from this.
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a = 0], {b: 1}, [c = 2]) {}
//       ^
// [diag.expectedToken] Expected to find ')'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: =
                value2: IntegerLiteral
                  literal: 0
          rightDelimiter: ]
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value: IntegerLiteral
                literal: 0
          rightDelimiter: ]
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_multipleGroups_named() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f({a: 0}, {b: 1}) {}
//      ^
// [diag.expectedToken] Expected to find ')'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: {
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: :
                value2: IntegerLiteral
                  literal: 0
          rightDelimiter: }
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: {
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: :
              value: IntegerLiteral
                literal: 0
          rightDelimiter: }
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_multipleGroups_positional() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f([a = 0], [b = 1]) {}
//       ^
// [diag.expectedToken] Expected to find ')'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        delimitedFormalParameters: DelimitedFormalParameters
          leftDelimiter: [
          formalParameters
            RegularFormalParameter
              name: a
              defaultClause: FormalParameterDefaultClause
                separator: =
                value2: IntegerLiteral
                  literal: 0
          rightDelimiter: ]
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          leftDelimiter: [
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value: IntegerLiteral
                literal: 0
          rightDelimiter: ]
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_namedOutsideGroup() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(a: 0) {}
// ^
// [diag.namedParameterOutsideGroup] Named parameters must be enclosed in curly braces ('{' and '}').

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: :
              value2: IntegerLiteral
                literal: 0
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: :
              value: IntegerLiteral
                literal: 0
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_positionalOutsideGroup() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(a = 0) {}
//  ^
// [diag.namedParameterOutsideGroup] Named parameters must be enclosed in curly braces ('{' and '}').

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value2: IntegerLiteral
                literal: 0
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value: IntegerLiteral
                literal: 0
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }
}

/// Test how well the parser recovers when tokens are missing in a typedef.
@reflectiveTest
class TypedefTest extends ParserDiagnosticsTest {
  void test_missingFunction() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef Predicate = bool <E>(E element);
//                          ^
// [diag.expectedToken] Expected to find 'Function'.

''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: Predicate
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: bool
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: E
            rightBracket: >
        functionKeyword: Function <synthetic>
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: E
              name: element
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: E
            name: element
          rightParenthesis: )
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: Predicate
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: bool
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: E
            rightBracket: >
        functionKeyword: Function <synthetic>
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: E
            name: element
          rightParenthesis: )
      semicolon: ;
''');
  }
}
