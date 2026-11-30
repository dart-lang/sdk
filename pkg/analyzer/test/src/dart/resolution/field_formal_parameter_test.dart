// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(FieldFormalParameterResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class FieldFormalParameterResolutionTest extends PubPackageResolutionTest {
  test_class_functionTyped() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {
  Function f;
  A(void this.f(int a));
}
''');

    var node = result.findNode.singleFieldFormalParameter;
    assertResolvedNodeText(node, r'''
FieldFormalParameter
  type: NamedType
    name: void
    element: <null>
    type: void
  thisKeyword: this
  period: .
  name: f
  functionTypedSuffix: FunctionTypedFormalParameterSuffix
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          name: a
          declaredFragment: <testLibraryFragment> a@60
            element: isPublic
              type: int
      rightParenthesis: )
    formalParameters(v1): FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        name: a
        declaredFragment: <testLibraryFragment> a@60
          element: isPublic
            type: int
      rightParenthesis: )
  declaredFragment: <testLibraryFragment> f@54
    element: isFinal isPublic
      type: void Function(int)
      field: <testLibrary>::@class::A::@field::f
''');
  }

  /// There was a crash.
  /// https://github.com/dart-lang/sdk/issues/46968
  test_class_functionTyped_hasTypeParameters() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {
  T Function<T>(T) f;
  A(U this.f<U>(U a));
}
''');

    var node = result.findNode.singleFieldFormalParameter;
    assertResolvedNodeText(node, r'''
FieldFormalParameter
  type: NamedType
    name: U
    element: #E0 U
    type: U
  thisKeyword: this
  period: .
  name: f
  functionTypedSuffix: FunctionTypedFormalParameterSuffix
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: U
          declaredFragment: <testLibraryFragment> U@61
            defaultType: null
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: U
            element: #E0 U
            type: U
          name: a
          declaredFragment: <testLibraryFragment> a@66
            element: isPublic
              type: U
      rightParenthesis: )
    formalParameters(v1): FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: U
          element: #E0 U
          type: U
        name: a
        declaredFragment: <testLibraryFragment> a@66
          element: isPublic
            type: U
      rightParenthesis: )
  declaredFragment: <testLibraryFragment> f@59
    element: isFinal isPublic
      type: U Function<U>(U)
      field: <testLibrary>::@class::A::@field::f
''');
  }

  test_class_functionTyped_hasTypeParameters2() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A<V> {
  T Function<T, U>(U, V) f;
  A(T this.f<T, U>(U a, V b));
}
''');

    var node = result.findNode.singleFieldFormalParameter;
    assertResolvedNodeText(node, r'''
FieldFormalParameter
  type: NamedType
    name: T
    element: #E0 T
    type: T
  thisKeyword: this
  period: .
  name: f
  functionTypedSuffix: FunctionTypedFormalParameterSuffix
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          declaredFragment: <testLibraryFragment> T@70
            defaultType: null
        TypeParameter
          name: U
          declaredFragment: <testLibraryFragment> U@73
            defaultType: null
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: U
            element: #E1 U
            type: U
          name: a
          declaredFragment: <testLibraryFragment> a@78
            element: isPublic
              type: U
        RegularFormalParameter
          type: NamedType
            name: V
            element: #E2 V
            type: V
          name: b
          declaredFragment: <testLibraryFragment> b@83
            element: isPublic
              type: V
      rightParenthesis: )
    formalParameters(v1): FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: U
          element: #E1 U
          type: U
        name: a
        declaredFragment: <testLibraryFragment> a@78
          element: isPublic
            type: U
      parameter: RegularFormalParameter
        type: NamedType
          name: V
          element: #E2 V
          type: V
        name: b
        declaredFragment: <testLibraryFragment> b@83
          element: isPublic
            type: V
      rightParenthesis: )
  declaredFragment: <testLibraryFragment> f@68
    element: isFinal isPublic
      type: T Function<T, U>(U, V)
      field: <testLibrary>::@class::A::@field::f
''');
  }

  test_class_simple() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int f;
  A(this.f);
}
''');

    var node = result.findNode.singleFieldFormalParameter;
    assertResolvedNodeText(node, r'''
FieldFormalParameter
  thisKeyword: this
  period: .
  name: f
  declaredFragment: <testLibraryFragment> f@28
    element: hasImplicitType isFinal isPublic
      type: int
      field: <testLibrary>::@class::A::@field::f
''');
  }

  test_class_simple_typed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int f;
  A(int this.f);
}
''');

    var node = result.findNode.singleFieldFormalParameter;
    assertResolvedNodeText(node, r'''
FieldFormalParameter
  type: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  thisKeyword: this
  period: .
  name: f
  declaredFragment: <testLibraryFragment> f@32
    element: isFinal isPublic
      type: int
      field: <testLibrary>::@class::A::@field::f
''');
  }

  test_enum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v(0);
  final int f;
  const E(this.f);
}
''');

    var node = result.findNode.fieldFormalParameter('this.f');
    assertResolvedNodeText(node, r'''
FieldFormalParameter
  thisKeyword: this
  period: .
  name: f
  declaredFragment: <testLibraryFragment> f@47
    element: hasImplicitType isFinal isPublic
      type: int
      field: <testLibrary>::@enum::E::@field::f
''');
  }
}
