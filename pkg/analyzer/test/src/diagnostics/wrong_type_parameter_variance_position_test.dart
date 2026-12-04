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
}
