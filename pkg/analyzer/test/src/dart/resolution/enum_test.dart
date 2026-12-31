// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(EnumDeclarationResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class EnumDeclarationResolutionTest extends PubPackageResolutionTest {
  test_constant_argumentList_functionExpression_breakStatement() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v(() {
// [diag.constWithNonConstantArgument][column 5][length 19] Arguments of a constant creation must be constant expressions.
    break;
//  ^^^^^
// [diag.breakOutsideOfLoop] A break statement can't be used outside of a loop or switch statement.
  });

  const E(Object f);
}
''');
  }

  test_constant_argumentList_functionExpression_continueStatement() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v(() {
// [diag.constWithNonConstantArgument][column 5][length 22] Arguments of a constant creation must be constant expressions.
    continue;
//  ^^^^^^^^
// [diag.continueOutsideOfLoop] A continue statement can't be used outside of a loop or switch statement.
  });

  const E(Object f);
}
''');
  }

  test_constant_argumentList_functionExpression_flowAnalysis() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v(() {
// [diag.constWithNonConstantArgument][column 5][length 69] Arguments of a constant creation must be constant expressions.
    Object? x = 0;
    if (x is int) {
      x.isEven;
    }
  });

  final void Function() f;
  const E(this.f);
}
''');
  }

  test_constant_augmentation_add() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A {
  v1
}

augment enum A {
  v2
}

void f() {
  A.v2;
}
''');

    assertResolvedNodeText(result.unit, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v1
            constructorElement: <testLibrary>::@enum::A::@constructor::new
            declaredFragment: <testLibraryFragment> v1@11
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@5
    EnumDeclaration2
      augmentKeyword: augment
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v2
            constructorElement: <testLibrary>::@enum::A::@constructor::new
            declaredFragment: <testLibraryFragment> v2@36
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@30
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
        element: <null>
        type: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            ExpressionStatement
              expression2: ReceiverPropertyExtraction
                receiver: StaticQualifier
                  name: A
                  element: <testLibrary>::@enum::A
                operator: .
                name: v2
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@enum::A::@getter::v2
                  type: A
                staticType: A
              expression(v1): PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: A
                  element: <testLibrary>::@enum::A
                  staticType: null
                period: .
                identifier: SimpleIdentifier
                  token: v2
                  element: <testLibrary>::@enum::A::@getter::v2
                  staticType: A
                element: <testLibrary>::@enum::A::@getter::v2
                staticType: A
              semicolon: ;
          rightBracket: }
      declaredFragment: <testLibraryFragment> f@47
        element: <testLibrary>::@function::f
          type: void Function()
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v1
            constructorElement: <testLibrary>::@enum::A::@constructor::new
            declaredFragment: <testLibraryFragment> v1@11
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@5
    EnumDeclaration
      augmentKeyword: augment
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v2
            constructorElement: <testLibrary>::@enum::A::@constructor::new
            declaredFragment: <testLibraryFragment> v2@36
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@30
    FunctionDeclaration
      returnType: NamedType
        name: void
        element: <null>
        type: void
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
                expression: PrefixedIdentifier
                  prefix: SimpleIdentifier
                    token: A
                    element: <testLibrary>::@enum::A
                    staticType: null
                  period: .
                  identifier: SimpleIdentifier
                    token: v2
                    element: <testLibrary>::@enum::A::@getter::v2
                    staticType: A
                  element: <testLibrary>::@enum::A::@getter::v2
                  staticType: A
                semicolon: ;
            rightBracket: }
        declaredFragment: <testLibraryFragment> f@47
          element: <testLibrary>::@function::f
            type: void Function()
        staticType: void Function()
      declaredFragment: <testLibraryFragment> f@47
        element: <testLibrary>::@function::f
          type: void Function()
''');
  }

  test_constant_augmentation_valuesGetter_recovery() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A {
  v1
}

augment enum A {;
  static int get values => 0;
//               ^^^^^^
// [diag.valuesDeclarationInEnum] A member named 'values' can't be declared in an enum.
}

augment enum A {
  v2
}

void f() {
  A.values;
}
''');

    assertResolvedNodeText(result.unit, r'''
CompilationUnit
  declarations2
    EnumDeclaration2
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v1
            constructorElement: <testLibrary>::@enum::A::@constructor::new
            declaredFragment: <testLibraryFragment> v1@11
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@5
    EnumDeclaration2
      augmentKeyword: augment
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumDeclarationBody
        leftBracket: {
        membersSeparator: ;
        members
          GetterDeclaration
            staticKeyword: static
            returnType: NamedType
              name: int
              element: dart:core::@class::int
              type: int
            getKeyword: get
            name: values
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression2: IntegerLiteral
                literal: 0
                staticType: int
              semicolon: ;
            declaredFragment: <testLibraryFragment> values@52
              element: <testLibrary>::@enum::A::@getter::values#1
                type: int Function()
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@30
    EnumDeclaration2
      augmentKeyword: augment
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumDeclarationBody
        leftBracket: {
        constants
          EnumConstantDeclaration2
            name: v2
            constructorElement: <testLibrary>::@enum::A::@constructor::new
            declaredFragment: <testLibraryFragment> v2@87
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@81
    TopLevelFunctionDeclaration
      returnType: NamedType
        name: void
        element: <null>
        type: void
      name: f
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          statements2
            ExpressionStatement
              expression2: ReceiverPropertyExtraction
                receiver: StaticQualifier
                  name: A
                  element: <testLibrary>::@enum::A
                operator: .
                name: values
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@enum::A::@getter::values
                  type: List<A>
                staticType: List<A>
              expression(v1): PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: A
                  element: <testLibrary>::@enum::A
                  staticType: null
                period: .
                identifier: SimpleIdentifier
                  token: values
                  element: <testLibrary>::@enum::A::@getter::values
                  staticType: List<A>
                element: <testLibrary>::@enum::A::@getter::values
                staticType: List<A>
              semicolon: ;
          rightBracket: }
      declaredFragment: <testLibraryFragment> f@98
        element: <testLibrary>::@function::f
          type: void Function()
  declarations(v1)
    EnumDeclaration
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v1
            constructorElement: <testLibrary>::@enum::A::@constructor::new
            declaredFragment: <testLibraryFragment> v1@11
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@5
    EnumDeclaration
      augmentKeyword: augment
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumBody
        leftBracket: {
        semicolon: ;
        members
          MethodDeclaration
            modifierKeyword: static
            returnType: NamedType
              name: int
              element: dart:core::@class::int
              type: int
            propertyKeyword: get
            name: values
            body: ExpressionFunctionBody
              functionDefinition: =>
              expression: IntegerLiteral
                literal: 0
                staticType: int
              semicolon: ;
            declaredFragment: <testLibraryFragment> values@52
              element: <testLibrary>::@enum::A::@getter::values#1
                type: int Function()
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@30
    EnumDeclaration
      augmentKeyword: augment
      enumKeyword: enum
      namePart: NameWithTypeParameters
        typeName: A
      body: BlockEnumBody
        leftBracket: {
        constants
          EnumConstantDeclaration
            name: v2
            constructorElement: <testLibrary>::@enum::A::@constructor::new
            declaredFragment: <testLibraryFragment> v2@87
        rightBracket: }
      declaredFragment: <testLibraryFragment> A@81
    FunctionDeclaration
      returnType: NamedType
        name: void
        element: <null>
        type: void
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
                expression: PrefixedIdentifier
                  prefix: SimpleIdentifier
                    token: A
                    element: <testLibrary>::@enum::A
                    staticType: null
                  period: .
                  identifier: SimpleIdentifier
                    token: values
                    element: <testLibrary>::@enum::A::@getter::values
                    staticType: List<A>
                  element: <testLibrary>::@enum::A::@getter::values
                  staticType: List<A>
                semicolon: ;
            rightBracket: }
        declaredFragment: <testLibraryFragment> f@98
          element: <testLibrary>::@function::f
            type: void Function()
        staticType: void Function()
      declaredFragment: <testLibraryFragment> f@98
        element: <testLibrary>::@function::f
          type: void Function()
''');
  }

  test_constructor_argumentList_contextType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v([]);
  const E(List<int> a);
}
''');

    var node = result.findNode.listLiteral('[]');
    assertResolvedNodeText(node, r'''
ListLiteral
  leftBracket: [
  rightBracket: ]
  correspondingParameter: <testLibrary>::@enum::E::@constructor::new::@formalParameter::a
  staticType: List<int>
''');
  }

  test_constructor_argumentList_namedType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v(<void Function(double)>[]);
  const E(Object a);
}
''');

    var node = result.findNode.genericFunctionType('Function');
    assertResolvedNodeText(node, r'''
GenericFunctionType
  returnType: NamedType
    name: void
    element: <null>
    type: void
  functionKeyword: Function
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: double
          element: dart:core::@class::double
          type: double
        declaredFragment: <testLibraryFragment> null@null
          element: isPrivate
            type: double
    rightParenthesis: )
  formalParameters(v1): FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: double
        element: dart:core::@class::double
        type: double
      declaredFragment: <testLibraryFragment> null@null
        element: isPrivate
          type: double
    rightParenthesis: )
  declaredFragment: GenericFunctionTypeElement
    parameters
      <empty>
        kind: required positional
        element:
          type: double
    returnType: void
    type: void Function(double)
  type: void Function(double)
''');
  }

  test_constructor_generic_noTypeArguments_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E<T> {
  v.named(42);
  const E.named(T a);
}
''');

    var node = result.findNode.enumConstantDeclaration('v.');
    assertResolvedNodeText(node, r'''
EnumConstantDeclaration2
  name: v
  arguments: EnumConstantArguments
    constructorSelector: ConstructorSelector
      period: .
      name2: named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@enum::E::@constructor::named::@formalParameter::a
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
  constructorElement: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@enum::E::@constructor::named
    substitution: {T: int}
  declaredFragment: <testLibraryFragment> v@14
V1: EnumConstantDeclaration
  name: v
  arguments: EnumConstantArguments
    constructorSelector: ConstructorSelector
      period: .
      name: SimpleIdentifier
        token: named
        element: <null>
        staticType: null
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@enum::E::@constructor::named::@formalParameter::a
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
  constructorElement: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@enum::E::@constructor::named
    substitution: {T: int}
  declaredFragment: <testLibraryFragment> v@14
''');
  }

  test_constructor_generic_noTypeArguments_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E<T> {
  v(42);
  const E(T a);
}
''');

    var node = result.findNode.enumConstantDeclaration('v(');
    assertResolvedNodeText(node, r'''
EnumConstantDeclaration2
  name: v
  arguments: EnumConstantArguments
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@enum::E::@constructor::new::@formalParameter::a
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
  constructorElement: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@enum::E::@constructor::new
    substitution: {T: int}
  declaredFragment: <testLibraryFragment> v@14
V1: EnumConstantDeclaration
  name: v
  arguments: EnumConstantArguments
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@enum::E::@constructor::new::@formalParameter::a
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
  constructorElement: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@enum::E::@constructor::new
    substitution: {T: int}
  declaredFragment: <testLibraryFragment> v@14
''');
  }

  test_constructor_generic_typeArguments_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E<T> {
  v<double>.named(42);
  const E.named(T a);
}
''');

    var node = result.findNode.enumConstantDeclaration('v<');
    assertResolvedNodeText(node, r'''
EnumConstantDeclaration2
  name: v
  arguments: EnumConstantArguments
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: double
          element: dart:core::@class::double
          type: double
      rightBracket: >
    constructorSelector: ConstructorSelector
      period: .
      name2: named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@enum::E::@constructor::named::@formalParameter::a
            substitution: {T: double}
          staticType: double
      rightParenthesis: )
  constructorElement: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@enum::E::@constructor::named
    substitution: {T: double}
  declaredFragment: <testLibraryFragment> v@14
V1: EnumConstantDeclaration
  name: v
  arguments: EnumConstantArguments
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: double
          element: dart:core::@class::double
          type: double
      rightBracket: >
    constructorSelector: ConstructorSelector
      period: .
      name: SimpleIdentifier
        token: named
        element: <null>
        staticType: null
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@enum::E::@constructor::named::@formalParameter::a
            substitution: {T: double}
          staticType: double
      rightParenthesis: )
  constructorElement: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@enum::E::@constructor::named
    substitution: {T: double}
  declaredFragment: <testLibraryFragment> v@14
''');
  }

  test_constructor_newHead_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  new ();
}
''');

    var node = result.findNode.singleInBodyConstructorDeclaration;
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  newKeyword: new
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@enum::E::@constructor::new
      type: E Function()
V1: ConstructorDeclaration
  newKeyword: new
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@enum::E::@constructor::new
      type: E Function()
''');
  }

  test_constructor_newHead_unnamed_const() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const new ();
}
''');

    var node = result.findNode.singleInBodyConstructorDeclaration;
    assertResolvedNodeText(node, r'''
InBodyConstructorDeclaration
  constKeyword: const
  newKeyword: new
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@enum::E::@constructor::new
      type: E Function()
V1: ConstructorDeclaration
  constKeyword: const
  newKeyword: new
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@enum::E::@constructor::new
      type: E Function()
''');
  }

  test_constructor_notGeneric_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v.named(42);
  const E.named(int a);
}
''');

    var node = result.findNode.enumConstantDeclaration('v.');
    assertResolvedNodeText(node, r'''
EnumConstantDeclaration2
  name: v
  arguments: EnumConstantArguments
    constructorSelector: ConstructorSelector
      period: .
      name2: named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@enum::E::@constructor::named::@formalParameter::a
          staticType: int
      rightParenthesis: )
  constructorElement: <testLibrary>::@enum::E::@constructor::named
  declaredFragment: <testLibraryFragment> v@11
V1: EnumConstantDeclaration
  name: v
  arguments: EnumConstantArguments
    constructorSelector: ConstructorSelector
      period: .
      name: SimpleIdentifier
        token: named
        element: <null>
        staticType: null
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@enum::E::@constructor::named::@formalParameter::a
          staticType: int
      rightParenthesis: )
  constructorElement: <testLibrary>::@enum::E::@constructor::named
  declaredFragment: <testLibraryFragment> v@11
''');
  }

  test_constructor_notGeneric_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v(42);
  const E(int a);
}
''');

    var node = result.findNode.enumConstantDeclaration('v(');
    assertResolvedNodeText(node, r'''
EnumConstantDeclaration2
  name: v
  arguments: EnumConstantArguments
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@enum::E::@constructor::new::@formalParameter::a
          staticType: int
      rightParenthesis: )
  constructorElement: <testLibrary>::@enum::E::@constructor::new
  declaredFragment: <testLibraryFragment> v@11
V1: EnumConstantDeclaration
  name: v
  arguments: EnumConstantArguments
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@enum::E::@constructor::new::@formalParameter::a
          staticType: int
      rightParenthesis: )
  constructorElement: <testLibrary>::@enum::E::@constructor::new
  declaredFragment: <testLibraryFragment> v@11
''');
  }

  test_constructor_notGeneric_unnamed_implicit() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v
}
''');

    var node = result.findNode.enumConstantDeclaration('v\n');
    assertResolvedNodeText(node, r'''
EnumConstantDeclaration2
  name: v
  constructorElement: <testLibrary>::@enum::E::@constructor::new
  declaredFragment: <testLibraryFragment> v@11
V1: EnumConstantDeclaration
  name: v
  constructorElement: <testLibrary>::@enum::E::@constructor::new
  declaredFragment: <testLibraryFragment> v@11
''');
  }

  test_constructor_unresolved_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v.named(42);
//  ^^^^^
// [diag.undefinedEnumConstructorNamed] The enum doesn't have a constructor named 'named'.
  const E(int a);
}
''');

    var node = result.findNode.enumConstantDeclaration('v.');
    assertResolvedNodeText(node, r'''
EnumConstantDeclaration2
  name: v
  arguments: EnumConstantArguments
    constructorSelector: ConstructorSelector
      period: .
      name2: named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <null>
          staticType: int
      rightParenthesis: )
  constructorElement: <null>
  declaredFragment: <testLibraryFragment> v@11
V1: EnumConstantDeclaration
  name: v
  arguments: EnumConstantArguments
    constructorSelector: ConstructorSelector
      period: .
      name: SimpleIdentifier
        token: named
        element: <null>
        staticType: null
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        IntegerLiteral
          literal: 42
          correspondingParameter: <null>
          staticType: int
      rightParenthesis: )
  constructorElement: <null>
  declaredFragment: <testLibraryFragment> v@11
''');
  }

  test_constructor_unresolved_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v(42);
//^
// [diag.undefinedEnumConstructorUnnamed] The enum doesn't have an unnamed constructor.
  const E.named(int a);
}
''');

    var node = result.findNode.enumConstantDeclaration('v(');
    assertResolvedNodeText(node, r'''
EnumConstantDeclaration2
  name: v
  arguments: EnumConstantArguments
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <null>
          staticType: int
      rightParenthesis: )
  constructorElement: <null>
  declaredFragment: <testLibraryFragment> v@11
V1: EnumConstantDeclaration
  name: v
  arguments: EnumConstantArguments
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        IntegerLiteral
          literal: 42
          correspondingParameter: <null>
          staticType: int
      rightParenthesis: )
  constructorElement: <null>
  declaredFragment: <testLibraryFragment> v@11
''');
  }

  test_emptyBody() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E;
//   ^
// [diag.enumWithoutConstants] The enum must have at least one enum constant.
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: NameWithTypeParameters
    typeName: E
  body: SemicolonEnumDeclarationBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> E@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: NameWithTypeParameters
    typeName: E
  body: EmptyEnumBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> E@5
''');
  }

  test_emptyBody_beforePrimaryConstructors() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: primary-constructors
enum E;
//   ^
// [diag.enumWithoutConstants] The enum must have at least one enum constant.
//    ^
// [diag.experimentNotEnabled] This requires the 'primary-constructors' language feature to be enabled.
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: NameWithTypeParameters
    typeName: E
  body: SemicolonEnumDeclarationBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> E@21
V1: EnumDeclaration
  enumKeyword: enum
  namePart: NameWithTypeParameters
    typeName: E
  body: EmptyEnumBody
    semicolon: ;
  declaredFragment: <testLibraryFragment> E@21
''');
  }

  test_field() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  final foo = 42;
}
''');

    var node = result.findNode.fieldsDeclaration('foo =');
    assertResolvedNodeText(node, r'''
FieldsDeclaration
  constFinalOrVarKeyword: final
  variables
    Field
      name: foo
      equals: =
      initializer: IntegerLiteral
        literal: 42
        staticType: int
      declaredFragment: <testLibraryFragment> foo@22
  semicolon: ;
V1: FieldDeclaration
  fields: VariableDeclarationList
    keyword: final
    variables
      VariableDeclaration
        name: foo
        equals: =
        initializer: IntegerLiteral
          literal: 42
          staticType: int
        declaredFragment: <testLibraryFragment> foo@22
  semicolon: ;
  declaredFragment: <null>
''');
  }

  test_getter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E<T> {
  v;
  T get foo => throw 0;
}
''');

    var node = result.findNode.getterDeclaration('get foo');
    assertResolvedNodeText(node, r'''
GetterDeclaration
  returnType: NamedType
    name: T
    element: #E0 T
    type: T
  getKeyword: get
  name: foo
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression2: ThrowExpression
      throwKeyword: throw
      expression2: IntegerLiteral
        literal: 0
        staticType: int
      staticType: Never
    semicolon: ;
  declaredFragment: <testLibraryFragment> foo@25
    element: <testLibrary>::@enum::E::@getter::foo
      type: T Function()
V1: MethodDeclaration
  returnType: NamedType
    name: T
    element: #E0 T
    type: T
  propertyKeyword: get
  name: foo
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression: ThrowExpression
      throwKeyword: throw
      expression: IntegerLiteral
        literal: 0
        staticType: int
      staticType: Never
    semicolon: ;
  declaredFragment: <testLibraryFragment> foo@25
    element: <testLibrary>::@enum::E::@getter::foo
      type: T Function()
''');
  }

  test_inference_listLiteral() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E1 {a, b}
enum E2 {a, b}

var v = [E1.a, E2.b];
''');

    var v = result.findElement.topVar('v');
    assertType(v.type, 'List<Enum>');
  }

  test_interfaces() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class I {}
enum E implements I {
  v;
}
''');

    var node = result.findNode.implementsClause('implements');
    assertResolvedNodeText(node, r'''
ImplementsClause
  implementsKeyword: implements
  interfaces
    NamedType
      name: I
      element: <testLibrary>::@class::I
      type: I
''');
  }

  test_isEnumConstant() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  a, b
}
''');

    expect(result.findElement.field('a').isEnumConstant, isTrue);
    expect(result.findElement.field('b').isEnumConstant, isTrue);

    expect(result.findElement.field('values').isEnumConstant, isFalse);
  }

  test_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E<T> {
  v;
  int foo<U>(T t, U u) => 0;
}
''');

    var node = result.findNode.singleMethodDeclaration;
    assertResolvedNodeText(node, r'''
MethodDeclaration2
  returnType: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  name: foo
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: U
        declaredFragment: <testLibraryFragment> U@27
          defaultType: dynamic
    rightBracket: >
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: T
          element: #E0 T
          type: T
        name: t
        declaredFragment: <testLibraryFragment> t@32
          element: isPublic
            type: T
      RegularFormalParameter
        type: NamedType
          name: U
          element: #E1 U
          type: U
        name: u
        declaredFragment: <testLibraryFragment> u@37
          element: isPublic
            type: U
    rightParenthesis: )
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression2: IntegerLiteral
      literal: 0
      staticType: int
    semicolon: ;
  declaredFragment: <testLibraryFragment> foo@23
    element: <testLibrary>::@enum::E::@method::foo
      type: int Function<U>(T, U)
V1: MethodDeclaration
  returnType: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  name: foo
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: U
        declaredFragment: <testLibraryFragment> U@27
          defaultType: dynamic
    rightBracket: >
  parameters: FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: T
        element: #E0 T
        type: T
      name: t
      declaredFragment: <testLibraryFragment> t@32
        element: isPublic
          type: T
    parameter: RegularFormalParameter
      type: NamedType
        name: U
        element: #E1 U
        type: U
      name: u
      declaredFragment: <testLibraryFragment> u@37
        element: isPublic
          type: U
    rightParenthesis: )
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression: IntegerLiteral
      literal: 0
      staticType: int
    semicolon: ;
  declaredFragment: <testLibraryFragment> foo@23
    element: <testLibrary>::@enum::E::@method::foo
      type: int Function<U>(T, U)
''');
  }

  test_method_toString() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  String toString() => 'E';
}
''');

    var node = result.findNode.methodDeclaration('toString()');
    assertResolvedNodeText(node, r'''
MethodDeclaration2
  returnType: NamedType
    name: String
    element: dart:core::@class::String
    type: String
  name: toString
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression2: SimpleStringLiteral
      literal: 'E'
    semicolon: ;
  declaredFragment: <testLibraryFragment> toString@23
    element: <testLibrary>::@enum::E::@method::toString
      type: String Function()
V1: MethodDeclaration
  returnType: NamedType
    name: String
    element: dart:core::@class::String
    type: String
  name: toString
  parameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression: SimpleStringLiteral
      literal: 'E'
    semicolon: ;
  declaredFragment: <testLibraryFragment> toString@23
    element: <testLibrary>::@enum::E::@method::toString
      type: String Function()
''');
  }

  test_mixins() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin M {}
enum E with M {
  v;
}
''');

    var node = result.findNode.withClause('with M');
    assertResolvedNodeText(node, r'''
WithClause
  withKeyword: with
  mixinTypes
    NamedType
      name: M
      element: <testLibrary>::@mixin::M
      type: M
''');
  }

  test_mixins_inference() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin M1<T> {}
mixin M2<T> on M1<T> {}
enum E with M1<int>, M2 {
  v;
}
''');

    var node = result.findNode.withClause('with');
    assertResolvedNodeText(node, r'''
WithClause
  withKeyword: with
  mixinTypes
    NamedType
      name: M1
      typeArguments: TypeArgumentList
        leftBracket: <
        arguments
          NamedType
            name: int
            element: dart:core::@class::int
            type: int
        rightBracket: >
      element: <testLibrary>::@mixin::M1
      type: M1<int>
    NamedType
      name: M2
      element: <testLibrary>::@mixin::M2
      type: M2<int>
''');
  }

  test_nameWithTypeParameters_hasTypeParameters() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A<T extends int> {v}
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          extendsKeyword: extends
          bound: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          declaredFragment: <testLibraryFragment> T@7
            defaultType: int
      rightBracket: >
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        constructorElement: SubstitutedConstructorElementImpl
          baseElement: <testLibrary>::@enum::A::@constructor::new
          substitution: {T: int}
        declaredFragment: <testLibraryFragment> v@23
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: NameWithTypeParameters
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          extendsKeyword: extends
          bound: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          declaredFragment: <testLibraryFragment> T@7
            defaultType: int
      rightBracket: >
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        constructorElement: SubstitutedConstructorElementImpl
          baseElement: <testLibrary>::@enum::A::@constructor::new
          substitution: {T: int}
        declaredFragment: <testLibraryFragment> v@23
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_nameWithTypeParameters_noTypeParameters() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A {v}
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: NameWithTypeParameters
    typeName: A
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@8
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: NameWithTypeParameters
    typeName: A
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@8
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_declaringFormalParameter_default_namedOptional_final() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A({final int a = 0}) { v(a: 1) }
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      delimitedFormalParameters: DelimitedFormalParameters
        leftDelimiter: {
        formalParameters
          RegularFormalParameter
            constFinalOrVarKeyword: final
            type: NamedType
              name: int
              element: dart:core::@class::int
              type: int
            name: a
            defaultClause: FormalParameterDefaultClause
              separator: =
              value2: IntegerLiteral
                literal: 0
                staticType: int
            declaredFragment: <testLibraryFragment> a@18
              element: isFinal isPublic
                type: int
                field: <testLibrary>::@enum::A::@field::a
        rightDelimiter: }
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function({int a})
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              NamedArgument
                name: a
                colon: :
                argumentExpression2: IntegerLiteral
                  literal: 1
                  staticType: int
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@28
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      leftDelimiter: {
      parameter: RegularFormalParameter
        constFinalOrVarKeyword: final
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        defaultClause: FormalParameterDefaultClause
          separator: =
          value: IntegerLiteral
            literal: 0
            staticType: int
        declaredFragment: <testLibraryFragment> a@18
          element: isFinal isPublic
            type: int
            field: <testLibrary>::@enum::A::@field::a
      rightDelimiter: }
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function({int a})
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              NamedArgument
                name: a
                colon: :
                argumentExpression: IntegerLiteral
                  literal: 1
                  staticType: int
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@28
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_declaringFormalParameter_default_namedRequired_final() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A({required final int a}) { v(a: 0) }
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      delimitedFormalParameters: DelimitedFormalParameters
        leftDelimiter: {
        formalParameters
          RegularFormalParameter
            requiredKeyword: required
            constFinalOrVarKeyword: final
            type: NamedType
              name: int
              element: dart:core::@class::int
              type: int
            name: a
            declaredFragment: <testLibraryFragment> a@27
              element: isFinal isPublic
                type: int
                field: <testLibrary>::@enum::A::@field::a
        rightDelimiter: }
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function({required int a})
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              NamedArgument
                name: a
                colon: :
                argumentExpression2: IntegerLiteral
                  literal: 0
                  staticType: int
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@33
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      leftDelimiter: {
      parameter: RegularFormalParameter
        requiredKeyword: required
        constFinalOrVarKeyword: final
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        declaredFragment: <testLibraryFragment> a@27
          element: isFinal isPublic
            type: int
            field: <testLibrary>::@enum::A::@field::a
      rightDelimiter: }
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function({required int a})
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              NamedArgument
                name: a
                colon: :
                argumentExpression: IntegerLiteral
                  literal: 0
                  staticType: int
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@33
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_declaringFormalParameter_functionTyped_final() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
enum A(final int a(String x)) { v(foo) }
int foo(String _) => 0;
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          constFinalOrVarKeyword: final
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          name: a
          functionTypedSuffix: FunctionTypedFormalParameterSuffix
            formalParameters: FormalParameterList
              leftParenthesis: (
              requiredPositionalFormalParameters
                RegularFormalParameter
                  type: NamedType
                    name: String
                    element: dart:core::@class::String
                    type: String
                  name: x
                  declaredFragment: <testLibraryFragment> x@42
                    element: isPublic
                      type: String
              rightParenthesis: )
          declaredFragment: <testLibraryFragment> a@33
            element: isFinal isPublic
              type: int Function(String)
              field: <testLibrary>::@enum::A::@field::a
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(int Function(String))
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              UnqualifiedNameExpression
                name: foo
                resolution: ExecutableTearOffResolution
                  element: <testLibrary>::@function::foo
                  type: int Function(String)
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
                staticType: int Function(String)
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@48
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@21
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        constFinalOrVarKeyword: final
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        functionTypedSuffix: FunctionTypedFormalParameterSuffix
          formalParameters: FormalParameterList
            leftParenthesis: (
            parameter: RegularFormalParameter
              type: NamedType
                name: String
                element: dart:core::@class::String
                type: String
              name: x
              declaredFragment: <testLibraryFragment> x@42
                element: isPublic
                  type: String
            rightParenthesis: )
        declaredFragment: <testLibraryFragment> a@33
          element: isFinal isPublic
            type: int Function(String)
            field: <testLibrary>::@enum::A::@field::a
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(int Function(String))
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              SimpleIdentifier
                token: foo
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
                element: <testLibrary>::@function::foo
                staticType: int Function(String)
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@48
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@21
''');
  }

  test_primaryConstructor_declaringFormalParameter_simple_final() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(final int a) { v(0) }
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          constFinalOrVarKeyword: final
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          name: a
          declaredFragment: <testLibraryFragment> a@17
            element: isFinal isPublic
              type: int
              field: <testLibrary>::@enum::A::@field::a
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(int)
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
                staticType: int
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@22
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        constFinalOrVarKeyword: final
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        declaredFragment: <testLibraryFragment> a@17
          element: isFinal isPublic
            type: int
            field: <testLibrary>::@enum::A::@field::a
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(int)
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
                staticType: int
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@22
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_fieldFormalParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(int this.a) {
  v(0);
  final int a;
}
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        FieldFormalParameter
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          thisKeyword: this
          period: .
          name: a
          declaredFragment: <testLibraryFragment> a@16
            element: isFinal isPublic
              type: int
              field: <testLibrary>::@enum::A::@field::a
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(int)
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
                staticType: int
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@23
    membersSeparator: ;
    members
      FieldsDeclaration
        constFinalOrVarKeyword: final
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        variables
          Field
            name: a
            declaredFragment: <testLibraryFragment> a@41
        semicolon: ;
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: FieldFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        thisKeyword: this
        period: .
        name: a
        declaredFragment: <testLibraryFragment> a@16
          element: isFinal isPublic
            type: int
            field: <testLibrary>::@enum::A::@field::a
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(int)
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
                staticType: int
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@23
    semicolon: ;
    members
      FieldDeclaration
        fields: VariableDeclarationList
          keyword: final
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          variables
            VariableDeclaration
              name: a
              declaredFragment: <testLibraryFragment> a@41
        semicolon: ;
        declaredFragment: <null>
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_formalParameters_bodyScope_metadata() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 0;
enum A(@foo int x) {
  v(0);
  static const foo = 1;
}
''');

    var node = result.findNode.singlePrimaryConstructorDeclaration;
    assertResolvedNodeText(node, r'''
PrimaryConstructorDeclaration
  typeName: A
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        metadata
          Annotation
            atSign: @
            expression: UnqualifiedNameExpression
              name: foo
              resolution: GetterInvocationResolution
                element: <testLibrary>::@enum::A::@getter::foo
                type: int
              staticType: int
            name: SimpleIdentifier
              token: foo
              element: <testLibrary>::@enum::A::@getter::foo
              staticType: null
            element: <testLibrary>::@enum::A::@getter::foo
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: x
        declaredFragment: <testLibraryFragment> x@31
          element: isPublic
            type: int
    rightParenthesis: )
  formalParameters(v1): FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: foo
            element: <testLibrary>::@enum::A::@getter::foo
            staticType: null
          element: <testLibrary>::@enum::A::@getter::foo
      type: NamedType
        name: int
        element: dart:core::@class::int
        type: int
      name: x
      declaredFragment: <testLibraryFragment> x@31
        element: isPublic
          type: int
    rightParenthesis: )
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@enum::A::@constructor::new
      type: A Function(int)
''');
  }

  test_primaryConstructor_formalParameters_bodyScope_type() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(int x) {
//     ^^^
// [diag.notAType] int isn't a type.
  v(0);
  static const String int = '';
}
''');

    var node = result.findNode.singlePrimaryConstructorDeclaration;
    assertResolvedNodeText(node, r'''
PrimaryConstructorDeclaration
  typeName: A
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: int
          element: <testLibrary>::@enum::A::@getter::int
          type: InvalidType
        name: x
        declaredFragment: <testLibraryFragment> x@11
          element: isPublic
            type: InvalidType
    rightParenthesis: )
  formalParameters(v1): FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: int
        element: <testLibrary>::@enum::A::@getter::int
        type: InvalidType
      name: x
      declaredFragment: <testLibraryFragment> x@11
        element: isPublic
          type: InvalidType
    rightParenthesis: )
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@enum::A::@constructor::new
      type: A Function(InvalidType)
''');
  }

  test_primaryConstructor_hasTypeParameters_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A<T>.named(T t) { v.named(0) }
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          declaredFragment: <testLibraryFragment> T@7
            defaultType: dynamic
      rightBracket: >
    constructorName: PrimaryConstructorName
      period: .
      name: named
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: T
            element: #E0 T
            type: T
          name: t
          declaredFragment: <testLibraryFragment> t@18
            element: isPublic
              type: T
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> named@10
      element: <testLibrary>::@enum::A::@constructor::named
        type: A<T> Function(T)
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          constructorSelector: ConstructorSelector
            period: .
            name2: named
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              IntegerLiteral
                literal: 0
                correspondingParameter: SubstitutedFormalParameterElementImpl
                  baseElement: <testLibrary>::@enum::A::@constructor::named::@formalParameter::t
                  substitution: {T: int}
                staticType: int
            rightParenthesis: )
        constructorElement: SubstitutedConstructorElementImpl
          baseElement: <testLibrary>::@enum::A::@constructor::named
          substitution: {T: int}
        declaredFragment: <testLibraryFragment> v@23
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          declaredFragment: <testLibraryFragment> T@7
            defaultType: dynamic
      rightBracket: >
    constructorName: PrimaryConstructorName
      period: .
      name: named
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: T
          element: #E0 T
          type: T
        name: t
        declaredFragment: <testLibraryFragment> t@18
          element: isPublic
            type: T
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> named@10
      element: <testLibrary>::@enum::A::@constructor::named
        type: A<T> Function(T)
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          constructorSelector: ConstructorSelector
            period: .
            name: SimpleIdentifier
              token: named
              element: <null>
              staticType: null
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              IntegerLiteral
                literal: 0
                correspondingParameter: SubstitutedFormalParameterElementImpl
                  baseElement: <testLibrary>::@enum::A::@constructor::named::@formalParameter::t
                  substitution: {T: int}
                staticType: int
            rightParenthesis: )
        constructorElement: SubstitutedConstructorElementImpl
          baseElement: <testLibrary>::@enum::A::@constructor::named
          substitution: {T: int}
        declaredFragment: <testLibraryFragment> v@23
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_hasTypeParameters_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A<T>(T t) { v(0) }
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          declaredFragment: <testLibraryFragment> T@7
            defaultType: dynamic
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: T
            element: #E0 T
            type: T
          name: t
          declaredFragment: <testLibraryFragment> t@12
            element: isPublic
              type: T
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A<T> Function(T)
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              IntegerLiteral
                literal: 0
                correspondingParameter: SubstitutedFormalParameterElementImpl
                  baseElement: <testLibrary>::@enum::A::@constructor::new::@formalParameter::t
                  substitution: {T: int}
                staticType: int
            rightParenthesis: )
        constructorElement: SubstitutedConstructorElementImpl
          baseElement: <testLibrary>::@enum::A::@constructor::new
          substitution: {T: int}
        declaredFragment: <testLibraryFragment> v@17
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          declaredFragment: <testLibraryFragment> T@7
            defaultType: dynamic
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: T
          element: #E0 T
          type: T
        name: t
        declaredFragment: <testLibraryFragment> t@12
          element: isPublic
            type: T
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A<T> Function(T)
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              IntegerLiteral
                literal: 0
                correspondingParameter: SubstitutedFormalParameterElementImpl
                  baseElement: <testLibrary>::@enum::A::@constructor::new::@formalParameter::t
                  substitution: {T: int}
                staticType: int
            rightParenthesis: )
        constructorElement: SubstitutedConstructorElementImpl
          baseElement: <testLibrary>::@enum::A::@constructor::new
          substitution: {T: int}
        declaredFragment: <testLibraryFragment> v@17
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_noTypeParameters_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A.named(int a) { v.named(0) }
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    constructorName: PrimaryConstructorName
      period: .
      name: named
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          name: a
          declaredFragment: <testLibraryFragment> a@17
            element: isPublic
              type: int
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> named@7
      element: <testLibrary>::@enum::A::@constructor::named
        type: A Function(int)
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          constructorSelector: ConstructorSelector
            period: .
            name2: named
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@enum::A::@constructor::named::@formalParameter::a
                staticType: int
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::named
        declaredFragment: <testLibraryFragment> v@22
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    constructorName: PrimaryConstructorName
      period: .
      name: named
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        declaredFragment: <testLibraryFragment> a@17
          element: isPublic
            type: int
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> named@7
      element: <testLibrary>::@enum::A::@constructor::named
        type: A Function(int)
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          constructorSelector: ConstructorSelector
            period: .
            name: SimpleIdentifier
              token: named
              element: <null>
              staticType: null
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@enum::A::@constructor::named::@formalParameter::a
                staticType: int
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::named
        declaredFragment: <testLibraryFragment> v@22
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_noTypeParameters_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(int a) { v(0) }
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          name: a
          declaredFragment: <testLibraryFragment> a@11
            element: isPublic
              type: int
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(int)
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
                staticType: int
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@16
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        declaredFragment: <testLibraryFragment> a@11
          element: isPublic
            type: int
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(int)
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
                staticType: int
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@16
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructor_scopes() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 0;
enum A<@foo T>([@foo int x = foo]) {
  v;
  static const foo = 1;
}
''');

    var node = result.findNode.singlePrimaryConstructorDeclaration;
    assertResolvedNodeText(node, r'''
PrimaryConstructorDeclaration
  typeName: A
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        metadata
          Annotation
            atSign: @
            expression: UnqualifiedNameExpression
              name: foo
              resolution: GetterInvocationResolution
                element: <testLibrary>::@getter::foo
                type: int
              staticType: int
            name: SimpleIdentifier
              token: foo
              element: <testLibrary>::@getter::foo
              staticType: null
            element: <testLibrary>::@getter::foo
        name: T
        declaredFragment: <testLibraryFragment> T@27
          defaultType: dynamic
    rightBracket: >
  formalParameters: FormalParameterList
    leftParenthesis: (
    delimitedFormalParameters: DelimitedFormalParameters
      leftDelimiter: [
      formalParameters
        RegularFormalParameter
          metadata
            Annotation
              atSign: @
              expression: UnqualifiedNameExpression
                name: foo
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@enum::A::@getter::foo
                  type: int
                staticType: int
              name: SimpleIdentifier
                token: foo
                element: <testLibrary>::@enum::A::@getter::foo
                staticType: null
              element: <testLibrary>::@enum::A::@getter::foo
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          name: x
          defaultClause: FormalParameterDefaultClause
            separator: =
            value2: UnqualifiedNameExpression
              name: foo
              resolution: GetterInvocationResolution
                element: <testLibrary>::@enum::A::@getter::foo
                type: int
              staticType: int
            value(v1): SimpleIdentifier
              token: foo
              element: <testLibrary>::@enum::A::@getter::foo
              staticType: int
          declaredFragment: <testLibraryFragment> x@40
            element: isPublic
              type: int
      rightDelimiter: ]
    rightParenthesis: )
  formalParameters(v1): FormalParameterList
    leftParenthesis: (
    leftDelimiter: [
    parameter: RegularFormalParameter
      metadata
        Annotation
          atSign: @
          name: SimpleIdentifier
            token: foo
            element: <testLibrary>::@enum::A::@getter::foo
            staticType: null
          element: <testLibrary>::@enum::A::@getter::foo
      type: NamedType
        name: int
        element: dart:core::@class::int
        type: int
      name: x
      defaultClause: FormalParameterDefaultClause
        separator: =
        value: SimpleIdentifier
          token: foo
          element: <testLibrary>::@enum::A::@getter::foo
          staticType: int
      declaredFragment: <testLibraryFragment> x@40
        element: isPublic
          type: int
    rightDelimiter: ]
    rightParenthesis: )
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@enum::A::@constructor::new
      type: A<T> Function([int])
''');
  }

  test_primaryConstructor_typeParameters() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E<T extends U, U extends num>(T t, U u) {
  v(0, 0);
}
''');

    var node = result.findNode.singlePrimaryConstructorDeclaration;
    assertResolvedNodeText(node, r'''
PrimaryConstructorDeclaration
  typeName: E
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
        extendsKeyword: extends
        bound: NamedType
          name: U
          element: #E0 U
          type: U
        declaredFragment: <testLibraryFragment> T@7
          defaultType: num
      TypeParameter
        name: U
        extendsKeyword: extends
        bound: NamedType
          name: num
          element: dart:core::@class::num
          type: num
        declaredFragment: <testLibraryFragment> U@20
          defaultType: num
    rightBracket: >
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: T
          element: #E1 T
          type: T
        name: t
        declaredFragment: <testLibraryFragment> t@37
          element: isPublic
            type: T
      RegularFormalParameter
        type: NamedType
          name: U
          element: #E0 U
          type: U
        name: u
        declaredFragment: <testLibraryFragment> u@42
          element: isPublic
            type: U
    rightParenthesis: )
  formalParameters(v1): FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: T
        element: #E1 T
        type: T
      name: t
      declaredFragment: <testLibraryFragment> t@37
        element: isPublic
          type: T
    parameter: RegularFormalParameter
      type: NamedType
        name: U
        element: #E0 U
        type: U
      name: u
      declaredFragment: <testLibraryFragment> u@42
        element: isPublic
          type: U
    rightParenthesis: )
  declaredFragment: <testLibraryFragment> new@null
    element: <testLibrary>::@enum::E::@constructor::new
      type: E<T, U> Function(T, U)
''');
  }

  test_primaryConstructorBody_duplicate() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(bool x, bool y) {
  v(true, true);
  this : assert(x) {
//                 ^
// [diag.constPrimaryConstructorWithBlockBody] The body part of a constant primary constructor can't have a block body.
    y;
  }
  this : assert(!x) {
//^^^^
// [diag.multiplePrimaryConstructorBodyDeclarations] Only one primary constructor body declaration is allowed.
    !y;
  }
}
''');

    var node = result.findNode.singleEnumDeclaration;
    assertResolvedNodeText(node, r'''
EnumDeclaration2
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: bool
            element: dart:core::@class::bool
            type: bool
          name: x
          declaredFragment: <testLibraryFragment> x@12
            element: isPublic
              type: bool
        RegularFormalParameter
          type: NamedType
            name: bool
            element: dart:core::@class::bool
            type: bool
          name: y
          declaredFragment: <testLibraryFragment> y@20
            element: isPublic
              type: bool
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(bool, bool)
  body: BlockEnumDeclarationBody
    leftBracket: {
    constants
      EnumConstantDeclaration2
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              BooleanLiteral
                literal: true
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
                staticType: bool
              BooleanLiteral
                literal: true
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::y
                staticType: bool
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@27
    membersSeparator: ;
    members
      PrimaryConstructorBody2
        thisKeyword: this
        colon: :
        initializers
          AssertInitializer
            assertKeyword: assert
            leftParenthesis: (
            condition2: UnqualifiedNameExpression
              name: x
              resolution: VariableReadResolution
                element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
                type: bool
              staticType: bool
            rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements2
              ExpressionStatement
                expression2: UnqualifiedNameExpression
                  name: y
                  resolution: VariableReadResolution
                    element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::y
                    type: bool
                  staticType: bool
                semicolon: ;
            rightBracket: }
      PrimaryConstructorBody2
        thisKeyword: this
        colon: :
        initializers
          AssertInitializer
            assertKeyword: assert
            leftParenthesis: (
            condition2: LogicalNot
              operator: !
              operand: UnqualifiedNameExpression
                name: x
                resolution: VariableReadResolution
                  element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
                  type: bool
                staticType: bool
              staticType: bool
            rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements2
              ExpressionStatement
                expression2: LogicalNot
                  operator: !
                  operand: UnqualifiedNameExpression
                    name: y
                    resolution: VariableReadResolution
                      element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::y
                      type: bool
                    staticType: bool
                  staticType: bool
                semicolon: ;
            rightBracket: }
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
V1: EnumDeclaration
  enumKeyword: enum
  namePart: PrimaryConstructorDeclaration
    typeName: A
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: bool
          element: dart:core::@class::bool
          type: bool
        name: x
        declaredFragment: <testLibraryFragment> x@12
          element: isPublic
            type: bool
      parameter: RegularFormalParameter
        type: NamedType
          name: bool
          element: dart:core::@class::bool
          type: bool
        name: y
        declaredFragment: <testLibraryFragment> y@20
          element: isPublic
            type: bool
      rightParenthesis: )
    declaredFragment: <testLibraryFragment> new@null
      element: <testLibrary>::@enum::A::@constructor::new
        type: A Function(bool, bool)
  body: BlockEnumBody
    leftBracket: {
    constants
      EnumConstantDeclaration
        name: v
        arguments: EnumConstantArguments
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              BooleanLiteral
                literal: true
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
                staticType: bool
              BooleanLiteral
                literal: true
                correspondingParameter: <testLibrary>::@enum::A::@constructor::new::@formalParameter::y
                staticType: bool
            rightParenthesis: )
        constructorElement: <testLibrary>::@enum::A::@constructor::new
        declaredFragment: <testLibraryFragment> v@27
    semicolon: ;
    members
      PrimaryConstructorBody
        thisKeyword: this
        colon: :
        initializers
          AssertInitializer
            assertKeyword: assert
            leftParenthesis: (
            condition: SimpleIdentifier
              token: x
              element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
              staticType: bool
            rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              ExpressionStatement
                expression: SimpleIdentifier
                  token: y
                  element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::y
                  staticType: bool
                semicolon: ;
            rightBracket: }
      PrimaryConstructorBody
        thisKeyword: this
        colon: :
        initializers
          AssertInitializer
            assertKeyword: assert
            leftParenthesis: (
            condition: PrefixExpression
              operator: !
              operand: SimpleIdentifier
                token: x
                element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
                staticType: bool
              element: <null>
              staticType: bool
            rightParenthesis: )
        body: BlockFunctionBody
          block: Block
            leftBracket: {
            statements
              ExpressionStatement
                expression: PrefixExpression
                  operator: !
                  operand: SimpleIdentifier
                    token: y
                    element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::y
                    staticType: bool
                  element: <null>
                  staticType: bool
                semicolon: ;
            rightBracket: }
    rightBracket: }
  declaredFragment: <testLibraryFragment> A@5
''');
  }

  test_primaryConstructorBody_metadata() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E(int a) {
  v(0);
  @deprecated
  this;
}
''');

    var node = result.findNode.singlePrimaryConstructorBody;
    assertResolvedNodeText(node, r'''
PrimaryConstructorBody2
  metadata
    Annotation
      atSign: @
      expression: UnqualifiedNameExpression
        name: deprecated
        resolution: GetterInvocationResolution
          element: dart:core::@getter::deprecated
          type: Deprecated
        staticType: Deprecated
      element: dart:core::@getter::deprecated
  thisKeyword: this
  body: EmptyFunctionBody
    semicolon: ;
V1: PrimaryConstructorBody
  metadata
    Annotation
      atSign: @
      name: SimpleIdentifier
        token: deprecated
        element: dart:core::@getter::deprecated
        staticType: null
      element: dart:core::@getter::deprecated
  thisKeyword: this
  body: EmptyFunctionBody
    semicolon: ;
''');
  }

  test_primaryConstructorBody_metadata_noDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  @deprecated
  this;
//^^^^
// [diag.primaryConstructorBodyWithoutDeclaration] A primary constructor body requires a primary constructor declaration.
}
''');

    var node = result.findNode.singlePrimaryConstructorBody;
    assertResolvedNodeText(node, r'''
PrimaryConstructorBody2
  metadata
    Annotation
      atSign: @
      expression: UnqualifiedNameExpression
        name: deprecated
        resolution: GetterInvocationResolution
          element: dart:core::@getter::deprecated
          type: Deprecated
        staticType: Deprecated
      element: dart:core::@getter::deprecated
  thisKeyword: this
  body: EmptyFunctionBody
    semicolon: ;
V1: PrimaryConstructorBody
  metadata
    Annotation
      atSign: @
      name: SimpleIdentifier
        token: deprecated
        element: dart:core::@getter::deprecated
        staticType: null
      element: dart:core::@getter::deprecated
  thisKeyword: this
  body: EmptyFunctionBody
    semicolon: ;
''');
  }

  test_primaryConstructorBody_noDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A/*(bool x, int y)*/ {
  v();
  this : assert(x) {
//^^^^
// [diag.primaryConstructorBodyWithoutDeclaration] A primary constructor body requires a primary constructor declaration.
//              ^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'x'.
    y;
//  ^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'y'.
  }
}
''');

    var node = result.findNode.singlePrimaryConstructorBody;
    assertResolvedNodeText(node, r'''
PrimaryConstructorBody2
  thisKeyword: this
  colon: :
  initializers
    AssertInitializer
      assertKeyword: assert
      leftParenthesis: (
      condition2: UnqualifiedNameExpression
        name: x
        resolution: InvalidNamedReadResolution
          recoveryElement: <null>
        staticType: InvalidType
      rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      statements2
        ExpressionStatement
          expression2: UnqualifiedNameExpression
            name: y
            resolution: InvalidNamedReadResolution
              recoveryElement: <null>
            staticType: InvalidType
          semicolon: ;
      rightBracket: }
V1: PrimaryConstructorBody
  thisKeyword: this
  colon: :
  initializers
    AssertInitializer
      assertKeyword: assert
      leftParenthesis: (
      condition: SimpleIdentifier
        token: x
        element: <null>
        staticType: InvalidType
      rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      statements
        ExpressionStatement
          expression: SimpleIdentifier
            token: y
            element: <null>
            staticType: InvalidType
          semicolon: ;
      rightBracket: }
''');
  }

  test_primaryConstructorBody_primaryInitializerScope_declaringFormalParameter_optionalNamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A({final x = false}) {
  v(x: true);
  this : assert(x);
}
''');

    var node = result.findNode.singlePrimaryConstructorBody;
    assertResolvedNodeText(node, r'''
PrimaryConstructorBody2
  thisKeyword: this
  colon: :
  initializers
    AssertInitializer
      assertKeyword: assert
      leftParenthesis: (
      condition2: UnqualifiedNameExpression
        name: x
        resolution: VariableReadResolution
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
          type: bool
        staticType: bool
      rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
V1: PrimaryConstructorBody
  thisKeyword: this
  colon: :
  initializers
    AssertInitializer
      assertKeyword: assert
      leftParenthesis: (
      condition: SimpleIdentifier
        token: x
        element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
        staticType: bool
      rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
''');
  }

  test_primaryConstructorBody_primaryInitializerScope_declaringFormalParameter_requiredPositional() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(final bool a) {
  v(true);
  this : assert(a);
}
''');

    var node = result.findNode.singlePrimaryConstructorBody;
    assertResolvedNodeText(node, r'''
PrimaryConstructorBody2
  thisKeyword: this
  colon: :
  initializers
    AssertInitializer
      assertKeyword: assert
      leftParenthesis: (
      condition2: UnqualifiedNameExpression
        name: a
        resolution: VariableReadResolution
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
          type: bool
        staticType: bool
      rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
V1: PrimaryConstructorBody
  thisKeyword: this
  colon: :
  initializers
    AssertInitializer
      assertKeyword: assert
      leftParenthesis: (
      condition: SimpleIdentifier
        token: a
        element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::a
        staticType: bool
      rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
''');
  }

  test_primaryConstructorBody_primaryInitializerScope_fieldFormalParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(this.x) {
  v(true);
  final bool x;
  this : assert(x);
}
''');

    var node = result.findNode.singlePrimaryConstructorBody;
    assertResolvedNodeText(node, r'''
PrimaryConstructorBody2
  thisKeyword: this
  colon: :
  initializers
    AssertInitializer
      assertKeyword: assert
      leftParenthesis: (
      condition2: UnqualifiedNameExpression
        name: x
        resolution: VariableReadResolution
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
          type: bool
        staticType: bool
      rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
V1: PrimaryConstructorBody
  thisKeyword: this
  colon: :
  initializers
    AssertInitializer
      assertKeyword: assert
      leftParenthesis: (
      condition: SimpleIdentifier
        token: x
        element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::x
        staticType: bool
      rightParenthesis: )
  body: EmptyFunctionBody
    semicolon: ;
''');
  }

  test_primaryInitializerScope_fieldInitializer_instance() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(int foo) {
  v(0);
  final bar = foo;
}
''');

    var node = result.findNode.singleFieldsDeclaration;
    assertResolvedNodeText(node, r'''
FieldsDeclaration
  constFinalOrVarKeyword: final
  variables
    Field
      name: bar
      equals: =
      initializer: UnqualifiedNameExpression
        name: foo
        resolution: VariableReadResolution
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::foo
          type: int
        staticType: int
      declaredFragment: <testLibraryFragment> bar@34
  semicolon: ;
V1: FieldDeclaration
  fields: VariableDeclarationList
    keyword: final
    variables
      VariableDeclaration
        name: bar
        equals: =
        initializer: SimpleIdentifier
          token: foo
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::foo
          staticType: int
        declaredFragment: <testLibraryFragment> bar@34
  semicolon: ;
  declaredFragment: <null>
''');
  }

  test_primaryInitializerScope_fieldInitializer_instance_declaringFormal() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(final int foo) {
  v(0);
  final bar = foo;
}
''');

    var node = result.findNode.singleFieldsDeclaration;
    assertResolvedNodeText(node, r'''
FieldsDeclaration
  constFinalOrVarKeyword: final
  variables
    Field
      name: bar
      equals: =
      initializer: UnqualifiedNameExpression
        name: foo
        resolution: VariableReadResolution
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::foo
          type: int
        staticType: int
      declaredFragment: <testLibraryFragment> bar@40
  semicolon: ;
V1: FieldDeclaration
  fields: VariableDeclarationList
    keyword: final
    variables
      VariableDeclaration
        name: bar
        equals: =
        initializer: SimpleIdentifier
          token: foo
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::foo
          staticType: int
        declaredFragment: <testLibraryFragment> bar@40
  semicolon: ;
  declaredFragment: <null>
''');
  }

  test_primaryInitializerScope_fieldInitializer_instance_inAugmentation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(int foo) {
  v(0);
}

augment enum A {
  ;
  final bar = foo;
}
''');

    var node = result.findNode.singleFieldsDeclaration;
    assertResolvedNodeText(node, r'''
FieldsDeclaration
  constFinalOrVarKeyword: final
  variables
    Field
      name: bar
      equals: =
      initializer: UnqualifiedNameExpression
        name: foo
        resolution: VariableReadResolution
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::foo
          type: int
        staticType: int
      declaredFragment: <testLibraryFragment> bar@58
  semicolon: ;
V1: FieldDeclaration
  fields: VariableDeclarationList
    keyword: final
    variables
      VariableDeclaration
        name: bar
        equals: =
        initializer: SimpleIdentifier
          token: foo
          element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::foo
          staticType: int
        declaredFragment: <testLibraryFragment> bar@58
  semicolon: ;
  declaredFragment: <null>
''');
  }

  test_primaryInitializerScope_fieldInitializer_instance_inAugmentation_part() async {
    var results = await resolveFilesWithDiagnostics({
      getFile('$testPackageLibPath/b.dart'): r'''
class B {}
''',
      testFile: r'''
part 'part.dart';

enum A(int foo) {
  v(0);
}
''',
      getFile('$testPackageLibPath/part.dart'): r'''
part of 'test.dart';

import 'b.dart';

augment enum A {
  ;
  final bar = (foo, B());
}
''',
    });
    var result = results[getFile('$testPackageLibPath/part.dart')]!;

    var node = result.findNode.singleFieldsDeclaration;
    assertResolvedNodeText(node, r'''
FieldsDeclaration
  constFinalOrVarKeyword: final
  variables
    Field
      name: bar
      equals: =
      initializer: RecordLiteral
        leftParenthesis: (
        fields2
          UnqualifiedNameExpression
            name: foo
            resolution: VariableReadResolution
              element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::foo
              type: int
            staticType: int
          TypeQualifiedConstructorInvocation
            constructorReference: ConstructorReference2
              qualifier: ConstructorQualifier
                name: B
                element: package:test/b.dart::@class::B
                type: B
              element: package:test/b.dart::@class::B::@constructor::new
            argumentList: ArgumentList
              leftParenthesis: (
              rightParenthesis: )
            staticType: B
        rightParenthesis: )
        staticType: (int, B)
      declaredFragment: package:test/part.dart bar@69
  semicolon: ;
V1: FieldDeclaration
  fields: VariableDeclarationList
    keyword: final
    variables
      VariableDeclaration
        name: bar
        equals: =
        initializer: RecordLiteral
          leftParenthesis: (
          fields
            SimpleIdentifier
              token: foo
              element: <testLibrary>::@enum::A::@constructor::new::@formalParameter::foo
              staticType: int
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: B
                  element: package:test/b.dart::@class::B
                  type: B
                element: package:test/b.dart::@class::B::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              staticType: B
          rightParenthesis: )
          staticType: (int, B)
        declaredFragment: package:test/part.dart bar@69
  semicolon: ;
  declaredFragment: <null>
''');
  }

  test_primaryInitializerScope_fieldInitializer_instance_late() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(int foo) {
  v(0);
  late final bar = foo;
//^^^^
// [diag.lateFinalFieldWithConstConstructor] Can't have a late final field in a class with a generative const constructor.
//                 ^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'foo'.
}
''');

    var node = result.findNode.singleFieldsDeclaration;
    assertResolvedNodeText(node, r'''
FieldsDeclaration
  lateKeyword: late
  constFinalOrVarKeyword: final
  variables
    Field
      name: bar
      equals: =
      initializer: UnqualifiedNameExpression
        name: foo
        resolution: InvalidNamedReadResolution
          recoveryElement: <null>
        staticType: InvalidType
      declaredFragment: <testLibraryFragment> bar@39
  semicolon: ;
V1: FieldDeclaration
  fields: VariableDeclarationList
    lateKeyword: late
    keyword: final
    variables
      VariableDeclaration
        name: bar
        equals: =
        initializer: SimpleIdentifier
          token: foo
          element: <null>
          staticType: InvalidType
        declaredFragment: <testLibraryFragment> bar@39
  semicolon: ;
  declaredFragment: <null>
''');
  }

  test_primaryInitializerScope_fieldInitializer_static() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(int foo) {
  v(0);
  static var bar = foo;
//                 ^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'foo'.
}
''');

    var node = result.findNode.singleFieldsDeclaration;
    assertResolvedNodeText(node, r'''
FieldsDeclaration
  staticKeyword: static
  constFinalOrVarKeyword: var
  variables
    Field
      name: bar
      equals: =
      initializer: UnqualifiedNameExpression
        name: foo
        resolution: InvalidNamedReadResolution
          recoveryElement: <null>
        staticType: InvalidType
      declaredFragment: <testLibraryFragment> bar@39
  semicolon: ;
V1: FieldDeclaration
  staticKeyword: static
  fields: VariableDeclarationList
    keyword: var
    variables
      VariableDeclaration
        name: bar
        equals: =
        initializer: SimpleIdentifier
          token: foo
          element: <null>
          staticType: InvalidType
        declaredFragment: <testLibraryFragment> bar@39
  semicolon: ;
  declaredFragment: <null>
''');
  }

  test_setter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E<T> {
  v;
  set foo(T a) {}
}
''');

    var node = result.findNode.setterDeclaration('set foo');
    assertResolvedNodeText(node, r'''
SetterDeclaration
  setKeyword: set
  name: foo
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: T
          element: #E0 T
          type: T
        name: a
        declaredFragment: <testLibraryFragment> a@29
          element: isPublic
            type: T
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> foo@23
    element: <testLibrary>::@enum::E::@setter::foo
      type: void Function(T)
V1: MethodDeclaration
  propertyKeyword: set
  name: foo
  parameters: FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: T
        element: #E0 T
        type: T
      name: a
      declaredFragment: <testLibraryFragment> a@29
        element: isPublic
          type: T
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> foo@23
    element: <testLibrary>::@enum::E::@setter::foo
      type: void Function(T)
''');
  }

  test_value_underscore() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E { _ }

void f() {
  E._.index;
}
''');

    var node = result.findNode.receiverPropertyExtraction('.index');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: ReceiverPropertyExtraction
    receiver: StaticQualifier
      name: E
      element: <testLibrary>::@enum::E
    operator: .
    name: _
    resolution: GetterInvocationResolution
      element: <testLibrary>::@enum::E::@getter::_
      type: E
    staticType: E
  operator: .
  name: index
  resolution: GetterInvocationResolution
    element: dart:core::@class::Enum::@getter::index
    type: int
  staticType: int
V1: PropertyAccess
  target: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@enum::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: _
      element: <testLibrary>::@enum::E::@getter::_
      staticType: E
    element: <testLibrary>::@enum::E::@getter::_
    staticType: E
  operator: .
  propertyName: SimpleIdentifier
    token: index
    element: dart:core::@class::Enum::@getter::index
    staticType: int
  staticType: int
''');
  }
}
