// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/expect.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MethodInvocationResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class MethodInvocationResolutionTest extends PubPackageResolutionTest {
  test_arguments_super() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void f() {
    g(super);
//    ^^^^^
// [diag.missingAssignableSelector] Missing selector such as '.identifier' or '[0]'.
  }
}

void g(Object a) {}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      InvalidSuperExpression
        superReference: SuperReference
          superKeyword: super
        staticType: InvalidType
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::g
    invokeType: void Function(Object)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: <testLibrary>::@function::g
    staticType: void Function(Object)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SuperExpression
        superKeyword: super
        staticType: A
    rightParenthesis: )
  staticInvokeType: void Function(Object)
  staticType: void
''');
  }

  test_arguments_syntheticAndUndefined() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  g(, unknown);
//  ^
// [diag.missingIdentifier] Expected an identifier.
//    ^^^^^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'unknown'.
}

void g(int a, int b) {}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: <empty> <synthetic>
        resolution: InvalidNamedReadResolution
          recoveryElement: <null>
        correspondingParameter: <testLibrary>::@function::g::@formalParameter::a
        staticType: InvalidType
      UnqualifiedNameExpression
        name: unknown
        resolution: InvalidNamedReadResolution
          recoveryElement: <null>
        correspondingParameter: <testLibrary>::@function::g::@formalParameter::b
        staticType: InvalidType
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::g
    invokeType: void Function(int, int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: <testLibrary>::@function::g
    staticType: void Function(int, int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: <empty> <synthetic>
        correspondingParameter: <testLibrary>::@function::g::@formalParameter::a
        element: <null>
        staticType: InvalidType
      SimpleIdentifier
        token: unknown
        correspondingParameter: <testLibrary>::@function::g::@formalParameter::b
        element: <null>
        staticType: InvalidType
    rightParenthesis: )
  staticInvokeType: void Function(int, int)
  staticType: void
''');
  }

  test_arguments_synthetics() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  g(,,);
//  ^
// [diag.missingIdentifier] Expected an identifier.
//   ^
// [diag.missingIdentifier] Expected an identifier.
}

void g(int a, int b) {}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: <empty> <synthetic>
        resolution: InvalidNamedReadResolution
          recoveryElement: <null>
        correspondingParameter: <testLibrary>::@function::g::@formalParameter::a
        staticType: InvalidType
      UnqualifiedNameExpression
        name: <empty> <synthetic>
        resolution: InvalidNamedReadResolution
          recoveryElement: <null>
        correspondingParameter: <testLibrary>::@function::g::@formalParameter::b
        staticType: InvalidType
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::g
    invokeType: void Function(int, int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: <testLibrary>::@function::g
    staticType: void Function(int, int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: <empty> <synthetic>
        correspondingParameter: <testLibrary>::@function::g::@formalParameter::a
        element: <null>
        staticType: InvalidType
      SimpleIdentifier
        token: <empty> <synthetic>
        correspondingParameter: <testLibrary>::@function::g::@formalParameter::b
        element: <null>
        staticType: InvalidType
    rightParenthesis: )
  staticInvokeType: void Function(int, int)
  staticType: void
''');
  }

  test_cascade_propertyCall_argumentCount() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef F = void Function<X extends int?>() Function();

T id<T>() => throw 0;

void consume(F Function() callback) {}

void f() {
  consume(() => id()..call.call(''));
//                              ^^
// [diag.extraPositionalArguments] Too many positional arguments: 0 expected, but 1 found.
}
''');

    var node = result.findNode.receiverMethodInvocation("call('')");
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: CascadePropertyExtraction
    name: call
    resolution: FunctionCallTearOffResolution
      type: void Function<X extends int?>() Function()
        alias: <testLibrary>::@typeAlias::F
      associatedFunctionType: void Function<X extends int?>() Function()
        alias: <testLibrary>::@typeAlias::F
    staticType: void Function<X extends int?>() Function()
      alias: <testLibrary>::@typeAlias::F
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      SimpleStringLiteral
        literal: ''
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: void Function<X extends int?>() Function()
      alias: <testLibrary>::@typeAlias::F
    invokeType: void Function<X extends int?>() Function()
      alias: <testLibrary>::@typeAlias::F
    type: void Function<X extends int?>()
  staticType: void Function<X extends int?>()
V1: MethodInvocation
  target: PropertyAccess
    operator: ..
    propertyName: SimpleIdentifier
      token: call
      element: <null>
      staticType: void Function<X extends int?>() Function()
        alias: <testLibrary>::@typeAlias::F
    staticType: void Function<X extends int?>() Function()
      alias: <testLibrary>::@typeAlias::F
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: void Function<X extends int?>() Function()
      alias: <testLibrary>::@typeAlias::F
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleStringLiteral
        literal: ''
    rightParenthesis: )
  staticInvokeType: void Function<X extends int?>() Function()
    alias: <testLibrary>::@typeAlias::F
  staticType: void Function<X extends int?>()
''');
  }

  test_cascadeExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
  void bar() {}
}

void f(A a) {
  a..foo()..bar();
}
''');

    var node = result.findNode.singleCascadeExpression;
    assertResolvedNodeText(node, r'''
CascadeExpression
  target2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  target(v1): SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  sections
    CascadeSection
      operator: ..
      body: CascadeMethodInvocation
        name: foo
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@class::A::@method::foo
          invokeType: void Function()
          type: void
        staticType: void
    CascadeSection
      operator: ..
      body: CascadeMethodInvocation
        name: bar
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@class::A::@method::bar
          invokeType: void Function()
          type: void
        staticType: void
  cascadeSections
    MethodInvocation
      operator: ..
      methodName: SimpleIdentifier
        token: foo
        element: <testLibrary>::@class::A::@method::foo
        staticType: void Function()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: void Function()
      staticType: void
    MethodInvocation
      operator: ..
      methodName: SimpleIdentifier
        token: bar
        element: <testLibrary>::@class::A::@method::bar
        staticType: void Function()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: void Function()
      staticType: void
  staticType: A
''');
  }

  test_cascadeMethod_dynamic() async {
    var result = await resolveTestCode(r'''
void f(dynamic a) {
  a..foo(0);
}
''');

    var node = result.findNode.cascadeMethodInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
CascadeMethodInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  operator: ..
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_cascadeMethod_functionCall() async {
    var result = await resolveTestCode(r'''
void f(int Function(int) a) {
  a..call(0);
}
''');

    var node = result.findNode.cascadeMethodInvocation('call(0)');
    assertResolvedNodeText(node, r'''
CascadeMethodInvocation
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: int Function(int)
    invokeType: int Function(int)
    type: int
  staticType: int
V1: MethodInvocation
  operator: ..
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_cascadeMethod_functionInterface() async {
    var result = await resolveTestCode(r'''
void f(Function a) {
  a..call(0);
}
''');

    var node = result.findNode.cascadeMethodInvocation('call(0)');
    assertResolvedNodeText(node, r'''
CascadeMethodInvocation
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: FunctionInterfaceInvocationResolution
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  operator: ..
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_cascadeMethod_topLevelInitializer_secondResolution() async {
    var result = await resolveTestCode(r'''
class C {
  T id<T>(T value) => value;
}

var x = C()..id(0);
''');

    var node = result.findNode.cascadeMethodInvocation('id(0)');
    assertResolvedNodeText(node, r'''
CascadeMethodInvocation
  name: id
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::C::@method::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::id
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  operator: ..
  methodName: SimpleIdentifier
    token: id
    element: <testLibrary>::@class::C::@method::id
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::C::@method::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_clamp_double_context_double() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(double a) {
  h(a.clamp(f(), f()));
}
h(double x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('h(a');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: h
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      ReceiverMethodInvocation
        receiver: UnqualifiedNameExpression
          name: a
          resolution: VariableReadResolution
            element: <testLibrary>::@function::g::@formalParameter::a
            type: double
          staticType: double
        operator: .
        name: clamp
        argumentList: ArgumentList
          leftParenthesis: (
          arguments2
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: double Function()
                type: double
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
              staticType: double
              typeArgumentTypes
                double
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: double Function()
                type: double
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
              staticType: double
              typeArgumentTypes
                double
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: dart:core::@class::num::@method::clamp
          invokeType: num Function(num, num)
          type: double
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticType: double
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::h
    invokeType: dynamic Function(double)
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: h
    element: <testLibrary>::@function::h
    staticType: dynamic Function(double)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        target: SimpleIdentifier
          token: a
          element: <testLibrary>::@function::g::@formalParameter::a
          staticType: double
        operator: .
        methodName: SimpleIdentifier
          token: clamp
          element: dart:core::@class::num::@method::clamp
          staticType: num Function(num, num)
        argumentList: ArgumentList
          leftParenthesis: (
          arguments
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
              staticInvokeType: double Function()
              staticType: double
              typeArgumentTypes
                double
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
              staticInvokeType: double Function()
              staticType: double
              typeArgumentTypes
                double
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticInvokeType: num Function(num, num)
        staticType: double
    rightParenthesis: )
  staticInvokeType: dynamic Function(double)
  staticType: dynamic
''');
  }

  test_clamp_double_context_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(double a) {
  h(a.clamp(f(), f()));
//  ^^^^^^^^^^^^^^^^^
// [diag.argumentTypeNotAssignable] The argument type 'num' can't be assigned to the parameter type 'int'.
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('h(a');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: h
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      ReceiverMethodInvocation
        receiver: UnqualifiedNameExpression
          name: a
          resolution: VariableReadResolution
            element: <testLibrary>::@function::g::@formalParameter::a
            type: double
          staticType: double
        operator: .
        name: clamp
        argumentList: ArgumentList
          leftParenthesis: (
          arguments2
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: num Function()
                type: num
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
              staticType: num
              typeArgumentTypes
                num
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: num Function()
                type: num
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
              staticType: num
              typeArgumentTypes
                num
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: dart:core::@class::num::@method::clamp
          invokeType: num Function(num, num)
          type: num
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticType: num
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::h
    invokeType: dynamic Function(int)
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: h
    element: <testLibrary>::@function::h
    staticType: dynamic Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        target: SimpleIdentifier
          token: a
          element: <testLibrary>::@function::g::@formalParameter::a
          staticType: double
        operator: .
        methodName: SimpleIdentifier
          token: clamp
          element: dart:core::@class::num::@method::clamp
          staticType: num Function(num, num)
        argumentList: ArgumentList
          leftParenthesis: (
          arguments
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
              staticInvokeType: num Function()
              staticType: num
              typeArgumentTypes
                num
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
              staticInvokeType: num Function()
              staticType: num
              typeArgumentTypes
                num
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticInvokeType: num Function(num, num)
        staticType: num
    rightParenthesis: )
  staticInvokeType: dynamic Function(int)
  staticType: dynamic
''');
  }

  test_clamp_double_context_none() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(double a) {
  a.clamp(f(), f());
}
''');

    var node = result.findNode.receiverMethodInvocation('a.clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::a
      type: double
    staticType: double
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedFunctionInvocation
        name: f
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::f
          invokeType: num Function()
          type: num
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: num
        typeArgumentTypes
          num
      UnqualifiedFunctionInvocation
        name: f
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::f
          invokeType: num Function()
          type: num
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: num
        typeArgumentTypes
          num
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::g::@formalParameter::a
    staticType: double
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        methodName: SimpleIdentifier
          token: f
          element: <testLibrary>::@function::f
          staticType: T Function<T>()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticInvokeType: num Function()
        staticType: num
        typeArgumentTypes
          num
      MethodInvocation
        methodName: SimpleIdentifier
          token: f
          element: <testLibrary>::@function::f
          staticType: T Function<T>()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticInvokeType: num Function()
        staticType: num
        typeArgumentTypes
          num
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_double_double_double() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(double a, double b, double c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: double
    staticType: double
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: double
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: double
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: double
  staticType: double
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: double
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: double
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: double
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: double
''');
  }

  test_clamp_double_double_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(double a, double b, int c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: double
    staticType: double
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: double
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: double
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: double
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_double_int_double() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(double a, int b, double c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: double
    staticType: double
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: double
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: double
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: double
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_double_int_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(double a, int b, int c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: double
    staticType: double
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: double
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_context_double() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(int a) {
  h(a.clamp(f(), f()));
//  ^^^^^^^^^^^^^^^^^
// [diag.argumentTypeNotAssignable] The argument type 'num' can't be assigned to the parameter type 'double'.
}
h(double x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('h(a');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: h
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      ReceiverMethodInvocation
        receiver: UnqualifiedNameExpression
          name: a
          resolution: VariableReadResolution
            element: <testLibrary>::@function::g::@formalParameter::a
            type: int
          staticType: int
        operator: .
        name: clamp
        argumentList: ArgumentList
          leftParenthesis: (
          arguments2
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: num Function()
                type: num
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
              staticType: num
              typeArgumentTypes
                num
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: num Function()
                type: num
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
              staticType: num
              typeArgumentTypes
                num
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: dart:core::@class::num::@method::clamp
          invokeType: num Function(num, num)
          type: num
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticType: num
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::h
    invokeType: dynamic Function(double)
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: h
    element: <testLibrary>::@function::h
    staticType: dynamic Function(double)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        target: SimpleIdentifier
          token: a
          element: <testLibrary>::@function::g::@formalParameter::a
          staticType: int
        operator: .
        methodName: SimpleIdentifier
          token: clamp
          element: dart:core::@class::num::@method::clamp
          staticType: num Function(num, num)
        argumentList: ArgumentList
          leftParenthesis: (
          arguments
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
              staticInvokeType: num Function()
              staticType: num
              typeArgumentTypes
                num
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
              staticInvokeType: num Function()
              staticType: num
              typeArgumentTypes
                num
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticInvokeType: num Function(num, num)
        staticType: num
    rightParenthesis: )
  staticInvokeType: dynamic Function(double)
  staticType: dynamic
''');
  }

  test_clamp_int_context_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(int a) {
  h(a.clamp(f(), f()));
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('h(a');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: h
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      ReceiverMethodInvocation
        receiver: UnqualifiedNameExpression
          name: a
          resolution: VariableReadResolution
            element: <testLibrary>::@function::g::@formalParameter::a
            type: int
          staticType: int
        operator: .
        name: clamp
        argumentList: ArgumentList
          leftParenthesis: (
          arguments2
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: int Function()
                type: int
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
              staticType: int
              typeArgumentTypes
                int
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: int Function()
                type: int
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
              staticType: int
              typeArgumentTypes
                int
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: dart:core::@class::num::@method::clamp
          invokeType: num Function(num, num)
          type: int
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::h
    invokeType: dynamic Function(int)
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: h
    element: <testLibrary>::@function::h
    staticType: dynamic Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        target: SimpleIdentifier
          token: a
          element: <testLibrary>::@function::g::@formalParameter::a
          staticType: int
        operator: .
        methodName: SimpleIdentifier
          token: clamp
          element: dart:core::@class::num::@method::clamp
          staticType: num Function(num, num)
        argumentList: ArgumentList
          leftParenthesis: (
          arguments
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
              staticInvokeType: int Function()
              staticType: int
              typeArgumentTypes
                int
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
              staticInvokeType: int Function()
              staticType: int
              typeArgumentTypes
                int
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticInvokeType: num Function(num, num)
        staticType: int
    rightParenthesis: )
  staticInvokeType: dynamic Function(int)
  staticType: dynamic
''');
  }

  test_clamp_int_context_none() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(int a) {
  a.clamp(f(), f());
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedFunctionInvocation
        name: f
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::f
          invokeType: num Function()
          type: num
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: num
        typeArgumentTypes
          num
      UnqualifiedFunctionInvocation
        name: f
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::f
          invokeType: num Function()
          type: num
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: num
        typeArgumentTypes
          num
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::g::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        methodName: SimpleIdentifier
          token: f
          element: <testLibrary>::@function::f
          staticType: T Function<T>()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticInvokeType: num Function()
        staticType: num
        typeArgumentTypes
          num
      MethodInvocation
        methodName: SimpleIdentifier
          token: f
          element: <testLibrary>::@function::f
          staticType: T Function<T>()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticInvokeType: num Function()
        staticType: num
        typeArgumentTypes
          num
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_double_double() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, double b, double c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: double
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: double
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: double
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: double
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_double_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, double b, dynamic c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: double
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: dynamic
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: dynamic
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: double
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: dynamic
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_double_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, double b, int c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: double
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: double
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_dynamic_double() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, dynamic b, double c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: dynamic
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: dynamic
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: double
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: dynamic
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: double
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_dynamic_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, dynamic b, int c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: dynamic
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: dynamic
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: dynamic
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_int_double() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, int b, double c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: double
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: double
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: double
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_int_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, int b, dynamic c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: dynamic
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: dynamic
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: dynamic
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_int_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, int b, int c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: int
''');
  }

  test_clamp_int_int_int_from_cascade() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, int b, int c) {
  a..clamp(b, c).isEven;
}
''');

    var node = result.findNode.cascadeMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
CascadeMethodInvocation
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: int
  staticType: int
V1: MethodInvocation
  operator: ..
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: int
''');
  }

  test_clamp_int_int_int_via_extension_explicit() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  String clamp(int x, int y) => '';
}
f(int a, int b, int c) {
  E(a).clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp(b');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ExtensionOverride2
    name: E
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        UnqualifiedNameExpression
          name: a
          resolution: VariableReadResolution
            element: <testLibrary>::@function::f::@formalParameter::a
            type: int
          correspondingParameter: <null>
          staticType: int
      rightParenthesis: )
    element: <testLibrary>::@extension::E
    extendedType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::x
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::y
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::clamp
    invokeType: String Function(int, int)
    type: String
  staticType: String
V1: MethodInvocation
  target: ExtensionOverride
    name: E
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        SimpleIdentifier
          token: a
          correspondingParameter: <null>
          element: <testLibrary>::@function::f::@formalParameter::a
          staticType: int
      rightParenthesis: )
    element: <testLibrary>::@extension::E
    extendedType: int
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: <testLibrary>::@extension::E::@method::clamp
    staticType: String Function(int, int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::x
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::y
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: String Function(int, int)
  staticType: String
''');
  }

  test_clamp_int_int_never() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, int b, Never c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: Never
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: Never
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: Never
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_int_never_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, Never b, int c) {
  a.clamp(b, c);
//           ^^^
// [diag.deadCode] Dead code.
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: Never
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        staticType: Never
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::clamp
    invokeType: num Function(num, num)
    type: num
  staticType: num
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: dart:core::@class::num::@method::clamp
    staticType: num Function(num, num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::lowerLimit
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: Never
      SimpleIdentifier
        token: c
        correspondingParameter: dart:core::@class::num::@method::clamp::@formalParameter::upperLimit
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num, num)
  staticType: num
''');
  }

  test_clamp_never_int_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(Never a, int b, int c) {
  a.clamp(b, c);
//^
// [diag.receiverOfTypeNever] The receiver is of type 'Never', and will never complete with a value.
//       ^^^^^^^
// [diag.deadCode] Dead code.
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: Never
    staticType: Never
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: <null>
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: <null>
  staticType: Never
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: Never
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: <null>
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: <null>
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: Never
''');
  }

  test_clamp_other_context_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
abstract class A {
  num clamp(String x, String y);
}
T f<T>() => throw Error();
g(A a) {
  h(a.clamp(f(), f()));
//  ^^^^^^^^^^^^^^^^^
// [diag.argumentTypeNotAssignable] The argument type 'num' can't be assigned to the parameter type 'int'.
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('h(a');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: h
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      ReceiverMethodInvocation
        receiver: UnqualifiedNameExpression
          name: a
          resolution: VariableReadResolution
            element: <testLibrary>::@function::g::@formalParameter::a
            type: A
          staticType: A
        operator: .
        name: clamp
        argumentList: ArgumentList
          leftParenthesis: (
          arguments2
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: String Function()
                type: String
              correspondingParameter: <testLibrary>::@class::A::@method::clamp::@formalParameter::x
              staticType: String
              typeArgumentTypes
                String
            UnqualifiedFunctionInvocation
              name: f
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: String Function()
                type: String
              correspondingParameter: <testLibrary>::@class::A::@method::clamp::@formalParameter::y
              staticType: String
              typeArgumentTypes
                String
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@class::A::@method::clamp
          invokeType: num Function(String, String)
          type: num
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticType: num
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::h
    invokeType: dynamic Function(int)
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: h
    element: <testLibrary>::@function::h
    staticType: dynamic Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        target: SimpleIdentifier
          token: a
          element: <testLibrary>::@function::g::@formalParameter::a
          staticType: A
        operator: .
        methodName: SimpleIdentifier
          token: clamp
          element: <testLibrary>::@class::A::@method::clamp
          staticType: num Function(String, String)
        argumentList: ArgumentList
          leftParenthesis: (
          arguments
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: <testLibrary>::@class::A::@method::clamp::@formalParameter::x
              staticInvokeType: String Function()
              staticType: String
              typeArgumentTypes
                String
            MethodInvocation
              methodName: SimpleIdentifier
                token: f
                element: <testLibrary>::@function::f
                staticType: T Function<T>()
              argumentList: ArgumentList
                leftParenthesis: (
                rightParenthesis: )
              correspondingParameter: <testLibrary>::@class::A::@method::clamp::@formalParameter::y
              staticInvokeType: String Function()
              staticType: String
              typeArgumentTypes
                String
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@function::h::@formalParameter::x
        staticInvokeType: num Function(String, String)
        staticType: num
    rightParenthesis: )
  staticInvokeType: dynamic Function(int)
  staticType: dynamic
''');
  }

  test_clamp_other_int_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
abstract class A {
  String clamp(int x, int y);
}
f(A a, int b, int c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp(b');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: <testLibrary>::@class::A::@method::clamp::@formalParameter::x
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: <testLibrary>::@class::A::@method::clamp::@formalParameter::y
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::clamp
    invokeType: String Function(int, int)
    type: String
  staticType: String
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: <testLibrary>::@class::A::@method::clamp
    staticType: String Function(int, int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: <testLibrary>::@class::A::@method::clamp::@formalParameter::x
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: <testLibrary>::@class::A::@method::clamp::@formalParameter::y
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: String Function(int, int)
  staticType: String
''');
  }

  test_clamp_other_int_int_via_extension_explicit() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}
extension E on A {
  String clamp(int x, int y) => '';
}
f(A a, int b, int c) {
  E(a).clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp(b');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ExtensionOverride2
    name: E
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        UnqualifiedNameExpression
          name: a
          resolution: VariableReadResolution
            element: <testLibrary>::@function::f::@formalParameter::a
            type: A
          correspondingParameter: <null>
          staticType: A
      rightParenthesis: )
    element: <testLibrary>::@extension::E
    extendedType: A
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::x
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::y
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::clamp
    invokeType: String Function(int, int)
    type: String
  staticType: String
V1: MethodInvocation
  target: ExtensionOverride
    name: E
    argumentList: ArgumentList
      leftParenthesis: (
      arguments
        SimpleIdentifier
          token: a
          correspondingParameter: <null>
          element: <testLibrary>::@function::f::@formalParameter::a
          staticType: A
      rightParenthesis: )
    element: <testLibrary>::@extension::E
    extendedType: A
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: <testLibrary>::@extension::E::@method::clamp
    staticType: String Function(int, int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::x
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::y
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: String Function(int, int)
  staticType: String
''');
  }

  test_clamp_other_int_int_via_extension_implicit() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}
extension E on A {
  String clamp(int x, int y) => '';
}
f(A a, int b, int c) {
  a.clamp(b, c);
}
''');

    var node = result.findNode.receiverMethodInvocation('clamp(b');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  operator: .
  name: clamp
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::x
        staticType: int
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: int
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::y
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::clamp
    invokeType: String Function(int, int)
    type: String
  staticType: String
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: clamp
    element: <testLibrary>::@extension::E::@method::clamp
    staticType: String Function(int, int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::x
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
      SimpleIdentifier
        token: c
        correspondingParameter: <testLibrary>::@extension::E::@method::clamp::@formalParameter::y
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: int
    rightParenthesis: )
  staticInvokeType: String Function(int, int)
  staticType: String
''');
  }

  test_class_explicitThis_inAugmentation_augmentationDeclares() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'a.dart';

void foo() {}

class A {}
''',
      a: r'''
part of 'test.dart';

augment class A {
  void foo() {}

  void f() {
    this.foo();
  }
}
''',
    });

    var result = results[a]!;

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ThisExpression
    thisKeyword: this
    staticType: A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: ThisExpression
    thisKeyword: this
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_demoteType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void test<T>(T t) {}

void f<S>(S s) {
  if (s is int) {
    test(s);
  }
}

''');

    var node = result.findNode.unqualifiedFunctionInvocation('test(s)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: test
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: s
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::s
          type: S & int
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::test::@formalParameter::t
          substitution: {T: S}
        staticType: S & int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::test
    invokeType: void Function(S)
    type: void
  staticType: void
  typeArgumentTypes
    S
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: test
    element: <testLibrary>::@function::test
    staticType: void Function<T>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: s
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::test::@formalParameter::t
          substitution: {T: S}
        element: <testLibrary>::@function::f::@formalParameter::s
        staticType: S & int
    rightParenthesis: )
  staticInvokeType: void Function(S)
  staticType: void
  typeArgumentTypes
    S
''');
  }

  test_error_ambiguousImport_class_topFunction() async {
    newFile('$testPackageLibPath/a.dart', r'''
class foo {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo();
//^^^
// [diag.invocationOfNonFunction] 'foo' isn't a function.
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: multiplyDefinedElement
      package:test/a.dart::@class::foo
      package:test/b.dart::@function::foo
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@class::foo
      package:test/b.dart::@function::foo
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_ambiguousImport_getter_topFunction() async {
    newFile('$testPackageLibPath/a.dart', r'''
void Function(int) get foo => throw 0;
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo(int _) {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo(0);
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleCallInvocation;
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: InvalidNamedReadResolution
      recoveryElement: multiplyDefinedElement
        package:test/a.dart::@getter::foo
        package:test/b.dart::@function::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: void Function(int)
    type: void
  staticType: void
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@getter::foo
      package:test/b.dart::@function::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_error_ambiguousImport_topFunction() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo(int _) {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo(int _) {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

main() {
  foo(0);
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    functionType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_error_ambiguousImport_topFunction_class() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class foo {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo();
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@class::foo
    functionType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@class::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_error_ambiguousImport_topFunction_differentSignatures() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo(String _) {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo(int _) {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo(0);
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
//    ^
// [diag.argumentTypeNotAssignable] The argument type 'int' can't be assigned to the parameter type 'String'.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    functionType: void Function(String)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    staticType: void Function(String)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(String)
  staticType: void
''');
  }

  test_error_ambiguousImport_topFunction_generic() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo<T>({T? test}) {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo<T>({T? test}) {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo(test: 0);
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(test: 0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: test
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::foo::@formalParameter::test
          substitution: {T: int}
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    functionType: void Function<T>({T? test})
    type: void
  staticType: void
  typeArgumentTypes
    int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    staticType: void Function({int? test})
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: test
        colon: :
        argumentExpression: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::foo::@formalParameter::test
          substitution: {T: int}
    rightParenthesis: )
  staticInvokeType: void Function({int? test})
  staticType: void
  typeArgumentTypes
    int
''');
  }

  test_error_ambiguousImport_topFunction_getter() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo(int _) {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void Function(int) get foo => throw 0;
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo(0);
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@getter::foo
    functionType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@getter::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_error_ambiguousImport_topFunction_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo(int _) {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo(int _) {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;
import 'b.dart' as p;

main() {
  p.foo(0);
//  ^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.importPrefixedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: p
    period: .
    element: <testLibraryFragment>::@prefix::p
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    functionType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@prefix::p
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_error_ambiguousImport_topFunction_typeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo<T extends num>() {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo<T>() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo<String>();
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: String
        element: dart:core::@class::String
        type: String
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    functionType: void Function<T extends num>()
    type: void
  staticType: void
  typeArgumentTypes
    String
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: multiplyDefinedElement
      package:test/a.dart::@function::foo
      package:test/b.dart::@function::foo
    staticType: void Function()
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: String
        element: dart:core::@class::String
        type: String
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
  typeArgumentTypes
    String
''');
  }

  test_error_instanceAccessToStaticMember_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static void foo(int _) {}
}

void f(A a) {
  a.foo(0);
//  ^^^
// [diag.instanceAccessToStaticMember] The static method 'foo' can't be accessed through an instance.
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_error_invocationOfNonFunction_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  dynamic();
//^^^^^^^
// [diag.invocationOfNonFunction] 'dynamic' isn't a function.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: dynamic
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: dynamic
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_importPrefix_typeAlias() async {
    newFile('$testPackageLibPath/a.dart', r'''
typedef A = void Function();
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

void f() {
  prefix.A();
//       ^
// [diag.invocationOfNonFunction] 'A' isn't a function.
}
''');

    var node = result.findNode.singleImportPrefixedFunctionInvocation;
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: prefix
    period: .
    element: <testLibraryFragment>::@prefix::prefix
  name: A
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: package:test/a.dart::@typeAlias::A
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: prefix
    element: <testLibraryFragment>::@prefix::prefix
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: A
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_interface_hasCall_field() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  void Function() call = throw Error();
}

void f(C c) {
  c();
//^
// [diag.invocationOfNonFunctionExpression] The expression doesn't evaluate to a function, so it can't be invoked.
}
''');

    var node = result.findNode.callInvocation('c();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibrary>::@class::C::@getter::call
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_interface_hasCall_setter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  set call(void Function() _) {}
}

void f(C c) {
  c();
//^
// [diag.invocationOfNonFunctionExpression] The expression doesn't evaluate to a function, so it can't be invoked.
}
''');

    var node = result.findNode.callInvocation('c();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibrary>::@class::C::@setter::call
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_never() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  Never();
//^^^^^
// [diag.invocationOfNonFunction] 'Never' isn't a function.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: Never
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: Never
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: Never
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_OK_dynamicGetter_instance() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  var foo;
}

void f(C c) {
  c.foo();
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::c
        type: C
      staticType: C
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: dynamic
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::f::@formalParameter::c
      staticType: C
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::C::@getter::foo
      staticType: dynamic
    element: <testLibrary>::@class::C::@getter::foo
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_error_invocationOfNonFunction_OK_dynamicGetter_superClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  var foo;
}

class B extends A {
  main() {
    foo();
  }
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: dynamic
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_error_invocationOfNonFunction_OK_dynamicGetter_thisClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  var foo;

  main() {
    foo();
  }
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: dynamic
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::C::@getter::foo
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_error_invocationOfNonFunction_OK_Function() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(Function foo) {
  foo(1, 2);
}
''');

    var node = result.findNode.callInvocation('foo(1, 2);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::foo
      type: Function
    staticType: Function
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
      IntegerLiteral
        literal: 2
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: FunctionInterfaceInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::f::@formalParameter::foo
    staticType: Function
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
      IntegerLiteral
        literal: 2
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_error_invocationOfNonFunction_OK_functionTypeTypeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef MyFunction = double Function(int _);

class C<T extends MyFunction> {
  T foo;
  C(this.foo);

  main() {
    foo(0);
  }
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: SubstitutedGetterElementImpl
        baseElement: <testLibrary>::@class::C::@getter::foo
        substitution: {T: T}
      type: T
    staticType: T
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: _@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
      alias: <testLibrary>::@typeAlias::MyFunction
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: SubstitutedGetterElementImpl
      baseElement: <testLibrary>::@class::C::@getter::foo
      substitution: {T: T}
    staticType: T
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: _@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
    alias: <testLibrary>::@typeAlias::MyFunction
  staticType: double
''');
  }

  test_error_invocationOfNonFunction_parameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main(Object foo) {
  foo();
//^^^
// [diag.invocationOfNonFunctionExpression] The expression doesn't evaluate to a function, so it can't be invoked.
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: <testLibrary>::@function::main::@formalParameter::foo
      type: Object
    staticType: Object
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::main::@formalParameter::foo
    staticType: Object
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_parameter_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main(foo) {
  foo();
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: <testLibrary>::@function::main::@formalParameter::foo
      type: dynamic
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::main::@formalParameter::foo
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_error_invocationOfNonFunction_static_hasTarget() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  static int foo = 0;
}

main() {
  C.foo();
//^^^^^
// [diag.invocationOfNonFunctionExpression] The expression doesn't evaluate to a function, so it can't be invoked.
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: StaticQualifier
      name: C
      element: <testLibrary>::@class::C
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: int
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: C
      element: <testLibrary>::@class::C
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::C::@getter::foo
      staticType: int
    element: <testLibrary>::@class::C::@getter::foo
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_static_noTarget() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  static int foo = 0;

  main() {
    foo();
//  ^^^
// [diag.invocationOfNonFunctionExpression] The expression doesn't evaluate to a function, so it can't be invoked.
  }
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: int
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::C::@getter::foo
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_super_getter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int get foo => 0;
}

class B extends A {
  main() {
    super.foo();
//  ^^^^^^^^^
// [diag.invocationOfNonFunctionExpression] The expression doesn't evaluate to a function, so it can't be invoked.
  }
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: SuperReference
      superKeyword: super
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: int
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: PropertyAccess
    target: SuperExpression
      superKeyword: super
      staticType: B
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: int
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_typeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef A = void Function();

void f() {
  A();
//^
// [diag.invocationOfNonFunction] 'A' isn't a function.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: A
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibrary>::@typeAlias::A
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: A
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_invocationOfNonFunction_typeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f<T>() {
  T();
//^
// [diag.invocationOfNonFunction] 'T' isn't a function.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: T
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: #E0 T
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: T
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_prefixIdentifierNotFollowedByDot() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

main() {
  prefix?.foo();
//^^^^^^
// [diag.prefixIdentifierNotFollowedByDot] The name 'prefix' refers to an import prefix, so it must be followed by '.'.
}
''');

    var node = result.findNode.importPrefixedFunctionInvocation('foo();');
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: prefix
    period: ?.
    element: <testLibraryFragment>::@prefix::prefix
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@function::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: prefix
    element: <testLibraryFragment>::@prefix::prefix
    staticType: null
  operator: ?.
  methodName: SimpleIdentifier
    token: foo
    element: package:test/a.dart::@function::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_error_prefixIdentifierNotFollowedByDot_deferred() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' deferred as math;

main() {
  math?.loadLibrary();
//^^^^
// [diag.prefixIdentifierNotFollowedByDot] The name 'math' refers to an import prefix, so it must be followed by '.'.
}
''');

    var node = result.findNode.importPrefixedFunctionInvocation(
      'loadLibrary()',
    );
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: math
    period: ?.
    element: <testLibraryFragment>::@prefix::math
  name: loadLibrary
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:math::@function::loadLibrary
    invokeType: Future<dynamic> Function()
    type: Future<dynamic>
  staticType: Future<dynamic>?
V1: MethodInvocation
  target: SimpleIdentifier
    token: math
    element: <testLibraryFragment>::@prefix::math
    staticType: null
  operator: ?.
  methodName: SimpleIdentifier
    token: loadLibrary
    element: dart:math::@function::loadLibrary
    staticType: Future<dynamic> Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: Future<dynamic> Function()
  staticType: Future<dynamic>?
''');
  }

  test_error_prefixIdentifierNotFollowedByDot_invoke() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as foo;

main() {
  foo();
//^^^
// [diag.prefixIdentifierNotFollowedByDot] The name 'foo' refers to an import prefix, so it must be followed by '.'.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibraryFragment>::@prefix::foo
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_staticAccessToInstanceMember_class_genericGetter_topLevel() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  T Function() get foo => throw 0;
}

var x = A.foo();
//        ^^^
// [diag.staticAccessToInstanceMember] Instance member 'foo' can't be accessed using static access.
''');

    var node = result.findNode.topLevelVariable('x =').initializer!;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibrary>::@class::A::@getter::foo
    functionType: T Function() Function()
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_staticAccessToInstanceMember_class_genericMethod_topLevel() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  T foo() => throw 0;
}

var x = A.foo(a: 0);
//        ^^^
// [diag.staticAccessToInstanceMember] Instance member 'foo' can't be accessed using static access.
//            ^
// [diag.undefinedNamedParameter] The named parameter 'a' isn't defined.
''');

    var node = result.findNode.topLevelVariable('x =').initializer!;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: a
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: <null>
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibrary>::@class::A::@method::foo
    functionType: T Function()
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: a
        colon: :
        argumentExpression: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: <null>
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_staticAccessToInstanceMember_class_method_unresolvedReturnType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  Unresolved foo() => throw 0;
//^^^^^^^^^^
// [diag.undefinedClass] Undefined class 'Unresolved'.
}

void f() {
  A.foo();
//  ^^^
// [diag.staticAccessToInstanceMember] Instance member 'foo' can't be accessed using static access.
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibrary>::@class::A::@method::foo
    functionType: InvalidType Function()
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_staticAccessToInstanceMember_extension_genericMethod_topLevel() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E<T> on List<T> {
  T foo() => throw 0;
}

var x = E.foo();
//        ^^^
// [diag.staticAccessToInstanceMember] Instance member 'foo' can't be accessed using static access.
''');

    var node = result.findNode.topLevelVariable('x =').initializer!;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: E
    element: <testLibrary>::@extension::E
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibrary>::@extension::E::@method::foo
    functionType: T Function()
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: E
    element: <testLibrary>::@extension::E
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  foo(0);
//^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'foo'.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedFunction_hasTarget_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as math;

main() {
  math.foo(0);
//     ^^^
// [diag.undefinedPrefixedNameReadNotFound] The name 'foo' isn't defined in the libraries imported with the prefix 'math'.
}
''');

    var node = result.findNode.importPrefixedFunctionInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: math
    period: .
    element: <testLibraryFragment>::@prefix::math
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: math
    element: <testLibraryFragment>::@prefix::math
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedFunction_topLevelSetter_inClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
set foo(int _) {}

class A {
  void f() {
    foo();
//  ^^^
// [diag.undefinedUnqualifiedNameReadSetterOnly] There's a setter 'foo', but no getter.
  }
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibrary>::@setter::foo
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedIdentifier_target() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  bar.foo(0);
//^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'bar'.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: bar
    resolution: InvalidNamedReadResolution
      recoveryElement: <null>
    staticType: InvalidType
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: bar
    element: <null>
    staticType: InvalidType
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_hasTarget_class() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {}
main() {
  C.foo(0);
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'C' doesn't have a static member or constructor named 'foo'.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: C
    element: <testLibrary>::@class::C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_hasTarget_class_arguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {}

int x = 0;
main() {
  C.foo(x);
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'C' doesn't have a static member or constructor named 'foo'.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(x);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: C
    element: <testLibrary>::@class::C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: x
        resolution: GetterInvocationResolution
          element: <testLibrary>::@getter::x
          type: int
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: x
        correspondingParameter: <null>
        element: <testLibrary>::@getter::x
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_hasTarget_class_inSuperclass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class S {
  static void foo(int _) {}
}

class C extends S {}

main() {
  C.foo(0);
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'C' doesn't have a static member or constructor named 'foo'.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: C
    element: <testLibrary>::@class::C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_hasTarget_class_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {}

main() {
  C.foo<int>();
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'C' doesn't have a static member or constructor named 'foo'.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo<int>();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: C
    element: <testLibrary>::@class::C
  operator: .
  name: foo
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
  typeArgumentTypes
    int
''');
  }

  test_error_undefinedMethod_hasTarget_class_typeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C<T> {
  static main() => C.T();
//                   ^
// [diag.undefinedStaticMemberReadNotFound] The class 'C' doesn't have a static member or constructor named 'T'.
}
''');

    var node = result.findNode.receiverMethodInvocation('C.T();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: C
    element: <testLibrary>::@class::C
  operator: .
  name: T
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: T
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_hasTarget_instance() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  42.foo(0);
//   ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'int'.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: IntegerLiteral
    literal: 42
    staticType: int
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: IntegerLiteral
    literal: 42
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_hasTarget_localVariable_function() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  var v = () {};
  v.foo(0);
//  ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'Null Function()'.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: v
    resolution: VariableReadResolution
      element: v@15
      type: Null Function()
    staticType: Null Function()
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: v
    element: v@15
    staticType: Null Function()
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_noTarget() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  main() {
    foo(0);
//  ^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'foo'.
  }
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_noTarget_synthetic_class() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class {
//    ^
// [diag.missingIdentifier] Expected an identifier.
  void f() {
    foo(0);
  }
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_null() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  null.foo();
//     ^^^
// [diag.invalidUseOfNullValue] An expression whose value is always 'null' can't be dereferenced.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: NullLiteral
    literal: null
    staticType: Null
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: NullLiteral
    literal: null
    staticType: Null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_object_call() async {
    await resolveTestCodeWithDiagnostics(r'''
main(Object o) {
  o.call();
//  ^^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'call' isn't defined for the type 'Object'.
}
''');
  }

  test_error_undefinedMethod_private() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  void _foo(int _) {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';

class B extends A {
  main() {
    _foo(0);
//  ^^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name '_foo'.
  }
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('_foo(0);');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: _foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: _foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_undefinedMethod_typeLiteral_cascadeTarget() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  static void foo() {}
}

main() {
  C..foo();
//   ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'Type'.
}
''');
  }

  test_error_undefinedMethod_typeLiteral_conditional() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
main() {
  A?.toString();
// ^^
// [diag.invalidNullAwareOperator] The receiver can't be null, so the null-aware operator '?.' is unnecessary.
//   ^^^^^^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'toString'.
}
''');
  }

  test_error_unqualifiedReferenceToNonLocalStaticMember_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static void foo() {}
}

class B extends A {
  main() {
    foo(0);
//  ^^^
// [diag.unqualifiedReferenceToNonLocalStaticMember] Static members from supertypes must be qualified by the name of the defining type.
//      ^
// [diag.extraPositionalArguments] Too many positional arguments: 0 expected, but 1 found.
  }
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  /// The primary purpose of this test is to ensure that we are only getting a
  /// single error generated when the only problem is that an imported file
  /// does not exist.
  test_error_uriDoesNotExist_prefixed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'missing.dart' as p;
//     ^^^^^^^^^^^^^^
// [diag.uriDoesNotExist] Target of URI doesn't exist: 'missing.dart'.

main() {
  p.foo(1);
  p.bar(2);
}
''');

    var node = result.findNode.importPrefixedFunctionInvocation('foo(1);');
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: p
    period: .
    element: <testLibraryFragment>::@prefix::p
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@prefix::p
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  /// The primary purpose of this test is to ensure that we are only getting a
  /// single error generated when the only problem is that an imported file
  /// does not exist.
  test_error_uriDoesNotExist_show() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'missing.dart' show foo, bar;
//     ^^^^^^^^^^^^^^
// [diag.uriDoesNotExist] Target of URI doesn't exist: 'missing.dart'.

main() {
  foo(1);
  bar(2);
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(1);');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_useOfVoidResult_name_getter() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C<T>{
  T foo;
  C(this.foo);
}

void f(C<void> c) {
  c.foo();
//^^^^^
// [diag.useOfVoidResult] This expression has a type of 'void' so its value can't be used.
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::c
        type: C<void>
      staticType: C<void>
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: SubstitutedGetterElementImpl
        baseElement: <testLibrary>::@class::C::@getter::foo
        substitution: {T: void}
      type: void
    staticType: void
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::f::@formalParameter::c
      staticType: C<void>
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: SubstitutedGetterElementImpl
        baseElement: <testLibrary>::@class::C::@getter::foo
        substitution: {T: void}
      staticType: void
    element: SubstitutedGetterElementImpl
      baseElement: <testLibrary>::@class::C::@getter::foo
      substitution: {T: void}
    staticType: void
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_error_useOfVoidResult_name_localVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  void foo;
  foo();
//^^^
// [diag.useOfVoidResult] This expression has a type of 'void' so its value can't be used.
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: foo@16
      type: void
    staticType: void
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: foo@16
    staticType: void
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_error_useOfVoidResult_name_topFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

main() {
  foo()();
//^^^^^
// [diag.useOfVoidResult] This expression has a type of 'void' so its value can't be used.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo()()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_error_useOfVoidResult_name_topVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo;

main() {
  foo();
//^^^
// [diag.useOfVoidResult] This expression has a type of 'void' so its value can't be used.
}
''');

    var node = result.findNode.callInvocation('foo();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: void
    staticType: void
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: void
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_error_useOfVoidResult_receiver() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  void foo;
  foo.toString();
//^^^
// [diag.useOfVoidResult] This expression has a type of 'void' so its value can't be used.
}
''');

    var node = result.findNode.receiverMethodInvocation('toString()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: foo@16
      type: void
    staticType: void
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: foo@16
    staticType: void
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_useOfVoidResult_receiver_cascade() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  void foo;
  foo..toString();
//^^^
// [diag.useOfVoidResult] This expression has a type of 'void' so its value can't be used.
}
''');

    var node = result.findNode.cascadeMethodInvocation('toString()');
    assertResolvedNodeText(node, r'''
CascadeMethodInvocation
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  operator: ..
  methodName: SimpleIdentifier
    token: toString
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_useOfVoidResult_receiver_withNull() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  void foo;
  foo?.toString();
//^^^
// [diag.useOfVoidResult] This expression has a type of 'void' so its value can't be used.
}
''');

    var node = result.findNode.receiverMethodInvocation('toString()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: foo@16
      type: void
    staticType: void
  operator: ?.
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: foo@16
    staticType: void
  operator: ?.
  methodName: SimpleIdentifier
    token: toString
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_error_wrongNumberOfTypeArgumentsMethod_01() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

main() {
  foo<int>();
//   ^^^^^
// [diag.wrongNumberOfTypeArgumentsElement] The function 'foo' is declared with 0 type parameters, but 1 type arguments are given.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo<int>()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function()
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_error_wrongNumberOfTypeArgumentsMethod_21() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
Map<T, U> foo<T extends num, U>() => throw Error();

main() {
  foo<int>();
//   ^^^^^
// [diag.wrongNumberOfTypeArgumentsElement] The function 'foo' is declared with 2 type parameters, but 1 type arguments are given.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo<int>()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: Map<dynamic, dynamic> Function()
    type: Map<dynamic, dynamic>
  staticType: Map<dynamic, dynamic>
  typeArgumentTypes
    dynamic
    dynamic
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: Map<T, U> Function<T extends num, U>()
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: Map<dynamic, dynamic> Function()
  staticType: Map<dynamic, dynamic>
  typeArgumentTypes
    dynamic
    dynamic
''');
  }

  test_expression_functionType_explicitCall() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(double Function(int p) g) {
  g.call(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('call(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: g
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::g
      type: double Function(int)
    staticType: double Function(int)
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: p@27
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: double Function(int)
    invokeType: double Function(int)
    type: double
  staticType: double
V1: MethodInvocation
  target: SimpleIdentifier
    token: g
    element: <testLibrary>::@function::f::@formalParameter::g
    staticType: double Function(int)
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: p@27
        staticType: int
    rightParenthesis: )
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_expression_interfaceType_explicitCall() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  double call(int p) => 0.0;
}

void f(C c) {
  c.call(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('call(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::call::@formalParameter::p
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::call
    invokeType: double Function(int)
    type: double
  staticType: double
V1: MethodInvocation
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <testLibrary>::@class::C::@method::call
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::call::@formalParameter::p
        staticType: int
    rightParenthesis: )
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_extensionType_explicitThis() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  void foo() {}

  void f() {
    this.foo();
  }
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ThisExpression
    thisKeyword: this
    staticType: A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extensionType::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: ThisExpression
    thisKeyword: this
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_extensionType_implicitThis() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  void foo() {}

  void f() {
    foo();
  }
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extensionType::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_class_staticGetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  static double Function(int) get foo => throw Error();
}

main() {
  C.foo(0);
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: StaticQualifier
      name: C
      element: <testLibrary>::@class::C
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: C
      element: <testLibrary>::@class::C
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::C::@getter::foo
      staticType: double Function(int)
    element: <testLibrary>::@class::C::@getter::foo
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_hasReceiver_class_staticMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  static void foo(int _) {}
}

main() {
  C.foo(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: C
    element: <testLibrary>::@class::C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::C::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_deferredImportPrefix_loadLibrary() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' deferred as math;
//     ^^^^^^^^^^^
// [diag.unusedImport] Unused import: 'dart:math'.

main() {
  math.loadLibrary();
}
''');

    var node = result.findNode.importPrefixedFunctionInvocation(
      'loadLibrary()',
    );
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: math
    period: .
    element: <testLibraryFragment>::@prefix::math
  name: loadLibrary
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:math::@function::loadLibrary
    invokeType: Future<dynamic> Function()
    type: Future<dynamic>
  staticType: Future<dynamic>
V1: MethodInvocation
  target: SimpleIdentifier
    token: math
    element: <testLibraryFragment>::@prefix::math
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: loadLibrary
    element: dart:math::@function::loadLibrary
    staticType: Future<dynamic> Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: Future<dynamic> Function()
  staticType: Future<dynamic>
''');
  }

  test_hasReceiver_deferredImportPrefix_loadLibrary_extraArgument() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' deferred as math;
//     ^^^^^^^^^^^
// [diag.unusedImport] Unused import: 'dart:math'.

main() {
  math.loadLibrary(1 + 2);
//                 ^^^^^
// [diag.extraPositionalArguments] Too many positional arguments: 0 expected, but 1 found.
}
''');

    var node = result.findNode.importPrefixedFunctionInvocation(
      'loadLibrary(1 + 2)',
    );
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: math
    period: .
    element: <testLibraryFragment>::@prefix::math
  name: loadLibrary
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      BinaryOperatorInvocation
        leftOperand: IntegerLiteral
          literal: 1
          staticType: int
        operator: +
        rightOperand: IntegerLiteral
          literal: 2
          correspondingParameter: dart:core::@class::num::@method::+::@formalParameter::other
          staticType: int
        correspondingParameter: <null>
        binaryOperator: add
        element: dart:core::@class::num::@method::+
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:math::@function::loadLibrary
    invokeType: Future<dynamic> Function()
    type: Future<dynamic>
  staticType: Future<dynamic>
V1: MethodInvocation
  target: SimpleIdentifier
    token: math
    element: <testLibraryFragment>::@prefix::math
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: loadLibrary
    element: dart:math::@function::loadLibrary
    staticType: Future<dynamic> Function()
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      BinaryExpression
        leftOperand: IntegerLiteral
          literal: 1
          staticType: int
        operator: +
        rightOperand: IntegerLiteral
          literal: 2
          correspondingParameter: dart:core::@class::num::@method::+::@formalParameter::other
          staticType: int
        correspondingParameter: <null>
        element: dart:core::@class::num::@method::+
        staticInvokeType: num Function(num)
        staticType: int
    rightParenthesis: )
  staticInvokeType: Future<dynamic> Function()
  staticType: Future<dynamic>
''');
  }

  test_hasReceiver_dynamic_hash() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(dynamic a) {
  a.hash(0, 1);
}
''');

    var node = result.findNode.receiverMethodInvocation('hash(');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: dynamic
    staticType: dynamic
  operator: .
  name: hash
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
      IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: dynamic
  operator: .
  methodName: SimpleIdentifier
    token: hash
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
      IntegerLiteral
        literal: 1
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_hasReceiver_extension_staticGetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension A on int {
  static double Function(int) get foo => throw Error();
}

void f() {
  A.foo(0);
}
''');

    var node = result.findNode.singleCallInvocation;
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@extension::A
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@extension::A::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extension::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::A::@getter::foo
      staticType: double Function(int)
    element: <testLibrary>::@extension::A::@getter::foo
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_hasReceiver_extension_staticMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension A on int {
  static void foo(int _) {}
}

void f() {
  A.foo(0);
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@extension::A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@extension::A
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_extensionTypeName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  static void foo() {}
}

void f() {
  A.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@extensionType::A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extensionType::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@extensionType::A
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_functionType_call_generic_explicitTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(void Function<T extends num>(T) x) {
  x.call<int>(0);
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: void Function<T extends num>(T)
    staticType: void Function<T extends num>(T)
  operator: .
  name: call
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <null-name>@null
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: void Function<T extends num>(T)
    invokeType: void Function(int)
    type: void
  staticType: void
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: void Function<T extends num>(T)
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: void Function(int)
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <null-name>@null
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
  typeArgumentTypes
    int
''');
  }

  test_hasReceiver_functionType_call_generic_inferredTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(void Function<T extends num>(T) x) {
  x.call(0);
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: void Function<T extends num>(T)
    staticType: void Function<T extends num>(T)
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <null-name>@null
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: void Function<T extends num>(T)
    invokeType: void Function(int)
    type: void
  staticType: void
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: void Function<T extends num>(T)
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <null-name>@null
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
  typeArgumentTypes
    int
''');
  }

  test_hasReceiver_functionTyped() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo(int _) {}

main() {
  foo.call(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('call(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: ExecutableTearOffResolution
      element: <testLibrary>::@function::foo
      type: void Function(int)
    staticType: void Function(int)
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: void Function(int)
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function(int)
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_functionTyped_generic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo<T>(T _) {}

main() {
  foo.call(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('call(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: ExecutableTearOffResolution
      element: <testLibrary>::@function::foo
      type: void Function<T>(T)
    staticType: void Function<T>(T)
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::_
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: void Function<T>(T)
    invokeType: void Function(int)
    type: void
  staticType: void
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function<T>(T)
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::_
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
  typeArgumentTypes
    int
''');
  }

  test_hasReceiver_functionTyped_unresolvedReturnType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Unresolved Function() a) {
//     ^^^^^^^^^^
// [diag.undefinedClass] Undefined class 'Unresolved'.
  a.call();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: InvalidType Function()
    staticType: InvalidType Function()
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: InvalidType Function()
    invokeType: InvalidType Function()
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: InvalidType Function()
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: InvalidType Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType Function()
  staticType: InvalidType
''');
  }

  test_hasReceiver_importPrefix_topFunction() async {
    newFile('$testPackageLibPath/a.dart', r'''
T foo<T extends num>(T a, T b) => a;
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

main() {
  prefix.foo(1, 2);
}
''');

    var node = result.findNode.importPrefixedFunctionInvocation('foo(1, 2)');
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: prefix
    period: .
    element: <testLibraryFragment>::@prefix::prefix
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::foo::@formalParameter::a
          substitution: {T: int}
        staticType: int
      IntegerLiteral
        literal: 2
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::foo::@formalParameter::b
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@function::foo
    invokeType: int Function(int, int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SimpleIdentifier
    token: prefix
    element: <testLibraryFragment>::@prefix::prefix
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: package:test/a.dart::@function::foo
    staticType: T Function<T extends num>(T, T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::foo::@formalParameter::a
          substitution: {T: int}
        staticType: int
      IntegerLiteral
        literal: 2
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::foo::@formalParameter::b
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int, int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_hasReceiver_importPrefix_topFunction_typeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
T foo<T extends num>(T value) => value;
''');
    var result = await resolveTestCode(r'''
import 'a.dart' as prefix;

void f() {
  prefix.foo<num>(1);
}
''');
    var node = result.findNode.importPrefixedFunctionInvocation('foo<num>(1)');
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: prefix
    period: .
    element: <testLibraryFragment>::@prefix::prefix
  name: foo
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: num
        element: dart:core::@class::num
        type: num
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::foo::@formalParameter::value
          substitution: {T: num}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@function::foo
    invokeType: num Function(num)
    type: num
  staticType: num
  typeArgumentTypes
    num
V1: MethodInvocation
  target: SimpleIdentifier
    token: prefix
    element: <testLibraryFragment>::@prefix::prefix
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: package:test/a.dart::@function::foo
    staticType: T Function<T extends num>(T)
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: num
        element: dart:core::@class::num
        type: num
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::foo::@formalParameter::value
          substitution: {T: num}
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num)
  staticType: num
  typeArgumentTypes
    num
''');
  }

  test_hasReceiver_importPrefix_topGetter() async {
    newFile('$testPackageLibPath/a.dart', r'''
T Function<T>(T a, T b) get foo => null;
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

main() {
  prefix.foo(1, 2);
}
''');

    var node = result.findNode.callInvocation('foo(1, 2);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ImportPrefixedNameExpression
    importPrefix: ImportPrefixReference
      name: prefix
      period: .
      element: <testLibraryFragment>::@prefix::prefix
    name: foo
    resolution: GetterInvocationResolution
      element: package:test/a.dart::@getter::foo
      type: T Function<T>(T, T)
    staticType: T Function<T>(T, T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: a@null
          substitution: {T: int}
        staticType: int
      IntegerLiteral
        literal: 2
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: b@null
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: int Function(int, int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/a.dart::@getter::foo
      staticType: T Function<T>(T, T)
    element: package:test/a.dart::@getter::foo
    staticType: T Function<T>(T, T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: a@null
          substitution: {T: int}
        staticType: int
      IntegerLiteral
        literal: 2
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: b@null
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: int Function(int, int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_hasReceiver_instance_Function_call_localVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Function Function() getFunction) {
  Function foo = getFunction();

  foo.call(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('call(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: foo@53
      type: Function
    staticType: Function
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: FunctionInterfaceInvocationResolution
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: foo@53
    staticType: Function
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_hasReceiver_instance_Function_call_topVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
Function foo = throw Error();

void main() {
  foo.call(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('call(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: Function
    staticType: Function
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: FunctionInterfaceInvocationResolution
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: Function
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_hasReceiver_instance_getter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  double Function(int) get foo => throw Error();
}

void f(C c) {
  c.foo(0);
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::c
        type: C
      staticType: C
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::f::@formalParameter::c
      staticType: C
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::C::@getter::foo
      staticType: double Function(int)
    element: <testLibrary>::@class::C::@getter::foo
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  /// It is important to use this expression as an initializer of a top-level
  /// variable, because of the way top-level inference works, at the time of
  /// writing this. We resolve initializers twice - first for dependencies,
  /// then for resolution. This has its issues (for example we miss some
  /// dependencies), but the important thing is that we rewrite `foo(0)` from
  /// being a [MethodInvocation] to [FunctionExpressionInvocation]. So, during
  /// the second pass we see [SimpleIdentifier] `foo` as a `function`. And
  /// we should be aware that it is not a stand-alone identifier, but a
  /// cascade section.
  test_hasReceiver_instance_getter_cascade() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  double Function(int) get foo => 0;
//                                ^
// [diag.returnOfInvalidTypeFromFunction] A value of type 'int' can't be returned from the function 'foo' because it has a return type of 'double Function(int)'.
}

var v = C()..foo(0) = 0;
//           ^^^^^^
// [diag.missingAssignableSelector] Missing selector such as '.identifier' or '[0]'.
''');

    var node = result.findNode.callInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: CascadePropertyExtraction
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: PropertyAccess
    operator: ..
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::C::@getter::foo
      staticType: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_hasReceiver_instance_getter_switchStatementExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  int Function() get foo => throw Error();
}

void f(C c) {
  switch ( c.foo() ) {
    default:
      break;
  }
}
''');

    var node = result.findNode.callInvocation('foo()');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::c
        type: C
      staticType: C
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: int Function()
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: int Function()
    type: int
  staticType: int
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::f::@formalParameter::c
      staticType: C
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::C::@getter::foo
      staticType: int Function()
    element: <testLibrary>::@class::C::@getter::foo
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_hasReceiver_instance_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  void foo(int _) {}
}

void f(C c) {
  c.foo(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::C::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_instance_method_generic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  T foo<T>(T a) {
    return a;
  }
}

void f(C c) {
  c.foo(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::C::@method::foo::@formalParameter::a
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::foo
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::C::@method::foo
    staticType: T Function<T>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::C::@method::foo::@formalParameter::a
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_hasReceiver_instance_method_generic_inferredInvalidType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  T foo<T>(T t) => t;
}

void f(A a) {
  a.foo(unresolved);
//      ^^^^^^^^^^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'unresolved'.
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: unresolved
        resolution: InvalidNamedReadResolution
          recoveryElement: <null>
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@method::foo::@formalParameter::t
          substitution: {T: InvalidType}
        staticType: InvalidType
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: InvalidType Function(InvalidType)
    type: InvalidType
  staticType: InvalidType
  typeArgumentTypes
    InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: T Function<T>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: unresolved
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@method::foo::@formalParameter::t
          substitution: {T: InvalidType}
        element: <null>
        staticType: InvalidType
    rightParenthesis: )
  staticInvokeType: InvalidType Function(InvalidType)
  staticType: InvalidType
  typeArgumentTypes
    InvalidType
''');
  }

  test_hasReceiver_instance_method_issue30552() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class I1 {
  void foo(int i);
}

abstract class I2 {
  void foo(Object o);
}

abstract class C implements I1, I2 {}

class D extends C {
  void foo(Object o) {}
}

void f(C c) {
  c.foo('hi');
}
''');

    var node = result.findNode.receiverMethodInvocation("foo('hi')");
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      SimpleStringLiteral
        literal: 'hi'
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::I2::@method::foo
    invokeType: void Function(Object)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::I2::@method::foo
    staticType: void Function(Object)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleStringLiteral
        literal: 'hi'
    rightParenthesis: )
  staticInvokeType: void Function(Object)
  staticType: void
''');
  }

  test_hasReceiver_instance_method_unresolvedReturnType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  Unresolved foo() => throw 0;
//^^^^^^^^^^
// [diag.undefinedClass] Undefined class 'Unresolved'.
}

void f(A a) {
  a.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: InvalidType Function()
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: InvalidType Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType Function()
  staticType: InvalidType
''');
  }

  test_hasReceiver_instance_typeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo(int _) {}
}

class C<T extends A> {
  T a;
  C(this.a);

  main() {
    a.foo(0);
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: GetterInvocationResolution
      element: SubstitutedGetterElementImpl
        baseElement: <testLibrary>::@class::C::@getter::a
        substitution: {T: T}
      type: T
    staticType: T
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: SubstitutedGetterElementImpl
      baseElement: <testLibrary>::@class::C::@getter::a
      substitution: {T: T}
    staticType: T
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_interfaceQ_Function_call_checked() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Function? foo) {
  foo?.call();
}
''');

    var node = result.findNode.receiverMethodInvocation('foo?.call()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::foo
      type: Function?
    staticType: Function?
  operator: ?.
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionInterfaceInvocationResolution
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::f::@formalParameter::foo
    staticType: Function?
  operator: ?.
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_hasReceiver_interfaceQ_Function_call_unchecked() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Function? foo) {
  foo.call();
//    ^^^^
// [diag.uncheckedMethodInvocationOfNullableValue] The method 'call' can't be unconditionally invoked because the receiver can be 'null'.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo.call()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::foo
      type: Function?
    staticType: Function?
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionInterfaceInvocationResolution
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::f::@formalParameter::foo
    staticType: Function?
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_hasReceiver_interfaceQ_nullShorting() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  C foo() => throw 0;
  C bar() => throw 0;
}

void testShort(C? c) {
  c?.foo().bar();
}
''');

    var node = result.findNode.receiverMethodInvocation('bar();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ReceiverMethodInvocation
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::testShort::@formalParameter::c
        type: C?
      staticType: C?
    operator: ?.
    name: foo
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    resolution: ExecutableInvocationResolution
      element: <testLibrary>::@class::C::@method::foo
      invokeType: C Function()
      type: C
    staticType: C
  operator: .
  name: bar
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::bar
    invokeType: C Function()
    type: C
  staticType: C?
V1: MethodInvocation
  target: MethodInvocation
    target: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::testShort::@formalParameter::c
      staticType: C?
    operator: ?.
    methodName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::C::@method::foo
      staticType: C Function()
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticInvokeType: C Function()
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: bar
    element: <testLibrary>::@class::C::@method::bar
    staticType: C Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: C Function()
  staticType: C?
''');
  }

  test_hasReceiver_interfaceQ_nullShorting_getter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class C {
  void Function(C) get foo;
}

void f(C? c) {
  c?.foo(c);
}
''');

    var node = result.findNode.callInvocation('foo(c);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::c
        type: C?
      staticType: C?
    operator: ?.
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: void Function(C)
    staticType: void Function(C)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: c
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::c
          type: C
        correspondingParameter: <null-name>@null
        staticType: C
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: void Function(C)
    type: void
  staticType: void
V1: FunctionExpressionInvocation
  function: PropertyAccess
    target: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::f::@formalParameter::c
      staticType: C?
    operator: ?.
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::C::@getter::foo
      staticType: void Function(C)
    staticType: void Function(C)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: c
        correspondingParameter: <null-name>@null
        element: <testLibrary>::@function::f::@formalParameter::c
        staticType: C
    rightParenthesis: )
  element: <null>
  staticInvokeType: void Function(C)
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_enum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  void foo() {}
}

void f(E e) {
  e.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('e.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: e
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::e
      type: E
    staticType: E
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@enum::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: e
    element: <testLibrary>::@function::f::@formalParameter::e
    staticType: E
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@enum::E::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_enum_fromMixin() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin M on Enum {
  void foo() {}
}

enum E with M {
  v;
}

void f(E e) {
  e.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('e.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: e
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::e
      type: E
    staticType: E
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@mixin::M::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: e
    element: <testLibrary>::@function::f::@formalParameter::e
    staticType: E
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_extensionType_declared() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  void foo() {}
}

void f(A a) {
  a.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extensionType::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_extensionType_declared_nullableRepresentation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int? it) {
  void foo() {}
}

void f(A a) {
  a.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extensionType::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_extensionType_declared_nullableType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  int foo() => 0;
}

void f(A? a) {
  a.foo();
//  ^^^
// [diag.uncheckedMethodInvocationOfNullableValue] The method 'foo' can't be unconditionally invoked because the receiver can be 'null'.
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extensionType::A::@method::foo
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_hasReceiver_interfaceType_extensionType_declared_nullableType_nullAware() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {
  int foo() => 0;
}

void f(A? a) {
  a?.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: ?.
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extensionType::A::@method::foo
    invokeType: int Function()
    type: int
  staticType: int?
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: ?.
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int?
''');
  }

  test_hasReceiver_interfaceType_extensionType_exposed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

class B extends A {}

extension type X(B it) implements A {}

void f(X x) {
  x.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: X
    staticType: X
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: X
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_extensionType_notExposed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

class B extends A {
  void foo() {}
}

extension type X(B it) implements A {}

void f(X x) {
  x.foo();
//  ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'X'.
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: X
    staticType: X
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: X
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_hasReceiver_interfaceType_extensionType_redeclared() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

extension type X(A it) implements A {
  void foo() {}
}

void f(X x) {
  x.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: X
    staticType: X
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extensionType::X::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: X
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::X::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_inheritedMethod_combinedSignature_covariance() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A {
  void foo(covariant int x);
}

class B {
  void foo(num x) {}
}

class C extends B implements A {}

void f(C c) {
  c.foo(0);
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: CombinedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@method::foo::@formalParameter::x
          type: num
          isCovariant: true
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: CombinedMethodElementImpl
      baseElement: <testLibrary>::@class::B::@method::foo
      owner: <testLibrary>::@class::C
    invokeType: void Function(num)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: CombinedMethodElementImpl
      baseElement: <testLibrary>::@class::B::@method::foo
      owner: <testLibrary>::@class::C
    staticType: void Function(num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: CombinedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@method::foo::@formalParameter::x
          type: num
          isCovariant: true
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(num)
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_inheritedMethod_combinedSignature_covariance_generic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A<T> {
  void foo(covariant T x, T y);
}

class B<T> {
  void foo(Object? x, T y) {}
}

class C<T> extends B<T> implements A<T> {}

void f(C<int> c) {
  c.foo(0, 1);
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C<int>
    staticType: C<int>
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: CombinedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@method::foo::@formalParameter::x
          type: Object?
          isCovariant: true
        staticType: int
      IntegerLiteral
        literal: 1
        correspondingParameter: CombinedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@method::foo::@formalParameter::y
          type: int
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: CombinedMethodElementImpl
      baseElement: <testLibrary>::@class::B::@method::foo
      owner: <testLibrary>::@class::C
      substitution: {T: int}
    invokeType: void Function(Object?, int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C<int>
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: CombinedMethodElementImpl
      baseElement: <testLibrary>::@class::B::@method::foo
      owner: <testLibrary>::@class::C
      substitution: {T: int}
    staticType: void Function(Object?, int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: CombinedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@method::foo::@formalParameter::x
          type: Object?
          isCovariant: true
        staticType: int
      IntegerLiteral
        literal: 1
        correspondingParameter: CombinedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@method::foo::@formalParameter::y
          type: int
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(Object?, int)
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_inheritedMethod_ofGenericClass_usesTypeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  T foo() => throw 0;
}

class B extends A<int> {}

void f(B b) {
  b.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: b
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::b
      type: B
    staticType: B
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: SubstitutedMethodElementImpl
      baseElement: <testLibrary>::@class::A::@method::foo
      substitution: {T: int}
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleIdentifier
    token: b
    element: <testLibrary>::@function::f::@formalParameter::b
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: SubstitutedMethodElementImpl
      baseElement: <testLibrary>::@class::A::@method::foo
      substitution: {T: int}
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_hasReceiver_interfaceType_inheritedMethod_ofGenericClass_usesTypeParameterNot() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  double foo() => throw 0;
}

class B extends A<int> {}

void f(B b) {
  b.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: b
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::b
      type: B
    staticType: B
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: double Function()
    type: double
  staticType: double
V1: MethodInvocation
  target: SimpleIdentifier
    token: b
    element: <testLibrary>::@function::f::@formalParameter::b
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: double Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: double Function()
  staticType: double
''');
  }

  test_hasReceiver_interfaceType_ofExtension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E on int {
  void foo() {}
}

void f() {
  0.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: IntegerLiteral
    literal: 0
    staticType: int
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: IntegerLiteral
    literal: 0
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceType_switchExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
Object f(Object? x) {
  return switch (x) {
    _ => 0,
  }.toString();
}
''');

    var node = result.findNode.receiverMethodInvocation('toString()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SwitchExpression
    switchKeyword: switch
    leftParenthesis: (
    expression2: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::x
        type: Object?
      staticType: Object?
    rightParenthesis: )
    leftBracket: {
    cases
      SwitchExpressionCase
        guardedPattern: GuardedPattern
          pattern: WildcardPattern
            name: _
            matchedValueType: Object?
        arrow: =>
        expression2: IntegerLiteral
          literal: 0
          staticType: int
    rightBracket: }
    staticType: int
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::int::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: SwitchExpression
    switchKeyword: switch
    leftParenthesis: (
    expression: SimpleIdentifier
      token: x
      element: <testLibrary>::@function::f::@formalParameter::x
      staticType: Object?
    rightParenthesis: )
    leftBracket: {
    cases
      SwitchExpressionCase
        guardedPattern: GuardedPattern
          pattern: WildcardPattern
            name: _
            matchedValueType: Object?
        arrow: =>
        expression: IntegerLiteral
          literal: 0
          staticType: int
    rightBracket: }
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::int::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_hasReceiver_interfaceTypeQ_defined() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

void f(A? a) {
  a.foo();
//  ^^^
// [diag.uncheckedMethodInvocationOfNullableValue] The method 'foo' can't be unconditionally invoked because the receiver can be 'null'.
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceTypeQ_defined_extension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

extension E on A {
  void foo() {}
}

void f(A? a) {
  a.foo();
//  ^^^
// [diag.uncheckedMethodInvocationOfNullableValue] The method 'foo' can't be unconditionally invoked because the receiver can be 'null'.
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceTypeQ_defined_extensionQ() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

extension E on A? {
  void foo() {}
}

void f(A? a) {
  a.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_interfaceTypeQ_defined_extensionQ2() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E<T> on T? {
  T foo() => throw 0;
}

void f(int? a) {
  a.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int?
    staticType: int?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: SubstitutedMethodElementImpl
      baseElement: <testLibrary>::@extension::E::@method::foo
      substitution: {T: int}
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: SubstitutedMethodElementImpl
      baseElement: <testLibrary>::@extension::E::@method::foo
      substitution: {T: int}
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_hasReceiver_interfaceTypeQ_notDefined() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void f(A? a) {
  a.foo();
//  ^^^
// [diag.uncheckedMethodInvocationOfNullableValue] The method 'foo' can't be unconditionally invoked because the receiver can be 'null'.
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_hasReceiver_interfaceTypeQ_notDefined_extension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  void foo() {}
}

void f(A? a) {
  a.foo();
//  ^^^
// [diag.uncheckedMethodInvocationOfNullableValue] The method 'foo' can't be unconditionally invoked because the receiver can be 'null'.
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_hasReceiver_interfaceTypeQ_notDefined_extensionQ() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A? {
  void foo() {}
}

void f(A? a) {
  a.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_neverQuestion_nullAware() async {
    var result = await resolveTestCodeWithDiagnostics('''
void f(Never? a) {
  a?.foo();
//   ^^^^^
// [diag.deadCode] Dead code.
}
''');

    var node = result.findNode.receiverMethodInvocation('foo');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: Never?
    staticType: Never?
  operator: ?.
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: <null>
  staticType: Never?
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: Never?
  operator: ?.
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: Never?
''');
  }

  test_hasReceiver_prefixed_class_staticGetter() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static double Function(int) get foo => null;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

main() {
  prefix.C.foo(0);
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: StaticQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: C
      element: package:test/a.dart::@class::C
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: package:test/a.dart::@class::C::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: prefix
        element: <testLibraryFragment>::@prefix::prefix
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: C
        element: package:test/a.dart::@class::C
        staticType: null
      element: package:test/a.dart::@class::C
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: package:test/a.dart::@class::C::@getter::foo
      staticType: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_hasReceiver_prefixed_class_staticGetter_typeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static void Function<T>() get m => <T>() {};
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.C.m<int>();
}
''');

    var node = result.findNode.callInvocation('m<int>()');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: StaticQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: C
      element: package:test/a.dart::@class::C
    operator: .
    name: m
    resolution: GetterInvocationResolution
      element: package:test/a.dart::@class::C::@getter::m
      type: void Function<T>()
    staticType: void Function<T>()
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: void Function()
    type: void
  staticType: void
  typeArgumentTypes
    int
V1: FunctionExpressionInvocation
  function: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: C
        element: package:test/a.dart::@class::C
        staticType: null
      element: package:test/a.dart::@class::C
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: m
      element: package:test/a.dart::@class::C::@getter::m
      staticType: void Function<T>()
    staticType: void Function<T>()
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: void Function()
  staticType: void
  typeArgumentTypes
    int
''');
  }

  test_hasReceiver_prefixed_class_staticMethod() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static void foo(int _) => null;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

main() {
  prefix.C.foo(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    importPrefix: ImportPrefixReference
      name: prefix
      period: .
      element: <testLibraryFragment>::@prefix::prefix
    name: C
    element: package:test/a.dart::@class::C
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@class::C::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@class::C::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: C
      element: package:test/a.dart::@class::C
      staticType: null
    element: package:test/a.dart::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: package:test/a.dart::@class::C::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@class::C::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_prefixed_topGetter_method() async {
    newFile('$testPackageLibPath/a.dart', r'''
A get foo => A();

class A {
  void bar(int a) {}
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

f() {
  prefix.foo.bar(0);
}
''');
    var node = result.findNode.receiverMethodInvocation('bar(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ImportPrefixedNameExpression
    importPrefix: ImportPrefixReference
      name: prefix
      period: .
      element: <testLibraryFragment>::@prefix::prefix
    name: foo
    resolution: GetterInvocationResolution
      element: package:test/a.dart::@getter::foo
      type: A
    staticType: A
  operator: .
  name: bar
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@class::A::@method::bar::@formalParameter::a
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@class::A::@method::bar
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/a.dart::@getter::foo
      staticType: A
    element: package:test/a.dart::@getter::foo
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: bar
    element: package:test/a.dart::@class::A::@method::bar
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: package:test/a.dart::@class::A::@method::bar::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_record_defined_extension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E on (int, String) {
  void foo(int a) {}
}

void f((int, String) r) {
  r.foo(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('r.foo(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: r
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::r
      type: (int, String)
    staticType: (int, String)
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@method::foo::@formalParameter::a
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: r
    element: <testLibrary>::@function::f::@formalParameter::r
    staticType: (int, String)
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@method::foo::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_recordQ_defined_extension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E on (int, String)? {
  void foo(int a) {}
}

void f((int, String)? r) {
  r.foo(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('r.foo(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: r
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::r
      type: (int, String)?
    staticType: (int, String)?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@method::foo::@formalParameter::a
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: r
    element: <testLibrary>::@function::f::@formalParameter::r
    staticType: (int, String)?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@extension::E::@method::foo::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_recordQ_notDefined_extension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E on (int, String) {
  void foo(int a) {}
}

void f((int, String)? r) {
  r.foo(0);
//  ^^^
// [diag.uncheckedMethodInvocationOfNullableValue] The method 'foo' can't be unconditionally invoked because the receiver can be 'null'.
}
''');

    var node = result.findNode.receiverMethodInvocation('r.foo(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: r
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::r
      type: (int, String)?
    staticType: (int, String)?
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: r
    element: <testLibrary>::@function::f::@formalParameter::r
    staticType: (int, String)?
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_hasReceiver_super_class_field() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int foo() => 0;
}

class B extends A {
  late final v = super.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('super.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_hasReceiver_super_class_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

class B extends A {
  void bar() {
    super.foo();
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('super.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_super_classAugmentation() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');
    var results = await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';

class A {
  void foo() {}
}

class B extends A {}
''',
      b: r'''
part of 'a.dart';

augment class B {
  void bar() {
    super.foo();
  }
}
''',
    });

    var result = results[b]!;

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: package:test/a.dart::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_super_classAugmentation_noDeclaration() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');
    var results = await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';

class A {
  void foo() {}
}
''',
      b: r'''
part of 'a.dart';

augment class B {
// [diag.augmentationWithoutDeclaration][column 1][length 7] The declaration being augmented doesn't exist.
  void bar() {
    super.foo(0);
//        ^^^
// [diag.undefinedSuperMemberReadNotFound] The member 'foo' isn't defined in a superclass of 'B'.
  }
}
''',
    });

    var result = results[b]!;

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_hasReceiver_super_getter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  double Function(int) get foo => throw Error();
}

class B extends A {
  void bar() {
    super.foo(0);
  }
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: SuperReference
      superKeyword: super
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: PropertyAccess
    target: SuperExpression
      superKeyword: super
      staticType: B
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_hasReceiver_super_getter_promoted() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int Function(int)? _f;
  A(this._f);
}

class B extends A {
  B(super.f);

  int? f() {
    if (super._f != null) {
      return super._f(0);
    }
    return null;
  }
}
''');

    var node = result.findNode.callInvocation('super._f(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: SuperReference
      superKeyword: super
    operator: .
    name: _f
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::_f
      type: int Function(int)
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: int Function(int)
    type: int
  staticType: int
V1: FunctionExpressionInvocation
  function: PropertyAccess
    target: SuperExpression
      superKeyword: super
      staticType: B
    operator: .
    propertyName: SimpleIdentifier
      token: _f
      element: <testLibrary>::@class::A::@getter::_f
      staticType: int Function(int)
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_hasReceiver_super_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo(int _) {}
}

class B extends A {
  void foo(int _) {
    super.foo(0);
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_super_method_abstract() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A {
  T m<T>(T value);
}

abstract class B extends A {
  int f() => super.m<int>(0);
//                 ^
// [diag.abstractSuperMemberReference] The method 'm' is always abstract in the supertype.
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: m
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@method::m::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::m
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: m
    element: <testLibrary>::@class::A::@method::m
    staticType: T Function<T>(T)
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@method::m::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_hasReceiver_super_method_covariantInInterface() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo(int x) {}
}

abstract class I {
  void foo(covariant num x);
}

class B extends A implements I {}

class C extends B {
  void foo(int x) {
    super.foo(0);
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::x
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::x
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_super_method_covariantInInterface_combined() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo(int x, Object? y) {}
}

abstract class I {
  void foo(covariant Object? x, dynamic y);
}

abstract class J {
  void foo(dynamic x, Object? y);
}

class B extends A implements I, J {}

class C extends B {
  void foo(Object? x, Object? y) {
    super.foo('', 0);
//            ^^
// [diag.argumentTypeNotAssignable] The argument type 'String' can't be assigned to the parameter type 'int'.
  }
}
''');

    var node = result.findNode.receiverMethodInvocation("foo('', 0);");
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      SimpleStringLiteral
        literal: ''
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::y
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int, Object?)
    type: void
  staticType: void
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int, Object?)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleStringLiteral
        literal: ''
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::y
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int, Object?)
  staticType: void
''');
  }

  test_hasReceiver_super_method_generic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  T m<U>(T value, U other) => value;
}

class B extends A<int> {
  int f() => super.m<String>(0, 's');
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: m
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: String
        element: dart:core::@class::String
        type: String
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: value@null
          substitution: {U: String}
        staticType: int
      SimpleStringLiteral
        literal: 's'
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: SubstitutedMethodElementImpl
      baseElement: <testLibrary>::@class::A::@method::m
      substitution: {T: int, U: U}
    invokeType: int Function(int, String)
    type: int
  staticType: int
  typeArgumentTypes
    String
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: m
    element: SubstitutedMethodElementImpl
      baseElement: <testLibrary>::@class::A::@method::m
      substitution: {T: int, U: U}
    staticType: int Function<U>(int, U)
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: String
        element: dart:core::@class::String
        type: String
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: value@null
          substitution: {U: String}
        staticType: int
      SimpleStringLiteral
        literal: 's'
    rightParenthesis: )
  staticInvokeType: int Function(int, String)
  staticType: int
  typeArgumentTypes
    String
''');
  }

  test_hasReceiver_super_method_instantiation_targetOfCall() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  T m<T>(T value) => value;
}

class B extends A {
  int f() => super.m<int>.call(0);
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: FunctionInstantiation
    operand: ReceiverPropertyExtraction
      receiver: SuperReference
        superKeyword: super
      operator: .
      name: m
      resolution: ExecutableTearOffResolution
        element: <testLibrary>::@class::A::@method::m
        type: T Function<T>(T)
      staticType: T Function<T>(T)
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    staticType: int Function(int)
    typeArgumentTypes
      int
  operator: .
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@method::m::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: int Function(int)
    invokeType: int Function(int)
    type: int
  staticType: int
V1: MethodInvocation
  target: FunctionReference
    function: PropertyAccess
      target: SuperExpression
        superKeyword: super
        staticType: B
      operator: .
      propertyName: SimpleIdentifier
        token: m
        element: <testLibrary>::@class::A::@method::m
        staticType: T Function<T>(T)
      staticType: T Function<T>(T)
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    staticType: int Function(int)
    typeArgumentTypes
      int
  operator: .
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@method::m::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_hasReceiver_super_mixin_field() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int foo() => 0;
}

mixin M on A {
  late final v = super.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('super.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: M
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_hasReceiver_super_mixin_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

mixin M on A {
  void bar() {
    super.foo();
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('super.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: M
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_topGetter_getter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  void Function() get m => () {};
}

C get c => C();

void f() {
  c.m();
}
''');

    var node = result.findNode.callInvocation('m()');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: UnqualifiedNameExpression
      name: c
      resolution: GetterInvocationResolution
        element: <testLibrary>::@getter::c
        type: C
      staticType: C
    operator: .
    name: m
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::m
      type: void Function()
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: void Function()
    type: void
  staticType: void
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: c
      element: <testLibrary>::@getter::c
      staticType: C
    period: .
    identifier: SimpleIdentifier
      token: m
      element: <testLibrary>::@class::C::@getter::m
      staticType: void Function()
    element: <testLibrary>::@class::C::@getter::m
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_topGetter_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  void m() {}
}

C get c => C();

void f() {
  c.m();
}
''');

    var node = result.findNode.receiverMethodInvocation('m();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::c
      type: C
    staticType: C
  operator: .
  name: m
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::m
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@getter::c
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: m
    element: <testLibrary>::@class::C::@method::m
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_hasReceiver_typeAlias_staticMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static void foo(int _) {}
}

typedef B = A;

void f() {
  B.foo(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: B
    element: <testLibrary>::@typeAlias::B
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_typeAlias_staticMethod_generic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  static void foo(int _) {}
}

typedef B<T> = A<T>;

void f() {
  B.foo(0);
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: B
    element: <testLibrary>::@typeAlias::B
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_hasReceiver_typeParameter_promotedToNonNullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
void f<T>(T? t) {
  if (t is int) {
    t.abs();
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('t.abs()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: t
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::t
      type: T & int
    staticType: T & int
  operator: .
  name: abs
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::int::@method::abs
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleIdentifier
    token: t
    element: <testLibrary>::@function::f::@formalParameter::t
    staticType: T & int
  operator: .
  methodName: SimpleIdentifier
    token: abs
    element: dart:core::@class::int::@method::abs
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_hasReceiver_typeParameter_promotedToOtherTypeParameter() async {
    var result = await resolveTestCodeWithDiagnostics('''
abstract class A {}

abstract class B extends A {
  void foo();
}

void f<T extends A, U extends B>(T a) {
  if (a is U) {
    a.foo();
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: T & U
    staticType: T & U
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::B::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: T & U
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::B::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_identifier_class_field() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final foo = 0;

  void f() {
    foo(0);
//  ^^^
// [diag.invocationOfNonFunctionExpression] The expression doesn't evaluate to a function, so it can't be invoked.
  }
}
''');

    var node = result.findNode.callInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: int
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_identifier_class_field_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  dynamic foo;

  void f() {
    foo(0);
  }
}
''');

    var node = result.findNode.callInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: dynamic
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_identifier_class_getter_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  dynamic get foo => null;

  void f() {
    foo(0);
  }
}
''');

    var node = result.findNode.callInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: dynamic
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_identifier_formalParameter_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(foo) {
  foo(0);
}
''');

    var node = result.findNode.callInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::foo
      type: dynamic
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::f::@formalParameter::foo
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_identifier_topLevelFunction_arguments_duplicateNamed() async {
    var result = await resolveTestCodeWithDiagnostics('''
final a = 0;

void foo({int? p}) {}

void f() {
  foo(p: 0, p: a);
//          ^
// [diag.duplicateNamedArgument] The argument for the named parameter 'p' was already specified.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: p
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::p
      NamedArgument
        name: p
        colon: :
        argumentExpression2: UnqualifiedNameExpression
          name: a
          resolution: GetterInvocationResolution
            element: <testLibrary>::@getter::a
            type: int
          staticType: int
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::p
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function({int? p})
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function({int? p})
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: p
        colon: :
        argumentExpression: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::p
      NamedArgument
        name: p
        colon: :
        argumentExpression: SimpleIdentifier
          token: a
          element: <testLibrary>::@getter::a
          staticType: int
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::p
    rightParenthesis: )
  staticInvokeType: void Function({int? p})
  staticType: void
''');
  }

  test_identifier_topLevelVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
final foo = 0;

void f() {
  foo(0);
//^^^
// [diag.invocationOfNonFunctionExpression] The expression doesn't evaluate to a function, so it can't be invoked.
}
''');

    var node = result.findNode.callInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: int
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_identifier_topLevelVariable_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
dynamic foo;

void f() {
  foo(0);
}
''');

    var node = result.findNode.callInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: dynamic
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_importPrefixedFunction_topLevelInitializer_secondResolution() async {
    newFile('$testPackageLibPath/a.dart', r'''
T id<T>(T value) => value;
''');
    var result = await resolveTestCode(r'''
import 'a.dart' as prefix;

var x = prefix.id(0);
''');
    var node = result.findNode.importPrefixedFunctionInvocation('id(0)');
    assertResolvedNodeText(node, r'''
ImportPrefixedFunctionInvocation
  importPrefix: ImportPrefixReference
    name: prefix
    period: .
    element: <testLibraryFragment>::@prefix::prefix
  name: id
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@function::id
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SimpleIdentifier
    token: prefix
    element: <testLibraryFragment>::@prefix::prefix
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: id
    element: package:test/a.dart::@function::id
    staticType: T Function<T>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@function::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_importPrefixedVariable_implicitCall_typeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  T call<T>(T value) => value;
}
final a = A();
''');
    var result = await resolveTestCode(r'''
import 'a.dart' as prefix;

void f() {
  prefix.a<int>(0);
}
''');
    var node = result.findNode.callInvocation('a<int>(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ImportPrefixedNameExpression
    importPrefix: ImportPrefixReference
      name: prefix
      period: .
      element: <testLibraryFragment>::@prefix::prefix
    name: a
    resolution: GetterInvocationResolution
      element: package:test/a.dart::@getter::a
      type: A
    staticType: A
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@method::call::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@class::A::@method::call
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: a
      element: package:test/a.dart::@getter::a
      staticType: A
    element: package:test/a.dart::@getter::a
    staticType: A
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@method::call::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: package:test/a.dart::@class::A::@method::call
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_inClass_inInstanceMethod_staticMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static void foo(int p) {}

  void f() {
    foo(0);
  }
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::p
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::p
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_inClass_inInstanceMethod_staticMethod_generic_contextTypeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  static E foo<E>(A<E> p) => throw 0;

  void f() {
    foo(this);
  }
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      ThisExpression
        thisKeyword: this
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@method::foo::@formalParameter::p
          substitution: {E: T}
        staticType: A<T>
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: T Function(A<T>)
    type: T
  staticType: T
  typeArgumentTypes
    T
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: E Function<E>(A<E>)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      ThisExpression
        thisKeyword: this
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@method::foo::@formalParameter::p
          substitution: {E: T}
        staticType: A<T>
    rightParenthesis: )
  staticInvokeType: T Function(A<T>)
  staticType: T
  typeArgumentTypes
    T
''');
  }

  test_inFunction_topLevelFunction() async {
    var result = await resolveTestCodeWithDiagnostics('''
void foo(int a) {}

void f() {
  foo(0);
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_inFunction_topLevelFunction_generic() async {
    var result = await resolveTestCodeWithDiagnostics('''
void foo<T>(T a) {}

void f() {
  foo(0);
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::a
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function(int)
    type: void
  staticType: void
  typeArgumentTypes
    int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function<T>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::a
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
  typeArgumentTypes
    int
''');
  }

  test_invalid_inDefaultValue_nullAware() async {
    var result = await resolveTestCodeWithDiagnostics('''
void f({a = b?.foo()}) {}
//          ^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'b'.
''');

    var node = result.findNode.receiverMethodInvocation('?.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: b
    resolution: InvalidNamedReadResolution
      recoveryElement: <null>
    staticType: InvalidType
  operator: ?.
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: b
    element: <null>
    staticType: InvalidType
  operator: ?.
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_invalid_inDefaultValue_nullAware2() async {
    var result = await resolveTestCodeWithDiagnostics('''
// %before-language-feature: remove-old-function-syntax
typedef void F({a = b?.foo()});
//                ^
// [diag.defaultValueInFunctionType] Parameters in a function type can't have default values.
//                  ^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'b'.
''');

    var node = result.findNode.receiverMethodInvocation('?.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: b
    resolution: InvalidNamedReadResolution
      recoveryElement: <null>
    staticType: InvalidType
  operator: ?.
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: b
    element: <null>
    staticType: InvalidType
  operator: ?.
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_invalid_inDefaultValue_nullAware_genericTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef F = void Function({Object? a = b?.foo()});
//                                   ^
// [diag.defaultValueInFunctionType] Parameters in a function type can't have default values.
//                                     ^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'b'.
''');

    var node = result.findNode.receiverMethodInvocation('?.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: b
    resolution: InvalidNamedReadResolution
      recoveryElement: <null>
    staticType: InvalidType
  operator: ?.
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: b
    element: <null>
    staticType: InvalidType
  operator: ?.
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_invalidConst_class_staticMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static int foo(int _) => 0;
}

const a = 0;
const b = A.foo(a);
//        ^^^^^^^^
// [diag.constEvalMethodInvocation] Methods can't be invoked in constant expressions.
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: a
        resolution: GetterInvocationResolution
          element: <testLibrary>::@getter::a
          type: int
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: int Function(int)
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: a
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        element: <testLibrary>::@getter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_invalidConst_expression_instanceMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const a = 0;
const b = 'abc'.codeUnitAt(a);
//        ^^^^^^^^^^^^^^^^^^^
// [diag.constEvalMethodInvocation] Methods can't be invoked in constant expressions.
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SimpleStringLiteral
    literal: 'abc'
  operator: .
  name: codeUnitAt
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: a
        resolution: GetterInvocationResolution
          element: <testLibrary>::@getter::a
          type: int
        correspondingParameter: dart:core::@class::String::@method::codeUnitAt::@formalParameter::index
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::String::@method::codeUnitAt
    invokeType: int Function(int)
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleStringLiteral
    literal: 'abc'
  operator: .
  methodName: SimpleIdentifier
    token: codeUnitAt
    element: dart:core::@class::String::@method::codeUnitAt
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: a
        correspondingParameter: dart:core::@class::String::@method::codeUnitAt::@formalParameter::index
        element: <testLibrary>::@getter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_localFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  double g(int a, String b) => throw 0;
  g(1, '2');
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: a@26
        staticType: int
      SimpleStringLiteral
        literal: '2'
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: g@20
    invokeType: double Function(int, String)
    type: double
  staticType: double
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: g@20
    staticType: double Function(int, String)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: a@26
        staticType: int
      SimpleStringLiteral
        literal: '2'
    rightParenthesis: )
  staticInvokeType: double Function(int, String)
  staticType: double
''');
  }

  test_localFunction_generic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  T g<T, U>(T a, U b) => throw 0;
  g(1, '2');
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: a@25
          substitution: {T: int, U: String}
        staticType: int
      SimpleStringLiteral
        literal: '2'
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: g@15
    invokeType: int Function(int, String)
    type: int
  staticType: int
  typeArgumentTypes
    int
    String
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: g@15
    staticType: T Function<T, U>(T, U)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: a@25
          substitution: {T: int, U: String}
        staticType: int
      SimpleStringLiteral
        literal: '2'
    rightParenthesis: )
  staticInvokeType: int Function(int, String)
  staticType: int
  typeArgumentTypes
    int
    String
''');
  }

  test_localFunction_generic_formalParameters_optionalPositional() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  T g<T>([T? a]) => throw 0;
  g(0);
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: a@24
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: g@15
    invokeType: int Function([int?])
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: g@15
    staticType: T Function<T>([T?])
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: a@24
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function([int?])
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_localFunction_generic_formalParameters_requiredNamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  T g<T>({required T a}) => throw 0;
  g(a: 0);
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: a
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: a@32
          substitution: {T: int}
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: g@15
    invokeType: int Function({required int a})
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: g@15
    staticType: T Function<T>({required T a})
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: a
        colon: :
        argumentExpression: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: a@32
          substitution: {T: int}
    rightParenthesis: )
  staticInvokeType: int Function({required int a})
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_namedArgument() async {
    var result = await resolveTestCodeWithDiagnostics('''
void foo({int? a, bool? b}) {}

main() {
  foo(b: false, a: 0);
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(b:');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      NamedArgument
        name: b
        colon: :
        argumentExpression2: BooleanLiteral
          literal: false
          staticType: bool
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::b
      NamedArgument
        name: a
        colon: :
        argumentExpression2: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function({int? a, bool? b})
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function({int? a, bool? b})
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      NamedArgument
        name: b
        colon: :
        argumentExpression: BooleanLiteral
          literal: false
          staticType: bool
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::b
      NamedArgument
        name: a
        colon: :
        argumentExpression: IntegerLiteral
          literal: 0
          staticType: int
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
    rightParenthesis: )
  staticInvokeType: void Function({int? a, bool? b})
  staticType: void
''');
  }

  test_namedArgument_anywhere() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}
class B {}
class C {}
class D {}

void foo(A a, B b, {C? c, D? d}) {}

T g1<T>() => throw 0;
T g2<T>() => throw 0;
T g3<T>() => throw 0;
T g4<T>() => throw 0;

void f() {
  foo(g1(), c: g3(), g2(), d: g4());
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(g');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedFunctionInvocation
        name: g1
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::g1
          invokeType: A Function()
          type: A
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
        staticType: A
        typeArgumentTypes
          A
      NamedArgument
        name: c
        colon: :
        argumentExpression2: UnqualifiedFunctionInvocation
          name: g3
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          resolution: ExecutableInvocationResolution
            element: <testLibrary>::@function::g3
            invokeType: C? Function()
            type: C?
          staticType: C?
          typeArgumentTypes
            C?
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::c
      UnqualifiedFunctionInvocation
        name: g2
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::g2
          invokeType: B Function()
          type: B
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::b
        staticType: B
        typeArgumentTypes
          B
      NamedArgument
        name: d
        colon: :
        argumentExpression2: UnqualifiedFunctionInvocation
          name: g4
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          resolution: ExecutableInvocationResolution
            element: <testLibrary>::@function::g4
            invokeType: D? Function()
            type: D?
          staticType: D?
          typeArgumentTypes
            D?
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::d
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function(A, B, {C? c, D? d})
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function(A, B, {C? c, D? d})
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      MethodInvocation
        methodName: SimpleIdentifier
          token: g1
          element: <testLibrary>::@function::g1
          staticType: T Function<T>()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
        staticInvokeType: A Function()
        staticType: A
        typeArgumentTypes
          A
      NamedArgument
        name: c
        colon: :
        argumentExpression: MethodInvocation
          methodName: SimpleIdentifier
            token: g3
            element: <testLibrary>::@function::g3
            staticType: T Function<T>()
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          staticInvokeType: C? Function()
          staticType: C?
          typeArgumentTypes
            C?
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::c
      MethodInvocation
        methodName: SimpleIdentifier
          token: g2
          element: <testLibrary>::@function::g2
          staticType: T Function<T>()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::b
        staticInvokeType: B Function()
        staticType: B
        typeArgumentTypes
          B
      NamedArgument
        name: d
        colon: :
        argumentExpression: MethodInvocation
          methodName: SimpleIdentifier
            token: g4
            element: <testLibrary>::@function::g4
            staticType: T Function<T>()
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          staticInvokeType: D? Function()
          staticType: D?
          typeArgumentTypes
            D?
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::d
    rightParenthesis: )
  staticInvokeType: void Function(A, B, {C? c, D? d})
  staticType: void
''');
  }

  test_noReceiver_call_extension_on_FunctionType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E on int Function() {
  void f() {
    call();
  }
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('call()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: int Function()
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_noReceiver_call_extension_on_FunctionType_bounded() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E<T extends int Function()> on T {
  void f() {
    call();
  }
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('call()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: int Function()
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_noReceiver_getter_superClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  double Function(int) get foo => throw Error();
}

class B extends A {
  void bar() {
    foo(0);
  }
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_noReceiver_getter_thisClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  double Function(int) get foo => throw Error();

  void bar() {
    foo(0);
  }
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::C::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::C::@getter::foo
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_noReceiver_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as math;

main() {
  math();
//^^^^
// [diag.prefixIdentifierNotFollowedByDot] The name 'math' refers to an import prefix, so it must be followed by '.'.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('math()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: math
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <testLibraryFragment>::@prefix::math
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: math
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_noReceiver_localFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  void foo(int _) {}

  foo(0);
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: _@24
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: foo@16
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: foo@16
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: _@24
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_noReceiver_localVariable_call() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  void call(int _) {}
}

void f(C c) {
  c(0);
}
''');

    var node = result.findNode.callInvocation('c(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::call::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::call
    invokeType: void Function(int)
    type: void
  staticType: void
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::call::@formalParameter::_
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::C::@method::call
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_noReceiver_localVariable_promoted() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
main() {
  var foo;
  if (foo is void Function(int)) {
    foo(0);
  }
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: foo@15
      type: void Function(int)
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: void Function(int)
    type: void
  staticType: void
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: foo@15
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_noReceiver_method_superClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo(int _) {}
}

class B extends A {
  void bar() {
    foo(0);
  }
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_noReceiver_method_thisClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  void foo(int _) {}

  void bar() {
    foo(0);
  }
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::C::@method::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::C::@method::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_noReceiver_parameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(void Function(int) foo) {
  foo(0);
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::foo
      type: void Function(int)
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: void Function(int)
    type: void
  staticType: void
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::f::@formalParameter::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_noReceiver_parameter_call_nullAware() async {
    var result = await resolveTestCodeWithDiagnostics('''
double Function(int)? foo;

main() {
  foo?.call(1);
}
    ''');

    var node = result.findNode.receiverMethodInvocation('call(1)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: double Function(int)?
    staticType: double Function(int)?
  operator: ?.
  name: call
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 1
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionCallInvocationResolution
    functionType: double Function(int)
    invokeType: double Function(int)
    type: double
  staticType: double?
V1: MethodInvocation
  target: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: double Function(int)?
  operator: ?.
  methodName: SimpleIdentifier
    token: call
    element: <null>
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 1
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  staticInvokeType: double Function(int)
  staticType: double?
''');
  }

  test_noReceiver_parameter_functionTyped_typedef() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef F = void Function();

void f(F a) {
  a();
}
''');

    var node = result.findNode.callInvocation('a();');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: void Function()
        alias: <testLibrary>::@typeAlias::F
    staticType: void Function()
      alias: <testLibrary>::@typeAlias::F
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: void Function()
      alias: <testLibrary>::@typeAlias::F
    type: void
  staticType: void
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: void Function()
      alias: <testLibrary>::@typeAlias::F
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: void Function()
    alias: <testLibrary>::@typeAlias::F
  staticType: void
''');
  }

  test_noReceiver_recordField() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E on (int Function(String),) {
  int f() => $1('x');
}
''');
    var node = result.findNode.singleCallInvocation;
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: $1
    resolution: RecordFieldReadResolution
      type: int Function(String)
    staticType: int Function(String)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      SimpleStringLiteral
        literal: 'x'
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: int Function(String)
    type: int
  staticType: int
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: $1
    element: <null>
    staticType: int Function(String)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleStringLiteral
        literal: 'x'
    rightParenthesis: )
  element: <null>
  staticInvokeType: int Function(String)
  staticType: int
''');
  }

  test_noReceiver_topFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo(int _) {}

main() {
  foo(0);
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::_
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_noReceiver_topFunction_unresolvedReturnType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
Unresolved foo() => throw 0;
// [diag.undefinedClass][column 1][length 10] Undefined class 'Unresolved'.

void f() {
  foo();
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: InvalidType Function()
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: InvalidType Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType Function()
  staticType: InvalidType
''');
  }

  test_noReceiver_topGetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
double Function(int) get foo => throw Error();

main() {
  foo(0);
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: double Function(int)
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: double Function(int)
    type: double
  staticType: double
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: double Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: double Function(int)
  staticType: double
''');
  }

  test_noReceiver_topVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void Function(int) foo = throw Error();

main() {
  foo(0);
}
''');

    var node = result.findNode.callInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: void Function(int)
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: void Function(int)
    type: void
  staticType: void
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_nullShorting_cascade_firstMethodInvocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int foo() => 0;
  int bar() => 0;
}

void f(A? a) {
  a?..foo()..bar();
}
''');

    var node = result.findNode.cascade('a?..');
    assertResolvedNodeText(node, r'''
CascadeExpression
  target2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  target(v1): SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  sections
    CascadeSection
      operator: ?..
      body: CascadeMethodInvocation
        name: foo
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@class::A::@method::foo
          invokeType: int Function()
          type: int
        staticType: int
    CascadeSection
      operator: ..
      body: CascadeMethodInvocation
        name: bar
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@class::A::@method::bar
          invokeType: int Function()
          type: int
        staticType: int
  cascadeSections
    MethodInvocation
      operator: ?..
      methodName: SimpleIdentifier
        token: foo
        element: <testLibrary>::@class::A::@method::foo
        staticType: int Function()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: int Function()
      staticType: int
    MethodInvocation
      operator: ..
      methodName: SimpleIdentifier
        token: bar
        element: <testLibrary>::@class::A::@method::bar
        staticType: int Function()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: int Function()
      staticType: int
  staticType: A?
''');
  }

  test_nullShorting_cascade_firstPropertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int get foo => 0;
  int bar() => 0;
}

void f(A? a) {
  a?..foo..bar();
}
''');

    var node = result.findNode.cascade('a?..');
    assertResolvedNodeText(node, r'''
CascadeExpression
  target2: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  target(v1): SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  sections
    CascadeSection
      operator: ?..
      body: CascadePropertyExtraction
        name: foo
        resolution: GetterInvocationResolution
          element: <testLibrary>::@class::A::@getter::foo
          type: int
        staticType: int
    CascadeSection
      operator: ..
      body: CascadeMethodInvocation
        name: bar
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@class::A::@method::bar
          invokeType: int Function()
          type: int
        staticType: int
  cascadeSections
    PropertyAccess
      operator: ?..
      propertyName: SimpleIdentifier
        token: foo
        element: <testLibrary>::@class::A::@getter::foo
        staticType: int
      staticType: int
    MethodInvocation
      operator: ..
      methodName: SimpleIdentifier
        token: bar
        element: <testLibrary>::@class::A::@method::bar
        staticType: int Function()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: int Function()
      staticType: int
  staticType: A?
''');
  }

  test_nullShorting_cascade_nullAwareInside() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int? foo() => 0;
}

main() {
  A a = A()..foo()?.abs();
  a;
}
''');

    var node = result.findNode.cascade('A()..');
    assertResolvedNodeText(node, r'''
CascadeExpression
  target2: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: A
  target(v1): InstanceCreationExpression
    constructorName: ConstructorName
      type: NamedType
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: A
  sections
    CascadeSection
      operator: ..
      body: ReceiverMethodInvocation
        receiver: CascadeMethodInvocation
          name: foo
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          resolution: ExecutableInvocationResolution
            element: <testLibrary>::@class::A::@method::foo
            invokeType: int? Function()
            type: int?
          staticType: int?
        operator: ?.
        name: abs
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: dart:core::@class::int::@method::abs
          invokeType: int Function()
          type: int
        staticType: int?
  cascadeSections
    MethodInvocation
      target: MethodInvocation
        operator: ..
        methodName: SimpleIdentifier
          token: foo
          element: <testLibrary>::@class::A::@method::foo
          staticType: int? Function()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        staticInvokeType: int? Function()
        staticType: int?
      operator: ?.
      methodName: SimpleIdentifier
        token: abs
        element: dart:core::@class::int::@method::abs
        staticType: int Function()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: int Function()
      staticType: int?
  staticType: A
''');
  }

  test_objectMethodOnDynamic_argumentsDontMatch() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(a, int b) {
  a.toString(b);
}
''');

    var node = result.findNode.receiverMethodInvocation('toString(b)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: dynamic
    staticType: dynamic
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: DynamicInvocationResolution
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: dynamic
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: <null>
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_objectMethodOnDynamic_argumentsMatch() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(a) {
  a.toString();
}
''');

    var node = result.findNode.receiverMethodInvocation('toString()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: dynamic
    staticType: dynamic
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: dynamic
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_objectMethodOnFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {}

main() {
  f.toString();
}
''');

    var node = result.findNode.receiverMethodInvocation('toString();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: f
    resolution: ExecutableTearOffResolution
      element: <testLibrary>::@function::f
      type: void Function()
    staticType: void Function()
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::f
    staticType: void Function()
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_parameterMember_source() async {
    // See https://github.com/dart-lang/sdk/issues/50660
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo<T>({int? a}) {}

void f() {
  foo(a: 0);
}
''');

    // See https://github.com/dart-lang/sdk/issues/54669 for why we check for
    // isNotNull despite #50660 suggesting the source would be null.
    var element = result.findNode.namedArgument('a:').correspondingParameter!;
    var libraryFragment2 = element.firstFragment.libraryFragment!;
    expect(libraryFragment2.source, isNotNull);
  }

  test_receiverMethod_callResult_importPrefixed_generic() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  T m<U>(U value) => throw 0;
}

A<T> make<T>() => A<T>();
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.make<int>().m<String>('value');
}
''');

    var node = result.findNode.receiverMethodInvocation("m<String>('value')");
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ImportPrefixedFunctionInvocation
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: make
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    resolution: ExecutableInvocationResolution
      element: package:test/a.dart::@function::make
      invokeType: A<int> Function()
      type: A<int>
    staticType: A<int>
    typeArgumentTypes
      int
  operator: .
  name: m
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: String
        element: dart:core::@class::String
        type: String
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      SimpleStringLiteral
        literal: 'value'
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: SubstitutedMethodElementImpl
      baseElement: package:test/a.dart::@class::A::@method::m
      substitution: {T: int, U: U}
    invokeType: int Function(String)
    type: int
  staticType: int
  typeArgumentTypes
    String
V1: MethodInvocation
  target: MethodInvocation
    target: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    operator: .
    methodName: SimpleIdentifier
      token: make
      element: package:test/a.dart::@function::make
      staticType: A<T> Function<T>()
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticInvokeType: A<int> Function()
    staticType: A<int>
    typeArgumentTypes
      int
  operator: .
  methodName: SimpleIdentifier
    token: m
    element: SubstitutedMethodElementImpl
      baseElement: package:test/a.dart::@class::A::@method::m
      substitution: {T: int, U: U}
    staticType: int Function<U>(U)
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: String
        element: dart:core::@class::String
        type: String
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleStringLiteral
        literal: 'value'
    rightParenthesis: )
  staticInvokeType: int Function(String)
  staticType: int
  typeArgumentTypes
    String
''');
  }

  test_receiverMethod_callResult_importPrefixed_getter() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  int m() => 0;
}

A Function() get make => () => A();
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.make().m();
}
''');

    var node = result.findNode.receiverMethodInvocation('m();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: CallInvocation
    receiver: ImportPrefixedNameExpression
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: make
      resolution: GetterInvocationResolution
        element: package:test/a.dart::@getter::make
        type: A Function()
      staticType: A Function()
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    resolution: FunctionTypeInvocationResolution
      invokeType: A Function()
      type: A
    staticType: A
  operator: .
  name: m
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@class::A::@method::m
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: FunctionExpressionInvocation
    function: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: make
        element: package:test/a.dart::@getter::make
        staticType: A Function()
      element: package:test/a.dart::@getter::make
      staticType: A Function()
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    element: <null>
    staticInvokeType: A Function()
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: m
    element: package:test/a.dart::@class::A::@method::m
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_receiverMethod_callResult_nullShorting_callableGetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A make() => this;
  int Function(int) get callback => (value) => value;
}

void f(A? a) {
  a?.make().callback(0);
}
''');

    var node = result.findNode.callInvocation('callback(0)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: ReceiverMethodInvocation
      receiver: UnqualifiedNameExpression
        name: a
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::a
          type: A?
        staticType: A?
      operator: ?.
      name: make
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      resolution: ExecutableInvocationResolution
        element: <testLibrary>::@class::A::@method::make
        invokeType: A Function()
        type: A
      staticType: A
    operator: .
    name: callback
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::callback
      type: int Function(int)
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: int Function(int)
    type: int
  staticType: int?
V1: FunctionExpressionInvocation
  function: PropertyAccess
    target: MethodInvocation
      target: SimpleIdentifier
        token: a
        element: <testLibrary>::@function::f::@formalParameter::a
        staticType: A?
      operator: ?.
      methodName: SimpleIdentifier
        token: make
        element: <testLibrary>::@class::A::@method::make
        staticType: A Function()
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticInvokeType: A Function()
      staticType: A
    operator: .
    propertyName: SimpleIdentifier
      token: callback
      element: <testLibrary>::@class::A::@getter::callback
      staticType: int Function(int)
    staticType: int Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null-name>@null
        staticType: int
    rightParenthesis: )
  element: <null>
  staticInvokeType: int Function(int)
  staticType: int?
''');
  }

  test_receiverMethod_callResult_topLevelInitializer_secondResolution() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A get next => this;
  A m() => this;
  int n() => 0;
}

A make() => A();
var value = make().next.m().n();
''');

    var node = result.findNode.receiverMethodInvocation('n();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ReceiverMethodInvocation
    receiver: ReceiverPropertyExtraction
      receiver: UnqualifiedFunctionInvocation
        name: make
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        resolution: ExecutableInvocationResolution
          element: <testLibrary>::@function::make
          invokeType: A Function()
          type: A
        staticType: A
      operator: .
      name: next
      resolution: GetterInvocationResolution
        element: <testLibrary>::@class::A::@getter::next
        type: A
      staticType: A
    operator: .
    name: m
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    resolution: ExecutableInvocationResolution
      element: <testLibrary>::@class::A::@method::m
      invokeType: A Function()
      type: A
    staticType: A
  operator: .
  name: n
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::A::@method::n
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: MethodInvocation
    target: PropertyAccess
      target: MethodInvocation
        methodName: SimpleIdentifier
          token: make
          element: <testLibrary>::@function::make
          staticType: A Function()
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        staticInvokeType: A Function()
        staticType: A
      operator: .
      propertyName: SimpleIdentifier
        token: next
        element: <testLibrary>::@class::A::@getter::next
        staticType: A
      staticType: A
    operator: .
    methodName: SimpleIdentifier
      token: m
      element: <testLibrary>::@class::A::@method::m
      staticType: A Function()
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticInvokeType: A Function()
    staticType: A
  operator: .
  methodName: SimpleIdentifier
    token: n
    element: <testLibrary>::@class::A::@method::n
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_receiverMethod_implicitCallReference() async {
    var result = await resolveTestCode(r'''
class C {
  void call() {}
}

class C2 {
  C something() => C();
}

void f(void Function() callback) {}

void g() {
  f(C2().something());
}
''');

    var node = result.findNode.singleImplicitCallTearOff;
    assertResolvedNodeText(node, r'''
ImplicitCallTearOff
  operand: ReceiverMethodInvocation
    receiver: TypeQualifiedConstructorInvocation
      constructorReference: ConstructorReference2
        qualifier: ConstructorQualifier
          name: C2
          element: <testLibrary>::@class::C2
          type: C2
        element: <testLibrary>::@class::C2::@constructor::new
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticType: C2
    operator: .
    name: something
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    resolution: ExecutableInvocationResolution
      element: <testLibrary>::@class::C2::@method::something
      invokeType: C Function()
      type: C
    staticType: C
  correspondingParameter: <testLibrary>::@function::f::@formalParameter::callback
  element: <testLibrary>::@class::C::@method::call
  staticType: void Function()
V1: ImplicitCallReference
  expression: MethodInvocation
    target: InstanceCreationExpression
      constructorName: ConstructorName
        type: NamedType
          name: C2
          element: <testLibrary>::@class::C2
          type: C2
        element: <testLibrary>::@class::C2::@constructor::new
      argumentList: ArgumentList
        leftParenthesis: (
        rightParenthesis: )
      staticType: C2
    operator: .
    methodName: SimpleIdentifier
      token: something
      element: <testLibrary>::@class::C2::@method::something
      staticType: C Function()
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticInvokeType: C Function()
    staticType: C
  correspondingParameter: <testLibrary>::@function::f::@formalParameter::callback
  element: <testLibrary>::@class::C::@method::call
  staticType: void Function()
''');
  }

  test_receiverMethod_name_nullAware_null() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Null a) {
  a?.foo();
//   ^^^^^
// [diag.deadCode] Dead code.
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: Null
    staticType: Null
  operator: ?.
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: <null>
  staticType: InvalidType
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: Null
  operator: ?.
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_receiverMethod_name_topLevelInitializer_secondResolution() async {
    var result = await resolveTestCode(r'''
class C {
  T id<T>(T value) => value;
}

var receiver = C();
var x = receiver.id(0);
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: receiver
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::receiver
      type: C
    staticType: C
  operator: .
  name: id
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::C::@method::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::id
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  target: SimpleIdentifier
    token: receiver
    element: <testLibrary>::@getter::receiver
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: id
    element: <testLibrary>::@class::C::@method::id
    staticType: T Function<T>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::C::@method::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_receiverMethod_parenthesizedExpression_dynamicTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef A = dynamic;

void f() {
  (A).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: A
        element: <testLibrary>::@typeAlias::A
        type: dynamic
          alias: <testLibrary>::@typeAlias::A
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: A
        element: <testLibrary>::@typeAlias::A
        type: dynamic
          alias: <testLibrary>::@typeAlias::A
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_dynamicTypeAlias_instantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef A<T> = dynamic;

void f() {
  (A<int>).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: A
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::A
        type: dynamic
          alias: <testLibrary>::@typeAlias::A
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: A
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::A
        type: dynamic
          alias: <testLibrary>::@typeAlias::A
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_functionTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef F = void Function();

void f() {
  (F).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: F
        element: <testLibrary>::@typeAlias::F
        type: void Function()
          alias: <testLibrary>::@typeAlias::F
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: F
        element: <testLibrary>::@typeAlias::F
        type: void Function()
          alias: <testLibrary>::@typeAlias::F
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_functionTypeAlias_instantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef F<T> = void Function(T);

void f() {
  (F<int>).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: F
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::F
        type: void Function(int)
          alias: <testLibrary>::@typeAlias::F
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: F
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::F
        type: void Function(int)
          alias: <testLibrary>::@typeAlias::F
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_neverAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef N = Never;

N get never => throw 0;

void f() {
  (never).foo();
//^^^^^^^
// [diag.receiverOfTypeNever] The receiver is of type 'Never', and will never complete with a value.
//           ^^^
// [diag.deadCode] Dead code.
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: UnqualifiedNameExpression
      name: never
      resolution: GetterInvocationResolution
        element: <testLibrary>::@getter::never
        type: Never
          alias: <testLibrary>::@typeAlias::N
      staticType: Never
        alias: <testLibrary>::@typeAlias::N
    rightParenthesis: )
    staticType: Never
      alias: <testLibrary>::@typeAlias::N
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: <null>
  staticType: Never
    alias: <testLibrary>::@typeAlias::N
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: SimpleIdentifier
      token: never
      element: <testLibrary>::@getter::never
      staticType: Never
        alias: <testLibrary>::@typeAlias::N
    rightParenthesis: )
    staticType: Never
      alias: <testLibrary>::@typeAlias::N
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: Never
    alias: <testLibrary>::@typeAlias::N
''');
  }

  test_receiverMethod_parenthesizedExpression_neverTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef A = Never;

void f() {
  (A).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: A
        element: <testLibrary>::@typeAlias::A
        type: Never
          alias: <testLibrary>::@typeAlias::A
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: A
        element: <testLibrary>::@typeAlias::A
        type: Never
          alias: <testLibrary>::@typeAlias::A
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_neverTypeAlias_instantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef A<T> = Never;

void f() {
  (A<int>).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: A
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::A
        type: Never
          alias: <testLibrary>::@typeAlias::A
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: A
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::A
        type: Never
          alias: <testLibrary>::@typeAlias::A
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_nullAware_null() async {
    var result = await resolveTestCode(r'''
void f(Null a) {
  (a)?.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: UnqualifiedNameExpression
      name: a
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::a
        type: Null
      staticType: Null
    rightParenthesis: )
    staticType: Null
  operator: ?.
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: <null>
  staticType: InvalidType
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: SimpleIdentifier
      token: a
      element: <testLibrary>::@function::f::@formalParameter::a
      staticType: Null
    rightParenthesis: )
    staticType: Null
  operator: ?.
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_receiverMethod_parenthesizedExpression_recordTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef R = (int,);

void f() {
  (R).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: R
        element: <testLibrary>::@typeAlias::R
        type: (int,)
          alias: <testLibrary>::@typeAlias::R
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: R
        element: <testLibrary>::@typeAlias::R
        type: (int,)
          alias: <testLibrary>::@typeAlias::R
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_recordTypeAlias_instantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef R<T> = (T,);

void f() {
  (R<int>).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: R
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::R
        type: (int,)
          alias: <testLibrary>::@typeAlias::R
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: R
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::R
        type: (int,)
          alias: <testLibrary>::@typeAlias::R
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_voidTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef A = void;

void f() {
  (A).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: A
        element: <testLibrary>::@typeAlias::A
        type: void
          alias: <testLibrary>::@typeAlias::A
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: A
        element: <testLibrary>::@typeAlias::A
        type: void
          alias: <testLibrary>::@typeAlias::A
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_parenthesizedExpression_voidTypeAlias_instantiated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef A<T> = void;

void f() {
  (A<int>).toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ParenthesizedExpression
    leftParenthesis: (
    expression2: TypeLiteral
      type: NamedType
        name: A
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::A
        type: void
          alias: <testLibrary>::@typeAlias::A
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: ParenthesizedExpression
    leftParenthesis: (
    expression: TypeLiteral
      type: NamedType
        name: A
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::A
        type: void
          alias: <testLibrary>::@typeAlias::A
            typeArguments
              int
      staticType: Type
    rightParenthesis: )
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_receiverMethod_static_importPrefix_topLevelInitializer_secondResolution() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static T id<T>(T value) => value;
}
''');

    var result = await resolveTestCode(r'''
import 'a.dart' as p;

var x = p.C.id<int>(0);
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: C
    element: package:test/a.dart::@class::C
  operator: .
  name: id
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::C::@method::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/a.dart::@class::C::@method::id
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  target: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: C
      element: package:test/a.dart::@class::C
      staticType: null
    element: package:test/a.dart::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: id
    element: package:test/a.dart::@class::C::@method::id
    staticType: T Function<T>(T)
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::C::@method::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_receiverMethod_topLevelInitializer_secondResolution() async {
    var result = await resolveTestCode(r'''
class C {
  T id<T>(T value) => value;
}

var x = C().id(0);
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: C
        element: <testLibrary>::@class::C
        type: C
      element: <testLibrary>::@class::C::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: C
  operator: .
  name: id
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::C::@method::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::id
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  target: InstanceCreationExpression
    constructorName: ConstructorName
      type: NamedType
        name: C
        element: <testLibrary>::@class::C
        type: C
      element: <testLibrary>::@class::C::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: id
    element: <testLibrary>::@class::C::@method::id
    staticType: T Function<T>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::C::@method::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_receiverMethod_typeParameter_typeLiteral() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f<T>() {
  T.toString();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: TypeLiteral
    type: NamedType
      name: T
      element: #E0 T
      type: T
    staticType: Type
  operator: .
  name: toString
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::Object::@method::toString
    invokeType: String Function()
    type: String
  staticType: String
V1: MethodInvocation
  target: TypeLiteral
    type: NamedType
      name: T
      element: #E0 T
      type: T
    staticType: Type
  operator: .
  methodName: SimpleIdentifier
    token: toString
    element: dart:core::@class::Object::@method::toString
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_remainder_int_context_cascaded() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(int a) {
  h(a..remainder(f()));
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('f()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: f
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::f
    invokeType: num Function()
    type: num
  correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
  staticType: num
  typeArgumentTypes
    num
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::f
    staticType: T Function<T>()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
  staticInvokeType: num Function()
  staticType: num
  typeArgumentTypes
    num
''');
  }

  test_remainder_int_context_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(int a) {
  h(a.remainder(f()));
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('f()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: f
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::f
    invokeType: int Function()
    type: int
  correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::f
    staticType: T Function<T>()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
  staticInvokeType: int Function()
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_remainder_int_context_int_target_rewritten() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(int Function() a) {
  h(a().remainder(f()));
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('f()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: f
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::f
    invokeType: int Function()
    type: int
  correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::f
    staticType: T Function<T>()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
  staticInvokeType: int Function()
  staticType: int
  typeArgumentTypes
    int
''');
  }

  test_remainder_int_context_int_via_extension_explicit() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  String remainder(num x) => '';
}
T f<T>() => throw Error();
g(int a) {
  h(E(a).remainder(f()));
//  ^^^^^^^^^^^^^^^^^^^
// [diag.argumentTypeNotAssignable] The argument type 'String' can't be assigned to the parameter type 'int'.
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('f()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: f
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::f
    invokeType: num Function()
    type: num
  correspondingParameter: <testLibrary>::@extension::E::@method::remainder::@formalParameter::x
  staticType: num
  typeArgumentTypes
    num
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::f
    staticType: T Function<T>()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  correspondingParameter: <testLibrary>::@extension::E::@method::remainder::@formalParameter::x
  staticInvokeType: num Function()
  staticType: num
  typeArgumentTypes
    num
''');
  }

  test_remainder_int_context_none() async {
    var result = await resolveTestCodeWithDiagnostics('''
T f<T>() => throw Error();
g(int a) {
  a.remainder(f());
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('f()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: f
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::f
    invokeType: num Function()
    type: num
  correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
  staticType: num
  typeArgumentTypes
    num
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::f
    staticType: T Function<T>()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
  staticInvokeType: num Function()
  staticType: num
  typeArgumentTypes
    num
''');
  }

  test_remainder_int_double() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, double b) {
  a.remainder(b);
}
''');

    var node = result.findNode.receiverMethodInvocation('remainder');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: remainder
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: double
        correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
        staticType: double
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::remainder
    invokeType: num Function(num)
    type: double
  staticType: double
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: remainder
    element: dart:core::@class::num::@method::remainder
    staticType: num Function(num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: double
    rightParenthesis: )
  staticInvokeType: num Function(num)
  staticType: double
''');
  }

  test_remainder_int_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int a, int b) {
  a.remainder(b);
}
''');

    var node = result.findNode.receiverMethodInvocation('remainder');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int
    staticType: int
  operator: .
  name: remainder
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::remainder
    invokeType: num Function(num)
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: remainder
    element: dart:core::@class::num::@method::remainder
    staticType: num Function(num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num)
  staticType: int
''');
  }

  test_remainder_int_int_target_rewritten() async {
    var result = await resolveTestCodeWithDiagnostics('''
f(int Function() a, int b) {
  a().remainder(b);
}
''');

    var node = result.findNode.receiverMethodInvocation('remainder');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: CallInvocation
    receiver: UnqualifiedNameExpression
      name: a
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::a
        type: int Function()
      staticType: int Function()
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    resolution: FunctionTypeInvocationResolution
      invokeType: int Function()
      type: int
    staticType: int
  operator: .
  name: remainder
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: b
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::b
          type: int
        correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: dart:core::@class::num::@method::remainder
    invokeType: num Function(num)
    type: int
  staticType: int
V1: MethodInvocation
  target: FunctionExpressionInvocation
    function: SimpleIdentifier
      token: a
      element: <testLibrary>::@function::f::@formalParameter::a
      staticType: int Function()
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    element: <null>
    staticInvokeType: int Function()
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: remainder
    element: dart:core::@class::num::@method::remainder
    staticType: num Function(num)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: b
        correspondingParameter: dart:core::@class::num::@method::remainder::@formalParameter::other
        element: <testLibrary>::@function::f::@formalParameter::b
        staticType: int
    rightParenthesis: )
  staticInvokeType: num Function(num)
  staticType: int
''');
  }

  test_remainder_other_context_int_via_extension_explicit() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}
extension E on A {
  String remainder(num x) => '';
}
T f<T>() => throw Error();
g(A a) {
  h(E(a).remainder(f()));
//  ^^^^^^^^^^^^^^^^^^^
// [diag.argumentTypeNotAssignable] The argument type 'String' can't be assigned to the parameter type 'int'.
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('f()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: f
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::f
    invokeType: num Function()
    type: num
  correspondingParameter: <testLibrary>::@extension::E::@method::remainder::@formalParameter::x
  staticType: num
  typeArgumentTypes
    num
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::f
    staticType: T Function<T>()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  correspondingParameter: <testLibrary>::@extension::E::@method::remainder::@formalParameter::x
  staticInvokeType: num Function()
  staticType: num
  typeArgumentTypes
    num
''');
  }

  test_remainder_other_context_int_via_extension_implicit() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}
extension E on A {
  String remainder(num x) => '';
}
T f<T>() => throw Error();
g(A a) {
  h(a.remainder(f()));
//  ^^^^^^^^^^^^^^^^
// [diag.argumentTypeNotAssignable] The argument type 'String' can't be assigned to the parameter type 'int'.
}
h(int x) {}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('f()');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: f
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::f
    invokeType: num Function()
    type: num
  correspondingParameter: <testLibrary>::@extension::E::@method::remainder::@formalParameter::x
  staticType: num
  typeArgumentTypes
    num
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::f
    staticType: T Function<T>()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  correspondingParameter: <testLibrary>::@extension::E::@method::remainder::@formalParameter::x
  staticInvokeType: num Function()
  staticType: num
  typeArgumentTypes
    num
''');
  }

  test_rewrite_nullShorting() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(this.content);
  final String Function() content;
}

class B {
  const B(this.a);
  final A a;
}

void main() {
  (null as B?)?.a.content();
}
''');
    var node = result.findNode.callInvocation('content()');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: ReceiverPropertyExtraction
      receiver: ParenthesizedExpression
        leftParenthesis: (
        expression2: AsExpression
          expression2: NullLiteral
            literal: null
            staticType: Null
          asOperator: as
          type: NamedType
            name: B
            question: ?
            element: <testLibrary>::@class::B
            type: B?
          staticType: B?
        rightParenthesis: )
        staticType: B?
      operator: ?.
      name: a
      resolution: GetterInvocationResolution
        element: <testLibrary>::@class::B::@getter::a
        type: A
      staticType: A
    operator: .
    name: content
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::content
      type: String Function()
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: String Function()
    type: String
  staticType: String?
V1: FunctionExpressionInvocation
  function: PropertyAccess
    target: PropertyAccess
      target: ParenthesizedExpression
        leftParenthesis: (
        expression: AsExpression
          expression: NullLiteral
            literal: null
            staticType: Null
          asOperator: as
          type: NamedType
            name: B
            question: ?
            element: <testLibrary>::@class::B
            type: B?
          staticType: B?
        rightParenthesis: )
        staticType: B?
      operator: ?.
      propertyName: SimpleIdentifier
        token: a
        element: <testLibrary>::@class::B::@getter::a
        staticType: A
      staticType: A
    operator: .
    propertyName: SimpleIdentifier
      token: content
      element: <testLibrary>::@class::A::@getter::content
      staticType: String Function()
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: String Function()
  staticType: String?
''');
  }

  test_rewrite_with_target() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
test<T extends Function>(List<T> x) {
  x.first();
}
''');

    var node = result.findNode.callInvocation('x.first()');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: UnqualifiedNameExpression
      name: x
      resolution: VariableReadResolution
        element: <testLibrary>::@function::test::@formalParameter::x
        type: List<T>
      staticType: List<T>
    operator: .
    name: first
    resolution: GetterInvocationResolution
      element: SubstitutedGetterElementImpl
        baseElement: dart:core::@class::Iterable::@getter::first
        substitution: {E: T}
      type: T
    staticType: T
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionInterfaceInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: x
      element: <testLibrary>::@function::test::@formalParameter::x
      staticType: List<T>
    period: .
    identifier: SimpleIdentifier
      token: first
      element: SubstitutedGetterElementImpl
        baseElement: dart:core::@class::Iterable::@getter::first
        substitution: {E: T}
      staticType: T
    element: SubstitutedGetterElementImpl
      baseElement: dart:core::@class::Iterable::@getter::first
      substitution: {E: T}
    staticType: T
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_rewrite_without_target() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E<T extends Function> on List<T> {
  test() {
    first();
  }
}
''');

    var node = result.findNode.callInvocation('first()');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: UnqualifiedNameExpression
    name: first
    resolution: GetterInvocationResolution
      element: SubstitutedGetterElementImpl
        baseElement: dart:core::@class::Iterable::@getter::first
        substitution: {E: T}
      type: T
    staticType: T
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionInterfaceInvocationResolution
    type: dynamic
  staticType: dynamic
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: first
    element: SubstitutedGetterElementImpl
      baseElement: dart:core::@class::Iterable::@getter::first
      substitution: {E: T}
    staticType: T
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: dynamic
  staticType: dynamic
''');
  }

  test_superQualifier_identifier_methodOfMixin_inEnum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin M {
  void foo() {}
}

enum E with M {
  v;
  void f() {
    super.foo();
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('foo();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@mixin::M::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: E
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_superQualifier_identifier_unresolved_inClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

class B extends A {
  void foo(int _) {
    super.foo(0);
//        ^^^
// [diag.undefinedSuperMemberReadNotFound] The member 'foo' isn't defined in a superclass of 'B'.
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_superQualifier_identifier_unresolved_inEnum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  void f() {
    super.foo(0);
//        ^^^
// [diag.undefinedSuperMemberReadNotFound] The member 'foo' isn't defined in a superclass of 'E'.
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: E
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_superQualifier_identifier_unresolved_inMixin() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

mixin M on A {
  void bar() {
    super.foo(0);
//        ^^^
// [diag.undefinedSuperMemberReadNotFound] The member 'foo' isn't defined in a superclass of 'M'.
  }
}
''');

    var node = result.findNode.receiverMethodInvocation('foo(0);');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: SuperReference
    superKeyword: super
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  target: SuperExpression
    superKeyword: super
    staticType: M
  operator: .
  methodName: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');
  }

  test_syntheticName() async {
    // This code is invalid, and the constructor initializer has a method
    // invocation with a synthetic name. But we should still resolve the
    // invocation, and resolve all its arguments.
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A() : B(1 + 2, [0]);
//      ^
// [diag.missingAssignmentInInitializer] Expected an assignment after the field name.
//      ^^^^^^^^^^^^^
// [diag.initializerForNonExistentField] 'B' isn't a field in the enclosing class.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation(');');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: <empty> <synthetic>
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      BinaryOperatorInvocation
        leftOperand: IntegerLiteral
          literal: 1
          staticType: int
        operator: +
        rightOperand: IntegerLiteral
          literal: 2
          correspondingParameter: dart:core::@class::num::@method::+::@formalParameter::other
          staticType: int
        correspondingParameter: <null>
        binaryOperator: add
        element: dart:core::@class::num::@method::+
        staticType: int
      ListLiteral
        leftBracket: [
        elements2
          IntegerLiteral
            literal: 0
            staticType: int
        rightBracket: ]
        correspondingParameter: <null>
        staticType: List<int>
    rightParenthesis: )
  resolution: InvalidInvocationResolution
    recoveryElement: <null>
    type: InvalidType
  staticType: InvalidType
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: <empty> <synthetic>
    element: <null>
    staticType: InvalidType
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      BinaryExpression
        leftOperand: IntegerLiteral
          literal: 1
          staticType: int
        operator: +
        rightOperand: IntegerLiteral
          literal: 2
          correspondingParameter: dart:core::@class::num::@method::+::@formalParameter::other
          staticType: int
        correspondingParameter: <null>
        element: dart:core::@class::num::@method::+
        staticInvokeType: num Function(num)
        staticType: int
      ListLiteral
        leftBracket: [
        elements
          IntegerLiteral
            literal: 0
            staticType: int
        rightBracket: ]
        correspondingParameter: <null>
        staticType: List<int>
    rightParenthesis: )
  staticInvokeType: InvalidType
  staticType: InvalidType
''');

    assertType(result.findNode.binaryOperatorInvocation('1 + 2'), 'int');
    assertType(result.findNode.listLiteral('[0]'), 'List<int>');
  }

  test_topLevelFunction_notGeneric_arguments_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo(int a, {required bool b}) {}

void f() {
  foo(0, b: true);
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
        staticType: int
      NamedArgument
        name: b
        colon: :
        argumentExpression2: BooleanLiteral
          literal: true
          staticType: bool
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::b
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function(int, {required bool b})
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function(int, {required bool b})
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
        staticType: int
      NamedArgument
        name: b
        colon: :
        argumentExpression: BooleanLiteral
          literal: true
          staticType: bool
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::b
    rightParenthesis: )
  staticInvokeType: void Function(int, {required bool b})
  staticType: void
''');
  }

  test_typeArgumentTypes_generic_inferred() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
U foo<T, U>(T a) => throw Error();

main() {
  bool v = foo(0);
//     ^
// [diag.unusedLocalVariable] The value of the local variable 'v' isn't used.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::a
          substitution: {T: int, U: bool}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: bool Function(int)
    type: bool
  staticType: bool
  typeArgumentTypes
    int
    bool
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: U Function<T, U>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::a
          substitution: {T: int, U: bool}
        staticType: int
    rightParenthesis: )
  staticInvokeType: bool Function(int)
  staticType: bool
  typeArgumentTypes
    int
    bool
''');
  }

  test_typeArgumentTypes_generic_inferred_leftTop_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics('''
void foo<T extends Object>(T? value) {}

void f(dynamic o) {
  foo(o);
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(o)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: o
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::o
          type: dynamic
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::value
          substitution: {T: Object}
        staticType: dynamic
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function(Object?)
    type: void
  staticType: void
  typeArgumentTypes
    Object
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function<T extends Object>(T?)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: o
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::value
          substitution: {T: Object}
        element: <testLibrary>::@function::f::@formalParameter::o
        staticType: dynamic
    rightParenthesis: )
  staticInvokeType: void Function(Object?)
  staticType: void
  typeArgumentTypes
    Object
''');
  }

  test_typeArgumentTypes_generic_inferred_leftTop_void() async {
    var result = await resolveTestCodeWithDiagnostics('''
void foo<T extends Object>(List<T?> value) {}

void f(List<void> o) {
  foo(o);
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(o)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: o
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::o
          type: List<void>
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::value
          substitution: {T: Object}
        staticType: List<void>
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function(List<Object?>)
    type: void
  staticType: void
  typeArgumentTypes
    Object
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function<T extends Object>(List<T?>)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: o
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::foo::@formalParameter::value
          substitution: {T: Object}
        element: <testLibrary>::@function::f::@formalParameter::o
        staticType: List<void>
    rightParenthesis: )
  staticInvokeType: void Function(List<Object?>)
  staticType: void
  typeArgumentTypes
    Object
''');
  }

  test_typeArgumentTypes_generic_instantiateToBounds() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo<T extends num>() {}

main() {
  foo();
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function()
    type: void
  staticType: void
  typeArgumentTypes
    num
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function<T extends num>()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
  typeArgumentTypes
    num
''');
  }

  test_typeArgumentTypes_generic_typeArguments_notBounds() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo<T extends num>() {}

main() {
  foo<bool>();
//    ^^^^
// [diag.typeArgumentNotMatchingBounds] 'bool' doesn't conform to the bound 'num' of the type parameter 'T'.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo<bool>();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: bool
        element: dart:core::@class::bool
        type: bool
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function()
    type: void
  staticType: void
  typeArgumentTypes
    bool
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function<T extends num>()
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: bool
        element: dart:core::@class::bool
        type: bool
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
  typeArgumentTypes
    bool
''');
  }

  test_typeArgumentTypes_generic_typeArguments_wrongNumber() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo<T>() {}

main() {
  foo<int, double>();
//   ^^^^^^^^^^^^^
// [diag.wrongNumberOfTypeArgumentsElement] The function 'foo' is declared with 1 type parameters, but 2 type arguments are given.
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation(
      'foo<int, double>();',
    );
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
      NamedType
        name: double
        element: dart:core::@class::double
        type: double
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function()
    type: void
  staticType: void
  typeArgumentTypes
    dynamic
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function<T>()
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
      NamedType
        name: double
        element: dart:core::@class::double
        type: double
    rightBracket: >
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
  typeArgumentTypes
    dynamic
''');
  }

  test_typeArgumentTypes_notGeneric() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo(int a) {}

main() {
  foo(0);
}
''');

    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::foo
    invokeType: void Function(int)
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function(int)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@function::foo::@formalParameter::a
        staticType: int
    rightParenthesis: )
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_unqualifiedFunction_topLevelInitializer_secondResolution() async {
    var result = await resolveTestCode(r'''
T id<T>(T value) => value;

var x = id(0);
''');

    var node = result.findNode.unqualifiedFunctionInvocation('id(0)');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: id
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::id
    invokeType: int Function(int)
    type: int
  staticType: int
  typeArgumentTypes
    int
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: id
    element: <testLibrary>::@function::id
    staticType: T Function<T>(T)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@function::id::@formalParameter::value
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  staticInvokeType: int Function(int)
  staticType: int
  typeArgumentTypes
    int
''');
  }
}
