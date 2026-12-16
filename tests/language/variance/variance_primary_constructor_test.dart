// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests declaring and plain parameters of primary constructors with variance
// modifiers. A declaring parameter induces an instance variable, so its
// getter and setter are member signatures. A plain parameter isn't a member.

// SharedOptions=--enable-experiment=variance

import "package:expect/expect.dart";

import "variance_helper.dart";

class OutFinal<out T>(final T x);

// The setter parameter is covariant by declaration, so `T` may occur there.
class OutCovariantVar<out T>(covariant var T x);

class OutPlain<out T>(T x);

class OutPlainContra<out T>(void Function(T) f);

class OutPlainInv<out T>(Invariant<T> x);

class InFinalContra<in T>(final void Function(T) f);

// The setter parameter is covariant by declaration, so `T` may occur there.
class InCovariantVarContra<in T>(covariant var void Function(T) f);

class InPlain<in T>(T x);

class InPlainContra<in T>(void Function(T) f);

class InPlainInv<in T>(Invariant<T> x);

class InoutFinal<inout T>(final T x);

class InoutVar<inout T>(var T x);

class InoutCovariantVar<inout T>(covariant var T x);

class InoutPlain<inout T>(T x);

class InoutFinalInv<inout T>(final Invariant<T> x);

class InoutVarInv<inout T>(var Invariant<T> x);

class InoutCovariantVarInv<inout T>(covariant var Invariant<T> x);

class InoutPlainInv<inout T>(Invariant<T> x);

// The induced setter inherits `covariant` from `InheritedCovariantBase.x=`.
class OutInheritedCovariantVar<out T>(var T x)
    implements InheritedCovariantBase;

// The induced setter inherits `covariant` from `InheritedCovariantBase.x=`.
class InInheritedCovariantVarContra<in T>(var void Function(T) x)
    implements InheritedCovariantBase;

void main() {
  Expect.equals(1, OutFinal<int>(1).x);

  var outCovariantVar = OutCovariantVar<int>(1);
  outCovariantVar.x = 2;
  Expect.equals(2, outCovariantVar.x);

  OutPlain<int>(1);
  OutPlainContra<int>((int _) {});
  OutPlainInv<int>(Invariant<int>());

  InFinalContra<int>((int _) {}).f(1);

  var inCovariantVarContra = InCovariantVarContra<int>((int _) {});
  inCovariantVarContra.f = (int _) {};
  inCovariantVarContra.f(1);

  InPlain<int>(1);
  InPlainContra<int>((int _) {});
  InPlainInv<int>(Invariant<int>());

  Expect.equals(1, InoutFinal<int>(1).x);

  var inoutVar = InoutVar<int>(1);
  inoutVar.x = 2;
  Expect.equals(2, inoutVar.x);

  var inoutCovariantVar = InoutCovariantVar<int>(1);
  inoutCovariantVar.x = 2;
  Expect.equals(2, inoutCovariantVar.x);

  InoutPlain<int>(1);

  var firstInvariant = Invariant<int>();
  var secondInvariant = Invariant<int>();
  Expect.identical(firstInvariant, InoutFinalInv<int>(firstInvariant).x);

  var inoutVarInv = InoutVarInv<int>(firstInvariant);
  inoutVarInv.x = secondInvariant;
  Expect.identical(secondInvariant, inoutVarInv.x);

  var inoutCovariantVarInv = InoutCovariantVarInv<int>(firstInvariant);
  inoutCovariantVarInv.x = secondInvariant;
  Expect.identical(secondInvariant, inoutCovariantVarInv.x);

  InoutPlainInv<int>(firstInvariant);

  var outInheritedCovariantVar = OutInheritedCovariantVar<int>(1);
  outInheritedCovariantVar.x = 2;
  Expect.equals(2, outInheritedCovariantVar.x);

  var inInheritedCovariantVarContra = InInheritedCovariantVarContra<int>(
    (int _) {},
  );
  inInheritedCovariantVarContra.x = (int _) {};
  inInheritedCovariantVarContra.x(1);
}
