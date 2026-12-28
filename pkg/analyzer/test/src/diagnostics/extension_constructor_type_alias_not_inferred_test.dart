// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExtensionConstructorTypeAliasNotInferredTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ExtensionConstructorTypeAliasNotInferredTest
    extends PubPackageResolutionTest {
  test_invocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X.named();
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');
  }

  test_invocation_annotation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  const A();
}

extension E<V> on A<V, int> {
  const factory named() = A;
}

typedef X<T> = A<T, int>;

@X.named()
// [diag.extensionConstructorTypeAliasNotInferred][column 2][length 7] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
void f() {}
''');
  }

  test_invocation_arguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named(V v) => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X.named(0, foo: 1);
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
//           ^^^
// [diag.undefinedNamedParameter] The named parameter 'foo' isn't defined.
}
''');
  }

  test_invocation_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  const A();
}

extension E<V> on A<V, int> {
  const factory named() = A;
}

typedef X<T> = A<T, int>;

const x = X.named();
//        ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
''');
  }

  test_invocation_contextType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

A<int, int> f() => X.named();
//                 ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
''');
  }

  test_invocation_declaredByClass() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A.named();
}

typedef X<T> = A<T, int>;

void f() {
  X.named();
}
''');
  }

  test_invocation_member() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X.named().foo;
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');
  }

  test_invocation_new() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  new X.named();
//    ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');
  }

  test_invocation_notGenericClass() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

typedef X<T> = A;

void f() {
  X.named();
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');
  }

  test_invocation_notGenericTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X = A<num, int>;

void f() {
  X.named();
}
''');
  }

  test_invocation_nullable() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>?;

void f() {
  X.named();
//  ^^^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'named'.
}
''');
  }

  test_invocation_properRename() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T, U> = A<T, U>;

void f() {
  X.named();
}
''');
  }

  test_invocation_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, int> {
  factory () => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X();
//^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'new'.
}
''');
  }

  test_invocation_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X<num>.named();
}
''');
  }

  test_redirection() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E1<V> on A<V, int> {
  factory named() => throw 0;
}

extension E2 on A<num, int> {
  factory foo() = X.named;
//                ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}

typedef X<T> = A<T, int>;
''');
  }

  test_redirection_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  const A();
}

extension E1<V> on A<V, int> {
  const factory named() = A;
}

extension E2 on A<num, int> {
  const factory foo() = X.named;
//                      ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}

typedef X<T> = A<T, int>;
''');
  }

  test_redirection_declaredByClass() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  factory named() => throw 0;
}

extension E1<V> on A<V, int> {
  factory named() => throw 0;
}

extension E2 on A<num, int> {
  factory foo() = X.named;
}

typedef X<T> = A<T, int>;
''');
  }

  test_redirection_notGenericClass() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E1 on A {
  factory named() => throw 0;
}

extension E2 on A {
  factory foo() = X.named;
//                ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}

typedef X<T> = A;
''');
  }

  test_redirection_notGenericTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E1<V> on A<V, int> {
  factory named() => throw 0;
}

extension E2 on A<num, int> {
  factory foo() = X.named;
}

typedef X = A<num, int>;
''');
  }

  test_redirection_properRename() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E1<V> on A<V, int> {
  factory named() => throw 0;
}

extension E2 on A<num, int> {
  factory foo() = X.named;
}

typedef X<T, U> = A<T, U>;
''');
  }

  test_redirection_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E1<V> on A<V, int> {
  factory () => throw 0;
}

extension E2 on A<num, int> {
  factory foo() = X;
//                ^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'new'.
}

typedef X<T> = A<T, int>;
''');
  }

  test_redirection_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E1<V> on A<V, int> {
  factory named() => throw 0;
}

extension E2 on A<num, int> {
  factory foo() = X<num>.named;
}

typedef X<T> = A<T, int>;
''');
  }

  test_tearOff() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X.named;
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');
  }

  test_tearOff_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  const A();
}

extension E<V> on A<V, int> {
  const factory named() = A;
}

typedef X<T> = A<T, int>;

const x = X.named;
//        ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
''');
  }

  test_tearOff_const_contextType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  const A();
}

extension E<V> on A<V, int> {
  const factory named() = A;
}

typedef X<T> = A<T, int>;

const A<num, int> Function() x = X.named;
//                               ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
''');
  }

  test_tearOff_contextType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

A<num, int> Function() f() => X.named;
//                            ^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
''');
  }

  test_tearOff_declaredByClass() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  factory named() => throw 0;
}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X.named;
}
''');
  }

  test_tearOff_member() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X.named.hashCode;
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');
  }

  test_tearOff_notGenericClass() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

typedef X<T> = A;

void f() {
  X.named;
//^^^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'named'.
}
''');
  }

  test_tearOff_notGenericTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X = A<num, int>;

void f() {
  X.named;
}
''');
  }

  test_tearOff_nullable() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>?;

void f() {
  X.named;
//  ^^^^^
// [diag.undefinedStaticMemberReadNotFound] The class 'A' doesn't have a static member or constructor named 'named'.
}
''');
  }

  test_tearOff_properRename() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T, U> = A<T, U>;

void f() {
  X.named;
}
''');
  }

  test_tearOff_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, int> {
  factory () => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X.new;
//^^^^^
// [diag.extensionConstructorTypeAliasNotInferred] Type arguments of the type alias 'X' can't be inferred, because an extension declares the constructor 'new'.
}
''');
  }

  test_tearOff_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}

extension E<V> on A<V, int> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

void f() {
  X<num>.named;
}
''');
  }
}
