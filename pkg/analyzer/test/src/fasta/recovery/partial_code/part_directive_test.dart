// Copyright (c) 2017, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../dart/resolution/node_text_expectations.dart';
import '../../../diagnostics/parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PartDirectivesTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class PartDirectivesTest extends ParserDiagnosticsTest {
  void test_part_directive_emptyUri_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' class A {}
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_part_directive_emptyUri_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' const a = 0;
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_emptyUri_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' enum E { v }
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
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
            name: v
        rightBracket: }
''');
  }

  void test_part_directive_emptyUri_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part ''
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
''');
  }

  void test_part_directive_emptyUri_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' final a = 0;
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_emptyUri_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' int f() {}
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_emptyUri_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' void f() {}
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_emptyUri_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' int get a => 0;
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_emptyUri_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' mixin M {}
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_part_directive_emptyUri_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' part 'a.dart';
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_part_directive_emptyUri_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' set a(b) {}
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_emptyUri_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' typedef A = B Function(C, D);
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_emptyUri_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part '' var a;
//   ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
  declarations2
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_part_directive_keyword_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part class A {}
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_part_directive_keyword_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part const a = 0;
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_keyword_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part enum E { v }
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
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
            name: v
        rightBracket: }
''');
  }

  void test_part_directive_keyword_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//  ^
// [diag.expectedStringLiteral][column 5][length 0] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
''');
  }

  void test_part_directive_keyword_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part final a = 0;
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_keyword_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part int f() {}
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_keyword_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part void f() {}
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_keyword_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part int get a => 0;
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_keyword_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part mixin M {}
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_part_directive_keyword_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part part 'a.dart';
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_part_directive_keyword_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part set a(b) {}
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_keyword_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part typedef A = B Function(C, D);
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_keyword_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part var a;
// [diag.expectedToken][column 1][length 4] Expected to find ';'.
//   ^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: "" <synthetic>
      semicolon: ; <synthetic>
  declarations2
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }

  void test_part_directive_uri_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' class A {}
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_part_directive_uri_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' const a = 0;
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_uri_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' enum E { v }
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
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
            name: v
        rightBracket: }
''');
  }

  void test_part_directive_uri_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart'
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
''');
  }

  void test_part_directive_uri_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' final a = 0;
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_uri_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' int f() {}
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_uri_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' void f() {}
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_uri_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' int get a => 0;
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_uri_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' mixin M {}
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
    MixinDeclaration2
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    MixinDeclaration
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  void test_part_directive_uri_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' part 'a.dart';
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_part_directive_uri_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' set a(b) {}
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_uri_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' typedef A = B Function(C, D);
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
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

  void test_part_directive_uri_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart' var a;
//   ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
  declarations2
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: a
      semicolon: ;
  declarations(v1)
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: a
      semicolon: ;
''');
  }
}
