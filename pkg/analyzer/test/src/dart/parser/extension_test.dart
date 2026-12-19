// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../diagnostics/parser_diagnostics.dart';
import '../resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExtensionDeclarationParserTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ExtensionDeclarationParserTest extends ParserDiagnosticsTest {
  test_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_augment_generic() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E<T> {}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
    rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
    rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_augment_onClause() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E on int {}
//                  ^^
// [diag.extensionAugmentationHasOnClause] Extension augmentations can't have 'on' clauses.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_augment_unnamed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension {}
// [diag.extensionAugmentationWithoutName][column 1][length 7] An extension augmentation must have a name.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_body_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension E on int {
  int get foo => 0;
}
''');
    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      GetterDeclaration
        returnType: NamedType
          name: int
        getKeyword: get
        name: foo
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: IntegerLiteral
            literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        returnType: NamedType
          name: int
        propertyKeyword: get
        name: foo
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_body_method() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension E on int {
  void foo() {}
}
''');
    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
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
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    members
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

  test_body_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension E on int {
  set foo(int _) {}
}
''');
    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      SetterDeclaration
        setKeyword: set
        name: foo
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
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        propertyKeyword: set
        name: foo
        parameters: FormalParameterList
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
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_augment() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  augment factory named() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        augmentKeyword: augment
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        augmentKeyword: augment
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_augment_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  augment factory named() => throw 0;
//        ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory named() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory named() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory named() => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory named();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory named();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory named() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory named() = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory named();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory named();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory named() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory named() = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_static() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  static factory named() => throw 0;
//^^^^^^
// [diag.extraneousModifier] Can't have modifier 'static' here.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_static_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  static factory named() => throw 0;
//^^^^^^
// [diag.extraneousModifier] Can't have modifier 'static' here.
//       ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_typeParameters() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory named<T>() => throw 0;
//             ^^^
// [diag.typeParameterOnConstructor] Constructors can't have type parameters.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_named_typeParameters_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory named<T>() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//             ^^^
// [diag.typeParameterOnConstructor] Constructors can't have type parameters.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory new() => throw 0;
//        ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory new() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//        ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory new() => throw 0;
//              ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory new() => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//              ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory new();
//                       ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory new();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//                       ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory new();
//              ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory new();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//              ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory new() = B;
//              ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory new() = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//              ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory new();
//                 ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory new();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//                 ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory new();
//        ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory new();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//        ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory new() = B;
//        ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_new_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory new() = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//        ^^^
// [diag.factoryConstructorNewName] Factory constructors can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A() => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory A();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory A();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A() = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory A();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory A();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtended_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A() = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: E
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: E
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: E
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: E
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E() => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory E();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        name: E
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        name: E
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory E();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: E
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: E
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: E
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        name: E
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E() = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory E();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        name: E
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        name: E
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory E();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: E
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: E
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        name: E
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        name: E
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_sameAsExtension_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E() = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory () => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory () => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory () => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory () => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory ();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory ();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory ();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory ();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory () = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory () = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory ();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory ();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory ();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory ();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory () = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_factoryHead_unnamed_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory () = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new named() {}
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new named() {}
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new named() {}
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new named() {}
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const new named();
//               ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const new named();
//               ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new named() : assert(true);
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new named() : assert(true);
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new named() : assert(true) {}
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new named() : assert(true) {}
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new named();
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new named();
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new named() : this.other();
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new named() : this.other();
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external new named();
//         ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external new named();
//         ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new named() : assert(true);
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new named() : assert(true);
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new named() : assert(true) {}
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new named() : assert(true) {}
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new named();
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new named();
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new named() : this.other();
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_named_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new named() : this.other();
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new new() {}
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new new() {}
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new new() {}
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new new() {}
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const new new();
//               ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//                   ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const new new();
//               ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//                   ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new new() : assert(true);
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new new() : assert(true);
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new new() : assert(true) {}
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new new() : assert(true) {}
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new new();
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new new();
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new new() : this.other();
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new new() : this.other();
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//          ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external new new();
//         ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//             ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external new new();
//         ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//             ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new new() : assert(true);
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new new() : assert(true);
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new new() : assert(true) {}
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new new() : assert(true) {}
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new new();
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new new();
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new new() : this.other();
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_new_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new new() : this.other();
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
//    ^^^
// [diag.newConstructorNewName] Constructors declared with the 'new' keyword can't be named 'new'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new() {}
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new() {}
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new() {}
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new() {}
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const new();
//               ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const new();
//               ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new() : assert(true);
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new() : assert(true);
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new() : assert(true) {}
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new() : assert(true) {}
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new();
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new();
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const new() : this.other();
//      ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const new() : this.other();
//      ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external new();
//         ^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external new();
//         ^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new() : assert(true);
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new() : assert(true);
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new() : assert(true) {}
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new() : assert(true) {}
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new();
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new();
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  new() : this.other();
//^^^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_newHead_unnamed_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  new() : this.other();
//^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A.named() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: A
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A.named() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A.named() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: A
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A.named() => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory A.named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        typeName: A
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory A.named();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A.named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: A
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A.named();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A.named() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: A
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A.named() = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory A.named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        typeName: A
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory A.named();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A.named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: A
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A.named();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A.named() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: A
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_named_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A.named() = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A.new() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: A
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A.new() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A.new() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: A
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A.new() => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory A.new();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        typeName: A
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory A.new();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A.new();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: A
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A.new();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory A.new() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: A
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory A.new() = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory A.new();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        typeName: A
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory A.new();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A.new();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: A
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A.new();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory A.new() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: A
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: A
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_factory_new_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory A.new() = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.named() {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.named() {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.named() {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.named() {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const A.named();
//               ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const A.named();
//               ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.named() : assert(true);
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.named() : assert(true);
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.named() : assert(true) {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.named() : assert(true) {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.named();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.named();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.named() : this.other();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.named() : this.other();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external A.named();
//         ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external A.named();
//         ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.named() : assert(true);
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.named() : assert(true);
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.named() : assert(true) {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.named() : assert(true) {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.named();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.named();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.named() : this.other();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_named_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.named() : this.other();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.new() {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.new() {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.new() {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.new() {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const A.new();
//               ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const A.new();
//               ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.new() : assert(true);
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.new() : assert(true);
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.new() : assert(true) {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.new() : assert(true) {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.new();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.new();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A.new() : this.other();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A.new() : this.other();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external A.new();
//         ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external A.new();
//         ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.new() : assert(true);
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.new() : assert(true);
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.new() : assert(true) {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.new() : assert(true) {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.new();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.new();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A.new() : this.other();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_new_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A.new() : this.other();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A() {}
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        name: A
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

  test_constructor_typeName_extended_unnamed_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A() {}
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        name: A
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

  test_constructor_typeName_extended_unnamed_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A() {}
//^^^^^
// [diag.constMethod] Getters, setters and methods can't be declared to be 'const'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        name: A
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

  test_constructor_typeName_extended_unnamed_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A() {}
//^^^^^
// [diag.constMethod] Getters, setters and methods can't be declared to be 'const'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        name: A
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

  test_constructor_typeName_extended_unnamed_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const A();
//         ^^^^^
// [diag.constMethod] Getters, setters and methods can't be declared to be 'const'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        externalKeyword: external
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        externalKeyword: external
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const A();
//         ^^^^^
// [diag.constMethod] Getters, setters and methods can't be declared to be 'const'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        externalKeyword: external
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        externalKeyword: external
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A() : assert(true);
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A() : assert(true);
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A() : assert(true) {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A() : assert(true) {}
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A();
//^^^^^
// [diag.constMethod] Getters, setters and methods can't be declared to be 'const'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A();
//^^^^^
// [diag.constMethod] Getters, setters and methods can't be declared to be 'const'.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const A() : this.other();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const A() : this.other();
//      ^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external A();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        externalKeyword: external
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        externalKeyword: external
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external A();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        externalKeyword: external
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        externalKeyword: external
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A() : assert(true);
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A() : assert(true);
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A() : assert(true) {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A() : assert(true) {}
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        name: A
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        name: A
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  A() : this.other();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extended_unnamed_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  A() : this.other();
//^
// [diag.invalidConstructorName] The name of a constructor must match the name of the enclosing class.
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E.named() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: E
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E.named() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E.named() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: E
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E.named() => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory E.named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        typeName: E
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory E.named();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E.named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: E
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E.named();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E.named() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: E
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E.named() = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory E.named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        typeName: E
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory E.named();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E.named();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: E
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E.named();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E.named() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: E
        period: .
        name: named
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: named
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_named_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E.named() = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E.new() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: E
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E.new() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E.new() => throw 0;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: E
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: ThrowExpression
            throwKeyword: throw
            expression2: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: ThrowExpression
            throwKeyword: throw
            expression: IntegerLiteral
              literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E.new() => throw 0;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const factory E.new();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        typeName: E
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const factory E.new();
//               ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E.new();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: E
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E.new();
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const factory E.new() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: E
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        constKeyword: const
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const factory E.new() = B;
//      ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external factory E.new();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        typeName: E
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        externalKeyword: external
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external factory E.new();
//         ^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E.new();
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: E
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E.new();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  factory E.new() = B;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      InBodyConstructorDeclaration
        factoryKeyword: factory
        typeName: E
        period: .
        name: new
        formalParameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        factoryRedirectionTarget: ConstructorReference2
          typeReference: ConstructorTypeReference
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    members
      ConstructorDeclaration
        factoryKeyword: factory
        typeName: SimpleIdentifier
          token: E
        period: .
        name: new
        parameters: FormalParameterList
          leftParenthesis: (
          rightParenthesis: )
        separator: =
        redirectedConstructor: ConstructorName
          type: NamedType
            name: B
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_factory_new_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  factory E.new() = B;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.named() {}
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.named() {}
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.named() {}
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.named() {}
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const E.named();
//               ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const E.named();
//               ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.named() : assert(true);
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.named() : assert(true);
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.named() : assert(true) {}
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.named() : assert(true) {}
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.named();
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.named();
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.named() : this.other();
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.named() : this.other();
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external E.named();
//         ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external E.named();
//         ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.named() : assert(true);
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.named() : assert(true);
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.named() : assert(true) {}
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.named() : assert(true) {}
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.named();
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.named();
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.named() : this.other();
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_named_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.named() : this.other();
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.new() {}
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.new() {}
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.new() {}
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.new() {}
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const E.new();
//               ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const E.new();
//               ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.new() : assert(true);
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.new() : assert(true);
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.new() : assert(true) {}
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.new() : assert(true) {}
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.new();
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.new();
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E.new() : this.other();
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E.new() : this.other();
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external E.new();
//         ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external E.new();
//         ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.new() : assert(true);
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.new() : assert(true);
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.new() : assert(true) {}
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.new() : assert(true) {}
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.new();
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.new();
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E.new() : this.other();
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_new_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E.new() : this.other();
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E() {}
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E() {}
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E() {}
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E() {}
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external const E();
//               ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external const E();
//               ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E() : assert(true);
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E() : assert(true);
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E() : assert(true) {}
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E() : assert(true) {}
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E();
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E();
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  const E() : this.other();
//      ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_const_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  const E() : this.other();
//      ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_external() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  external E();
//         ^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_external_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  external E();
//         ^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_initializers() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E() : assert(true);
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_initializers_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E() : assert(true);
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_initializers_body() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E() : assert(true) {}
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_initializers_body_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E() : assert(true) {}
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_noBody() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E();
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_noBody_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E();
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_redirecting() {
    var parseResult = parseTestCodeWithDiagnostics('''
extension E on A {
  E() : this.other();
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_constructor_typeName_extension_unnamed_redirecting_beforeStaticExtensions() {
    var parseResult = parseTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E on A {
  E() : this.other();
//^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_declaration_emptyBody() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension E on int;
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: SemicolonInstanceDeclarationBody
    semicolon: ;
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: EmptyClassBody
    semicolon: ;
''');
  }

  test_emptyBody_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
extension E on int;
//                ^
// [diag.experimentNotEnabled] This requires the 'primary-constructors' language feature to be enabled.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: SemicolonInstanceDeclarationBody
    semicolon: ;
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: E
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: EmptyClassBody
    semicolon: ;
''');
  }

  test_field_augment_static() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment static int x = 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      FieldsDeclaration
        augmentKeyword: augment
        staticKeyword: static
        type: NamedType
          name: int
        variables
          Field
            name: x
            equals: =
            initializer: IntegerLiteral
              literal: 0
        semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      FieldDeclaration
        augmentKeyword: augment
        staticKeyword: static
        fields: VariableDeclarationList
          type: NamedType
            name: int
          variables
            VariableDeclaration
              name: x
              equals: =
              initializer: IntegerLiteral
                literal: 0
        semicolon: ;
    rightBracket: }
''');
  }

  test_field_augment_static_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment static final int x = 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      FieldsDeclaration
        augmentKeyword: augment
        staticKeyword: static
        constFinalOrVarKeyword: final
        type: NamedType
          name: int
        variables
          Field
            name: x
            equals: =
            initializer: IntegerLiteral
              literal: 0
        semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      FieldDeclaration
        augmentKeyword: augment
        staticKeyword: static
        fields: VariableDeclarationList
          keyword: final
          type: NamedType
            name: int
          variables
            VariableDeclaration
              name: x
              equals: =
              initializer: IntegerLiteral
                literal: 0
        semicolon: ;
    rightBracket: }
''');
  }

  test_field_static_final_late() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension on int {
  static final late int x = 0;
//             ^^^^
// [diag.modifierOutOfOrder] The modifier 'late' should be before the modifier 'final'.
}
''');

    var node = parseResult.findNode.singleFieldsDeclaration;
    assertParsedNodeText(node, r'''
FieldsDeclaration
  staticKeyword: static
  lateKeyword: late
  constFinalOrVarKeyword: final
  type: NamedType
    name: int
  variables
    Field
      name: x
      equals: =
      initializer: IntegerLiteral
        literal: 0
  semicolon: ;
V1: FieldDeclaration
  staticKeyword: static
  fields: VariableDeclarationList
    lateKeyword: late
    keyword: final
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

  test_getter_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment int get foo => 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      GetterDeclaration
        augmentKeyword: augment
        returnType: NamedType
          name: int
        getKeyword: get
        name: foo
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: IntegerLiteral
            literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        augmentKeyword: augment
        returnType: NamedType
          name: int
        propertyKeyword: get
        name: foo
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_getter_augment_static() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment static int get foo => 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      GetterDeclaration
        augmentKeyword: augment
        staticKeyword: static
        returnType: NamedType
          name: int
        getKeyword: get
        name: foo
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: IntegerLiteral
            literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        augmentKeyword: augment
        modifierKeyword: static
        returnType: NamedType
          name: int
        propertyKeyword: get
        name: foo
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_method_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment void foo() {}
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        augmentKeyword: augment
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
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        augmentKeyword: augment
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

  test_method_augment_static() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment static void foo() {}
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      MethodDeclaration2
        augmentKeyword: augment
        staticKeyword: static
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
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        augmentKeyword: augment
        modifierKeyword: static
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

  void test_onClause_recordType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension E on (int, int) {}
''');

    var node = parseResult.findNode.extensionDeclaration('extension E');
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension @0
  name: E @10
  onClause: ExtensionOnClause
    onKeyword: on @12
    extendedType: RecordTypeAnnotation
      leftParenthesis: ( @15
      positionalFields
        RecordTypeAnnotationPositionalField
          type: NamedType
            name: int @16
        RecordTypeAnnotationPositionalField
          type: NamedType
            name: int @21
      rightParenthesis: ) @24
  body: BlockInstanceDeclarationBody
    leftBracket: { @26
    rightBracket: } @27
V1: ExtensionDeclaration
  extensionKeyword: extension @0
  name: E @10
  onClause: ExtensionOnClause
    onKeyword: on @12
    extendedType: RecordTypeAnnotation
      leftParenthesis: ( @15
      positionalFields
        RecordTypeAnnotationPositionalField
          type: NamedType
            name: int @16
        RecordTypeAnnotationPositionalField
          type: NamedType
            name: int @21
      rightParenthesis: ) @24
  body: BlockClassBody
    leftBracket: { @26
    rightBracket: } @27
''', withOffsets: true);
  }

  test_operator_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment int operator+(int other) => 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      OperatorDeclaration
        augmentKeyword: augment
        returnType: NamedType
          name: int
        operatorKeyword: operator
        operator: +
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: int
              name: other
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression2: IntegerLiteral
            literal: 0
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        augmentKeyword: augment
        returnType: NamedType
          name: int
        operatorKeyword: operator
        name: +
        parameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: int
            name: other
          rightParenthesis: )
        body: ExpressionFunctionBody
          functionDefinition: =>
          expression: IntegerLiteral
            literal: 0
          semicolon: ;
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_formalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension const A() on int {}
//        ^^^^^
// [diag.extensionPrimaryConstructor] Extensions can't have primary constructors.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_formalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
extension const A() on int {}
//        ^^^^^
// [diag.unexpectedToken] Unexpected text 'const'.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_noFormalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension const A on int {}
//        ^^^^^
// [diag.extensionPrimaryConstructor] Extensions can't have primary constructors.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_noFormalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
extension const A on int {}
//        ^^^^^
// [diag.unexpectedToken] Unexpected text 'const'.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_periodName_formalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension const A.name() on int {}
//        ^^^^^
// [diag.extensionPrimaryConstructor] Extensions can't have primary constructors.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_periodName_formalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
extension const A.name() on int {}
//        ^^^^^
// [diag.unexpectedToken] Unexpected text 'const'.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_typeName_formalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension A() on int {}
//         ^
// [diag.extensionPrimaryConstructor] Extensions can't have primary constructors.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_typeName_formalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
extension A() on int {}
//         ^
// [diag.unexpectedToken] Unexpected text '('.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_typeName_periodName_formalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension A.name() on int {}
//         ^
// [diag.extensionPrimaryConstructor] Extensions can't have primary constructors.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_typeName_periodName_formalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
extension A.name() on int {}
//         ^
// [diag.unexpectedToken] Unexpected text '.'.
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructorBody() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension A on int {
  this;
}
''');

    var node = parseResult.findNode.singleExtensionDeclaration;
    assertParsedNodeText(node, r'''
ExtensionDeclaration2
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      PrimaryConstructorBody2
        thisKeyword: this
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: ExtensionDeclaration
  extensionKeyword: extension
  name: A
  onClause: ExtensionOnClause
    onKeyword: on
    extendedType: NamedType
      name: int
  body: BlockClassBody
    leftBracket: {
    members
      PrimaryConstructorBody
        thisKeyword: this
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
''');
  }

  test_setter_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment set foo(int x) {}
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      SetterDeclaration
        augmentKeyword: augment
        setKeyword: set
        name: foo
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: int
              name: x
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        augmentKeyword: augment
        propertyKeyword: set
        name: foo
        parameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: int
            name: x
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    rightBracket: }
''');
  }

  test_setter_augment_static() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment extension E {
  augment static set foo(int x) {}
}
''');
    assertParsedNodeText(parseResult.findNode.singleExtensionDeclaration, r'''
ExtensionDeclaration2
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      SetterDeclaration
        augmentKeyword: augment
        staticKeyword: static
        setKeyword: set
        name: foo
        formalParameters: FormalParameterList
          leftParenthesis: (
          requiredPositionalFormalParameters
            RegularFormalParameter
              type: NamedType
                name: int
              name: x
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    rightBracket: }
V1: ExtensionDeclaration
  augmentKeyword: augment
  extensionKeyword: extension
  name: E
  body: BlockClassBody
    leftBracket: {
    members
      MethodDeclaration
        augmentKeyword: augment
        modifierKeyword: static
        propertyKeyword: set
        name: foo
        parameters: FormalParameterList
          leftParenthesis: (
          parameter: RegularFormalParameter
            type: NamedType
              name: int
            name: x
          rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            rightBracket: }
    rightBracket: }
''');
  }
}
