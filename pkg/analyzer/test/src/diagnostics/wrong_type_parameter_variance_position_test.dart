// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(WrongTypeParameterVariancePositionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class WrongTypeParameterVariancePositionTest extends PubPackageResolutionTest {
  test_enum_in_field() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E<in T> {
  a;

  final T? f = null;
//         ^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'out' position.
}
''');
  }

  test_enum_out_method_covariant_invariantTypeArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
enum E<out T> {
  a;

  void m(covariant Inv<T> x) {}
//       ^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_enum_out_method_parameter() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E<out T> {
  a;

  void m(T x) {}
//       ^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }

  test_extensionType_in_covariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<in T>(T it) {}
//                  ^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'out' position.
''');
  }

  test_extensionType_in_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<in T>(T Function(T) it) {}
//                  ^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'inout' position.
''');
  }

  test_extensionType_in_member_unconstrained() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<in T>(void Function(T) it) {
  external T field;
  external final T finalField;
  T get getter => throw 0;
  T method() => throw 0;
  void genericMethod<U extends T>() {}
  T operator -() => throw 0;
}
''');
  }

  test_extensionType_inout() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<inout T>(T Function(T) it) {
  external T field;
  T method(T x) => x;
}
''');
  }

  test_extensionType_out_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
const a = 0;
extension type A<@a out T>(void Function(T) it) {}
//                      ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
''');
  }

  test_extensionType_out_contravariant_augmentation() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<out T>(void Function(T) it) {}
//                   ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
augment extension type A<out T> {}
''');
  }

  test_extensionType_out_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<out T>(T Function(T) it) {}
//                   ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
''');
  }

  test_extensionType_out_member_unconstrained() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<out T>(T it) {
  external T field;
  void method(T x) {}
  void genericMethod<U extends T>() {}
  set setter(T x) {}
  T operator +(T other) => other;
}
''');
  }

  test_field_out_inheritedCovariant() async {
    await resolveTestCodeWithDiagnostics(r'''
abstract class Base {
  set x(covariant Object? value);
}

class A<out T> implements Base {
  T x;
  A(this.x);
}
''');
  }

  test_field_out_inheritedCovariant_multipleVariables() async {
    await resolveTestCodeWithDiagnostics(r'''
abstract class Base {
  set x(covariant Object? value);
}

class A<out T> implements Base {
  T x, y;
//     ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
  A(this.x, this.y);
}
''');
  }

  test_field_out_lateFinal_covariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  covariant late final T x;
}
''');
  }

  test_field_out_lateFinal_multipleVariables() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  late final T? x = null, y;
//                        ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }

  test_field_out_lateFinal_withInitializer() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  late final T x = throw 0;
}
''');
  }

  test_field_out_lateFinal_withoutInitializer() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  late final T x;
//             ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }

  test_method_in_covariant_functionTypeBound() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T> {
  void m(covariant void Function<X extends T>() f) {}
//       ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_in_covariant_functionTypeParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<in T> {
  void m(covariant void Function(Inv<T>) f) {}
//       ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_in_covariant_functionTypeReturn() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<in T> {
  void m(covariant Inv<T> Function() f) {}
//       ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_in_covariant_invariantTypeArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<in T> {
  void m(covariant Inv<T> x) {}
//       ^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_in_covariant_mixedFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T> {
  void m(covariant T Function(T) f) {}
}
''');
  }

  test_method_in_covariant_nestedInvariantTypeArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<in T> {
  void m(covariant List<Inv<T>> x) {}
//       ^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_in_covariant_recordMixed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T> {
  void m(covariant (T, void Function(T)) x) {}
}
''');
  }

  test_method_in_covariant_recordNamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<in T> {
  void m(covariant ({Inv<T> a}) x) {}
//       ^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_in_covariant_recordPositional() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<in T> {
  void m(covariant (Inv<T>,) x) {}
//       ^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_in_record_parameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T> {
  void m((T, int) r) {}
}
''');
  }

  test_method_in_record_returnType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T> {
  (T, int) m() => throw 0;
//^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'out' position.
}
''');
  }

  test_method_inout_covariant_invariantTypeArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<inout T> {
  void m(covariant Inv<T> x) {}
}
''');
  }

  test_method_inout_record_parameterAndReturnType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<inout T> {
  (T, void Function(T)) m((T, void Function(T)) r) => r;
}
''');
  }

  test_method_out_covariant_extensionTypeInvariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type InvET<inout T>(T it) {}
class A<out T> {
  void m(covariant InvET<T> x) {}
//       ^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_out_covariant_functionTypeBound() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  void m(covariant void Function<X extends T>() f) {}
//       ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_out_covariant_functionTypeBoundUnrelated() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  void m(covariant void Function<X extends num>() f) {}
}
''');
  }

  test_method_out_covariant_inherited() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class Base<out T> {
  void m(covariant Object? x) {}
}
class Sub<out T> extends Base<T> {
  void m(Inv<T> x) {}
//       ^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_out_covariant_inherited_mixedFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<out T> {
  void m(covariant Object? x) {}
}
class Sub<out T> extends Base<T> {
  void m(T Function(T) x) {}
}
''');
  }

  test_method_out_covariant_invariantTypeArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<out T> {
  void m(covariant Inv<T> x) {}
//       ^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_out_covariant_invariantTypeArgumentUnrelated() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<out T, inout U> {
  void m(covariant Inv<int> x, covariant Inv<U> y) {}
}
''');
  }

  test_method_out_covariant_mixedFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  void m(covariant T Function(T) f) {}
}
''');
  }

  test_method_out_covariant_setter() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<out T> {
  set x(covariant Inv<T> value) {}
//      ^^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_out_extensionType_contravariant_returnType() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type Contravariant<in X>(Object? it) {}
class A<out T> {
  Contravariant<T> m() => throw 0;
//^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }

  test_method_out_namedRecord_parameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  void m(({T x}) r) {}
//       ^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }

  test_method_out_record_mixedVariance_returnType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  (T, void Function(T)) m() => throw 0;
//^^^^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_method_out_record_parameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T> {
  void m((T, int) r) {}
//       ^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }

  test_mixin_in_field() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin M<in T> {
  T? f;
//   ^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'out' position.
}
''');
  }

  test_mixin_out_method_covariant_invariantTypeArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
mixin M<out T> {
  void m(covariant Inv<T> x) {}
//       ^^^^^^^^^^^^^^^^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
}
''');
  }

  test_mixin_out_method_parameter() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin M<out T> {
  void m(T x) {}
//       ^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }

  test_primaryConstructor_enum_in_final() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E<in T>(final T? x) {
//                    ^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'out' position.
  a(null);
}
''');
  }

  test_primaryConstructor_in_covariantVar() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T>(covariant var T x);
//                            ^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'out' position.
''');
  }

  test_primaryConstructor_in_covariantVarContra() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T>(covariant var void Function(T) f);
''');
  }

  test_primaryConstructor_in_final() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T>(final T x);
//                    ^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'out' position.
''');
  }

  test_primaryConstructor_in_varContra() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<in T>(var void Function(T) f);
//                                 ^
// [diag.wrongTypeParameterVariancePosition] The 'in' type parameter 'T' can't be used in an 'out' position.
''');
  }

  test_primaryConstructor_in_varContra_inheritedCovariant() async {
    await resolveTestCodeWithDiagnostics(r'''
abstract class Base {
  set f(covariant Object? value);
}

class A<in T>(var void Function(T) f) implements Base;
''');
  }

  test_primaryConstructor_inout_var() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<inout T>(var T x);
''');
  }

  test_primaryConstructor_legacyCovariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T, out U>(var T x, final U y);
''');
  }

  test_primaryConstructor_out_covariantVar() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T>(covariant var T x);
''');
  }

  test_primaryConstructor_out_covariantVarContra() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T>(covariant var void Function(T) f);
//                                            ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
''');
  }

  test_primaryConstructor_out_final_explicitSetter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T>(final T x) {
  set x(Object? value) {}
}
''');
  }

  test_primaryConstructor_out_finalContra() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T>(final void Function(T) f);
//                                    ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
''');
  }

  test_primaryConstructor_out_finalInv() async {
    await resolveTestCodeWithDiagnostics(r'''
class Inv<inout T> {}
class A<out T>(final Inv<T> x);
//                          ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'inout' position.
''');
  }

  test_primaryConstructor_out_initializingFormal() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T>(this.x) {
  final void Function(T) x;
//                       ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }

  test_primaryConstructor_out_plain() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T>(T x);
''');
  }

  test_primaryConstructor_out_var() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T>(var T x);
//                   ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
''');
  }

  test_primaryConstructor_out_var_inheritedCovariant() async {
    await resolveTestCodeWithDiagnostics(r'''
abstract class Base {
  set x(covariant Object? value);
}

class A<out T>(var T x) implements Base;
''');
  }

  test_primaryConstructor_out_var_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<out T>({required var T x});
//                             ^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
''');
  }
}
