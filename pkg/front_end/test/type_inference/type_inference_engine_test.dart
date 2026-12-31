// Copyright (c) 2017, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:front_end/src/type_inference/type_inference_engine.dart';
import 'package:kernel/ast.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(IncludesTypeParametersCovariantlyTest);
  });
}

@reflectiveTest
class IncludesTypeParametersCovariantlyTest {
  final TypeParameter T = new TypeParameter('T');
  final TypeParameter U = new TypeParameter('U');
  final TypeParameter V = new TypeParameter('V');

  bool check(DartType type, List<TypeParameter> typeParameters) {
    return type.accept1(
      new IncludesTypeParametersNonCovariantly(typeParameters),
      Variance.contravariant,
    );
  }

  bool checkContravariant(DartType type, List<TypeParameter> typeParameters) {
    return check(
      new FunctionType(
        new DartTypeList(type),
        const VoidType(),
        Nullability.nonNullable,
      ),
      typeParameters,
    );
  }

  NamedType named(String name, DartType type) => new NamedType(name, type);

  void test_function_type() {
    expect(
      check(
        new FunctionType(
          new DartTypeList(tpt(T), tpt(U)),
          const VoidType(),
          Nullability.nonNullable,
        ),
        [T],
      ),
      isFalse,
    );
    expect(
      check(
        new FunctionType(
          new DartTypeList(tpt(T), tpt(U)),
          const VoidType(),
          Nullability.nonNullable,
        ),
        [U],
      ),
      isFalse,
    );
    expect(
      check(
        new FunctionType(
          new DartTypeList(tpt(T), tpt(U)),
          const VoidType(),
          Nullability.nonNullable,
        ),
        [],
      ),
      isFalse,
    );
    expect(
      check(
        new FunctionType(
          DartTypeList.empty,
          const VoidType(),
          Nullability.nonNullable,
          namedParameters: new NamedDartTypeList(
            named('a', tpt(T)),
            named('b', tpt(U)),
          ),
        ),
        [T],
      ),
      isFalse,
    );
    expect(
      check(
        new FunctionType(
          DartTypeList.empty,
          const VoidType(),
          Nullability.nonNullable,
          namedParameters: new NamedDartTypeList(
            named('a', tpt(T)),
            named('b', tpt(U)),
          ),
        ),
        [U],
      ),
      isFalse,
    );
    expect(
      check(
        new FunctionType(
          DartTypeList.empty,
          const VoidType(),
          Nullability.nonNullable,
          namedParameters: new NamedDartTypeList(
            named('a', tpt(T)),
            named('b', tpt(U)),
          ),
        ),
        [],
      ),
      isFalse,
    );
    expect(
      check(
        new FunctionType(DartTypeList.empty, tpt(T), Nullability.nonNullable),
        [T],
      ),
      isTrue,
    );
    expect(
      check(
        new FunctionType(DartTypeList.empty, tpt(T), Nullability.nonNullable),
        [U],
      ),
      isFalse,
    );
    expect(
      checkContravariant(
        new FunctionType(
          new DartTypeList(tpt(T), tpt(U)),
          const VoidType(),
          Nullability.nonNullable,
        ),
        [T],
      ),
      isTrue,
    );
    expect(
      checkContravariant(
        new FunctionType(
          new DartTypeList(tpt(T), tpt(U)),
          const VoidType(),
          Nullability.nonNullable,
        ),
        [U],
      ),
      isTrue,
    );
    expect(
      checkContravariant(
        new FunctionType(
          new DartTypeList(tpt(T), tpt(U)),
          const VoidType(),
          Nullability.nonNullable,
        ),
        [],
      ),
      isFalse,
    );
    expect(
      checkContravariant(
        new FunctionType(
          DartTypeList.empty,
          const VoidType(),
          Nullability.nonNullable,
          namedParameters: new NamedDartTypeList(
            named('a', tpt(T)),
            named('b', tpt(U)),
          ),
        ),
        [T],
      ),
      isTrue,
    );
    expect(
      checkContravariant(
        new FunctionType(
          DartTypeList.empty,
          const VoidType(),
          Nullability.nonNullable,
          namedParameters: new NamedDartTypeList(
            named('a', tpt(T)),
            named('b', tpt(U)),
          ),
        ),
        [U],
      ),
      isTrue,
    );
    expect(
      checkContravariant(
        new FunctionType(
          DartTypeList.empty,
          const VoidType(),
          Nullability.nonNullable,
          namedParameters: new NamedDartTypeList(
            named('a', tpt(T)),
            named('b', tpt(U)),
          ),
        ),
        [],
      ),
      isFalse,
    );
    expect(
      checkContravariant(
        new FunctionType(DartTypeList.empty, tpt(T), Nullability.nonNullable),
        [T],
      ),
      isFalse,
    );
    expect(
      checkContravariant(
        new FunctionType(DartTypeList.empty, tpt(T), Nullability.nonNullable),
        [U],
      ),
      isFalse,
    );
  }

  void test_interface_type() {
    Class cls = new Class(
      name: 'C',
      typeParameters: new TypeParameterList(T, U),
      fileUri: dummyUri,
    );
    expect(
      check(
        new InterfaceType(
          cls,
          Nullability.nonNullable,
          new DartTypeList(tpt(T), tpt(U)),
        ),
        [T],
      ),
      isTrue,
    );
    expect(
      check(
        new InterfaceType(
          cls,
          Nullability.nonNullable,
          new DartTypeList(tpt(T), tpt(U)),
        ),
        [U],
      ),
      isTrue,
    );
    expect(
      check(
        new InterfaceType(
          cls,
          Nullability.nonNullable,
          new DartTypeList(tpt(T), tpt(U)),
        ),
        [],
      ),
      isFalse,
    );
    expect(
      checkContravariant(
        new InterfaceType(
          cls,
          Nullability.nonNullable,
          new DartTypeList(tpt(T), tpt(U)),
        ),
        [T],
      ),
      isFalse,
    );
    expect(
      checkContravariant(
        new InterfaceType(
          cls,
          Nullability.nonNullable,
          new DartTypeList(tpt(T), tpt(U)),
        ),
        [U],
      ),
      isFalse,
    );
    expect(
      checkContravariant(
        new InterfaceType(
          cls,
          Nullability.nonNullable,
          new DartTypeList(tpt(T), tpt(U)),
        ),
        [],
      ),
      isFalse,
    );
  }

  void test_other_type() {
    expect(check(new DynamicType(), [T, U]), isFalse);
    expect(checkContravariant(new DynamicType(), [T, U]), isFalse);
  }

  void test_preserves_variance() {
    IncludesTypeParametersNonCovariantly visitor =
        new IncludesTypeParametersNonCovariantly([T]);
    for (DartType type in <DartType>[
      new FutureOrType(tpt(T), Nullability.nonNullable),
      new RecordType(
        new DartTypeList(tpt(T)),
        NamedDartTypeList.empty,
        Nullability.nonNullable,
      ),
      new RecordType(
        DartTypeList.empty,
        new NamedDartTypeList(named('item', tpt(T))),
        Nullability.nonNullable,
      ),
    ]) {
      expect(type.accept1(visitor, Variance.covariant), isFalse);
      expect(type.accept1(visitor, Variance.contravariant), isTrue);
    }
  }

  void test_reuse_after_true() {
    TypeParameter covariantParam = new TypeParameter('T');
    TypeParameter contravariantParam = new TypeParameter('U')
      ..variance = Variance.contravariant;
    DartType covariantType = new TypeParameterType(
      covariantParam,
      Nullability.nonNullable,
    );
    DartType contravariantType = new TypeParameterType(
      contravariantParam,
      Nullability.nonNullable,
    );
    DartType contravariantCallback = new FunctionType(
      new DartTypeList(covariantType),
      const VoidType(),
      Nullability.nonNullable,
    );

    Class contravariantClass = new Class(
      name: 'Contravariant',
      typeParameters: new TypeParameterList(
        new TypeParameter('X')..variance = Variance.contravariant,
      ),
      fileUri: dummyUri,
    );
    Class invariantClass = new Class(
      name: 'Invariant',
      typeParameters: new TypeParameterList(
        new TypeParameter('X')..variance = Variance.invariant,
      ),
      fileUri: dummyUri,
    );

    IncludesTypeParametersNonCovariantly visitor =
        new IncludesTypeParametersNonCovariantly([
          covariantParam,
          contravariantParam,
        ]);
    expect(covariantType.accept1(visitor, Variance.covariant), isFalse);
    expect(covariantType.accept1(visitor, Variance.contravariant), isTrue);

    expect(
      new FunctionType(
        new DartTypeList(contravariantType),
        const VoidType(),
        Nullability.nonNullable,
      ).accept1(visitor, Variance.contravariant),
      isTrue,
    );
    expect(covariantType.accept1(visitor, Variance.contravariant), isTrue);

    expect(
      new FunctionType(
        DartTypeList.empty,
        const VoidType(),
        Nullability.nonNullable,
        namedParameters: new NamedDartTypeList(
          named('item', contravariantType),
        ),
      ).accept1(visitor, Variance.contravariant),
      isTrue,
    );
    expect(covariantType.accept1(visitor, Variance.contravariant), isTrue);

    FunctionType bounded(DartType bound) => new FunctionType(
      DartTypeList.empty,
      const VoidType(),
      Nullability.nonNullable,
      typeParameters: new StructuralParameterList(
        new StructuralParameter('X', bound),
      ),
    );
    expect(bounded(covariantType).accept1(visitor, Variance.covariant), isTrue);
    expect(
      bounded(contravariantType).accept1(visitor, Variance.contravariant),
      isTrue,
    );
    expect(
      bounded(covariantType).accept1(visitor, Variance.contravariant),
      isTrue,
    );
    expect(
      contravariantCallback.accept1(visitor, Variance.contravariant),
      isFalse,
    );

    expect(
      new InterfaceType(
        contravariantClass,
        Nullability.nonNullable,
        new DartTypeList(contravariantType),
      ).accept1(visitor, Variance.contravariant),
      isTrue,
    );
    expect(covariantType.accept1(visitor, Variance.contravariant), isTrue);

    InterfaceType invariant(DartType argument) => new InterfaceType(
      invariantClass,
      Nullability.nonNullable,
      new DartTypeList(argument),
    );
    expect(
      invariant(covariantType).accept1(visitor, Variance.covariant),
      isTrue,
    );
    expect(
      invariant(contravariantType).accept1(visitor, Variance.contravariant),
      isTrue,
    );
    expect(
      invariant(covariantType).accept1(visitor, Variance.contravariant),
      isTrue,
    );
    expect(
      contravariantCallback.accept1(visitor, Variance.contravariant),
      isFalse,
    );
  }

  void test_type_parameter() {
    expect(check(tpt(T), [T, U]), isTrue);
    expect(check(tpt(U), [T, U]), isTrue);
    expect(check(tpt(V), [T, U]), isFalse);
    expect(checkContravariant(tpt(T), [T, U]), isFalse);
    expect(checkContravariant(tpt(U), [T, U]), isFalse);
    expect(checkContravariant(tpt(V), [T, U]), isFalse);

    // Type parameters with explicit variance do not need contravariant checks
    // if the variance position is greater or equal to the variance of the
    // parameter on the [Variance] lattice.
    expect(check(tpt(T, variance: Variance.covariant), [T, U]), isTrue);
    expect(check(tpt(T, variance: Variance.contravariant), [T, U]), isFalse);
    expect(check(tpt(T, variance: Variance.invariant), [T, U]), isFalse);
    expect(check(tpt(V, variance: Variance.covariant), [T, U]), isFalse);
    expect(check(tpt(V, variance: Variance.contravariant), [T, U]), isFalse);
    expect(check(tpt(V, variance: Variance.invariant), [T, U]), isFalse);
    expect(
      checkContravariant(tpt(T, variance: Variance.covariant), [T, U]),
      isFalse,
    );
    expect(
      checkContravariant(tpt(T, variance: Variance.contravariant), [T, U]),
      isTrue,
    );
    expect(
      checkContravariant(tpt(T, variance: Variance.invariant), [T, U]),
      isFalse,
    );
    expect(
      checkContravariant(tpt(V, variance: Variance.covariant), [T, U]),
      isFalse,
    );
    expect(
      checkContravariant(tpt(V, variance: Variance.contravariant), [T, U]),
      isFalse,
    );
    expect(
      checkContravariant(tpt(V, variance: Variance.invariant), [T, U]),
      isFalse,
    );
  }

  void test_typedef_type() {
    // typedef U F<T, U>(T x);
    var typedefNode = new Typedef(
      'F',
      new FunctionType(
        new DartTypeList(tpt(T)),
        tpt(U),
        Nullability.nonNullable,
      ),
      typeParameters: new TypeParameterList(T, U),
      fileUri: dummyUri,
    );
    expect(
      check(
        new TypedefType(
          typedefNode,
          Nullability.nonNullable,
          DartTypeList.dynamic2,
        ),
        [V],
      ),
      isFalse,
    );
    expect(
      check(
        new TypedefType(
          typedefNode,
          Nullability.nonNullable,
          new DartTypeList(tpt(V), const DynamicType()),
        ),
        [V],
      ),
      isFalse,
    );
    expect(
      check(
        new TypedefType(
          typedefNode,
          Nullability.nonNullable,
          new DartTypeList(const DynamicType(), tpt(V)),
        ),
        [V],
      ),
      isTrue,
    );
    expect(
      checkContravariant(
        new TypedefType(
          typedefNode,
          Nullability.nonNullable,
          DartTypeList.dynamic2,
        ),
        [V],
      ),
      isFalse,
    );
    expect(
      checkContravariant(
        new TypedefType(
          typedefNode,
          Nullability.nonNullable,
          new DartTypeList(tpt(V), const DynamicType()),
        ),
        [V],
      ),
      isTrue,
    );
    expect(
      checkContravariant(
        new TypedefType(
          typedefNode,
          Nullability.nonNullable,
          new DartTypeList(const DynamicType(), tpt(V)),
        ),
        [V],
      ),
      isFalse,
    );
  }

  TypeParameterType tpt(TypeParameter param, {Variance? variance = null}) {
    return new TypeParameterType(param, Nullability.nonNullable)
      ..parameter.variance = variance;
  }
}
