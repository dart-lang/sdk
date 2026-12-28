// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExtensionConstructorInvalidReturnTypeTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ExtensionConstructorInvalidReturnTypeTest
    extends PubPackageResolutionTest {
  test_annotation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  const A();
}

extension E on A<int> {
  const factory named() = A<int>;
}

@A<String>.named()
// [diag.extensionConstructorInvalidReturnType][column 2][length 15] The constructor of the extension creates 'A<int>', which isn't a subtype of 'A<String>'.
void f() {}
''');
  }

  test_invocation_genericExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

void f() {
  A<int, String>.named();
//^^^^^^^^^^^^^^^^^^^^
// [diag.extensionConstructorInvalidReturnType] The constructor of the extension creates 'A<dynamic, int>', which isn't a subtype of 'A<int, String>'.
}
''');
  }

  test_invocation_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A._();
}

extension E on A<int> {
  factory named() => throw 0;
  factory () => throw 0;
}

void f() {
  A<String>.named();
//^^^^^^^^^^^^^^^
// [diag.extensionConstructorInvalidReturnType] The constructor of the extension creates 'A<int>', which isn't a subtype of 'A<String>'.
}
''');
  }

  test_invocation_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A._();
}

extension E on A<int> {
  factory named() => throw 0;
  factory () => throw 0;
}

typedef X = A<String>;

void f() {
  X.named();
//^^^^^^^
// [diag.extensionConstructorInvalidReturnType] The constructor of the extension creates 'A<int>', which isn't a subtype of 'A<String>'.
}
''');
  }

  test_invocation_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A._();
}

extension E on A<int> {
  factory named() => throw 0;
  factory () => throw 0;
}

void f() {
  A<String>();
//^^^^^^^^^
// [diag.extensionConstructorInvalidReturnType] The constructor of the extension creates 'A<int>', which isn't a subtype of 'A<String>'.
}
''');
  }

  test_redirection() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E1 on A<int> {
  factory named() => throw 0;
}

extension E2 on A<Object> {
  factory redirected() = A<String>.named;
//                       ^^^^^^^^^^^^^^^
// [diag.extensionConstructorInvalidReturnType] The constructor of the extension creates 'A<int>', which isn't a subtype of 'A<String>'.
}
''');
  }

  test_tearOff() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A._();
}

extension E on A<int> {
  factory named() => throw 0;
}

void f() {
  A<String>.named;
//^^^^^^^^^^^^^^^
// [diag.extensionConstructorInvalidReturnType] The constructor of the extension creates 'A<int>', which isn't a subtype of 'A<String>'.
}
''');
  }

  test_tearOff_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A._();
}

extension E on A<int> {
  factory named() => throw 0;
}

typedef X = A<String>;

void f() {
  X.named;
//^^^^^^^
// [diag.extensionConstructorInvalidReturnType] The constructor of the extension creates 'A<int>', which isn't a subtype of 'A<String>'.
}
''');
  }
}
