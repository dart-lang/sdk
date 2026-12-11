// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65160.
//
// Instantiating an uninstantiated generic function type with an F-bounded
// type parameter (e.g. `R extends List<R>`) must not infinitely recurse.

import 'package:expect/expect.dart';

class Box<T> {}

class Self extends Box<Self> {}

class C<T> {
  Object? m() => <R extends List<R>>(T t, R r) {};
  T method<R extends List<R>>(R r) => throw '';
  Object? mutual() => <R extends List<S>, S extends List<R>>(T t, R r, S s) {};
  Object? indirect() => <X extends Y, Y extends List<X>>(T t, X x, Y y) {};
  Object? funcBound() => <R extends R Function(R)>(T t, R r) {};
  Object? fBoundUsingT() => <R extends Map<T, R>>(R r) {};
  Object? boxFn() =>
      <R extends Box<R>>(T t, R r) => r;

  Object? neverDirect() =>
      <X extends T>(X x, X? xq) => x;
  Object? neverChained1() =>
      <X extends Y, Y extends T>(X x, X? xq, Y y) => x;
  Object? neverChained2() =>
      <Y extends T, X extends Y>(X x, Y y) => x;
  Object? neverNullableBound() =>
      <X extends T?>(X x) => x;
  Object? neverAndFBounded() =>
      <X extends T, R extends List<R>>(X x, R r) => x;
}

Object? genericClosure<T>() => <R extends List<R>>(T t, R r) {};

typedef ExpectedM = Null Function<R extends List<R>>(int, R);
typedef ExpectedMethod = int Function<R extends List<R>>(R);
typedef ExpectedMutual = Null Function<R extends List<S>, S extends List<R>>(
  int,
  R,
  S,
);
typedef ExpectedIndirect = Null Function<X extends Y, Y extends List<X>>(
  int,
  X,
  Y,
);
typedef ExpectedFuncBound = Null Function<R extends R Function(R)>(int, R);
typedef ExpectedFBoundUsingT = Null Function<R extends Map<int, R>>(R);
typedef ExpectedBoxFn = R Function<R extends Box<R>>(int, R);

typedef ExpectedNeverDirect = Never Function<X extends Never>(Never, Null);
typedef ExpectedNeverChained1 =
    Never Function<X extends Never, Y extends Never>(Never, Null, Never);
typedef ExpectedNeverChained2 =
    Never Function<Y extends Never, X extends Never>(Never, Never);
typedef ExpectedNeverNullableBound = X Function<X extends Null>(X);
typedef ExpectedNeverNullableBoundWrong = Never Function<X extends Null>(Never);
typedef ExpectedNeverAndFBounded =
    Never Function<X extends Never, R extends List<R>>(Never, R);
typedef ExpectedNeverFBoundUsingT = Null Function<R extends Map<Never, R>>(R);

void main() {
  final c = C<int>();

  // Original reproducer from issue 65160.
  final m = c.m();
  Expect.equals(ExpectedM, m.runtimeType);
  Expect.isTrue(m is ExpectedM);
  Expect.isTrue(m is void Function<R extends List<R>>(int, R));
  Expect.isFalse(m is void Function<R extends List<R>>(String, R));

  // Tear-off of a generic method with an F-bounded type parameter.
  final Object? methodTearOff = c.method;
  Expect.equals(ExpectedMethod, methodTearOff.runtimeType);
  Expect.isTrue(methodTearOff is ExpectedMethod);

  // Generic function returning an F-bounded generic closure.
  final gc = genericClosure<int>();
  Expect.equals(ExpectedM, gc.runtimeType);
  Expect.isTrue(gc is ExpectedM);

  // Mutually recursive F-bounded type parameters.
  final mutual = c.mutual();
  Expect.equals(ExpectedMutual, mutual.runtimeType);
  Expect.isTrue(mutual is ExpectedMutual);

  // Indirect F-bounded type parameter (`X extends Y, Y extends List<X>`).
  final indirect = c.indirect();
  Expect.equals(ExpectedIndirect, indirect.runtimeType);
  Expect.isTrue(indirect is ExpectedIndirect);

  // Generic function type bound referencing itself.
  final funcBound = c.funcBound();
  Expect.equals(ExpectedFuncBound, funcBound.runtimeType);
  Expect.isTrue(funcBound is ExpectedFuncBound);

  // F-bounded type parameter whose bound also references `T`.
  final fBoundUsingT = c.fBoundUsingT();
  Expect.equals(ExpectedFBoundUsingT, fBoundUsingT.runtimeType);
  Expect.isTrue(fBoundUsingT is ExpectedFBoundUsingT);
  Expect.isTrue(fBoundUsingT is void Function<R extends Map<int, R>>(R));
  Expect.isFalse(fBoundUsingT is void Function<R extends Map<String, R>>(R));

  // Calling an F-bounded generic closure.
  final boxFn = c.boxFn();
  Expect.equals(ExpectedBoxFn, boxFn.runtimeType);
  final self = Self();
  Expect.identical(self, (boxFn as ExpectedBoxFn)<Self>(42, self));

  // Verify Never-bound normalization still works.
  final cNever = C<Never>();
  Expect.equals(ExpectedNeverDirect, cNever.neverDirect().runtimeType);
  Expect.equals(ExpectedNeverChained1, cNever.neverChained1().runtimeType);
  Expect.equals(ExpectedNeverChained2, cNever.neverChained2().runtimeType);
  Expect.equals(
    ExpectedNeverNullableBound,
    cNever.neverNullableBound().runtimeType,
  );
  Expect.notEquals(
    ExpectedNeverNullableBoundWrong,
    cNever.neverNullableBound().runtimeType,
  );
  Expect.equals(
    ExpectedNeverAndFBounded,
    cNever.neverAndFBounded().runtimeType,
  );
  Expect.equals(ExpectedNeverFBoundUsingT, cNever.fBoundUsingT().runtimeType);
}
