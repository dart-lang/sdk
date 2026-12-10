// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../diagnostics/parser_diagnostics.dart';
import '../resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MixinDeclarationParserTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class MixinDeclarationParserTest extends ParserDiagnosticsTest {
  test_augment_implementsClause() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M implements B {}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  implementsClause: ImplementsClause
    implementsKeyword: implements
    interfaces
      NamedType
        name: B
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  implementsClause: ImplementsClause
    implementsKeyword: implements
    interfaces
      NamedType
        name: B
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_augment_onClause() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M on A {}
//              ^^
// [diag.mixinAugmentationHasOnClause] Mixin augmentations can't have 'on' clauses.
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  onClause: MixinOnClause
    onKeyword: on
    superclassConstraints
      NamedType
        name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  onClause: MixinOnClause
    onKeyword: on
    superclassConstraints
      NamedType
        name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_augment_typeParameters_withBound() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M<T extends int> {}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
        extendsKeyword: extends
        bound: NamedType
          name: int
    rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
        extendsKeyword: extends
        bound: NamedType
          name: int
    rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_blockBody_constructor_named() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin A {
  A.named();
//^
// [diag.mixinDeclaresConstructor] Mixins can't declare constructors.
}
''');

    // Mixins cannot have constructors.
    // So, we don't put them into AST at all.
    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_blockBody_field() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin M {
  static final int F = 0;
}
''');
    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      FieldsDeclaration
        staticKeyword: static
        constFinalOrVarKeyword: final
        type: NamedType
          name: int
        variables
          Field
            name: F
            equals: =
            initializer: IntegerLiteral
              literal: 0
        semicolon: ;
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
  body: BlockClassBody
    leftBracket: {
    members
      FieldDeclaration
        staticKeyword: static
        fields: VariableDeclarationList
          keyword: final
          type: NamedType
            name: int
          variables
            VariableDeclaration
              name: F
              equals: =
              initializer: IntegerLiteral
                literal: 0
        semicolon: ;
    rightBracket: }
''');
  }

  test_blockBody_getter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin M {
  int get foo => 0;
}
''');
    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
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

  test_blockBody_method() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin M {
  void foo() {}
}
''');
    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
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

  test_blockBody_primaryConstructorBody() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin A {
  this;
}
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      PrimaryConstructorBody2
        thisKeyword: this
        body: EmptyFunctionBody
          semicolon: ;
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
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

  test_blockBody_setter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin M {
  set foo(int _) {}
}
''');
    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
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

  test_emptyBody() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin M;
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
  body: SemicolonInstanceDeclarationBody
    semicolon: ;
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
  body: EmptyClassBody
    semicolon: ;
''');
  }

  test_emptyBody_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
mixin M;
//     ^
// [diag.experimentNotEnabled] This requires the 'primary-constructors' language feature to be enabled.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
  body: SemicolonInstanceDeclarationBody
    semicolon: ;
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
  body: EmptyClassBody
    semicolon: ;
''');
  }

  test_field_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M {
  augment int x = 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  body: BlockInstanceDeclarationBody
    leftBracket: {
    members
      FieldsDeclaration
        augmentKeyword: augment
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  body: BlockClassBody
    leftBracket: {
    members
      FieldDeclaration
        augmentKeyword: augment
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

  test_field_augment_static() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M {
  augment static int x = 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
augment mixin M {
  augment static final int x = 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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

  test_field_final_late() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin M {
  final late int x;
//      ^^^^
// [diag.modifierOutOfOrder] The modifier 'late' should be before the modifier 'final'.
}
''');

    var node = parseResult.findNode.singleFieldsDeclaration;
    assertParsedNodeText(node, r'''
FieldsDeclaration
  lateKeyword: late
  constFinalOrVarKeyword: final
  type: NamedType
    name: int
  variables
    Field
      name: x
  semicolon: ;
V1: FieldDeclaration
  fields: VariableDeclarationList
    lateKeyword: late
    keyword: final
    type: NamedType
      name: int
    variables
      VariableDeclaration
        name: x
  semicolon: ;
''');
  }

  test_getter_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M {
  augment int get foo => 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
augment mixin M {
  augment static int get foo => 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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

  void test_implementsClause_recordType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class C {}
mixin M on C implements A, (int, int), B {}
//                         ^^^^^^^^^^
// [diag.expectedNamedTypeImplements] Expected the name of a class or mixin.
''');

    var node = parseResult.findNode.mixinDeclaration('mixin M');
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin @11
  name: M @17
  onClause: MixinOnClause
    onKeyword: on @19
    superclassConstraints
      NamedType
        name: C @22
  implementsClause: ImplementsClause
    implementsKeyword: implements @24
    interfaces
      NamedType
        name: A @35
      NamedType
        name: B @50
  body: BlockInstanceDeclarationBody
    leftBracket: { @52
    rightBracket: } @53
V1: MixinDeclaration
  mixinKeyword: mixin @11
  name: M @17
  onClause: MixinOnClause
    onKeyword: on @19
    superclassConstraints
      NamedType
        name: C @22
  implementsClause: ImplementsClause
    implementsKeyword: implements @24
    interfaces
      NamedType
        name: A @35
      NamedType
        name: B @50
  body: BlockClassBody
    leftBracket: { @52
    rightBracket: } @53
''', withOffsets: true);
  }

  test_method_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M {
  augment void foo() {}
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
augment mixin M {
  augment static void foo() {}
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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

  void test_modifiers_base() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
/// text
base mixin M {}
''');

    var node = parseResult.findNode.mixinDeclaration('mixin M');
    assertParsedNodeText(node, r'''
MixinDeclaration2
  documentationComment: Comment
    tokens
      /// text
  baseKeyword: base
  mixinKeyword: mixin
  name: M
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  documentationComment: Comment
    tokens
      /// text
  baseKeyword: base
  mixinKeyword: mixin
  name: M
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_modifiers_final() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
final mixin M {}
// [diag.finalMixin][column 1][length 5] A mixin can't be declared 'final'.
''');

    var node = parseResult.findNode.mixinDeclaration('mixin M');
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_modifiers_interface() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
interface mixin M {}
// [diag.interfaceMixin][column 1][length 9] A mixin can't be declared 'interface'.
''');

    var node = parseResult.findNode.mixinDeclaration('mixin M');
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_modifiers_sealed() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
sealed mixin M {}
// [diag.sealedMixin][column 1][length 6] A mixin can't be declared 'sealed'.
''');

    var node = parseResult.findNode.mixinDeclaration('mixin M');
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: M
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: M
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_nameWithTypeParameters_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M<T> {}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
    rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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

  void test_onClause_recordType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin M on A, (int, int), B {}
//            ^^^^^^^^^^
// [diag.expectedNamedTypeOn] Expected the name of a class or mixin.
''');

    var node = parseResult.findNode.mixinDeclaration('mixin M');
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin @0
  name: M @6
  onClause: MixinOnClause
    onKeyword: on @8
    superclassConstraints
      NamedType
        name: A @11
      NamedType
        name: B @26
  body: BlockInstanceDeclarationBody
    leftBracket: { @28
    rightBracket: } @29
V1: MixinDeclaration
  mixinKeyword: mixin @0
  name: M @6
  onClause: MixinOnClause
    onKeyword: on @8
    superclassConstraints
      NamedType
        name: A @11
      NamedType
        name: B @26
  body: BlockClassBody
    leftBracket: { @28
    rightBracket: } @29
''', withOffsets: true);
  }

  test_operator_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M {
  augment int operator+(int other) => 0;
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
mixin const A() {}
//    ^^^^^
// [diag.mixinPrimaryConstructor] Mixins can't have primary constructors.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_formalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
mixin const A() {}
//    ^^^^^
// [diag.unexpectedToken] Unexpected text 'const'.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_noFormalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin const A {}
//    ^^^^^
// [diag.mixinPrimaryConstructor] Mixins can't have primary constructors.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_noFormalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
mixin const A {}
//    ^^^^^
// [diag.unexpectedToken] Unexpected text 'const'.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_periodName_formalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin const A.name() {}
//    ^^^^^
// [diag.mixinPrimaryConstructor] Mixins can't have primary constructors.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_const_typeName_periodName_formalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
mixin const A.name() {}
//    ^^^^^
// [diag.unexpectedToken] Unexpected text 'const'.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_typeName_formalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin A() {}
//     ^
// [diag.mixinPrimaryConstructor] Mixins can't have primary constructors.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_typeName_formalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
mixin A() {}
//     ^
// [diag.unexpectedToken] Unexpected text '('.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_typeName_periodName_formalParameters() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
mixin A.name() {}
//     ^
// [diag.mixinPrimaryConstructor] Mixins can't have primary constructors.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_primaryConstructor_typeName_periodName_formalParameters_beforePrimaryConstructors() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
mixin A.name() {}
//     ^
// [diag.unexpectedToken] Unexpected text '.'.
''');

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  test_setter_augment() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
augment mixin M {
  augment set foo(int x) {}
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
augment mixin M {
  augment static set foo(int x) {}
}
''');
    assertParsedNodeText(parseResult.findNode.singleMixinDeclaration, r'''
MixinDeclaration2
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
V1: MixinDeclaration
  augmentKeyword: augment
  mixinKeyword: mixin
  name: M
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
