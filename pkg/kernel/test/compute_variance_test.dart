// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:kernel/ast.dart';
import 'package:kernel/src/bounds_checks.dart';
import 'package:test/test.dart';

void main() {
  const nonNullable = Nullability.nonNullable;
  final t = new TypeParameter('T');
  final type = new TypeParameterType(t, nonNullable);

  test('reuse cached subtrees only for the requested parameter', () {
    final u = new TypeParameter('U');
    final callback = new FunctionType(
      new DartTypeList(type),
      const VoidType(),
      nonNullable,
    );
    final cache = <TypeParameter, Map<DartType, VarianceCalculationValue>>{
      t: {callback: VarianceCalculationValue.calculatedContravariant},
    };
    expect(
      computeVariance(t, callback, computedVariances: cache),
      Variance.contravariant,
    );
    final outer = new FutureOrType(callback, nonNullable);
    expect(
      computeVariance(t, outer, computedVariances: cache),
      Variance.contravariant,
    );
    // A cache hit must not visit the callback's children.
    expect(cache[t]!.containsKey(type), isFalse);
    expect(
      computeVariance(u, outer, computedVariances: cache),
      Variance.unrelated,
    );
    expect(cache[u]![type], VarianceCalculationValue.calculatedUnrelated);
  });

  test('combine class and extension type argument variances', () {
    final cls = new Class(
      name: 'C',
      typeParameters: new TypeParameterList(
        new TypeParameter('X')..variance = Variance.contravariant,
        new TypeParameter('Y'),
      ),
      fileUri: dummyUri,
    );
    final ext = new ExtensionTypeDeclaration(
      name: 'E',
      typeParameters: new TypeParameterList(
        new TypeParameter('X')..variance = Variance.contravariant,
      ),
      fileUri: dummyUri,
    );
    final inner = new InterfaceType(
      cls,
      nonNullable,
      new DartTypeList(type, const VoidType()),
    );
    final both = new InterfaceType(
      cls,
      nonNullable,
      new DartTypeList(type, type),
    );
    expect(computeVariance(t, both), Variance.invariant);
    final outer = new ExtensionType(ext, nonNullable, new DartTypeList(inner));
    expect(computeVariance(t, inner), Variance.contravariant);
    expect(computeVariance(t, outer), Variance.covariant);
  });

  test('combine function results, bounds and named parameters', () {
    final u = new TypeParameter('U');
    final v = new TypeParameter('V');
    final function = new FunctionType(
      DartTypeList.empty,
      type,
      nonNullable,
      typeParameters: new StructuralParameterList(
        new StructuralParameter('X', new TypeParameterType(u, nonNullable)),
      ),
      namedParameters: new NamedDartTypeList(
        new NamedType('value', new TypeParameterType(v, nonNullable)),
      ),
    );
    expect(computeVariance(t, function), Variance.covariant);
    expect(computeVariance(u, function), Variance.invariant);
    expect(computeVariance(v, function), Variance.contravariant);
  });

  test('combine positional and named record fields', () {
    final callback = new FunctionType(
      new DartTypeList(type),
      const VoidType(),
      nonNullable,
    );
    final record = new RecordType(
      new DartTypeList(type),
      new NamedDartTypeList(new NamedType('callback', callback)),
      nonNullable,
    );
    expect(computeVariance(t, record), Variance.invariant);
  });

  test('evaluate the alias body relative to its own parameter', () {
    final x = new TypeParameter('X');
    final body = new FunctionType(
      new DartTypeList(new TypeParameterType(x, nonNullable)),
      const VoidType(),
      nonNullable,
    );
    final alias = new Typedef(
      'F',
      body,
      typeParameters: new TypeParameterList(x, new TypeParameter('Y')),
      fileUri: dummyUri,
    );
    final applied = new TypedefType(
      alias,
      nonNullable,
      new DartTypeList(type, const VoidType()),
    );
    final cache = <TypeParameter, Map<DartType, VarianceCalculationValue>>{};
    expect(
      computeVariance(t, applied, computedVariances: cache),
      Variance.contravariant,
    );
    expect(cache[x]![body], VarianceCalculationValue.calculatedContravariant);
    expect(cache[t]![type], VarianceCalculationValue.calculatedCovariant);
  });

  test('detect a recursive typedef through the shared cache', () {
    final x = new TypeParameter('X');
    final alias = new Typedef(
      'F',
      null,
      typeParameters: new TypeParameterList(x),
      fileUri: dummyUri,
    );
    alias.type = new TypedefType(
      alias,
      nonNullable,
      new DartTypeList(new TypeParameterType(x, nonNullable)),
    );
    final applied = new TypedefType(alias, nonNullable, new DartTypeList(type));
    expect(() => computeVariance(t, applied), throwsStateError);
  });

  test('detect mutually recursive typedefs across visitors', () {
    final x = new TypeParameter('X');
    final y = new TypeParameter('Y');
    final f = new Typedef(
      'F',
      null,
      typeParameters: new TypeParameterList(x),
      fileUri: dummyUri,
    );
    final g = new Typedef(
      'G',
      new TypedefType(
        f,
        nonNullable,
        new DartTypeList(new TypeParameterType(y, nonNullable)),
      ),
      typeParameters: new TypeParameterList(y),
      fileUri: dummyUri,
    );
    // The visitor for G must see that the visitor for F is still active.
    f.type = new TypedefType(
      g,
      nonNullable,
      new DartTypeList(new TypeParameterType(x, nonNullable)),
    );
    final applied = new TypedefType(f, nonNullable, new DartTypeList(type));
    expect(() => computeVariance(t, applied), throwsStateError);
  });
}
