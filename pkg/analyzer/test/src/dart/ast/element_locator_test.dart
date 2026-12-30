// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/element_locator.dart';
import 'package:analyzer_utilities/testing/tree_string_sink.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../util/diff.dart';
import '../../../util/element_printer.dart';
import '../resolution/context_collection_resolution.dart';
import '../resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    // ignore: analyzer_v1_ast_use
    defineReflectiveTests(ElementLocatorTest);
    defineReflectiveTests(ElementLocatorV2Test);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
@V1Ast('The V2 counterpart is ElementLocatorV2Test.')
class ElementLocatorTest extends PubPackageResolutionTest {
  test_locate_AssignedVariablePattern() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  int foo;
//    ^^^
// [diag.unusedLocalVariable] The value of the local variable 'foo' isn't used.
  (foo, _) = (0, 1);
}
''');
    var node = result.findNode.assignedVariablePattern('foo,');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
foo@17
''');
  }

  test_locate_AssignmentExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int x = 0;
void main() {
  x += 1;
}
''');
    var node = result.findNodeV1.assignment('+=');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core::@class::num::@method::+
''');
  }

  test_locate_BinaryExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
var x = 3 + 4;
''');
    var node = result.findNodeV1.binary('+');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core::@class::num::@method::+
''');
  }

  test_locate_CatchClauseParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  try {} catch (e, s) {}
//                 ^
// [diag.unusedCatchStack] The stack trace variable 's' isn't used and can be removed.
}
''');
    var node = result.findNode.catchClauseParameter('e');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
e@27
''');
    node = result.findNode.catchClauseParameter('s');
    element = ElementLocator.locate(node);
    _assertElement(element, r'''
s@30
''');
  }

  test_locate_ClassDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}
''');
    var node = result.findNodeV1.classDeclaration('class');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A
''');
  }

  test_locate_ConstructorDeclaration_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.foo();
}
''');
    var node = result.findNodeV1.constructor('A.foo()');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::foo
''');
  }

  test_locate_ConstructorDeclaration_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
}
''');
    var node = result.findNodeV1.constructor('A()');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_ConstructorSelector_EnumConstantArguments_EnumConstantDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v.named(); // 0
  const E.named();
}
''');
    var node = result.findNode.constructorSelector('named(); // 0');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@enum::E::@constructor::named
''');
  }

  test_locate_DeclaredVariablePattern() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Object? x) {
  if (x case int foo) {}
//               ^^^
// [diag.unusedLocalVariable] The value of the local variable 'foo' isn't used.
}
''');
    var node = result.findNode.declaredVariablePattern('foo');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
foo@37
''');
  }

  test_locate_DotShorthandConstructorInvocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void main() {
 A a = .new();
// ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
}
''');
    var node = V1Projection.toV1Expression(
      result.findNode.singleDotShorthandConstructorInvocation as ExpressionImpl,
    );
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_DotShorthandInvocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static A foo() => A();
}

void main() {
 A a = .foo();
// ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
}
''');
    var node = result.findNodeV1.singleDotShorthandInvocation;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::foo
''');
  }

  test_locate_DotShorthandPropertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static A foo = A();
}

void main() {
 A a = .foo;
// ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
}
''');
    var node = result.findNodeV1.singleDotShorthandPropertyAccess;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@getter::foo
''');
  }

  test_locate_DottedName_libraryDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
library foo.bar;
''');
    var node = result.findNode.singleDottedName;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>
''');
  }

  test_locate_EnumConstantDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  one
}
''');
    var node = result.findNodeV1.enumConstantDeclaration('one');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@enum::E::@field::one
''');
  }

  test_locate_ExportDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
export 'dart:core';
''');
    var node = result.findNode.export('export');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core
''');
  }

  test_locate_ExtensionDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension A on int {}
''');
    var node = result.findNodeV1.singleExtensionDeclaration;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extension::A
''');
  }

  test_locate_ExtensionTypeDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}
''');
    var node = result.findNodeV1.singleExtensionTypeDeclaration;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extensionType::A
''');
  }

  test_locate_FunctionDeclaration_local() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  int g() => 3;
//    ^
// [diag.unusedElement] The declaration 'g' isn't referenced.
}
''');
    var function = result.unit.declarations.single as FunctionDeclaration;
    var body = function.functionExpression.body as BlockFunctionBody;
    var statement = body.block.statements.single;
    statement as FunctionDeclarationStatement;
    var element = ElementLocator.locate(statement.functionDeclaration);
    _assertElement(element, r'''
g@17
''');
  }

  test_locate_FunctionDeclaration_topLevel() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int f() => 3;
''');
    var node = result.unit.declarations.single;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_Identifier_annotationClass_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Class {
  const Class.name();
}
void main(@Class.name() parameter) {}
''');
    var node = result.findNodeV1.simple('Class.name() parameter');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::Class
''');
  }

  test_locate_Identifier_annotationClass_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Class {
  const Class();
}
void main(@Class() parameter) {}
''');
    var node = result.findNodeV1.simple('Class() parameter');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::Class::@constructor::new
''');
  }

  test_locate_Identifier_className() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}
''');
    var node = result.findNodeV1.classDeclaration('A');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A
''');
  }

  test_locate_Identifier_constructor_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.bar();
}
''');
    var node = result.findNodeV1.constructor('bar');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::bar
''');
  }

  test_locate_Identifier_constructor_unnamed_v1Projection() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
}
''');
    var node = result.findNodeV1.constructor('A()').typeName!;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_Identifier_fieldName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  var x;
}
''');
    var node = result.findNodeV1.variableDeclaration('x;');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@field::x
''');
  }

  test_locate_Identifier_fieldName_constructorInitializer_v1Projection() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  A() : f = 0;
}
''');
    var initializer = result.findNode.singleConstructorFieldInitializer;
    var element = ElementLocator.locate(initializer.fieldName);
    _assertElement(element, r'''
<testLibrary>::@class::A::@field::f
''');
  }

  test_locate_Identifier_forEachParts_v1Projection() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int x) {
  for (x in <int>[]) {}
}
''');
    var parts = result.findNode.singleForEachPartsWithIdentifier;
    var element = ElementLocator.locate(parts.identifier);
    _assertElement(element, r'''
<testLibrary>::@function::f::@formalParameter::x
''');
  }

  test_locate_Identifier_functionCallMethod_invocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int a) {
  f.call(a);
}
''');
    var node = result.findNodeV1.methodInvocation('call');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_Identifier_functionCallMethod_tearOff() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int a) {
  f.call;
}
''');
    var node = result.findNodeV1.prefixed('f.call').identifier;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_Identifier_instanceCreation_namedConstructor_v1Projection() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.test();
}
void f() {
  A.test();
}
''');
    var node = result.findNodeV1.singleConstructorName.name!;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::test
''');
  }

  test_locate_Identifier_propertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void main() {
 int x = 'foo'.length;
//   ^
// [diag.unusedLocalVariable] The value of the local variable 'x' isn't used.
}
''');
    var node = result.findNodeV1.simple('length');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core::@class::String::@getter::length
''');
  }

  test_locate_ImportDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:core';
''');
    var node = result.findNode.import('import');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core
''');
  }

  test_locate_IndexExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void main() {
  var x = [1, 2];
  var y = x[0];
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'y' isn't used.
}
''');
    var node = result.findNodeV1.index('[0]');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
SubstitutedMethodElementImpl
  baseElement: dart:core::@class::List::@method::[]
  substitution: {E: int}
''');
  }

  test_locate_InstanceCreationExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void main() {
 new A();
}
''');
    var node = result.findNodeV1.instanceCreation('new A()');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_InstanceCreationExpression_type_prefixedIdentifier() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as pref;

void main() {
 new pref.A();
}
''');
    var node = result.findNodeV1.instanceCreation('A();');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
package:test/a.dart::@class::A::@constructor::new
''');
  }

  test_locate_InstanceCreationExpression_type_simpleIdentifier() async {
    newFile('$testPackageLibPath/a.dart', r'''
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void main() {
 new A();
}
''');
    var node = result.findNodeV1.instanceCreation('A();');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_LibraryDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
library foo;
''');
    var node = result.findNode.library('library');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>
''');
  }

  test_locate_LibraryElement() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// only comment
''');

    var element = ElementLocator.locate(result.unit);
    _assertElement(element, r'''
<testLibrary>
''');
  }

  test_locate_MethodDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}
''');
    var node = result.findNodeV1.methodDeclaration('foo');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::foo
''');
  }

  test_locate_MethodInvocation_class_callMethod_argument() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void call(int i) {}
}
void f(A a) {
  a.call(1);
}
''');
    var node = result.findNodeV1.methodInvocation('call(1)').methodName;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::call
''');
  }

  test_locate_MethodInvocation_class_callMethod_constructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void call(int i) {}
}
void f() {
  A().call(1);
}
''');
    var node = result.findNodeV1.methodInvocation('call(1)').methodName;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::call
''');
  }

  test_locate_MethodInvocation_function_callMethod_invocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int i) {
  f.call(1);
}
''');
    var node = result.findNodeV1.methodInvocation('call').methodName;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_MethodInvocation_function_callMethod_tearOff() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int i) {
  f.call;
}
''');
    var node = result.findNodeV1.prefixed('call').identifier;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_MethodInvocation_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

void main() {
 new A().foo();
}
''');
    var node = result.findNodeV1.methodInvocation('foo();');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::foo
''');
  }

  test_locate_MethodInvocation_topLevel() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
foo(x) {}

void main() {
 foo(0);
}
''');
    var node = result.findNodeV1.methodInvocation('foo(0)');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::foo
''');
  }

  test_locate_MethodInvocation_topLevel_ambiguousImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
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
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNodeV1.methodInvocation('foo()');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
multiplyDefinedElement
  package:test/a.dart::@function::foo
  package:test/b.dart::@function::foo
''');
  }

  test_locate_MethodInvocation_topLevel_ambiguousImport_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;
import 'b.dart' as p;

void f() {
  p.foo();
//  ^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNodeV1.methodInvocation('foo()');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
multiplyDefinedElement
  package:test/a.dart::@function::foo
  package:test/b.dart::@function::foo
''');
  }

  test_locate_MixinDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin A {}
''');
    var node = result.findNodeV1.singleMixinDeclaration;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@mixin::A
''');
  }

  test_locate_PatternField() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Object? x) {
  if (x case int(isEven: true)) {}
}
''');
    var node = result.findNode.patternField('isEven:');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core::@class::int::@getter::isEven
''');
  }

  test_locate_PostfixExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int addOne(int x) => x++;
''');
    var node = result.findNodeV1.postfixExpression('x++');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core::@class::num::@method::+
''');
  }

  test_locate_Prefix() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as math;

math.Random? r;
''');
    var node = result.findNode.importPrefixReference('math.Random');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibraryFragment>::@prefix::math
''');
  }

  test_locate_PrefixedIdentifier() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int a) {
  a.isEven;
}
''');
    var node = result.findNodeV1.prefixed('a.isEven');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core::@class::int::@getter::isEven
''');
  }

  test_locate_PrefixedIdentifier_ambiguousImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;
import 'b.dart' as p;

void f() {
  p.foo;
//  ^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNodeV1.prefixed('p.foo;');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
multiplyDefinedElement
  package:test/a.dart::@function::foo
  package:test/b.dart::@function::foo
''');
  }

  test_locate_PrefixedIdentifier_functionCallMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int a) {
  f.call;
}
''');
    var node = result.findNodeV1.prefixed('f.call');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_PrefixExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int addOne(int x) => ++x;
''');
    var node = result.findNodeV1.prefix('++x');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
dart:core::@class::num::@method::+
''');
  }

  test_locate_PrimaryConstructorBody() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A() { this { } }
''');
    var node = result.findNodeV1.singlePrimaryConstructorBody;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_PrimaryConstructorDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}
''');
    var node = result.findNode.singlePrimaryConstructorDeclaration;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extensionType::A
''');
  }

  test_locate_PrimaryConstructorDeclaration_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A.named(int it) {}
''');
    var node = result.findNode.singlePrimaryConstructorDeclaration;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extensionType::A
''');
  }

  test_locate_PrimaryConstructorDeclaration_named_atConstructorName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A.named(int it) {}
''');
    var node =
        result.findNode.singlePrimaryConstructorDeclaration.constructorName;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extensionType::A::@constructor::named
''');
  }

  test_locate_PrimaryConstructorDeclaration_namedConstructor_constructorName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A.named() {}
''');
    var node =
        result.findNode.singlePrimaryConstructorDeclaration.constructorName;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::named
''');
  }

  test_locate_RelationalPattern() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  bool operator <(int other) => true;
}

void f(A a) {
  if (a case < 0) {}
}
''');
    var node = result.findNode.relationalPattern('< 0');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::<
''');
  }

  test_locate_SimpleIdentifier_ambiguousImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo;
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNodeV1.simple('foo;');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
multiplyDefinedElement
  package:test/a.dart::@function::foo
  package:test/b.dart::@function::foo
''');
  }

  test_locate_SimpleIdentifier_ConstructorSelector() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v.named(); // 0
  const E.named();
}
''');
    var node = result.findNode.constructorSelector('named(); // 0').name;
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@enum::E::@constructor::named
''');
  }

  test_locate_StringLiteral_exportUri() async {
    newFile("$testPackageLibPath/foo.dart", '');
    var result = await resolveTestCodeWithDiagnostics(r'''
export 'foo.dart';
''');
    var node = result.findNode.stringLiteral('foo.dart');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
package:test/foo.dart
''');
  }

  test_locate_StringLiteral_expression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
var x = 'abc';
''');
    var node = result.findNode.stringLiteral('abc');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<null>
''');
  }

  test_locate_StringLiteral_importUri() async {
    newFile("$testPackageLibPath/foo.dart", '');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'foo.dart';
//     ^^^^^^^^^^
// [diag.unusedImport] Unused import: 'foo.dart'.
''');
    var node = result.findNode.stringLiteral('foo.dart');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
package:test/foo.dart
''');
  }

  test_locate_VariableDeclaration_Local() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f() {
  var x = 42;
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'x' isn't used.
}
''');
    var node = result.findNodeV1.variableDeclaration('x =');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
x@12
''');
  }

  test_locate_VariableDeclaration_TopLevel() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
var x = 42;
''');
    var node = result.findNodeV1.variableDeclaration('x =');
    var element = ElementLocator.locate(node);
    _assertElement(element, r'''
<testLibrary>::@topLevelVariable::x
''');
  }

  void _assertElement(Element? element, String expected) {
    var buffer = StringBuffer();

    var sink = TreeStringSink(sink: buffer, indent: '');

    var elementPrinter = ElementPrinter(
      sink: sink,
      configuration: ElementPrinterConfiguration(),
    );

    sink.writeIndent();
    elementPrinter.writeElement2(element);

    var actual = buffer.toString();
    if (actual != expected) {
      NodeTextExpectationsCollector.add(actual);
      if (NodeTextExpectationsCollector.shouldPrintFailureDetails) {
        printPrettyDiff(expected, actual);
      }
      fail('See the difference above.');
    }
  }
}

@reflectiveTest
class ElementLocatorV2Test extends PubPackageResolutionTest {
  test_locate_AssignedVariablePattern() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  int foo;
//    ^^^
// [diag.unusedLocalVariable] The value of the local variable 'foo' isn't used.
  (foo, _) = (0, 1);
}
''');
    var node = result.findNode.assignedVariablePattern('foo,');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
foo@17
''');
  }

  test_locate_BinaryExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
var x = 3 + 4;
''');
    var node = result.findNode.binaryOperatorInvocation('+');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core::@class::num::@method::+
''');
  }

  test_locate_CascadePropertyExtraction_getter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int get foo => 0;
}

void f(A a) {
  a..foo;
}
''');
    var node = result.findNode.singleCascadePropertyExtraction;
    _assertElement(ElementLocatorV2.locate(node), r'''
<testLibrary>::@class::A::@getter::foo
''');
  }

  test_locate_CascadePropertyExtraction_invalidRead() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  set foo(int _) {}
}

void f(A a) {
  a..foo;
//   ^^^
// [diag.undefinedInstanceMemberReadSetterOnly] There's a setter 'foo' for the type 'A', but no getter.
}
''');
    var node = result.findNode.singleCascadePropertyExtraction;
    _assertElement(ElementLocatorV2.locate(node), r'''
<testLibrary>::@class::A::@setter::foo
''');
  }

  test_locate_CascadePropertyExtraction_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void f(A a) {
  a..foo;
//   ^^^
// [diag.undefinedInstanceMemberReadNotFound] The member 'foo' isn't defined for the type 'A'.
}
''');
    var node = result.findNode.singleCascadePropertyExtraction;
    expect(ElementLocatorV2.locate(node), isNull);
  }

  test_locate_CatchClauseParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  try {} catch (e, s) {}
//                 ^
// [diag.unusedCatchStack] The stack trace variable 's' isn't used and can be removed.
}
''');
    var node = result.findNode.catchClauseParameter('e');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
e@27
''');
    node = result.findNode.catchClauseParameter('s');
    element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
s@30
''');
  }

  test_locate_ClassDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}
''');
    var node = result.findNode.classDeclaration('class');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A
''');
  }

  test_locate_CompoundAssignment() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int x = 0;
void main() {
  x += 1;
}
''');
    var node = result.findNode.compoundAssignment('x += 1');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core::@class::num::@method::+
''');
  }

  test_locate_ConstructorDeclaration_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.foo();
}
''');
    var node = result.findNode.constructor('A.foo()');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::foo
''');
  }

  test_locate_ConstructorDeclaration_unnamed() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
}
''');
    var node = result.findNode.constructor('A()');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_ConstructorFieldInitializer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  A() : f = 0;
}
''');
    var node = result.findNode.singleConstructorFieldInitializer;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@field::f
''');
  }

  test_locate_ConstructorInvocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void main() {
 new A();
}
''');
    var node = result.findNode.constructorInvocation('new A()');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_ConstructorInvocation_annotation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Class {
  const Class();
}
void main(@Class() parameter) {}
''');
    var node = result.findNode.singleTypeQualifiedConstructorInvocation;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::Class::@constructor::new
''');
  }

  test_locate_ConstructorInvocation_type_prefixedIdentifier() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as pref;

void main() {
 new pref.A();
}
''');
    var node = result.findNode.constructorInvocation('A();');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
package:test/a.dart::@class::A::@constructor::new
''');
  }

  test_locate_ConstructorInvocation_type_simpleIdentifier() async {
    newFile('$testPackageLibPath/a.dart', r'''
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void main() {
 new A();
}
''');
    var node = result.findNode.constructorInvocation('A();');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_ConstructorQualifier_annotation_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Class {
  const Class.name();
}
void main(@Class.name() parameter) {}
''');
    var node = result.findNode.singleConstructorQualifier;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::Class
''');
  }

  test_locate_ConstructorQualifier_annotation_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class Class {
  const Class();
}
void main(@Class() parameter) {}
''');
    var node = result.findNode.singleConstructorQualifier;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::Class
''');
  }

  test_locate_ConstructorSelector_ConstructorInvocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.named();
}

void f() {
  A.named(); // 0
}
''');
    var node = result.findNode.constructorSelector('named(); // 0');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::named
''');
  }

  test_locate_ConstructorSelector_ConstructorTearOff() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.named();
}

void f() {
  A.named; // 0
}
''');
    var node = result.findNode.constructorSelector('named; // 0');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::named
''');
  }

  test_locate_ConstructorSelector_EnumConstantArguments_EnumConstantDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  v.named(); // 0
  const E.named();
}
''');
    var node = result.findNode.constructorSelector('named(); // 0');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@enum::E::@constructor::named
''');
  }

  test_locate_ConstructorSelector_RedirectingConstructorInvocation() async {
    var result = await resolveTestCode(r'''
class A {
  A.named();
  A.other() : this.named(); // invocation
}
''');
    var node = result.findNode.constructorSelector('named(); // invocation');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::named
''');
  }

  test_locate_ConstructorSelector_SuperConstructorInvocation() async {
    var result = await resolveTestCode(r'''
class A {
  A.named();
}
class B extends A {
  B() : super.named(); // invocation
}
''');
    var node = result.findNode.constructorSelector('named(); // invocation');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::named
''');
  }

  test_locate_DeclaredVariablePattern() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Object? x) {
  if (x case int foo) {}
//               ^^^
// [diag.unusedLocalVariable] The value of the local variable 'foo' isn't used.
}
''');
    var node = result.findNode.declaredVariablePattern('foo');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
foo@37
''');
  }

  test_locate_DirectAssignment_invalidWrite() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

void f() {
  foo = 0;
//^^^
// [diag.undefinedUnqualifiedNameWriteWrongKind] The function 'foo' can't be assigned to.
}
''');
    var node = result.findNode.directAssignment('foo = 0').target;
    expect(ElementLocatorV2.locate(node), isNull);
  }

  test_locate_DotShorthandConstructorInvocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

void main() {
 A a = .new();
// ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
}
''');
    var node = result.findNode.singleDotShorthandConstructorInvocation;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_DotShorthandMethodInvocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static A foo() => A();
}

void main() {
 A a = .foo();
// ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
}
''');
    var node = result.findNode.singleDotShorthandMethodInvocation;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::foo
''');
  }

  test_locate_DotShorthandNameExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static A foo = A();
}

void main() {
 A a = .foo;
// ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
}
''');
    var node = result.findNode.singleDotShorthandNameExpression;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@getter::foo
''');
  }

  test_locate_DotShorthandNameExpression_recovery() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A get foo => this;
}

A f() {
  return .foo;
//        ^^^
// [diag.staticAccessToInstanceMember] Instance member 'foo' can't be accessed using static access.
}
''');
    var node = result.findNode.singleDotShorthandNameExpression;
    _assertElement(ElementLocatorV2.locate(node), r'''
<testLibrary>::@class::A::@getter::foo
''');
  }

  test_locate_DottedName_libraryDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
library foo.bar;
''');
    var node = result.findNode.singleDottedName;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>
''');
  }

  test_locate_EnumConstantDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  one
}
''');
    var node = result.findNode.enumConstantDeclaration('one');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@enum::E::@field::one
''');
  }

  test_locate_ExportDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
export 'dart:core';
''');
    var node = result.findNode.export('export');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core
''');
  }

  test_locate_ExtensionDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension A on int {}
''');
    var node = result.findNode.singleExtensionDeclaration;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extension::A
''');
  }

  test_locate_ExtensionTypeDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}
''');
    var node = result.findNode.singleExtensionTypeDeclaration;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extensionType::A
''');
  }

  test_locate_ForEachPartsWithIdentifier_target() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int x) {
  for (x in <int>[]) {}
}
''');
    var node = result.findNode.singleForEachPartsWithIdentifier.target;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f::@formalParameter::x
''');
  }

  test_locate_ForEachPartsWithIdentifier_target_invalidWrite() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int get foo => 0;

void f() {
  for (foo in <int>[]) {}
//     ^^^
// [diag.undefinedUnqualifiedNameWriteGetterOnly] There's a getter 'foo', but no setter.
}
''');
    var node = result.findNode.singleForEachPartsWithIdentifier.target;
    expect(ElementLocatorV2.locate(node), isNull);
  }

  test_locate_Identifier_className() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}
''');
    var node = result.findNode.classDeclaration('A');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A
''');
  }

  test_locate_Identifier_constructor_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.bar();
}
''');
    var node = result.findNode.constructor('bar');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::bar
''');
  }

  test_locate_Identifier_fieldName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  var x;
}
''');
    var node = result.findNode.field('x;');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@field::x
''');
  }

  test_locate_Identifier_functionCallMethod_invocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int a) {
  f.call(a);
}
''');
    var node = result.findNode.receiverMethodInvocation('call');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_Identifier_functionCallMethod_tearOff() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int a) {
  f.call;
}
''');
    var node = result.findNode.receiverPropertyExtraction('f.call');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_Identifier_propertyAccess() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void main() {
 int x = 'foo'.length;
//   ^
// [diag.unusedLocalVariable] The value of the local variable 'x' isn't used.
}
''');
    var node = result.findNode.receiverPropertyExtraction('length');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core::@class::String::@getter::length
''');
  }

  test_locate_ImportDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:core';
''');
    var node = result.findNode.import('import');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core
''');
  }

  test_locate_ImportPrefixedAssignmentTarget() async {
    newFile('$testPackageLibPath/a.dart', 'int value = 0;');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;
void f() {
  p.value += 1;
}
''');
    var node = result.findNode.importPrefixedAssignmentTarget('p.value');
    _assertElement(ElementLocatorV2.locate(node), r'''
package:test/a.dart::@setter::value
''');
    _assertElement(ElementLocatorV2.locate(node.importPrefix), r'''
<testLibraryFragment>::@prefix::p
''');
  }

  test_locate_ImportPrefixedNameExpression() async {
    newFile('$testPackageLibPath/a.dart', 'const value = 1;');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

void f() {
  p.value;
}
''');
    var node = result.findNode.importPrefixedNameExpression('p.value');
    _assertElement(ElementLocatorV2.locate(node), r'''
package:test/a.dart::@getter::value
''');
    _assertElement(ElementLocatorV2.locate(node.importPrefix), r'''
<testLibraryFragment>::@prefix::p
''');
  }

  test_locate_ImportPrefixedNameExpression_ambiguousImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;
import 'b.dart' as p;

void f() {
  p.foo;
//  ^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleImportPrefixedNameExpression;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
multiplyDefinedElement
  package:test/a.dart::@function::foo
  package:test/b.dart::@function::foo
''');
  }

  test_locate_ImportPrefixedNameExpression_invalidRead() async {
    newFile('$testPackageLibPath/a.dart', 'set value(int _) {}');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

void f() {
  p.value;
//  ^^^^^
// [diag.undefinedPrefixedNameReadSetterOnly] There's a setter 'value' in the libraries imported with the prefix 'p', but no getter.
}
''');
    var node = result.findNode.importPrefixedNameExpression('p.value');
    _assertElement(ElementLocatorV2.locate(node), r'''
package:test/a.dart::@setter::value
''');
  }

  test_locate_IndexExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void main() {
  var x = [1, 2];
  var y = x[0];
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'y' isn't used.
}
''');
    var node = result.findNode.receiverIndexExpression('[0]');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
SubstitutedMethodElementImpl
  baseElement: dart:core::@class::List::@method::[]
  substitution: {E: int}
''');
  }

  test_locate_LibraryDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
library foo;
''');
    var node = result.findNode.library('library');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>
''');
  }

  test_locate_LibraryElement() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// only comment
''');

    var element = ElementLocatorV2.locate(result.unit);
    _assertElement(element, r'''
<testLibrary>
''');
  }

  test_locate_LocalFunctionDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f() {
  int g() => 3;
//    ^
// [diag.unusedElement] The declaration 'g' isn't referenced.
}
''');
    var node = result.findNode.localFunctionDeclaration('g');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
g@17
''');
  }

  test_locate_MethodDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}
''');
    var node = result.findNode.methodDeclaration('foo');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::foo
''');
  }

  test_locate_MethodInvocation_class_callMethod_argument() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void call(int i) {}
}
void f(A a) {
  a.call(1);
}
''');
    var node = result.findNode.receiverMethodInvocation('call(1)');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::call
''');
  }

  test_locate_MethodInvocation_class_callMethod_constructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void call(int i) {}
}
void f() {
  A().call(1);
}
''');
    var node = result.findNode.singleReceiverMethodInvocation;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::call
''');
  }

  test_locate_MethodInvocation_function_callMethod_invocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int i) {
  f.call(1);
}
''');
    var node = result.findNode.receiverMethodInvocation('call');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_MethodInvocation_function_callMethod_tearOff() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int i) {
  f.call;
}
''');
    var node = result.findNode.receiverPropertyExtraction('call');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_MethodInvocation_method() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

void main() {
 new A().foo();
}
''');
    var node = result.findNode.singleReceiverMethodInvocation;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::foo
''');
  }

  test_locate_MethodInvocation_topLevel() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
foo(x) {}

void main() {
 foo(0);
}
''');
    var node = result.findNode.unqualifiedFunctionInvocation('foo(0)');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::foo
''');
  }

  test_locate_MethodInvocation_topLevel_ambiguousImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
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
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
multiplyDefinedElement
  package:test/a.dart::@function::foo
  package:test/b.dart::@function::foo
''');
  }

  test_locate_MethodInvocation_topLevel_ambiguousImport_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;
import 'b.dart' as p;

void f() {
  p.foo();
//  ^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleImportPrefixedFunctionInvocation;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
multiplyDefinedElement
  package:test/a.dart::@function::foo
  package:test/b.dart::@function::foo
''');
  }

  test_locate_MethodInvocation_topLevel_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as math;

void f() {
  math.max(0, 1);
}
''');
    var node = result.findNode.singleImportPrefixedFunctionInvocation;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:math::@function::max
''');
  }

  test_locate_MixinDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin A {}
''');
    var node = result.findNode.singleMixinDeclaration;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@mixin::A
''');
  }

  test_locate_PatternField() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(Object? x) {
  if (x case int(isEven: true)) {}
}
''');
    var node = result.findNode.patternField('isEven:');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core::@class::int::@getter::isEven
''');
  }

  test_locate_PostfixExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int addOne(int x) => x++;
''');
    var node = result.findNode.incrementOrDecrement('x++');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core::@class::num::@method::+
''');
  }

  test_locate_Prefix() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as math;

math.Random? r;
''');
    var node = result.findNode.importPrefixReference('math.Random');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibraryFragment>::@prefix::math
''');
  }

  test_locate_PrefixedIdentifier() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int a) {
  a.isEven;
}
''');
    var node = result.findNode.receiverPropertyExtraction('a.isEven');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core::@class::int::@getter::isEven
''');
  }

  test_locate_PrefixedIdentifier_functionCallMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(int a) {
  f.call;
}
''');
    var node = result.findNode.receiverPropertyExtraction('f.call');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_PrefixExpression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int addOne(int x) => ++x;
''');
    var node = result.findNode.incrementOrDecrement('++x');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
dart:core::@class::num::@method::+
''');
  }

  test_locate_PrimaryConstructorBody() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A() { this { } }
''');
    var node = result.findNode.singlePrimaryConstructorBody;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::new
''');
  }

  test_locate_PrimaryConstructorDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}
''');
    var node = result.findNode.singlePrimaryConstructorDeclaration;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extensionType::A
''');
  }

  test_locate_PrimaryConstructorDeclaration_inEnum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum A(final int it) { v(0) }
''');
    var node = result.findNode.singlePrimaryConstructorDeclaration;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@enum::A
''');
  }

  test_locate_PrimaryConstructorDeclaration_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A.named(int it) {}
''');
    var node = result.findNode.singlePrimaryConstructorDeclaration;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extensionType::A
''');
  }

  test_locate_PrimaryConstructorDeclaration_named_atConstructorName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A.named(int it) {}
''');
    var node =
        result.findNode.singlePrimaryConstructorDeclaration.constructorName;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@extensionType::A::@constructor::named
''');
  }

  test_locate_PrimaryConstructorDeclaration_namedConstructor_constructorName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A.named() {}
''');
    var node =
        result.findNode.singlePrimaryConstructorDeclaration.constructorName;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@constructor::named
''');
  }

  test_locate_ReceiverIndexAssignmentTarget() async {
    var result = await resolveTestCode(r'''
class A {
  void operator []=(int index, num value) {}
}

void f(A a) {
  a[0] = 1;
}
''');
    var node = result.findNode.directAssignment('[0] = 1').target;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::[]=
''');
  }

  test_locate_ReceiverIndexAssignmentTarget_invalidWrite() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void operator []=() {}
//              ^^^
// [diag.wrongNumberOfParametersForOperator] Operator '[]=' should declare exactly 2 parameters, but 0 found.
}

void f(A foo) {
  foo[0] = 1;
}
''');
    var node = result.findNode.directAssignment('[0] = 1').target;
    _assertElement(ElementLocatorV2.locate(node), r'''
<testLibrary>::@class::A::@method::[]=
''');
  }

  test_locate_ReceiverIndexExpression_invalidRead() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  int operator []() => 0;
//             ^^
// [diag.wrongNumberOfParametersForOperator] Operator '[]' should declare exactly 1 parameters, but 0 found.
}

void f(A foo) {
  foo[0];
}
''');
    var node = result.findNode.receiverIndexExpression('[0]');
    _assertElement(ElementLocatorV2.locate(node), r'''
<testLibrary>::@class::A::@method::[]
''');
  }

  test_locate_ReceiverPropertyExtraction_invalidRead() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  set foo(int _) {}
}

void f(A a) {
  (a).foo;
//    ^^^
// [diag.undefinedInstanceMemberReadSetterOnly] There's a setter 'foo' for the type 'A', but no getter.
}
''');
    var node = result.findNode.singleReceiverPropertyExtraction;
    _assertElement(ElementLocatorV2.locate(node), r'''
<testLibrary>::@class::A::@setter::foo
''');
  }

  test_locate_ReceiverPropertyExtraction_methodTearOff() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

void f(A a) {
  (a).foo;
}
''');
    var node = result.findNode.singleReceiverPropertyExtraction;
    _assertElement(ElementLocatorV2.locate(node), r'''
<testLibrary>::@class::A::@method::foo
''');
  }

  test_locate_RelationalPattern() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  bool operator <(int other) => true;
}

void f(A a) {
  if (a case < 0) {}
}
''');
    var node = result.findNode.relationalPattern('< 0');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@class::A::@method::<
''');
  }

  test_locate_StringLiteral_exportUri() async {
    newFile("$testPackageLibPath/foo.dart", '');
    var result = await resolveTestCodeWithDiagnostics(r'''
export 'foo.dart';
''');
    var node = result.findNode.stringLiteral('foo.dart');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
package:test/foo.dart
''');
  }

  test_locate_StringLiteral_expression() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
var x = 'abc';
''');
    var node = result.findNode.stringLiteral('abc');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<null>
''');
  }

  test_locate_StringLiteral_importUri() async {
    newFile("$testPackageLibPath/foo.dart", '');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'foo.dart';
//     ^^^^^^^^^^
// [diag.unusedImport] Unused import: 'foo.dart'.
''');
    var node = result.findNode.stringLiteral('foo.dart');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
package:test/foo.dart
''');
  }

  test_locate_TopLevelFunctionDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int f() => 3;
''');
    var node = result.findNode.singleTopLevelFunctionDeclaration;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@function::f
''');
  }

  test_locate_TopLevelGetterDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
int get x => 0;
''');
    var node = result.findNode.singleTopLevelGetterDeclaration;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@getter::x
''');
  }

  test_locate_TopLevelVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
var x = 42;
''');
    var node = result.findNode.topLevelVariable('x =');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
<testLibrary>::@topLevelVariable::x
''');
  }

  test_locate_UnqualifiedNameExpression_ambiguousImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo() {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
void foo() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'b.dart';

void f() {
  foo;
//^^^
// [diag.ambiguousImport] The name 'foo' is defined in the libraries 'package:test/a.dart' and 'package:test/b.dart'.
}
''');

    var node = result.findNode.singleUnqualifiedNameExpression;
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
multiplyDefinedElement
  package:test/a.dart::@function::foo
  package:test/b.dart::@function::foo
''');
  }

  test_locate_UnqualifiedNameExpression_recovery() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
set foo(int _) {}

void f() {
  foo;
//^^^
// [diag.undefinedUnqualifiedNameReadSetterOnly] There's a setter 'foo', but no getter.
}
''');
    var node = result.findNode.singleUnqualifiedNameExpression;
    _assertElement(ElementLocatorV2.locate(node), r'''
<testLibrary>::@setter::foo
''');
  }

  test_locate_VariableDeclaration_Local() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f() {
  var x = 42;
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'x' isn't used.
}
''');
    var node = result.findNode.localVariable('x =');
    var element = ElementLocatorV2.locate(node);
    _assertElement(element, r'''
x@12
''');
  }

  void _assertElement(Element? element, String expected) {
    var buffer = StringBuffer();

    var sink = TreeStringSink(sink: buffer, indent: '');

    var elementPrinter = ElementPrinter(
      sink: sink,
      configuration: ElementPrinterConfiguration(),
    );

    sink.writeIndent();
    elementPrinter.writeElement2(element);

    var actual = buffer.toString();
    if (actual != expected) {
      NodeTextExpectationsCollector.add(actual);
      if (NodeTextExpectationsCollector.shouldPrintFailureDetails) {
        printPrettyDiff(expected, actual);
      }
      fail('See the difference above.');
    }
  }
}
