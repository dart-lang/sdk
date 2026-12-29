// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/types/shared_type.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/test_utilities/test_library_builder.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../generated/type_system_base.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(TypeParameterElementTest);
    defineReflectiveTests(TypeParameterTypeTest);
  });
}

@reflectiveTest
class TypeParameterElementTest extends AbstractTypeSystemTest {
  test_computeVarianceInType_dynamic() {
    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(T.computeVarianceInType(parseType('dynamic')), Variance.unrelated);
    });
  }

  test_computeVarianceInType_function() {
    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(
        T.computeVarianceInType(scope.parseType('T Function()')),
        Variance.covariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('void Function([T])')),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(
          scope.parseType('void Function([T]) Function()'),
        ),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(
          scope.parseType('void Function([void Function([T])])'),
        ),
        Variance.covariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('T Function([T])')),
        Variance.invariant,
      );
      expect(
        T.computeVarianceInType(
          scope.parseType('void Function<U extends T>()'),
        ),
        Variance.invariant,
      );
    });

    // Not the `T` for which we check.
    withTypeParameterScope('T', (scope1) {
      var T = scope1.typeParameter('T');
      scope1.withTypeParameterScope('T', (scope2) {
        expect(
          T.computeVarianceInType(scope2.parseType('void Function([T])')),
          Variance.unrelated,
        );
      });
    });
  }

  test_computeVarianceInType_interface() {
    buildTestLibrary(
      classes: [
        ClassSpec('class Covariant<out X>'),
        ClassSpec('class Contravariant<in X>'),
        ClassSpec('class Invariant<inout X>'),
        ClassSpec('class Pair<in X, in Y>'),
      ],
    );

    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(T.computeVarianceInType(parseType('int')), Variance.unrelated);
      expect(
        T.computeVarianceInType(scope.parseType('List<T>')),
        Variance.covariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('List<void Function([T])>')),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('Covariant<T>')),
        Variance.covariant,
      );
      expect(
        T.computeVarianceInType(
          scope.parseType('Covariant<void Function([T])>'),
        ),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('Contravariant<T>')),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(
          scope.parseType('Contravariant<void Function([T])>'),
        ),
        Variance.covariant,
      );
      expect(
        T.computeVarianceInType(
          scope.parseType('Contravariant<Contravariant<T>>'),
        ),
        Variance.covariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('Contravariant<T Function()>')),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('Contravariant<(T,)>')),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('Pair<int, T>')),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('Invariant<T>')),
        Variance.invariant,
      );
      expect(
        T.computeVarianceInType(
          scope.parseType('Invariant<void Function([T])>'),
        ),
        Variance.invariant,
      );
    });
  }

  test_computeVarianceInType_invalidType() {
    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(
        T.computeVarianceInType(parseType('InvalidType')),
        Variance.unrelated,
      );
    });
  }

  test_computeVarianceInType_never() {
    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(T.computeVarianceInType(parseType('Never')), Variance.unrelated);
    });
  }

  test_computeVarianceInType_record() {
    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(
        T.computeVarianceInType(scope.parseType('(T,)')),
        Variance.covariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('(void Function([T]),)')),
        Variance.contravariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('(T, void Function([T]))')),
        Variance.invariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('({T a})')),
        Variance.covariant,
      );
      expect(
        T.computeVarianceInType(scope.parseType('({void Function([T]) a})')),
        Variance.contravariant,
      );
    });
  }

  test_computeVarianceInType_typeParameter() {
    withTypeParameterScope('T', (scope1) {
      var T = scope1.typeParameter('T');
      scope1.withTypeParameterScope('U', (scope2) {
        expect(
          T.computeVarianceInType(scope2.parseType('U')),
          Variance.unrelated,
        );
      });
    });

    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(T.computeVarianceInType(scope.parseType('T')), Variance.covariant);
    });
  }

  test_computeVarianceInType_void() {
    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(T.computeVarianceInType(parseType('void')), Variance.unrelated);
    });
  }

  test_equal() {
    withTypeParameterScope('T', (scope1) {
      var T1 = scope1.typeParameter('T');
      scope1.withTypeParameterScope('T', (scope2) {
        var T2 = scope2.typeParameter('T');

        expect(T1 == T1, isTrue);
        expect(T2 == T2, isTrue);

        expect(T1 == T2, isFalse);
        expect(T2 == T1, isFalse);
      });
    });
  }

  test_occursInInvariantPosition_function() {
    buildTestLibrary(classes: [ClassSpec('class Invariant<inout X>')]);

    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(
        T.occursInInvariantPosition(scope.parseType('T Function()')),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('void Function([T])')),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('T Function([T])')),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('void Function<U>()')),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(
          scope.parseType('void Function<U extends num>()'),
        ),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(
          scope.parseType('void Function<U extends T>()'),
        ),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(
          scope.parseType('void Function<U extends List<T>>()'),
        ),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('Invariant<T> Function()')),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(
          scope.parseType('void Function([Invariant<T>])'),
        ),
        isTrue,
      );
    });

    // Not the `T` for which we check.
    withTypeParameterScope('T', (scope1) {
      var T = scope1.typeParameter('T');
      scope1.withTypeParameterScope('T', (scope2) {
        expect(
          T.occursInInvariantPosition(
            scope2.parseType('void Function<U extends T>()'),
          ),
          isFalse,
        );
      });
    });
  }

  test_occursInInvariantPosition_interface() {
    buildTestLibrary(
      classes: [
        ClassSpec('class Covariant<out X>'),
        ClassSpec('class Contravariant<in X>'),
        ClassSpec('class Invariant<inout X>'),
      ],
    );

    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(T.occursInInvariantPosition(parseType('int')), isFalse);
      expect(T.occursInInvariantPosition(scope.parseType('List<T>')), isFalse);
      expect(
        T.occursInInvariantPosition(scope.parseType('List<T Function([T])>')),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('Covariant<T>')),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('Contravariant<T>')),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('Invariant<int>')),
        isFalse,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('Invariant<T>')),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(
          scope.parseType('Invariant<void Function([T])>'),
        ),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('Invariant<T Function()>')),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('Invariant<(T,)>')),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('Invariant<List<T>>')),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('List<Invariant<T>>')),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(
          scope.parseType('Contravariant<Invariant<T>>'),
        ),
        isTrue,
      );
    });
  }

  test_occursInInvariantPosition_record() {
    buildTestLibrary(classes: [ClassSpec('class Invariant<inout X>')]);

    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(T.occursInInvariantPosition(scope.parseType('(T,)')), isFalse);
      expect(
        T.occursInInvariantPosition(scope.parseType('(T, void Function([T]))')),
        isFalse,
      );
      expect(T.occursInInvariantPosition(scope.parseType('({T a})')), isFalse);
      expect(
        T.occursInInvariantPosition(scope.parseType('(Invariant<T>,)')),
        isTrue,
      );
      expect(
        T.occursInInvariantPosition(scope.parseType('({Invariant<T> a})')),
        isTrue,
      );
    });
  }

  test_occursInInvariantPosition_record_mixedBeforeInvariant() {
    buildTestLibrary(classes: [ClassSpec('class Invariant<inout X>')]);
    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      // Mixed positions alone make the overall variance invariant.
      var mixed = scope.parseType('(T, void Function([T]), Invariant<int>)');
      expect(T.computeVarianceInType(mixed), Variance.invariant);
      expect(T.occursInInvariantPosition(mixed), isFalse);

      // Keep looking for an invariant occurrence after the mixed positions.
      var both = scope.parseType('(T, void Function([T]), Invariant<T>)');
      expect(T.computeVarianceInType(both), Variance.invariant);
      expect(T.occursInInvariantPosition(both), isTrue);
    });
  }

  test_occursInInvariantPosition_typeParameter() {
    withTypeParameterScope('T', (scope) {
      var T = scope.typeParameter('T');
      expect(T.occursInInvariantPosition(scope.parseType('T')), isFalse);
      expect(T.occursInInvariantPosition(parseType('dynamic')), isFalse);
      expect(T.occursInInvariantPosition(parseType('InvalidType')), isFalse);
      expect(T.occursInInvariantPosition(parseType('Never')), isFalse);
      expect(T.occursInInvariantPosition(parseType('void')), isFalse);
    });
  }
}

@reflectiveTest
class TypeParameterTypeTest extends AbstractTypeSystemTest {
  test_equal_differentElements() {
    withTypeParameterScope('T', (scope1) {
      var T1 = scope1.parseType('T');
      scope1.withTypeParameterScope('T', (scope2) {
        var T2 = scope2.parseType('T');
        _assertEqual(T1, T2, isFalse);
      });
    });
  }

  test_equal_sameElement() {
    withTypeParameterScope('T', (scope) {
      var T = scope.parseType('T');
      _assertEqual(T, T, isTrue);
      _assertEqual(T, scope.parseType('T?'), isFalse);
      _assertEqual(scope.parseType('T?'), T, isFalse);
      _assertEqual(scope.parseType('T?'), scope.parseType('T?'), isTrue);
    });
  }

  test_equal_sameElement_promotedBounds() {
    withTypeParameterScope('T', (scope) {
      var T = scope.parseType('T & int');
      _assertEqual(T, T, isTrue);
      _assertEqual(T, scope.parseType('T & double'), isFalse);
      _assertEqual(T, scope.parseType('T'), isFalse);
      _assertEqual(scope.parseType('T'), T, isFalse);
    });
  }

  void _assertEqual(DartType T1, DartType T2, matcher) {
    expect(T1 == T2, matcher);
  }
}
