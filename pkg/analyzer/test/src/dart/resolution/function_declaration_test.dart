// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(FunctionDeclarationResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class FunctionDeclarationResolutionTest extends PubPackageResolutionTest {
  test_asyncGenerator_blockBody_return() async {
    var result = await resolveTestCodeWithDiagnostics('''
import 'dart:async';

Stream<int> f() async* {
  return 0;
//^^^^^^
// [diag.returnInGenerator] Can't return a value from a generator function that uses the 'async*' or 'sync*' modifier.
}
''');

    var node = result.findNode.singleTopLevelFunctionDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelFunctionDeclaration
  returnType: NamedType
    name: Stream
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: dart:async::@class::Stream
    type: Stream<int>
  name: f
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    keyword: async
    star: *
    block: Block
      leftBracket: {
      statements2
        ReturnStatement
          returnKeyword: return
          expression2: IntegerLiteral
            literal: 0
            staticType: int
          semicolon: ;
      rightBracket: }
  declaredFragment: <testLibraryFragment> f@34
    element: <testLibrary>::@function::f
      type: Stream<int> Function()
V1: FunctionDeclaration
  returnType: NamedType
    name: Stream
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: dart:async::@class::Stream
    type: Stream<int>
  name: f
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      rightParenthesis: )
    body: BlockFunctionBody
      keyword: async
      star: *
      block: Block
        leftBracket: {
        statements
          ReturnStatement
            returnKeyword: return
            expression: IntegerLiteral
              literal: 0
              staticType: int
            semicolon: ;
        rightBracket: }
    declaredFragment: <testLibraryFragment> f@34
      element: <testLibrary>::@function::f
        type: Stream<int> Function()
    staticType: Stream<int> Function()
  declaredFragment: <testLibraryFragment> f@34
    element: <testLibrary>::@function::f
      type: Stream<int> Function()
''');
  }

  test_asyncGenerator_expressionBody() async {
    var result = await resolveTestCodeWithDiagnostics('''
import 'dart:async';

Stream<int> f() async* => 0;
//                     ^^
// [diag.returnInGenerator] Can't return a value from a generator function that uses the 'async*' or 'sync*' modifier.
''');

    var node = result.findNode.singleTopLevelFunctionDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelFunctionDeclaration
  returnType: NamedType
    name: Stream
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: dart:async::@class::Stream
    type: Stream<int>
  name: f
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: ExpressionFunctionBody
    keyword: async
    star: *
    functionDefinition: =>
    expression2: IntegerLiteral
      literal: 0
      staticType: int
    semicolon: ;
  declaredFragment: <testLibraryFragment> f@34
    element: <testLibrary>::@function::f
      type: Stream<int> Function()
V1: FunctionDeclaration
  returnType: NamedType
    name: Stream
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: dart:async::@class::Stream
    type: Stream<int>
  name: f
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      rightParenthesis: )
    body: ExpressionFunctionBody
      keyword: async
      star: *
      functionDefinition: =>
      expression: IntegerLiteral
        literal: 0
        staticType: int
      semicolon: ;
    declaredFragment: <testLibraryFragment> f@34
      element: <testLibrary>::@function::f
        type: Stream<int> Function()
    staticType: Stream<int> Function()
  declaredFragment: <testLibraryFragment> f@34
    element: <testLibrary>::@function::f
      type: Stream<int> Function()
''');
  }

  test_augmentation_formalParameter_missingInAugmentation() async {
    var result = await resolveTestCodeWithDiagnostics('''
void foo(int x);
//   ^^^
// [context 1] The declaration being augmented.

augment void foo() {
//               ^
// [diag.augmentationRequiredPositionalFormalParameterCount][context 1] The augmentation has 0 required positional formal parameters, but the declaration has 1.
  x;
//^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'x'.
}
''');

    var node = result.findNode.singleUnqualifiedNameExpression;
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: x
  resolution: InvalidNamedReadResolution
    recoveryElement: <null>
  staticType: InvalidType
V1: SimpleIdentifier
  token: x
  element: <null>
  staticType: InvalidType
''');
  }

  test_augmentation_formalParameter_onlyInAugmentation() async {
    var result = await resolveTestCodeWithDiagnostics('''
void foo();
//   ^^^
// [context 1] The declaration being augmented.

augment void foo([int x = 0]) {
//               ^
// [diag.augmentationOptionalPositionalFormalParameterCount][context 1] The augmentation has 1 optional positional formal parameters, but the declaration has 0.
  x;
}
''');

    var node = result.findNode.singleUnqualifiedNameExpression;
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: x
  resolution: VariableReadResolution
    element: <testLibrary>::@function::foo::@formalParameter::x
    type: int
  staticType: int
V1: SimpleIdentifier
  token: x
  element: <testLibrary>::@function::foo::@formalParameter::x
  staticType: int
''');
  }

  test_formalParameterScope_defaultValue() async {
    var result = await resolveTestCodeWithDiagnostics('''
const foo = 0;

void bar([int foo = foo + 1]) {
}
''');

    var node = result.findNode.unqualifiedNameExpression('foo + 1');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@getter::foo
    type: int
  staticType: int
V1: SimpleIdentifier
  token: foo
  element: <testLibrary>::@getter::foo
  staticType: int
''');
  }

  test_formalParameterScope_type() async {
    var result = await resolveTestCodeWithDiagnostics('''
class a {}

void bar(a a) {
  a;
}
''');

    var node1 = result.findNode.namedType('a a');
    assertResolvedNodeText(node1, r'''
NamedType
  name: a
  element: <testLibrary>::@class::a
  type: a
''');

    var node2 = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node2, r'''
UnqualifiedNameExpression
  name: a
  resolution: VariableReadResolution
    element: <testLibrary>::@function::bar::@formalParameter::a
    type: a
  staticType: a
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@function::bar::@formalParameter::a
  staticType: a
''');
  }

  test_genericFunction_fBoundedDefaultType() async {
    var result = await resolveTestCodeWithDiagnostics('''
void m<T extends List<T>>() {}
''');

    var node = result.findNode.singleTopLevelFunctionDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelFunctionDeclaration
  returnType: NamedType
    name: void
    element: <null>
    type: void
  name: m
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
        extendsKeyword: extends
        bound: NamedType
          name: List
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: T
                element: #E0 T
                type: T
            rightBracket: >
          element: dart:core::@class::List
          type: List<T>
        declaredFragment: <testLibraryFragment> T@7
          defaultType: List<dynamic>
    rightBracket: >
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> m@5
    element: <testLibrary>::@function::m
      type: void Function<T extends List<T>>()
V1: FunctionDeclaration
  returnType: NamedType
    name: void
    element: <null>
    type: void
  name: m
  functionExpression: FunctionExpression
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          extendsKeyword: extends
          bound: NamedType
            name: List
            typeArguments: TypeArgumentList
              leftBracket: <
              arguments
                NamedType
                  name: T
                  element: #E0 T
                  type: T
              rightBracket: >
            element: dart:core::@class::List
            type: List<T>
          declaredFragment: <testLibraryFragment> T@7
            defaultType: List<dynamic>
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      rightParenthesis: )
    body: BlockFunctionBody
      block: Block
        leftBracket: {
        rightBracket: }
    declaredFragment: <testLibraryFragment> m@5
      element: <testLibrary>::@function::m
        type: void Function<T extends List<T>>()
    staticType: void Function<T extends List<T>>()
  declaredFragment: <testLibraryFragment> m@5
    element: <testLibrary>::@function::m
      type: void Function<T extends List<T>>()
''');
  }

  test_genericFunction_simpleDefaultType() async {
    var result = await resolveTestCodeWithDiagnostics('''
void m<T extends num>() {}
''');

    var node = result.findNode.singleTopLevelFunctionDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelFunctionDeclaration
  returnType: NamedType
    name: void
    element: <null>
    type: void
  name: m
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
        extendsKeyword: extends
        bound: NamedType
          name: num
          element: dart:core::@class::num
          type: num
        declaredFragment: <testLibraryFragment> T@7
          defaultType: num
    rightBracket: >
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> m@5
    element: <testLibrary>::@function::m
      type: void Function<T extends num>()
V1: FunctionDeclaration
  returnType: NamedType
    name: void
    element: <null>
    type: void
  name: m
  functionExpression: FunctionExpression
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          extendsKeyword: extends
          bound: NamedType
            name: num
            element: dart:core::@class::num
            type: num
          declaredFragment: <testLibraryFragment> T@7
            defaultType: num
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      rightParenthesis: )
    body: BlockFunctionBody
      block: Block
        leftBracket: {
        rightBracket: }
    declaredFragment: <testLibraryFragment> m@5
      element: <testLibrary>::@function::m
        type: void Function<T extends num>()
    staticType: void Function<T extends num>()
  declaredFragment: <testLibraryFragment> m@5
    element: <testLibrary>::@function::m
      type: void Function<T extends num>()
''');
  }

  test_genericLocalFunction_fBoundedDefaultType() async {
    var result = await resolveTestCodeWithDiagnostics('''
void f() {
  void m<T extends List<T>>() {}
//     ^
// [diag.unusedElement] The declaration 'm' isn't referenced.
}
''');

    var node = result.findNode.singleLocalFunctionDeclaration;
    assertResolvedNodeText(node, r'''
LocalFunctionDeclaration
  returnType: NamedType
    name: void
    element: <null>
    type: void
  name: m
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
        extendsKeyword: extends
        bound: NamedType
          name: List
          typeArguments: TypeArgumentList
            leftBracket: <
            arguments
              NamedType
                name: T
                element: #E0 T
                type: T
            rightBracket: >
          element: dart:core::@class::List
          type: List<T>
        declaredFragment: <testLibraryFragment> T@20
          defaultType: List<dynamic>
    rightBracket: >
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> m@18
    element: m@18
      type: void Function<T extends List<T>>()
V1: FunctionDeclarationStatement
  functionDeclaration: FunctionDeclaration
    returnType: NamedType
      name: void
      element: <null>
      type: void
    name: m
    functionExpression: FunctionExpression
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: T
            extendsKeyword: extends
            bound: NamedType
              name: List
              typeArguments: TypeArgumentList
                leftBracket: <
                arguments
                  NamedType
                    name: T
                    element: #E0 T
                    type: T
                rightBracket: >
              element: dart:core::@class::List
              type: List<T>
            declaredFragment: <testLibraryFragment> T@20
              defaultType: List<dynamic>
        rightBracket: >
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
      declaredFragment: <testLibraryFragment> m@18
        element: m@18
          type: void Function<T extends List<T>>()
      staticType: void Function<T extends List<T>>()
    declaredFragment: <testLibraryFragment> m@18
      element: m@18
        type: void Function<T extends List<T>>()
''');
  }

  test_genericLocalFunction_simpleDefaultType() async {
    var result = await resolveTestCodeWithDiagnostics('''
void f() {
  void m<T extends num>() {}
//     ^
// [diag.unusedElement] The declaration 'm' isn't referenced.
}
''');

    var node = result.findNode.singleLocalFunctionDeclaration;
    assertResolvedNodeText(node, r'''
LocalFunctionDeclaration
  returnType: NamedType
    name: void
    element: <null>
    type: void
  name: m
  typeParameters: TypeParameterList
    leftBracket: <
    typeParameters
      TypeParameter
        name: T
        extendsKeyword: extends
        bound: NamedType
          name: num
          element: dart:core::@class::num
          type: num
        declaredFragment: <testLibraryFragment> T@20
          defaultType: num
    rightBracket: >
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> m@18
    element: m@18
      type: void Function<T extends num>()
V1: FunctionDeclarationStatement
  functionDeclaration: FunctionDeclaration
    returnType: NamedType
      name: void
      element: <null>
      type: void
    name: m
    functionExpression: FunctionExpression
      typeParameters: TypeParameterList
        leftBracket: <
        typeParameters
          TypeParameter
            name: T
            extendsKeyword: extends
            bound: NamedType
              name: num
              element: dart:core::@class::num
              type: num
            declaredFragment: <testLibraryFragment> T@20
              defaultType: num
        rightBracket: >
      formalParameters: FormalParameterList
        leftParenthesis: (
        rightParenthesis: )
      body: BlockFunctionBody
        block: Block
          leftBracket: {
          rightBracket: }
      declaredFragment: <testLibraryFragment> m@18
        element: m@18
          type: void Function<T extends num>()
      staticType: void Function<T extends num>()
    declaredFragment: <testLibraryFragment> m@18
      element: m@18
        type: void Function<T extends num>()
''');
  }

  test_getter() async {
    var result = await resolveTestCode('''
int get foo => 0;
''');

    var node = result.findNode.singleTopLevelGetterDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelGetterDeclaration
  returnType: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  getKeyword: get
  name: foo
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression2: IntegerLiteral
      literal: 0
      staticType: int
    semicolon: ;
  declaredFragment: <testLibraryFragment> foo@8
    element: <testLibrary>::@getter::foo
      type: int Function()
V1: FunctionDeclaration
  returnType: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  propertyKeyword: get
  name: foo
  functionExpression: FunctionExpression
    body: ExpressionFunctionBody
      functionDefinition: =>
      expression: IntegerLiteral
        literal: 0
        staticType: int
      semicolon: ;
    declaredFragment: <testLibraryFragment> foo@8
      element: <testLibrary>::@getter::foo
        type: int Function()
    staticType: int Function()
  declaredFragment: <testLibraryFragment> foo@8
    element: <testLibrary>::@getter::foo
      type: int Function()
''');
  }

  test_getter_augmentation_formalParameter_onlyInAugmentation() async {
    var result = await resolveTestCodeWithDiagnostics('''
int get foo;

augment int get foo([int x = 0]) => x;
//                 ^
// [diag.getterWithParameters] Getters must be declared without a parameter list.
''');

    var node = result.findNode.singleUnqualifiedNameExpression;
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: x
  resolution: VariableReadResolution
    element: x@null
    type: int
  staticType: int
V1: SimpleIdentifier
  token: x
  element: x@null
  staticType: int
''');
  }

  test_getter_formalParameters() async {
    var result = await resolveTestCodeWithDiagnostics('''
int get foo(double a) => 0;
//         ^
// [diag.getterWithParameters] Getters must be declared without a parameter list.
''');

    var node = result.findNode.singleTopLevelGetterDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelGetterDeclaration
  returnType: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  getKeyword: get
  name: foo
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: double
          element: dart:core::@class::double
          type: double
        name: a
        declaredFragment: <testLibraryFragment> a@19
          element: isPublic
            type: double
    rightParenthesis: )
  body: ExpressionFunctionBody
    functionDefinition: =>
    expression2: IntegerLiteral
      literal: 0
      staticType: int
    semicolon: ;
  declaredFragment: <testLibraryFragment> foo@8
    element: <testLibrary>::@getter::foo
      type: int Function(double)
V1: FunctionDeclaration
  returnType: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  propertyKeyword: get
  name: foo
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: double
          element: dart:core::@class::double
          type: double
        name: a
        declaredFragment: <testLibraryFragment> a@19
          element: isPublic
            type: double
      rightParenthesis: )
    body: ExpressionFunctionBody
      functionDefinition: =>
      expression: IntegerLiteral
        literal: 0
        staticType: int
      semicolon: ;
    declaredFragment: <testLibraryFragment> foo@8
      element: <testLibrary>::@getter::foo
        type: int Function(double)
    staticType: int Function(double)
  declaredFragment: <testLibraryFragment> foo@8
    element: <testLibrary>::@getter::foo
      type: int Function(double)
''');
  }

  test_setter() async {
    var result = await resolveTestCodeWithDiagnostics('''
set foo(int value) {
  value;
}
''');

    var node = result.findNode.singleTopLevelSetterDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelSetterDeclaration
  setKeyword: set
  name: foo
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: value
        declaredFragment: <testLibraryFragment> value@12
          element: isPublic
            type: int
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      statements2
        ExpressionStatement
          expression2: UnqualifiedNameExpression
            name: value
            resolution: VariableReadResolution
              element: <testLibrary>::@setter::foo::@formalParameter::value
              type: int
            staticType: int
          semicolon: ;
      rightBracket: }
  declaredFragment: <testLibraryFragment> foo@4
    element: <testLibrary>::@setter::foo
      type: void Function(int)
V1: FunctionDeclaration
  propertyKeyword: set
  name: foo
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: value
        declaredFragment: <testLibraryFragment> value@12
          element: isPublic
            type: int
      rightParenthesis: )
    body: BlockFunctionBody
      block: Block
        leftBracket: {
        statements
          ExpressionStatement
            expression: SimpleIdentifier
              token: value
              element: <testLibrary>::@setter::foo::@formalParameter::value
              staticType: int
            semicolon: ;
        rightBracket: }
    declaredFragment: <testLibraryFragment> foo@4
      element: <testLibrary>::@setter::foo
        type: void Function(int)
    staticType: void Function(int)
  declaredFragment: <testLibraryFragment> foo@4
    element: <testLibrary>::@setter::foo
      type: void Function(int)
''');
  }

  test_setter_documentationComment_formalParameter() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [value]
set foo(int value) {}
''');

    var node = result.findNode.singleTopLevelSetterDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelSetterDeclaration
  documentationComment: Comment
    references
      CommentReference
        components
          CommentReferenceComponent
            name: value
            element: <testLibrary>::@setter::foo::@formalParameter::value
        element: <testLibrary>::@setter::foo::@formalParameter::value
    tokens
      /// [value]
  setKeyword: set
  name: foo
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: value
        declaredFragment: <testLibraryFragment> value@24
          element: isPublic
            type: int
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> foo@16
    element: <testLibrary>::@setter::foo
      type: void Function(int)
V1: FunctionDeclaration
  documentationComment: Comment
    references
      CommentReference
        expression: SimpleIdentifier
          token: value
          element: <testLibrary>::@setter::foo::@formalParameter::value
          staticType: null
    tokens
      /// [value]
  propertyKeyword: set
  name: foo
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: value
        declaredFragment: <testLibraryFragment> value@24
          element: isPublic
            type: int
      rightParenthesis: )
    body: BlockFunctionBody
      block: Block
        leftBracket: {
        rightBracket: }
    declaredFragment: <testLibraryFragment> foo@16
      element: <testLibrary>::@setter::foo
        type: void Function(int)
    staticType: void Function(int)
  declaredFragment: <testLibraryFragment> foo@16
    element: <testLibrary>::@setter::foo
      type: void Function(int)
''');
  }

  test_syncGenerator_blockBody_return() async {
    var result = await resolveTestCodeWithDiagnostics('''
Iterable<int> f() sync* {
  return 0;
//^^^^^^
// [diag.returnInGenerator] Can't return a value from a generator function that uses the 'async*' or 'sync*' modifier.
}
''');

    var node = result.findNode.singleTopLevelFunctionDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelFunctionDeclaration
  returnType: NamedType
    name: Iterable
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: dart:core::@class::Iterable
    type: Iterable<int>
  name: f
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    keyword: sync
    star: *
    block: Block
      leftBracket: {
      statements2
        ReturnStatement
          returnKeyword: return
          expression2: IntegerLiteral
            literal: 0
            staticType: int
          semicolon: ;
      rightBracket: }
  declaredFragment: <testLibraryFragment> f@14
    element: <testLibrary>::@function::f
      type: Iterable<int> Function()
V1: FunctionDeclaration
  returnType: NamedType
    name: Iterable
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: dart:core::@class::Iterable
    type: Iterable<int>
  name: f
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      rightParenthesis: )
    body: BlockFunctionBody
      keyword: sync
      star: *
      block: Block
        leftBracket: {
        statements
          ReturnStatement
            returnKeyword: return
            expression: IntegerLiteral
              literal: 0
              staticType: int
            semicolon: ;
        rightBracket: }
    declaredFragment: <testLibraryFragment> f@14
      element: <testLibrary>::@function::f
        type: Iterable<int> Function()
    staticType: Iterable<int> Function()
  declaredFragment: <testLibraryFragment> f@14
    element: <testLibrary>::@function::f
      type: Iterable<int> Function()
''');
  }

  test_syncGenerator_expressionBody() async {
    var result = await resolveTestCodeWithDiagnostics('''
Iterable<int> f() sync* => 0;
//                      ^^
// [diag.returnInGenerator] Can't return a value from a generator function that uses the 'async*' or 'sync*' modifier.
''');

    var node = result.findNode.singleTopLevelFunctionDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelFunctionDeclaration
  returnType: NamedType
    name: Iterable
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: dart:core::@class::Iterable
    type: Iterable<int>
  name: f
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: ExpressionFunctionBody
    keyword: sync
    star: *
    functionDefinition: =>
    expression2: IntegerLiteral
      literal: 0
      staticType: int
    semicolon: ;
  declaredFragment: <testLibraryFragment> f@14
    element: <testLibrary>::@function::f
      type: Iterable<int> Function()
V1: FunctionDeclaration
  returnType: NamedType
    name: Iterable
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    element: dart:core::@class::Iterable
    type: Iterable<int>
  name: f
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      rightParenthesis: )
    body: ExpressionFunctionBody
      keyword: sync
      star: *
      functionDefinition: =>
      expression: IntegerLiteral
        literal: 0
        staticType: int
      semicolon: ;
    declaredFragment: <testLibraryFragment> f@14
      element: <testLibrary>::@function::f
        type: Iterable<int> Function()
    staticType: Iterable<int> Function()
  declaredFragment: <testLibraryFragment> f@14
    element: <testLibrary>::@function::f
      type: Iterable<int> Function()
''');
  }

  test_wildCardFunction() async {
    var result = await resolveTestCodeWithDiagnostics('''
_() {}
// [diag.unusedElement][column 1][length 1] The declaration '_' isn't referenced.
''');

    var node = result.findNode.singleTopLevelFunctionDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelFunctionDeclaration
  name: _
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> _@0
    element: <testLibrary>::@function::_
      type: dynamic Function()
V1: FunctionDeclaration
  name: _
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      rightParenthesis: )
    body: BlockFunctionBody
      block: Block
        leftBracket: {
        rightBracket: }
    declaredFragment: <testLibraryFragment> _@0
      element: <testLibrary>::@function::_
        type: dynamic Function()
    staticType: dynamic Function()
  declaredFragment: <testLibraryFragment> _@0
    element: <testLibrary>::@function::_
      type: dynamic Function()
''');
  }

  test_wildCardFunction_beforeWildcardVariables() async {
    var result = await resolveTestCodeWithDiagnostics('''
// %before-language-feature: wildcard-variables

_() {}
// [diag.unusedElement][column 1][length 1] The declaration '_' isn't referenced.
''');

    var node = result.findNode.singleTopLevelFunctionDeclaration;
    assertResolvedNodeText(node, r'''
TopLevelFunctionDeclaration
  name: _
  formalParameters: FormalParameterList
    leftParenthesis: (
    rightParenthesis: )
  body: BlockFunctionBody
    block: Block
      leftBracket: {
      rightBracket: }
  declaredFragment: <testLibraryFragment> _@16
    element: <testLibrary>::@function::_
      type: dynamic Function()
V1: FunctionDeclaration
  name: _
  functionExpression: FunctionExpression
    formalParameters: FormalParameterList
      leftParenthesis: (
      rightParenthesis: )
    body: BlockFunctionBody
      block: Block
        leftBracket: {
        rightBracket: }
    declaredFragment: <testLibraryFragment> _@16
      element: <testLibrary>::@function::_
        type: dynamic Function()
    staticType: dynamic Function()
  declaredFragment: <testLibraryFragment> _@16
    element: <testLibrary>::@function::_
      type: dynamic Function()
''');
  }

  test_wildcardFunctionTypeParameter() async {
    // Corresponding language test:
    // language/wildcard_variables/multiple/local_declaration_type_parameter_error_test

    var result = await resolveTestCodeWithDiagnostics(r'''
void f<_ extends void Function<_>(_, _), _>() {}
//                                ^
// [diag.undefinedClass] Undefined class '_'.
//                                   ^
// [diag.undefinedClass] Undefined class '_'.
''');

    var node = result.findNode.typeParameter('<_>');
    assertResolvedNodeText(node, r'''
TypeParameter
  name: _
  extendsKeyword: extends
  bound: GenericFunctionType
    returnType: NamedType
      name: void
      element: <null>
      type: void
    functionKeyword: Function
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: _
          declaredFragment: <testLibraryFragment> _@31
            defaultType: null
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: _
            element: <null>
            type: InvalidType
          declaredFragment: <testLibraryFragment> null@null
            element: isPrivate
              type: InvalidType
        RegularFormalParameter
          type: NamedType
            name: _
            element: <null>
            type: InvalidType
          declaredFragment: <testLibraryFragment> null@null
            element: isPrivate
              type: InvalidType
      rightParenthesis: )
    formalParameters(v1): FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: _
          element: <null>
          type: InvalidType
        declaredFragment: <testLibraryFragment> null@null
          element: isPrivate
            type: InvalidType
      parameter: RegularFormalParameter
        type: NamedType
          name: _
          element: <null>
          type: InvalidType
        declaredFragment: <testLibraryFragment> null@null
          element: isPrivate
            type: InvalidType
      rightParenthesis: )
    declaredFragment: GenericFunctionTypeElement
      parameters
        <empty>
          kind: required positional
          element:
            type: InvalidType
        <empty>
          kind: required positional
          element:
            type: InvalidType
      returnType: void
      type: void Function<_>(InvalidType, InvalidType)
    type: void Function<_>(InvalidType, InvalidType)
  declaredFragment: <testLibraryFragment> _@7
    defaultType: void Function<_>(InvalidType, InvalidType)
''');
  }
}
