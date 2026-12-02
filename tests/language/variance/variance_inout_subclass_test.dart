// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests subclass usage for the `inout` variance modifier.

// SharedOptions=--enable-experiment=variance

import "dart:async";

import "variance_helper.dart";

class A<inout T> extends LegacyCovariant<T> {}
class B<inout T> extends Invariant<T> {}
class C<inout T> extends Covariant<T> {}
class D<inout T> extends Contravariant<T> {}

class E<inout T> implements LegacyCovariant<T> {}
class F<inout T> implements Invariant<T> {}
class G<inout T> implements Covariant<T> {}
class H<inout T> implements Contravariant<T> {}

class I<inout T> with MLegacyCovariant<T> {}
class J<inout T> with MInvariant<T> {}
class K<inout T> with MCovariant<T> {}
class L<inout T> with MContravariant<T> {}

class M<inout T> extends Covariant<Contravariant<T>> {}
class N<inout T> extends Contravariant<Covariant<T>> {}
class O<inout T> extends Covariant<ContraFunction<T>> {}
class P<inout T> extends Covariant<ContraFunction<CovFunction<T>>> {}
class Q<inout T> extends Covariant<CovFunction<ContraFunction<T>>> {}
class R<inout T> extends Covariant<ContraFunction<Covariant<T>>> {}
class S<inout T> extends Contravariant<Contravariant<Contravariant<T>>> {}

class T<inout X> extends Covariant<Covariant<X>> {}
class U<inout T> extends Contravariant<Contravariant<T>> {}
class V<inout T> extends Covariant<CovFunction<T>> {}
class W<inout T> extends Covariant<ContraFunction<ContraFunction<T>>> {}
class X<inout T> extends Contravariant<CovFunction<Contravariant<T>>> {}
class Y<inout T> extends Covariant<CovFunction<Covariant<T>>> {}
class Z<inout T> extends Covariant<Covariant<Covariant<T>>> {}

class AA<inout T> extends Covariant<InvFunction<T>> {}

class AB<inout T> = Invariant<T> with MInvariant<T>;
class AC<inout T> = Covariant<T> with MCovariant<T>;
class AD<inout T> = Contravariant<T> with MContravariant<T>;

mixin InoutOnContravariant<inout T> on Contravariant<T>;
mixin InoutOnCovariant<inout T> on Covariant<T>;
mixin InoutOnInvariant<inout T> on Invariant<T>;

class RecordInout<inout T> extends Covariant<(T, {void Function(T) named})>;
class FutureOrInout<inout T> extends Covariant<FutureOr<InvFunction<T>>>;
class BoundInout<inout T> extends Covariant<InvBoundFunction<T>>;

// The mixin type argument is inferred as T.
class InferredInout<inout T> extends LegacyCovariant<T> with MInvariantOnLegacyCovariant;
class InferredInoutCovariant<inout T> extends Covariant<T> with MInvariantOnCovariant;
class InferredInoutContravariant<inout T> extends Contravariant<T> with MInvariantOnContravariant;
class InferredInoutInvariant<inout T> extends Invariant<T> with MInvariantOnInvariant;

main() {
  A<num> a = A();
  B<num> b = B();
  C<num> c = C();
  D<num> d = D();
  E<num> e = E();
  F<num> f = F();
  G<num> g = G();
  H<num> h = H();
  I<num> i = I();
  J<num> j = J();
  K<num> k = K();
  L<num> l = L();
  M<num> m = M();
  N<num> n = N();
  O<num> o = O();
  P<num> p = P();
  Q<num> q = Q();
  R<num> r = R();
  S<num> s = S();
  T<num> t = T();
  U<num> u = U();
  V<num> v = V();
  W<num> w = W();
  X<num> x = X();
  Y<num> y = Y();
  Z<num> z = Z();
  AA<num> aa = AA();
  AB<num> ab = AB();
  AC<num> ac = AC();
  AD<num> ad = AD();
  MInvariantOnLegacyCovariant<num> inferredInout = InferredInout<num>();
  MInvariantOnCovariant<num> inferredInoutCovariant = InferredInoutCovariant<num>();
  MInvariantOnContravariant<num> inferredInoutContravariant = InferredInoutContravariant<num>();
  MInvariantOnInvariant<num> inferredInoutInvariant = InferredInoutInvariant<num>();
  RecordInout<num> recordInout = RecordInout();
  FutureOrInout<num> futureOrInout = FutureOrInout();
  BoundInout<num> boundInout = BoundInout();
}
