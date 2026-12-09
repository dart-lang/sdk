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

  test_method_inout_record_parameterAndReturnType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<inout T> {
  (T, void Function(T)) m((T, void Function(T)) r) => r;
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

  test_mixin_out_method_parameter() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin M<out T> {
  void m(T x) {}
//       ^^^
// [diag.wrongTypeParameterVariancePosition] The 'out' type parameter 'T' can't be used in an 'in' position.
}
''');
  }
}
