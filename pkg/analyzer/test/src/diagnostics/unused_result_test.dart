// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer_testing/utilities/utilities.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UnusedResultTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

/// Tests are grouped by the annotation's options, the syntactic context of
/// the result, and the target of the reference or invocation.
@reflectiveTest
class UnusedResultTest extends PubPackageResolutionTest {
  @override
  void setUp() {
    super.setUp();
    writeTestPackageConfigWithMeta();
  }

  test_annotation_message_dotShorthandMethod_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult('The result must be retained.')
  static A make() => A();
}

void f() {
  A value = .make();
  print(value);
}
''');
  }

  test_annotation_unless_constructor_parameterDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  A({int? value});
}

void f() {
  A(value: 0);
}
''');
  }

  test_annotation_unless_constructor_parameterDefined_const() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  const A({int? value});
}

void f() {
  const A(value: 0);
}
''');
  }

  test_annotation_unless_constructor_parameterDefined_namedConstructor() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  A.named({int? value});
}

void f() {
  A.named(value: 0);
}
''');
  }

  test_annotation_unless_constructor_parameterDefined_new() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  A({int? value});
}

void f() {
  new A(value: 0);
}
''');
  }

  test_annotation_unless_constructor_parameterDefined_positional() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  A([int? value]);
}

void f() {
  A(0);
}
''');
  }

  test_annotation_unless_constructor_parameterDefined_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  A({int? value});
}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

void f() {
  p.A(value: 0);
}
''');
  }

  test_annotation_unless_constructor_parameterNotDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  A({int? value});
}

void f() {
  A();
//^^^
// [diag.unusedResult] The value of 'A.new' should be used.
}
''');
  }

  test_annotation_unless_dotShorthandMethod_parameterDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'fallback')
  static A make({A? fallback}) => fallback ?? A();
}

void f(A fallback) {
  A value = .make(fallback: fallback);
  print(value);
}
''');
  }

  test_annotation_unless_dotShorthandMethod_parameterNotDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'fallback')
  static A make({A? fallback}) => fallback ?? A();
}

void f() {
  A value = .make();
  print(value);
}
''');
  }

  test_annotation_unless_method_parameterDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  int foo([int? value]) => value ?? 0;
}

void main() {
  A().foo(3);
}
''');
  }

  test_annotation_unless_method_parameterNotDefined_cascade() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  int foo([int? value]) => value ?? 0;
}

void main() {
  A().foo()..toString();
}
''');
  }

  test_annotation_unless_topLevelFunction_named_parameterDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@UseResult.unless(parameterDefined: 'value')
int foo({int? value}) => value ?? 0;

void main() {
  foo(value: 3);
}
''');
  }

  test_annotation_unless_topLevelFunction_positional_otherArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@UseResult.unless(parameterDefined: 'value')
int foo([String? msg, int? value]) => value ?? 0;

void main() {
  foo('none');
//^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_annotation_unless_topLevelFunction_positional_parameterDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@UseResult.unless(parameterDefined: 'value')
int foo([int? value]) => value ?? 0;

void main() {
  foo(3);
}
''');
  }

  test_annotation_unless_topLevelFunction_positional_parameterNotDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@UseResult.unless(parameterDefined: 'value')
int foo([int? value]) => value ?? 0;

void main() {
  foo();
//^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_annotation_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  const A();
}

@A()
void f() {}
''');
  }

  test_context_annotation_expression_namedConstructor() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  const A.named();
}

@A.named()
void f() {}
''');
  }

  test_context_annotation_expression_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  const A();
}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

@p.A()
void f() {}
''');
  }

  test_context_anonymousExpressionBody_expression_unused() async {
    _enableAnonymousMethods();
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(int x) {
  x.=> foo();
//     ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_anonymousExpressionBody_expression_used() async {
    _enableAnonymousMethods();
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

int f(int x) => x.=> foo();
''');
  }

  test_context_anonymousMethodInvocation_target() async {
    _enableAnonymousMethods();
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

int f() => foo().=> this;
''');
  }

  test_context_argumentList_arguments() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void main() {
  print(foo()); // OK
}
''');
  }

  test_context_argumentList_arguments_constructor() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 1;
}

class B {
  B(int i);
}

void f(A a) {
  new B(a.foo());
}
''');
  }

  test_context_argumentList_arguments_superConstructor() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 1;
}

class B {
  B(int i);
}

class C extends B {
  C(A a) : super(a.foo());
}
''');
  }

  test_context_asExpression_expression_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {}
class B extends A {}

void test() {
  createA() as B;
//^^^^^^^
// [diag.unusedResult] The value of 'createA' should be used.
}

@UseResult('')
A createA() {
  return B();
}
''');
  }

  test_context_asExpression_expression_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {}
class B extends A {}

B createB() {
  return createA() as B;
}

@UseResult('')
A createA() {
  return B();
}
''');
  }

  test_context_assertInitializer_condition() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

class A {
  A() : assert(foo());
}
''');
  }

  test_context_assertInitializer_message() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

class A {
  A(bool b) : assert(b, foo());
}
''');
  }

  test_context_assertStatement_condition() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f() {
  assert(foo());
}
''');
  }

  test_context_assertStatement_message() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(bool b) {
  assert(b, foo());
}
''');
  }

  test_context_awaitExpression_expression_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
Future<int> foo() async => 0;

void f() async {
  await foo();
//      ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_awaitExpression_expression_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
Future<List<String>> load() async => [];

void f() async {
  var l = [];
  l.add(await load());
}
''');
  }

  test_context_binaryOperatorInvocation_leftOperand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f() {
  foo() + 1;
}
''');
  }

  test_context_binaryOperatorInvocation_rightOperand() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 1;
}

void f(A a) {
  1 + a.foo();
}
''');
  }

  test_context_callInvocation_receiver() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  Function foo = () {};
}

void main() {
  A().foo();
}
''');
  }

  test_context_cascadeExpression_target_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void main() {
  foo()..toString();
}
''');
  }

  test_context_cascadeExpression_target_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void main() {
  var x = foo()..toString(); // OK
  print(x);
}
''');
  }

  test_context_cascadeIndexAssignmentTarget_index() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(List<int> list) {
  list..[foo()] = 0;
}
''');
  }

  test_context_cascadeIndexExpression_index() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(List<int> list) {
  list..[foo()];
}
''');
  }

  test_context_cascadeSection_body_getter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int get foo => 0;
}

void f(A a) {
  a..foo;
//   ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_cascadeSection_body_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  @useResult
  C m1() => throw '';

  C m2() => throw '';

  void m3() {
    m2()..m1();
//        ^^
// [diag.unusedResult] The value of 'm1' should be used.
  }
}
''');
  }

  test_context_cascadeSection_body_usedCascade() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 0;
}

A f(A a) {
  return a..foo();
//          ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_commentReference_expression() async {
    // https://github.com/dart-lang/sdk/issues/47181
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int get f => 1;

/// I love [f].
int g = 1;
''');
  }

  /// https://github.com/dart-lang/sdk/issues/47181
  test_context_commentReference_expression_classMember() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool b() => true;
}

/// [A.b].
const a = 'a';
''');
  }

  /// https://github.com/dart-lang/sdk/issues/47181
  test_context_commentReference_expression_importedMember() async {
    newFile('$testPackageLibPath/c.dart', '''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool b() => true;
}
 ''');

    await resolveTestCodeWithDiagnostics(r'''
import 'c.dart' as c;

/// [c.A.b].
const a = 'a';
''');
  }

  test_context_compoundAssignment_value() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(int x) {
  x += foo();
}
''');
  }

  test_context_conditionalExpression_condition() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f() {
  foo() ? print(1) : print(2);
}
''');
  }

  test_context_conditionalExpression_elseExpression_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(bool b) {
  b ? 0 : foo();
//        ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_conditionalExpression_elseExpression_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void f(bool b) {
  var bar = b ? 0 : A().foo; // OK
  print(bar);
}
''');
  }

  test_context_conditionalExpression_thenExpression_methodReceiver() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void f(bool b) {
  (b ? A().foo : 0).toString();
}
''');
  }

  test_context_conditionalExpression_thenExpression_parenthesized_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void f(bool b) {
  b ? (A().foo) : 0;
//         ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_conditionalExpression_thenExpression_parenthesized_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void f(bool b) {
  var c = b ? (A().foo) : 0;
  print(c);
}
''');
  }

  test_context_conditionalExpression_thenExpression_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void f(bool b) {
  b ? A().foo : 0;
//        ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_conditionalExpression_thenExpression_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void f(bool b) {
  var bar = b ? A().foo : 0; // OK
  print(bar);
}
''');
  }

  test_context_constantPattern_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
const int key = 1;

void f(int x) {
  if (x case key) {}
}
''');
  }

  test_context_constantPattern_expression_constructor() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  const A();
}

void f(Object x) {
  if (x case const A()) {}
}
''');
  }

  test_context_constructorFieldInitializer_expression() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 1;
}

class B {
  int i;
  B(A a) : i = a.foo();
}
''');
  }

  test_context_directAssignment_value() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 0;
}

void f(int bar) {
  bar = A().foo();
}
''');
  }

  /// https://github.com/dart-lang/sdk/issues/47473
  test_context_directAssignment_value_ifStatement() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
String foo() => '';

String f(bool b) {
  var f = '';
  if (b) f = foo();
  return f;
}
''');
  }

  test_context_doStatement_condition() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool foo() => false;
}

void f(A a) {
  do {}
  while (a.foo());
}
''');
  }

  test_context_expressionFunctionBody_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

int f() => foo();
''');
  }

  test_context_expressionStatement_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;
void bar() {}
int baz() => 0;

void main() {
  foo();
//^^^
// [diag.unusedResult] The value of 'foo' should be used.
  bar(); // OK
  baz(); // OK
}
''');
  }

  test_context_expressionStatement_expression_inClosure() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void f(Function g) { }

void main() {
  f(() {
    A().foo;
//      ^^^
// [diag.unusedResult] The value of 'foo' should be used.
  });
}
''');
  }

  test_context_expressionStatement_expression_record() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

f() {
  g();
//^
// [diag.unusedResult] The value of 'g' should be used.
}

@useResult
(int, int) g() => (0, 0);
''');
  }

  test_context_field2_initializer() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

class A {
  int x = foo();
}
''');
  }

  test_context_forEachPartsWithDeclaration_iterable() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  List<int> foo() => [];
}

void f(A a) {
  for (var _ in a.foo()) {}
}
''');
  }

  test_context_forEachPartsWithDeclaration_iterable_forElement() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  List<int> foo() => [];
}

void f(A a) {
  // Note that the list literal is unused, but we unconditionally consider use
  // within a list literal to be "use of result."
  [
    for (var e in a.foo()) e,
  ];
}
''');
  }

  test_context_forEachPartsWithIdentifier_iterable() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
List<int> foo() => [];

void f(int x) {
  for (x in foo()) {
    print(x);
  }
}
''');
  }

  test_context_forEachPartsWithPattern_iterable() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
List<(int, int)> foo() => [];

void f() {
  for (var (x, y) in foo()) {
    print(x + y);
  }
}
''');
  }

  test_context_forElement_body() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(List<int> items) {
  [for (var _ in items) foo()];
}
''');
  }

  test_context_formalParameterDefaultClause_value() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
const int key = 1;

void f([int x = key]) {}
''');
  }

  test_context_formalParameterDefaultClause_value_constructor() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  const A();
}

void f({A a = const A()}) {}
''');
  }

  test_context_forPartsWithDeclarations_condition() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f() {
  for (var i = 0; foo(); i++) {}
}
''');
  }

  test_context_forPartsWithDeclarations_updaters() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 1;
}

void f(A a) {
  for (var i = 1; i < 7; a.foo()) {}
//                         ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_forPartsWithExpression_condition() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f() {
  for (; foo();) {}
}
''');
  }

  test_context_forPartsWithExpression_forElement() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f() {
  [for (foo(); foo(); foo()) 0];
//      ^^^
// [diag.unusedResult] The value of 'foo' should be used.
//                    ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_forPartsWithExpression_initialization() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f() {
  for (foo();;) {}
//     ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_forPartsWithExpression_updaters() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f() {
  for (;; foo()) {}
//        ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_forPartsWithPattern_condition() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f() {
  for (var (i, j) = (0, 0); foo(); i++) {
    print(i + j);
  }
}
''');
  }

  test_context_forPartsWithPattern_updaters() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f() {
  for (var (i, j) = (0, 0); i < j; foo()) {
//                                 ^^^
// [diag.unusedResult] The value of 'foo' should be used.
    i++;
  }
}
''');
  }

  test_context_functionInstantiation_operand_tearOff_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
T foo<T>(T x) => x;

void f() {
  foo<int>;
//^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_functionInstantiation_operand_tearOff_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
T foo<T>(T x) => x;

int Function(int) f() => foo<int>;
''');
  }

  test_context_functionInstantiation_operand_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
T Function<T>(T) foo() => <T>(T x) => x;

void f() {
  foo()<int>;
//^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_functionInstantiation_operand_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
T Function<T>(T) foo() => <T>(T x) => x;

int Function(int) f() => foo()<int>;
''');
  }

  test_context_hideCombinator_hiddenNames() async {
    newFile('$testPackageLibPath/a.dart', r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

bool bar() => true;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' hide foo;

bool f() {
  return bar();
}
''');
  }

  test_context_ifElement_elseElement() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(bool b) {
  [if (b) 0 else foo()];
}
''');
  }

  test_context_ifElement_expression() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool foo() => false;
}

void f(A a) {
  // Note that the list literal is unused, but we unconditionally consider use
  // within a list literal to be "use of result."
  [
    if (a.foo()) 1,
  ];
}
''');
  }

  test_context_ifElement_thenElement() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(bool b) {
  [if (b) foo()];
}
''');
  }

  test_context_ifNull_leftOperand() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int? foo() => 1;
}

int f(A a) {
  return a.foo() ?? 7;
}
''');
  }

  test_context_ifNull_rightOperand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

int f(int? x) => x ?? foo();
''');
  }

  test_context_ifNullAssignment_value() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(int? x) {
  x ??= foo();
}
''');
  }

  test_context_ifStatement_expression() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool foo() => false;
}

void f(A a) {
  if (a.foo()) {}
}
''');
  }

  test_context_implicitCallTearOff_operand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
A foo() => A();

class A {
  int call() => 0;
}

int Function() f() => foo();
''');
  }

  test_context_implicitFunctionInstantiation_operand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
T Function<T>(T) foo() => <T>(T x) => x;

int Function(int) f() => foo();
''');
  }

  test_context_incrementOrDecrementExpression_target_decrement() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo = 1;

int f() {
  return --foo;
}
''');
  }

  test_context_incrementOrDecrementExpression_target_increment() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo = 1;

int f() {
  return ++foo;
}
''');
  }

  test_context_interpolationExpression_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
String get f => '';

String g() => '$f';
''');
  }

  test_context_isExpression_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
Object? foo() => null;

bool f() => foo() is int;
''');
  }

  test_context_listLiteral_elements() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void main() {
  var l = [ A().foo ]; // OK
  print(l);
  [ A().foo ]; // Also OK
}
''');
  }

  test_context_localVariable_initializer() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void main() {
  var x = foo(); // OK
  print(x);
}
''');
  }

  test_context_localVariable_initializer_beforeWildcardVariables() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: wildcard-variables

import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 0;
}

void main() {
  var _ = A().foo();
}
''');
  }

  test_context_localVariable_initializer_wildcard() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 0;
}

void main() {
  var _ = A().foo();
}
''');
  }

  test_context_logicalAnd_leftOperand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f(bool b) {
  foo() && b;
}
''');
  }

  test_context_logicalAnd_leftOperand_nested() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  static bool foo() => false;
}

void f(bool b) {
  if (!A.foo() && b) {}
  while (b && (A.foo() || !A.foo())) {}
}
''');
  }

  test_context_logicalAnd_rightOperand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f(bool b) {
  b && foo();
}
''');
  }

  test_context_logicalNot_operand_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f() {
  !foo();
// ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_logicalNot_operand_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

bool f() {
  return !foo();
}
''');
  }

  test_context_logicalOr_leftOperand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f(bool b) {
  foo() || b;
}
''');
  }

  test_context_logicalOr_rightOperand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;

void f(bool b) {
  b || foo();
}
''');
  }

  test_context_mapLiteralEntry_key() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void main() {
  var m = { A().foo : 'baz'}; // OK
  print(m);
}
''');
  }

  test_context_mapLiteralEntry_value() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void main() {
  var m = { 'baz': A().foo }; // OK
  print(m);
}
''');
  }

  test_context_mapPatternEntry_key() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
const int key = 1;

void f(Object x) {
  if (x case {key: _}) {}
}
''');
  }

  test_context_namedArgument_argumentExpression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int m() => 1;
}

void g({int? i}) {}

void f() {
  g(i: A().m());
}
''');
  }

  test_context_nullAssertionExpression_operand_unused() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int? foo() => 1;
}

void f(A a) {
  a.foo()!;
//  ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_nullAssertionExpression_operand_used() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int? foo() => 1;
}

int f(A a) {
  return a.foo()!;
}
''');
  }

  test_context_nullAwareElement_value() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int? foo() => null;

void f() {
  [?foo()];
}
''');
  }

  test_context_parenthesizedExpression_expression_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f() {
  (foo());
// ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_parenthesizedExpression_expression_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void main() {
  var bar = ((A().foo)); // OK
  print(bar);
}
''');
  }

  test_context_patternAssignment_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  (int, int) foo() => (0, 0);
}

void f(A a, int bar, int baz) {
  (bar, baz) = a.foo();
}
''');
  }

  test_context_patternVariableDeclaration_expression_list() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

f() {
  var [a] = g();
  print(a);
}

@useResult
List<String> g() => [];
''');
  }

  test_context_patternVariableDeclaration_expression_map() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

f() {
  var {'a' : a} = g();
  print(a);
}

@useResult
Map<String, String> g() => {};
''');
  }

  test_context_patternVariableDeclaration_expression_object() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  int a;
  A(this.a);
}
f() {
  var A(a: b) = g();
  print(b);
}

@useResult
A g() => A(1);
''');
  }

  test_context_patternVariableDeclaration_expression_record() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  (int, int) foo() => (0, 0);
}

void f(A a) {
  var (bar, baz) = a.foo();
  print(bar + baz);
}
''');
  }

  test_context_receiverIndexAssignmentTarget_index() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(List<int> list) {
  list[foo()] = 0;
}
''');
  }

  test_context_receiverIndexAssignmentTarget_receiver() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
List<int> foo() => [];

void f() {
  foo()[0] = 1;
}
''');
  }

  test_context_receiverIndexExpression_index() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 1;
}

void f(A a, List<int> list) {
  list[a.foo()];
}
''');
  }

  test_context_receiverIndexExpression_receiver() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
List<int> foo() => [];

void f() {
  foo()[0];
}
''');
  }

  test_context_receiverMethodInvocation_receiver() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
String foo() => '';

void main() {
  foo().toString();
}
''');
  }

  test_context_receiverPropertyAssignmentTarget_receiver() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
List<int> foo() => [];

void f() {
  foo().length = 0;
}
''');
  }

  test_context_receiverPropertyExtraction_receiver() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
String foo() => '';

void main() {
  foo().length;
}
''');
  }

  test_context_receiverPropertyExtraction_receiver_parenthesized() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  String foo() => '';
}

void main() {
  (A().foo()).hashCode;
}
''');
  }

  test_context_recordLiteral_fields() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  (bool, bool) m() {
    return (true, methodWithAnnotation());
  }

  @useResult
  bool methodWithAnnotation() => true;
}
''');
  }

  test_context_recordLiteralNamedField_fieldExpression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  ({bool ok, bool value}) m() {
    return (ok: true, value: methodWithAnnotation());
  }

  @useResult
  bool methodWithAnnotation() => true;
}
''');
  }

  test_context_relationalPattern_operand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
const int key = 1;

void f(int x) {
  if (x case == key) {}
}
''');
  }

  test_context_returnStatement_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

int f() {
  return foo();
}
''');
  }

  test_context_setOrMapLiteral_elements() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void main() {
  var s = { A().foo }; // OK
  print(s);
}
''');
  }

  test_context_showCombinator_shownNames() async {
    newFile('$testPackageLibPath/a.dart', r'''
import 'package:meta/meta.dart';

@useResult
bool foo() => true;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' show foo;

bool f() {
  return foo();
}
''');
  }

  test_context_spreadElement_expression() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  List<int> foo() => [];
}

void f(A a) {
  // Note that the list literal is unused, but we unconditionally consider use
  // within a list literal to be "use of result."
  [...a.foo()];
}
''');
  }

  test_context_switchCase_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: patterns
import 'package:meta/meta.dart';

@useResult
const int key = 1;

void f(int x) {
  switch (x) {
    case key:
      break;
  }
}
''');
  }

  test_context_switchExpression_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

void main() {
  print(switch (methodWithAnnotation()) {
    true => true,
    _ => false,
  });
}

@useResult
bool methodWithAnnotation() => true;
''');
  }

  test_context_switchExpressionCase_expression_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f(Object o) {
  (switch (o) {
    String() => foo(),
//              ^^^
// [diag.unusedResult] The value of 'foo' should be used.
    _ => 0,
  });
}
''');
  }

  /// https://github.com/dart-lang/sdk/issues/52314
  test_context_switchExpressionCase_expression_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  bool m(Object o) {
    return switch (o) {
      String() => methodWithAnnotation(),
      _ => false,
    };
  }

  @useResult
  bool methodWithAnnotation() => true;
}
''');
  }

  test_context_switchStatement_expression() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool foo() => false;
}

void f(A a) {
  switch (a.foo()) {
    default:
  }
}
''');
  }

  test_context_switchStatement_expression_beforePatterns() async {
    await resolveTestCodeWithDiagnostics('''
// %before-language-feature: patterns
import 'package:meta/meta.dart';

class A {
  @useResult
  bool foo() => false;
}

void f(A a) {
  switch (a.foo()) {}
}
''');
  }

  test_context_throwExpression_expression() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool foo() => false;
}

void f(A a) {
  throw a.foo();
}
''');
  }

  test_context_topLevelVariable2_initializer() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

int x = foo();
''');
  }

  test_context_unaryOperatorInvocation_operand_minus_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f() {
  -foo();
// ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_unaryOperatorInvocation_operand_minus_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 1;

int f() {
  return -foo();
}
''');
  }

  test_context_unaryOperatorInvocation_operand_tilde_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 0;

void f() {
  ~foo();
// ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_context_unaryOperatorInvocation_operand_tilde_used() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo() => 1;

int f() {
  return ~foo();
}
''');
  }

  test_context_whenClause_expression() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class C {
  void m(Object o) {
    if (o case String() when methodWithAnnotation()) print(o);
  }

  @useResult
  bool methodWithAnnotation() => true;
}
''');
  }

  test_context_whileStatement_condition() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool foo() => false;
}

void f(A a) {
  while (a.foo()) {}
}
''');
  }

  test_context_yieldStatement_expression() async {
    await resolveTestCodeWithDiagnostics('''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 1;
}

Stream<int> f(A a) async* {
  yield a.foo();
}
''');
  }

  test_target_callable() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {

  @useResult
  int call() => 1;
}

void f(A a) {
  a();
//^
// [diag.unusedResult] The value of 'a' should be used.
}
''');
  }

  test_target_callable_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  B b() => B();
}
class B {
  @useResult
  int call(int i) => i;
}

void f(A a) {
  a.b()(5);
//  ^
// [diag.unusedResult] The value of 'b' should be used.
}
''');
  }

  test_target_callable_propertyAccess() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  B get b => B();
}
class B {
  @useResult
  int call() => 1;
}

void f(A a) {
  a.b();
//  ^
// [diag.unusedResult] The value of 'b' should be used.
}
''');
  }

  test_target_callable_recursive() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  B call(List l) => B();
}
class B {
  C call() => C();
}
class C {
  @useResult
  int call(String s) => 1;
}
void f(A a) {
  a([])()('');
//^
// [diag.unusedResult] The value of 'a' should be used.
}
''');
  }

  test_target_constructor_assigned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  A();
}

void f() {
  var bar = A();
  print(bar);
}
''');
  }

  test_target_constructor_primary_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A() {
  @useResult
  this;
}

void f() {
  A();
//^^^
// [diag.unusedResult] The value of 'A.new' should be used.
}
''');
  }

  test_target_constructor_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  A();
}

void f() {
  A();
//^^^
// [diag.unusedResult] The value of 'A.new' should be used.
}
''');
  }

  test_target_dotShorthandCallableGetter_invoked() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A Function() get factory => A.new;
}

void f() {
  A value = .factory();
  print(value);
}
''');
  }

  test_target_dotShorthandConstructor_assigned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  A.named();
}

void f() {
  A value = .named();
  print(value);
}
''');
  }

  test_target_dotShorthandConstructor_assignedInDeclarationPattern() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  final int value;

  @useResult
  A.named(this.value);
}

void f() {
  var A(:value) = .named(0);
  print(value);
}
''');
  }

  test_target_dotShorthandConstructor_returned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  A.named();
}

A f() => .named();
''');
  }

  test_target_dotShorthandConstructor_usedAsArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  A.named();
}

void consume(A value) {}

void f() {
  consume(.named());
}
''');
  }

  test_target_dotShorthandField_assigned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A instance = A();
}

void f() {
  A value = .instance;
  print(value);
}
''');
  }

  test_target_dotShorthandField_returned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A instance = A();
}

A f() => .instance;
''');
  }

  test_target_dotShorthandGetter_assigned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A get instance => A();
}

void f() {
  A value = .instance;
  print(value);
}
''');
  }

  test_target_dotShorthandGetter_assignedInDeclarationPattern() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  final int value;

  A(this.value);

  @useResult
  static A get instance => A(0);
}

void f() {
  var A(:value) = .instance;
  print(value);
}
''');
  }

  test_target_dotShorthandGetter_usedAsArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A get instance => A();
}

void consume(A value) {}

void f() {
  consume(.instance);
}
''');
  }

  test_target_dotShorthandMethod_assigned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A make() => A();
}

void f() {
  A value = .make();
  print(value);
}
''');
  }

  test_target_dotShorthandMethod_assigned_parenthesized() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A make() => A();
}

void f() {
  A value = (.make());
  print(value);
}
''');
  }

  test_target_dotShorthandMethod_assignedInDeclarationPattern() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  final int value;

  A(this.value);

  @useResult
  static A make() => A(0);
}

void f() {
  var A(:value) = .make();
  print(value);
}
''');
  }

  test_target_dotShorthandMethod_assignedInPattern() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  final int value;

  A(this.value);

  @useResult
  static A make() => A(0);
}

void f(int value) {
  A(:value) = .make();
  print(value);
}
''');
  }

  test_target_dotShorthandMethod_returned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A make() => A();
}

A f() => .make();
''');
  }

  test_target_dotShorthandMethod_usedAsArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A make() => A();
}

void consume(A value) {}

void f() {
  consume(.make());
}
''');
  }

  test_target_dotShorthandMethod_usedInEquality() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A make() => A();
}

bool f(A value) => value == .make();
''');
  }

  test_target_dotShorthandMethod_usedInIfNull() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static A make() => A();
}

A f(A? value) => value ?? .make();
''');
  }

  test_target_field_assigned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void main() {
  var bar = A().foo; // OK
  print(bar);
}
''');
  }

  test_target_field_functionExpression_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  Function foo = () {};
}

void main() {
  A().foo;
//    ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_field_returned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

int f() => A().foo;
int f2() {
  return A().foo;
}
''');
  }

  test_target_field_static_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  static int foo = 0;
}

void main() {
  A.foo;
//  ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_field_targetedMethod() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  String foo = '';
}

void main() {
  A().foo.toString(); // OK
}
''');
  }

  test_target_field_targetedProperty() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  String foo = '';
}

void main() {
  A().foo.hashCode; // OK
}
''');
  }

  test_target_field_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void main() {
  A().foo;
//    ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_field_unused_combinedSignature_mergedType() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

abstract class A {
  Future<dynamic> get foo;
}

class B {
  @useResult
  final Future<void> foo = Future.value();
}

class C extends B implements A {}

void f(C c) {
  c.foo;
//  ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_field_unused_originPrimaryConstructor() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A(@useResult var int foo);

void f(A a) {
  a.foo;
//  ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_field_usedAsArgument_positional() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo = 0;
}

void main() {
  print(A().foo); // OK
}
''');
  }

  test_target_getter_expressionStatement_dotId() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int get foo => 0;

void f() {
  foo.isEven;
}
''');
  }

  test_target_getter_expressionStatement_dotId_dotId() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int get foo => 0;

void f() {
  foo.isEven.hashCode;
}
''');
  }

  test_target_getter_logicalOperators() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  bool get foo => false;
}

void f(A a, bool b) {
  if (a.foo && b) {}
  while (b || A().foo) {}
}
''');
  }

  test_target_getter_returned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int get foo => 0;
}

int f() => A().foo;
int f2() {
  return A().foo;
}
''');
  }

  test_target_getter_targetedMethod() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  String get foo =>  '';
}

void main() {
  A().foo.toString(); // OK
}
''');
  }

  test_target_getter_topLevel() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int get foo => 0;

void f() {
  foo;
//^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_getter_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int get foo => 0;
}

void main() {
  A().foo;
//    ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_getter_unused_chain() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  A get b => this;
  @useResult
  int get foo => 0;
}

void f(A a) {
  a.b.foo;
//    ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_getter_unused_chain_constructor() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  A get b => this;
  @useResult
  int get foo => 0;
}

void f() {
  A().b.foo;
//      ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_getter_unused_nullAware() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int get foo => 0;
}

void f(A? a) {
  a?.foo;
//   ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_getter_unused_parenthesizedReceiver() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int get foo => 0;
}

void f(A a) {
  (a).foo;
//    ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_getter_unused_static_importPrefixed() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
import '' as self;

class A {
  @useResult
  static int get foo => 0;
}

void f() {
  self.A.foo;
//       ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_getter_usedAsArgument_positional() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int get foo => 0;
}

void main() {
  print(A().foo); // OK
}
''');
  }

  test_target_method_returned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 0;
}

int f() => A().foo();
int f2() {
  return A().foo();
}
''');
  }

  test_target_method_targetedMethod() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class A {
  @useResult
  String foo() => '';
}
void main() {
  A().foo().toString(); // OK
}
''');
  }

  test_target_method_targetedProperty() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  String foo() => '';
}

void main() {
  A().foo().hashCode; // OK
}
''');
  }

  test_target_method_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  int foo() => 0;
}

void main() {
  A().foo();
//    ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_method_unused_unresolvedReturnType() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @useResult
  Unresolved foo() => throw 0;
//^^^^^^^^^^
// [diag.undefinedClass] Undefined class 'Unresolved'.
}

void main() {
  A().foo();
//    ^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_topLevelVariable_assigned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo = 0;

void main() {
  var bar = foo; // OK
  print(bar);
}
''');
  }

  test_target_topLevelVariable_returned() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo = 0;

int bar() => foo; // OK
int baz() {
  return foo; // OK
}
''');
  }

  test_target_topLevelVariable_unused() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo = 0;

void main() {
  foo;
//^^^
// [diag.unusedResult] The value of 'foo' should be used.
}
''');
  }

  test_target_topLevelVariable_usedAsArgument_positional() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@useResult
int foo = 0;

void main() {
  print(foo); // OK
}
''');
  }

  void _enableAnonymousMethods() {
    writeTestPackageAnalysisOptionsFile(
      analysisOptionsContent(
        experimentalFeatures: [
          ...experimentalFeatures,
          Feature.anonymous_methods,
        ],
      ),
    );
  }
}
