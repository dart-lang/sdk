// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../diagnostics/parser_diagnostics.dart';
import '../resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PartOfDirectiveParserTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class PartOfDirectiveParserTest extends ParserDiagnosticsTest {
  test_name() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part of my.library;
//      ^^^^^^^^^^
// [diag.partOfName] The 'part of' directive can't use a name with the enhanced-parts feature.
''');

    var node = parseResult.findNode.singlePartOfDirective;
    assertParsedNodeText(node, r'''
PartOfDirective
  partKeyword: part
  ofKeyword: of
  libraryName: DottedName
    tokens
      my
      .
      library
  semicolon: ;
''');
  }

  test_name_beforeEnhancedParts() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: enhanced-parts
part of my.library;
''');

    var node = parseResult.findNode.singlePartOfDirective;
    assertParsedNodeText(node, r'''
PartOfDirective
  partKeyword: part
  ofKeyword: of
  libraryName: DottedName
    tokens
      my
      .
      library
  semicolon: ;
''');
  }

  test_name_scriptTag() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
part of my.library;
//      ^^^^^^^^^^
// [diag.partOfName] The 'part of' directive can't use a name with the enhanced-parts feature.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      libraryName: DottedName
        tokens
          my
          .
          library
      semicolon: ;
''');
  }

  test_name_scriptTag_beforeEnhancedParts() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
// %before-language-feature: enhanced-parts
part of my.library;
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      libraryName: DottedName
        tokens
          my
          .
          library
      semicolon: ;
''');
  }

  test_uri() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part of 'a.dart';
''');

    var node = parseResult.findNode.singlePartOfDirective;
    assertParsedNodeText(node, r'''
PartOfDirective
  partKeyword: part
  ofKeyword: of
  uri: SimpleStringLiteral
    literal: 'a.dart'
  semicolon: ;
''');
  }

  test_uri_afterDeclaration() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class A {}
part of 'a.dart';
// [diag.directiveAfterDeclaration][column 1][length 4] Directives must appear before any declarations.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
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

  test_uri_afterDeclaration_beforeEnhancedParts() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: enhanced-parts
class A {}
part of 'a.dart';
// [diag.directiveAfterDeclaration][column 1][length 4] Directives must appear before any declarations.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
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

  test_uri_afterDeclaration_scriptTag() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
class A {}
part of 'a.dart';
// [diag.directiveAfterDeclaration][column 1][length 4] Directives must appear before any declarations.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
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

  test_uri_afterExport() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
export 'a.dart';
part of 'b.dart';
// [diag.partOfDirectiveNotFirst][column 1][length 4] The part-of directive must appear before all other directives.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ExportDirective
      exportKeyword: export
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
''');
  }

  test_uri_afterImport() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart';
part of 'b.dart';
// [diag.partOfDirectiveNotFirst][column 1][length 4] The part-of directive must appear before all other directives.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
''');
  }

  test_uri_afterImport_scriptTag() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
import 'a.dart';
part of 'b.dart';
// [diag.partOfDirectiveNotFirst][column 1][length 4] The part-of directive must appear before all other directives.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
''');
  }

  test_uri_afterImportAndDeclaration() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
import 'a.dart';
class A {}
part of 'b.dart';
// [diag.directiveAfterDeclaration][column 1][length 4] Directives must appear before any declarations.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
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

  test_uri_afterLibrary() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
library;
part of 'a.dart';
// [diag.partOfDirectiveNotFirst][column 1][length 4] The part-of directive must appear before all other directives.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    LibraryDirective
      libraryKeyword: library
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  test_uri_afterLibrary_beforeEnhancedParts() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: enhanced-parts
library;
part of 'a.dart';
// [diag.nonPartOfDirectiveInPart][column 1][length 4] The part-of directive must be the only directive in a part.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    LibraryDirective
      libraryKeyword: library
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  test_uri_afterLibrary_scriptTag() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
library my.library;
part of 'a.dart';
// [diag.partOfDirectiveNotFirst][column 1][length 4] The part-of directive must appear before all other directives.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    LibraryDirective
      libraryKeyword: library
      name: DottedName
        tokens
          my
          .
          library
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  test_uri_afterLibraryAndDeclaration() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
library;
class A {}
part of 'a.dart';
// [diag.directiveAfterDeclaration][column 1][length 4] Directives must appear before any declarations.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    LibraryDirective
      libraryKeyword: library
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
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

  test_uri_afterPart() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part 'a.dart';
part of 'b.dart';
// [diag.partOfDirectiveNotFirst][column 1][length 4] The part-of directive must appear before all other directives.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartDirective
      partKeyword: part
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
''');
  }

  test_uri_scriptTag() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
part of 'a.dart';
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  test_uri_scriptTag_beforeEnhancedParts() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
// %before-language-feature: enhanced-parts
part of 'a.dart';
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
''');
  }

  test_uri_scriptTag_beforeImport() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
part of 'a.dart';
import 'b.dart';
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
''');
  }

  test_uri_scriptTag_twoPartOf() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
#! /bin/dart
// [diag.scriptTagInPartFile][column 1][length 12] A part file can't have script tag.
part of 'a.dart';
part of 'b.dart';
// [diag.multiplePartOfDirectives][column 1][length 4] Only one part-of directive may be declared in a file.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  scriptTag: ScriptTag
    scriptTag: #! /bin/dart
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
''');
  }

  test_uri_twoPartOf_afterDeclaration() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part of 'a.dart';
class A {}
part of 'b.dart';
// [diag.multiplePartOfDirectives][column 1][length 4] Only one part-of directive may be declared in a file.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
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

  test_uri_twoPartOf_afterImport() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
part of 'a.dart';
import 'c.dart';
part of 'b.dart';
// [diag.multiplePartOfDirectives][column 1][length 4] Only one part-of directive may be declared in a file.
''');

    var node = parseResult.findNode.unit;
    assertParsedNodeText(node, r'''
CompilationUnit
  directives
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'a.dart'
      semicolon: ;
    ImportDirective
      importKeyword: import
      uri: SimpleStringLiteral
        literal: 'c.dart'
      semicolon: ;
    PartOfDirective
      partKeyword: part
      ofKeyword: of
      uri: SimpleStringLiteral
        literal: 'b.dart'
      semicolon: ;
''');
  }
}
