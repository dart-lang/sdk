// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../src/dart/resolution/node_text_expectations.dart';
import '../src/diagnostics/parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(StatementParserTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class StatementParserTest extends ParserDiagnosticsTest {
  void test_35177() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  (f)()<int>();
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: CallInvocation
        receiver: CallInvocation
          receiver: ParenthesizedExpression
            leftParenthesis: (
            expression2: ParsedUnqualifiedName
              name: f
            expression(v1): SimpleIdentifier
              token: f
            rightParenthesis: )
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
          rightBracket: >
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      expression(v1): FunctionExpressionInvocation
        function: FunctionExpressionInvocation
          function: ParenthesizedExpression
            leftParenthesis: (
            expression: SimpleIdentifier
              token: f
            rightParenthesis: )
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
          rightBracket: >
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_invalid_typeArg_34850() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
foo Future<List<int>> bar() {}
//  ^^^^^^
// [diag.missingFunctionParameters] Functions must have an explicit list of parameters.
//         ^^^^
// [diag.expectedToken] Expected to find '>'.
//                    ^^^
// [diag.missingFunctionBody] A function body must be provided.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: foo
      name: Future
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: List
        rightBracket: >
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: { <synthetic>
          rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: bar
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      returnType: NamedType
        name: foo
      name: Future
      functionExpression: FunctionExpression
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: List
          rightBracket: >
        formalParameters: FormalParameterList
          leftParenthesis: ( <synthetic>
          rightParenthesis: ) <synthetic>
        body: BlockFunctionBody
          block: Block
            leftBracket: { <synthetic>
            rightBracket: } <synthetic>
    FunctionDeclaration
      name: bar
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

  void test_invalid_typeParamAnnotation() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
main() { C<@Foo T> v; }
//         ^^^^
// [diag.annotationOnTypeArgument] Type arguments can't have annotations because they aren't declarations.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            LocalVariablesDeclarationStatement
              declaration: LocalVariablesDeclaration
                type: NamedType
                  name: C
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: T
                    rightBracket: >
                variables
                  LocalVariable
                    name: v
              semicolon: ;
          statements(v1)
            VariableDeclarationStatement
              variables: VariableDeclarationList
                type: NamedType
                  name: C
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: T
                    rightBracket: >
                variables
                  VariableDeclaration
                    name: v
              semicolon: ;
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: main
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
                  type: NamedType
                    name: C
                    typeArguments: TypeArgumentList
                      leftBracket: <
                      arguments
                        NamedType
                          name: T
                      rightBracket: >
                  variables
                    VariableDeclaration
                      name: v
                semicolon: ;
            rightBracket: }
''');
  }

  void test_invalid_typeParamAnnotation2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
main() { C<@Foo.bar(1) T> v; }
//         ^^^^^^^^^^^
// [diag.annotationOnTypeArgument] Type arguments can't have annotations because they aren't declarations.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            LocalVariablesDeclarationStatement
              declaration: LocalVariablesDeclaration
                type: NamedType
                  name: C
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: T
                    rightBracket: >
                variables
                  LocalVariable
                    name: v
              semicolon: ;
          statements(v1)
            VariableDeclarationStatement
              variables: VariableDeclarationList
                type: NamedType
                  name: C
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: T
                    rightBracket: >
                variables
                  VariableDeclaration
                    name: v
              semicolon: ;
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: main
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
                  type: NamedType
                    name: C
                    typeArguments: TypeArgumentList
                      leftBracket: <
                      arguments
                        NamedType
                          name: T
                      rightBracket: >
                  variables
                    VariableDeclaration
                      name: v
                semicolon: ;
            rightBracket: }
''');
  }

  void test_invalid_typeParamAnnotation3() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
main() {
  C<@Foo.bar(const [], const [1], const{"":r""}, 0xFF + 2, .3, 4.5) T,
//  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.annotationOnTypeArgument] Type arguments can't have annotations because they aren't declarations.
    F Function<G>(int, String, {Bar b}),
    void Function<H>(int i, [String j, K]),
    A<B<C>>,
    W<X<Y<Z>>>
  > v;
}
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            LocalVariablesDeclarationStatement
              declaration: LocalVariablesDeclaration
                type: NamedType
                  name: C
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: T
                      GenericFunctionType
                        returnType: NamedType
                          name: F
                        functionKeyword: Function
                        typeParameters: TypeParameterList
                          leftBracket: <
                          typeParameters
                            TypeParameter
                              name: G
                          rightBracket: >
                        formalParameters: FormalParameterList
                          leftParenthesis: (
                          requiredPositionalFormalParameters
                            RegularFormalParameter
                              type: NamedType
                                name: int
                            RegularFormalParameter
                              type: NamedType
                                name: String
                          delimitedFormalParameters: DelimitedFormalParameters
                            leftDelimiter: {
                            formalParameters
                              RegularFormalParameter
                                type: NamedType
                                  name: Bar
                                name: b
                            rightDelimiter: }
                          rightParenthesis: )
                        formalParameters(v1): FormalParameterList
                          leftParenthesis: (
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: int
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: String
                          leftDelimiter: {
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: Bar
                            name: b
                          rightDelimiter: }
                          rightParenthesis: )
                      GenericFunctionType
                        returnType: NamedType
                          name: void
                        functionKeyword: Function
                        typeParameters: TypeParameterList
                          leftBracket: <
                          typeParameters
                            TypeParameter
                              name: H
                          rightBracket: >
                        formalParameters: FormalParameterList
                          leftParenthesis: (
                          requiredPositionalFormalParameters
                            RegularFormalParameter
                              type: NamedType
                                name: int
                              name: i
                          delimitedFormalParameters: DelimitedFormalParameters
                            leftDelimiter: [
                            formalParameters
                              RegularFormalParameter
                                type: NamedType
                                  name: String
                                name: j
                              RegularFormalParameter
                                type: NamedType
                                  name: K
                            rightDelimiter: ]
                          rightParenthesis: )
                        formalParameters(v1): FormalParameterList
                          leftParenthesis: (
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: int
                            name: i
                          leftDelimiter: [
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: String
                            name: j
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: K
                          rightDelimiter: ]
                          rightParenthesis: )
                      NamedType
                        name: A
                        typeArguments: TypeArgumentList
                          leftBracket: <
                          arguments
                            NamedType
                              name: B
                              typeArguments: TypeArgumentList
                                leftBracket: <
                                arguments
                                  NamedType
                                    name: C
                                rightBracket: >
                          rightBracket: >
                      NamedType
                        name: W
                        typeArguments: TypeArgumentList
                          leftBracket: <
                          arguments
                            NamedType
                              name: X
                              typeArguments: TypeArgumentList
                                leftBracket: <
                                arguments
                                  NamedType
                                    name: Y
                                    typeArguments: TypeArgumentList
                                      leftBracket: <
                                      arguments
                                        NamedType
                                          name: Z
                                      rightBracket: >
                                rightBracket: >
                          rightBracket: >
                    rightBracket: >
                variables
                  LocalVariable
                    name: v
              semicolon: ;
          statements(v1)
            VariableDeclarationStatement
              variables: VariableDeclarationList
                type: NamedType
                  name: C
                  typeArguments: TypeArgumentList
                    leftBracket: <
                    arguments
                      NamedType
                        name: T
                      GenericFunctionType
                        returnType: NamedType
                          name: F
                        functionKeyword: Function
                        typeParameters: TypeParameterList
                          leftBracket: <
                          typeParameters
                            TypeParameter
                              name: G
                          rightBracket: >
                        formalParameters: FormalParameterList
                          leftParenthesis: (
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: int
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: String
                          leftDelimiter: {
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: Bar
                            name: b
                          rightDelimiter: }
                          rightParenthesis: )
                      GenericFunctionType
                        returnType: NamedType
                          name: void
                        functionKeyword: Function
                        typeParameters: TypeParameterList
                          leftBracket: <
                          typeParameters
                            TypeParameter
                              name: H
                          rightBracket: >
                        formalParameters: FormalParameterList
                          leftParenthesis: (
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: int
                            name: i
                          leftDelimiter: [
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: String
                            name: j
                          parameter: RegularFormalParameter
                            type: NamedType
                              name: K
                          rightDelimiter: ]
                          rightParenthesis: )
                      NamedType
                        name: A
                        typeArguments: TypeArgumentList
                          leftBracket: <
                          arguments
                            NamedType
                              name: B
                              typeArguments: TypeArgumentList
                                leftBracket: <
                                arguments
                                  NamedType
                                    name: C
                                rightBracket: >
                          rightBracket: >
                      NamedType
                        name: W
                        typeArguments: TypeArgumentList
                          leftBracket: <
                          arguments
                            NamedType
                              name: X
                              typeArguments: TypeArgumentList
                                leftBracket: <
                                arguments
                                  NamedType
                                    name: Y
                                    typeArguments: TypeArgumentList
                                      leftBracket: <
                                      arguments
                                        NamedType
                                          name: Z
                                      rightBracket: >
                                rightBracket: >
                          rightBracket: >
                    rightBracket: >
                variables
                  VariableDeclaration
                    name: v
              semicolon: ;
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: main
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
                  type: NamedType
                    name: C
                    typeArguments: TypeArgumentList
                      leftBracket: <
                      arguments
                        NamedType
                          name: T
                        GenericFunctionType
                          returnType: NamedType
                            name: F
                          functionKeyword: Function
                          typeParameters: TypeParameterList
                            leftBracket: <
                            typeParameters
                              TypeParameter
                                name: G
                            rightBracket: >
                          formalParameters: FormalParameterList
                            leftParenthesis: (
                            parameter: RegularFormalParameter
                              type: NamedType
                                name: int
                            parameter: RegularFormalParameter
                              type: NamedType
                                name: String
                            leftDelimiter: {
                            parameter: RegularFormalParameter
                              type: NamedType
                                name: Bar
                              name: b
                            rightDelimiter: }
                            rightParenthesis: )
                        GenericFunctionType
                          returnType: NamedType
                            name: void
                          functionKeyword: Function
                          typeParameters: TypeParameterList
                            leftBracket: <
                            typeParameters
                              TypeParameter
                                name: H
                            rightBracket: >
                          formalParameters: FormalParameterList
                            leftParenthesis: (
                            parameter: RegularFormalParameter
                              type: NamedType
                                name: int
                              name: i
                            leftDelimiter: [
                            parameter: RegularFormalParameter
                              type: NamedType
                                name: String
                              name: j
                            parameter: RegularFormalParameter
                              type: NamedType
                                name: K
                            rightDelimiter: ]
                            rightParenthesis: )
                        NamedType
                          name: A
                          typeArguments: TypeArgumentList
                            leftBracket: <
                            arguments
                              NamedType
                                name: B
                                typeArguments: TypeArgumentList
                                  leftBracket: <
                                  arguments
                                    NamedType
                                      name: C
                                  rightBracket: >
                            rightBracket: >
                        NamedType
                          name: W
                          typeArguments: TypeArgumentList
                            leftBracket: <
                            arguments
                              NamedType
                                name: X
                                typeArguments: TypeArgumentList
                                  leftBracket: <
                                  arguments
                                    NamedType
                                      name: Y
                                      typeArguments: TypeArgumentList
                                        leftBracket: <
                                        arguments
                                          NamedType
                                            name: Z
                                        rightBracket: >
                                  rightBracket: >
                            rightBracket: >
                      rightBracket: >
                  variables
                    VariableDeclaration
                      name: v
                semicolon: ;
            rightBracket: }
''');
  }

  void test_parseAssertStatement() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  assert(x);
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    AssertStatement
      assertKeyword: assert
      leftParenthesis: (
      condition2: ParsedUnqualifiedName
        name: x
      condition(v1): SimpleIdentifier
        token: x
      rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseAssertStatement_messageLowPrecedence() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  assert(x, throw "foo");
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    AssertStatement
      assertKeyword: assert
      leftParenthesis: (
      condition2: ParsedUnqualifiedName
        name: x
      condition(v1): SimpleIdentifier
        token: x
      comma: ,
      message2: ThrowExpression
        throwKeyword: throw
        expression2: SimpleStringLiteral
          literal: "foo"
      rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseAssertStatement_messageString() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  assert(x, "foo");
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    AssertStatement
      assertKeyword: assert
      leftParenthesis: (
      condition2: ParsedUnqualifiedName
        name: x
      condition(v1): SimpleIdentifier
        token: x
      comma: ,
      message2: SimpleStringLiteral
        literal: "foo"
      rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseAssertStatement_trailingComma_message() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  assert(x, "m");
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    AssertStatement
      assertKeyword: assert
      leftParenthesis: (
      condition2: ParsedUnqualifiedName
        name: x
      condition(v1): SimpleIdentifier
        token: x
      comma: ,
      message2: SimpleStringLiteral
        literal: "m"
      rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseAssertStatement_trailingComma_noMessage() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  assert(x);
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    AssertStatement
      assertKeyword: assert
      leftParenthesis: (
      condition2: ParsedUnqualifiedName
        name: x
      condition(v1): SimpleIdentifier
        token: x
      rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseBlock_empty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    Block
      leftBracket: {
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseBlock_nonEmpty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  {
    ;
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    Block
      leftBracket: {
      statements2
        EmptyStatement
          semicolon: ;
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseBreakStatement_label() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  foo:
  while (true) {
    break foo;
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LabeledStatement
      labels
        Label
          name: foo
          colon: :
      statement2: WhileStatement
        whileKeyword: while
        leftParenthesis: (
        condition2: BooleanLiteral
          literal: true
        rightParenthesis: )
        body2: Block
          leftBracket: {
          statements2
            BreakStatement
              breakKeyword: break
              label: LabelReference
                name: foo
              semicolon: ;
          rightBracket: }
  rightBracket: }
''');
  }

  void test_parseBreakStatement_noLabel() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  while (true) {
    break;
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    WhileStatement
      whileKeyword: while
      leftParenthesis: (
      condition2: BooleanLiteral
        literal: true
      rightParenthesis: )
      body2: Block
        leftBracket: {
        statements2
          BreakStatement
            breakKeyword: break
            semicolon: ;
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseContinueStatement_label() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  foo:
  while (true) {
    continue foo;
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LabeledStatement
      labels
        Label
          name: foo
          colon: :
      statement2: WhileStatement
        whileKeyword: while
        leftParenthesis: (
        condition2: BooleanLiteral
          literal: true
        rightParenthesis: )
        body2: Block
          leftBracket: {
          statements2
            ContinueStatement
              continueKeyword: continue
              label: LabelReference
                name: foo
              semicolon: ;
          rightBracket: }
  rightBracket: }
''');
  }

  void test_parseContinueStatement_noLabel() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  while (true) {
    continue;
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    WhileStatement
      whileKeyword: while
      leftParenthesis: (
      condition2: BooleanLiteral
        literal: true
      rightParenthesis: )
      body2: Block
        leftBracket: {
        statements2
          ContinueStatement
            continueKeyword: continue
            semicolon: ;
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseDoStatement() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  do {} while (x);
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    DoStatement
      doKeyword: do
      body2: Block
        leftBracket: {
        rightBracket: }
      whileKeyword: while
      leftParenthesis: (
      condition2: ParsedUnqualifiedName
        name: x
      condition(v1): SimpleIdentifier
        token: x
      rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseElseAlone() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
main() { else return 0; } 
//     ^
// [diag.expectedToken] Expected to find ';'.
//       ^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.unexpectedToken] Unexpected text ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            ExpressionStatement
              expression2: ParsedUnqualifiedName
                name: <empty> <synthetic>
              expression(v1): SimpleIdentifier
                token: <empty> <synthetic>
              semicolon: ; <synthetic>
            ReturnStatement
              returnKeyword: return
              expression2: IntegerLiteral
                literal: 0
              semicolon: ;
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: main
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              ExpressionStatement
                expression: SimpleIdentifier
                  token: <empty> <synthetic>
                semicolon: ; <synthetic>
              ReturnStatement
                returnKeyword: return
                expression: IntegerLiteral
                  literal: 0
                semicolon: ;
            rightBracket: }
''');
  }

  void test_parseEmptyStatement() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  ;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    EmptyStatement
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseForStatement_each_await() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() async {
  $code
//^^^^^
// [diag.expectedToken] Expected to find ';'.
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: ParsedUnqualifiedName
        name: $code
      expression(v1): SimpleIdentifier
        token: $code
      semicolon: ; <synthetic>
  rightBracket: }
''');
  }

  void test_parseForStatement_each_await2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() async {
  await for (element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      awaitKeyword: await
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithIdentifier
        target: UnqualifiedNameAssignmentTarget
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
        identifier: SimpleIdentifier
          token: element
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_finalExternal() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (final external in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          keyword: final
          name: external
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_finalRequired() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (final required in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          keyword: final
          name: required
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_genericFunctionType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (void Function<T>(T) element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          type: GenericFunctionType
            returnType: NamedType
              name: void
            functionKeyword: Function
            typeParameters: TypeParameterList
              leftBracket: <
              typeParameters
                TypeParameter
                  name: T
              rightBracket: >
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  type: NamedType
                    name: T
              rightParenthesis: )
            formalParameters(v1): FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                type: NamedType
                  name: T
              rightParenthesis: )
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_genericFunctionType2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (void Function<T>(T) element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          type: GenericFunctionType
            returnType: NamedType
              name: void
            functionKeyword: Function
            typeParameters: TypeParameterList
              leftBracket: <
              typeParameters
                TypeParameter
                  name: T
              rightBracket: >
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  type: NamedType
                    name: T
              rightParenthesis: )
            formalParameters(v1): FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                type: NamedType
                  name: T
              rightParenthesis: )
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_identifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithIdentifier
        target: UnqualifiedNameAssignmentTarget
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
        identifier: SimpleIdentifier
          token: element
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_identifier2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithIdentifier
        target: UnqualifiedNameAssignmentTarget
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
        identifier: SimpleIdentifier
          token: element
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_noType_metadata() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (@A var element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          metadata
            Annotation
              atSign: @
              expression: ParsedUnqualifiedName
                name: A
              name: SimpleIdentifier
                token: A
          keyword: var
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_noType_metadata2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (@A var element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          metadata
            Annotation
              atSign: @
              expression: ParsedUnqualifiedName
                name: A
              name: SimpleIdentifier
                token: A
          keyword: var
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_type() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (A element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          type: NamedType
            name: A
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_type2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (A element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          type: NamedType
            name: A
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          keyword: var
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_each_var2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var element in list) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForEachPartsWithDeclaration
        loopVariable: DeclaredIdentifier
          keyword: var
          name: element
        inKeyword: in
        iterable2: ParsedUnqualifiedName
          name: list
        iterable(v1): SimpleIdentifier
          token: list
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_c() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (; i < count;) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithExpression
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_c2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (; i < count;) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithExpression
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_cu() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (; i < count; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithExpression
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_cu2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (; i < count; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithExpression
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_ecu() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (i--; i < count; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithExpression
        initialization2: IncrementOrDecrementExpression
          target: UnqualifiedNameAssignmentTarget
            name: i
          operator: --
          operation: decrement
          position: postfix
        initialization(v1): PostfixExpression
          operand: SimpleIdentifier
            token: i
          operator: --
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_ecu2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (i--; i < count; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithExpression
        initialization2: IncrementOrDecrementExpression
          target: UnqualifiedNameAssignmentTarget
            name: i
          operator: --
          operation: decrement
          position: postfix
        initialization(v1): PostfixExpression
          operand: SimpleIdentifier
            token: i
          operator: --
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_i() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var i = 0; ;) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        rightSeparator: ;
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_i2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var i = 0; ;) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        rightSeparator: ;
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_i_withMetadata() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (@A var i = 0; ;) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          metadata
            Annotation
              atSign: @
              expression: ParsedUnqualifiedName
                name: A
              name: SimpleIdentifier
                token: A
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          metadata
            Annotation
              atSign: @
              name: SimpleIdentifier
                token: A
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        rightSeparator: ;
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_i_withMetadata2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (@A var i = 0; ;) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          metadata
            Annotation
              atSign: @
              expression: ParsedUnqualifiedName
                name: A
              name: SimpleIdentifier
                token: A
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          metadata
            Annotation
              atSign: @
              name: SimpleIdentifier
                token: A
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        rightSeparator: ;
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_ic() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var i = 0; i < count;) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_ic2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var i = 0; i < count;) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_icu() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var i = 0; i < count; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_icu2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var i = 0; i < count; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: count
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: count
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_iicuu() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (int i = 0, j = count; i < j; i++, j--) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          type: NamedType
            name: int
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
            LocalVariable
              name: j
              equals: =
              initializer: ParsedUnqualifiedName
                name: count
        variables(v1): VariableDeclarationList
          type: NamedType
            name: int
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
            VariableDeclaration
              name: j
              equals: =
              initializer: SimpleIdentifier
                token: count
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: j
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: j
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: j
            operator: --
            operation: decrement
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
          PostfixExpression
            operand: SimpleIdentifier
              token: j
            operator: --
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_iicuu2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (int i = 0, j = count; i < j; i++, j--) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          type: NamedType
            name: int
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
            LocalVariable
              name: j
              equals: =
              initializer: ParsedUnqualifiedName
                name: count
        variables(v1): VariableDeclarationList
          type: NamedType
            name: int
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
            VariableDeclaration
              name: j
              equals: =
              initializer: SimpleIdentifier
                token: count
        leftSeparator: ;
        condition2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: i
          operator: <
          rightOperand: ParsedUnqualifiedName
            name: j
          binaryOperator: lessThan
        condition(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: i
          operator: <
          rightOperand: SimpleIdentifier
            token: j
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: j
            operator: --
            operation: decrement
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
          PostfixExpression
            operand: SimpleIdentifier
              token: j
            operator: --
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_iu() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var i = 0; ; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_iu2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (var i = 0; ; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithDeclarations
        variables2: LocalVariablesDeclaration
          constFinalOrVarKeyword: var
          variables
            LocalVariable
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        variables(v1): VariableDeclarationList
          keyword: var
          variables
            VariableDeclaration
              name: i
              equals: =
              initializer: IntegerLiteral
                literal: 0
        leftSeparator: ;
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_u() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (; ; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithExpression
        leftSeparator: ;
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseForStatement_loop_u2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  for (; ; i++) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ForStatement
      forKeyword: for
      leftParenthesis: (
      forLoopParts: ForPartsWithExpression
        leftSeparator: ;
        rightSeparator: ;
        updaters2
          IncrementOrDecrementExpression
            target: UnqualifiedNameAssignmentTarget
              name: i
            operator: ++
            operation: increment
            position: postfix
        updaters(v1)
          PostfixExpression
            operand: SimpleIdentifier
              token: i
            operator: ++
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseFunctionDeclarationStatement() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  void f(int p) => p * 2;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            type: NamedType
              name: int
            name: p
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: p
          operator: *
          rightOperand: IntegerLiteral
            literal: 2
          binaryOperator: multiply
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: p
          operator: *
          rightOperand: IntegerLiteral
            literal: 2
        semicolon: ;
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        returnType: NamedType
          name: void
        name: f
        functionExpression: FunctionExpression
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
              name: p
            rightParenthesis: )
          body: ExpressionFunctionBody
            functionDefinition: =>
            expression: BinaryExpression
              leftOperand: SimpleIdentifier
                token: p
              operator: *
              rightOperand: IntegerLiteral
                literal: 2
            semicolon: ;
  rightBracket: }
''');
  }

  void test_parseFunctionDeclarationStatement_typeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  E f<E>(E p) => p * 2;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      returnType: NamedType
        name: E
      name: f
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: E
        rightBracket: >
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            type: NamedType
              name: E
            name: p
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: p
          operator: *
          rightOperand: IntegerLiteral
            literal: 2
          binaryOperator: multiply
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: p
          operator: *
          rightOperand: IntegerLiteral
            literal: 2
        semicolon: ;
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        returnType: NamedType
          name: E
        name: f
        functionExpression: FunctionExpression
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: E
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: E
              name: p
            rightParenthesis: )
          body: ExpressionFunctionBody
            functionDefinition: =>
            expression: BinaryExpression
              leftOperand: SimpleIdentifier
                token: p
              operator: *
              rightOperand: IntegerLiteral
                literal: 2
            semicolon: ;
  rightBracket: }
''');
  }

  void test_parseFunctionDeclarationStatement_typeParameters_noReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  f<E>(E p) => p * 2;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      name: f
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: E
        rightBracket: >
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            type: NamedType
              name: E
            name: p
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: BinaryOperatorInvocation
          leftOperand: ParsedUnqualifiedName
            name: p
          operator: *
          rightOperand: IntegerLiteral
            literal: 2
          binaryOperator: multiply
        expression(v1): BinaryExpression
          leftOperand: SimpleIdentifier
            token: p
          operator: *
          rightOperand: IntegerLiteral
            literal: 2
        semicolon: ;
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        name: f
        functionExpression: FunctionExpression
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: E
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: E
              name: p
            rightParenthesis: )
          body: ExpressionFunctionBody
            functionDefinition: =>
            expression: BinaryExpression
              leftOperand: SimpleIdentifier
                token: p
              operator: *
              rightOperand: IntegerLiteral
                literal: 2
            semicolon: ;
  rightBracket: }
''');
  }

  void test_parseIfStatement_else_block() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  if (x) {
  } else {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    IfStatement
      ifKeyword: if
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: x
      expression(v1): SimpleIdentifier
        token: x
      rightParenthesis: )
      thenStatement2: Block
        leftBracket: {
        rightBracket: }
      elseKeyword: else
      elseStatement2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseIfStatement_else_emptyStatements() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  if (true)
    ;
  else
    ;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    IfStatement
      ifKeyword: if
      leftParenthesis: (
      expression2: BooleanLiteral
        literal: true
      rightParenthesis: )
      thenStatement2: EmptyStatement
        semicolon: ;
      elseKeyword: else
      elseStatement2: EmptyStatement
        semicolon: ;
  rightBracket: }
''');
  }

  void test_parseIfStatement_else_statement() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  if (x)
    f(x);
  else
    f(y);
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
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
      elseKeyword: else
      elseStatement2: ExpressionStatement
        expression2: ParsedValueArguments
          operand: ParsedUnqualifiedName
            name: f
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              ParsedUnqualifiedName
                name: y
            arguments(v1)
              SimpleIdentifier
                token: y
            rightParenthesis: )
        expression(v1): MethodInvocation
          methodName: SimpleIdentifier
            token: f
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              SimpleIdentifier
                token: y
            rightParenthesis: )
        semicolon: ;
  rightBracket: }
''');
  }

  void test_parseIfStatement_noElse_block() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  if (x) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    IfStatement
      ifKeyword: if
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: x
      expression(v1): SimpleIdentifier
        token: x
      rightParenthesis: )
      thenStatement2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseIfStatement_noElse_statement() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  if (x) f(x);
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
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
  rightBracket: }
''');
  }

  void test_parseLocalVariable_external() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  external int i;
//^^^^^^^^
// [diag.extraneousModifier] Can't have modifier 'external' here.
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: NamedType
          name: int
        variables
          LocalVariable
            name: i
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: NamedType
          name: int
        variables
          VariableDeclaration
            name: i
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_const_list_empty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  const [];
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: ListLiteral
        constKeyword: const
        leftBracket: [
        rightBracket: ]
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_const_list_nonEmpty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  const [1, 2];
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: ListLiteral
        constKeyword: const
        leftBracket: [
        elements2
          IntegerLiteral
            literal: 1
          IntegerLiteral
            literal: 2
        rightBracket: ]
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_const_map_empty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  const {};
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: SetOrMapLiteral
        constKeyword: const
        leftBracket: {
        rightBracket: }
        isMap: false
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_const_map_nonEmpty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  const {'a': 1};
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: SetOrMapLiteral
        constKeyword: const
        leftBracket: {
        elements2
          MapLiteralEntry
            key2: SimpleStringLiteral
              literal: 'a'
            separator: :
            value2: IntegerLiteral
              literal: 1
        rightBracket: }
        isMap: false
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_const_object() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  const A();
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: TypeQualifiedConstructorInvocation
        keyword: const
        constructorReference: ConstructorReference2
          qualifier: ConstructorQualifier
            name: A
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      expression(v1): InstanceCreationExpression
        keyword: const
        constructorName: ConstructorName
          type: NamedType
            name: A
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_const_object_named_typeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  const A<B>.c();
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: TypeQualifiedConstructorInvocation
        keyword: const
        constructorReference: ConstructorReference2
          qualifier: ConstructorQualifier
            name: A
            typeArguments: TypeArgumentList
              leftBracket: <
              arguments
                NamedType
                  name: B
              rightBracket: >
          selector: ConstructorSelector
            period: .
            name2: c
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      expression(v1): InstanceCreationExpression
        keyword: const
        constructorName: ConstructorName
          type: NamedType
            name: A
            typeArguments: TypeArgumentList
              leftBracket: <
              arguments
                NamedType
                  name: B
              rightBracket: >
          period: .
          name: SimpleIdentifier
            token: c
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_const_object_named_typeParameters_34403() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  const A<B>.c<C>();
//           ^
// [diag.constructorWithTypeArguments] A constructor invocation can't have type arguments after the constructor name.
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: TypeQualifiedConstructorInvocation
        keyword: const
        constructorReference: ConstructorReference2
          qualifier: ConstructorQualifier
            name: A
            typeArguments: TypeArgumentList
              leftBracket: <
              arguments
                NamedType
                  name: B
              rightBracket: >
          selector: ConstructorSelector
            period: .
            name2: c
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: C
          rightBracket: >
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      expression(v1): InstanceCreationExpression
        keyword: const
        constructorName: ConstructorName
          type: NamedType
            name: A
            typeArguments: TypeArgumentList
              leftBracket: <
              arguments
                NamedType
                  name: B
              rightBracket: >
          period: .
          name: SimpleIdentifier
            token: c
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: C
          rightBracket: >
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_constructorInvocation() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  new C().m();
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: ParsedValueArguments
        operand: ParsedNameAccess
          operand: TypeQualifiedConstructorInvocation
            keyword: new
            constructorReference: ConstructorReference2
              qualifier: ConstructorQualifier
                name: C
            argumentList: ArgumentList
              leftParenthesis: (
              rightParenthesis: )
          operator: .
          name: m
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      expression(v1): MethodInvocation
        target: InstanceCreationExpression
          keyword: new
          constructorName: ConstructorName
            type: NamedType
              name: C
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
        operator: .
        methodName: SimpleIdentifier
          token: m
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_false() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  false;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: BooleanLiteral
        literal: false
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_functionDeclaration() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  f() {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        name: f
        functionExpression: FunctionExpression
          formalParameters: FormalParameterList
            leftParenthesis: (
            rightParenthesis: )
          body: BlockFunctionBody
            block: Block
              leftBracket: {
              rightBracket: }
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_functionDeclaration_arguments() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  f(void Function() g) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            type: GenericFunctionType
              returnType: NamedType
                name: void
              functionKeyword: Function
              formalParameters: FormalParameterList
                leftParenthesis: (
                rightParenthesis: )
            name: g
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        name: f
        functionExpression: FunctionExpression
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: GenericFunctionType
                returnType: NamedType
                  name: void
                functionKeyword: Function
                formalParameters: FormalParameterList
                  leftParenthesis: (
                  rightParenthesis: )
              name: g
            rightParenthesis: )
          body: BlockFunctionBody
            block: Block
              leftBracket: {
              rightBracket: }
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_functionExpressionIndex() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  () {}[0] = null;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: DirectAssignment
        target: ReceiverIndexAssignmentTarget
          receiver: FunctionExpression
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
          leftBracket: [
          index: IntegerLiteral
            literal: 0
          rightBracket: ]
        operator: =
        value: NullLiteral
          literal: null
      expression(v1): AssignmentExpression
        leftHandSide: IndexExpression
          target: FunctionExpression
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
          leftBracket: [
          index: IntegerLiteral
            literal: 0
          rightBracket: ]
        operator: =
        rightHandSide: NullLiteral
          literal: null
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_functionInvocation() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  f();
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: ParsedValueArguments
        operand: ParsedUnqualifiedName
          name: f
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      expression(v1): MethodInvocation
        methodName: SimpleIdentifier
          token: f
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_invokeFunctionExpression() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  (a) {
    return a + a;
  }(3);
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: CallInvocation
        receiver: FunctionExpression
          formalParameters: FormalParameterList
            leftParenthesis: (
            requiredPositionalFormalParameters
              RegularFormalParameter
                name: a
            rightParenthesis: )
          formalParameters(v1): FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              name: a
            rightParenthesis: )
          body: BlockFunctionBody
            block: Block
              leftBracket: {
              statements2
                ReturnStatement
                  returnKeyword: return
                  expression2: BinaryOperatorInvocation
                    leftOperand: ParsedUnqualifiedName
                      name: a
                    operator: +
                    rightOperand: ParsedUnqualifiedName
                      name: a
                    binaryOperator: add
                  expression(v1): BinaryExpression
                    leftOperand: SimpleIdentifier
                      token: a
                    operator: +
                    rightOperand: SimpleIdentifier
                      token: a
                  semicolon: ;
              rightBracket: }
        argumentList: ArgumentList
          leftParenthesis: (
          arguments2
            IntegerLiteral
              literal: 3
          rightParenthesis: )
      expression(v1): FunctionExpressionInvocation
        function: FunctionExpression
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              name: a
            rightParenthesis: )
          body: BlockFunctionBody
            block: Block
              leftBracket: {
              statements
                ReturnStatement
                  returnKeyword: return
                  expression: BinaryExpression
                    leftOperand: SimpleIdentifier
                      token: a
                    operator: +
                    rightOperand: SimpleIdentifier
                      token: a
                  semicolon: ;
              rightBracket: }
        argumentList: ArgumentList
          leftParenthesis: (
          arguments
            IntegerLiteral
              literal: 3
          rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_localFunction_gftReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  int Function(int) f(String s) => null;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      returnType: GenericFunctionType
        returnType: NamedType
          name: int
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: int
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: int
          rightParenthesis: )
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            type: NamedType
              name: String
            name: s
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: NullLiteral
          literal: null
        semicolon: ;
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        returnType: GenericFunctionType
          returnType: NamedType
            name: int
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        name: f
        functionExpression: FunctionExpression
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: String
              name: s
            rightParenthesis: )
          body: ExpressionFunctionBody
            functionDefinition: =>
            expression: NullLiteral
              literal: null
            semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_null() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  null;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: NullLiteral
        literal: null
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_startingWithBuiltInIdentifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  library.getName();
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: ParsedValueArguments
        operand: ParsedNameAccess
          operand: ParsedUnqualifiedName
            name: library
          operator: .
          name: getName
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      expression(v1): MethodInvocation
        target: SimpleIdentifier
          token: library
        operator: .
        methodName: SimpleIdentifier
          token: getName
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_true() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  true;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: BooleanLiteral
        literal: true
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_typeCast() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  double.nan as num;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: AsExpression
        expression2: ParsedNameAccess
          operand: ParsedUnqualifiedName
            name: double
          operator: .
          name: nan
        expression(v1): PrefixedIdentifier
          prefix: SimpleIdentifier
            token: double
          period: .
          identifier: SimpleIdentifier
            token: nan
        asOperator: as
        type: NamedType
          name: num
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_variableDeclaration_final_namedFunction() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  final int Function = 0;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        constFinalOrVarKeyword: final
        type: NamedType
          name: int
        variables
          LocalVariable
            name: Function
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        keyword: final
        type: NamedType
          name: int
        variables
          VariableDeclaration
            name: Function
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_variableDeclaration_gftType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  int Function(int) v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: GenericFunctionType
          returnType: NamedType
            name: int
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            requiredPositionalFormalParameters
              RegularFormalParameter
                type: NamedType
                  name: int
            rightParenthesis: )
          formalParameters(v1): FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: GenericFunctionType
          returnType: NamedType
            name: int
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void
  test_parseNonLabeledStatement_variableDeclaration_gftType_functionReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  Function Function(int x1, {Function x}) Function<B extends core.int>(int x) v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: GenericFunctionType
          returnType: GenericFunctionType
            returnType: NamedType
              name: Function
            functionKeyword: Function
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  type: NamedType
                    name: int
                  name: x1
              delimitedFormalParameters: DelimitedFormalParameters
                leftDelimiter: {
                formalParameters
                  RegularFormalParameter
                    type: NamedType
                      name: Function
                    name: x
                rightDelimiter: }
              rightParenthesis: )
            formalParameters(v1): FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                type: NamedType
                  name: int
                name: x1
              leftDelimiter: {
              parameter: RegularFormalParameter
                type: NamedType
                  name: Function
                name: x
              rightDelimiter: }
              rightParenthesis: )
          functionKeyword: Function
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: B
                extendsKeyword: extends
                bound: NamedType
                  importPrefix: ImportPrefixReference
                    name: core
                    period: .
                  name: int
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            requiredPositionalFormalParameters
              RegularFormalParameter
                type: NamedType
                  name: int
                name: x
            rightParenthesis: )
          formalParameters(v1): FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
              name: x
            rightParenthesis: )
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: GenericFunctionType
          returnType: GenericFunctionType
            returnType: NamedType
              name: Function
            functionKeyword: Function
            formalParameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                type: NamedType
                  name: int
                name: x1
              leftDelimiter: {
              parameter: RegularFormalParameter
                type: NamedType
                  name: Function
                name: x
              rightDelimiter: }
              rightParenthesis: )
          functionKeyword: Function
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: B
                extendsKeyword: extends
                bound: NamedType
                  importPrefix: ImportPrefixReference
                    name: core
                    period: .
                  name: int
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
              name: x
            rightParenthesis: )
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void
  test_parseNonLabeledStatement_variableDeclaration_gftType_gftReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  Function(int) Function(int) v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: GenericFunctionType
          returnType: GenericFunctionType
            functionKeyword: Function
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  type: NamedType
                    name: int
              rightParenthesis: )
            formalParameters(v1): FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                type: NamedType
                  name: int
              rightParenthesis: )
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            requiredPositionalFormalParameters
              RegularFormalParameter
                type: NamedType
                  name: int
            rightParenthesis: )
          formalParameters(v1): FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: GenericFunctionType
          returnType: GenericFunctionType
            functionKeyword: Function
            formalParameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                type: NamedType
                  name: int
              rightParenthesis: )
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void
  test_parseNonLabeledStatement_variableDeclaration_gftType_gftReturnType2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  int Function(int) Function(int) v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: GenericFunctionType
          returnType: GenericFunctionType
            returnType: NamedType
              name: int
            functionKeyword: Function
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  type: NamedType
                    name: int
              rightParenthesis: )
            formalParameters(v1): FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                type: NamedType
                  name: int
              rightParenthesis: )
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            requiredPositionalFormalParameters
              RegularFormalParameter
                type: NamedType
                  name: int
            rightParenthesis: )
          formalParameters(v1): FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: GenericFunctionType
          returnType: GenericFunctionType
            returnType: NamedType
              name: int
            functionKeyword: Function
            formalParameters: FormalParameterList
              leftParenthesis: (
              parameter: RegularFormalParameter
                type: NamedType
                  name: int
              rightParenthesis: )
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void
  test_parseNonLabeledStatement_variableDeclaration_gftType_noReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  Function(int) v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: GenericFunctionType
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            requiredPositionalFormalParameters
              RegularFormalParameter
                type: NamedType
                  name: int
            rightParenthesis: )
          formalParameters(v1): FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: GenericFunctionType
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: int
            rightParenthesis: )
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_variableDeclaration_gftType_returnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  int Function<T>() v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: GenericFunctionType
          returnType: NamedType
            name: int
          functionKeyword: Function
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: T
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            rightParenthesis: )
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: GenericFunctionType
          returnType: NamedType
            name: int
          functionKeyword: Function
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: T
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            rightParenthesis: )
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void
  test_parseNonLabeledStatement_variableDeclaration_gftType_voidReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  void Function() v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: GenericFunctionType
          returnType: NamedType
            name: void
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            rightParenthesis: )
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: GenericFunctionType
          returnType: NamedType
            name: void
          functionKeyword: Function
          formalParameters: FormalParameterList
            leftParenthesis: (
            rightParenthesis: )
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_variableDeclaration_typeParam() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  C<T> v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: NamedType
          name: C
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: T
            rightBracket: >
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: NamedType
          name: C
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: T
            rightBracket: >
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_variableDeclaration_typeParam2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  C<T /* ignored comment */> v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: NamedType
          name: C
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: T
            rightBracket: >
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: NamedType
          name: C
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: T
            rightBracket: >
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseNonLabeledStatement_variableDeclaration_typeParam3() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  C<T Function(String s)> v;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: NamedType
          name: C
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              GenericFunctionType
                returnType: NamedType
                  name: T
                functionKeyword: Function
                formalParameters: FormalParameterList
                  leftParenthesis: (
                  requiredPositionalFormalParameters
                    RegularFormalParameter
                      type: NamedType
                        name: String
                      name: s
                  rightParenthesis: )
                formalParameters(v1): FormalParameterList
                  leftParenthesis: (
                  parameter: RegularFormalParameter
                    type: NamedType
                      name: String
                    name: s
                  rightParenthesis: )
            rightBracket: >
        variables
          LocalVariable
            name: v
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: NamedType
          name: C
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              GenericFunctionType
                returnType: NamedType
                  name: T
                functionKeyword: Function
                formalParameters: FormalParameterList
                  leftParenthesis: (
                  parameter: RegularFormalParameter
                    type: NamedType
                      name: String
                    name: s
                  rightParenthesis: )
            rightBracket: >
        variables
          VariableDeclaration
            name: v
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseStatement_emptyTypeArgumentList() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  C<> c;
//  ^
// [diag.expectedTypeName] Expected a type name.
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: NamedType
          name: C
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: <empty> <synthetic>
            rightBracket: >
        variables
          LocalVariable
            name: c
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: NamedType
          name: C
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: <empty> <synthetic>
            rightBracket: >
        variables
          VariableDeclaration
            name: c
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseStatement_function_gftReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  void Function<A>(core.List<core.int> x) m() => null;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      returnType: GenericFunctionType
        returnType: NamedType
          name: void
        functionKeyword: Function
        typeParameters: TypeParameterList
          leftBracket: <
          typeParameters
            TypeParameter
              name: A
          rightBracket: >
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                importPrefix: ImportPrefixReference
                  name: core
                  period: .
                name: List
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      importPrefix: ImportPrefixReference
                        name: core
                        period: .
                      name: int
                  rightBracket: >
              name: x
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              importPrefix: ImportPrefixReference
                name: core
                period: .
              name: List
              typeArguments: TypeArgumentList
                leftBracket: <
                arguments
                  NamedType
                    importPrefix: ImportPrefixReference
                      name: core
                      period: .
                    name: int
                rightBracket: >
            name: x
          rightParenthesis: )
      name: m
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: NullLiteral
          literal: null
        semicolon: ;
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        returnType: GenericFunctionType
          returnType: NamedType
            name: void
          functionKeyword: Function
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: A
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                importPrefix: ImportPrefixReference
                  name: core
                  period: .
                name: List
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      importPrefix: ImportPrefixReference
                        name: core
                        period: .
                      name: int
                  rightBracket: >
              name: x
            rightParenthesis: )
        name: m
        functionExpression: FunctionExpression
          formalParameters: FormalParameterList
            leftParenthesis: (
            rightParenthesis: )
          body: ExpressionFunctionBody
            functionDefinition: =>
            expression: NullLiteral
              literal: null
            semicolon: ;
  rightBracket: }
''');
  }

  void test_parseStatement_functionDeclaration_noReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  true;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ExpressionStatement
      expression2: BooleanLiteral
        literal: true
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseStatement_functionDeclaration_noReturnType_typeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  f<E>(a, b) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      name: f
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: E
        rightBracket: >
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        name: f
        functionExpression: FunctionExpression
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: E
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              name: a
            parameter: RegularFormalParameter
              name: b
            rightParenthesis: )
          body: BlockFunctionBody
            block: Block
              leftBracket: {
              rightBracket: }
  rightBracket: }
''');
  }

  void test_parseStatement_functionDeclaration_returnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  int f(a, b) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      returnType: NamedType
        name: int
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        returnType: NamedType
          name: int
        name: f
        functionExpression: FunctionExpression
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              name: a
            parameter: RegularFormalParameter
              name: b
            rightParenthesis: )
          body: BlockFunctionBody
            block: Block
              leftBracket: {
              rightBracket: }
  rightBracket: }
''');
  }

  void test_parseStatement_functionDeclaration_returnType_typeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  int f<E>(a, b) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalFunctionDeclaration
      returnType: NamedType
        name: int
      name: f
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: E
        rightBracket: >
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: a
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  statements(v1)
    FunctionDeclarationStatement
      functionDeclaration: FunctionDeclaration
        returnType: NamedType
          name: int
        name: f
        functionExpression: FunctionExpression
          typeParameters: TypeParameterList
            leftBracket: <
            typeParameters
              TypeParameter
                name: E
            rightBracket: >
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              name: a
            parameter: RegularFormalParameter
              name: b
            rightParenthesis: )
          body: BlockFunctionBody
            block: Block
              leftBracket: {
              rightBracket: }
  rightBracket: }
''');
  }

  void test_parseStatement_multipleLabels() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  l:
  m:
  return x;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LabeledStatement
      labels
        Label
          name: l
          colon: :
        Label
          name: m
          colon: :
      statement2: ReturnStatement
        returnKeyword: return
        expression2: ParsedUnqualifiedName
          name: x
        expression(v1): SimpleIdentifier
          token: x
        semicolon: ;
  rightBracket: }
''');
  }

  void test_parseStatement_noLabels() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  return x;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    ReturnStatement
      returnKeyword: return
      expression2: ParsedUnqualifiedName
        name: x
      expression(v1): SimpleIdentifier
        token: x
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseStatement_singleLabel() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  l:
  return x;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LabeledStatement
      labels
        Label
          name: l
          colon: :
      statement2: ReturnStatement
        returnKeyword: return
        expression2: ParsedUnqualifiedName
          name: x
        expression(v1): SimpleIdentifier
          token: x
        semicolon: ;
  rightBracket: }
''');
  }

  void test_parseSwitchStatement_case() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  switch (a) {
    case 1:
      return "I";
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    SwitchStatement
      switchKeyword: switch
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: a
      expression(v1): SimpleIdentifier
        token: a
      rightParenthesis: )
      leftBracket: {
      members
        SwitchPatternCase
          keyword: case
          guardedPattern: GuardedPattern
            pattern: ConstantPattern
              expression2: IntegerLiteral
                literal: 1
          colon: :
          statements2
            ReturnStatement
              returnKeyword: return
              expression2: SimpleStringLiteral
                literal: "I"
              semicolon: ;
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseSwitchStatement_empty() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  switch (a) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    SwitchStatement
      switchKeyword: switch
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: a
      expression(v1): SimpleIdentifier
        token: a
      rightParenthesis: )
      leftBracket: {
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseSwitchStatement_labeledCase() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  switch (a) {
    l1:
    l2:
    l3:
    case (1):
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    SwitchStatement
      switchKeyword: switch
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: a
      expression(v1): SimpleIdentifier
        token: a
      rightParenthesis: )
      leftBracket: {
      members
        SwitchPatternCase
          labels
            Label
              name: l1
              colon: :
            Label
              name: l2
              colon: :
            Label
              name: l3
              colon: :
          keyword: case
          guardedPattern: GuardedPattern
            pattern: ParenthesizedPattern
              leftParenthesis: (
              pattern: ConstantPattern
                expression2: IntegerLiteral
                  literal: 1
              rightParenthesis: )
          colon: :
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseSwitchStatement_labeledCase2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  switch (a) {
    l1:
    case 0:
    l2:
    case 1:
      return;
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    SwitchStatement
      switchKeyword: switch
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: a
      expression(v1): SimpleIdentifier
        token: a
      rightParenthesis: )
      leftBracket: {
      members
        SwitchPatternCase
          labels
            Label
              name: l1
              colon: :
          keyword: case
          guardedPattern: GuardedPattern
            pattern: ConstantPattern
              expression2: IntegerLiteral
                literal: 0
          colon: :
        SwitchPatternCase
          labels
            Label
              name: l2
              colon: :
          keyword: case
          guardedPattern: GuardedPattern
            pattern: ConstantPattern
              expression2: IntegerLiteral
                literal: 1
          colon: :
          statements2
            ReturnStatement
              returnKeyword: return
              semicolon: ;
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseSwitchStatement_labeledDefault() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  switch (a) {
    l1:
    l2:
    l3:
    default:
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    SwitchStatement
      switchKeyword: switch
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: a
      expression(v1): SimpleIdentifier
        token: a
      rightParenthesis: )
      leftBracket: {
      members
        SwitchDefault
          labels
            Label
              name: l1
              colon: :
            Label
              name: l2
              colon: :
            Label
              name: l3
              colon: :
          keyword: default
          colon: :
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseSwitchStatement_labeledDefault2() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  switch (a) {
    l1:
    case 0:
    l2:
    default:
      return;
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    SwitchStatement
      switchKeyword: switch
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: a
      expression(v1): SimpleIdentifier
        token: a
      rightParenthesis: )
      leftBracket: {
      members
        SwitchPatternCase
          labels
            Label
              name: l1
              colon: :
          keyword: case
          guardedPattern: GuardedPattern
            pattern: ConstantPattern
              expression2: IntegerLiteral
                literal: 0
          colon: :
        SwitchDefault
          labels
            Label
              name: l2
              colon: :
          keyword: default
          colon: :
          statements2
            ReturnStatement
              returnKeyword: return
              semicolon: ;
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseSwitchStatement_labeledStatementInCase() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  switch (a) {
    case 0:
      f();
      l1:
      g();
      break;
  }
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    SwitchStatement
      switchKeyword: switch
      leftParenthesis: (
      expression2: ParsedUnqualifiedName
        name: a
      expression(v1): SimpleIdentifier
        token: a
      rightParenthesis: )
      leftBracket: {
      members
        SwitchPatternCase
          keyword: case
          guardedPattern: GuardedPattern
            pattern: ConstantPattern
              expression2: IntegerLiteral
                literal: 0
          colon: :
          statements2
            ExpressionStatement
              expression2: ParsedValueArguments
                operand: ParsedUnqualifiedName
                  name: f
                argumentList: ArgumentList
                  leftParenthesis: (
                  rightParenthesis: )
              expression(v1): MethodInvocation
                methodName: SimpleIdentifier
                  token: f
                argumentList: ArgumentList
                  leftParenthesis: (
                  rightParenthesis: )
              semicolon: ;
            LabeledStatement
              labels
                Label
                  name: l1
                  colon: :
              statement2: ExpressionStatement
                expression2: ParsedValueArguments
                  operand: ParsedUnqualifiedName
                    name: g
                  argumentList: ArgumentList
                    leftParenthesis: (
                    rightParenthesis: )
                expression(v1): MethodInvocation
                  methodName: SimpleIdentifier
                    token: g
                  argumentList: ArgumentList
                    leftParenthesis: (
                    rightParenthesis: )
                semicolon: ;
            BreakStatement
              breakKeyword: break
              semicolon: ;
      rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_catch() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} catch (e) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          catchKeyword: catch
          leftParenthesis: (
          exceptionParameter: CatchClauseParameter
            name: e
          rightParenthesis: )
          body: Block
            leftBracket: {
            rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_catch_error_invalidCatchParam() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
main() { try {} catch (int e) { } }
//                         ^
// [diag.catchSyntax] 'catch' must be followed by '(identifier)' or '(identifier, identifier)'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            TryStatement
              tryKeyword: try
              body: Block
                leftBracket: {
                rightBracket: }
              catchClauses
                CatchClause
                  catchKeyword: catch
                  leftParenthesis: (
                  exceptionParameter: CatchClauseParameter
                    name: int
                  comma: , <synthetic>
                  stackTraceParameter: CatchClauseParameter
                    name: e
                  rightParenthesis: )
                  body: Block
                    leftBracket: {
                    rightBracket: }
          rightBracket: }
  declarations(v1)
    FunctionDeclaration
      name: main
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              TryStatement
                tryKeyword: try
                body: Block
                  leftBracket: {
                  rightBracket: }
                catchClauses
                  CatchClause
                    catchKeyword: catch
                    leftParenthesis: (
                    exceptionParameter: CatchClauseParameter
                      name: int
                    comma: , <synthetic>
                    stackTraceParameter: CatchClauseParameter
                      name: e
                    rightParenthesis: )
                    body: Block
                      leftBracket: {
                      rightBracket: }
            rightBracket: }
''');
  }

  void test_parseTryStatement_catch_error_missingCatchParam() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} catch () {}
//              ^
// [diag.catchSyntax] 'catch' must be followed by '(identifier)' or '(identifier, identifier)'.
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          catchKeyword: catch
          leftParenthesis: (
          exceptionParameter: CatchClauseParameter
            name: <empty> <synthetic>
          rightParenthesis: )
          body: Block
            leftBracket: {
            rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_catch_error_missingCatchParen() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} catch {}
//             ^
// [diag.catchSyntax] 'catch' must be followed by '(identifier)' or '(identifier, identifier)'.
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          catchKeyword: catch
          leftParenthesis: ( <synthetic>
          exceptionParameter: CatchClauseParameter
            name: <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          body: Block
            leftBracket: {
            rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_catch_error_missingCatchTrace() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} catch (e,) {}
//                ^
// [diag.catchSyntax] 'catch' must be followed by '(identifier)' or '(identifier, identifier)'.
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          catchKeyword: catch
          leftParenthesis: (
          exceptionParameter: CatchClauseParameter
            name: e
          comma: ,
          stackTraceParameter: CatchClauseParameter
            name: <empty> <synthetic>
          rightParenthesis: )
          body: Block
            leftBracket: {
            rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_catch_finally() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} catch (e, s) {
  } finally {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          catchKeyword: catch
          leftParenthesis: (
          exceptionParameter: CatchClauseParameter
            name: e
          comma: ,
          stackTraceParameter: CatchClauseParameter
            name: s
          rightParenthesis: )
          body: Block
            leftBracket: {
            rightBracket: }
      finallyKeyword: finally
      finallyBlock: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_finally() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} finally {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      finallyKeyword: finally
      finallyBlock: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_multiple() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} on NPE catch (e) {
  } on Error {
  } catch (e) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          onKeyword: on
          exceptionType: NamedType
            name: NPE
          catchKeyword: catch
          leftParenthesis: (
          exceptionParameter: CatchClauseParameter
            name: e
          rightParenthesis: )
          body: Block
            leftBracket: {
            rightBracket: }
        CatchClause
          onKeyword: on
          exceptionType: NamedType
            name: Error
          body: Block
            leftBracket: {
            rightBracket: }
        CatchClause
          catchKeyword: catch
          leftParenthesis: (
          exceptionParameter: CatchClauseParameter
            name: e
          rightParenthesis: )
          body: Block
            leftBracket: {
            rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_on() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} on Error {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          onKeyword: on
          exceptionType: NamedType
            name: Error
          body: Block
            leftBracket: {
            rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_on_catch() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} on Error catch (e, s) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          onKeyword: on
          exceptionType: NamedType
            name: Error
          catchKeyword: catch
          leftParenthesis: (
          exceptionParameter: CatchClauseParameter
            name: e
          comma: ,
          stackTraceParameter: CatchClauseParameter
            name: s
          rightParenthesis: )
          body: Block
            leftBracket: {
            rightBracket: }
  rightBracket: }
''');
  }

  void test_parseTryStatement_on_catch_finally() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  try {} on Error catch (e, s) {
  } finally {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    TryStatement
      tryKeyword: try
      body: Block
        leftBracket: {
        rightBracket: }
      catchClauses
        CatchClause
          onKeyword: on
          exceptionType: NamedType
            name: Error
          catchKeyword: catch
          leftParenthesis: (
          exceptionParameter: CatchClauseParameter
            name: e
          comma: ,
          stackTraceParameter: CatchClauseParameter
            name: s
          rightParenthesis: )
          body: Block
            leftBracket: {
            rightBracket: }
      finallyKeyword: finally
      finallyBlock: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseVariableDeclaration_equals_builtIn() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  int set = 0;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        type: NamedType
          name: int
        variables
          LocalVariable
            name: set
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        type: NamedType
          name: int
        variables
          VariableDeclaration
            name: set
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseVariableDeclarationListAfterMetadata_const_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = null;
const a = 0;
''');
    var node =
        parseResult.findNode.unit.declarations2.last
            as TopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  constFinalOrVarKeyword: const
  variables
    TopLevelVariable
      name: a
      equals: =
      initializer: IntegerLiteral
        literal: 0
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    keyword: const
    variables
      VariableDeclaration
        name: a
        equals: =
        initializer: IntegerLiteral
          literal: 0
  semicolon: ;
''');
  }

  void test_parseVariableDeclarationListAfterMetadata_const_type() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = null;
const A a;
''');
    var node =
        parseResult.findNode.unit.declarations2.last
            as TopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  constFinalOrVarKeyword: const
  type: NamedType
    name: A
  variables
    TopLevelVariable
      name: a
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    keyword: const
    type: NamedType
      name: A
    variables
      VariableDeclaration
        name: a
  semicolon: ;
''');
  }

  void test_parseVariableDeclarationListAfterMetadata_final_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = null;
final a;
''');
    var node =
        parseResult.findNode.unit.declarations2.last
            as TopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  constFinalOrVarKeyword: final
  variables
    TopLevelVariable
      name: a
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    keyword: final
    variables
      VariableDeclaration
        name: a
  semicolon: ;
''');
  }

  void test_parseVariableDeclarationListAfterMetadata_final_type() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = null;
final A a;
''');
    var node =
        parseResult.findNode.unit.declarations2.last
            as TopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  constFinalOrVarKeyword: final
  type: NamedType
    name: A
  variables
    TopLevelVariable
      name: a
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    keyword: final
    type: NamedType
      name: A
    variables
      VariableDeclaration
        name: a
  semicolon: ;
''');
  }

  void test_parseVariableDeclarationListAfterMetadata_type_multiple() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = null;
A a, b, c;
''');
    var node =
        parseResult.findNode.unit.declarations2.last
            as TopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  type: NamedType
    name: A
  variables
    TopLevelVariable
      name: a
    TopLevelVariable
      name: b
    TopLevelVariable
      name: c
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    type: NamedType
      name: A
    variables
      VariableDeclaration
        name: a
      VariableDeclaration
        name: b
      VariableDeclaration
        name: c
  semicolon: ;
''');
  }

  void test_parseVariableDeclarationListAfterMetadata_type_single() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = null;
A a;
''');
    var node =
        parseResult.findNode.unit.declarations2.last
            as TopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  type: NamedType
    name: A
  variables
    TopLevelVariable
      name: a
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    type: NamedType
      name: A
    variables
      VariableDeclaration
        name: a
  semicolon: ;
''');
  }

  void test_parseVariableDeclarationListAfterMetadata_var_multiple() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = null;
var a, b, c;
''');
    var node =
        parseResult.findNode.unit.declarations2.last
            as TopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  constFinalOrVarKeyword: var
  variables
    TopLevelVariable
      name: a
    TopLevelVariable
      name: b
    TopLevelVariable
      name: c
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    keyword: var
    variables
      VariableDeclaration
        name: a
      VariableDeclaration
        name: b
      VariableDeclaration
        name: c
  semicolon: ;
''');
  }

  void test_parseVariableDeclarationListAfterMetadata_var_single() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
var x = null;
var a;
''');
    var node =
        parseResult.findNode.unit.declarations2.last
            as TopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  constFinalOrVarKeyword: var
  variables
    TopLevelVariable
      name: a
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    keyword: var
    variables
      VariableDeclaration
        name: a
  semicolon: ;
''');
  }

  void test_parseVariableDeclarationStatementAfterMetadata_multiple() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  var x, y, z;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        constFinalOrVarKeyword: var
        variables
          LocalVariable
            name: x
          LocalVariable
            name: y
          LocalVariable
            name: z
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: x
          VariableDeclaration
            name: y
          VariableDeclaration
            name: z
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseVariableDeclarationStatementAfterMetadata_single() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  var x;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    LocalVariablesDeclarationStatement
      declaration: LocalVariablesDeclaration
        constFinalOrVarKeyword: var
        variables
          LocalVariable
            name: x
      semicolon: ;
  statements(v1)
    VariableDeclarationStatement
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: x
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseWhileStatement() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() {
  while (x) {}
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    WhileStatement
      whileKeyword: while
      leftParenthesis: (
      condition2: ParsedUnqualifiedName
        name: x
      condition(v1): SimpleIdentifier
        token: x
      rightParenthesis: )
      body2: Block
        leftBracket: {
        rightBracket: }
  rightBracket: }
''');
  }

  void test_parseYieldStatement_each() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() async* {
  yield* x;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    YieldStatement
      yieldKeyword: yield
      star: *
      expression2: ParsedUnqualifiedName
        name: x
      expression(v1): SimpleIdentifier
        token: x
      semicolon: ;
  rightBracket: }
''');
  }

  void test_parseYieldStatement_normal() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void f() async* {
  yield x;
}
''');
    var node = parseResult.findNode.firstBlock;
    assertParsedNodeText(node, r'''
Block
  leftBracket: {
  statements2
    YieldStatement
      yieldKeyword: yield
      expression2: ParsedUnqualifiedName
        name: x
      expression(v1): SimpleIdentifier
        token: x
      semicolon: ;
  rightBracket: }
''');
  }

  void test_partial_typeArg1_34850() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
<bar<
// [diag.expectedExecutable][column 1][length 1] Expected a method, getter, setter or operator declaration.
//  ^
// [diag.expectedToken] Expected to find ';'.
//   ^
// [diag.missingIdentifier][column 6][length 0] Expected an identifier.
// [diag.expectedTypeName][column 6][length 0] Expected a type name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      type: NamedType
        name: bar
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: <empty> <synthetic>
          rightBracket: > <synthetic>
      variables
        TopLevelVariable
          name: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: NamedType
          name: bar
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: <empty> <synthetic>
            rightBracket: > <synthetic>
        variables
          VariableDeclaration
            name: <empty> <synthetic>
      semicolon: ; <synthetic>
''');
  }

  void test_partial_typeArg2_34850() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
foo <bar<
//      ^
// [diag.expectedToken] Expected to find ';'.
//       ^
// [diag.missingIdentifier][column 10][length 0] Expected an identifier.
// [diag.expectedTypeName][column 10][length 0] Expected a type name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    TopLevelVariablesDeclaration
      type: NamedType
        name: foo
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: bar
              typeArguments: TypeArgumentList
                leftBracket: <
                arguments
                  NamedType
                    name: <empty> <synthetic>
                rightBracket: > <synthetic>
          rightBracket: > <synthetic>
      variables
        TopLevelVariable
          name: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: NamedType
          name: foo
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: bar
                typeArguments: TypeArgumentList
                  leftBracket: <
                  arguments
                    NamedType
                      name: <empty> <synthetic>
                  rightBracket: > <synthetic>
            rightBracket: > <synthetic>
        variables
          VariableDeclaration
            name: <empty> <synthetic>
      semicolon: ; <synthetic>
''');
  }
}
