// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(LocalFunctionResolutionTest);
    defineReflectiveTests(LocalFunctionResolutionTest_ClosureCreationOrder);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class LocalFunctionResolutionTest extends PubPackageResolutionTest {
  test_body_write_captured() async {
    // A write in the body of a local function is inside the local function,
    // so the variable is write captured, and can't be promoted inside a
    // closure.
    await resolveTestCodeWithDiagnostics(r'''
void f() {
  int? x = 0;
  void g() {
    x = null;
  }

  g();
  () {
    if (x != null) x.isEven;
//                   ^^^^^^
// [diag.uncheckedPropertyAccessOfNullableValue] The property 'isEven' can't be unconditionally accessed because the receiver can be 'null'.
  };
}
''');
  }

  test_defaultValue_functionReference() async {
    var result = await resolveTestCodeWithDiagnostics('''
void f() {
  void g({void Function(int _) a = foo}) {}
//     ^
// [diag.unusedElement] The declaration 'g' isn't referenced.
}
void foo<T>(T _) {}
''');

    var formalParameter = result.findElement.parameter('a');
    assertResolvedNodeText(formalParameter.constantInitializer2!, r'''
ImplicitFunctionInstantiation
  operand: UnqualifiedNameExpression
    name: foo
    resolution: ExecutableTearOffResolution
      element: <testLibrary>::@function::foo
      type: void Function<T>(T)
    staticType: void Function<T>(T)
  staticType: void Function(int)
  typeArgumentTypes
    int
V1: FunctionReference
  function: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: void Function<T>(T)
  staticType: void Function(int)
  typeArgumentTypes
    int
''');
  }

  test_defaultValue_topLevelVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 0;

void f() {
  void g([int a = foo]) {}
//     ^
// [diag.unusedElement] The declaration 'g' isn't referenced.
}
''');

    var node = result.findNode.singleRegularFormalParameter;
    var element = node.declaredFragment!.element;
    assertResolvedNodeText(element.constantInitializer2!, r'''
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

    assertElementDefaultValueIsClauseValue(node);
    assertDartObjectText(element.computeConstantValue(), r'''
int 0
  variable: <testLibrary>::@topLevelVariable::foo
''');
  }

  test_defaultValue_write_captured() async {
    // A write in a default value of a local function is inside the local
    // function, so the variable is write captured, and can't be promoted
    // inside a closure.
    await resolveTestCodeWithDiagnostics(r'''
void f() {
  int? x = 0;
  void g([int? a = (x = null)]) {}
//                  ^^^^^^^^
// [diag.nonConstantDefaultValue] The default value of an optional parameter must be constant.
  g();
  () {
    if (x != null) x.isEven;
//                   ^^^^^^
// [diag.uncheckedPropertyAccessOfNullableValue] The property 'isEven' can't be unconditionally accessed because the receiver can be 'null'.
  };
}
''');
  }

  test_element_block() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f() {
  g() {}
  g();
}
''');

    var element = result.findElement.localFunction('g');
    var fragment = element.firstFragment;
    expect(fragment.name, 'g');
    expect(fragment.nameOffset, 8);
    expect(element.name, 'g');

    var node = result.findNode.unqualifiedFunctionInvocation('g();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: g@8
    invokeType: Null Function()
    type: Null
  staticType: Null
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: g@8
    staticType: Null Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: Null Function()
  staticType: Null
''');
  }

  test_element_ifStatement() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f() {
  if (1 > 2)
    g() {}
//  ^
// [diag.unusedElement] The declaration 'g' isn't referenced.
}
''');
    var node = result.findNode.localFunctionDeclaration('g() {}');
    var fragment = node.declaredFragment!;
    var element = fragment.element;
    expect(fragment.name, 'g');
    expect(fragment.nameOffset, 23);
    expect(element.name, 'g');
  }

  test_element_switchCase() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(int a) {
  switch (a) {
    case 1:
      g() {}
      g();
      break;
  }
}
''');

    var element = result.findElement.localFunction('g');
    var fragment = element.firstFragment;
    expect(fragment.name, 'g');
    expect(fragment.nameOffset, 44);
    expect(element.name, 'g');

    var node = result.findNode.unqualifiedFunctionInvocation('g();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: g@44
    invokeType: Null Function()
    type: Null
  staticType: Null
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: g@44
    staticType: Null Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: Null Function()
  staticType: Null
''');
  }

  test_element_switchCase_beforePatterns() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: patterns
f(int a) {
  switch (a) {
    case 1:
      g() {}
      g();
      break;
  }
}
''');

    var element = result.findElement.localFunction('g');
    var fragment = element.firstFragment;
    expect(fragment.name, 'g');
    expect(fragment.nameOffset, 60);
    expect(element.name, 'g');

    var node = result.findNode.unqualifiedFunctionInvocation('g();');
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: g@60
    invokeType: Null Function()
    type: Null
  staticType: Null
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: g@60
    staticType: Null Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: Null Function()
  staticType: Null
''');
  }

  test_metadata_write_notCaptured_promotionInClosure() async {
    // A write in the metadata of a local function isn't inside the local
    // function, so the variable isn't write captured, and can be promoted
    // inside a closure.
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C(Object? o);
}

void f() {
  int? x = 0;
  @C(x = null)
//   ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
  void g() {}
  g();
  () {
    if (x != null) x.isEven;
  };
}
''');
  }

  test_metadata_write_notCaptured_promotionInLoop() async {
    // A write in the metadata of a local function isn't inside the local
    // function, so the variable isn't write captured, and can be promoted by
    // assignment in a loop.
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C(Object? o);
}

void f(bool b) {
  int? x = 0;
  while (b) {
    @C(x = null)
//     ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
    void g() {}
    g();
    x = 0;
    x.isEven;
  }
}
''');
  }

  test_metadata_write_promotionNotPreserved() async {
    // Without the `closure-creation-order` feature, the write in the metadata
    // prevents the promotion from being preserved inside the closure, even
    // though it happens before the closure is created. (See
    // `LocalFunctionResolutionTest_ClosureCreationOrder` for the same test
    // with the feature enabled.)
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C(Object? o);
}

void f(int? x) {
  @C(x = null)
//   ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
  void g() {}
  g();
  if (x != null) () => x.isEven;
//                       ^^^^^^
// [diag.uncheckedPropertyAccessOfNullableValue] The property 'isEven' can't be unconditionally accessed because the receiver can be 'null'.
}
''');
  }

  test_recursiveReference_ifStatement_nonBlock() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
f(bool c) {
  if (c)
    g() {
//  ^
// [diag.unusedElement] The declaration 'g' isn't referenced.
      g(); // ref
    }
}
''');

    var node = result.findNode.singleUnqualifiedFunctionInvocation;
    assertResolvedNodeText(node, r'''
UnqualifiedFunctionInvocation
  name: g
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  resolution: ExecutableInvocationResolution
    element: g@25
    invokeType: dynamic Function()
    type: dynamic
  staticType: dynamic
V1: MethodInvocation
  methodName: SimpleIdentifier
    token: g
    element: g@25
    staticType: Null Function()
  argumentList: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  staticInvokeType: dynamic Function()
  staticType: dynamic
''');
  }

  test_returnType_write_notCaptured_promotionInClosure() async {
    // A write in the return type of a local function isn't inside the local
    // function, so the variable isn't write captured, and can be promoted
    // inside a closure.
    await resolveTestCodeWithDiagnostics(r'''
void f() {
  int? x = 0;
  void Function([int? a = (x = null)]) g() => throw 0;
//                      ^
// [diag.defaultValueInFunctionType] Parameters in a function type can't have default values.
  g();
  () {
    if (x != null) x.isEven;
  };
}
''');
  }

  test_typeParameterMetadata_write_captured() async {
    // A write in the metadata of a type parameter of a local function is
    // inside the local function, so the variable is write captured, and can't
    // be promoted inside a closure.
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C(Object? o);
}

void f() {
  int? x = 0;
  void g<@C(x = null) T>() {}
//          ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
  g();
  () {
    if (x != null) x.isEven;
//                   ^^^^^^
// [diag.uncheckedPropertyAccessOfNullableValue] The property 'isEven' can't be unconditionally accessed because the receiver can be 'null'.
  };
}
''');
  }
}

@reflectiveTest
class LocalFunctionResolutionTest_ClosureCreationOrder
    extends PubPackageResolutionTest {
  @override
  List<Feature> get experimentalFeatures {
    return [...super.experimentalFeatures, Feature.closure_creation_order];
  }

  test_metadata_write_promotionPreserved() async {
    // A write in the metadata of a local function isn't inside the local
    // function, and happens before the closure is created. So with the
    // `closure-creation-order` feature, the promotion is preserved inside the
    // closure.
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C(Object? o);
}

void f(int? x) {
  @C(x = null)
//   ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
  void g() {}
  g();
  if (x != null) () => x.isEven;
}
''');
  }
}
