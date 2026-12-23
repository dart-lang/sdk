// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

class Invariant<inout T> {}

class Pair<out A, inout B> {}

extension type InvariantExtensionType<inout T>(T it) {}

typedef InvariantAlias<T> = Invariant<T>;

typedef MixedAlias<T> = T Function(T);

class InClass<in T> {
  void directInvariant(covariant Invariant<T> invariantArg) {}
  void nestedInvariant(covariant List<Invariant<T>> nestedInvariantArg) {}
  void futureOrInvariant(covariant FutureOr<Invariant<T>> futureOrArg) {}
  void invariantAlias(covariant InvariantAlias<T> aliasArg) {}
  void boundDirect(covariant void Function<X extends T>() boundArg) {}
  void boundNested(covariant void Function<X extends List<T>>() boundArg) {}
  void functionPositional(covariant void Function(Invariant<T>) funcArg) {}
  void functionNamed(
    covariant void Function({required Invariant<T> value}) funcArg,
  ) {}
  void functionReturn(covariant Invariant<T> Function() funcArg) {}
  void recordPositional(covariant (Invariant<T>,) recordArg) {}
  void recordNamed(covariant ({Invariant<T> value}) recordArg) {}

  void mixedFunction(covariant T Function(T) funcArg) {}
  void mixedRecord(covariant (T, void Function(T)) recordArg) {}
  void nestedMixedFunction(covariant List<T Function(T)> listArg) {}
  void mixedAlias(covariant MixedAlias<T> aliasArg) {}
}

class OutClass<out T, inout U> {
  void directInvariant(covariant Invariant<T> invariantArg) {}
  void extensionTypeInvariant(
    covariant InvariantExtensionType<T> extensionTypeArg,
  ) {}
  void boundDirect(covariant void Function<X extends T>() boundArg) {}
  set invariantSetter(covariant Invariant<T> value) {}
  void pairSecondInvariant(covariant Pair<int, T> pairArg) {}
  void mapValueInvariant(covariant Map<int, Invariant<T>> mapArg) {}

  void pairFirstCovariant(covariant Pair<T, int> pairArg) {}
  void structuralParameter(covariant X Function<X>(Invariant<X>) funcArg) {}

  void unrelatedInt(covariant Invariant<int> intArg) {}
  void unrelatedInout(covariant Invariant<U> inoutArg) {}
  void unbounded(covariant void Function<X>() funcArg) {}
  void unrelatedBound(covariant void Function<X extends num>() funcArg) {}
  void mixedFunction(covariant T Function(T) funcArg) {}
  void mixedRecord(covariant (T, void Function(T)) recordArg) {}
  void nestedMixedFunction(covariant List<T Function(T)> listArg) {}
}

class InoutClass<inout T> {
  void directInvariant(covariant Invariant<T> invariantArg) {}
}

mixin OutMixin<out T> {
  void directInvariant(covariant Invariant<T> invariantArg) {}
}

enum OutEnum<out T> {
  value;

  void directInvariant(covariant Invariant<T> invariantArg) {}
}

class LegacyClass<T> {
  void directInvariant(covariant Invariant<T> invariantArg) {}
}
