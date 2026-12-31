// Copyright (c) 2017, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../dart/resolution/node_text_expectations.dart';
import '../../../diagnostics/parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ImportDirectivesTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ImportDirectivesTest extends ParserDiagnosticsTest {
  void test_import_directive_as_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as class A {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_as_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as const a = 0;
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_as_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as enum E { v }
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_as_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                ^
// [diag.missingIdentifier][column 19][length 0] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
''');
  }

  void test_import_directive_as_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as export 'a.dart';
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_as_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as final a = 0;
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_as_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as int f() {}
//                 ^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: int
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: int
  declarations2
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

  void test_import_directive_as_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as void f() {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_as_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as int get a => 0;
//                 ^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: int
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: int
  declarations2
    TopLevelGetterDeclaration
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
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

  void test_import_directive_as_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as import 'a.dart';
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_as_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as mixin M {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_as_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as part 'a.dart';
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_as_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as set a(b) {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_as_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as typedef A = B Function(C, D);
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_as_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' as var a;
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      asKeyword: as
      prefixName: <empty> <synthetic>
      semicolon: ; <synthetic>
      prefix: SimpleIdentifier
        token: <empty> <synthetic>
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

  void test_import_directive_emptyUri_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' class A {}
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' const a = 0;
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' enum E { v }
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import ''
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
''');
  }

  void test_import_directive_emptyUri_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' export 'a.dart';
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_emptyUri_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' final a = 0;
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' int f() {}
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' void f() {}
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' int get a => 0;
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' import 'a.dart';
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: ''
      semicolon: ; <synthetic>
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_emptyUri_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' mixin M {}
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' part 'a.dart';
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' set a(b) {}
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' typedef A = B Function(C, D);
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_emptyUri_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import '' var a;
//     ^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' class A {}
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' const a = 0;
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' enum E { v }
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart'
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
''');
  }

  void test_import_directive_fullUri_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' export 'a.dart';
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_fullUri_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' final a = 0;
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' int f() {}
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' void f() {}
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' int get a => 0;
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' import 'a.dart';
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ; <synthetic>
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_fullUri_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' mixin M {}
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' part 'a.dart';
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' set a(b) {}
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' typedef A = B Function(C, D);
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_fullUri_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' var a;
//     ^^^^^^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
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

  void test_import_directive_if_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if class A {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if const a = 0;
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if enum E { v }
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                ^
// [diag.expectedToken][column 19][length 0] Expected to find '('.
// [diag.expectedStringLiteral][column 19][length 0] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
''');
  }

  void test_import_directive_if_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if export 'a.dart';
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_if_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if final a = 0;
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if int f() {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if void f() {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if int get a => 0;
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if import 'a.dart';
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_if_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if mixin M {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if part 'a.dart';
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_if_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if set a(b) {}
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if typedef A = B Function(C, D);
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^^^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_if_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if var a;
//              ^^
// [diag.expectedToken] Expected to find ';'.
//                 ^^^
// [diag.expectedToken] Expected to find '('.
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: ( <synthetic>
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) class A {}
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) const a = 0;
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) enum E { v }
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b)
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                    ^
// [diag.expectedStringLiteral][column 23][length 0] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
''');
  }

  void test_import_directive_ifCondition_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) export 'a.dart';
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifCondition_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) final a = 0;
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) int f() {}
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) void f() {}
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) int get a => 0;
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) import 'a.dart';
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifCondition_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) mixin M {}
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) part 'a.dart';
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifCondition_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) set a(b) {}
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) typedef A = B Function(C, D);
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifCondition_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b) var a;
//                   ^
// [diag.expectedToken] Expected to find ';'.
//                     ^^^
// [diag.expectedStringLiteral] Expected a string literal.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: )
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == class A {}
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == const a = 0;
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == enum E { v }
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b ==
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                      ^
// [diag.expectedStringLiteral][column 25][length 0] Expected a string literal.
// [diag.expectedToken][column 25][length 1] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
''');
  }

  void test_import_directive_ifEquals_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == export 'a.dart';
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifEquals_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == final a = 0;
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == int f() {}
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == void f() {}
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == int get a => 0;
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == import 'a.dart';
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifEquals_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == mixin M {}
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == part 'a.dart';
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifEquals_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == set a(b) {}
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == typedef A = B Function(C, D);
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifEquals_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b == var a;
//                    ^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          equalToken: ==
          value: SimpleStringLiteral
            literal: "" <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b class A {}
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b const a = 0;
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b enum E { v }
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                   ^
// [diag.expectedStringLiteral][column 22][length 0] Expected a string literal.
// [diag.expectedToken][column 22][length 1] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
''');
  }

  void test_import_directive_ifId_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b export 'a.dart';
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifId_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b final a = 0;
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b int f() {}
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b void f() {}
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b int get a => 0;
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b import 'a.dart';
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifId_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b mixin M {}
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b part 'a.dart';
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifId_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b set a(b) {}
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b typedef A = B Function(C, D);
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifId_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (b var a;
//                  ^
// [diag.expectedToken] Expected to find ';'.
//                    ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              b
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifParen_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( class A {}
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifParen_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( const a = 0;
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifParen_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( enum E { v }
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifParen_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if (
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                  ^
// [diag.missingIdentifier][column 21][length 0] Expected an identifier.
// [diag.expectedStringLiteral][column 21][length 0] Expected a string literal.
// [diag.expectedToken][column 21][length 1] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
''');
  }

  void test_import_directive_ifParen_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( export 'a.dart';
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifParen_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( final a = 0;
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifParen_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( int f() {}
//                   ^^^
// [diag.expectedToken] Expected to find ';'.
//                       ^
// [diag.expectedStringLiteral] Expected a string literal.
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              int
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
  declarations2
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

  void test_import_directive_ifParen_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( void f() {}
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifParen_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( int get a => 0;
//                   ^^^
// [diag.expectedToken] Expected to find ';'.
//                       ^^^
// [diag.expectedStringLiteral] Expected a string literal.
//                       ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              int
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
  declarations2
    TopLevelGetterDeclaration
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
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

  void test_import_directive_ifParen_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( import 'a.dart';
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifParen_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( mixin M {}
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifParen_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( part 'a.dart';
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_ifParen_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( set a(b) {}
//                   ^^^
// [diag.expectedToken] Expected to find ';'.
//                       ^
// [diag.expectedStringLiteral] Expected a string literal.
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              set
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
      semicolon: ; <synthetic>
  declarations2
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

  void test_import_directive_ifParen_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( typedef A = B Function(C, D);
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_ifParen_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' if ( var a;
//                 ^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedStringLiteral] Expected a string literal.
//                   ^
// [diag.expectedToken] Expected to find ')'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      configurations
        Configuration
          ifKeyword: if
          leftParenthesis: (
          name: DottedName
            tokens
              <empty> <synthetic>
          rightParenthesis: ) <synthetic>
          uri: SimpleStringLiteral
            literal: "" <synthetic>
          resolvedUri: <null>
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

  void test_import_directive_keyword_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import class A {}
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import const a = 0;
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import enum E { v }
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//    ^
// [diag.expectedStringLiteral][column 7][length 0] Expected a string literal.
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
''');
  }

  void test_import_directive_keyword_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import export 'a.dart';
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_keyword_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import final a = 0;
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import int f() {}
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import void f() {}
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import int get a => 0;
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import import 'a.dart';
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_keyword_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import mixin M {}
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import part 'a.dart';
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_keyword_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import set a(b) {}
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import typedef A = B Function(C, D);
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^^^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_keyword_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import var a;
// [diag.expectedToken][column 1][length 6] Expected to find ';'.
//     ^^^
// [diag.expectedStringLiteral] Expected a string literal.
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

  void test_import_directive_show_class() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show class A {}
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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

  void test_import_directive_show_const() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show const a = 0;
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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

  void test_import_directive_show_enum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show enum E { v }
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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

  void test_import_directive_show_eof() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                  ^
// [diag.missingIdentifier][column 21][length 0] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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
''');
  }

  void test_import_directive_show_export() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show export 'a.dart';
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_show_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show final a = 0;
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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

  void test_import_directive_show_functionNonVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show int f() {}
//                   ^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      combinators
        ShowCombinator
          keyword: show
          names
            CombinatorName
              name: int
          shownNames
            SimpleIdentifier
              token: int
      semicolon: ; <synthetic>
  declarations2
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

  void test_import_directive_show_functionVoid() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show void f() {}
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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

  void test_import_directive_show_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show int get a => 0;
//                   ^^^
// [diag.expectedToken] Expected to find ';'.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      combinators
        ShowCombinator
          keyword: show
          names
            CombinatorName
              name: int
          shownNames
            SimpleIdentifier
              token: int
      semicolon: ; <synthetic>
  declarations2
    TopLevelGetterDeclaration
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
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

  void test_import_directive_show_import() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show import 'a.dart';
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_show_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show mixin M {}
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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

  void test_import_directive_show_part() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show part 'a.dart';
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  void test_import_directive_show_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show set a(b) {}
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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

  void test_import_directive_show_typedef() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show typedef A = B Function(C, D);
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^^^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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

  void test_import_directive_show_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart' show var a;
//              ^^^^
// [diag.expectedToken] Expected to find ';'.
//                   ^^^
// [diag.missingIdentifier] Expected an identifier.
''');
    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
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
