// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/test_utilities/mock_sdk.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExtensionMethodsDeclarationTest);
    defineReflectiveTests(ExtensionMethodsExtendedTypeTest);
    defineReflectiveTests(ExtensionMethodsExternalReferenceTest);
    defineReflectiveTests(ExtensionMethodsInternalReferenceTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

/// Tests that show that extension declarations and the members inside them are
/// resolved correctly.
@reflectiveTest
class ExtensionMethodsDeclarationTest extends PubPackageResolutionTest {
  @override
  List<MockSdkLibrary> get additionalMockSdkLibraries => [
    MockSdkLibrary('test1', [
      MockSdkLibraryUnit('test1/test1.dart', r'''
extension E on Object {
  int get a => 1;
}

class A {}
'''),
    ]),
    MockSdkLibrary('test2', [
      MockSdkLibraryUnit('test2/test2.dart', r'''
extension E on Object {
  int get a => 1;
}
'''),
    ]),
  ];

  test_constructor() async {
    await resolveTestCodeWithDiagnostics('''
extension E {
//        ^
// [diag.expectedToken] Expected to find 'on'.
//          ^
// [diag.expectedTypeName] Expected a type name.
  E() {}
//^
// [diag.extensionDeclaresGenerativeConstructor] Extensions can't declare generative constructors.
}
''');
  }

  test_factory() async {
    await resolveTestCodeWithDiagnostics('''
extension E {
//        ^
// [diag.expectedToken] Expected to find 'on'.
//          ^
// [diag.expectedTypeName] Expected a type name.
  factory S() {}
}
''');
  }

  test_factory_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
extension E {
//        ^
// [diag.expectedToken] Expected to find 'on'.
//          ^
// [diag.expectedTypeName] Expected a type name.
  factory S() {}
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_fromPlatform() async {
    await resolveTestCodeWithDiagnostics('''
import 'dart:test2';

f(Object o) {
  o.a;
}
''');
  }

  test_metadata() async {
    var result = await resolveTestCodeWithDiagnostics('''
const int ann = 1;
class C {}
@ann
extension E on C {}
''');
    var node = result.findNode.annotation('@ann');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: UnqualifiedNameExpression
    name: ann
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::ann
      type: int
    staticType: int
  name: SimpleIdentifier
    token: ann
    element: <testLibrary>::@getter::ann
    staticType: null
  element: <testLibrary>::@getter::ann
''');
  }

  test_multipleExtensions_noConflict() async {
    await resolveTestCodeWithDiagnostics('''
class C {}
extension E1 on C {}
extension E2 on C {}
''');
  }

  test_this_type_interface() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  void foo() {
    this;
  }
}
''');
    var node = result.findNode.this_('this;');
    assertResolvedNodeText(node, r'''
ThisExpression
  thisKeyword: this
  staticType: int
''');
  }

  test_this_type_typeParameter() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E<T> on T {
  void foo() {
    this;
  }
}
''');
    var node = result.findNode.this_('this;');
    assertResolvedNodeText(node, r'''
ThisExpression
  thisKeyword: this
  staticType: T
''');
  }

  test_this_type_typeParameter_withBound() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E<T extends Object> on T {
  void foo() {
    this;
  }
}
''');
    var node = result.findNode.this_('this;');
    assertResolvedNodeText(node, r'''
ThisExpression
  thisKeyword: this
  staticType: T
''');
  }

  test_visibility_hidden() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}
extension E on C {
  int a = 1;
}
''');
    await resolveTestCodeWithDiagnostics('''
import 'lib.dart' hide E;

f(C c) {
  c.a;
//  ^
// [diag.undefinedInstanceMemberReadNotFound] The member 'a' isn't defined for the type 'C'.
}
''');
  }

  test_visibility_notShown() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}
extension E on C {
  int a = 1;
}
''');
    await resolveTestCodeWithDiagnostics('''
import 'lib.dart' show C;

f(C c) {
  c.a;
//  ^
// [diag.undefinedInstanceMemberReadNotFound] The member 'a' isn't defined for the type 'C'.
}
''');
  }

  test_visibility_private() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}
extension E on C {
  int _a = 1;
}
''');
    await resolveTestCodeWithDiagnostics('''
import 'lib.dart';

f(C c) {
  c._a;
//  ^^
// [diag.undefinedInstanceMemberReadPrivate] The member '_a' is declared in 'package:test/lib.dart', but private names are visible only in their own library.
}
''');
  }

  test_visibility_shadowed_byClass() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}
extension E on C {
  int get a => 1;
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'lib.dart';

class E {}
f(C c) {
  c.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('c.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: package:test/lib.dart::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  period: .
  identifier: SimpleIdentifier
    token: a
    element: package:test/lib.dart::@extension::E::@getter::a
    staticType: int
  element: package:test/lib.dart::@extension::E::@getter::a
  staticType: int
''');
  }

  test_visibility_shadowed_byImport() async {
    newFile('$testPackageLibPath/lib1.dart', '''
extension E on Object {
  int get a => 1;
}
''');
    newFile('$testPackageLibPath/lib2.dart', '''
class E {}
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'lib1.dart';
import 'lib2.dart';

f(Object o, A a) {
  o.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('o.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: o
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::o
      type: Object
    staticType: Object
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: package:test/lib1.dart::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: o
    element: <testLibrary>::@function::f::@formalParameter::o
    staticType: Object
  period: .
  identifier: SimpleIdentifier
    token: a
    element: package:test/lib1.dart::@extension::E::@getter::a
    staticType: int
  element: package:test/lib1.dart::@extension::E::@getter::a
  staticType: int
''');
  }

  test_visibility_shadowed_byLocal_imported() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}
extension E on C {
  int get a => 1;
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'lib.dart';

f(C c) {
  double E = 2.71;
//       ^
// [diag.unusedLocalVariable] The value of the local variable 'E' isn't used.
  c.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('c.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: package:test/lib.dart::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  period: .
  identifier: SimpleIdentifier
    token: a
    element: package:test/lib.dart::@extension::E::@getter::a
    staticType: int
  element: package:test/lib.dart::@extension::E::@getter::a
  staticType: int
''');
  }

  test_visibility_shadowed_byLocal_local() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  int get a => 1;
}
f(C c) {
  double E = 2.71;
//       ^
// [diag.unusedLocalVariable] The value of the local variable 'E' isn't used.
  c.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('c.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@getter::a
    staticType: int
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_visibility_shadowed_byTopLevelVariable() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}
extension E on C {
  int get a => 1;
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'lib.dart';

double E = 2.71;
f(C c) {
  c.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('c.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: package:test/lib.dart::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  period: .
  identifier: SimpleIdentifier
    token: a
    element: package:test/lib.dart::@extension::E::@getter::a
    staticType: int
  element: package:test/lib.dart::@extension::E::@getter::a
  staticType: int
''');
  }

  test_visibility_shadowed_platformByNonPlatform() async {
    newFile('$testPackageLibPath/lib.dart', '''
extension E on Object {
  int get a => 1;
}
class B {}
''');
    await resolveTestCodeWithDiagnostics('''
import 'dart:test1';
import 'lib.dart';

f(Object o, A a, B b) {
  o.a;
}
''');
  }

  test_visibility_withPrefix() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}
extension E on C {
  int get a => 1;
}
''');
    await resolveTestCodeWithDiagnostics('''
import 'lib.dart' as p;

f(p.C c) {
  c.a;
}
''');
  }
}

@reflectiveTest
class ExtensionMethodsExtendedTypeTest extends PubPackageResolutionTest {
  test_named_generic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C<T> {}
extension E<S> on C<S> {}
''');
    var node = result.findNode.typeAnnotation('C<S>');
    assertResolvedNodeText(node, r'''
NamedType
  name: C
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: S
        element: #E0 S
        type: S
    rightBracket: >
  element: <testLibrary>::@class::C
  type: C<S>
''');
  }

  test_named_onDynamic() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on dynamic {}
''');
    var node = result.findNode.typeAnnotation('dynamic');
    assertResolvedNodeText(node, r'''
NamedType
  name: dynamic
  element: dynamic
  type: dynamic
''');
  }

  test_named_onEnum() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A {a, b, c}
extension E on A {}
''');
    var node = result.findNode.typeAnnotation('A {}');
    assertResolvedNodeText(node, r'''
NamedType
  name: A
  element: <testLibrary>::@enum::A
  type: A
''');
  }

  test_named_onFunctionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {}
''');
    var node = result.findNode.typeAnnotation('Function');
    assertResolvedNodeText(node, r'''
GenericFunctionType
  returnType: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  functionKeyword: Function
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
        declaredFragment: <testLibraryFragment> null@null
          element: isPrivate
            type: int
    rightParenthesis: )
  formalParameters(v1): FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: int
        element: dart:core::@class::int
        type: int
      declaredFragment: <testLibraryFragment> null@null
        element: isPrivate
          type: int
    rightParenthesis: )
  declaredFragment: GenericFunctionTypeElement
    parameters
      <empty>
        kind: required positional
        element:
          type: int
    returnType: int
    type: int Function(int)
  type: int Function(int)
''');
  }

  test_named_onInterface() async {
    var code = '''
class C { }
extension E on C {}
''';

    var result = await resolveTestCodeWithDiagnostics(code);

    var node = result.findNode.typeAnnotation('C {}');
    assertResolvedNodeText(node, r'''
NamedType
  name: C
  element: <testLibrary>::@class::C
  type: C
''');
  }

  test_named_onMixin() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin M {
}
extension E on M {}
''');
    var node = result.findNode.typeAnnotation('M {}');
    assertResolvedNodeText(node, r'''
NamedType
  name: M
  element: <testLibrary>::@mixin::M
  type: M
''');
  }

  test_unnamed_generic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C<T> {}
extension<S> on C<S> {}
''');
    var node = result.findNode.typeAnnotation('C<S>');
    assertResolvedNodeText(node, r'''
NamedType
  name: C
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: S
        element: #E0 S
        type: S
    rightBracket: >
  element: <testLibrary>::@class::C
  type: C<S>
''');
  }

  test_unnamed_onDynamic() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension on dynamic {}
''');
    var node = result.findNode.typeAnnotation('dynamic');
    assertResolvedNodeText(node, r'''
NamedType
  name: dynamic
  element: dynamic
  type: dynamic
''');
  }

  test_unnamed_onEnum() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A {a, b, c}
extension on A {}
''');
    var node = result.findNode.typeAnnotation('A {}');
    assertResolvedNodeText(node, r'''
NamedType
  name: A
  element: <testLibrary>::@enum::A
  type: A
''');
  }

  test_unnamed_onFunctionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension on int Function(String) {}
''');
    var node = result.findNode.typeAnnotation('Function');
    assertResolvedNodeText(node, r'''
GenericFunctionType
  returnType: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  functionKeyword: Function
  formalParameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: String
          element: dart:core::@class::String
          type: String
        declaredFragment: <testLibraryFragment> null@null
          element: isPrivate
            type: String
    rightParenthesis: )
  formalParameters(v1): FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: String
        element: dart:core::@class::String
        type: String
      declaredFragment: <testLibraryFragment> null@null
        element: isPrivate
          type: String
    rightParenthesis: )
  declaredFragment: GenericFunctionTypeElement
    parameters
      <empty>
        kind: required positional
        element:
          type: String
    returnType: int
    type: int Function(String)
  type: int Function(String)
''');
  }

  test_unnamed_onInterface() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C { }
extension on C {}
''');
    var node = result.findNode.typeAnnotation('C {}');
    assertResolvedNodeText(node, r'''
NamedType
  name: C
  element: <testLibrary>::@class::C
  type: C
''');
  }

  test_unnamed_onMixin() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin M {
}
extension on M {}
''');
    var node = result.findNode.typeAnnotation('M {}');
    assertResolvedNodeText(node, r'''
NamedType
  name: M
  element: <testLibrary>::@mixin::M
  type: M
''');
  }
}

@reflectiveTest
class ExtensionMethodsExternalReferenceTest extends PubPackageResolutionTest {
  /// Corresponds to: extension_member_resolution_t07
  test_dynamicInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
class C extends A {
  String method(int i) => "$i";
  noSuchMethod(Invocation i) { }
}

extension E<T extends A> on T {
  String method(int i, String s) => '';
}

main() {
  dynamic c = new C();
  c.method(42, "-42");
}
''');
  }

  test_instance_call_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  int call(int x) => 0;
}

extension E on C {
  int call(int x) => 0;
}

f(C c) {
  c(2);
}
''');
    var node = result.findNode.callInvocation('c(2)');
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
        literal: 2
        correspondingParameter: <testLibrary>::@class::C::@method::call::@formalParameter::x
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::call
    invokeType: int Function(int)
    type: int
  staticType: int
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 2
        correspondingParameter: <testLibrary>::@class::C::@method::call::@formalParameter::x
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::C::@method::call
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_instance_call_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  int call(int x) => 0;
}

f(C c) {
  c(2);
}
''');
    var node = result.findNode.callInvocation('c(2)');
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
        literal: 2
        correspondingParameter: <testLibrary>::@extension::E::@method::call::@formalParameter::x
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::call
    invokeType: int Function(int)
    type: int
  staticType: int
V1: FunctionExpressionInvocation
  function: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 2
        correspondingParameter: <testLibrary>::@extension::E::@method::call::@formalParameter::x
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@extension::E::@method::call
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_instance_call_fromExtension_int() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  int call(int x) => 0;
}

f() {
  1(2);
}
''');
    var node = result.findNode.callInvocation('1(2)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: IntegerLiteral
    literal: 1
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 2
        correspondingParameter: <testLibrary>::@extension::E::@method::call::@formalParameter::x
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::call
    invokeType: int Function(int)
    type: int
  staticType: int
V1: FunctionExpressionInvocation
  function: IntegerLiteral
    literal: 1
    staticType: int
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 2
        correspondingParameter: <testLibrary>::@extension::E::@method::call::@formalParameter::x
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@extension::E::@method::call
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_instance_compoundAssignment_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  C operator +(int i) => this;
}
extension E on C {
  C operator +(int i) => this;
}
f(C c) {
  c += 2;
}
''');
    var node = result.findNode.compoundAssignment('c += 2');
    assertResolvedNodeText(node, r'''
CompoundAssignment
  target: UnqualifiedNameAssignmentTarget
    name: c
    read: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    write: VariableWriteResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      acceptedType: C
  operator: +=
  value: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::+::@formalParameter::i
    staticType: int
  binaryOperator: add
  element: <testLibrary>::@class::C::@method::+
  operatorResultType: C
  staticType: C
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: null
  operator: +=
  rightHandSide: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::+::@formalParameter::i
    staticType: int
  readElement: <testLibrary>::@function::f::@formalParameter::c
  readType: C
  writeElement: <testLibrary>::@function::f::@formalParameter::c
  writeType: C
  element: <testLibrary>::@class::C::@method::+
  staticType: C
''');
  }

  test_instance_compoundAssignment_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  C operator +(int i) => this;
}
f(C c) {
  c += 2;
}
''');
    var node = result.findNode.compoundAssignment('c += 2');
    assertResolvedNodeText(node, r'''
CompoundAssignment
  target: UnqualifiedNameAssignmentTarget
    name: c
    read: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    write: VariableWriteResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      acceptedType: C
  operator: +=
  value: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::i
    staticType: int
  binaryOperator: add
  element: <testLibrary>::@extension::E::@method::+
  operatorResultType: C
  staticType: C
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: null
  operator: +=
  rightHandSide: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::i
    staticType: int
  readElement: <testLibrary>::@function::f::@formalParameter::c
  readType: C
  writeElement: <testLibrary>::@function::f::@formalParameter::c
  writeType: C
  element: <testLibrary>::@extension::E::@method::+
  staticType: C
''');
  }

  test_instance_getter_fromDifferentExtension_usingBounds() async {
    var result = await resolveTestCodeWithDiagnostics('''
class B {}
extension E1 on B {
  int get g => 0;
}
extension E2<T extends B> on T {
  void a() {
    g;
  }
}
''');
    var node = result.findNode.unqualifiedNameExpression('g;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: g
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E1::@getter::g
    type: int
  staticType: int
V1: SimpleIdentifier
  token: g
  element: <testLibrary>::@extension::E1::@getter::g
  staticType: int
''');
  }

  test_instance_getter_fromDifferentExtension_withoutTarget() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E1 on C {
  int get a => 1;
}
extension E2 on C {
  void m() {
    a;
  }
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E1::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E1::@getter::a
  staticType: int
''');
  }

  test_instance_getter_fromExtendedType_usingBounds() async {
    var result = await resolveTestCodeWithDiagnostics('''
class B {
  int get g => 0;
}
extension E<T extends B> on T {
  void a() {
    g;
  }
}
''');
    var node = result.findNode.unqualifiedNameExpression('g;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: g
  resolution: GetterInvocationResolution
    element: <testLibrary>::@class::B::@getter::g
    type: int
  staticType: int
V1: SimpleIdentifier
  token: g
  element: <testLibrary>::@class::B::@getter::g
  staticType: int
''');
  }

  test_instance_getter_fromExtendedType_withoutTarget() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void m() {
    a;
  }
}
extension E on C {
  int get a => 1;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_instance_getter_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  int get a => 1;
}
g(int Function(int) f) {
  f.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('f.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: f
    resolution: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      type: int Function(int)
    staticType: int Function(int)
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::g::@formalParameter::f
    staticType: int Function(int)
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@getter::a
    staticType: int
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_instance_getter_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  int get a => 1;
}

f(C c) {
  c.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('c.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@getter::a
    staticType: int
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_instance_getter_fromInstance_extensionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {}

extension E on A {
  int get foo => 0;
}

void f(A a) {
  a.foo;
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A
    staticType: A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_instance_getter_fromInstance_Never() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on Never {
  int get foo => 0;
}

f(Never a) {
  a.foo;
//  ^^^^
// [diag.deadCode] Dead code.
}
''');
    var node = result.findNode.receiverPropertyExtraction('a.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: Never
    staticType: Never
  operator: .
  name: foo
  resolution: <null>
  staticType: Never
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: Never
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <null>
    staticType: Never
  element: <null>
  staticType: Never
''');
  }

  test_instance_getter_fromInstance_nullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int? {
  int get foo => 0;
}

f(int? a) {
  a.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('a.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int?
    staticType: int?
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int?
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_instance_getter_fromInstance_nullAware() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  int get foo => 0;
}

f(int? a) {
  a?.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('foo;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int?
    staticType: int?
  operator: ?.
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int?
V1: PropertyAccess
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int?
  operator: ?.
  propertyName: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  staticType: int?
''');
  }

  test_instance_getter_methodInvocation() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  double Function(int) get a => (b) => 2.0;
}

f(C c) {
  c.a(0);
}
''');
    var node = result.findNode.callInvocation('c.a(0)');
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
    name: a
    resolution: GetterInvocationResolution
      element: <testLibrary>::@extension::E::@getter::a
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
      token: a
      element: <testLibrary>::@extension::E::@getter::a
      staticType: double Function(int)
    element: <testLibrary>::@extension::E::@getter::a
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

  test_instance_getter_specificSubtypeMatchLocal() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}
class B extends A {}

extension A_Ext on A {
  int get a => 1;
}
extension B_Ext on B {
  int get a => 2;
}

f(B b) {
  b.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('b.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: b
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::b
      type: B
    staticType: B
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::B_Ext::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: b
    element: <testLibrary>::@function::f::@formalParameter::b
    staticType: B
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::B_Ext::@getter::a
    staticType: int
  element: <testLibrary>::@extension::B_Ext::@getter::a
  staticType: int
''');
  }

  test_instance_getterInvoked_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  String Function() get a => () => 'a';
}
g(int Function(int) f) {
  f.a();
}
''');
    var node = result.findNode.callInvocation('f.a()');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ReceiverPropertyExtraction
    receiver: UnqualifiedNameExpression
      name: f
      resolution: VariableReadResolution
        element: <testLibrary>::@function::g::@formalParameter::f
        type: int Function(int)
      staticType: int Function(int)
    operator: .
    name: a
    resolution: GetterInvocationResolution
      element: <testLibrary>::@extension::E::@getter::a
      type: String Function()
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: FunctionTypeInvocationResolution
    invokeType: String Function()
    type: String
  staticType: String
V1: FunctionExpressionInvocation
  function: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: f
      element: <testLibrary>::@function::g::@formalParameter::f
      staticType: int Function(int)
    period: .
    identifier: SimpleIdentifier
      token: a
      element: <testLibrary>::@extension::E::@getter::a
      staticType: String Function()
    element: <testLibrary>::@extension::E::@getter::a
    staticType: String Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
  staticInvokeType: String Function()
  staticType: String
''');
  }

  test_instance_method_fromDifferentExtension_usingBounds() async {
    var result = await resolveTestCodeWithDiagnostics('''
class B {}
extension E1 on B {
  void m() {}
}
extension E2<T extends B> on T {
  void a() {
    m();
  }
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('m();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: m
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E1::@method::m
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: m
    element: <testLibrary>::@extension::E1::@method::m
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromDifferentExtension_withoutTarget() async {
    var result = await resolveTestCodeWithDiagnostics('''
class B {}
extension E1 on B {
  void a() {}
}
extension E2 on B {
  void m() {
    a();
  }
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('a();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E1::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E1::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromExtendedType_usingBounds() async {
    var result = await resolveTestCodeWithDiagnostics('''
class B {
  void m() {}
}
extension E<T extends B> on T {
  void a() {
    m();
  }
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('m();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: m
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::B::@method::m
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: m
    element: <testLibrary>::@class::B::@method::m
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromExtendedType_withoutTarget() async {
    var result = await resolveTestCodeWithDiagnostics('''
class B {
  void m() {
    a();
  }
}
extension E on B {
  void a() {}
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('a();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  void a() {}
}
g(int Function(int) f) {
  f.a();
}
''');
    var node = result.findNode.receiverMethodInvocation('f.a()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: f
    resolution: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      type: int Function(int)
    staticType: int Function(int)
  operator: .
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::g::@formalParameter::f
    staticType: int Function(int)
  operator: .
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class B {}

extension A on B {
  void a() {}
}

f(B b) {
  b.a();
}
''');
    var node = result.findNode.receiverMethodInvocation('b.a()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: b
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::b
      type: B
    staticType: B
  operator: .
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::A::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: b
    element: <testLibrary>::@function::f::@formalParameter::b
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::A::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromInstance_extensionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {}

extension E on A {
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
    element: <testLibrary>::@extension::E::@method::foo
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
    element: <testLibrary>::@extension::E::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromInstance_importInPart() async {
    newFile('$testPackageLibPath/x.dart', r'''
extension E on int {
  void foo() {}
}
''');

    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');
    var results = await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
''',
      b: r'''
part of 'a.dart';
import 'x.dart';
void f() {
  0.foo();
}
''',
    });
    var result = results[b]!;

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
    element: package:test/x.dart::@extension::E::@method::foo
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
    element: package:test/x.dart::@extension::E::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromInstance_Never() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on Never {
  void foo() {}
}

f(Never a) {
  a.foo();
//^
// [diag.receiverOfTypeNever] The receiver is of type 'Never', and will never complete with a value.
//     ^^^
// [diag.deadCode] Dead code.
}
''');

    var node = result.findNode.receiverMethodInvocation('a.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: Never
    staticType: Never
  operator: .
  name: foo
  argumentList: ArgumentList
    leftParenthesis: (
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
    token: foo
    element: <null>
    staticType: dynamic
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: dynamic
  staticType: Never
''');
  }

  test_instance_method_fromInstance_nullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int? {
  void foo() {}
}

f(int? a) {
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
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int?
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

  test_instance_method_fromInstance_nullable_nullLiteral() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int? {
  void foo() {}
}

f(int? a) {
  null.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('null.foo()');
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
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: NullLiteral
    literal: null
    staticType: Null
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

  test_instance_method_fromInstance_nullAware() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  void foo() {}
}

f(int? a) {
  a?.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('a?.foo()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int?
    staticType: int?
  operator: ?.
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
    staticType: int?
  operator: ?.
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

  test_instance_method_fromInstance_nullLiteral() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E<T> on T {
  void foo() {}
}

f() {
  null.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('null.foo()');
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
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: NullLiteral
    literal: null
    staticType: Null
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

  test_instance_method_fromInstance_privateName() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  void _foo() {}
}

void f() {
  0._foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('_foo();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: IntegerLiteral
    literal: 0
    staticType: int
  operator: .
  name: _foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::_foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: IntegerLiteral
    literal: 0
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: _foo
    element: <testLibrary>::@extension::E::@method::_foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromInstance_privateName_inPart() async {
    newFile('$testPackageLibPath/a.dart', r'''
part of 'test.dart';

extension E on int {
  void _foo() {}
}
''');

    var result = await resolveTestCodeWithDiagnostics('''
part 'a.dart';

void f() {
  0._foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('_foo();');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: IntegerLiteral
    literal: 0
    staticType: int
  operator: .
  name: _foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::_foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: IntegerLiteral
    literal: 0
    staticType: int
  operator: .
  methodName: SimpleIdentifier
    token: _foo
    element: <testLibrary>::@extension::E::@method::_foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_specificSubtypeMatchLocal() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}
class B extends A {}

extension A_Ext on A {
  void a() {}
}
extension B_Ext on B {
  void a() {}
}

f(B b) {
  b.a();
}
''');

    var node = result.findNode.receiverMethodInvocation('b.a()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: b
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::b
      type: B
    staticType: B
  operator: .
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::B_Ext::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: b
    element: <testLibrary>::@function::f::@formalParameter::b
    staticType: B
  operator: .
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::B_Ext::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_specificSubtypeMatchLocalGenerics() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {}

class B<T> extends A<T> {}

class C {}

extension A_Ext<T> on A<T> {
  void f(T x) {}
}

extension B_Ext<T> on B<T> {
  void f(T x) {}
}

f(B<C> x, C o) {
  x.f(o);
}
''');
    var node = result.findNode.receiverMethodInvocation('x.f(o)');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: B<C>
    staticType: B<C>
  operator: .
  name: f
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      UnqualifiedNameExpression
        name: o
        resolution: VariableReadResolution
          element: <testLibrary>::@function::f::@formalParameter::o
          type: C
        correspondingParameter: x@null
        staticType: C
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: SubstitutedMethodElementImpl
      baseElement: <testLibrary>::@extension::B_Ext::@method::f
      substitution: {T: C}
    invokeType: void Function(C)
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: B<C>
  operator: .
  methodName: SimpleIdentifier
    token: f
    element: SubstitutedMethodElementImpl
      baseElement: <testLibrary>::@extension::B_Ext::@method::f
      substitution: {T: C}
    staticType: void Function(C)
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: o
        correspondingParameter: x@null
        element: <testLibrary>::@function::f::@formalParameter::o
        staticType: C
    rightParenthesis: )
  staticInvokeType: void Function(C)
  staticType: void
''');
  }

  test_instance_operator_binary_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void operator +(int i) {}
}
extension E on C {
  void operator +(int i) {}
}
f(C c) {
  c + 2;
}
''');
    var node = result.findNode.binaryOperatorInvocation('+ ');
    assertResolvedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::+::@formalParameter::i
    staticType: int
  binaryOperator: add
  element: <testLibrary>::@class::C::@method::+
  staticType: void
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::+::@formalParameter::i
    staticType: int
  element: <testLibrary>::@class::C::@method::+
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_instance_operator_binary_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  void operator +(int i) {}
}
g(int Function(int) f) {
  f + 2;
}
''');
    var node = result.findNode.binaryOperatorInvocation('+ ');
    assertResolvedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: UnqualifiedNameExpression
    name: f
    resolution: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      type: int Function(int)
    staticType: int Function(int)
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::i
    staticType: int
  binaryOperator: add
  element: <testLibrary>::@extension::E::@method::+
  staticType: void
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::g::@formalParameter::f
    staticType: int Function(int)
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::i
    staticType: int
  element: <testLibrary>::@extension::E::@method::+
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_instance_operator_binary_fromExtension_interfaceType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  void operator +(int i) {}
}
f(C c) {
  c + 2;
}
''');
    var node = result.findNode.binaryOperatorInvocation('+ ');
    assertResolvedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::i
    staticType: int
  binaryOperator: add
  element: <testLibrary>::@extension::E::@method::+
  staticType: void
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::i
    staticType: int
  element: <testLibrary>::@extension::E::@method::+
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_instance_operator_binary_fromInstance_nullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A? {
  int operator +(int _) => 0;
}

f(A? a) {
  a + 1;
}
''');
    var node = result.findNode.binaryOperatorInvocation('a + 1');
    assertResolvedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  operator: +
  rightOperand: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::_
    staticType: int
  binaryOperator: add
  element: <testLibrary>::@extension::E::@method::+
  staticType: int
V1: BinaryExpression
  leftOperand: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  operator: +
  rightOperand: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::_
    staticType: int
  element: <testLibrary>::@extension::E::@method::+
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_instance_operator_binary_undefinedTarget() async {
    // Ensure that there is no exception thrown while resolving the code.
    await resolveTestCodeWithDiagnostics('''
extension on Object {}
var a = b + c;
//      ^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'b'.
//          ^
// [diag.undefinedUnqualifiedNameReadNotFound] Undefined name 'c'.
''');
  }

  test_instance_operator_index_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void operator [](int index) {}
}
extension E on C {
  void operator [](int index) {}
}
f(C c) {
  c[2];
}
''');
    var node = result.findNode.receiverIndexExpression('c[2]');
    assertResolvedNodeText(node, r'''
ReceiverIndexExpression
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  resolution: MethodIndexReadResolution
    element: <testLibrary>::@class::C::@method::[]
    type: void
  staticType: void
V1: IndexExpression
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  element: <testLibrary>::@class::C::@method::[]
  staticType: void
''');
  }

  test_instance_operator_index_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  void operator [](int index) {}
}
g(int Function(int) f) {
  f[2];
}
''');
    var node = result.findNode.receiverIndexExpression('f[2]');
    assertResolvedNodeText(node, r'''
ReceiverIndexExpression
  receiver: UnqualifiedNameExpression
    name: f
    resolution: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      type: int Function(int)
    staticType: int Function(int)
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  resolution: MethodIndexReadResolution
    element: <testLibrary>::@extension::E::@method::[]
    type: void
  staticType: void
V1: IndexExpression
  target: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::g::@formalParameter::f
    staticType: int Function(int)
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  element: <testLibrary>::@extension::E::@method::[]
  staticType: void
''');
  }

  test_instance_operator_index_fromExtension_interfaceType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  void operator [](int index) {}
}
f(C c) {
  c[2];
}
''');
    var node = result.findNode.receiverIndexExpression('c[2]');
    assertResolvedNodeText(node, r'''
ReceiverIndexExpression
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  resolution: MethodIndexReadResolution
    element: <testLibrary>::@extension::E::@method::[]
    type: void
  staticType: void
V1: IndexExpression
  target: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  element: <testLibrary>::@extension::E::@method::[]
  staticType: void
''');
  }

  test_instance_operator_index_fromInstance_nullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int? {
  int operator [](int index) => 0;
}

f(int? a) {
  a[0];
}
''');
    var node = result.findNode.receiverIndexExpression('a[0]');
    assertResolvedNodeText(node, r'''
ReceiverIndexExpression
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int?
    staticType: int?
  leftBracket: [
  index: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  resolution: MethodIndexReadResolution
    element: <testLibrary>::@extension::E::@method::[]
    type: int
  staticType: int
V1: IndexExpression
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int?
  leftBracket: [
  index: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  element: <testLibrary>::@extension::E::@method::[]
  staticType: int
''');
  }

  test_instance_operator_index_fromInstance_nullAware() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  int operator [](int index) => 0;
}

f(int? a) {
  a?[0];
}
''');
    var node = result.findNode.receiverIndexExpression('a?[0]');
    assertResolvedNodeText(node, r'''
ReceiverIndexExpression
  receiver: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: int?
    staticType: int?
  question: ?
  leftBracket: [
  index: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  resolution: MethodIndexReadResolution
    element: <testLibrary>::@extension::E::@method::[]
    type: int?
  staticType: int?
V1: IndexExpression
  target: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: int?
  question: ?
  leftBracket: [
  index: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  element: <testLibrary>::@extension::E::@method::[]
  staticType: int?
''');
  }

  test_instance_operator_indexEquals_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void operator []=(int index, int value) {}
}
extension E on C {
  void operator []=(int index, int value) {}
}
f(C c) {
  c[2] = 1;
}
''');
    var node = result.findNode.directAssignment('[2] =');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverIndexAssignmentTarget
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::c
        type: C
      staticType: C
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@class::C::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    read: <null>
    write: MethodIndexWriteResolution
      element: <testLibrary>::@class::C::@method::[]=
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@class::C::@method::[]=::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: IndexExpression
    target: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::f::@formalParameter::c
      staticType: C
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@class::C::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@class::C::@method::[]=::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@class::C::@method::[]=
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_operator_indexEquals_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  void operator []=(int index, int value) {}
}
g(int Function(int) f) {
  f[2] = 3;
}
''');
    var node = result.findNode.directAssignment('f[2]');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverIndexAssignmentTarget
    receiver: UnqualifiedNameExpression
      name: f
      resolution: VariableReadResolution
        element: <testLibrary>::@function::g::@formalParameter::f
        type: int Function(int)
      staticType: int Function(int)
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    read: <null>
    write: MethodIndexWriteResolution
      element: <testLibrary>::@extension::E::@method::[]=
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: IndexExpression
    target: SimpleIdentifier
      token: f
      element: <testLibrary>::@function::g::@formalParameter::f
      staticType: int Function(int)
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@method::[]=
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_operator_indexEquals_fromExtension_interfaceType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  void operator []=(int index, int value) {}
}
f(C c) {
  c[2] = 3;
}
''');
    var node = result.findNode.directAssignment('c[2]');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverIndexAssignmentTarget
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::c
        type: C
      staticType: C
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    read: <null>
    write: MethodIndexWriteResolution
      element: <testLibrary>::@extension::E::@method::[]=
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: IndexExpression
    target: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::f::@formalParameter::c
      staticType: C
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@method::[]=
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_operator_postfix_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  C operator +(int i) => this;
}
extension E on C {
  C operator +(int i) => this;
}
f(C c) {
  c++;
}
''');
    var node = result.findNode.incrementOrDecrement('++');
    assertResolvedNodeText(node, r'''
IncrementOrDecrementExpression
  target: UnqualifiedNameAssignmentTarget
    name: c
    read: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    write: VariableWriteResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      acceptedType: C
  operator: ++
  operation: increment
  position: postfix
  element: <testLibrary>::@class::C::@method::+
  operatorResultType: C
  staticType: C
V1: PostfixExpression
  operand: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: null
  operator: ++
  readElement: <testLibrary>::@function::f::@formalParameter::c
  readType: C
  writeElement: <testLibrary>::@function::f::@formalParameter::c
  writeType: C
  element: <testLibrary>::@class::C::@method::+
  staticType: C
''');
  }

  test_instance_operator_postfix_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  int Function(int) operator +(int i) => this;
}
g(int Function(int) f) {
  f++;
}
''');
    var node = result.findNode.incrementOrDecrement('++');
    assertResolvedNodeText(node, r'''
IncrementOrDecrementExpression
  target: UnqualifiedNameAssignmentTarget
    name: f
    read: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      type: int Function(int)
    write: VariableWriteResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      acceptedType: int Function(int)
  operator: ++
  operation: increment
  position: postfix
  element: <testLibrary>::@extension::E::@method::+
  operatorResultType: int Function(int)
  staticType: int Function(int)
V1: PostfixExpression
  operand: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::g::@formalParameter::f
    staticType: null
  operator: ++
  readElement: <testLibrary>::@function::g::@formalParameter::f
  readType: int Function(int)
  writeElement: <testLibrary>::@function::g::@formalParameter::f
  writeType: int Function(int)
  element: <testLibrary>::@extension::E::@method::+
  staticType: int Function(int)
''');
  }

  test_instance_operator_postfix_fromExtension_interfaceType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  C operator +(int i) => this;
}
f(C c) {
  c++;
}
''');
    var node = result.findNode.incrementOrDecrement('++');
    assertResolvedNodeText(node, r'''
IncrementOrDecrementExpression
  target: UnqualifiedNameAssignmentTarget
    name: c
    read: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    write: VariableWriteResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      acceptedType: C
  operator: ++
  operation: increment
  position: postfix
  element: <testLibrary>::@extension::E::@method::+
  operatorResultType: C
  staticType: C
V1: PostfixExpression
  operand: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: null
  operator: ++
  readElement: <testLibrary>::@function::f::@formalParameter::c
  readType: C
  writeElement: <testLibrary>::@function::f::@formalParameter::c
  writeType: C
  element: <testLibrary>::@extension::E::@method::+
  staticType: C
''');
  }

  test_instance_operator_postfixInc_fromInstance_nullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A? {
  A? operator +(int _) => this;
}

f(A? a) {
  a++;
}
''');
    var node = result.findNode.incrementOrDecrement('a++');
    assertResolvedNodeText(node, r'''
IncrementOrDecrementExpression
  target: UnqualifiedNameAssignmentTarget
    name: a
    read: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    write: VariableWriteResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      acceptedType: A?
  operator: ++
  operation: increment
  position: postfix
  element: <testLibrary>::@extension::E::@method::+
  operatorResultType: A?
  staticType: A?
V1: PostfixExpression
  operand: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: null
  operator: ++
  readElement: <testLibrary>::@function::f::@formalParameter::a
  readType: A?
  writeElement: <testLibrary>::@function::f::@formalParameter::a
  writeType: A?
  element: <testLibrary>::@extension::E::@method::+
  staticType: A?
''');
  }

  test_instance_operator_prefix_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  C operator +(int i) => this;
}
extension E on C {
  C operator +(int i) => this;
}
f(C c) {
  ++c;
}
''');
    var node = result.findNode.incrementOrDecrement('++');
    assertResolvedNodeText(node, r'''
IncrementOrDecrementExpression
  operator: ++
  target: UnqualifiedNameAssignmentTarget
    name: c
    read: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    write: VariableWriteResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      acceptedType: C
  operation: increment
  position: prefix
  element: <testLibrary>::@class::C::@method::+
  operatorResultType: C
  staticType: C
V1: PrefixExpression
  operator: ++
  operand: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: null
  readElement: <testLibrary>::@function::f::@formalParameter::c
  readType: C
  writeElement: <testLibrary>::@function::f::@formalParameter::c
  writeType: C
  element: <testLibrary>::@class::C::@method::+
  staticType: C
''');
  }

  test_instance_operator_prefix_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  int Function(int) operator +(int i) => this;
}
g(int Function(int) f) {
  ++f;
}
''');
    var node = result.findNode.incrementOrDecrement('++');
    assertResolvedNodeText(node, r'''
IncrementOrDecrementExpression
  operator: ++
  target: UnqualifiedNameAssignmentTarget
    name: f
    read: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      type: int Function(int)
    write: VariableWriteResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      acceptedType: int Function(int)
  operation: increment
  position: prefix
  element: <testLibrary>::@extension::E::@method::+
  operatorResultType: int Function(int)
  staticType: int Function(int)
V1: PrefixExpression
  operator: ++
  operand: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::g::@formalParameter::f
    staticType: null
  readElement: <testLibrary>::@function::g::@formalParameter::f
  readType: int Function(int)
  writeElement: <testLibrary>::@function::g::@formalParameter::f
  writeType: int Function(int)
  element: <testLibrary>::@extension::E::@method::+
  staticType: int Function(int)
''');
  }

  test_instance_operator_prefix_fromExtension_interfaceType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  C operator +(int i) => this;
}
f(C c) {
  ++c;
}
''');
    var node = result.findNode.incrementOrDecrement('++');
    assertResolvedNodeText(node, r'''
IncrementOrDecrementExpression
  operator: ++
  target: UnqualifiedNameAssignmentTarget
    name: c
    read: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    write: VariableWriteResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      acceptedType: C
  operation: increment
  position: prefix
  element: <testLibrary>::@extension::E::@method::+
  operatorResultType: C
  staticType: C
V1: PrefixExpression
  operator: ++
  operand: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: null
  readElement: <testLibrary>::@function::f::@formalParameter::c
  readType: C
  writeElement: <testLibrary>::@function::f::@formalParameter::c
  writeType: C
  element: <testLibrary>::@extension::E::@method::+
  staticType: C
''');
  }

  test_instance_operator_prefixInc_fromInstance_nullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A? {
  A? operator +(int _) => this;
}

f(A? a) {
  ++a;
}
''');
    var node = result.findNode.incrementOrDecrement('++a');
    assertResolvedNodeText(node, r'''
IncrementOrDecrementExpression
  operator: ++
  target: UnqualifiedNameAssignmentTarget
    name: a
    read: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    write: VariableWriteResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      acceptedType: A?
  operation: increment
  position: prefix
  element: <testLibrary>::@extension::E::@method::+
  operatorResultType: A?
  staticType: A?
V1: PrefixExpression
  operator: ++
  operand: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: null
  readElement: <testLibrary>::@function::f::@formalParameter::a
  readType: A?
  writeElement: <testLibrary>::@function::f::@formalParameter::a
  writeType: A?
  element: <testLibrary>::@extension::E::@method::+
  staticType: A?
''');
  }

  test_instance_operator_unary_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  C operator -() => this;
}
extension E on C {
  C operator -() => this;
}
f(C c) {
  -c;
}
''');
    var node = result.findNode.singleUnaryOperatorInvocation;
    assertResolvedNodeText(node, r'''
UnaryOperatorInvocation
  operator: -
  operand: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  unaryOperator: negate
  element: <testLibrary>::@class::C::@method::unary-
  staticType: C
V1: PrefixExpression
  operator: -
  operand: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  element: <testLibrary>::@class::C::@method::unary-
  staticType: C
''');
  }

  test_instance_operator_unary_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  void operator -() {}
}
g(int Function(int) f) {
  -f;
}
''');
    var node = result.findNode.singleUnaryOperatorInvocation;
    assertResolvedNodeText(node, r'''
UnaryOperatorInvocation
  operator: -
  operand: UnqualifiedNameExpression
    name: f
    resolution: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      type: int Function(int)
    staticType: int Function(int)
  unaryOperator: negate
  element: <testLibrary>::@extension::E::@method::unary-
  staticType: void
V1: PrefixExpression
  operator: -
  operand: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::g::@formalParameter::f
    staticType: int Function(int)
  element: <testLibrary>::@extension::E::@method::unary-
  staticType: void
''');
  }

  test_instance_operator_unary_fromExtension_interfaceType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  C operator -() => this;
}
f(C c) {
  -c;
}
''');
    var node = result.findNode.singleUnaryOperatorInvocation;
    assertResolvedNodeText(node, r'''
UnaryOperatorInvocation
  operator: -
  operand: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  unaryOperator: negate
  element: <testLibrary>::@extension::E::@method::unary-
  staticType: C
V1: PrefixExpression
  operator: -
  operand: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  element: <testLibrary>::@extension::E::@method::unary-
  staticType: C
''');
  }

  test_instance_operator_unaryMinus_fromInstance_nullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A? {
  A? operator -() => this;
}

f(A? a) {
  -a;
}
''');
    var node = result.findNode.singleUnaryOperatorInvocation;
    assertResolvedNodeText(node, r'''
UnaryOperatorInvocation
  operator: -
  operand: UnqualifiedNameExpression
    name: a
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::a
      type: A?
    staticType: A?
  unaryOperator: negate
  element: <testLibrary>::@extension::E::@method::unary-
  staticType: A?
V1: PrefixExpression
  operator: -
  operand: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::f::@formalParameter::a
    staticType: A?
  element: <testLibrary>::@extension::E::@method::unary-
  staticType: A?
''');
  }

  test_instance_setter_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  set a(int x) {}
}
g(int Function(int) f) {
  f.a = 1;
}
''');
    var node = result.findNode.directAssignment('a = 1');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: UnqualifiedNameExpression
      name: f
      resolution: VariableReadResolution
        element: <testLibrary>::@function::g::@formalParameter::f
        type: int Function(int)
      staticType: int Function(int)
    operator: .
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: f
      element: <testLibrary>::@function::g::@formalParameter::f
      staticType: int Function(int)
    period: .
    identifier: SimpleIdentifier
      token: a
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_setter_fromInstance_extensionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {}

extension E on A {
  set foo(int _) {}
}

void f(A a) {
  a.foo = 0;
}
''');

    var node = result.findNode.singleDirectAssignment;
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: UnqualifiedNameExpression
      name: a
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::a
        type: A
      staticType: A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::_
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: a
      element: <testLibrary>::@function::f::@formalParameter::a
      staticType: A
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_setter_fromInstance_nullable() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int? {
  set foo(int _) {}
}

f(int? a) {
  a.foo = 1;
}
''');
    var node = result.findNode.directAssignment('foo = 1');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: UnqualifiedNameExpression
      name: a
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::a
        type: int?
      staticType: int?
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::_
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: a
      element: <testLibrary>::@function::f::@formalParameter::a
      staticType: int?
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_setter_fromInstance_nullAware() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  set foo(int _) {}
}

f(int? a) {
  a?.foo = 1;
}
''');
    var node = result.findNode.directAssignment('foo = 1');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: UnqualifiedNameExpression
      name: a
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::a
        type: int?
      staticType: int?
    operator: ?.
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::_
    staticType: int
  staticType: int?
V1: AssignmentExpression
  leftHandSide: PropertyAccess
    target: SimpleIdentifier
      token: a
      element: <testLibrary>::@function::f::@formalParameter::a
      staticType: int?
    operator: ?.
    propertyName: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int?
''');
  }

  test_instance_setter_oneMatch() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  set a(int x) {}
}

f(C c) {
  c.a = 1;
}
''');
    var node = result.findNode.directAssignment('a = 1');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: UnqualifiedNameExpression
      name: c
      resolution: VariableReadResolution
        element: <testLibrary>::@function::f::@formalParameter::c
        type: C
      staticType: C
    operator: .
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: c
      element: <testLibrary>::@function::f::@formalParameter::c
      staticType: C
    period: .
    identifier: SimpleIdentifier
      token: a
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_tearoff_fromExtension_functionType() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int Function(int) {
  void a(int x) {}
}
g(int Function(int) f) => f.a;
''');
    var node = result.findNode.receiverPropertyExtraction('a;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: f
    resolution: VariableReadResolution
      element: <testLibrary>::@function::g::@formalParameter::f
      type: int Function(int)
    staticType: int Function(int)
  operator: .
  name: a
  resolution: ExecutableTearOffResolution
    element: <testLibrary>::@extension::E::@method::a
    type: void Function(int)
  staticType: void Function(int)
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: f
    element: <testLibrary>::@function::g::@formalParameter::f
    staticType: int Function(int)
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function(int)
  element: <testLibrary>::@extension::E::@method::a
  staticType: void Function(int)
''');
  }

  test_instance_tearoff_fromExtension_interfaceType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  void a(int x) {}
}

f(C c) => c.a;
''');
    var node = result.findNode.receiverPropertyExtraction('a;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: UnqualifiedNameExpression
    name: c
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::c
      type: C
    staticType: C
  operator: .
  name: a
  resolution: ExecutableTearOffResolution
    element: <testLibrary>::@extension::E::@method::a
    type: void Function(int)
  staticType: void Function(int)
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: c
    element: <testLibrary>::@function::f::@formalParameter::c
    staticType: C
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function(int)
  element: <testLibrary>::@extension::E::@method::a
  staticType: void Function(int)
''');
  }

  test_static_field_importedWithPrefix() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}

extension E on C {
  static int a = 1;
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'lib.dart' as p;

f() {
  p.E.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('p.E.a;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: E
    element: package:test/lib.dart::@extension::E
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: package:test/lib.dart::@extension::E::@getter::a
    type: int
  staticType: int
V1: PropertyAccess
  target: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: E
      element: package:test/lib.dart::@extension::E
      staticType: null
    element: package:test/lib.dart::@extension::E
    staticType: null
  operator: .
  propertyName: SimpleIdentifier
    token: a
    element: package:test/lib.dart::@extension::E::@getter::a
    staticType: int
  staticType: int
''');
  }

  test_static_field_local() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static int a = 1;
}

f() {
  E.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('E.a;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: E
    element: <testLibrary>::@extension::E
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: E
    element: <testLibrary>::@extension::E
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@getter::a
    staticType: int
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_static_getter_failure_beforeStaticExtensions() async {
    var result = await resolveTestCodeWithDiagnostics('''
// %before-language-feature: static-extensions
class A {}

extension E on A {
  static int get foo => 0;
}

void f() {
  A.foo;
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'foo'.
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  resolution: InvalidNamedReadResolution
    recoveryElement: <null>
  staticType: InvalidType
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <null>
    staticType: InvalidType
  element: <null>
  staticType: InvalidType
''');
  }

  test_static_getter_failure_onDynamic() async {
    await resolveTestCodeWithDiagnostics('''
extension E on dynamic {
  static int get foo => 0;
}

void f() {
  dynamic.foo;
//        ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'Type'.
}
''');
  }

  test_static_getter_failure_onFutureOr() async {
    await resolveTestCodeWithDiagnostics('''
import 'dart:async';

extension E on FutureOr<int> {
  static int get foo => 0;
}

void f() {
  FutureOr.foo;
//         ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'FutureOr' doesn't have a static member or constructor named 'foo'.
}
''');
  }

  test_static_getter_failure_onNever() async {
    await resolveTestCodeWithDiagnostics('''
extension E on Never {
  static int get foo => 0;
}

void f() {
  Never.foo;
//      ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'Type'.
}
''');
  }

  test_static_getter_failure_onTypeVariable() async {
    await resolveTestCodeWithDiagnostics('''
extension E<X extends String> on X {
  static int get foo => 0;
}

void f() {
  String.foo;
//       ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'String' doesn't have a static member or constructor named 'foo'.
}
''');
  }

  test_static_getter_importedWithPrefix() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}

extension E on C {
  static int get a => 1;
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'lib.dart' as p;

f() {
  p.E.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('p.E.a;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: E
    element: package:test/lib.dart::@extension::E
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: package:test/lib.dart::@extension::E::@getter::a
    type: int
  staticType: int
V1: PropertyAccess
  target: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: E
      element: package:test/lib.dart::@extension::E
      staticType: null
    element: package:test/lib.dart::@extension::E
    staticType: null
  operator: .
  propertyName: SimpleIdentifier
    token: a
    element: package:test/lib.dart::@extension::E::@getter::a
    staticType: int
  staticType: int
''');
  }

  test_static_getter_local() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static int get a => 1;
}

f() {
  E.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('E.a;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: E
    element: <testLibrary>::@extension::E
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: E
    element: <testLibrary>::@extension::E
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@getter::a
    staticType: int
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_static_getter_success_functionTyped() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A {
  static int Function(int) get foo => (x) => x;
}

void f() {
  A.foo(0);
}
''');

    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int Function(int)
  staticType: int Function(int)
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int Function(int)
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int Function(int)
''');
  }

  test_static_getter_success_instanceGetterInClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  int get foo => 0;
}

extension E on C {
  static int get foo => 0;
}

void f() {
  C.foo;
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: C
    element: <testLibrary>::@class::C
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onClass_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');

    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onClass_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

extension E on A<String> {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onClass_viaTypedef_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

typedef T = A;

extension E on T {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');

    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onClass_viaTypedef_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

typedef T<Y> = A<Y>;

extension E on T<String> {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');

    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onEnum_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A { element; }

extension E on A {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@enum::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@enum::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onEnum_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A<X> { element; }

extension E on A<String> {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@enum::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@enum::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onExtensionType_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(Object? it) {}

extension E on A {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@extensionType::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@extensionType::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onExtensionType_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A<X>(Object? it) {}

extension E on A<String> {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@extensionType::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@extensionType::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onMixin_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin A {}

extension E on A {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@mixin::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@mixin::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onMixin_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin A<X> {}

extension E on A<String> {
  static int get foo => 0;
}

void f() {
  A.foo;
}
''');
    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@mixin::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@mixin::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onTypedef_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

typedef T = A;

extension E on T {
  static int get foo => 0;
}

void f() {
  T.foo;
}
''');

    var node = result.findNode.receiverPropertyExtraction('T.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: T
    element: <testLibrary>::@typeAlias::T
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: T
    element: <testLibrary>::@typeAlias::T
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_onTypedef_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

typedef T<Y> = A<Y>;

extension E on T<String> {
  static int get foo => 0;
}

void f() {
  T.foo;
}
''');

    var node = result.findNode.receiverPropertyExtraction('T.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: T
    element: <testLibrary>::@typeAlias::T
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: T
    element: <testLibrary>::@typeAlias::T
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getter_success_privateConstructorInClass_otherLibrary() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  C._foo();
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';

extension E on C {
  static int get _foo => 0;
}

void f() {
  C._foo;
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: C
    element: package:test/a.dart::@class::C
  operator: .
  name: _foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::_foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: C
    element: package:test/a.dart::@class::C
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: _foo
    element: <testLibrary>::@extension::E::@getter::_foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::_foo
  staticType: int
''');
  }

  test_static_getter_success_privateGetterInClass_otherLibrary() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static int get _foo => 0;
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';

extension E on C {
  static int get _foo => 0;
}

void f() {
  C._foo;
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: C
    element: package:test/a.dart::@class::C
  operator: .
  name: _foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::_foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: C
    element: package:test/a.dart::@class::C
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: _foo
    element: <testLibrary>::@extension::E::@getter::_foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::_foo
  staticType: int
''');
  }

  test_static_getter_success_withAnotherExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A {
  static int get foo => 0;
}

extension Other on A {
  static void bar() {}
}

int f() => A.foo;
''');

    var node = result.findNode.receiverPropertyExtraction('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@class::A
  operator: .
  name: foo
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::foo
    type: int
  staticType: int
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: int
  element: <testLibrary>::@extension::E::@getter::foo
  staticType: int
''');
  }

  test_static_getterAndSetter_success_differentExtensions() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static int get foo => 0;
}

extension E2 on C {
  static set foo(int _) {}
}

void f() {
  C.foo += 1;
}
''');

    var node = result.findNode.singleCompoundAssignment;
    assertResolvedNodeText(node, r'''
CompoundAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: C
      element: <testLibrary>::@class::C
    operator: .
    name: foo
    read: GetterInvocationResolution
      element: <testLibrary>::@extension::E1::@getter::foo
      type: int
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E2::@setter::foo
      acceptedType: int
  operator: +=
  value: IntegerLiteral
    literal: 1
    correspondingParameter: dart:core::@class::num::@method::+::@formalParameter::other
    staticType: int
  binaryOperator: add
  element: dart:core::@class::num::@method::+
  operatorResultType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: C
      element: <testLibrary>::@class::C
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: +=
  rightHandSide: IntegerLiteral
    literal: 1
    correspondingParameter: dart:core::@class::num::@method::+::@formalParameter::other
    staticType: int
  readElement: <testLibrary>::@extension::E1::@getter::foo
  readType: int
  writeElement: <testLibrary>::@extension::E2::@setter::foo
  writeType: int
  element: dart:core::@class::num::@method::+
  staticType: int
''');
  }

  test_static_method_failure_conflictWithStaticSetterInClass() async {
    await resolveTestCodeWithDiagnostics('''
class A {
  static set foo(int _) {}
}

extension E on A {
  static int foo() => 0;
}

void f() {
  A.foo();
//  ^^^
// [diag.undefinedStaticMemberReadSetterOnly] There's a static setter 'foo' in the class 'A', but no getter.
}
''');
  }

  test_static_method_failure_onDynamic() async {
    await resolveTestCodeWithDiagnostics('''
extension E on dynamic {
  static void foo() {}
}

void f() {
  dynamic.foo();
//        ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'Type'.
}
''');
  }

  test_static_method_failure_onFutureOr() async {
    await resolveTestCodeWithDiagnostics('''
import 'dart:async';

extension E on FutureOr<int> {
  static void foo() {}
}

void f() {
  FutureOr.foo();
//         ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'FutureOr' doesn't have a static member or constructor named 'foo'.
}
''');
  }

  test_static_method_failure_onNever() async {
    await resolveTestCodeWithDiagnostics('''
extension E on Never {
  static void foo() {}
}

void f() {
  Never.foo();
//      ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'Type'.
}
''');
  }

  test_static_method_failure_onTypeVariable() async {
    await resolveTestCodeWithDiagnostics('''
extension E<X extends String> on X {
  static void foo() {}
}

void f() {
  String.foo();
//       ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'String' doesn't have a static member or constructor named 'foo'.
}
''');
  }

  test_static_method_failure_withWrongName() async {
    await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A {
  static void bar() {}
}

void f() {
  A.foo();
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'foo'.
}
''');
  }

  test_static_method_importedWithPrefix() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}

extension E on C {
  static void a() {}
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'lib.dart' as p;

f() {
  p.E.a();
}
''');
    var node = result.findNode.receiverMethodInvocation('E.a()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    importPrefix: ImportPrefixReference
      name: p
      period: .
      element: <testLibraryFragment>::@prefix::p
    name: E
    element: package:test/lib.dart::@extension::E
  operator: .
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: package:test/lib.dart::@extension::E::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: E
      element: package:test/lib.dart::@extension::E
      staticType: null
    element: package:test/lib.dart::@extension::E
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: a
    element: package:test/lib.dart::@extension::E::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_static_method_local() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static void a() {}
}

f() {
  E.a();
}
''');
    var node = result.findNode.receiverMethodInvocation('E.a()');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: E
    element: <testLibrary>::@extension::E
  operator: .
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: E
    element: <testLibrary>::@extension::E
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_static_method_success_instanceMethodInClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  void foo() {}
}

extension E on C {
  static void foo() {}
}

void f() {
  C.foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: C
    element: <testLibrary>::@class::C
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
    token: C
    element: <testLibrary>::@class::C
    staticType: null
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

  test_static_method_success_onClass_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A {
  static void foo() {}
}

void f() {
  A.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('A.foo');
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
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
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

  test_static_method_success_onClass_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

extension E on A<String> {
  static void foo() {}
}

void f() {
  A.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('A.foo');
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
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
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

  test_static_method_success_onClass_viaTypedef_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

typedef T = A;

extension E on T {
  static void foo() {}
}

void f() {
  A.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('A.foo');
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
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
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

  test_static_method_success_onClass_viaTypedef_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

typedef T<Y> = A<Y>;

extension E on T<String> {
  static void foo() {}
}

void f() {
  A.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('A.foo');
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
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::foo
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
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

  test_static_method_success_onEnum_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A { element; }

extension E on A {
  static void foo() {}
}

void f() {
  A.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@enum::A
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
    token: A
    element: <testLibrary>::@enum::A
    staticType: null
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

  test_static_method_success_onEnum_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A<X> { element; }

extension E on A<String> {
  static void foo() {}
}

void f() {
  A.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@enum::A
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
    token: A
    element: <testLibrary>::@enum::A
    staticType: null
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

  test_static_method_success_onExtensionType_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(Object? it) {}

extension E on A {
  static void foo() {}
}

void f() {
  A.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('A.foo');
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
    element: <testLibrary>::@extension::E::@method::foo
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
    element: <testLibrary>::@extension::E::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_static_method_success_onExtensionType_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A<X>(Object? it) {}

extension E on A<String> {
  static void foo() {}
}

void f() {
  A.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('A.foo');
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
    element: <testLibrary>::@extension::E::@method::foo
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
    element: <testLibrary>::@extension::E::@method::foo
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_static_method_success_onMixin_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin A {}

extension E on A {
  static void foo() {}
}

void f() {
  A.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@mixin::A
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
    token: A
    element: <testLibrary>::@mixin::A
    staticType: null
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

  test_static_method_success_onMixin_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin A<X> {}

extension E on A<String> {
  static void foo() {}
}

void f() {
  A.foo();
}
''');
    var node = result.findNode.receiverMethodInvocation('A.foo');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: A
    element: <testLibrary>::@mixin::A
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
    token: A
    element: <testLibrary>::@mixin::A
    staticType: null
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

  test_static_method_success_onTypedef_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

typedef T = A;

extension E on T {
  static void foo() {}
}

void f() {
  T.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('T.foo');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: T
    element: <testLibrary>::@typeAlias::T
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
    token: T
    element: <testLibrary>::@typeAlias::T
    staticType: null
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

  test_static_method_success_onTypedef_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

typedef T<Y> = A<Y>;

extension E on T<String> {
  static void foo() {}
}

void f() {
  T.foo();
}
''');

    var node = result.findNode.receiverMethodInvocation('T.foo');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: T
    element: <testLibrary>::@typeAlias::T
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
    token: T
    element: <testLibrary>::@typeAlias::T
    staticType: null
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

  test_static_method_success_privateConstructorInClass_otherLibrary() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  C._foo();
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';

extension E on C {
  static int _foo() => 0;
}

void f() {
  C._foo();
}
''');

    var node = result.findNode.singleReceiverMethodInvocation;
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: StaticQualifier
    name: C
    element: package:test/a.dart::@class::C
  operator: .
  name: _foo
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::_foo
    invokeType: int Function()
    type: int
  staticType: int
V1: MethodInvocation
  target: SimpleIdentifier
    token: C
    element: package:test/a.dart::@class::C
    staticType: null
  operator: .
  methodName: SimpleIdentifier
    token: _foo
    element: <testLibrary>::@extension::E::@method::_foo
    staticType: int Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: int Function()
  staticType: int
''');
  }

  test_static_setter_failure_onDynamic() async {
    await resolveTestCodeWithDiagnostics('''
extension E on dynamic {
  static void set foo(int value) {}
}

void f() {
  dynamic.foo = 0;
//        ^^^
// [diag.undefinedInstanceMemberWriteNotFound] The setter 'foo' isn't defined for the type 'Type'.
}
''');
  }

  test_static_setter_failure_onFutureOr() async {
    await resolveTestCodeWithDiagnostics('''
import 'dart:async';

extension E on FutureOr<int> {
  static void set foo(int value) {}
}

void f() {
  FutureOr.foo = 0;
//         ^^^
// [diag.undefinedStaticMemberWriteNotFound] The class 'FutureOr' doesn't have a static setter named 'foo'.
}
''');
  }

  test_static_setter_failure_onNever() async {
    await resolveTestCodeWithDiagnostics('''
extension E on Never {
  static void set foo(int value) {}
}

void f() {
  Never.foo = 0;
//      ^^^
// [diag.undefinedInstanceMemberWriteNotFound] The setter 'foo' isn't defined for the type 'Type'.
}
''');
  }

  test_static_setter_failure_onTypeVariable() async {
    await resolveTestCodeWithDiagnostics('''
extension E<X extends String> on X {
  static void set foo(int value) {}
}

void f() {
  String.foo = 0;
//       ^^^
// [diag.undefinedStaticMemberWriteNotFound] The class 'String' doesn't have a static setter named 'foo'.
}
''');
  }

  test_static_setter_failure_setterLookupAsMethod() async {
    await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A {
  static set foo(int _) {}
}

void f() {
  A.foo(0);
//  ^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'foo'.
}
''');
  }

  test_static_setter_importedWithPrefix() async {
    newFile('$testPackageLibPath/lib.dart', '''
class C {}

extension E on C {
  static set a(int x) {}
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'lib.dart' as p;

f() {
  p.E.a = 3;
}
''');
    var node = result.findNode.directAssignment('a = 3');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      importPrefix: ImportPrefixReference
        name: p
        period: .
        element: <testLibraryFragment>::@prefix::p
      name: E
      element: package:test/lib.dart::@extension::E
    operator: .
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: package:test/lib.dart::@extension::E::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: package:test/lib.dart::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: E
        element: package:test/lib.dart::@extension::E
        staticType: null
      element: package:test/lib.dart::@extension::E
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: a
      element: <null>
      staticType: null
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: package:test/lib.dart::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  readElement: <null>
  readType: null
  writeElement: package:test/lib.dart::@extension::E::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_local() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static set a(int x) {}
}

f() {
  E.a = 3;
}
''');
    var node = result.findNode.directAssignment('a = 3');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: E
      element: <testLibrary>::@extension::E
    operator: .
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: a
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_instanceSetterInClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  set foo(int _) {}
}

extension E on C {
  static set foo(int _) {}
}

void f() {
  C.foo = 0;
}
''');

    var node = result.findNode.singleDirectAssignment;
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: C
      element: <testLibrary>::@class::C
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::_
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: C
      element: <testLibrary>::@class::C
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onClass_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

extension E on A {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');
    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@class::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onClass_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

extension E on A<String> {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');
    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@class::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onClass_viaTypedef_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

typedef T = A;

extension E on T {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');

    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@class::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onClass_viaTypedef_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

typedef T<Y> = A<Y>;

extension E on T<String> {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');

    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@class::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onEnum_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A { element; }

extension E on A {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');
    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@enum::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@enum::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onEnum_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A<X> { element; }

extension E on A<String> {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');
    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@enum::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@enum::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onExtensionType_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(Object? it) {}

extension E on A {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');
    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@extensionType::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onExtensionType_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A<X>(Object? it) {}

extension E on A<String> {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');
    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@extensionType::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onMixin_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin A {}

extension E on A {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');

    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@mixin::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@mixin::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onMixin_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin A<X> {}

extension E on A<String> {
  static void set foo(int value) {}
}

void f() {
  A.foo = 0;
}
''');

    var node = result.findNode.directAssignment('A.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@mixin::A
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@mixin::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onTypedef_noTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {}

typedef T = A;

extension E on T {
  static void set foo(int value) {}
}

void f() {
  T.foo = 0;
}
''');

    var node = result.findNode.directAssignment('T.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: T
      element: <testLibrary>::@typeAlias::T
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: T
      element: <testLibrary>::@typeAlias::T
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_success_onTypedef_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<X> {}

typedef T<Y> = A<Y>;

extension E on T<String> {
  static void set foo(int value) {}
}

void f() {
  T.foo = 0;
}
''');

    var node = result.findNode.directAssignment('T.foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: StaticQualifier
      name: T
      element: <testLibrary>::@typeAlias::T
    operator: .
    name: foo
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::foo
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: T
      element: <testLibrary>::@typeAlias::T
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::foo
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_tearoff() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static void a(int x) {}
}

f() => E.a;
''');
    var node = result.findNode.receiverPropertyExtraction('E.a;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: StaticQualifier
    name: E
    element: <testLibrary>::@extension::E
  operator: .
  name: a
  resolution: ExecutableTearOffResolution
    element: <testLibrary>::@extension::E::@method::a
    type: void Function(int)
  staticType: void Function(int)
V1: PrefixedIdentifier
  prefix: SimpleIdentifier
    token: E
    element: <testLibrary>::@extension::E
    staticType: null
  period: .
  identifier: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function(int)
  element: <testLibrary>::@extension::E::@method::a
  staticType: void Function(int)
''');
  }

  test_thisAccessOnDynamic() async {
    await resolveTestCodeWithDiagnostics('''
extension E on dynamic {
  int get d => 3;

  void testDynamic() {
    // Static type of `this` is dynamic, allows dynamic invocation.
    this.arglebargle();
  }
}
''');
  }

  test_thisAccessOnFunction() async {
    await resolveTestCodeWithDiagnostics('''
extension E on Function {
  int get f => 4;

  void testFunction() {
    // Static type of `this` is Function. Allows any dynamic invocation.
    this();
    this(1);
    this(x: 1);
    // No function can have both optional positional and named parameters.
  }
}
''');
  }
}

@reflectiveTest
class ExtensionMethodsInternalReferenceTest extends PubPackageResolutionTest {
  test_instance_call() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  int call(int x) => 0;
  int m() => this(2);
}
''');
    var node = result.findNode.callInvocation('this(2)');
    assertResolvedNodeText(node, r'''
CallInvocation
  receiver: ThisExpression
    thisKeyword: this
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    arguments2
      IntegerLiteral
        literal: 2
        correspondingParameter: <testLibrary>::@extension::E::@method::call::@formalParameter::x
        staticType: int
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::call
    invokeType: int Function(int)
    type: int
  staticType: int
V1: FunctionExpressionInvocation
  function: ThisExpression
    thisKeyword: this
    staticType: C
  argumentList: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 2
        correspondingParameter: <testLibrary>::@extension::E::@method::call::@formalParameter::x
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@extension::E::@method::call
  staticInvokeType: int Function(int)
  staticType: int
''');
  }

  test_instance_getter_asSetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E1 on int {
  int get foo => 0;
}

extension E2 on int {
  int get foo => 0;
  void f() {
    foo = 0;
//  ^^^
// [diag.undefinedUnqualifiedNameWriteGetterOnly] There's a getter 'foo', but no setter.
  }
}
''');
    var node = result.findNode.directAssignment('foo = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: foo
    read: <null>
    write: InvalidNamedWriteResolution
      recoveryElement: <testLibrary>::@extension::E2::@getter::foo
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <null>
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: foo
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <null>
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E2::@getter::foo
  writeType: InvalidType
  element: <null>
  staticType: int
''');
  }

  test_instance_getter_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  int get a => 1;
}

extension E on C {
  int get a => 1;
  int m() => a;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_instance_getter_fromThis_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  int get a => 1;
}

extension E on C {
  int get a => 1;
  int m() => this.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('this.a');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@class::C::@getter::a
    type: int
  staticType: int
V1: PropertyAccess
  target: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  propertyName: SimpleIdentifier
    token: a
    element: <testLibrary>::@class::C::@getter::a
    staticType: int
  staticType: int
''');
  }

  test_instance_getter_fromThis_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  int get a => 1;
  int m() => this.a;
}
''');

    var node = result.findNode.singleReceiverPropertyExtraction;
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: PropertyAccess
  target: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  propertyName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@getter::a
    staticType: int
  staticType: int
''');
  }

  test_instance_method_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void a() {}
}
extension E on C {
  void a() {}
  void b() { a(); }
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('a();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromThis_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void a() {}
}
extension E on C {
  void a() {}
  void b() { this.a(); }
}
''');
    var node = result.findNode.receiverMethodInvocation('this.a');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@class::C::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@class::C::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_method_fromThis_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  void a() {}
  void b() { this.a(); }
}
''');
    var node = result.findNode.receiverMethodInvocation('this.a');
    assertResolvedNodeText(node, r'''
ReceiverMethodInvocation
  receiver: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  target: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_instance_operator_binary_fromThis_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void operator +(int i) {}
}
extension E on C {
  void operator +(int i) {}
  void b() { this + 2; }
}
''');
    var node = result.findNode.binaryOperatorInvocation('+ ');
    assertResolvedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ThisExpression
    thisKeyword: this
    staticType: C
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::+::@formalParameter::i
    staticType: int
  binaryOperator: add
  element: <testLibrary>::@class::C::@method::+
  staticType: void
V1: BinaryExpression
  leftOperand: ThisExpression
    thisKeyword: this
    staticType: C
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::+::@formalParameter::i
    staticType: int
  element: <testLibrary>::@class::C::@method::+
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_instance_operator_binary_fromThis_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  void operator +(int i) {}
  void b() { this + 2; }
}
''');
    var node = result.findNode.binaryOperatorInvocation('+ ');
    assertResolvedNodeText(node, r'''
BinaryOperatorInvocation
  leftOperand: ThisExpression
    thisKeyword: this
    staticType: C
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::i
    staticType: int
  binaryOperator: add
  element: <testLibrary>::@extension::E::@method::+
  staticType: void
V1: BinaryExpression
  leftOperand: ThisExpression
    thisKeyword: this
    staticType: C
  operator: +
  rightOperand: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::+::@formalParameter::i
    staticType: int
  element: <testLibrary>::@extension::E::@method::+
  staticInvokeType: void Function(int)
  staticType: void
''');
  }

  test_instance_operator_index_fromThis_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void operator [](int index) {}
}
extension E on C {
  void operator [](int index) {}
  void b() { this[2]; }
}
''');
    var node = result.findNode.receiverIndexExpression('this[2]');
    assertResolvedNodeText(node, r'''
ReceiverIndexExpression
  receiver: ThisExpression
    thisKeyword: this
    staticType: C
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  resolution: MethodIndexReadResolution
    element: <testLibrary>::@class::C::@method::[]
    type: void
  staticType: void
V1: IndexExpression
  target: ThisExpression
    thisKeyword: this
    staticType: C
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@class::C::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  element: <testLibrary>::@class::C::@method::[]
  staticType: void
''');
  }

  test_instance_operator_index_fromThis_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  void operator [](int index) {}
  void b() { this[2]; }
}
''');
    var node = result.findNode.receiverIndexExpression('this[2]');
    assertResolvedNodeText(node, r'''
ReceiverIndexExpression
  receiver: ThisExpression
    thisKeyword: this
    staticType: C
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  resolution: MethodIndexReadResolution
    element: <testLibrary>::@extension::E::@method::[]
    type: void
  staticType: void
V1: IndexExpression
  target: ThisExpression
    thisKeyword: this
    staticType: C
  leftBracket: [
  index: IntegerLiteral
    literal: 2
    correspondingParameter: <testLibrary>::@extension::E::@method::[]::@formalParameter::index
    staticType: int
  rightBracket: ]
  element: <testLibrary>::@extension::E::@method::[]
  staticType: void
''');
  }

  test_instance_operator_indexEquals_fromThis_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void operator []=(int index, int value) {}
}
extension E on C {
  void operator []=(int index, int value) {}
  void b() { this[2] = 1; }
}
''');
    var node = result.findNode.directAssignment('this[2]');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverIndexAssignmentTarget
    receiver: ThisExpression
      thisKeyword: this
      staticType: C
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@class::C::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    read: <null>
    write: MethodIndexWriteResolution
      element: <testLibrary>::@class::C::@method::[]=
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@class::C::@method::[]=::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: IndexExpression
    target: ThisExpression
      thisKeyword: this
      staticType: C
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@class::C::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 1
    correspondingParameter: <testLibrary>::@class::C::@method::[]=::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@class::C::@method::[]=
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_operator_indexEquals_fromThis_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  void operator []=(int index, int value) {}
  void b() { this[2] = 3; }
}
''');
    var node = result.findNode.directAssignment('this[2]');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverIndexAssignmentTarget
    receiver: ThisExpression
      thisKeyword: this
      staticType: C
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    read: <null>
    write: MethodIndexWriteResolution
      element: <testLibrary>::@extension::E::@method::[]=
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::value
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: IndexExpression
    target: ThisExpression
      thisKeyword: this
      staticType: C
    leftBracket: [
    index: IntegerLiteral
      literal: 2
      correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::index
      staticType: int
    rightBracket: ]
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@method::[]=::@formalParameter::value
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@method::[]=
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_operator_unary_fromThis_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void operator -() {}
}
extension E on C {
  void operator -() {}
  void b() { -this; }
}
''');
    var node = result.findNode.singleUnaryOperatorInvocation;
    assertResolvedNodeText(node, r'''
UnaryOperatorInvocation
  operator: -
  operand: ThisExpression
    thisKeyword: this
    staticType: C
  unaryOperator: negate
  element: <testLibrary>::@class::C::@method::unary-
  staticType: void
V1: PrefixExpression
  operator: -
  operand: ThisExpression
    thisKeyword: this
    staticType: C
  element: <testLibrary>::@class::C::@method::unary-
  staticType: void
''');
  }

  test_instance_operator_unary_fromThis_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  void operator -() {}
  void b() { -this; }
}
''');
    var node = result.findNode.singleUnaryOperatorInvocation;
    assertResolvedNodeText(node, r'''
UnaryOperatorInvocation
  operator: -
  operand: ThisExpression
    thisKeyword: this
    staticType: C
  unaryOperator: negate
  element: <testLibrary>::@extension::E::@method::unary-
  staticType: void
V1: PrefixExpression
  operator: -
  operand: ThisExpression
    thisKeyword: this
    staticType: C
  element: <testLibrary>::@extension::E::@method::unary-
  staticType: void
''');
  }

  test_instance_setter_asGetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E1 on int {
  set foo(int _) {}
}

extension E2 on int {
  set foo(int _) {}
  void f() {
    foo;
//  ^^^
// [diag.undefinedUnqualifiedNameReadSetterOnly] There's a setter 'foo', but no getter.
  }
}
''');
    var node = result.findNode.unqualifiedNameExpression('foo;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: foo
  resolution: InvalidNamedReadResolution
    recoveryElement: <testLibrary>::@extension::E2::@setter::foo
  staticType: InvalidType
V1: SimpleIdentifier
  token: foo
  element: <testLibrary>::@extension::E2::@setter::foo
  staticType: InvalidType
''');
  }

  test_instance_setter_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  set a(int _) {}
}

extension E on C {
  set a(int _) {}
  void m() {
    a = 3;
  }
}
''');
    var node = result.findNode.directAssignment('a = 3');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::_
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: a
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_setter_fromThis_fromExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  set a(int _) {}
}

extension E on C {
  set a(int _) {}
  void m() {
    this.a = 3;
  }
}
''');
    var node = result.findNode.directAssignment('a = 3');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: ThisExpression
      thisKeyword: this
      staticType: C
    operator: .
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@class::C::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@class::C::@setter::a::@formalParameter::_
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PropertyAccess
    target: ThisExpression
      thisKeyword: this
      staticType: C
    operator: .
    propertyName: SimpleIdentifier
      token: a
      element: <null>
      staticType: null
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@class::C::@setter::a::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@class::C::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_setter_fromThis_fromExtension() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  set a(int _) {}
  void m() {
    this.a = 3;
  }
}
''');
    var node = result.findNode.directAssignment('a = 3');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: ReceiverPropertyAssignmentTarget
    receiver: ThisExpression
      thisKeyword: this
      staticType: C
    operator: .
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::_
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: PropertyAccess
    target: ThisExpression
      thisKeyword: this
      staticType: C
    operator: .
    propertyName: SimpleIdentifier
      token: a
      element: <null>
      staticType: null
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_instance_tearoff_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  void a(int x) {}
  get b => a;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: ExecutableTearOffResolution
    element: <testLibrary>::@extension::E::@method::a
    type: void Function(int)
  staticType: void Function(int)
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@method::a
  staticType: void Function(int)
''');
  }

  test_instance_tearoff_fromThis() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  void a(int x) {}
  get c => this.a;
}
''');
    var node = result.findNode.receiverPropertyExtraction('this.a;');
    assertResolvedNodeText(node, r'''
ReceiverPropertyExtraction
  receiver: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  name: a
  resolution: ExecutableTearOffResolution
    element: <testLibrary>::@extension::E::@method::a
    type: void Function(int)
  staticType: void Function(int)
V1: PropertyAccess
  target: ThisExpression
    thisKeyword: this
    staticType: C
  operator: .
  propertyName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function(int)
  staticType: void Function(int)
''');
  }

  test_static_field_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static int a = 1;
  int m() => a;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_static_field_fromStatic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static int a = 1;
  static int m() => a;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_static_getter_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static int get a => 1;
  int m() => a;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_static_getter_fromStatic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static int get a => 1;
  static int m() => a;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@extension::E::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@getter::a
  staticType: int
''');
  }

  test_static_method_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  static void a() {}
  void b() { a(); }
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('a();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_static_method_fromStatic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}
extension E on C {
  static void a() {}
  static void b() { a(); }
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('a();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@extension::E::@method::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@extension::E::@method::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_static_setter_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static set a(int x) {}
  void m() {
    a = 3;
  }
}
''');
    var node = result.findNode.directAssignment('a = 3');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: a
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_setter_fromStatic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static set a(int x) {}
  static void m() {
    a = 3;
  }
}
''');
    var node = result.findNode.directAssignment('a = 3');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@extension::E::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: a
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 3
    correspondingParameter: <testLibrary>::@extension::E::@setter::a::@formalParameter::x
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@extension::E::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_static_tearoff_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static void a(int x) {}
  get b => a;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: ExecutableTearOffResolution
    element: <testLibrary>::@extension::E::@method::a
    type: void Function(int)
  staticType: void Function(int)
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@method::a
  staticType: void Function(int)
''');
  }

  test_static_tearoff_fromStatic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {}

extension E on C {
  static void a(int x) {}
  static get c => a;
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: ExecutableTearOffResolution
    element: <testLibrary>::@extension::E::@method::a
    type: void Function(int)
  staticType: void Function(int)
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@extension::E::@method::a
  staticType: void Function(int)
''');
  }

  test_topLevel_function_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void a() {}
}

void a() {}

extension E on C {
  void b() {
    a();
  }
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('a();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_topLevel_function_fromStatic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  void a() {}
}

void a() {}

extension E on C {
  static void b() {
    a();
  }
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('a();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: a
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: <testLibrary>::@function::a
    invokeType: void Function()
    type: void
  staticType: void
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: a
    element: <testLibrary>::@function::a
    staticType: void Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: void Function()
  staticType: void
''');
  }

  test_topLevel_getter_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  int get a => 0;
}

int get a => 0;

extension E on C {
  void b() {
    a;
  }
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@getter::a
  staticType: int
''');
  }

  test_topLevel_getter_fromStatic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  int get a => 0;
}

int get a => 0;

extension E on C {
  static void b() {
    a;
  }
}
''');
    var node = result.findNode.unqualifiedNameExpression('a;');
    assertResolvedNodeText(node, r'''
UnqualifiedNameExpression
  name: a
  resolution: GetterInvocationResolution
    element: <testLibrary>::@getter::a
    type: int
  staticType: int
V1: SimpleIdentifier
  token: a
  element: <testLibrary>::@getter::a
  staticType: int
''');
  }

  test_topLevel_setter_fromInstance() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  set a(int _) {}
}

set a(int _) {}

extension E on C {
  void b() {
    a = 0;
  }
}
''');
    var node = result.findNode.directAssignment('a = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@setter::a::@formalParameter::_
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: a
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@setter::a::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }

  test_topLevel_setter_fromStatic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class C {
  set a(int _) {}
}

set a(int _) {}

extension E on C {
  static void b() {
    a = 0;
  }
}
''');
    var node = result.findNode.directAssignment('a = 0');
    assertResolvedNodeText(node, r'''
DirectAssignment
  target: UnqualifiedNameAssignmentTarget
    name: a
    read: <null>
    write: SetterInvocationResolution
      element: <testLibrary>::@setter::a
      acceptedType: int
  operator: =
  value: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@setter::a::@formalParameter::_
    staticType: int
  staticType: int
V1: AssignmentExpression
  leftHandSide: SimpleIdentifier
    token: a
    element: <null>
    staticType: null
  operator: =
  rightHandSide: IntegerLiteral
    literal: 0
    correspondingParameter: <testLibrary>::@setter::a::@formalParameter::_
    staticType: int
  readElement: <null>
  readType: null
  writeElement: <testLibrary>::@setter::a
  writeType: int
  element: <null>
  staticType: int
''');
  }
}
