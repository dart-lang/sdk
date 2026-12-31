// Copyright (c) 2017, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../dart/resolution/node_text_expectations.dart';
import '../../../diagnostics/parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(EnumDeclarationTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class EnumDeclarationTest extends ParserDiagnosticsTest {
  void test_enum_declaration_comma_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, class A {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^^^^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_comma_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, const a = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^^^^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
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

  void test_enum_declaration_comma_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, enum E { v }
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^^^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_comma_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,
//      ^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedToken][column 10][length 1] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
''');
  }

  void test_enum_declaration_comma_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, final a = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^^^^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_comma_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, int f() {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//            ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: int
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: int
        rightBracket: } <synthetic>
    FunctionDeclaration
      name: f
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

  void test_enum_declaration_comma_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, void f() {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^^^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_comma_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, int get a => 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//            ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: int
        rightBracket: } <synthetic>
    TopLevelGetterDeclaration
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: int
        rightBracket: } <synthetic>
    FunctionDeclaration
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_comma_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, mixin M {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//              ^
// [diag.missingFunctionParameters] Functions must have an explicit list of parameters.
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: mixin
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: M
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: mixin
        rightBracket: } <synthetic>
    FunctionDeclaration
      name: M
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

  void test_enum_declaration_comma_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, set a(b) {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//            ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: set
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: set
        rightBracket: } <synthetic>
    FunctionDeclaration
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_comma_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, typedef A = B Function(C, D);
//      ^
// [diag.missingIdentifier] Expected an identifier.
//                ^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
// [diag.expectedToken] Expected to find '}'.
//                    ^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: typedef
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: A
          equals: =
          initializer: ParsedUnqualifiedName
            name: B
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      name: Function
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: C
          RegularFormalParameter
            name: D
        rightParenthesis: )
      body: EmptyFunctionBody
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: typedef
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: A
            equals: =
            initializer: SimpleIdentifier
              token: B
      semicolon: ; <synthetic>
    FunctionDeclaration
      name: Function
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: C
          parameter: RegularFormalParameter
            name: D
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
''');
  }

  void test_enum_declaration_comma_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, var a;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//        ^^^
// [diag.missingIdentifier] Expected an identifier.
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_declaration_commaRightBrace_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} class A {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_commaRightBrace_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} const a = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelVariableDeclaration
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

  void test_enum_declaration_commaRightBrace_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} enum E { v }
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_commaRightBrace_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
''');
  }

  void test_enum_declaration_commaRightBrace_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} final a = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_commaRightBrace_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} int f() {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: int
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: int
      name: f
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

  void test_enum_declaration_commaRightBrace_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} void f() {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_commaRightBrace_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} int get a => 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelGetterDeclaration
      returnType: NamedType
        name: int
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: int
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_commaRightBrace_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} mixin M {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_commaRightBrace_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} set a(b) {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelSetterDeclaration
      setKeyword: set
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    FunctionDeclaration
      propertyKeyword: set
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_commaRightBrace_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} typedef A = B Function(C, D);
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    GenericTypeAlias2
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: C
            RegularFormalParameter
              type: NamedType
                name: D
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    GenericTypeAlias
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
''');
  }

  void test_enum_declaration_commaRightBrace_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,} var a;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: }
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_declaration_commaValue_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a class A {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_commaValue_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a const a = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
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

  void test_enum_declaration_commaValue_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a enum E { v }
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_commaValue_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a
//      ^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedToken][column 11][length 1] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
''');
  }

  void test_enum_declaration_commaValue_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a final a = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_commaValue_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a int f() {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: int
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: int
      name: f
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

  void test_enum_declaration_commaValue_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a void f() {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_commaValue_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a int get a => 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelGetterDeclaration
      returnType: NamedType
        name: int
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: int
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_commaValue_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a mixin M {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_commaValue_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a set a(b) {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelSetterDeclaration
      setKeyword: set
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    FunctionDeclaration
      propertyKeyword: set
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_commaValue_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a typedef A = B Function(C, D);
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    GenericTypeAlias2
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: C
            RegularFormalParameter
              type: NamedType
                name: D
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    GenericTypeAlias
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
''');
  }

  void test_enum_declaration_commaValue_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,a var a;
//      ^
// [diag.missingIdentifier] Expected an identifier.
//         ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_declaration_commaValueRightBrace_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} class A {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_commaValueRightBrace_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} const a = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    TopLevelVariableDeclaration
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

  void test_enum_declaration_commaValueRightBrace_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} enum E { v }
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_commaValueRightBrace_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
''');
  }

  void test_enum_declaration_commaValueRightBrace_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} final a = 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_commaValueRightBrace_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} int f() {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: int
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: int
      name: f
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

  void test_enum_declaration_commaValueRightBrace_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} void f() {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_commaValueRightBrace_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} int get a => 0;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    TopLevelGetterDeclaration
      returnType: NamedType
        name: int
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: int
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_commaValueRightBrace_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} mixin M {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_commaValueRightBrace_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} set a(b) {}
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    TopLevelSetterDeclaration
      setKeyword: set
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    FunctionDeclaration
      propertyKeyword: set
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_commaValueRightBrace_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} typedef A = B Function(C, D);
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    GenericTypeAlias2
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: C
            RegularFormalParameter
              type: NamedType
                name: D
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    GenericTypeAlias
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
''');
  }

  void test_enum_declaration_commaValueRightBrace_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {, a} var a;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
          EnumConstantDeclaration2
            name: a
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
          EnumConstantDeclaration
            name: a
        rightBracket: }
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_declaration_keyword_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum class A {}
//   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_keyword_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum const a = 0;
//   ^^^^^
// [diag.constWithoutPrimaryConstructor] 'const' can only be used together with a primary constructor declaration.
//           ^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//             ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//              ^
// [diag.unexpectedToken] Unexpected text ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: a
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: a
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
''');
  }

  void test_enum_declaration_keyword_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum enum E { v }
//   ^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_keyword_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum
//  ^
// [diag.missingIdentifier][column 5][length 0] Expected an identifier.
// [diag.missingEnumBody][column 5][length 0] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
''');
  }

  void test_enum_declaration_keyword_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum final a = 0;
//   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_keyword_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum int f() {}
//       ^^^
// [diag.unexpectedTokens] Unexpected tokens.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: int
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: int
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_keyword_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum void f() {}
//   ^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_keyword_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum int get a => 0;
//       ^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: int
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelGetterDeclaration
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: int
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_keyword_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum mixin M {}
//   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_keyword_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum set a(b) {}
//   ^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelSetterDeclaration
      setKeyword: set
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      propertyKeyword: set
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_keyword_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum typedef A = B Function(C, D);
//   ^^^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    GenericTypeAlias2
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: C
            RegularFormalParameter
              type: NamedType
                name: D
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    GenericTypeAlias
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
''');
  }

  void test_enum_declaration_keyword_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum var a;
//   ^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_declaration_leftBrace_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { class A {}
//       ^^^^^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_leftBrace_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { const a = 0;
//       ^^^^^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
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

  void test_enum_declaration_leftBrace_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { enum E { v }
//       ^^^^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_leftBrace_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {
// [diag.expectedToken][column 9][length 1] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        rightBracket: } <synthetic>
''');
  }

  void test_enum_declaration_leftBrace_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { final a = 0;
//       ^^^^^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_leftBrace_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { int f() {}
//           ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: int
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: int
        rightBracket: } <synthetic>
    FunctionDeclaration
      name: f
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

  void test_enum_declaration_leftBrace_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { void f() {}
//       ^^^^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_leftBrace_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { int get a => 0;
//           ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: int
        rightBracket: } <synthetic>
    TopLevelGetterDeclaration
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: int
        rightBracket: } <synthetic>
    FunctionDeclaration
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_leftBrace_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { mixin M {}
//             ^
// [diag.missingFunctionParameters] Functions must have an explicit list of parameters.
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: mixin
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: M
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: mixin
        rightBracket: } <synthetic>
    FunctionDeclaration
      name: M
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

  void test_enum_declaration_leftBrace_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { set a(b) {}
//           ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: set
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: set
        rightBracket: } <synthetic>
    FunctionDeclaration
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_leftBrace_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { typedef A = B Function(C, D);
//               ^
// [diag.missingConstFinalVarOrType] Variables must be declared using the keywords 'const', 'final', 'var' or a type name.
// [diag.expectedToken] Expected to find '}'.
//                   ^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: typedef
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      variables
        TopLevelVariable
          name: A
          equals: =
          initializer: ParsedUnqualifiedName
            name: B
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      name: Function
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: C
          RegularFormalParameter
            name: D
        rightParenthesis: )
      body: EmptyFunctionBody
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: typedef
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        variables
          VariableDeclaration
            name: A
            equals: =
            initializer: SimpleIdentifier
              token: B
      semicolon: ; <synthetic>
    FunctionDeclaration
      name: Function
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: C
          parameter: RegularFormalParameter
            name: D
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
''');
  }

  void test_enum_declaration_leftBrace_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E { var a;
//       ^^^
// [diag.missingIdentifier] Expected an identifier.
//       ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_declaration_missingName_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} class A {}
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_missingName_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} const a = 0;
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    TopLevelVariableDeclaration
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

  void test_enum_declaration_missingName_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} enum E { v }
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_missingName_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {}
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_missingName_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} final a = 0;
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_missingName_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} int f() {}
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: int
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: int
      name: f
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

  void test_enum_declaration_missingName_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} void f() {}
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_missingName_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} int get a => 0;
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    TopLevelGetterDeclaration
      returnType: NamedType
        name: int
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    FunctionDeclaration
      returnType: NamedType
        name: int
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_missingName_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} mixin M {}
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_missingName_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} set a(b) {}
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    TopLevelSetterDeclaration
      setKeyword: set
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    FunctionDeclaration
      propertyKeyword: set
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_missingName_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} typedef A = B Function(C, D);
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    GenericTypeAlias2
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: C
            RegularFormalParameter
              type: NamedType
                name: D
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    GenericTypeAlias
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
''');
  }

  void test_enum_declaration_missingName_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum {} var a;
//   ^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: }
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: <empty> <synthetic>
      body: BlockEnumBody
        leftBracket: {
        rightBracket: }
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_declaration_name_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E class A {}
//     ^^^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_name_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E const a = 0;
//     ^^^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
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

  void test_enum_declaration_name_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E enum E { v }
//     ^^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_name_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E
//    ^
// [diag.missingEnumBody][column 7][length 0] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
''');
  }

  void test_enum_declaration_name_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E final a = 0;
//     ^^^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_name_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E int f() {}
//     ^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: int
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: int
      name: f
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

  void test_enum_declaration_name_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E void f() {}
//     ^^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_name_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E int get a => 0;
//     ^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelGetterDeclaration
      returnType: NamedType
        name: int
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: int
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_name_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E mixin M {}
//     ^^^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_name_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E set a(b) {}
//     ^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelSetterDeclaration
      setKeyword: set
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    FunctionDeclaration
      propertyKeyword: set
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_name_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E typedef A = B Function(C, D);
//     ^^^^^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    GenericTypeAlias2
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: C
            RegularFormalParameter
              type: NamedType
                name: D
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    GenericTypeAlias
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
''');
  }

  void test_enum_declaration_name_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E var a;
//     ^^^
// [diag.missingEnumBody] An enum definition must have a body with at least one constant name.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: { <synthetic>
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_declaration_value_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a class A {}
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_value_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a const a = 0;
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: const
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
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

  void test_enum_declaration_value_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a enum E { v }
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v
        rightBracket: }
''');
  }

  void test_enum_declaration_value_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a
// [diag.expectedToken][column 10][length 1] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
''');
  }

  void test_enum_declaration_value_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a final a = 0;
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: a
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: a
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  void test_enum_declaration_value_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a int f() {}
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: int
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: int
      name: f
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

  void test_enum_declaration_value_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a void f() {}
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: void
      name: f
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

  void test_enum_declaration_value_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a int get a => 0;
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelGetterDeclaration
      returnType: NamedType
        name: int
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: int
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  void test_enum_declaration_value_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a mixin M {}
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_enum_declaration_value_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a set a(b) {}
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelSetterDeclaration
      setKeyword: set
      name: a
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            name: b
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    FunctionDeclaration
      propertyKeyword: set
      name: a
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            name: b
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  void test_enum_declaration_value_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a typedef A = B Function(C, D);
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    GenericTypeAlias2
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: C
            RegularFormalParameter
              type: NamedType
                name: D
          rightParenthesis: )
        formalParameters(v1): FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    GenericTypeAlias
      typedefKeyword: typedef
      name: A
      equals: =
      type: GenericFunctionType
        returnType: NamedType
          name: B
        functionKeyword: Function
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: C
          parameter: RegularFormalParameter
            type: NamedType
              name: D
          rightParenthesis: )
      semicolon: ;
''');
  }

  void test_enum_declaration_value_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {a var a;
//        ^
// [diag.expectedToken] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: a
        rightBracket: } <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: a
        rightBracket: } <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_enum_eof_comma_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {,
//      ^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedToken][column 10][length 1] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: <empty> <synthetic>
        rightBracket: } <synthetic>
''');
  }

  void test_enum_eof_leftBrace_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
enum E {
// [diag.expectedToken][column 9][length 1] Expected to find '}'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumDeclarationBody
        leftBracket: {
        rightBracket: } <synthetic>
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: E
      body: BlockEnumBody
        leftBracket: {
        rightBracket: } <synthetic>
''');
  }
}
