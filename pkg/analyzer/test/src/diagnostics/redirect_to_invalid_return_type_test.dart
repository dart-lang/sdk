// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RedirectToInvalidReturnTypeTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class RedirectToInvalidReturnTypeTest extends PubPackageResolutionTest {
  test_extensionName() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.other();
  factory A.redirected() = E.named;
//                         ^^^^^^^
// [diag.redirectToInvalidReturnType] The return type 'A<int>' of the redirected constructor isn't a subtype of 'A<T>'.
}

extension E on A<int> {
  factory named() => throw 0;
  factory () => throw 0;
}
''');
  }

  test_onDeclaration() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

class B extends A {}

extension E1 on A {
  factory named() => throw 0;
}

extension E2 on B {
  factory redirected() = A.named;
//                       ^^^^^^^
// [diag.redirectToInvalidReturnType] The return type 'A' of the redirected constructor isn't a subtype of 'B'.
}
''');
  }

  test_onDeclaration_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E on A<int> {
  factory named() => throw 0;
  factory redirected() = A<num>.named;
//                       ^^^^^^^^^^^^
// [diag.redirectToInvalidReturnType] The return type 'A<num>' of the redirected constructor isn't a subtype of 'A<int>'.
}
''');
  }

  test_redirectToInvalidReturnType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A() {}
}
class B {
  factory B() = A;
//              ^
// [diag.redirectToInvalidReturnType] The return type 'A' of the redirected constructor isn't a subtype of 'B'.
}''');
  }

  test_redirectToInvalidReturnType_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
  factory A.redirected() = X;
//                         ^
// [diag.redirectToInvalidReturnType] The return type 'B<dynamic>' of the redirected constructor isn't a subtype of 'A<T>'.
}

class B<U> {}

typedef X<V> = B<V>;
''');
  }
}
