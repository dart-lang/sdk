// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ForElementResolutionTest_ForEachPartsWithDeclaration);
    defineReflectiveTests(ForElementResolutionTest_ForEachPartsWithIdentifier);
    defineReflectiveTests(ForElementResolutionTest_ForEachPartsWithPattern);
    defineReflectiveTests(
      ForElementResolutionTest_ForEachPartsWithPattern_await,
    );
    defineReflectiveTests(ForElementResolutionTest_ForPartsWithDeclarations);
    defineReflectiveTests(ForElementResolutionTest_ForPartsWithExpression);
    defineReflectiveTests(ForElementResolutionTest_ForPartsWithPattern);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ForElementResolutionTest_ForEachPartsWithDeclaration
    extends PubPackageResolutionTest {
  test_async_loopVariable_var_stream() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Stream<int> values) async {
  <int>[await for (var v in values) v];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithDeclaration
    loopVariable: DeclaredIdentifier
      keyword: var
      name: v
      declaredFragment: isPublic v@58
        element: hasImplicitType isPublic
          type: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: values
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::values
        type: Stream<int>
      staticType: Stream<int>
    iterable(v1): SimpleIdentifier
      token: values
      element: <testLibrary>::@function::f::@formalParameter::values
      staticType: Stream<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: v
    resolution: VariableReadResolution
      element: v@58
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: v
    element: v@58
    staticType: int
''');
  }

  test_async_metadata_closure() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? o);
}

f(x) async => [await for (@A(() {}) var a in x) 0];
//                           ^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
//                                      ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithDeclaration
    loopVariable: DeclaredIdentifier
      metadata
        Annotation
          atSign: @
          expression: TypeQualifiedConstructorInvocation
            constructorReference: ConstructorReference2
              qualifier: ConstructorQualifier
                name: A
                element: <testLibrary>::@class::A
                type: A
              element: <testLibrary>::@class::A::@constructor::new
            argumentList: ArgumentList
              leftParenthesis: (
              arguments2
                FunctionExpression
                  formalParameters: FormalParameterList
                    leftParenthesis: (
                    rightParenthesis: )
                  body: BlockFunctionBody
                    block: Block
                      leftBracket: {
                      rightBracket: }
                  declaredFragment: <testLibraryFragment> null@null
                    element: null@null
                      type: Null Function()
                  correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                  staticType: Null Function()
              rightParenthesis: )
            staticType: A
          name: SimpleIdentifier
            token: A
            element: <testLibrary>::@class::A
            staticType: null
          arguments: ArgumentList
            leftParenthesis: (
            arguments
              FunctionExpression
                formalParameters: FormalParameterList
                  leftParenthesis: (
                  rightParenthesis: )
                body: BlockFunctionBody
                  block: Block
                    leftBracket: {
                    rightBracket: }
                declaredFragment: <testLibraryFragment> null@null
                  element: null@null
                    type: Null Function()
                correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                staticType: Null Function()
            rightParenthesis: )
          element: <testLibrary>::@class::A::@constructor::new
      keyword: var
      name: a
      declaredFragment: isPublic a@75
        element: hasImplicitType isPublic
          type: dynamic
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_loopVariable_var_iterable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  <int>[for (var i in [1]) i]; // 1
  <double>[for (var i in [1.1]) i]; // 2
}
''');

    var node1 = result.findNode.unqualifiedNameExpression('i]; // 1');
    assertResolvedNodeText(node1, r'''
UnqualifiedNameExpression
  name: i
  resolution: VariableReadResolution
    element: i@26
    type: int
  staticType: int
V1: SimpleIdentifier
  token: i
  element: i@26
  staticType: int
''');

    var node2 = result.findNode.unqualifiedNameExpression('i]; // 2');
    assertResolvedNodeText(node2, r'''
UnqualifiedNameExpression
  name: i
  resolution: VariableReadResolution
    element: i@65
    type: double
  staticType: double
V1: SimpleIdentifier
  token: i
  element: i@65
  staticType: double
''');
  }

  test_sync_metadata_closure() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? o);
}

f(x) => [for (@A(() {}) var a in x) 0];
//               ^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
//                          ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithDeclaration
    loopVariable: DeclaredIdentifier
      metadata
        Annotation
          atSign: @
          expression: TypeQualifiedConstructorInvocation
            constructorReference: ConstructorReference2
              qualifier: ConstructorQualifier
                name: A
                element: <testLibrary>::@class::A
                type: A
              element: <testLibrary>::@class::A::@constructor::new
            argumentList: ArgumentList
              leftParenthesis: (
              arguments2
                FunctionExpression
                  formalParameters: FormalParameterList
                    leftParenthesis: (
                    rightParenthesis: )
                  body: BlockFunctionBody
                    block: Block
                      leftBracket: {
                      rightBracket: }
                  declaredFragment: <testLibraryFragment> null@null
                    element: null@null
                      type: Null Function()
                  correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                  staticType: Null Function()
              rightParenthesis: )
            staticType: A
          name: SimpleIdentifier
            token: A
            element: <testLibrary>::@class::A
            staticType: null
          arguments: ArgumentList
            leftParenthesis: (
            arguments
              FunctionExpression
                formalParameters: FormalParameterList
                  leftParenthesis: (
                  rightParenthesis: )
                body: BlockFunctionBody
                  block: Block
                    leftBracket: {
                    rightBracket: }
                declaredFragment: <testLibraryFragment> null@null
                  element: null@null
                    type: Null Function()
                correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                staticType: Null Function()
            rightParenthesis: )
          element: <testLibrary>::@class::A::@constructor::new
      keyword: var
      name: a
      declaredFragment: isPublic a@63
        element: hasImplicitType isPublic
          type: dynamic
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_metadata_forElement() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? o);
}

f(x) => [for (@A([for (var i in []) i]) var a in x) 0];
//                ^^^^^^^^^^^^^^^^^^^
// [diag.constEvalForElement] Constant expressions don't support 'for' elements.
//                                          ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.forElement('for (@A');
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithDeclaration
    loopVariable: DeclaredIdentifier
      metadata
        Annotation
          atSign: @
          expression: TypeQualifiedConstructorInvocation
            constructorReference: ConstructorReference2
              qualifier: ConstructorQualifier
                name: A
                element: <testLibrary>::@class::A
                type: A
              element: <testLibrary>::@class::A::@constructor::new
            argumentList: ArgumentList
              leftParenthesis: (
              arguments2
                ListLiteral
                  leftBracket: [
                  elements2
                    ForElement
                      forKeyword: for
                      leftParenthesis: (
                      forLoopParts: ForEachPartsWithDeclaration
                        loopVariable: DeclaredIdentifier
                          keyword: var
                          name: i
                          declaredFragment: isPublic i@62
                            element: hasImplicitType isPublic
                              type: dynamic
                        inKeyword: in
                        iterable2: ListLiteral
                          leftBracket: [
                          rightBracket: ]
                          staticType: List<dynamic>
                      rightParenthesis: )
                      body2: UnqualifiedNameExpression
                        name: i
                        resolution: VariableReadResolution
                          element: i@62
                          type: dynamic
                        staticType: dynamic
                      body(v1): SimpleIdentifier
                        token: i
                        element: i@62
                        staticType: dynamic
                  rightBracket: ]
                  correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                  staticType: List<dynamic>
              rightParenthesis: )
            staticType: A
          name: SimpleIdentifier
            token: A
            element: <testLibrary>::@class::A
            staticType: null
          arguments: ArgumentList
            leftParenthesis: (
            arguments
              ListLiteral
                leftBracket: [
                elements
                  ForElement
                    forKeyword: for
                    leftParenthesis: (
                    forLoopParts: ForEachPartsWithDeclaration
                      loopVariable: DeclaredIdentifier
                        keyword: var
                        name: i
                        declaredFragment: isPublic i@62
                          element: hasImplicitType isPublic
                            type: dynamic
                      inKeyword: in
                      iterable: ListLiteral
                        leftBracket: [
                        rightBracket: ]
                        staticType: List<dynamic>
                    rightParenthesis: )
                    body: SimpleIdentifier
                      token: i
                      element: i@62
                      staticType: dynamic
                rightBracket: ]
                correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                staticType: List<dynamic>
            rightParenthesis: )
          element: <testLibrary>::@class::A::@constructor::new
      keyword: var
      name: a
      declaredFragment: isPublic a@79
        element: hasImplicitType isPublic
          type: dynamic
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_metadata_write_closureBeforeLoop() async {
    // The pre-pass must visit the metadata of the loop variable before the
    // iterable, as `ForResolver` resolves it.
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C(Object? o);
}

void f() {
  int? x = 0;
  () => x;
  [for (@C(x = null) var y in <int>[]) y];
//         ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
}
''');
  }
}

@reflectiveTest
class ForElementResolutionTest_ForEachPartsWithIdentifier
    extends PubPackageResolutionTest {
  test_async_iterable_stream() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(v, Stream<int> values) async {
  <int>[await for (v in values) v];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithIdentifier
    target: UnqualifiedNameAssignmentTarget
      name: v
      read: <null>
      write: VariableWriteResolution
        element: <testLibrary>::@function::f::@formalParameter::v
        acceptedType: dynamic
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: values
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::values
        type: Stream<int>
      staticType: Stream<int>
    iterable(v1): SimpleIdentifier
      token: values
      element: <testLibrary>::@function::f::@formalParameter::values
      staticType: Stream<int>
    identifier: SimpleIdentifier
      token: v
      element: <testLibrary>::@function::f::@formalParameter::v
      staticType: dynamic
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: v
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::v
      type: dynamic
    staticType: dynamic
  body(v1): SimpleIdentifier
    token: v
    element: <testLibrary>::@function::f::@formalParameter::v
    staticType: dynamic
''');
  }

  test_sync_iterable_contextType_fromInstanceSetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
T g<T>() => throw 0;

class C {
  set x(int value) {}

  void f() {
    [for (x in g()) 0];
  }
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithIdentifier
    target: UnqualifiedNameAssignmentTarget
      name: x
      read: <null>
      write: SetterInvocationResolution
        element: <testLibrary>::@class::C::@setter::x
        acceptedType: int
    inKeyword: in
    iterable2: UnqualifiedFunctionInvocation
      name: g
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      resolution: ExecutableInvocationResolution
        element: <testLibrary>::@function::g
        invokeType: Iterable<int> Function()
        type: Iterable<int>
      staticType: Iterable<int>
      typeArgumentTypes
        Iterable<int>
    iterable(v1): MethodInvocation
      methodName: SimpleIdentifier
        token: g
        element: <testLibrary>::@function::g
        staticType: T Function<T>()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: Iterable<int> Function()
      staticType: Iterable<int>
      typeArgumentTypes
        Iterable<int>
    identifier: SimpleIdentifier
      token: x
      element: <testLibrary>::@class::C::@setter::x
      staticType: int
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_iterable_contextType_fromTopLevelSetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
T g<T>() => throw 0;

set x(int value) {}

void f() {
  [for (x in g()) 0];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithIdentifier
    target: UnqualifiedNameAssignmentTarget
      name: x
      read: <null>
      write: SetterInvocationResolution
        element: <testLibrary>::@setter::x
        acceptedType: int
    inKeyword: in
    iterable2: UnqualifiedFunctionInvocation
      name: g
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      resolution: ExecutableInvocationResolution
        element: <testLibrary>::@function::g
        invokeType: Iterable<int> Function()
        type: Iterable<int>
      staticType: Iterable<int>
      typeArgumentTypes
        Iterable<int>
    iterable(v1): MethodInvocation
      methodName: SimpleIdentifier
        token: g
        element: <testLibrary>::@function::g
        staticType: T Function<T>()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: Iterable<int> Function()
      staticType: Iterable<int>
      typeArgumentTypes
        Iterable<int>
    identifier: SimpleIdentifier
      token: x
      element: <testLibrary>::@setter::x
      staticType: int
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_iterable_list() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(v, List<int> values) {
  [for (v in values) v];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithIdentifier
    target: UnqualifiedNameAssignmentTarget
      name: v
      read: <null>
      write: VariableWriteResolution
        element: <testLibrary>::@function::f::@formalParameter::v
        acceptedType: dynamic
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: values
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::values
        type: List<int>
      staticType: List<int>
    iterable(v1): SimpleIdentifier
      token: values
      element: <testLibrary>::@function::f::@formalParameter::values
      staticType: List<int>
    identifier: SimpleIdentifier
      token: v
      element: <testLibrary>::@function::f::@formalParameter::v
      staticType: dynamic
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: v
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::v
      type: dynamic
    staticType: dynamic
  body(v1): SimpleIdentifier
    token: v
    element: <testLibrary>::@function::f::@formalParameter::v
    staticType: dynamic
''');
  }

  test_sync_iterable_super() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A implements Iterable<int> {
  void f(v) {
    [for (v in super) 0];
//             ^^^^^
// [diag.missingAssignableSelector] Missing selector such as '.identifier' or '[0]'.
  }
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithIdentifier
    target: UnqualifiedNameAssignmentTarget
      name: v
      read: <null>
      write: VariableWriteResolution
        element: <testLibrary>::@class::A::@method::f::@formalParameter::v
        acceptedType: dynamic
    inKeyword: in
    iterable2: InvalidSuperExpression
      superReference: SuperReference
        superKeyword: super
      staticType: InvalidType
    iterable(v1): SuperExpression
      superKeyword: super
      staticType: A
    identifier: SimpleIdentifier
      token: v
      element: <testLibrary>::@class::A::@method::f::@formalParameter::v
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_iterable_topLevelVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int v = 0;
main() {
  <int>[for (v in [1, 2, 3]) v];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithIdentifier
    target: UnqualifiedNameAssignmentTarget
      name: v
      read: <null>
      write: SetterInvocationResolution
        element: <testLibrary>::@setter::v
        acceptedType: int
    inKeyword: in
    iterable2: ListLiteral
      leftBracket: [
      elements2
        IntegerLiteral
          literal: 1
          staticType: int
        IntegerLiteral
          literal: 2
          staticType: int
        IntegerLiteral
          literal: 3
          staticType: int
      rightBracket: ]
      staticType: List<int>
    identifier: SimpleIdentifier
      token: v
      element: <testLibrary>::@setter::v
      staticType: int
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: v
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::v
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: v
    element: <testLibrary>::@getter::v
    staticType: int
''');
  }

  test_sync_scope_iterable_uses_outer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(dynamic v) {
  [for (v in v) 0];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithIdentifier
    target: UnqualifiedNameAssignmentTarget
      name: v
      read: <null>
      write: VariableWriteResolution
        element: <testLibrary>::@function::f::@formalParameter::v
        acceptedType: dynamic
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: v
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::v
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: v
      element: <testLibrary>::@function::f::@formalParameter::v
      staticType: dynamic
    identifier: SimpleIdentifier
      token: v
      element: <testLibrary>::@function::f::@formalParameter::v
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }
}

@reflectiveTest
class ForElementResolutionTest_ForEachPartsWithPattern
    extends PubPackageResolutionTest {
  test_sync_iterable_contextType_patternVariable_typed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  [for (var (int a) in g()) a];
}

T g<T>() => throw 0;
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        declaredFragment: isPublic a@28
          element: isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedFunctionInvocation
      name: g
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      resolution: ExecutableInvocationResolution
        element: <testLibrary>::@function::g
        invokeType: Iterable<int> Function()
        type: Iterable<int>
      staticType: Iterable<int>
      typeArgumentTypes
        Iterable<int>
    iterable(v1): MethodInvocation
      methodName: SimpleIdentifier
        token: g
        element: <testLibrary>::@function::g
        staticType: T Function<T>()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: Iterable<int> Function()
      staticType: Iterable<int>
      typeArgumentTypes
        Iterable<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@28
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@28
    staticType: int
''');
  }

  test_sync_iterable_contextType_patternVariable_untyped() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  [for (var (a) in g()) a];
}

T g<T>() => throw 0;
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@24
          element: hasImplicitType isPublic
            type: Object?
        matchedValueType: Object?
      rightParenthesis: )
      matchedValueType: Object?
    inKeyword: in
    iterable2: UnqualifiedFunctionInvocation
      name: g
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      resolution: ExecutableInvocationResolution
        element: <testLibrary>::@function::g
        invokeType: Iterable<Object?> Function()
        type: Iterable<Object?>
      staticType: Iterable<Object?>
      typeArgumentTypes
        Iterable<Object?>
    iterable(v1): MethodInvocation
      methodName: SimpleIdentifier
        token: g
        element: <testLibrary>::@function::g
        staticType: T Function<T>()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: Iterable<Object?> Function()
      staticType: Iterable<Object?>
      typeArgumentTypes
        Iterable<Object?>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@24
      type: Object?
    staticType: Object?
  body(v1): SimpleIdentifier
    token: a
    element: a@24
    staticType: Object?
''');
  }

  test_sync_iterable_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(x) {
  [for (var (a) in x) a];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@25
          element: hasImplicitType isPublic
            type: dynamic
        matchedValueType: dynamic
      rightParenthesis: )
      matchedValueType: dynamic
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@25
      type: dynamic
    staticType: dynamic
  body(v1): SimpleIdentifier
    token: a
    element: a@25
    staticType: dynamic
''');
  }

  test_sync_iterable_list() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(List<int> x) {
  [for (var (a) in x) a];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@35
          element: hasImplicitType isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: List<int>
      staticType: List<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: List<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@35
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@35
    staticType: int
''');
  }

  test_sync_iterable_object() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Object x) {
  [for (var (a) in x) a];
//                 ^
// [diag.forInOfInvalidType] The type 'Object' used in the 'for' loop must implement 'Iterable'.
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@32
          element: hasImplicitType isPublic
            type: InvalidType
        matchedValueType: InvalidType
      rightParenthesis: )
      matchedValueType: InvalidType
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: Object
      staticType: Object
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: Object
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@32
      type: InvalidType
    staticType: InvalidType
  body(v1): SimpleIdentifier
    token: a
    element: a@32
    staticType: InvalidType
''');
  }

  test_sync_keyword_final_patternVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(List<int> x) {
  [for (final (a) in x) a];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: final
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isFinal isPublic a@37
          element: hasImplicitType isFinal isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: List<int>
      staticType: List<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: List<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@37
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@37
    staticType: int
''');
  }

  test_sync_metadata_closure() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? o);
}

f(x) => [for (@A(() {}) var [a] in x) 0];
//               ^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
//                           ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    metadata
      Annotation
        atSign: @
        expression: TypeQualifiedConstructorInvocation
          constructorReference: ConstructorReference2
            qualifier: ConstructorQualifier
              name: A
              element: <testLibrary>::@class::A
              type: A
            element: <testLibrary>::@class::A::@constructor::new
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              FunctionExpression
                formalParameters: FormalParameterList
                  leftParenthesis: (
                  rightParenthesis: )
                body: BlockFunctionBody
                  block: Block
                    leftBracket: {
                    rightBracket: }
                declaredFragment: <testLibraryFragment> null@null
                  element: null@null
                    type: Null Function()
                correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                staticType: Null Function()
            rightParenthesis: )
          staticType: A
        name: SimpleIdentifier
          token: A
          element: <testLibrary>::@class::A
          staticType: null
        arguments: ArgumentList
          leftParenthesis: (
          arguments
            FunctionExpression
              formalParameters: FormalParameterList
                leftParenthesis: (
                rightParenthesis: )
              body: BlockFunctionBody
                block: Block
                  leftBracket: {
                  rightBracket: }
              declaredFragment: <testLibraryFragment> null@null
                element: null@null
                  type: Null Function()
              correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
              staticType: Null Function()
          rightParenthesis: )
        element: <testLibrary>::@class::A::@constructor::new
    keyword: var
    pattern: ListPattern
      leftBracket: [
      elements
        DeclaredVariablePattern
          name: a
          declaredFragment: isPublic a@64
            element: hasImplicitType isPublic
              type: dynamic
          matchedValueType: dynamic
      rightBracket: ]
      matchedValueType: dynamic
      requiredType: List<dynamic>
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_metadata_forElement() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? o);
}

f(x) => [for (@A([for (var i in []) i]) var [a] in x) 0];
//                ^^^^^^^^^^^^^^^^^^^
// [diag.constEvalForElement] Constant expressions don't support 'for' elements.
//                                           ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.forElement('for (@A');
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    metadata
      Annotation
        atSign: @
        expression: TypeQualifiedConstructorInvocation
          constructorReference: ConstructorReference2
            qualifier: ConstructorQualifier
              name: A
              element: <testLibrary>::@class::A
              type: A
            element: <testLibrary>::@class::A::@constructor::new
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              ListLiteral
                leftBracket: [
                elements2
                  ForElement
                    forKeyword: for
                    leftParenthesis: (
                    forLoopParts: ForEachPartsWithDeclaration
                      loopVariable: DeclaredIdentifier
                        keyword: var
                        name: i
                        declaredFragment: isPublic i@62
                          element: hasImplicitType isPublic
                            type: dynamic
                      inKeyword: in
                      iterable2: ListLiteral
                        leftBracket: [
                        rightBracket: ]
                        staticType: List<dynamic>
                    rightParenthesis: )
                    body2: UnqualifiedNameExpression
                      name: i
                      resolution: VariableReadResolution
                        element: i@62
                        type: dynamic
                      staticType: dynamic
                    body(v1): SimpleIdentifier
                      token: i
                      element: i@62
                      staticType: dynamic
                rightBracket: ]
                correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                staticType: List<dynamic>
            rightParenthesis: )
          staticType: A
        name: SimpleIdentifier
          token: A
          element: <testLibrary>::@class::A
          staticType: null
        arguments: ArgumentList
          leftParenthesis: (
          arguments
            ListLiteral
              leftBracket: [
              elements
                ForElement
                  forKeyword: for
                  leftParenthesis: (
                  forLoopParts: ForEachPartsWithDeclaration
                    loopVariable: DeclaredIdentifier
                      keyword: var
                      name: i
                      declaredFragment: isPublic i@62
                        element: hasImplicitType isPublic
                          type: dynamic
                    inKeyword: in
                    iterable: ListLiteral
                      leftBracket: [
                      rightBracket: ]
                      staticType: List<dynamic>
                  rightParenthesis: )
                  body: SimpleIdentifier
                    token: i
                    element: i@62
                    staticType: dynamic
              rightBracket: ]
              correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
              staticType: List<dynamic>
          rightParenthesis: )
        element: <testLibrary>::@class::A::@constructor::new
    keyword: var
    pattern: ListPattern
      leftBracket: [
      elements
        DeclaredVariablePattern
          name: a
          declaredFragment: isPublic a@80
            element: hasImplicitType isPublic
              type: dynamic
          matchedValueType: dynamic
      rightBracket: ]
      matchedValueType: dynamic
      requiredType: List<dynamic>
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_metadata_shadowing() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const a = 0;
void f(List<int> x) {
  [for (@a var (a) in x) a];
//      ^^
// [diag.invalidAnnotation] Annotation must be either a const variable reference or const constructor invocation.
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    metadata
      Annotation
        atSign: @
        expression: UnqualifiedNameExpression
          name: a
          resolution: VariableReadResolution
            element: a@51
            type: InvalidType
          staticType: InvalidType
        name: SimpleIdentifier
          token: a
          element: a@51
          staticType: null
        element: a@51
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@51
          element: hasImplicitType isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: List<int>
      staticType: List<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: List<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@51
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@51
    staticType: int
''');
  }

  test_sync_metadata_write_closureBeforeLoop() async {
    // The pre-pass must visit the metadata of the pattern before the
    // iterable, as `ForResolver` resolves it.
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C(Object? o);
}

void f() {
  int? x = 0;
  () => x;
  [for (@C(x = null) var (y) in <int>[]) y];
//         ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
}
''');
  }

  test_sync_pattern_list_relational_closure() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(x) => [for (var [== (() {})] in x) 0];
//                 ^^^^^^^^^^
// [diag.refutablePatternInIrrefutableContext] Refutable patterns can't be used in an irrefutable context.
//                     ^^^^^
// [diag.nonConstantRelationalPatternExpression] The relational pattern expression must be a constant.
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ListPattern
      leftBracket: [
      elements
        RelationalPattern
          operator: ==
          operand2: ParenthesizedExpression
            leftParenthesis: (
            expression2: FunctionExpression
              formalParameters: FormalParameterList
                leftParenthesis: (
                rightParenthesis: )
              body: BlockFunctionBody
                block: Block
                  leftBracket: {
                  rightBracket: }
              declaredFragment: <testLibraryFragment> null@null
                element: null@null
                  type: Null Function()
              staticType: Null Function()
            rightParenthesis: )
            staticType: Null Function()
          element: dart:core::@class::Object::@method::==
          matchedValueType: dynamic
      rightBracket: ]
      matchedValueType: dynamic
      requiredType: List<dynamic>
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_pattern_map_key_closure() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(x) => [for (var {() {}: a} in x) 0];
//                 ^^^^^
// [diag.nonConstantMapPatternKey] Key expressions in map patterns must be constants.
//                        ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: MapPattern
      leftBracket: {
      elements
        MapPatternEntry
          key2: FunctionExpression
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
            declaredFragment: <testLibraryFragment> null@null
              element: null@null
                type: Null Function()
            staticType: Null Function()
          separator: :
          value: DeclaredVariablePattern
            name: a
            declaredFragment: isPublic a@26
              element: hasImplicitType isPublic
                type: dynamic
            matchedValueType: dynamic
      rightBracket: }
      matchedValueType: dynamic
      requiredType: Map<dynamic, dynamic>
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_pattern_map_key_closure_assignsVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(x, Object? v) {
  if (v is int) {
    return [for (var {() { v = 0; }: a} in x) v];
//                    ^^^^^^^^^^^^^
// [diag.nonConstantMapPatternKey] Key expressions in map patterns must be constants.
//                                   ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
  }
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: MapPattern
      leftBracket: {
      elements
        MapPatternEntry
          key2: FunctionExpression
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                statements2
                  ExpressionStatement
                    expression2: DirectAssignment
                      target: UnqualifiedNameAssignmentTarget
                        name: v
                        read: <null>
                        write: VariableWriteResolution
                          element: <testLibrary>::@function::f::@formalParameter::v
                          acceptedType: Object?
                      operator: =
                      value: IntegerLiteral
                        literal: 0
                        correspondingParameter: <null>
                        staticType: int
                      staticType: int
                    expression(v1): AssignmentExpression
                      leftHandSide: SimpleIdentifier
                        token: v
                        element: <testLibrary>::@function::f::@formalParameter::v
                        staticType: null
                      operator: =
                      rightHandSide: IntegerLiteral
                        literal: 0
                        correspondingParameter: <null>
                        staticType: int
                      readElement: <null>
                      readType: null
                      writeElement: <testLibrary>::@function::f::@formalParameter::v
                      writeType: Object?
                      element: <null>
                      staticType: int
                    semicolon: ;
                rightBracket: }
            declaredFragment: <testLibraryFragment> null@null
              element: null@null
                type: Null Function()
            staticType: Null Function()
          separator: :
          value: DeclaredVariablePattern
            name: a
            declaredFragment: isPublic a@73
              element: hasImplicitType isPublic
                type: dynamic
            matchedValueType: dynamic
      rightBracket: }
      matchedValueType: dynamic
      requiredType: Map<dynamic, dynamic>
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: v
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::v
      type: Object?
    staticType: Object?
  body(v1): SimpleIdentifier
    token: v
    element: <testLibrary>::@function::f::@formalParameter::v
    staticType: Object?
''');
  }

  test_sync_pattern_map_key_forElement() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(x) => [for (var {[for (var i in []) i]: a} in x) 0];
//                 ^^^^^^^^^^^^^^^^^^^^^
// [diag.nonConstantMapPatternKey] Key expressions in map patterns must be constants.
//                                        ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.forElement('for (var {');
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: MapPattern
      leftBracket: {
      elements
        MapPatternEntry
          key2: ListLiteral
            leftBracket: [
            elements2
              ForElement
                forKeyword: for
                leftParenthesis: (
                forLoopParts: ForEachPartsWithDeclaration
                  loopVariable: DeclaredIdentifier
                    keyword: var
                    name: i
                    declaredFragment: isPublic i@29
                      element: hasImplicitType isPublic
                        type: dynamic
                  inKeyword: in
                  iterable2: ListLiteral
                    leftBracket: [
                    rightBracket: ]
                    staticType: List<dynamic>
                rightParenthesis: )
                body2: UnqualifiedNameExpression
                  name: i
                  resolution: VariableReadResolution
                    element: i@29
                    type: dynamic
                  staticType: dynamic
                body(v1): SimpleIdentifier
                  token: i
                  element: i@29
                  staticType: dynamic
            rightBracket: ]
            staticType: List<dynamic>
          separator: :
          value: DeclaredVariablePattern
            name: a
            declaredFragment: isPublic a@42
              element: hasImplicitType isPublic
                type: dynamic
            matchedValueType: dynamic
      rightBracket: }
      matchedValueType: dynamic
      requiredType: Map<dynamic, dynamic>
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_sync_pattern_patternVariable_typed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(List<int> x) {
  [for (var (num a) in x) a];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        type: NamedType
          name: num
          element: dart:core::@class::num
          type: num
        name: a
        declaredFragment: isPublic a@39
          element: isPublic
            type: num
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: List<int>
      staticType: List<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: List<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@39
      type: num
    staticType: num
  body(v1): SimpleIdentifier
    token: a
    element: a@39
    staticType: num
''');
  }

  test_sync_scope_topLevelVariableInitializer_uses_outer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
final x = [0, 1, 2];
final y = [ for (var (x) in x) x ];
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: x
        declaredFragment: isPublic x@43
          element: hasImplicitType isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: GetterInvocationResolution
        element: <testLibrary>::@getter::x
        type: List<int>
      staticType: List<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@getter::x
      staticType: List<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: x@43
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: x
    element: x@43
    staticType: int
''');
  }

  test_sync_topLevelVariableInitializer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
final x = [0, 1, 2];
final y = [ for (var (a) in x) a ];
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@43
          element: hasImplicitType isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: GetterInvocationResolution
        element: <testLibrary>::@getter::x
        type: List<int>
      staticType: List<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@getter::x
      staticType: List<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@43
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@43
    staticType: int
''');
  }
}

@reflectiveTest
class ForElementResolutionTest_ForEachPartsWithPattern_await
    extends PubPackageResolutionTest {
  test_async_iterable_contextType_patternVariable_typed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() async {
  [await for (var (int a) in g()) a];
}

T g<T>() => throw 0;
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        declaredFragment: isPublic a@40
          element: isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedFunctionInvocation
      name: g
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      resolution: ExecutableInvocationResolution
        element: <testLibrary>::@function::g
        invokeType: Stream<int> Function()
        type: Stream<int>
      staticType: Stream<int>
      typeArgumentTypes
        Stream<int>
    iterable(v1): MethodInvocation
      methodName: SimpleIdentifier
        token: g
        element: <testLibrary>::@function::g
        staticType: T Function<T>()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: Stream<int> Function()
      staticType: Stream<int>
      typeArgumentTypes
        Stream<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@40
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@40
    staticType: int
''');
  }

  test_async_iterable_contextType_patternVariable_untyped() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() async {
  [await for (var (a) in g()) a];
}

T g<T>() => throw 0;
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@36
          element: hasImplicitType isPublic
            type: Object?
        matchedValueType: Object?
      rightParenthesis: )
      matchedValueType: Object?
    inKeyword: in
    iterable2: UnqualifiedFunctionInvocation
      name: g
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      resolution: ExecutableInvocationResolution
        element: <testLibrary>::@function::g
        invokeType: Stream<Object?> Function()
        type: Stream<Object?>
      staticType: Stream<Object?>
      typeArgumentTypes
        Stream<Object?>
    iterable(v1): MethodInvocation
      methodName: SimpleIdentifier
        token: g
        element: <testLibrary>::@function::g
        staticType: T Function<T>()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: Stream<Object?> Function()
      staticType: Stream<Object?>
      typeArgumentTypes
        Stream<Object?>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@36
      type: Object?
    staticType: Object?
  body(v1): SimpleIdentifier
    token: a
    element: a@36
    staticType: Object?
''');
  }

  test_async_iterable_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(x) async {
  [await for (var (a) in x) a];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@37
          element: hasImplicitType isPublic
            type: dynamic
        matchedValueType: dynamic
      rightParenthesis: )
      matchedValueType: dynamic
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@37
      type: dynamic
    staticType: dynamic
  body(v1): SimpleIdentifier
    token: a
    element: a@37
    staticType: dynamic
''');
  }

  test_async_iterable_object() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Object x) async {
  [await for (var (a) in x) a];
//                       ^
// [diag.forInOfInvalidType] The type 'Object' used in the 'for' loop must implement 'Iterable'.
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@44
          element: hasImplicitType isPublic
            type: InvalidType
        matchedValueType: InvalidType
      rightParenthesis: )
      matchedValueType: InvalidType
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: Object
      staticType: Object
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: Object
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@44
      type: InvalidType
    staticType: InvalidType
  body(v1): SimpleIdentifier
    token: a
    element: a@44
    staticType: InvalidType
''');
  }

  test_async_iterable_stream() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Stream<int> x) async {
  [await for (var (a) in x) a];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@49
          element: hasImplicitType isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: Stream<int>
      staticType: Stream<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: Stream<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@49
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@49
    staticType: int
''');
  }

  test_async_keyword_final_patternVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Stream<int> x) async {
  [await for (final (a) in x) a];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: final
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isFinal isPublic a@51
          element: hasImplicitType isFinal isPublic
            type: int
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: Stream<int>
      staticType: Stream<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: Stream<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@51
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@51
    staticType: int
''');
  }

  test_async_metadata_closure() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? o);
}

f(x) async => [await for (@A(() {}) var [a] in x) 0];
//                           ^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
//                                       ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    metadata
      Annotation
        atSign: @
        expression: TypeQualifiedConstructorInvocation
          constructorReference: ConstructorReference2
            qualifier: ConstructorQualifier
              name: A
              element: <testLibrary>::@class::A
              type: A
            element: <testLibrary>::@class::A::@constructor::new
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              FunctionExpression
                formalParameters: FormalParameterList
                  leftParenthesis: (
                  rightParenthesis: )
                body: BlockFunctionBody
                  block: Block
                    leftBracket: {
                    rightBracket: }
                declaredFragment: <testLibraryFragment> null@null
                  element: null@null
                    type: Null Function()
                correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
                staticType: Null Function()
            rightParenthesis: )
          staticType: A
        name: SimpleIdentifier
          token: A
          element: <testLibrary>::@class::A
          staticType: null
        arguments: ArgumentList
          leftParenthesis: (
          arguments
            FunctionExpression
              formalParameters: FormalParameterList
                leftParenthesis: (
                rightParenthesis: )
              body: BlockFunctionBody
                block: Block
                  leftBracket: {
                  rightBracket: }
              declaredFragment: <testLibraryFragment> null@null
                element: null@null
                  type: Null Function()
              correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
              staticType: Null Function()
          rightParenthesis: )
        element: <testLibrary>::@class::A::@constructor::new
    keyword: var
    pattern: ListPattern
      leftBracket: [
      elements
        DeclaredVariablePattern
          name: a
          declaredFragment: isPublic a@76
            element: hasImplicitType isPublic
              type: dynamic
          matchedValueType: dynamic
      rightBracket: ]
      matchedValueType: dynamic
      requiredType: List<dynamic>
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_async_pattern_map_key_closure() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(x) async => [await for (var {() {}: a} in x) 0];
//                             ^^^^^
// [diag.nonConstantMapPatternKey] Key expressions in map patterns must be constants.
//                                    ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: MapPattern
      leftBracket: {
      elements
        MapPatternEntry
          key2: FunctionExpression
            formalParameters: FormalParameterList
              leftParenthesis: (
              rightParenthesis: )
            body: BlockFunctionBody
              block: Block
                leftBracket: {
                rightBracket: }
            declaredFragment: <testLibraryFragment> null@null
              element: null@null
                type: Null Function()
            staticType: Null Function()
          separator: :
          value: DeclaredVariablePattern
            name: a
            declaredFragment: isPublic a@38
              element: hasImplicitType isPublic
                type: dynamic
            matchedValueType: dynamic
      rightBracket: }
      matchedValueType: dynamic
      requiredType: Map<dynamic, dynamic>
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: dynamic
      staticType: dynamic
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: dynamic
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_async_pattern_patternVariable_typed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Stream<int> x) async {
  [await for (var (num a) in x) a];
}
''');
    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  awaitKeyword: await
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForEachPartsWithPattern
    keyword: var
    pattern: ParenthesizedPattern
      leftParenthesis: (
      pattern: DeclaredVariablePattern
        type: NamedType
          name: num
          element: dart:core::@class::num
          type: num
        name: a
        declaredFragment: isPublic a@53
          element: isPublic
            type: num
        matchedValueType: int
      rightParenthesis: )
      matchedValueType: int
    inKeyword: in
    iterable2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: Stream<int>
      staticType: Stream<int>
    iterable(v1): SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: Stream<int>
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@53
      type: num
    staticType: num
  body(v1): SimpleIdentifier
    token: a
    element: a@53
    staticType: num
''');
  }
}

@reflectiveTest
class ForElementResolutionTest_ForPartsWithDeclarations
    extends PubPackageResolutionTest {
  test_condition_rewrite() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(bool Function() b) {
  <int>[for (; b(); ) 0];
}
''');

    var node = result.findNode.callInvocation('b()');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: b
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::b
      type: bool Function()
    staticType: bool Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: bool Function()
    type: bool
  staticType: bool
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: b
    element: <testLibrary>::@function::f::@formalParameter::b
    staticType: bool Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: bool Function()
  staticType: bool
''');
  }

  test_scope_initializerVariable_visibleInBody() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  <int>[for (var i = 1; i < 10; i += 3) i]; // 1
  <double>[for (var i = 1.1; i < 10; i += 5) i]; // 2
}
''');

    var node1 = result.findNode.unqualifiedNameExpression('i]; // 1');
    assertResolvedNodeText(node1, r'''
UnqualifiedNameExpression
  name: i
  resolution: VariableReadResolution
    element: i@26
    type: int
  staticType: int
V1: SimpleIdentifier
  token: i
  element: i@26
  staticType: int
''');

    var node2 = result.findNode.unqualifiedNameExpression('i]; // 2');
    assertResolvedNodeText(node2, r'''
UnqualifiedNameExpression
  name: i
  resolution: VariableReadResolution
    element: i@78
    type: double
  staticType: double
V1: SimpleIdentifier
  token: i
  element: i@78
  staticType: double
''');
  }

  test_scope_variables_initializer_uses_outer_sameName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int i) {
  [for (var i = i; i < 1; i++) i];
//          ^
// [context 1] The declaration of 'i' is here.
//              ^
// [diag.referencedBeforeDeclaration][context 1] Local variable 'i' can't be referenced before it is declared.
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithDeclarations
    variables2: LocalVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        LocalVariable
          name: i
          equals: =
          initializer: UnqualifiedNameExpression
            name: i
            resolution: VariableReadResolution
              element: i@28
              type: dynamic
            staticType: dynamic
          declaredFragment: isPublic i@28
            element: hasImplicitType isPublic
              type: dynamic
    variables(v1): VariableDeclarationList
      keyword: var
      variables
        VariableDeclaration
          name: i
          equals: =
          initializer: SimpleIdentifier
            token: i
            element: i@28
            staticType: dynamic
          declaredFragment: isPublic i@28
            element: hasImplicitType isPublic
              type: dynamic
    leftSeparator: ;
    condition2: BinaryOperatorInvocation
      leftOperand: UnqualifiedNameExpression
        name: i
        resolution: VariableReadResolution
          element: i@28
          type: dynamic
        staticType: dynamic
      operator: <
      rightOperand: IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
      binaryOperator: lessThan
      element: <null>
      staticType: dynamic
    condition(v1): BinaryExpression
      leftOperand: SimpleIdentifier
        token: i
        element: i@28
        staticType: dynamic
      operator: <
      rightOperand: IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
      element: <null>
      staticInvokeType: null
      staticType: dynamic
    rightSeparator: ;
    updaters2
      IncrementOrDecrementExpression
        target: UnqualifiedNameAssignmentTarget
          name: i
          read: VariableReadResolution
            element: i@28
            type: dynamic
          write: VariableWriteResolution
            element: i@28
            acceptedType: dynamic
        operator: ++
        operation: increment
        position: postfix
        element: <null>
        operatorResultType: dynamic
        staticType: dynamic
    updaters(v1)
      PostfixExpression
        operand: SimpleIdentifier
          token: i
          element: i@28
          staticType: null
        operator: ++
        readElement: i@28
        readType: dynamic
        writeElement: i@28
        writeType: dynamic
        element: <null>
        staticType: dynamic
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: i
    resolution: VariableReadResolution
      element: i@28
      type: dynamic
    staticType: dynamic
  body(v1): SimpleIdentifier
    token: i
    element: i@28
    staticType: dynamic
''');
  }

  test_scope_variables_uses_outer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int i) {
  [for (var i2 = i; i2 < 10; ++i2) i2];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithDeclarations
    variables2: LocalVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        LocalVariable
          name: i2
          equals: =
          initializer: UnqualifiedNameExpression
            name: i
            resolution: VariableReadResolution
              element: <testLibrary>::@function::f::@formalParameter::i
              type: int
            staticType: int
          declaredFragment: isPublic i2@28
            element: hasImplicitType isPublic
              type: int
    variables(v1): VariableDeclarationList
      keyword: var
      variables
        VariableDeclaration
          name: i2
          equals: =
          initializer: SimpleIdentifier
            token: i
            element: <testLibrary>::@function::f::@formalParameter::i
            staticType: int
          declaredFragment: isPublic i2@28
            element: hasImplicitType isPublic
              type: int
    leftSeparator: ;
    condition2: BinaryOperatorInvocation
      leftOperand: UnqualifiedNameExpression
        name: i2
        resolution: VariableReadResolution
          element: i2@28
          type: int
        staticType: int
      operator: <
      rightOperand: IntegerLiteral
        literal: 10
        correspondingParameter: dart:core::@class::num::@method::<::@formalParameter::other
        staticType: int
      binaryOperator: lessThan
      element: dart:core::@class::num::@method::<
      staticType: bool
    condition(v1): BinaryExpression
      leftOperand: SimpleIdentifier
        token: i2
        element: i2@28
        staticType: int
      operator: <
      rightOperand: IntegerLiteral
        literal: 10
        correspondingParameter: dart:core::@class::num::@method::<::@formalParameter::other
        staticType: int
      element: dart:core::@class::num::@method::<
      staticInvokeType: bool Function(num)
      staticType: bool
    rightSeparator: ;
    updaters2
      IncrementOrDecrementExpression
        operator: ++
        target: UnqualifiedNameAssignmentTarget
          name: i2
          read: VariableReadResolution
            element: i2@28
            type: int
          write: VariableWriteResolution
            element: i2@28
            acceptedType: int
        operation: increment
        position: prefix
        element: dart:core::@class::num::@method::+
        operatorResultType: int
        staticType: int
    updaters(v1)
      PrefixExpression
        operator: ++
        operand: SimpleIdentifier
          token: i2
          element: i2@28
          staticType: null
        readElement: i2@28
        readType: int
        writeElement: i2@28
        writeType: int
        element: dart:core::@class::num::@method::+
        staticType: int
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: i2
    resolution: VariableReadResolution
      element: i2@28
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: i2
    element: i2@28
    staticType: int
''');
  }

  test_scope_variables_visibleInNextVariableInitializer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  [for (var i = 0, j = i; j < 1; j++) j];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithDeclarations
    variables2: LocalVariablesDeclaration
      constFinalOrVarKeyword: var
      variables
        LocalVariable
          name: i
          equals: =
          initializer: IntegerLiteral
            literal: 0
            staticType: int
          declaredFragment: isPublic i@23
            element: hasImplicitType isPublic
              type: int
        LocalVariable
          name: j
          equals: =
          initializer: UnqualifiedNameExpression
            name: i
            resolution: VariableReadResolution
              element: i@23
              type: int
            staticType: int
          declaredFragment: isPublic j@30
            element: hasImplicitType isPublic
              type: int
    variables(v1): VariableDeclarationList
      keyword: var
      variables
        VariableDeclaration
          name: i
          equals: =
          initializer: IntegerLiteral
            literal: 0
            staticType: int
          declaredFragment: isPublic i@23
            element: hasImplicitType isPublic
              type: int
        VariableDeclaration
          name: j
          equals: =
          initializer: SimpleIdentifier
            token: i
            element: i@23
            staticType: int
          declaredFragment: isPublic j@30
            element: hasImplicitType isPublic
              type: int
    leftSeparator: ;
    condition2: BinaryOperatorInvocation
      leftOperand: UnqualifiedNameExpression
        name: j
        resolution: VariableReadResolution
          element: j@30
          type: int
        staticType: int
      operator: <
      rightOperand: IntegerLiteral
        literal: 1
        correspondingParameter: dart:core::@class::num::@method::<::@formalParameter::other
        staticType: int
      binaryOperator: lessThan
      element: dart:core::@class::num::@method::<
      staticType: bool
    condition(v1): BinaryExpression
      leftOperand: SimpleIdentifier
        token: j
        element: j@30
        staticType: int
      operator: <
      rightOperand: IntegerLiteral
        literal: 1
        correspondingParameter: dart:core::@class::num::@method::<::@formalParameter::other
        staticType: int
      element: dart:core::@class::num::@method::<
      staticInvokeType: bool Function(num)
      staticType: bool
    rightSeparator: ;
    updaters2
      IncrementOrDecrementExpression
        target: UnqualifiedNameAssignmentTarget
          name: j
          read: VariableReadResolution
            element: j@30
            type: int
          write: VariableWriteResolution
            element: j@30
            acceptedType: int
        operator: ++
        operation: increment
        position: postfix
        element: dart:core::@class::num::@method::+
        operatorResultType: int
        staticType: int
    updaters(v1)
      PostfixExpression
        operand: SimpleIdentifier
          token: j
          element: j@30
          staticType: null
        operator: ++
        readElement: j@30
        readType: int
        writeElement: j@30
        writeType: int
        element: dart:core::@class::num::@method::+
        staticType: int
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: j
    resolution: VariableReadResolution
      element: j@30
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: j
    element: j@30
    staticType: int
''');
  }
}

@reflectiveTest
class ForElementResolutionTest_ForPartsWithExpression
    extends PubPackageResolutionTest {
  test_initialization_patternAssignment() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  int a;
  [for ((a) = 0;;) a];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithExpression
    initialization2: PatternAssignment
      pattern: ParenthesizedPattern
        leftParenthesis: (
        pattern: AssignedVariablePattern
          name: a
          element: a@17
          matchedValueType: int
        rightParenthesis: )
        matchedValueType: int
      equals: =
      expression2: IntegerLiteral
        literal: 0
        staticType: int
      patternTypeSchema: int
      staticType: int
    leftSeparator: ;
    rightSeparator: ;
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: a@17
      type: int
    staticType: int
  body(v1): SimpleIdentifier
    token: a
    element: a@17
    staticType: int
''');
  }

  test_update_super() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void f() {
    [for (;; super) 0];
//           ^^^^^
// [diag.missingAssignableSelector] Missing selector such as '.identifier' or '[0]'.
  }
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithExpression
    leftSeparator: ;
    rightSeparator: ;
    updaters2
      InvalidSuperExpression
        superReference: SuperReference
          superKeyword: super
        staticType: InvalidType
    updaters(v1)
      SuperExpression
        superKeyword: super
        staticType: A
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }
}

@reflectiveTest
class ForElementResolutionTest_ForPartsWithPattern
    extends PubPackageResolutionTest {
  test_scope_body_uses_outer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f((int, bool) x) {
  [for (var (a, b) = x; b; a--) x];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithPattern
    variables: PatternVariableDeclaration
      keyword: var
      pattern: RecordPattern
        leftParenthesis: (
        fields
          PatternField
            pattern: DeclaredVariablePattern
              name: a
              declaredFragment: isPublic a@37
                element: hasImplicitType isPublic
                  type: int
              matchedValueType: int
            element: <null>
          PatternField
            pattern: DeclaredVariablePattern
              name: b
              declaredFragment: isPublic b@40
                element: hasImplicitType isPublic
                  type: bool
              matchedValueType: bool
            element: <null>
        rightParenthesis: )
        matchedValueType: (int, bool)
      equals: =
      expression2: UnqualifiedNameExpression
        name: x
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::x
          type: (int, bool)
        staticType: (int, bool)
      expression(v1): SimpleIdentifier
        token: x
        element: <testLibrary>::@function::f::@formalParameter::x
        staticType: (int, bool)
      patternTypeSchema: (_, _)
    leftSeparator: ;
    condition2: UnqualifiedNameExpression
      name: b
      resolution: VariableReadResolution
        element: b@40
        type: bool
      staticType: bool
    condition(v1): SimpleIdentifier
      token: b
      element: b@40
      staticType: bool
    rightSeparator: ;
    updaters2
      IncrementOrDecrementExpression
        target: UnqualifiedNameAssignmentTarget
          name: a
          read: VariableReadResolution
            element: a@37
            type: int
          write: VariableWriteResolution
            element: a@37
            acceptedType: int
        operator: --
        operation: decrement
        position: postfix
        element: dart:core::@class::num::@method::-
        operatorResultType: int
        staticType: int
    updaters(v1)
      PostfixExpression
        operand: SimpleIdentifier
          token: a
          element: a@37
          staticType: null
        operator: --
        readElement: a@37
        readType: int
        writeElement: a@37
        writeType: int
        element: dart:core::@class::num::@method::-
        staticType: int
  rightParenthesis: )
  body2: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: (int, bool)
    staticType: (int, bool)
  body(v1): SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: (int, bool)
''');
  }

  test_scope_patternVariables() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f((int, bool) x) {
  [for (var (a, b) = x; b; a--) 0];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithPattern
    variables: PatternVariableDeclaration
      keyword: var
      pattern: RecordPattern
        leftParenthesis: (
        fields
          PatternField
            pattern: DeclaredVariablePattern
              name: a
              declaredFragment: isPublic a@37
                element: hasImplicitType isPublic
                  type: int
              matchedValueType: int
            element: <null>
          PatternField
            pattern: DeclaredVariablePattern
              name: b
              declaredFragment: isPublic b@40
                element: hasImplicitType isPublic
                  type: bool
              matchedValueType: bool
            element: <null>
        rightParenthesis: )
        matchedValueType: (int, bool)
      equals: =
      expression2: UnqualifiedNameExpression
        name: x
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::x
          type: (int, bool)
        staticType: (int, bool)
      expression(v1): SimpleIdentifier
        token: x
        element: <testLibrary>::@function::f::@formalParameter::x
        staticType: (int, bool)
      patternTypeSchema: (_, _)
    leftSeparator: ;
    condition2: UnqualifiedNameExpression
      name: b
      resolution: VariableReadResolution
        element: b@40
        type: bool
      staticType: bool
    condition(v1): SimpleIdentifier
      token: b
      element: b@40
      staticType: bool
    rightSeparator: ;
    updaters2
      IncrementOrDecrementExpression
        target: UnqualifiedNameAssignmentTarget
          name: a
          read: VariableReadResolution
            element: a@37
            type: int
          write: VariableWriteResolution
            element: a@37
            acceptedType: int
        operator: --
        operation: decrement
        position: postfix
        element: dart:core::@class::num::@method::-
        operatorResultType: int
        staticType: int
    updaters(v1)
      PostfixExpression
        operand: SimpleIdentifier
          token: a
          element: a@37
          staticType: null
        operator: --
        readElement: a@37
        readType: int
        writeElement: a@37
        writeType: int
        element: dart:core::@class::num::@method::-
        staticType: int
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_scope_patternVariables_shadows_outer_in_expression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f((int, bool) a) {
  [for (var (a, b) = a; b; a--) 0];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithPattern
    variables: PatternVariableDeclaration
      keyword: var
      pattern: RecordPattern
        leftParenthesis: (
        fields
          PatternField
            pattern: DeclaredVariablePattern
              name: a
              declaredFragment: isPublic a@37
                element: hasImplicitType isPublic
                  type: InvalidType
              matchedValueType: InvalidType
            element: <null>
          PatternField
            pattern: DeclaredVariablePattern
              name: b
              declaredFragment: isPublic b@40
                element: hasImplicitType isPublic
                  type: InvalidType
              matchedValueType: InvalidType
            element: <null>
        rightParenthesis: )
        matchedValueType: InvalidType
      equals: =
      expression2: UnqualifiedNameExpression
        name: a
        resolution: VariableReadResolution
          element: a@37
          type: InvalidType
        staticType: InvalidType
      expression(v1): SimpleIdentifier
        token: a
        element: a@37
        staticType: InvalidType
      patternTypeSchema: (_, _)
    leftSeparator: ;
    condition2: UnqualifiedNameExpression
      name: b
      resolution: VariableReadResolution
        element: b@40
        type: InvalidType
      staticType: InvalidType
    condition(v1): SimpleIdentifier
      token: b
      element: b@40
      staticType: InvalidType
    rightSeparator: ;
    updaters2
      IncrementOrDecrementExpression
        target: UnqualifiedNameAssignmentTarget
          name: a
          read: VariableReadResolution
            element: a@37
            type: InvalidType
          write: VariableWriteResolution
            element: a@37
            acceptedType: InvalidType
        operator: --
        operation: decrement
        position: postfix
        element: <null>
        operatorResultType: dynamic
        staticType: InvalidType
    updaters(v1)
      PostfixExpression
        operand: SimpleIdentifier
          token: a
          element: a@37
          staticType: null
        operator: --
        readElement: a@37
        readType: InvalidType
        writeElement: a@37
        writeType: InvalidType
        element: <null>
        staticType: InvalidType
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }

  test_scope_variables_uses_outer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f((int, bool) a) {
  [for (var (a2, b) = a; b; a2--) 0];
}
''');

    var node = result.findNode.singleForElement;
    assertResolvedNodeText(node, r'''
ForElement
  forKeyword: for
  leftParenthesis: (
  forLoopParts: ForPartsWithPattern
    variables: PatternVariableDeclaration
      keyword: var
      pattern: RecordPattern
        leftParenthesis: (
        fields
          PatternField
            pattern: DeclaredVariablePattern
              name: a2
              declaredFragment: isPublic a2@37
                element: hasImplicitType isPublic
                  type: int
              matchedValueType: int
            element: <null>
          PatternField
            pattern: DeclaredVariablePattern
              name: b
              declaredFragment: isPublic b@41
                element: hasImplicitType isPublic
                  type: bool
              matchedValueType: bool
            element: <null>
        rightParenthesis: )
        matchedValueType: (int, bool)
      equals: =
      expression2: UnqualifiedNameExpression
        name: a
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::a
          type: (int, bool)
        staticType: (int, bool)
      expression(v1): SimpleIdentifier
        token: a
        element: <testLibrary>::@function::f::@formalParameter::a
        staticType: (int, bool)
      patternTypeSchema: (_, _)
    leftSeparator: ;
    condition2: UnqualifiedNameExpression
      name: b
      resolution: VariableReadResolution
        element: b@41
        type: bool
      staticType: bool
    condition(v1): SimpleIdentifier
      token: b
      element: b@41
      staticType: bool
    rightSeparator: ;
    updaters2
      IncrementOrDecrementExpression
        target: UnqualifiedNameAssignmentTarget
          name: a2
          read: VariableReadResolution
            element: a2@37
            type: int
          write: VariableWriteResolution
            element: a2@37
            acceptedType: int
        operator: --
        operation: decrement
        position: postfix
        element: dart:core::@class::num::@method::-
        operatorResultType: int
        staticType: int
    updaters(v1)
      PostfixExpression
        operand: SimpleIdentifier
          token: a2
          element: a2@37
          staticType: null
        operator: --
        readElement: a2@37
        readType: int
        writeElement: a2@37
        writeType: int
        element: dart:core::@class::num::@method::-
        staticType: int
  rightParenthesis: )
  body2: IntegerLiteral
    literal: 0
    staticType: int
''');
  }
}
