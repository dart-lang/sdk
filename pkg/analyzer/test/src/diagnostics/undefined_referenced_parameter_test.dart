// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UndefinedReferencedParameterTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class UndefinedReferencedParameterTest extends PubPackageResolutionTest {
  @override
  void setUp() {
    super.setUp();
    writeTestPackageConfigWithMeta();
  }

  test_constructor() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'undef')
//                                    ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'A.new'.
  A([int? value]);
}
''');
  }

  test_constructor_named() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'undef')
//                                    ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'A.named'.
  A.named([int? value]);
}
''');
  }

  test_constructor_newKeyword_named() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'undef')
//                                    ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'A.named'.
  new named([int? value]);
}
''');
  }

  test_constructor_parameterDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  @UseResult.unless(parameterDefined: 'value')
  A([int? value]);
}
''');
  }

  test_constructor_parameterDefined_privateNamed() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A {
  final int? _value;

  @UseResult.unless(parameterDefined: 'value')
  A({this._value});

  int? get value => _value;
}
''');
  }

  test_constructor_primary() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A([int? value]) {
  @UseResult.unless(parameterDefined: 'undef')
//                                    ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'A.new'.
  this;
}
''');
  }

  test_constructor_primary_parameterDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class A([int? value]) {
  @UseResult.unless(parameterDefined: 'value')
  this;
}
''');
  }

  test_localFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

void f() {
  @UseResult.unless(parameterDefined: 'undef')
//                                    ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'g'.
  int g([int? value]) => value ?? 0;

  print(g());
}
''');
  }

  test_messageText_literalString() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Foo {
  @UseResult.unless(parameterDefined: 'undef')
//                                    ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'foo'.
  int foo([int? value]) => value ?? 0;
}
''');
  }

  test_messageText_stringReference() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

const s = 'undef';

class Foo {
  @UseResult.unless(parameterDefined: s)
//                                    ^
// [diag.undefinedReferencedParameter] The parameter 's' isn't defined by 'foo'.
  int foo([int? value]) => value ?? 0;
}
''');
  }

  test_method() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Foo {
  @UseResult.unless(parameterDefined: 'undef')
//                                    ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'foo'.
  int foo([int? value]) => value ?? 0;
}
''');
  }

  test_method_importPrefixed() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart' as meta;

class Foo {
  @meta.UseResult.unless(parameterDefined: 'undef')
//                                         ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'foo'.
  int foo([int? value]) => value ?? 0;
}
''');
  }

  test_method_parameterDefined() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Foo {
  @UseResult.unless(parameterDefined: 'value')
  int foo([int? value]) => value ?? 0;
}
''');
  }

  test_topLevelFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@UseResult.unless(parameterDefined: 'undef')
//                                  ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'foo'.
int foo([int? value]) => value ?? 0;
''');
  }

  test_topLevelGetter_formalParameters() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@UseResult.unless(parameterDefined: 'undef')
//                                  ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'foo'.
int get foo(int value) => value;
//         ^
// [diag.getterWithParameters] Getters must be declared without a parameter list.
''');
  }

  test_topLevelSetter() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

@UseResult.unless(parameterDefined: 'undef')
// [diag.invalidAnnotationTarget][column 2][length 16] The annotation 'UseResult.unless' can only be used on constructors, fields, getters, methods, top-level functions, or top-level variables.
//                                  ^^^^^^^
// [diag.undefinedReferencedParameter] The parameter 'undef' isn't defined by 'foo'.
set foo(int value) {}
''');
  }
}
