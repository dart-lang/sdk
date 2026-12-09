// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(
      WrongExplicitTypeParameterVarianceInSuperinterfaceTest,
    );
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class WrongExplicitTypeParameterVarianceInSuperinterfaceTest
    extends PubPackageResolutionTest {
  test_class_in_extends_covariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<out T> {}
class A<in T> extends Base<T> {}
//         ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'in' type parameter and can't be used in an 'out' position in 'Base<T>'.
''');
  }

  test_class_out_extends_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<in T> {}
class A<out T> extends Base<T> {}
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''');
  }

  test_class_out_extends_contravariant_partAugmentation() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
class Base<in T> {}
class A<out T> extends Base<T> {}
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''',
      b: r'''
part of 'a.dart';
augment class A<out T> {}
''',
    });
  }

  test_class_out_implements_contravariant_partAugmentation() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
class Base<in T> {}
class A<out T> {}
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''',
      b: r'''
part of 'a.dart';
augment class A<out T> implements Base<T> {}
''',
    });
  }

  test_class_out_implements_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<inout T> {}
class A<out T> implements Base<T> {}
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'inout' position in 'Base<T>'.
''');
  }

  test_class_out_with_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin M<in T> {}
class A<out T> with M<T> {}
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'M<T>'.
''');
  }

  test_classTypeAlias_in_extends_covariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<out T> {}
mixin M {}
class A<in T> = Base<T> with M;
//         ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'in' type parameter and can't be used in an 'out' position in 'Base<T>'.
''');
  }

  test_classTypeAlias_out_extends_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<in T> {}
mixin M {}
class A<out T> = Base<T> with M;
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''');
  }

  test_classTypeAlias_out_implements_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<in T> {}
mixin M {}
class A<out T> = Object with M implements Base<T>;
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''');
  }

  test_classTypeAlias_out_with_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin M<in T> {}
class A<out T> = Object with M<T>;
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'M<T>'.
''');
  }

  test_enum_in_implements_covariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<out T> {}
enum E<in T> implements Base<T> { v }
//        ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'in' type parameter and can't be used in an 'out' position in 'Base<T>'.
''');
  }

  test_enum_out_implements_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<in T> {}
enum E<out T> implements Base<T> { v }
//         ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''');
  }

  test_enum_out_implements_contravariant_partAugmentation() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
class Base<in T> {}
enum E<out T> implements Base<T> { v }
//         ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''',
      b: r'''
part of 'a.dart';
augment enum E<out T> {}
''',
    });
  }

  test_enum_out_with_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
mixin M<in T> {}
enum E<out T> with M<T> { v }
//         ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'M<T>'.
''');
  }

  test_extensionType_in_implements_covariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type Base<out T>(Object? it) {}
extension type A<in T>(Object? it) implements Base<T> {}
//                  ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'in' type parameter and can't be used in an 'out' position in 'Base<T>'.
''');
  }

  test_extensionType_in_implements_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type Base<inout T>(Object? it) {}
extension type A<in T>(Object? it) implements Base<T> {}
//                  ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'in' type parameter and can't be used in an 'inout' position in 'Base<T>'.
''');
  }

  test_extensionType_out_implements_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type Base<in T>(Object? it) {}
extension type A<out T>(Object? it) implements Base<T> {}
//                   ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''');
  }

  test_extensionType_out_implements_contravariant_partAugmentation() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
extension type Base<in T>(Object? it) {}
extension type A<out T>(Object? it) implements Base<T> {}
//                   ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''',
      b: r'''
part of 'a.dart';
augment extension type A<out T> {}
''',
    });
  }

  test_extensionType_out_implements_invariant() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type Base<inout T>(Object? it) {}
extension type A<out T>(Object? it) implements Base<T> {}
//                   ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'inout' position in 'Base<T>'.
''');
  }

  test_mixin_in_implements_covariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<out T> {}
mixin M<in T> implements Base<T> {}
//         ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'in' type parameter and can't be used in an 'out' position in 'Base<T>'.
''');
  }

  test_mixin_out_implements_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<in T> {}
mixin M<out T> implements Base<T> {}
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''');
  }

  test_mixin_out_on_contravariant() async {
    await resolveTestCodeWithDiagnostics(r'''
class Base<in T> {}
mixin M<out T> on Base<T> {}
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''');
  }

  test_mixin_out_on_contravariant_partAugmentation() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
class Base<in T> {}
mixin M<out T> on Base<T> {}
//          ^
// [diag.wrongExplicitTypeParameterVarianceInSuperinterface] 'T' is an 'out' type parameter and can't be used in an 'in' position in 'Base<T>'.
''',
      b: r'''
part of 'a.dart';
augment mixin M<out T> {}
''',
    });
  }
}
