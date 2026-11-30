// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/dart/element/member.dart';
import 'package:analyzer/src/test_utilities/find_element.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SuperFormalParameterResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class SuperFormalParameterResolutionTest extends PubPackageResolutionTest {
  test_element_typeParameterSubstitution_chained() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A({int? key});
}

class B<U> extends A<U> {
  B({super.key});
}

class C<V> extends B<V> {
  C({super.key});
}
''');

    var C = result.findElement.unnamedConstructor('C');
    var C_key = C.superFormalParameter('key');

    var B_key_member = C_key.superConstructorParameter;
    B_key_member as SubstitutedSuperFormalParameterElementImpl;

    var B = result.findElement.unnamedConstructor('B');
    var B_key = B.superFormalParameter('key');
    assertElement(B_key_member, declaration: B_key, substitution: {'U': 'V'});

    var A_key_member = B_key_member.superConstructorParameter;
    A_key_member as SubstitutedFormalParameterElementImpl;

    var A = result.findElement.unnamedConstructor('A');
    var A_key = A.parameter('key');
    assertElement(A_key_member, declaration: A_key, substitution: {'T': 'V'});
  }

  test_functionTyped() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {
  A(Object a);
}

class B extends A {
  B(T super.a<T>(int b));
}
''');

    var node = result.findNode.superFormalParameter('super.');
    assertResolvedNodeText(node, r'''
SuperFormalParameter
  type: NamedType
    name: T
    element: #E0 T
    type: T
  superKeyword: super
  period: .
  name: a
  functionTypedSuffix: FunctionTypedFormalParameterSuffix
    typeParameters: TypeParameterList
      leftBracket: <
      typeParameters
        TypeParameter
          name: T
          declaredFragment: <testLibraryFragment> T@78
            defaultType: null
      rightBracket: >
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: int
            element: dart:core::@class::int
            type: int
          name: b
          declaredFragment: <testLibraryFragment> b@85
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
        name: b
        declaredFragment: <testLibraryFragment> b@85
          element: isPublic
            type: int
      rightParenthesis: )
  declaredFragment: <testLibraryFragment> a@76
    element: isFinal isPublic
      type: T Function<T>(int)
''');
  }

  test_invalid_notConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(super.a) {}
//     ^^^^^
// [diag.invalidSuperFormalParameterLocation] Super parameters can only be used in non-redirecting generative constructors.
''');

    var node = result.findNode.superFormalParameter('super.');
    assertResolvedNodeText(node, r'''
SuperFormalParameter
  superKeyword: super
  period: .
  name: a
  declaredFragment: <testLibraryFragment> a@13
    element: hasImplicitType isFinal isPublic
      type: dynamic
''');
  }

  test_optionalNamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A({int? a});
}

class B extends A {
  B({super.a});
}
''');

    var node = result.findNode.superFormalParameter('super.');
    assertResolvedNodeText(node, r'''
SuperFormalParameter
  superKeyword: super
  period: .
  name: a
  declaredFragment: <testLibraryFragment> a@59
    element: hasImplicitType isFinal isPublic
      type: int?
''');
  }

  test_optionalPositional() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A([int? a]);
}

class B extends A {
  B([super.a]);
}
''');

    var node = result.findNode.superFormalParameter('super.');
    assertResolvedNodeText(node, r'''
SuperFormalParameter
  superKeyword: super
  period: .
  name: a
  declaredFragment: <testLibraryFragment> a@59
    element: hasImplicitType isFinal isPublic
      type: int?
''');
  }

  test_requiredNamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A({required int a});
}

class B extends A {
  B({required super.a});
}
''');

    var node = result.findNode.superFormalParameter('super.');
    assertResolvedNodeText(node, r'''
SuperFormalParameter
  requiredKeyword: required
  superKeyword: super
  period: .
  name: a
  declaredFragment: <testLibraryFragment> a@76
    element: hasImplicitType isFinal isPublic
      type: int
''');
  }

  test_requiredPositional() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int a);
}

class B extends A {
  B(super.a);
}
''');

    var node = result.findNode.superFormalParameter('super.');
    assertResolvedNodeText(node, r'''
SuperFormalParameter
  superKeyword: super
  period: .
  name: a
  declaredFragment: <testLibraryFragment> a@55
    element: hasImplicitType isFinal isPublic
      type: int
''');
  }

  test_scoping_inBody() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int a;
  A(this.a);
}

class B extends A {
  B(super.a) {
    a; // ref
  }
}
''');

    var node = result.findNode.unqualifiedNameExpression('a; // ref');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@class::A::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@class::A::@getter::a
  staticType: int
''');
  }

  test_scoping_inInitializer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int a);
}

class B extends A {
  var f;
  B(super.a) : f = ((){ a; });
}
''');

    var node = result.findNode.unqualifiedNameExpression('a; }');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: VariableReadResolution
    element: <testLibrary>::@class::B::@constructor::new::@formalParameter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@class::B::@constructor::new::@formalParameter::a
  staticType: int
''');
  }
}
