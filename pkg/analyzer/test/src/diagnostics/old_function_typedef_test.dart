// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/node_text_expectations.dart';
import 'parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(OldFunctionTypedefTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class OldFunctionTypedefTest extends ParserDiagnosticsTest {
  test_beforeRemoveOldFunctionSyntax() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
typedef int F(String s);
''');
  }

  test_builtInName() {
    parseTestCodeWithDiagnostics(r'''
typedef void dynamic();
//           ^^^^^^^
// [diag.expectedIdentifierButGotKeyword] 'dynamic' can't be used as an identifier because it's a keyword.
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');
  }

  test_builtInName_get() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef int get();
//          ^^^
// [diag.expectedIdentifierButGotKeyword] 'get' can't be used as an identifier because it's a keyword.
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    FunctionTypeAlias2
      typedefKeyword: typedef
      returnType: NamedType
        name: int
      name: get
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      semicolon: ;
  declarations(v1)
    FunctionTypeAlias
      typedefKeyword: typedef
      returnType: NamedType
        name: int
      name: get
      parameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      semicolon: ;
''');
  }

  test_builtInName_get_noReturnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef get();
//      ^^^
// [diag.expectedIdentifierButGotKeyword] 'get' can't be used as an identifier because it's a keyword.
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    FunctionTypeAlias2
      typedefKeyword: typedef
      name: get
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      semicolon: ;
  declarations(v1)
    FunctionTypeAlias
      typedefKeyword: typedef
      name: get
      parameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      semicolon: ;
''');
  }

  test_builtInName_set() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef void set();
//           ^^^
// [diag.expectedIdentifierButGotKeyword] 'set' can't be used as an identifier because it's a keyword.
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    FunctionTypeAlias2
      typedefKeyword: typedef
      returnType: NamedType
        name: void
      name: set
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      semicolon: ;
  declarations(v1)
    FunctionTypeAlias
      typedefKeyword: typedef
      returnType: NamedType
        name: void
      name: set
      parameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      semicolon: ;
''');
  }

  test_genericTypeAlias_functionType() {
    parseTestCodeWithDiagnostics(r'''
typedef F = int Function(String s);
''');
  }

  test_genericTypeAlias_missingFunctionKeyword() {
    parseTestCodeWithDiagnostics(r'''
typedef F = int (String s);
//              ^
// [diag.expectedToken] Expected to find 'Function'.
''');
  }

  test_genericTypeAlias_name_builtIn_extension() {
    parseTestCodeWithDiagnostics(r'''
typedef extension = int;
//      ^^^^^^^^^
// [diag.expectedIdentifierButGotKeyword] 'extension' can't be used as an identifier because it's a keyword.
''');
  }

  test_genericTypeAlias_name_builtIn_get() {
    parseTestCodeWithDiagnostics(r'''
typedef get = int;
//      ^^^
// [diag.expectedIdentifierButGotKeyword] 'get' can't be used as an identifier because it's a keyword.
''');
  }

  test_genericTypeAlias_name_builtIn_get_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
typedef get<T> = int;
//      ^^^
// [diag.expectedIdentifierButGotKeyword] 'get' can't be used as an identifier because it's a keyword.
''');
  }

  test_genericTypeAlias_name_builtIn_mixin() {
    parseTestCodeWithDiagnostics(r'''
typedef mixin = int;
//      ^^^^^
// [diag.expectedIdentifierButGotKeyword] 'mixin' can't be used as an identifier because it's a keyword.
''');
  }

  test_genericTypeAlias_name_builtIn_set() {
    parseTestCodeWithDiagnostics(r'''
typedef set = int;
//      ^^^
// [diag.expectedIdentifierButGotKeyword] 'set' can't be used as an identifier because it's a keyword.
''');
  }

  test_genericTypeAlias_name_reserved_class() {
    parseTestCodeWithDiagnostics(r'''
typedef class = int;
//      ^^^^^
// [diag.expectedIdentifierButGotKeyword] 'class' can't be used as an identifier because it's a keyword.
''');
  }

  test_genericTypeAlias_nonFunctionType() {
    parseTestCodeWithDiagnostics(r'''
typedef F = List<int>;
''');
  }

  test_incomplete_beforeClass() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_abstract() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
abstract class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      abstractKeyword: abstract
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      abstractKeyword: abstract
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_abstract_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
abstract class A {}
// [diag.missingIdentifier][column 1][length 8] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      abstractKeyword: abstract
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      abstractKeyword: abstract
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_annotation() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
@a
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      metadata
        Annotation
          atSign: @
          expression: ParsedUnqualifiedName
            name: a
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_annotation_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
@a
// [diag.missingIdentifier][column 1][length 1] Expected an identifier.
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      metadata
        Annotation
          atSign: @
          expression: ParsedUnqualifiedName
            name: a
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_annotation_typeNotName_nullable() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T?
//      ^
// [diag.missingIdentifier] Expected an identifier.
@a
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ; <synthetic>
    ClassDeclaration2
      metadata
        Annotation
          atSign: @
          expression: ParsedUnqualifiedName
            name: a
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ; <synthetic>
    ClassDeclaration
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_annotation_typeNotName_prefixed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef a.B
//      ^
// [diag.missingIdentifier] Expected an identifier.
@a
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        importPrefix: ImportPrefixReference
          name: a
          period: .
        name: B
      semicolon: ; <synthetic>
    ClassDeclaration2
      metadata
        Annotation
          atSign: @
          expression: ParsedUnqualifiedName
            name: a
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        importPrefix: ImportPrefixReference
          name: a
          period: .
        name: B
      semicolon: ; <synthetic>
    ClassDeclaration
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_annotation_typeNotName_void() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef void
//      ^^^^
// [diag.missingIdentifier] Expected an identifier.
@a
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: void
      semicolon: ; <synthetic>
    ClassDeclaration2
      metadata
        Annotation
          atSign: @
          expression: ParsedUnqualifiedName
            name: a
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: void
      semicolon: ; <synthetic>
    ClassDeclaration
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_annotation_typeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T<U>
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
@a
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: U
        rightBracket: >
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      metadata
        Annotation
          atSign: @
          expression: ParsedUnqualifiedName
            name: a
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: U
        rightBracket: >
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: a
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_augment_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
augment class A {}
// [diag.missingIdentifier][column 1][length 7] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      augmentKeyword: augment
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      augmentKeyword: augment
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_base() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
base class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      baseKeyword: base
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      baseKeyword: base
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_base_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
base class A {}
// [diag.missingIdentifier][column 1][length 4] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      baseKeyword: base
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      baseKeyword: base
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
final class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      finalKeyword: final
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      finalKeyword: final
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_interface() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
interface class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      interfaceKeyword: interface
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      interfaceKeyword: interface
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_interface_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
interface class A {}
// [diag.missingIdentifier][column 1][length 9] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      interfaceKeyword: interface
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      interfaceKeyword: interface
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_mixin() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
mixin class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      mixinKeyword: mixin
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      mixinKeyword: mixin
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_sealed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
sealed class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      sealedKeyword: sealed
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      sealedKeyword: sealed
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_sealed_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
sealed class A {}
// [diag.missingIdentifier][column 1][length 6] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration2
      sealedKeyword: sealed
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    ClassDeclaration
      sealedKeyword: sealed
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_typeNotName_nullable() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T?
//      ^
// [diag.missingIdentifier] Expected an identifier.
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ; <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ; <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_typeNotName_nullable_typeArguments() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T<U>?
//      ^
// [diag.missingIdentifier] Expected an identifier.
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: U
          rightBracket: >
        question: ?
      semicolon: ; <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: U
          rightBracket: >
        question: ?
      semicolon: ; <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_typeNotName_prefixed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef a.B
//      ^
// [diag.missingIdentifier] Expected an identifier.
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        importPrefix: ImportPrefixReference
          name: a
          period: .
        name: B
      semicolon: ; <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        importPrefix: ImportPrefixReference
          name: a
          period: .
        name: B
      semicolon: ; <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeClass_typeNotName_void() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef void
//      ^^^^
// [diag.missingIdentifier] Expected an identifier.
class A {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: void
      semicolon: ; <synthetic>
    ClassDeclaration2
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: void
      semicolon: ; <synthetic>
    ClassDeclaration
      classKeyword: class
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeEnum() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
enum E {v}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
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
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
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

  test_incomplete_beforeFunction() {
    parseTestCodeWithDiagnostics(r'''
class A {}
class B extends A {}

typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.

main() {
  Function<
//        ^
// [diag.expectedToken] Expected to find ';'.
}
// [diag.missingIdentifier][column 1][length 1] Expected an identifier.
''');
  }

  test_incomplete_beforeFunction_annotation() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
@a
void f() {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      metadata
        Annotation
          atSign: @
          expression: ParsedUnqualifiedName
            name: a
          name: SimpleIdentifier
            token: a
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
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: a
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

  test_incomplete_beforeFunction_arrowBody() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
main() => 0;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      name: main
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  test_incomplete_beforeFunction_beforeRemoveOldFunctionSyntax() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
typedef T
main() {}
//   ^
// [diag.expectedToken] Expected to find ';'.
//     ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    FunctionTypeAlias2
      typedefKeyword: typedef
      returnType: NamedType
        name: T
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      semicolon: ; <synthetic>
  declarations(v1)
    FunctionTypeAlias
      typedefKeyword: typedef
      returnType: NamedType
        name: T
      name: main
      parameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      semicolon: ; <synthetic>
''');
  }

  test_incomplete_beforeFunction_external() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
external void f();
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      externalKeyword: external
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: EmptyFunctionBody
        semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      externalKeyword: external
      returnType: NamedType
        name: void
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
''');
  }

  test_incomplete_beforeFunction_external_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
external void f();
// [diag.missingIdentifier][column 1][length 8] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      externalKeyword: external
      returnType: NamedType
        name: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: EmptyFunctionBody
        semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      externalKeyword: external
      returnType: NamedType
        name: void
      name: f
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
''');
  }

  test_incomplete_beforeFunction_nameFunction() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
Function() {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      name: Function
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      name: Function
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

  test_incomplete_beforeFunction_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
main() {}
// [diag.missingIdentifier][column 1][length 4] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      name: main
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

  test_incomplete_beforeFunction_recordType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
(int, int) f() {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      returnType: RecordTypeAnnotation
        leftParenthesis: (
        positionalFields
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
        rightParenthesis: )
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      returnType: RecordTypeAnnotation
        leftParenthesis: (
        positionalFields
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
        rightParenthesis: )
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

  test_incomplete_beforeFunction_recordType_typeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T<U>
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
(int, int) f() {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: U
        rightBracket: >
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      returnType: RecordTypeAnnotation
        leftParenthesis: (
        positionalFields
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
        rightParenthesis: )
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: U
        rightBracket: >
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      returnType: RecordTypeAnnotation
        leftParenthesis: (
        positionalFields
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
        rightParenthesis: )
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

  test_incomplete_beforeFunction_typeNotName() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T?
//      ^
// [diag.missingIdentifier] Expected an identifier.
main() {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ; <synthetic>
    FunctionDeclaration
      name: main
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

  test_incomplete_beforeFunction_typeParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T<U>
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
main() {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: U
        rightBracket: >
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: U
        rightBracket: >
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      name: main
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

  test_incomplete_beforeFunction_typeParameters_bound() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T<U extends V>
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
main() {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: U
            extendsKeyword: extends
            bound: NamedType
              name: V
        rightBracket: >
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelFunctionDeclaration
      name: main
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: U
            extendsKeyword: extends
            bound: NamedType
              name: V
        rightBracket: >
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      name: main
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

  test_incomplete_beforeGetter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
get g => 0;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelGetterDeclaration
      getKeyword: get
      name: g
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      propertyKeyword: get
      name: g
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  test_incomplete_beforeGetter_recordType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
(int, int) get a => (0, 0);
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelGetterDeclaration
      returnType: RecordTypeAnnotation
        leftParenthesis: (
        positionalFields
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
        rightParenthesis: )
      getKeyword: get
      name: a
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: RecordLiteral
          leftParenthesis: (
          fields2
            IntegerLiteral
              literal: 0
            IntegerLiteral
              literal: 0
          rightParenthesis: )
        semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      returnType: RecordTypeAnnotation
        leftParenthesis: (
        positionalFields
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
        rightParenthesis: )
      propertyKeyword: get
      name: a
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: RecordLiteral
            leftParenthesis: (
            fields
              IntegerLiteral
                literal: 0
              IntegerLiteral
                literal: 0
            rightParenthesis: )
          semicolon: ;
''');
  }

  test_incomplete_beforeGetter_returnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
int get g => 0;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelGetterDeclaration
      returnType: NamedType
        name: int
      getKeyword: get
      name: g
      body: ExpressionFunctionBody
        functionDefinition: =>
        expression2: IntegerLiteral
          literal: 0
        semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: int
      propertyKeyword: get
      name: g
      functionExpression: FunctionExpression
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
''');
  }

  test_incomplete_beforeMixin_base() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
base mixin M {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    MixinDeclaration2
      baseKeyword: base
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    MixinDeclaration
      baseKeyword: base
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeMixin_base_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
base mixin M {}
// [diag.missingIdentifier][column 1][length 4] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    MixinDeclaration2
      baseKeyword: base
      mixinKeyword: mixin
      name: M
      body: BlockInstanceDeclarationBody
        leftBracket: {
        rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    MixinDeclaration
      baseKeyword: base
      mixinKeyword: mixin
      name: M
      body: BlockClassBody
        leftBracket: {
        rightBracket: }
''');
  }

  test_incomplete_beforeSetter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
set s(int _) {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelSetterDeclaration
      setKeyword: set
      name: s
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            type: NamedType
              name: int
            name: _
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      propertyKeyword: set
      name: s
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: int
            name: _
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  test_incomplete_beforeSetter_returnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
void set s(int _) {}
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelSetterDeclaration
      returnType: NamedType
        name: void
      setKeyword: set
      name: s
      formalParameters: FormalParameterList
        leftParenthesis: (
        requiredPositionalFormalParameters
          RegularFormalParameter
            type: NamedType
              name: int
            name: _
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    FunctionDeclaration
      returnType: NamedType
        name: void
      propertyKeyword: set
      name: s
      functionExpression: FunctionExpression
        formalParameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: int
            name: _
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
''');
  }

  test_incomplete_beforeVariable_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
final x = 0;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: final
      variables
        TopLevelVariable
          name: x
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: final
        variables
          VariableDeclaration
            name: x
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  test_incomplete_beforeVariable_late() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
late int x;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      lateKeyword: late
      type: NamedType
        name: int
      variables
        TopLevelVariable
          name: x
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        lateKeyword: late
        type: NamedType
          name: int
        variables
          VariableDeclaration
            name: x
      semicolon: ;
''');
  }

  test_incomplete_beforeVariable_late_noType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef
late int x = 0;
// [diag.missingIdentifier][column 1][length 4] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      lateKeyword: late
      type: NamedType
        name: int
      variables
        TopLevelVariable
          name: x
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        lateKeyword: late
        type: NamedType
          name: int
        variables
          VariableDeclaration
            name: x
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  test_incomplete_beforeVariable_recordType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
(int, int) x = (1, 2);
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      type: RecordTypeAnnotation
        leftParenthesis: (
        positionalFields
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
          RecordTypeAnnotationPositionalField
            type: NamedType
              name: int
        rightParenthesis: )
      variables
        TopLevelVariable
          name: x
          equals: =
          initializer: RecordLiteral
            leftParenthesis: (
            fields2
              IntegerLiteral
                literal: 1
              IntegerLiteral
                literal: 2
            rightParenthesis: )
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: RecordTypeAnnotation
          leftParenthesis: (
          positionalFields
            RecordTypeAnnotationPositionalField
              type: NamedType
                name: int
            RecordTypeAnnotationPositionalField
              type: NamedType
                name: int
          rightParenthesis: )
        variables
          VariableDeclaration
            name: x
            equals: =
            initializer: RecordLiteral
              leftParenthesis: (
              fields
                IntegerLiteral
                  literal: 1
                IntegerLiteral
                  literal: 2
              rightParenthesis: )
      semicolon: ;
''');
  }

  test_incomplete_beforeVariable_type() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
int x = 0;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      type: NamedType
        name: int
      variables
        TopLevelVariable
          name: x
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: NamedType
          name: int
        variables
          VariableDeclaration
            name: x
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  test_incomplete_beforeVariable_type_generic() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
List<int> x = [];
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      type: NamedType
        name: List
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
          rightBracket: >
      variables
        TopLevelVariable
          name: x
          equals: =
          initializer: ListLiteral
            leftBracket: [
            rightBracket: ]
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        type: NamedType
          name: List
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: int
            rightBracket: >
        variables
          VariableDeclaration
            name: x
            equals: =
            initializer: ListLiteral
              leftBracket: [
              rightBracket: ]
      semicolon: ;
''');
  }

  test_incomplete_beforeVariable_var() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
var x = 0;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: x
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: T
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: x
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  test_incomplete_end_builtInName_late() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef late
//      ^^^^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: late
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: late
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ; <synthetic>
''');
  }

  test_incomplete_end_typeNotName_nullable() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T?
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ; <synthetic>
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ; <synthetic>
''');
  }

  test_incomplete_end_typeNotName_void() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef void
//      ^^^^
// [diag.missingIdentifier] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: void
      semicolon: ; <synthetic>
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: void
      semicolon: ; <synthetic>
''');
  }

  test_incomplete_semicolon_beforeRemoveOldFunctionSyntax() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
typedef T;
//       ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    FunctionTypeAlias2
      typedefKeyword: typedef
      name: T
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      semicolon: ;
  declarations(v1)
    FunctionTypeAlias
      typedefKeyword: typedef
      name: T
      parameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      semicolon: ;
''');
  }

  test_incomplete_semicolon_builtInName_late() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef late;
//      ^^^^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: late
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: late
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ;
''');
  }

  test_incomplete_semicolon_pseudoKeywordName_sealed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef sealed;
//      ^^^^^^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: sealed
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: sealed
      equals: = <synthetic>
      type: NamedType
        name: <empty> <synthetic>
      semicolon: ;
''');
  }

  test_incomplete_semicolon_typeNotName_beforeRemoveOldFunctionSyntax() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
typedef T?;
//      ^
// [diag.expectedToken] Expected to find ';'.
//       ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
//        ^
// [diag.unexpectedToken] Unexpected text ';'.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    FunctionTypeAlias2
      typedefKeyword: typedef
      name: T
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      semicolon: ; <synthetic>
  declarations(v1)
    FunctionTypeAlias
      typedefKeyword: typedef
      name: T
      parameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      semicolon: ; <synthetic>
''');
  }

  test_incomplete_semicolon_typeNotName_nullable() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef T?;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: T
        question: ?
      semicolon: ;
''');
  }

  test_incomplete_semicolon_typeNotName_prefixed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef a.B;
//      ^
// [diag.missingIdentifier] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        importPrefix: ImportPrefixReference
          name: a
          period: .
        name: B
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        importPrefix: ImportPrefixReference
          name: a
          period: .
        name: B
      semicolon: ;
''');
  }

  test_incomplete_semicolon_typeNotName_void() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef void;
//      ^^^^
// [diag.missingIdentifier] Expected an identifier.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    GenericTypeAlias2
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: void
      semicolon: ;
  declarations(v1)
    GenericTypeAlias
      typedefKeyword: typedef
      name: <empty> <synthetic>
      equals: = <synthetic>
      type: NamedType
        name: void
      semicolon: ;
''');
  }

  test_missingParameterList() {
    parseTestCodeWithDiagnostics(r'''
typedef int F;
//          ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');
  }

  test_missingParameterList_beforeRemoveOldFunctionSyntax() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
typedef int F;
//           ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    FunctionTypeAlias2
      typedefKeyword: typedef
      returnType: NamedType
        name: int
      name: F
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      semicolon: ;
  declarations(v1)
    FunctionTypeAlias
      typedefKeyword: typedef
      returnType: NamedType
        name: int
      name: F
      parameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      semicolon: ;
''');
  }

  test_missingParameterList_noReturnType() {
    parseTestCodeWithDiagnostics(r'''
typedef F;
//      ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');
  }

  test_missingParameterList_noSemicolon() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef int F
//          ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
var v = 0;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  declarations2
    FunctionTypeAlias2
      typedefKeyword: typedef
      returnType: NamedType
        name: int
      name: F
      formalParameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        TopLevelVariable
          name: v
          equals: =
          initializer: IntegerLiteral
            literal: 0
      semicolon: ;
  declarations(v1)
    FunctionTypeAlias
      typedefKeyword: typedef
      returnType: NamedType
        name: int
      name: F
      parameters: FormalParameterList
        leftParenthesis: ( <synthetic>
        rightParenthesis: ) <synthetic>
      semicolon: ; <synthetic>
    TopLevelVariableDeclaration
      variables: VariableDeclarationList
        keyword: var
        variables
          VariableDeclaration
            name: v
            equals: =
            initializer: IntegerLiteral
              literal: 0
      semicolon: ;
''');
  }

  test_missingParameterList_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
typedef int F<T>;
//          ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');
  }

  test_missingRightParenthesis() {
    parseTestCodeWithDiagnostics(r'''
typedef int F(String s;
//          ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
  }

  test_missingSemicolon() {
    parseTestCodeWithDiagnostics(r'''
typedef int F(String s)
//          ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
//                    ^
// [diag.expectedToken] Expected to find ';'.
var v = 0;
''');
  }

  test_name_typeName() {
    parseTestCodeWithDiagnostics(r'''
typedef int (String s);
//      ^^^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');
  }

  test_noReturnType() {
    parseTestCodeWithDiagnostics(r'''
typedef F(String s);
//      ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');
  }

  test_returnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef int F(String s);
//          ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');

    var node = parseResult.findNode.functionTypeAlias('F');
    assertParsedNodeText(node, r'''
FunctionTypeAlias2
  typedefKeyword: typedef
  returnType: NamedType
    name: int
  name: F
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: String
        name: s
    rightParenthesis: )
  semicolon: ;
V1: FunctionTypeAlias
  typedefKeyword: typedef
  returnType: NamedType
    name: int
  name: F
  parameters: FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: String
      name: s
    rightParenthesis: )
  semicolon: ;
''');
  }

  test_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
typedef T F<T>(T t);
//        ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');
  }
}
