// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoAnnotationConstructorArgumentsTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class NoAnnotationConstructorArgumentsTest extends PubPackageResolutionTest {
  test_extension() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

extension E on A {
  const factory named() = A;
}

@E.named
// [diag.noAnnotationConstructorArguments][column 1][length 8] Annotation creation must have arguments.
void f() {}
''');
  }

  test_named_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A.named();
}

@A.named
// [diag.noAnnotationConstructorArguments][column 1][length 8] Annotation creation must have arguments.
void f() {}
''');
  }

  test_named_notConst() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A.named();
}

@A.named
// [diag.noAnnotationConstructorArguments][column 1][length 8] Annotation creation must have arguments.
void f() {}
''');
  }

  test_onDeclaration() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

extension E on A {
  const factory named() = A;
}

@A.named
// [diag.noAnnotationConstructorArguments][column 1][length 8] Annotation creation must have arguments.
void f() {}
''');
  }

  test_unnamed_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

@A
// [diag.noAnnotationConstructorArguments][column 1][length 2] Annotation creation must have arguments.
void f() {}
''');
  }

  test_unnamed_notConst() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
}

@A
// [diag.noAnnotationConstructorArguments][column 1][length 2] Annotation creation must have arguments.
void f() {}
''');
  }

  test_unnamed_notConst_factory() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory A() => throw 0;
}

@A
// [diag.noAnnotationConstructorArguments][column 1][length 2] Annotation creation must have arguments.
void f() {}
''');
  }
}
