// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/test_utilities/test_library_builder.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../generated/type_system_base.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ReplaceTopBottomTest);
  });
}

@reflectiveTest
class ReplaceTopBottomTest extends AbstractTypeSystemTest {
  test_contravariant_bottom() {
    // Not contravariant.
    _check(parseType('Never'), 'Never');

    _check(parseFunctionType('int Function(Never)'), 'int Function(Object?)');

    withTypeParameterScope('T extends Never', (scope) {
      _check(scope.parseType('int Function(T)'), 'int Function(Object?)');
    });
  }

  test_interfaceType_contravariant() {
    buildTestLibrary(classes: [ClassSpec('class Contra<in T>')]);

    _check(parseType('Contra<Never>'), 'Contra<Object?>');
    _check(parseType('Contra<Never?>'), 'Contra<Never?>');
    _check(parseType('Contra<Object?>'), 'Contra<Object?>');
    _check(parseType('Contra<dynamic>'), 'Contra<dynamic>');
    _check(parseType('Contra<Contra<Object?>>'), 'Contra<Contra<Never>>');
    _check(parseType('Contra<Contra<Never>>'), 'Contra<Contra<Never>>');
    _check(
      parseType('int Function(Contra<Object?>)'),
      'int Function(Contra<Never>)',
    );
    _check(
      parseType('int Function(Contra<Never>)'),
      'int Function(Contra<Never>)',
    );
  }

  test_interfaceType_invariant() {
    buildTestLibrary(classes: [ClassSpec('class Inv<inout T>')]);

    _check(parseType('Inv<Object?>'), 'Inv<Never>');
    _check(parseType('Inv<Never>'), 'Inv<Never>');
    _check(parseType('int Function(Inv<Never>)'), 'int Function(Inv<Never>)');
    _check(parseType('int Function(Inv<Object?>)'), 'int Function(Inv<Never>)');
  }

  test_interfaceType_multiParameter() {
    buildTestLibrary(classes: [ClassSpec('class P<in A, B>')]);

    _check(parseType('P<Object?, Object?>'), 'P<Object?, Never>');
    _check(parseType('P<Never, Object?>'), 'P<Object?, Never>');
  }

  test_notContravariant_covariant_top() {
    _check(parseType('Object?'), 'Never');
    _check(parseType('dynamic'), 'Never');
    _check(parseType('void'), 'Never');

    _check(parseType('List<Object?>'), 'List<Never>');
    _check(parseType('List<dynamic>'), 'List<Never>');
    _check(parseType('List<void>'), 'List<Never>');

    _check(parseType('FutureOr<Object?>'), 'Never');
    _check(parseType('FutureOr<dynamic>'), 'Never');
    _check(parseType('FutureOr<void>'), 'Never');
    _check(parseType('FutureOr<FutureOr<void>>'), 'Never');

    _check(
      parseType('int Function(int Function(Object?))'),
      'int Function(int Function(Never))',
    );

    _check(parseType('int'), 'int');
    _check(parseType('int?'), 'int?');

    _check(parseType('List<int>'), 'List<int>');
    _check(parseType('List<int?>'), 'List<int?>');
    _check(parseType('List<int>?'), 'List<int>?');
    _check(parseType('List<int?>?'), 'List<int?>?');
  }

  test_notContravariant_invariant() {
    // typedef F<T> = T Function(T);
    buildTestLibrary(
      typeAliases: [TypeAliasSpec('typedef F<inout T> = T Function(T)')],
    );

    _check(parseType('F<dynamic>'), 'Never Function(Never)');
  }

  test_recordType() {
    _check(parseType('(int,)'), '(int,)');
    _check(parseType('(dynamic, int)'), '(Never, int)');
    _check(parseType('({Object? f1, int f2})'), '({Never f1, int f2})');
    _check(parseType('(void,)?'), '(Never,)?');
    _check(parseType('(List<dynamic>,)'), '(List<Never>,)');

    // Contravariant.
    _check(parseType('void Function((Never,))'), 'Never Function((Object?,))');
    _check(parseType('int Function((dynamic,))'), 'int Function((dynamic,))');
  }

  void _check(TypeImpl type, String expectedStr) {
    var result = typeSystem.replaceTopAndBottom(type);
    expect('$result', expectedStr);
  }
}
