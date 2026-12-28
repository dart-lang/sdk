// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CouldNotInferTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

// TODO(scheglov): Add tests with non-function typedefs.
// https://github.com/dart-lang/sdk/issues/44078)
@reflectiveTest
class CouldNotInferTest extends PubPackageResolutionTest {
  test_constructors_inferenceFBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<T> {}

class P<T extends C<T>, U extends C<U>> {
  T t;
  U u;
  P(this.t, this.u);
  P._();
//^^^
// [diag.notInitializedNonNullableInstanceFieldConstructor] Non-nullable instance field 't' must be initialized.
// [diag.notInitializedNonNullableInstanceFieldConstructor] Non-nullable instance field 'u' must be initialized.
  P<U, T> get reversed => new P(u, t);
}

main() {
  P._();
//^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'C<Object?>' for 'T' which doesn't work:\n  Type parameter 'T' is declared to extend 'C<T>' producing 'C<C<Object?>>'.\n\nConsider passing explicit type argument(s) to the generic.
// [diag.couldNotInfer] Couldn't infer type parameter 'U'.\n\nTried to infer 'C<Object?>' for 'U' which doesn't work:\n  Type parameter 'U' is declared to extend 'C<U>' producing 'C<C<Object?>>'.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_constructors_inferFromArguments_argumentNotAssignable() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

typedef F<T> = T Function();

class C<T extends A> {
  C(F<T> f);
}

class NotA {}
NotA myF() => null;
//            ^^^^
// [diag.returnOfInvalidTypeFromFunction] A value of type 'Null' can't be returned from the function 'myF' because it has a return type of 'NotA'.

main() {
  var x = C(myF);
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'x' isn't used.
//          ^^^
// [diag.argumentTypeNotAssignable] The argument type 'NotA Function()' can't be assigned to the parameter type 'F<A>'.
}
''');
  }

  test_downwardInference_fixes_noUpwardsErrors() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'dart:math';
// T max<T extends num>(T x, T y);
main() {
  num x;
  dynamic y;

  num a = max(x, y);
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
//            ^
// [diag.notAssignedPotentiallyNonNullableLocalVariable] The non-nullable local variable 'x' must be assigned before it can be used.
  Object b = max(x, y);
//       ^
// [diag.unusedLocalVariable] The value of the local variable 'b' isn't used.
//               ^
// [diag.notAssignedPotentiallyNonNullableLocalVariable] The non-nullable local variable 'x' must be assigned before it can be used.
  dynamic c = max(x, y);
//        ^
// [diag.unusedLocalVariable] The value of the local variable 'c' isn't used.
//                ^
// [diag.notAssignedPotentiallyNonNullableLocalVariable] The non-nullable local variable 'x' must be assigned before it can be used.
  var d = max(x, y);
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'd' isn't used.
//            ^
// [diag.notAssignedPotentiallyNonNullableLocalVariable] The non-nullable local variable 'x' must be assigned before it can be used.
}
''');
  }

  test_function() async {
    await resolveTestCodeWithDiagnostics(r'''
T f<T>(T t) => null;
//             ^^^^
// [diag.returnOfInvalidTypeFromFunction] A value of type 'Null' can't be returned from the function 'f' because it has a return type of 'T'.
main() { f(<S>(S s) => s); }
''');
  }

  test_function_argument_invalidType() async {
    await resolveTestCodeWithDiagnostics(r'''
void foo<T extends num>(T t) {}

void f(X x) {
//     ^
// [diag.undefinedClass] Undefined class 'X'.
  foo(x);
}
''');
  }

  test_functionInvocation_bound() async {
    await resolveTestCodeWithDiagnostics(r'''
void f<T extends num, S extends List<T>>(S s) {}

void g() {
  f(<String>[]);
//^
// [diag.couldNotInfer] Couldn't infer type parameter 'S'.\n\nTried to infer 'List<String>' for 'S' which doesn't work:\n  Type parameter 'S' is declared to extend 'List<T>' producing 'List<num>'.\nThe type 'List<String>' was inferred from:\n  Parameter 's' declared as     'S'\n                but argument is 'List<String>'.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_functionInvocationResult_bound() async {
    await resolveTestCodeWithDiagnostics(r'''
void Function<T extends num, S extends List<T>>(S) f() =>
    <T extends num, S extends List<T>>(S s) {};

void g() {
  f()(<String>[]);
//^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'S'.\n\nTried to infer 'List<String>' for 'S' which doesn't work:\n  Type parameter 'S' is declared to extend 'List<T>' producing 'List<num>'.\nThe type 'List<String>' was inferred from:\n  Parameter '' declared as     'S'\n               but argument is 'List<String>'.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_functionInvocationResult_instantiation_bound() async {
    await resolveTestCodeWithDiagnostics(r'''
void Function<T extends num, S extends List<T>>(S) g() =>
    <T extends num, S extends List<T>>(S s) {};

void h(void Function(List<String>) callback) {}

void f() {
  h(g());
//  ^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'S'.\n\nTried to infer 'List<String>' for 'S' which doesn't work:\n  Type parameter 'S' is declared to extend 'List<T>' producing 'List<num>'.\nThe type 'List<String>' was inferred from:\n  Function type declared as 'void Function<T extends num, S extends List<T>>(S)'\n                used where  'void Function(List<String>)' is required.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_functionType() async {
    await resolveTestCodeWithDiagnostics(r'''
void f<X>() {}

main() {
  [f];
}
''');
  }

  test_functionType_allSameSubtype() async {
    await resolveTestCodeWithDiagnostics(r'''
external T f<T extends num>(T a, T b);
void g(int Function(int a, int b) cb) {}
void main() {
  g(f);
}
''');
  }

  test_functionType_beforeGenericMetadata() async {
    newFile('$testPackageLibPath/a.dart', '''
void f<X>() {}
''');
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: generic-metadata
import 'a.dart';
main() {
  [f];
//^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'E'. Inferred candidate type void Function<X>() has type parameters [X], but a function with type parameters cannot be used as a type argument.
}
''');
  }

  test_functionType_instantiatedToBounds() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<X extends A<X>> {}

void foo<X extends Y, Y extends A<X>>() {}

void f() {
  foo();
//^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'Y'.\n'A<Object?>' doesn't conform to the bound 'A<A<Object?>>', instantiated from 'A<X>' using type arguments [A<Object?>, A<Object?>].
}
''');
  }

  test_functionType_parameterIsBound_returnIsBound() async {
    await resolveTestCodeWithDiagnostics(r'''
external T f<T extends num>(T a, T b);
void g(num Function(num a, num b) cb) {}
void main() {
  g(f);
}
''');
  }

  test_functionType_parameterIsObject_returnIsBound() async {
    await resolveTestCodeWithDiagnostics(r'''
external T f<T extends num>(T a, T b);
void g(num Function(Object a, Object b) cb) {}
void main() {
  g(f);
//  ^
// [diag.argumentTypeNotAssignable] The argument type 'num Function(num, num)' can't be assigned to the parameter type 'num Function(Object, Object)'.
}
''');
  }

  test_functionType_parameterIsObject_returnIsBound_prefixedFunction() async {
    newFile('$testPackageLibPath/a.dart', '''
external T f<T extends num>(T a, T b);
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as a;
void g(num Function(Object a, Object b) cb) {}
void main() {
  g(a.f);
//  ^^^
// [diag.argumentTypeNotAssignable] The argument type 'num Function(num, num)' can't be assigned to the parameter type 'num Function(Object, Object)'.
}
''');
  }

  test_functionType_parameterIsObject_returnIsSubtype() async {
    await resolveTestCodeWithDiagnostics(r'''
external T f<T extends num>(T a, T b);
void g(int Function(Object a, Object b) cb) {}
void main() {
  g(f);
//  ^
// [diag.argumentTypeNotAssignable] The argument type 'num Function(num, num)' can't be assigned to the parameter type 'int Function(Object, Object)'.
}
''');
  }

  test_functionType_parameterIsObject_returnIsSubtype_tearOff() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  T m<T extends num>(T x, T y) {
    throw 'error';
  }
}
void g(int Function(Object a, Object b) cb) {}
void main() {
  g(C().m);
//  ^^^^^
// [diag.argumentTypeNotAssignable] The argument type 'num Function(num, num)' can't be assigned to the parameter type 'int Function(Object, Object)'.
}
''');
  }

  test_functionType_parameterIsSubtype_returnIsBound() async {
    await resolveTestCodeWithDiagnostics(r'''
external T f<T extends num>(T a, T b);
void g(num Function(int a, int b) cb) {}
void main() {
  g(f);
}
''');
  }

  test_functionType_parameterIsSubtype_returnIsObject() async {
    await resolveTestCodeWithDiagnostics(r'''
external T f<T extends num>(T a, T b);
void g(Object Function(int a, int b) cb) {}
void main() {
  g(f);
}
''');
  }

  test_functionType_parametersAreSubtypes_returnIsBound() async {
    await resolveTestCodeWithDiagnostics(r'''
external T f<T extends num>(T a, T b);
void g(num Function(int a, double b) cb) {}
void main() {
  g(f);
}
''');
  }

  test_functionType_parametersAreSubtypes_returnIsOne() async {
    await resolveTestCodeWithDiagnostics(r'''
external T f<T extends num>(T a, T b);
void g(int Function(int a, double b) cb) {}
void main() {
  g(f);
//  ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'num' for 'T' which doesn't work:\n  Function type declared as 'T Function<T extends num>(T, T)'\n                used where  'int Function(int, double)' is required.\n\nConsider passing explicit type argument(s) to the generic.
// [diag.argumentTypeNotAssignable] The argument type 'num Function(num, num)' can't be assigned to the parameter type 'int Function(int, double)'.
}
''');
  }

  test_genericMethods_correctlyRecognizeGenericUpperBound() async {
    // Regression test for https://github.com/dart-lang/sdk/issues/25740.
    await resolveTestCodeWithDiagnostics(r'''
class Foo<T extends Pattern> {
  U method<U extends T>(U u) => u;
}
main() {
  new Foo<String>().method(42);
//                         ^^
// [diag.argumentTypeNotAssignable] The argument type 'int' can't be assigned to the parameter type 'String'.
}
''');
  }

  test_instanceCreation_viaTypeAlias_notWellBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<X> {
  C();
  factory C.foo() => C();
  factory C.bar() = C;
}
typedef G<X> = X Function(X);
typedef A<X extends G<C<X>>> = C<X>;

void f() {
  A(); // Error.
//^
// [diag.couldNotInfer] Couldn't infer type parameter 'X'.\n\nTried to infer 'C<Object?> Function(C<Never>)' for 'X' which doesn't work:\n  Type parameter 'X' is declared to extend 'C<X> Function(C<X>)' producing 'C<C<Object?> Function(C<Never>)> Function(C<C<Object?> Function(C<Never>)>)'.\n\nConsider passing explicit type argument(s) to the generic.
  A.foo(); // Error.
//^^^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'X'.\n\nTried to infer 'C<Object?> Function(C<Never>)' for 'X' which doesn't work:\n  Type parameter 'X' is declared to extend 'C<X> Function(C<X>)' producing 'C<C<Object?> Function(C<Never>)> Function(C<C<Object?> Function(C<Never>)>)'.\n\nConsider passing explicit type argument(s) to the generic.
  A.bar(); // Error.
//^^^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'X'.\n\nTried to infer 'C<Object?> Function(C<Never>)' for 'X' which doesn't work:\n  Type parameter 'X' is declared to extend 'C<X> Function(C<X>)' producing 'C<C<Object?> Function(C<Never>)> Function(C<C<Object?> Function(C<Never>)>)'.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_method() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  T f<T>(T t) => null;
//               ^^^^
// [diag.returnOfInvalidTypeFromMethod] A value of type 'Null' can't be returned from the method 'f' because it has a return type of 'T'.
}
main() { new C().f(<S>(S s) => s); }
''');
  }

  test_onDeclaration_constructorInvocation_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E<T> on A<T Function(T)> {
  factory named() => throw 0;
}

void f() {
  A<int Function(num)>.named();
//^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'num' for 'T' which doesn't work:\n  Return type declared as 'A<T Function(T)>'\n              used where  'A<int Function(num)>' is required.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_onDeclaration_constructorTearOff_withTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E<T> on A<T Function(T)> {
  factory named() => throw 0;
}

void f() {
  A<int Function(num)>.named;
//^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'num' for 'T' which doesn't work:\n  Return type declared as 'A<T Function(T)>'\n              used where  'A<int Function(num)>' is required.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_promotedTypeParameter_class() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {
  A(T t);
}

void f<S>(S s) {
  if (s is num) {
    A(s);
//  ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n'S' doesn't conform to the bound 'num', instantiated from 'num' using type arguments [S].
  }
}
''');
  }

  test_promotedTypeParameter_class_conforms() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {
  A(T t);
}

void f<S extends num>(S s) {
  if (s is int) {
    A(s);
  }
}
''');
  }

  test_promotedTypeParameter_class_nullCheck() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends Object> {
  A(T t);
}

void f<S>(S s) {
  if (s != null) {
    A(s);
//  ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n'S' doesn't conform to the bound 'Object', instantiated from 'Object' using type arguments [S].
  }
}
''');
  }

  test_promotedTypeParameter_extensionType() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<T extends num>(T it) {}

void f<S>(S s) {
  if (s is num) {
    A(s);
//  ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n'S' doesn't conform to the bound 'num', instantiated from 'num' using type arguments [S].
  }
}
''');
  }

  test_promotedTypeParameter_function() async {
    await resolveTestCodeWithDiagnostics(r'''
void g<T extends num>(T t) {}

void f<S>(S s) {
  if (s is num) {
    g(s);
//  ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n'S' doesn't conform to the bound 'num', instantiated from 'num' using type arguments [S].
  }
}
''');
  }

  test_promotedTypeParameter_method() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  void g<T extends num>(T t) {}
}

void f<S>(A a, S s) {
  if (s is num) {
    a.g(s);
//    ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n'S' doesn't conform to the bound 'num', instantiated from 'num' using type arguments [S].
  }
}
''');
  }

  test_promotedTypeParameter_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A(T t);
}

typedef X<T extends num> = A<T>;

void f<S>(S s) {
  if (s is num) {
    X(s);
//  ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n'S' doesn't conform to the bound 'num', instantiated from 'num' using type arguments [S].
  }
}
''');
  }

  test_redirectingFactory_class() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
  factory A.named() = B;
//                    ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'B<Object?>' for 'T' which doesn't work:\n  Type parameter 'T' is declared to extend 'B<T>' producing 'B<B<Object?>>'.\n\nConsider passing explicit type argument(s) to the generic.
}

class B<T extends B<T>> extends A {}
''');
  }

  test_redirectingFactory_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
  factory A.named() = X;
//                    ^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'B<Object?>' for 'T' which doesn't work:\n  Type parameter 'T' is declared to extend 'B<T>' producing 'B<B<Object?>>'.\n\nConsider passing explicit type argument(s) to the generic.
}

class B<T> extends A {}

typedef X<T extends B<T>> = B<T>;
''');
  }

  test_redirection_extensionName() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E1<T> on A<T Function(T)> {
  factory named() => throw 0;
}

extension E2 on A<int Function(String)> {
  factory redirected() = E1.named;
//                       ^^^^^^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'String' for 'T' which doesn't work:\n  Return type declared as 'A<T Function(T)>'\n              used where  'A<int Function(String)>' is required.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_redirection_onDeclaration() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E1<T> on A<T Function(T)> {
  factory named() => throw 0;
}

extension E2 on A<int Function(String)> {
  factory redirected() = A.named;
//                       ^^^^^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'String' for 'T' which doesn't work:\n  Return type declared as 'A<T Function(T)>'\n              used where  'A<int Function(String)>' is required.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_redirection_onDeclaration_notGenericExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

class B<T extends Comparable<T>> extends A {}

class C implements Comparable<C> {
  int compareTo(C other) => 0;
}

extension E1 on B<C> {
  factory named() => throw 0;
}

extension E2 on A {
  factory redirected() = B.named;
}
''');
  }

  test_redirection_onDeclaration_notGenericExtension_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}

class B<T extends Comparable<T>> extends A {}

class C implements Comparable<C> {
  int compareTo(C other) => 0;
}

typedef X<T extends Comparable<T>> = B<T>;

extension E1 on B<C> {
  factory named() => throw 0;
}

extension E2 on A {
  factory redirected() = X.named;
}
''');
  }

  test_redirection_onDeclaration_withFormalParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

extension E1<T> on A<T Function(T)> {
  factory named(T t) => throw 0;
}

extension E2 on A<int Function(String)> {
  factory redirected(int a) = A.named;
//                            ^^^^^^^
// [diag.couldNotInfer] Couldn't infer type parameter 'T'.\n\nTried to infer 'String' for 'T' which doesn't work:\n  Return type declared as 'A<T Function(T)>'\n              used where  'A<int Function(String)>' is required.\n\nConsider passing explicit type argument(s) to the generic.
}
''');
  }

  test_topLevel() async {
    await resolveTestCodeWithDiagnostics(r'''
class C<P extends num> {
  factory C(Iterable<P> p) => C._();
  C._();
}

var c = C([]);
//        ^^
// [diag.argumentTypeNotAssignable] The argument type 'List<dynamic>' can't be assigned to the parameter type 'Iterable<num>'.
''');
  }
}
