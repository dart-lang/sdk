// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/src/dart/analysis/experiments.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../src/dart/resolution/node_text_expectations.dart';
import '../src/diagnostics/parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(VarianceParserTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class VarianceParserTest extends ParserDiagnosticsTest {
  final FeatureSet _disabledFeatureSet = FeatureSet.latestLanguageVersion();

  final FeatureSet _enabledFeatureSet = FeatureSet.fromEnableFlags2(
    sdkLanguageVersion: ExperimentStatus.currentVersion,
    flags: [Feature.variance.enableString],
  );

  void test_class_disabled_inBeforeExtends() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class A<in extends Object> { }
//      ^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.
//         ^^^^^^^
// [diag.missingIdentifier] Expected an identifier.
''', featureSet: _disabledFeatureSet);

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: <empty> <synthetic>
          extendsKeyword: extends
          bound: NamedType
            name: Object
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: <empty> <synthetic>
          extendsKeyword: extends
          bound: NamedType
            name: Object
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_disabled_multiple() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''class A<in T, inout U, out V> { }
//      ^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.
//            ^^^^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.
//                     ^^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.''',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
        TypeParameter
          varianceKeyword: inout
          name: U
        TypeParameter
          varianceKeyword: out
          name: V
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
        TypeParameter
          varianceKeyword: inout
          name: U
        TypeParameter
          varianceKeyword: out
          name: V
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_disabled_outAndInoutAsNames() {
    var parseResult = parseTestCodeWithDiagnostics(
      'class A<out, inout> { }',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: out
        TypeParameter
          name: inout
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: out
        TypeParameter
          name: inout
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_disabled_outAndInoutAsNamesWithBounds() {
    var parseResult = parseTestCodeWithDiagnostics(
      'class A<out extends Object, inout extends num> { }',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: out
          extendsKeyword: extends
          bound: NamedType
            name: Object
        TypeParameter
          name: inout
          extendsKeyword: extends
          bound: NamedType
            name: num
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: out
          extendsKeyword: extends
          bound: NamedType
            name: Object
        TypeParameter
          name: inout
          extendsKeyword: extends
          bound: NamedType
            name: num
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_disabled_single() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''class A<out T> { }
//      ^^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.''',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: out
          name: T
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: out
          name: T
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_enabled_metadataBeforeVariance() {
    var parseResult = parseTestCodeWithDiagnostics(
      'class A<@meta @Foo<int>(0) out T> { }',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          metadata
            Annotation
              atSign: @
              expression: ParsedUnqualifiedName
                name: meta
            Annotation
              atSign: @
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  qualifier: ConstructorQualifier
                    name: Foo
                    typeArguments: TypeArgumentList
                      leftBracket: <
                      arguments
                        NamedType
                          name: int
                      rightBracket: >
                argumentList: ArgumentList
                  leftParenthesis: (
                  arguments2
                    IntegerLiteral
                      literal: 0
                  rightParenthesis: )
          varianceKeyword: out
          name: T
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          metadata
            Annotation
              atSign: @
              name: SimpleIdentifier
                token: meta
            Annotation
              atSign: @
              name: SimpleIdentifier
                token: Foo
              typeArguments: TypeArgumentList
                leftBracket: <
                arguments
                  NamedType
                    name: int
                rightBracket: >
              arguments: ArgumentList
                leftParenthesis: (
                arguments
                  IntegerLiteral
                    literal: 0
                rightParenthesis: )
          varianceKeyword: out
          name: T
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_enabled_multiple() {
    var parseResult = parseTestCodeWithDiagnostics(
      'class A<in T, inout U, out V, W> { }',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
        TypeParameter
          varianceKeyword: inout
          name: U
        TypeParameter
          varianceKeyword: out
          name: V
        TypeParameter
          name: W
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
        TypeParameter
          varianceKeyword: inout
          name: U
        TypeParameter
          varianceKeyword: out
          name: V
        TypeParameter
          name: W
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_enabled_multipleVariances() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''class A<in out inout T> { }
//         ^^^
// [diag.multipleVarianceModifiers] Each type parameter can have at most one variance modifier.
//             ^^^^^
// [diag.multipleVarianceModifiers] Each type parameter can have at most one variance modifier.''',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_enabled_multipleVariancesBeforeNameWithBound() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class A<out in out extends Object> { }
//          ^^
// [diag.multipleVarianceModifiers] Each type parameter can have at most one variance modifier.
''', featureSet: _enabledFeatureSet);

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: out
          name: out
          extendsKeyword: extends
          bound: NamedType
            name: Object
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: out
          name: out
          extendsKeyword: extends
          bound: NamedType
            name: Object
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_enabled_outAndInoutAsNames() {
    var parseResult = parseTestCodeWithDiagnostics(
      'class A<out out, inout inout> { }',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: out
          name: out
        TypeParameter
          varianceKeyword: inout
          name: inout
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: out
          name: out
        TypeParameter
          varianceKeyword: inout
          name: inout
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_enabled_outAndInoutAsNamesWithoutModifiers() {
    var parseResult = parseTestCodeWithDiagnostics(
      'class A<out, inout> { }',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: out
        TypeParameter
          name: inout
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: out
        TypeParameter
          name: inout
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_class_enabled_single() {
    var parseResult = parseTestCodeWithDiagnostics(
      'class A<in T> { }',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleClassDeclaration;
    assertParsedNodeText(node, r'''
ClassDeclaration2
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
      rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ClassDeclaration
  classKeyword: class
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
      rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_extensionType_disabled_single() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
extension type A<out T>(Object? it) { }
//               ^^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.
''', featureSet: _disabledFeatureSet);

    var node = parseResult.findNode.singleExtensionTypeDeclaration;
    assertParsedNodeText(node, r'''
ExtensionTypeDeclaration2
  extensionKeyword: extension
  typeKeyword: type
  namePart: PrimaryConstructorDeclaration
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: out
          name: T
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: Object
            question: ?
          name: it
      rightParenthesis: )
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionTypeDeclaration
  extensionKeyword: extension
  typeKeyword: type
  namePart: PrimaryConstructorDeclaration
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: out
          name: T
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: Object
          question: ?
        name: it
      rightParenthesis: )
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_extensionType_enabled_multiple() {
    var parseResult = parseTestCodeWithDiagnostics(
      'extension type A<in T, inout U, out V, W>(Object? it) { }',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleExtensionTypeDeclaration;
    assertParsedNodeText(node, r'''
ExtensionTypeDeclaration2
  extensionKeyword: extension
  typeKeyword: type
  namePart: PrimaryConstructorDeclaration
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
        TypeParameter
          varianceKeyword: inout
          name: U
        TypeParameter
          varianceKeyword: out
          name: V
        TypeParameter
          name: W
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: Object
            question: ?
          name: it
      rightParenthesis: )
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: ExtensionTypeDeclaration
  extensionKeyword: extension
  typeKeyword: type
  namePart: PrimaryConstructorDeclaration
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          varianceKeyword: in
          name: T
        TypeParameter
          varianceKeyword: inout
          name: U
        TypeParameter
          varianceKeyword: out
          name: V
        TypeParameter
          name: W
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: Object
          question: ?
        name: it
      rightParenthesis: )
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_function_disabled() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''void A(in int value) {}
//     ^^
// [diag.expectedIdentifierButGotKeyword] 'in' can't be used as an identifier because it's a keyword.
//        ^^^
// [diag.expectedToken] Expected to find ','.''',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleTopLevelFunctionDeclaration;
    assertParsedNodeText(node, r'''
TopLevelFunctionDeclaration
  returnType: NamedType
    name: void
  name: A
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        name: in
      RegularFormalParameter
        type: NamedType
          name: int
        name: value
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
V1: FunctionDeclaration
  returnType: NamedType
    name: void
  name: A
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        name: in
      parameter: RegularFormalParameter
        type: NamedType
          name: int
        name: value
      rightParenthesis: )
    body: BlockFunctionBody
      block: Block
        leftBracket: {
        rightBracket: }
''');
  }

  void test_function_enabled() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''void A(in int value) {}
//     ^^
// [diag.expectedIdentifierButGotKeyword] 'in' can't be used as an identifier because it's a keyword.
//        ^^^
// [diag.expectedToken] Expected to find ','.''',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleTopLevelFunctionDeclaration;
    assertParsedNodeText(node, r'''
TopLevelFunctionDeclaration
  returnType: NamedType
    name: void
  name: A
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        name: in
      RegularFormalParameter
        type: NamedType
          name: int
        name: value
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
V1: FunctionDeclaration
  returnType: NamedType
    name: void
  name: A
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        name: in
      parameter: RegularFormalParameter
        type: NamedType
          name: int
        name: value
      rightParenthesis: )
    body: BlockFunctionBody
      block: Block
        leftBracket: {
        rightBracket: }
''');
  }

  void test_list_disabled() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''List<out String> stringList = [];
//       ^^^^^^
// [diag.expectedToken] Expected to find ','.''',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleTopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  type: NamedType
    name: List
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: out
        NamedType
          name: String
      rightBracket: >
  variables
    TopLevelVariable
      name: stringList
      equals: =
      initializer: ListLiteral
        leftBracket: [
        rightBracket: ]
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    type: NamedType
      name: List
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: out
          NamedType
            name: String
        rightBracket: >
    variables
      VariableDeclaration
        name: stringList
        equals: =
        initializer: ListLiteral
          leftBracket: [
          rightBracket: ]
  semicolon: ;
''');
  }

  void test_list_enabled() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''List<out String> stringList = [];
//       ^^^^^^
// [diag.expectedToken] Expected to find ','.''',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleTopLevelVariablesDeclaration;
    assertParsedNodeText(node, r'''
TopLevelVariablesDeclaration
  type: NamedType
    name: List
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: out
        NamedType
          name: String
      rightBracket: >
  variables
    TopLevelVariable
      name: stringList
      equals: =
      initializer: ListLiteral
        leftBracket: [
        rightBracket: ]
  semicolon: ;
V1: TopLevelVariableDeclaration
  variables: VariableDeclarationList
    type: NamedType
      name: List
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: out
          NamedType
            name: String
        rightBracket: >
    variables
      VariableDeclaration
        name: stringList
        equals: =
        initializer: ListLiteral
          leftBracket: [
          rightBracket: ]
  semicolon: ;
''');
  }

  void test_mixin_disabled_multiple() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''mixin A<inout T, out U> { }
//      ^^^^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.
//               ^^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.''',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        varianceKeyword: inout
        name: T
      TypeParameter
        varianceKeyword: out
        name: U
    rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        varianceKeyword: inout
        name: T
      TypeParameter
        varianceKeyword: out
        name: U
    rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_mixin_disabled_single() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''mixin A<inout T> { }
//      ^^^^^
// [diag.experimentNotEnabledOffByDefault] This requires the experimental 'variance' language feature to be enabled.''',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        varianceKeyword: inout
        name: T
    rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        varianceKeyword: inout
        name: T
    rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_mixin_enabled_single() {
    var parseResult = parseTestCodeWithDiagnostics(
      'mixin A<inout T> { }',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleMixinDeclaration;
    assertParsedNodeText(node, r'''
MixinDeclaration2
  mixinKeyword: mixin
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        varianceKeyword: inout
        name: T
    rightBracket: >
  body: BlockInstanceDeclarationBody
    leftBracket: {
    rightBracket: }
V1: MixinDeclaration
  mixinKeyword: mixin
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        varianceKeyword: inout
        name: T
    rightBracket: >
  body: BlockClassBody
    leftBracket: {
    rightBracket: }
''');
  }

  void test_typedef_disabled() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''typedef A<inout X> = X Function(X);
//              ^
// [diag.expectedToken] Expected to find ','.''',
      featureSet: _disabledFeatureSet,
    );

    var node = parseResult.findNode.singleGenericTypeAlias;
    assertParsedNodeText(node, r'''
GenericTypeAlias2
  typedefKeyword: typedef
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: inout
      TypeParameter
        name: X
    rightBracket: >
  equals: =
  type: GenericFunctionType
    returnType: NamedType
      name: X
    functionKeyword: Function
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: X
      rightParenthesis: )
  semicolon: ;
V1: GenericTypeAlias
  typedefKeyword: typedef
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: inout
      TypeParameter
        name: X
    rightBracket: >
  equals: =
  type: GenericFunctionType
    returnType: NamedType
      name: X
    functionKeyword: Function
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: X
      rightParenthesis: )
  semicolon: ;
''');
  }

  void test_typedef_enabled() {
    var parseResult = parseTestCodeWithDiagnostics(
      r'''typedef A<inout X> = X Function(X);
//              ^
// [diag.expectedToken] Expected to find ','.''',
      featureSet: _enabledFeatureSet,
    );

    var node = parseResult.findNode.singleGenericTypeAlias;
    assertParsedNodeText(node, r'''
GenericTypeAlias2
  typedefKeyword: typedef
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: inout
      TypeParameter
        name: X
    rightBracket: >
  equals: =
  type: GenericFunctionType
    returnType: NamedType
      name: X
    functionKeyword: Function
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: X
      rightParenthesis: )
  semicolon: ;
V1: GenericTypeAlias
  typedefKeyword: typedef
  name: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: inout
      TypeParameter
        name: X
    rightBracket: >
  equals: =
  type: GenericFunctionType
    returnType: NamedType
      name: X
    functionKeyword: Function
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: X
      rightParenthesis: )
  semicolon: ;
''');
  }
}
