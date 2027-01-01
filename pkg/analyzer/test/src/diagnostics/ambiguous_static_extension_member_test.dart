// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AmbiguousStaticExtensionMemberTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class AmbiguousStaticExtensionMemberTest extends PubPackageResolutionTest {
  test_constructor_dotShorthandInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

C f() => .foo();
//        ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
''');
  }

  test_constructor_dotShorthandInvocation_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
}

extension E1 on C {
  const factory foo() = C;
//              ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  const factory foo() = C;
//              ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

C f() => const .foo();
//              ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
''');
  }

  test_constructor_dotShorthandTearOff() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

bool f(C c) => c == .foo;
//                   ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
''');
  }

  test_constructor_mixin() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin C {}

extension E1 on C {
  factory () => throw 0;
//^^^^^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory () => throw 0;
//^^^^^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C();
//^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'new' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructor_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo();
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructor_named_explicitConst() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  const C.foo();
//        ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructor_named_explicitNew() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  new C.foo();
//      ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructor_redirection() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C.other();
  factory C.redirected() = C.foo;
//                           ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}
''');
  }

  test_constructor_redirection_boundedTypeParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

class B<T extends Comparable<T>> extends A {}

class C implements Comparable<C> {
  int compareTo(C other) => 0;
}

extension E1 on B<C> {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on B<C>' is here.
}

extension E2 on B<C> {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on B<C>' is here.
}

extension E3 on A {
  factory redirected() = B.foo;
//                         ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on B<C>' and 'extension E2 on B<C>'.
}
''');
  }

  test_constructor_redirection_boundedTypeParameter_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

class B<T extends Comparable<T>> extends A {}

class C implements Comparable<C> {
  int compareTo(C other) => 0;
}

typedef X<T extends Comparable<T>> = B<T>;

extension E1 on B<C> {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on B<C>' is here.
}

extension E2 on B<C> {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on B<C>' is here.
}

extension E3 on A {
  factory redirected() = X.foo;
//                         ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on B<C>' and 'extension E2 on B<C>'.
}
''');
  }

  test_constructor_redirection_genericTypeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

class B<T extends Comparable<T>, U> extends A {}

class C implements Comparable<C> {
  int compareTo(C other) => 0;
}

typedef X<T extends Comparable<T>> = B<T, int>;

extension E1 on B<C, int> {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on B<C, int>' is here.
}

extension E2 on B<C, int> {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on B<C, int>' is here.
}

extension E3 on A {
  factory redirected() = X.foo;
//                         ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on B<C, int>' and 'extension E2 on B<C, int>'.
}
''');
  }

  test_constructor_tearOff() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2 on C {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on C<dynamic>' is here.
}

void f() {
  C.foo;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2 on C<dynamic>'.
}
''');
  }

  test_constructor_tearOff_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2 on C {
  factory foo() => throw 0;
//        ^^^
// [context 2] The declaration in 'extension E2 on C<dynamic>' is here.
}

void f() {
  C<int>.foo;
//       ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2 on C<dynamic>'.
}
''');
  }

  test_constructor_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory () => throw 0;
//^^^^^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory () => throw 0;
//^^^^^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C();
//^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'new' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructor_unnamed_unnamedExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension on C {
  factory () => throw 0;
//^^^^^^^
// [context 1] The declaration in 'extension on C' is here.
// [diag.unusedElement] The declaration 'new' isn't referenced.
}

extension on C {
  factory () => throw 0;
//^^^^^^^
// [context 2] The declaration in 'extension on C' is here.
// [diag.unusedElement] The declaration 'new' isn't referenced.
}

void f() {
  C();
//^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'new' is declared by more than one extension: 'extension on C' and 'extension on C'.
}
''');
  }

  test_constructor_unnamed_unnamedExtension_namedExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory () => throw 0;
//^^^^^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension on C {
  factory () => throw 0;
//^^^^^^^
// [context 2] The declaration in 'extension on C' is here.
// [diag.unusedElement] The declaration 'new' isn't referenced.
}

void f() {
  C();
//^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'new' is declared by more than one extension: 'extension E1 on C' and 'extension on C'.
}
''');
  }

  test_constructor_unnamedViaNew() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory () => throw 0;
//^^^^^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  factory () => throw 0;
//^^^^^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.new();
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'new' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndGetter() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo();
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndGetter_dotShorthandInvocation_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
}

extension E1 on C {
  const factory foo() = C;
//              ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

C f() => const .foo();
//              ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
''');
  }

  test_constructorAndGetter_explicitConst() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  const C.foo();
//        ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndGetter_explicitNew() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  new C.foo();
//      ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndGetter_redirection() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C.other();
  factory C.redirected() = C.foo;
//                           ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}
''');
  }

  test_constructorAndGetter_tearOff_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C<dynamic>' is here.
}

void f() {
  C<int>.foo;
//       ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2 on C<dynamic>'.
}
''');
  }

  test_constructorAndGetter_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C<dynamic>' is here.
}

void f() {
  C<int>.foo();
//       ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2 on C<dynamic>'.
}
''');
  }

  test_constructorAndMethod() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo();
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndMethod_dotShorthandInvocation_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
}

extension E1 on C {
  const factory foo() = C;
//              ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

C f() => const .foo();
//              ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
''');
  }

  test_constructorAndMethod_explicitConst() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  const C.foo();
//        ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndMethod_explicitNew() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  new C.foo();
//      ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndMethod_redirection() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C.other();
  factory C.redirected() = C.foo;
//                           ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}
''');
  }

  test_constructorAndMethod_tearOff_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C<dynamic>' is here.
}

void f() {
  C<int>.foo;
//       ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2 on C<dynamic>'.
}
''');
  }

  test_constructorAndMethod_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C<dynamic>' is here.
}

void f() {
  C<int>.foo();
//       ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2 on C<dynamic>'.
}
''');
  }

  test_constructorAndSetter() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo();
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndSetter_dotShorthandInvocation_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
}

extension E1 on C {
  const factory foo() = C;
//              ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

C f() => const .foo();
//              ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
''');
  }

  test_constructorAndSetter_explicitConst() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  const C.foo();
//        ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndSetter_explicitNew() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C._();
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  new C.foo();
//      ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_constructorAndSetter_redirection() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C.other();
  factory C.redirected() = C.foo;
//                           ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}
''');
  }

  test_constructorAndSetter_tearOff_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C<dynamic>' is here.
}

void f() {
  C<int>.foo;
//       ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2 on C<dynamic>'.
}
''');
  }

  test_constructorAndSetter_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E1 on C {
  factory foo() => throw 0;
//        ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C<dynamic>' is here.
}

void f() {
  C<int>.foo();
//       ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2 on C<dynamic>'.
}
''');
  }

  test_getter() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_getter_compoundAssignment_noSetter() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo += 1;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_getter_importPrefix() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageLibPath/a.dart'): r'''
class C {}

extension E1 on C {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}
''',
      testFile: r'''
import 'a.dart' as p;

void f() {
  p.C.foo;
//    ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''',
    });
  }

  test_getter_sameNames() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageLibPath/a.dart'): r'''
extension E on int {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E on int' is here.
}
''',
      getFile('$testPackageLibPath/b.dart'): r'''
extension E on int {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E on int' is here.
}
''',
      testFile: r'''
import 'a.dart' as a;
import 'b.dart' as b;

void f() {
  int.foo;
//    ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E on int' and 'extension E on int'.
}
''',
    });
  }

  test_getter_sameNames_differentExtendedTypes() async {
    await resolveFilesWithDiagnostics({
      getFile('$testPackageLibPath/a.dart'): r'''
class C<T> {}

extension E on C<int> {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E on C<int>' is here.
}
''',
      getFile('$testPackageLibPath/b.dart'): r'''
import 'a.dart';

extension E on C<String> {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E on C<String>' is here.
}
''',
      testFile: r'''
import 'a.dart';
import 'b.dart' as b;

void f() {
  C.foo;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E on C<int>' and 'extension E on C<String>'.
}
''',
    });
  }

  test_getter_threeExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

extension E3 on C {
  static int get foo => 0;
//               ^^^
// [context 3] The declaration in 'extension E3 on C' is here.
}

void f() {
  C.foo;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2][context 3] The name 'foo' is declared by more than one extension: 'extension E1 on C', 'extension E2 on C', and 'extension E3 on C'.
}
''');
  }

  test_getter_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

typedef X = C<int>;

extension E1 on C {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E1 on C<dynamic>' is here.
}

extension E2<T> on C<T> {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2<T> on C<T>' is here.
}

void f() {
  X.foo;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C<dynamic>' and 'extension E2<T> on C<T>'.
}
''');
  }

  test_getter_unnamedExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

extension E on C {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E on C<dynamic>' is here.
}

extension on C<int> {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension on C<int>' is here.
// [diag.unusedElement] The declaration 'foo' isn't referenced.
}

void f() {
  C.foo;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E on C<dynamic>' and 'extension on C<int>'.
}
''');
  }

  test_getterAndMethod() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_getterAndSetter_compoundAssignment() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static int get foo => 0;
//               ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
  static set foo(int _) {}
}

extension E2 on C {
  static int get foo => 0;
//               ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
  static set foo(int _) {}
}

void f() {
  C.foo += 1;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_method_dotShorthandInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static C foo() => throw 0;
//         ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static C foo() => throw 0;
//         ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

C f() => .foo();
//        ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
''');
  }

  test_method_invocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static void foo() {}
//            ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo();
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_method_invocation_instanceMethodInClass() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  void foo(int _) {}
}

extension E1 on C {
  static void foo() {}
//            ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo();
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_method_tearOff() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static void foo() {}
//            ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static void foo() {}
//            ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_setter() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static set foo(int _) {}
//           ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo = 0;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }

  test_setter_compoundAssignment() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {}

extension E1 on C {
  static int get foo => 0;
  static set foo(int _) {}
//           ^^^
// [context 1] The declaration in 'extension E1 on C' is here.
}

extension E2 on C {
  static set foo(int _) {}
//           ^^^
// [context 2] The declaration in 'extension E2 on C' is here.
}

void f() {
  C.foo += 1;
//  ^^^
// [diag.ambiguousStaticExtensionMember][context 1][context 2] The name 'foo' is declared by more than one extension: 'extension E1 on C' and 'extension E2 on C'.
}
''');
  }
}
