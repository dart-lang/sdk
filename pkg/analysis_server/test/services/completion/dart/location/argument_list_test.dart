// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../../client/completion_driver_test.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ArgumentListTest);
    defineReflectiveTests(FlutterArgumentListTest);
    defineReflectiveTests(NamedArgumentListTest);
  });
}

@reflectiveTest
class ArgumentListTest extends AbstractCompletionDriverTest
    with ArgumentListTestCases {}

mixin ArgumentListTestCases on AbstractCompletionDriverTest {
  Future<void> test_afterColon_annotation() async {
    await computeSuggestions('''
class A {
  const A({required int a});
}

const v01 = 0;

@A(a: ^)
void f() {}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListAnnotationNamed
suggestions
  v01
    kind: topLevelVariable
''');
  }

  Future<void> test_afterColon_beforeRightParen() async {
    await computeSuggestions('''
void f() {foo(bar: ^);}
''');
    assertResponse(r'''
suggestions
  true
    kind: keyword
  false
    kind: keyword
  const
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_afterColon_beforeRightParen_partial() async {
    await computeSuggestions('''
void f() {foo(bar: n^);}
''');
    assertResponse(r'''
replacement
  left: 1
suggestions
  const
    kind: keyword
  null
    kind: keyword
''');
  }

  Future<void> test_afterColon_constructor() async {
    await computeSuggestions('''
class A {
  A({required int a});
}

void f(int v01) {
  A(a: ^);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListConstructorNamed
suggestions
  v01
    kind: parameter
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_afterComma_beforeIndexExpression() async {
    await computeSuggestions('''
void f(List<int> l0) {
  g(0, ^l0[1]);
}
void g(int i, int j) {}
''');

    assertResponse(r'''
replacement
  right: 2
suggestions
  l0
    kind: parameter
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_afterComma_beforeMethodInvocation() async {
    allowedIdentifiers = {'random'};
    await computeSuggestions('''
class OC {
  OC(int a, double b);
}
void f(int n) {
  var random = Random();
  var list = List<OC>.generate(n, (i) => OC(i, ^random.nextInt(n)));
}
''');

    assertResponse(r'''
replacement
  right: 6
suggestions
  random
    kind: localVariable
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_afterInt_beforeRightParen() async {
    await computeSuggestions('''
void f() { print(42^); }
''');
    assertResponse(r'''
suggestions
''');
  }

  Future<void> test_afterLeftParen_beforeRightParen() async {
    await computeSuggestions('''
void f() {foo(^);}
''');
    assertResponse(r'''
suggestions
  const
    kind: keyword
  false
    kind: keyword
  true
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_afterLeftParen_beforeRightParen_factoryConstructor() async {
    printerConfiguration
      ..withDocumentation = true
      ..withElement = true;

    await computeSuggestions('''
class A {
  int fff;
  A._({this.fff});
  factory A({int fff}) = A._;
}
void f() {
  new A(^);
}
''');

    assertResponse(r'''
suggestions
  |fff: |
    kind: namedArgument
    element
      name: fff
      kind: parameter
''');
  }

  Future<void>
  test_afterLeftParen_beforeRightParen_fieldFormal_withDocumentation() async {
    printerConfiguration
      ..withDocumentation = true
      ..withElement = true;

    await computeSuggestions('''
class A {
  /// aaa
  ///
  /// bbb
  /// ccc
  int fff;
  A({this.fff});
}
void f() {
  new A(^);
}
''');

    assertResponse(r'''
suggestions
  |fff: |
    kind: namedArgument
    docComplete: aaa\n\nbbb\nccc
    docSummary: aaa
    element
      name: fff
      kind: parameter
''');
  }

  Future<void>
  test_afterLeftParen_beforeRightParen_fieldFormal_withoutDocumentation() async {
    printerConfiguration
      ..withDocumentation = true
      ..withElement = true;

    await computeSuggestions('''
class A {
  int fff;
  A({this.fff});
}
void f() {
  new A(^);
}
''');

    assertResponse(r'''
suggestions
  |fff: |
    kind: namedArgument
    element
      name: fff
      kind: parameter
''');
  }

  Future<void> test_afterLeftParen_beforeRightParen_partial() async {
    await computeSuggestions('''
void f() {foo(n^);}
''');
    assertResponse(r'''
replacement
  left: 1
suggestions
  const
    kind: keyword
  null
    kind: keyword
''');
  }

  Future<void> test_booleansDynamic() async {
    await computeSuggestions('''
void f(dynamic o) => f(^);
''');
    assertResponse(r'''
suggestions
  const
    kind: keyword
  false
    kind: keyword
  true
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_booleansForNullableObject() async {
    await computeSuggestions('''
void f(Object? o) => f(^);
''');
    assertResponse(r'''
suggestions
  false
    kind: keyword
  true
    kind: keyword
  null
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_booleansForObject() async {
    await computeSuggestions('''
void f(Object o) => f(^);
''');
    assertResponse(r'''
suggestions
  false
    kind: keyword
  true
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_closure_coreFunction() async {
    includeClosures = true;
    await computeSuggestions('''
void f(Function p0) {
  f(^);
}
''');
    assertResponse('''
suggestions
  () => ^,
    kind: invocation
  () {
    ^
  },
    kind: invocation
  p0
    kind: parameter
  switch
    kind: keyword
''');
  }

  Future<void> test_closure_namedParameters() async {
    includeClosures = true;
    await computeSuggestions('''
void f(void Function(int i) p0) {
  f(^);
}
''');
    assertResponse('''
suggestions
  (i) => ^,
    kind: invocation
  (i) {
    ^
  },
    kind: invocation
  p0
    kind: parameter
  switch
    kind: keyword
''');
  }

  Future<void> test_closure_unnamedParameters() async {
    includeClosures = true;
    await computeSuggestions('''
void f(void Function(int) p0) {
  f(^);
}
''');
    assertResponse('''
suggestions
  (p0) => ^,
    kind: invocation
  (p0) {
    ^
  },
    kind: invocation
  p0
    kind: parameter
  switch
    kind: keyword
''');
  }

  Future<void> test_closure_unnamedParameters_equal() async {
    includeClosures = true;
    await computeSuggestions('''
void f(void Function(int p2, int p2_1, int) p0) {
  f(^);
}
''');
    // We expect it to try and use `p2` but since it is already in use, it
    // should try `p2_1`, and then `p2_2`.
    assertResponse('''
suggestions
  (p2, p2_1, p2_2) => ^,
    kind: invocation
  (p2, p2_1, p2_2) {
    ^
  },
    kind: invocation
  p0
    kind: parameter
  switch
    kind: keyword
''');
  }

  Future<void> test_dotShorthands_constructor() async {
    await computeSuggestions('''
class A {
  A({int? foo01, int? foo02});
}

A a = .new(^);
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListConstructorNamed
suggestions
  |foo01: |
    kind: namedArgument
  |foo02: |
    kind: namedArgument
''');
  }

  Future<void> test_dotShorthands_constructor_unnamed() async {
    await computeSuggestions('''
class A {
  A(int a);
}

void f(int v01) {
  A a = .new(^);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListConstructorUnnamed
suggestions
  v01
    kind: parameter
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_dotShorthands_method() async {
    await computeSuggestions('''
class A {
  static A foo({int? foo01, int? foo02}) => A();
}

A a = .foo(^);
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListMethodNamed
suggestions
  |foo01: |
    kind: namedArgument
  |foo02: |
    kind: namedArgument
''');
  }

  Future<void> test_dotShorthands_method_unnamed() async {
    await computeSuggestions('''
class A {
  static A foo(int a) => A();
}

void f(int v01) {
  A a = .foo(^);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListMethodUnnamed
suggestions
  v01
    kind: parameter
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_enum_named() async {
    await computeSuggestions('''
void f({required E0 e}) {}

enum E0 { v0, v1 }

class C0 {}

void g() {
  f(e: ^);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListMethodNamed
suggestions
  E0
    kind: enum
  E0.v0
    kind: enumConstant
  E0.v1
    kind: enumConstant
  C0
    kind: class
  C0
    kind: constructorInvocation
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_enum_unnamed() async {
    await computeSuggestions('''
void f(E0 e) {}

enum E0 { v0, v1 }

class C0 {}

void g() {
  f(^);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListMethodUnnamed
suggestions
  E0
    kind: enum
  E0.v0
    kind: enumConstant
  E0.v1
    kind: enumConstant
  C0
    kind: constructorInvocation
  C0
    kind: class
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_field_afterThis_constructor() async {
    allowedIdentifiers = {'a', 'b'};
    await computeSuggestions('''
class C {
  final int a;
  final int? b;
  C({
    required this.a,
    required int this.^,
  });
}
''');
    assertResponse(r'''
suggestions
  b
    kind: field
''');
  }

  Future<void> test_functionTearoff() async {
    identifierRegExp = RegExp(r'^myFunction');
    await computeSuggestions('''
void f(void Function(int) x) {
  f(^);
}

void myFunction(int i) {}
''');
    assertResponse(r'''
suggestions
  myFunction
    kind: function
  switch
    kind: keyword
''');
  }

  Future<void> test_functionTearoff_coreFunction() async {
    identifierRegExp = RegExp(r'^myFunction');
    await computeSuggestions('''
class RaisedButton {
  RaisedButton({Function? onPressed});
}

void x() {
  RaisedButton(onPressed: ^);
}

void myFunction() {}
''');
    assertResponse(r'''
suggestions
  myFunction
    kind: function
  switch
    kind: keyword
''');
  }

  Future<void> test_noClosure_const() async {
    includeClosures = true;
    await computeSuggestions('''
class C {
  const C(void Function() f);
}
void f0() {
  const C(^);
}
''');
    assertResponse('''
suggestions
  f0
    kind: function
''');
  }

  Future<void> test_noClosure_const_named() async {
    includeClosures = true;
    await computeSuggestions('''
class C {
  const C({required void Function() f});
}
void f0() {
  const C(f: ^);
}
''');
    assertResponse('''
suggestions
  f0
    kind: function
''');
  }

  Future<void> test_notDeclaredFunction() async {
    await computeSuggestions('''
void f() {foo(^);}
''');
    assertResponse(r'''
suggestions
  const
    kind: keyword
  false
    kind: keyword
  true
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_null() async {
    await computeSuggestions('''
void f(Null n) => f(^);
''');
    assertResponse(r'''
suggestions
  null
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_null_named() async {
    await computeSuggestions('''
void f({Null n}) => f(n: ^);
''');
    assertResponse(r'''
suggestions
  null
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_nullableClosure() async {
    await computeSuggestions('''
void f(void Function(int i)? x) {
  f(^);
}
''');
    assertResponse('''
suggestions
  null
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_required_beforeRequired_constructor() async {
    allowedIdentifiers = {'required'};
    await computeSuggestions('''
class C {
  final int a;
  C({
    re^
    required this.a,
  });
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  required
    kind: keyword
''');
  }

  Future<void> test_required_beforeRequired_function() async {
    allowedIdentifiers = {'required'};
    await computeSuggestions('''
void f({re^ required int a}) {}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  required
    kind: keyword
''');
  }

  Future<void> test_required_beforeThis_constructor() async {
    allowedIdentifiers = {'required'};
    await computeSuggestions('''
class C {
  final int a;
  final int? b;
  C({
    required this.a,
    re^ this.b,
  });
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  required
    kind: keyword
''');
  }

  Future<void> test_staticMember_named() async {
    await computeSuggestions('''
void f({required C0 c}) {}

class C0 {
  static const v0 = C0._();
  static final v1 = C0._();
  static C0 get g0 => C0._();
  const C0._();
}

class C1 {}

void g() {
  f(c: ^);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListMethodNamed
suggestions
  C0.g0
    kind: getter
  C0.v0
    kind: field
  C0.v1
    kind: field
  C0
    kind: class
  C0._
    kind: constructorInvocation
  C1
    kind: class
  C1
    kind: constructorInvocation
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  // https://github.com/dart-lang/sdk/issues/49256
  Future<void> test_staticMember_named_imported_constField_withPrefix() async {
    allowedIdentifiers = {'Colors', 'white', 'white70'};
    newFile('$testPackageLibPath/a.dart', '''
class Color {
  const Color(int v);
}

class Colors {
  static const Color white = Color(0);
  static const Color white70 = Color(1);
  static const Color black = Color(2);
}

class TextStyle {
  const TextStyle({Color? color});
}
''');
    await computeSuggestions('''
import 'a.dart';

void f() {
  TextStyle(color: white^);
}
''');
    assertResponse(r'''
replacement
  left: 5
suggestions
  Colors.white
    kind: field
  Colors.white70
    kind: field
''');
  }

  // https://github.com/dart-lang/sdk/issues/49256
  Future<void> test_staticMember_named_imported_field_withPrefix() async {
    allowedIdentifiers = {'Constant', 'myTextSize'};
    newFile('$testPackageLibPath/a.dart', '''
class Constant {
  static double myTextSize = 14;
}

class TextStyle {
  const TextStyle({double? fontSize});
}
''');
    await computeSuggestions('''
import 'a.dart';

void f() {
  TextStyle(fontSize: my^);
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  Constant.myTextSize
    kind: field
''');
  }

  Future<void> test_staticMember_unnamed() async {
    await computeSuggestions('''
void f(C0 c) {}

class C0 {
  static const v0 = C0._();
  static final v1 = C0._();
  static C0 get g0 => C0._();
  const C0._();
}

class C1 {}

void g() {
  f(^);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListMethodUnnamed
suggestions
  C0.g0
    kind: getter
  C0.v0
    kind: field
  C0.v1
    kind: field
  C0._
    kind: constructorInvocation
  C0
    kind: class
  C1
    kind: constructorInvocation
  C1
    kind: class
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_staticMethod_constConstructor_const() async {
    allowedIdentifiers = {'new', 'other', 'staticMethod'};
    await computeSuggestions('''
class C {
  const C({void Function()? f});
  C.other();
  static void staticMethod() {}
}
void f0() {
  const C(f: C.^);
}
''');
    assertResponse('''
suggestions
  new
    kind: constructor
  other
    kind: constructor
  staticMethod
    kind: method
''');
  }

  Future<void> test_type_beforeThis_constructor() async {
    allowedIdentifiers = {'required', 'int'};
    await computeSuggestions('''
class C {
  final int a;
  final int? b;
  C({
    required this.a,
    ^ this.b,
  });
}
''');
    assertResponse(r'''
suggestions
  int
    kind: class
  this
    kind: keyword
  required
    kind: keyword
  super
    kind: keyword
  void
    kind: keyword
  dynamic
    kind: keyword
  covariant
    kind: keyword
''');
  }

  Future<void> test_type_betweenRequiredAndThis_constructor() async {
    allowedIdentifiers = {'required', 'int'};
    await computeSuggestions('''
class C {
  final int a;
  final int? b;
  C({
    required this.a,
    required ^ this.b,
  });
}
''');
    assertResponse(r'''
suggestions
  int
    kind: class
''');
  }

  Future<void> test_typeParameters_constructor() async {
    allowedIdentifiers = {'LocalType'};
    await computeSuggestions('''
class C<LocalType> {
  final int a;
  C({
    ^
    this.a,
  });
}
''');
    assertResponse(r'''
suggestions
  this
    kind: keyword
  required
    kind: keyword
  super
    kind: keyword
  LocalType
    kind: typeParameter
  void
    kind: keyword
  dynamic
    kind: keyword
  covariant
    kind: keyword
''');
  }
}

@reflectiveTest
class FlutterArgumentListTest extends AbstractCompletionDriverTest
    with FlutterArgumentListTestCases {
  @override
  bool get includeKeywords => false;
}

mixin FlutterArgumentListTestCases on AbstractCompletionDriverTest {
  @override
  bool get addFlutterPackageDep => true;

  Future<void> test_afterComma_beforeRightParen_inInstanceCreation_1() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

build() => new Row(
    key: null,
    ^
  );
''');

    printerConfiguration.filter = (suggestion) {
      return suggestion.completion.startsWith('children');
    };

    assertResponse(r'''
suggestions
  children: [^],
    kind: namedArgument
''');
  }

  Future<void> test_afterLeftParen_beforeArgument_inInstanceCreation_2() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

build() => new Row(
    ^
    key: null,
  );
''');

    printerConfiguration.filter = (suggestion) {
      return suggestion.completion.startsWith('children');
    };

    assertResponse(r'''
suggestions
  children: [^],
    kind: namedArgument
''');
  }

  Future<void>
  test_afterLeftParen_beforeColon_inInstanceCreation_partial() async {
    // Ensure a trailing comma is not added when only replacing the name.

    await computeSuggestions('''
import 'package:flutter/material.dart';

build() => new Row(
    ke^: null,
  );
''');

    printerConfiguration.filter = (suggestion) {
      return suggestion.completion.startsWith('key');
    };

    assertResponse(r'''
replacement
  left: 2
suggestions
  key
    kind: namedArgument
''');
  }

  Future<void>
  test_afterLeftParen_beforeColon_inInstanceCreation_withExistingValue_partial() async {
    // Ensure we don't include list markers if there's already a value.

    await computeSuggestions('''
import 'package:flutter/material.dart';

build() => new Row(
    ch^: []
  );
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  children
    kind: namedArgument
''');
  }

  Future<void>
  test_afterLeftParen_beforeRightParen_inInstanceCreation_0() async {
    await computeSuggestions('''
import 'package:flutter/widgets.dart';

build() => new Row(
    ^
  );
''');

    printerConfiguration.filter = (suggestion) {
      return suggestion.completion.startsWith('children');
    };

    assertResponse(r'''
suggestions
  children: [^],
    kind: namedArgument
''');
  }

  Future<void>
  test_afterLeftParen_beforeRightParen_inInstanceCreation_01() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

build() => new Scaffold(
      appBar: new AppBar(
        ^
      ),
);
''');

    printerConfiguration.filter = (suggestion) {
      return suggestion.completion.startsWith('backgroundColor');
    };

    assertResponse(r'''
suggestions
  backgroundColor: ^,
    kind: namedArgument
''');
  }

  Future<void>
  test_afterLeftParen_beforeRightParen_inInstanceCreation_children_dynamic() async {
    // Ensure we don't generate unneeded <dynamic> param if a future API doesn't
    // type it's children.

    await computeSuggestions('''
import 'package:flutter/material.dart';

build() => new Container(
    child: new DynamicRow(^);
  );

class DynamicRow extends Widget {
  DynamicRow({List children: null});
}
''');

    assertResponse(r'''
suggestions
  children: [^],
    kind: namedArgument
''');
  }

  Future<void>
  test_afterLeftParen_beforeRightParen_inInstanceCreation_mapValue() async {
    // Ensure we don't generate Map params for a future API

    await computeSuggestions('''
import 'package:flutter/material.dart';

build() => new Container(
    child: new MapRow(^);
  );

class MapRow extends Widget {
  MapRow({Map<Object, Object> children: null});
}
''');

    assertResponse(r'''
suggestions
  children: ^,
    kind: namedArgument
''');
  }

  Future<void>
  test_afterLeftParen_beforeRightParen_inInstanceCreation_slivers() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

build() => new CustomScrollView(
    ^
  );

class CustomScrollView extends Widget {
  CustomScrollView({List<Widget> slivers});
}
''');

    assertResponse(r'''
suggestions
  slivers: [^],
    kind: namedArgument
''');
  }

  Future<void>
  test_afterLeftParen_beforeRightParen_inMethodInvocation_nonFlutter() async {
    // Ensure we don't generate params for a non-flutter method invocation.

    await computeSuggestions('''
import 'package:flutter/material.dart';

void f() {
  foo(^);
}

foo({String children}) {}
''');

    assertResponse(r'''
suggestions
  |children: |
    kind: namedArgument
''');
  }

  Future<void> test_dotShorthands_widgetConstructor_named() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

MyWidget f() => .new(^);

class MyWidget extends Widget {
  MyWidget({int? foo01});
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListWidgetConstructorNamed
suggestions
  |foo01: |
    kind: namedArgument
''');
  }

  Future<void> test_dotShorthands_widgetConstructor_unnamed() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

MyWidget f(int v01) => .new(^);

class MyWidget extends Widget {
  MyWidget(int a);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListWidgetConstructorUnnamed
suggestions
  v01
    kind: parameter
''');
  }

  Future<void> test_widgetConstructor_named() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

Widget f() => MyWidget(^);

class MyWidget extends Widget {
  MyWidget({int? foo01});
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListWidgetConstructorNamed
suggestions
  foo01: ^,
    kind: namedArgument
''');
  }

  Future<void> test_widgetConstructor_named_value() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

Widget f(int v01) => MyWidget(foo01: ^);

class MyWidget extends Widget {
  MyWidget({required int foo01});
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListWidgetConstructorNamed
suggestions
  v01
    kind: parameter
''');
  }

  Future<void> test_widgetConstructor_unnamed() async {
    await computeSuggestions('''
import 'package:flutter/material.dart';

Widget f(int v01) => MyWidget(^);

class MyWidget extends Widget {
  MyWidget(int a);
}
''');
    printerConfiguration.withLocationName = true;
    assertResponse(r'''
location: argumentListWidgetConstructorUnnamed
suggestions
  v01
    kind: parameter
''');
  }
}

@reflectiveTest
class NamedArgumentListTest extends AbstractCompletionDriverTest
    with NamedArgumentListTestCases {
  @override
  bool get includeKeywords => false;
}

mixin NamedArgumentListTestCases on AbstractCompletionDriverTest {
  @override
  Future<void> setUp() async {
    await super.setUp();
    allowedIdentifiers = {'foo01', 'foo02', 'foo03', 'foo04', 'foo05'};
  }

  Future<void> test_named_01() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(^)',
      check: (String where) {
        assertResponse(r'''
suggestions
  |foo01: |
    kind: namedArgument
  |foo02: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_02() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(foo0^)',
      check: (String where) {
        assertResponse(r'''
replacement
  left: 4
suggestions
  |foo01: |
    kind: namedArgument
  |foo02: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_03() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(f^ foo02: 2)',
      check: (String where) {
        assertResponse(r'''
replacement
  left: 1
suggestions
  foo01: ^,
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_04() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(f^, foo02: 2)',
      check: (String where) {
        assertResponse(r'''
replacement
  left: 1
suggestions
  |foo01: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_05() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(f^ , foo02: 2)',
      check: (String where) {
        assertResponse(r'''
replacement
  left: 1
suggestions
  |foo01: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_06() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(^f,)',
      check: (String where) {
        assertResponse(r'''
replacement
  right: 1
suggestions
  |foo01: |
    kind: namedArgument
  |foo02: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_07() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(^ foo02: 2)',
      check: (String where) {
        assertResponse(r'''
suggestions
  foo01: ^,
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_08() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(^foo02: 2)',
      check: (String where) {
        assertResponse(r'''
replacement
  right: 5
suggestions
  foo01
    kind: namedArgument
  foo02
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_09() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(^, foo02: 2)',
      check: (String where) {
        assertResponse(r'''
suggestions
  |foo01: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_10() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(^ , foo02: 2)',
      check: (String where) {
        assertResponse(r'''
suggestions
  |foo01: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_11() async {
    await _tryParametersArguments(
      parameters: '(int foo01, {int? foo02, int? foo03})',
      arguments: '(1, ^, foo03: 3)',
      check: (String where) {
        assertResponse(r'''
suggestions
  |foo02: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_12() async {
    await _tryParametersArguments(
      parameters: '(int foo01, {int? foo02, int? foo03})',
      arguments: '(1, ^ foo03: 3)',
      check: (String where) {
        assertResponse(r'''
suggestions
  foo02: ^,
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_13() async {
    await _tryParametersArguments(
      parameters: '(int foo01, {int? foo02, int? foo03})',
      arguments: '(1, ^foo03: 3)',
      check: (String where) {
        assertResponse(r'''
replacement
  right: 5
suggestions
  foo02
    kind: namedArgument
  foo03
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_14() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(foo02: 2^)',
      check: (String where) {
        assertResponse(r'''
suggestions
''', where: where);
      },
    );
  }

  @failingTest
  Future<void> test_named_15() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(foo02: 2 ^)',
      check: (String where) {
        assertResponse(r'''
suggestions
  |, foo01: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_16() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(foo02: 2, ^)',
      check: (String where) {
        assertResponse(r'''
suggestions
  |foo01: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_17() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(foo02: 2, f^)',
      check: (String where) {
        assertResponse(r'''
replacement
  left: 1
suggestions
  |foo01: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_18() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(foo02: 2, f^,)',
      check: (String where) {
        assertResponse(r'''
replacement
  left: 1
suggestions
  |foo01: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_19() async {
    await _tryParametersArguments(
      parameters: '(int foo01, int foo02, int foo03, {int? foo04, int? foo05})',
      arguments: '(1, ^, 3)',
      check: (String where) {
        assertResponse(r'''
suggestions
  |foo04: |
    kind: namedArgument
  |foo05: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_20() async {
    await _tryParametersArguments(
      languageVersion: '2.15',
      parameters: '(int foo01, int foo02, int foo03, {int? foo04, int? foo05})',
      arguments: '(1, ^, 3)',
      check: (String where) {
        assertResponse(r'''
suggestions
  |foo04: |
    kind: namedArgument
  |foo05: |
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_21() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(f^: 0)',
      check: (String where) {
        assertResponse(r'''
replacement
  left: 1
suggestions
  foo01
    kind: namedArgument
  foo02
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_22() async {
    await _tryParametersArguments(
      parameters: '(bool foo01, {int? foo02, int? foo03})',
      arguments: '(false, ^f: 2)',
      check: (String where) {
        assertResponse(r'''
replacement
  right: 1
suggestions
  foo02
    kind: namedArgument
  foo03
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_23() async {
    await _tryParametersArguments(
      parameters: '(int foo01, {int? foo02})',
      arguments: '(0, foo^ba: 2)',
      check: (String where) {
        assertResponse(r'''
replacement
  left: 3
  right: 2
suggestions
  foo02
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_24() async {
    await _tryParametersArguments(
      parameters: '(bool foo01, {int? foo02, int? foo03})',
      arguments: '(0, ^: 2)',
      check: (String where) {
        assertResponse(r'''
suggestions
  foo02
    kind: namedArgument
  foo03
    kind: namedArgument
''', where: where);
      },
    );
  }

  Future<void> test_named_25() async {
    await _tryParametersArguments(
      parameters: '({int? foo01, int? foo02})',
      arguments: '(foo01: ^)',
      check: (String where) {
        assertResponse(r'''
suggestions
''', where: where);
      },
    );
  }

  Future<void> test_privateNamed() async {
    await computeSuggestions('''
class A {
  final int? _foo;
  A({this._foo});
}

f() {
  A(^);
}
''');
    assertResponse(r'''
suggestions
  |foo: |
    kind: namedArgument
''');
  }

  Future<void> test_superCall_excludesSuperParams() async {
    await computeSuggestions('''
class A {
  final int x;
  final int y;
  A({this.x, this.y})
}

class B extends A {
  B({super.x}) : super(^);
}
''');
    // Only y is included because x is a super param.
    assertResponse(r'''
suggestions
  |y: |
    kind: namedArgument
''');
  }

  Future<void> test_superCall_excludesUsedNames() async {
    await computeSuggestions('''
class A {
  final int x;
  final int y;
  A({this.x, this.y})
}

class B extends A {
  B() : super(x: 1, ^);
}
''');
    // Only y is included because x is already used.
    assertResponse(r'''
suggestions
  |y: |
    kind: namedArgument
''');
  }

  Future<void> _tryParametersArguments({
    String? languageVersion,
    required String parameters,
    required String arguments,
    required void Function(String) check,
  }) async {
    var languageVersionLine = languageVersion != null
        ? '// @dart = $languageVersion'
        : '// no language version override';

    Future<void> computeAndCheck(String code, String where) async {
      await computeSuggestions(code);
      check(where);
    }

    await computeAndCheck('''
$languageVersionLine
class A {
  const A$parameters;
}
@A$arguments
void f() {}
''', ' (annotation, local class)');

    newFile('$testPackageLibPath/a.dart', '''
class A {
  const A$parameters;
}
''');
    await computeAndCheck('''
$languageVersionLine
import 'a.dart';
@A$arguments
void f() {}
''', ' (annotation, imported class)');

    newFile('$testPackageLibPath/a.dart', '''
class A {
  const A$parameters;
}
''');
    await computeAndCheck('''
$languageVersionLine
import 'a.dart' as p;
@p.A$arguments
void f() {}
''', ' (annotation, imported class, prefixed)');

    await computeAndCheck('''
$languageVersionLine
enum E {
  v$arguments;
  const E$parameters;
}
''', ' (enum constant)');

    await computeAndCheck('''
$languageVersionLine
import 'a.dart';
void f$parameters {}
var v = (f)$arguments;
''', ' (function expression invocation)');

    await computeAndCheck('''
$languageVersionLine
class A {
  A$parameters;
}
var v = A$arguments;
''', ' (instance creation, local class, generative)');

    newFile('$testPackageLibPath/a.dart', '''
class A {
  A$parameters;
}
''');
    await computeAndCheck('''
$languageVersionLine
import 'a.dart';
var v = A$arguments;
''', ' (instance creation, imported class, generative)');

    newFile('$testPackageLibPath/a.dart', '''
class A {
  factory A$parameters => throw 0;
}
''');
    await computeAndCheck('''
$languageVersionLine
import 'a.dart';
var v = A$arguments;
''', ' (instance creation, imported class, factory)');

    await computeAndCheck('''
$languageVersionLine
class A {
  void foo$parameters {}
}
var v = A().foo$arguments;
''', ' (method invocation, local method)');

    await computeAndCheck('''
$languageVersionLine
void f$parameters {}
var v = f$arguments;
''', ' (method invocation, local function)');

    newFile('$testPackageLibPath/a.dart', '''
void f$parameters {}
''');
    await computeAndCheck('''
$languageVersionLine
import 'a.dart';
var v = f$arguments;
''', ' (method invocation, imported function)');

    await computeAndCheck('''
$languageVersionLine
void foo(void Function$parameters f) {
  f$arguments;
}
''', ' (invocation, function typed formal parameter)');

    await computeAndCheck('''
$languageVersionLine
void foo() {
  void Function$parameters f; // not initialized
  f$arguments;
}
''', ' (invocation, function typed local variable)');

    await computeAndCheck('''
$languageVersionLine
void Function$parameters foo() => throw 0;
void f() {
  foo()$arguments;
}
''', ' (invocation, function typed expression)');

    await computeAndCheck('''
$languageVersionLine
class A {
  void Function$parameters get f => throw 0;
  void foo() {
    f$arguments;
  }
}
''', ' (invocation, function typed class getter)');

    await computeAndCheck('''
$languageVersionLine
void Function$parameters get f => throw 0;
void foo() {
  f$arguments;
}
''', ' (invocation, function typed top-level getter)');
  }
}
