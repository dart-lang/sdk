// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests representation types, `implements` superinterfaces, unconstrained
// member signatures, usage in class member signatures, and subtyping for
// extension types with `out`, `in`, and `inout` variance modifiers.

// SharedOptions=--enable-experiment=variance

extension type Covariant<out X>(Object? covariantBase) {}

extension type Contravariant<in X>(Object? contravariantBase) {}

extension type Invariant<inout X>(Object? invariantBase) {}

extension type OutRepresentation<out T>(T it) implements Covariant<T> {
  void method(T x) {}
}

extension type InRepresentation<in T>(void Function(T) function)
    implements Contravariant<T> {
  T? get value => null;
}

extension type InoutRepresentation<inout T>(T Function(T) function)
    implements Invariant<T> {
  T method(T x) => x;
}

extension type InoutAnyPosition<inout T>(Object? it)
    implements Invariant<T>, Contravariant<T>, Covariant<T> {}

abstract class OutSignature<out T> {
  void method(Contravariant<T> x);
}

abstract class InSignature<in T> {
  Contravariant<T> get value;
}

void main() {
  OutRepresentation<num> outNum = OutRepresentation<int>(1);
  InRepresentation<int> inInt = InRepresentation<num>((num value) {});
  InoutRepresentation<num> inoutNum = InoutRepresentation<num>(
    (num value) => value,
  );

  Covariant<num> covariantNum = InoutAnyPosition<int>(null);
  Contravariant<int> contravariantInt = InoutAnyPosition<num>(null);
  Invariant<num> invariantNum = InoutAnyPosition<num>(null);
}
