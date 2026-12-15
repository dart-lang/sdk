// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that super-bounded types use the positions defined by variance
// modifiers.

// SharedOptions=--enable-experiment=variance

import "package:expect/expect.dart";

import "variance_helper.dart";

// Simple bounds on explicit outer variance parameters.
// The contravariant counterparts are in
// `variance_super_bounded_error_test.dart`.
class CovParamSimple<out X extends num> {}

class InvParamSimple<inout X extends num> {}

mixin MCovParamSimple<out X extends num> {}

mixin MInvParamSimple<inout X extends num> {}

// Class wrappers with an unmodified outer type parameter.
class CovBound<X extends Covariant<X>> {}

class ContraBound<X extends Contravariant<X>> {}

class InvNeverBound<X extends Invariant<Never>> {}

// Multi-parameter mixed variance.
class MultiBound<X extends Multi<Never, Never, Object?>> {}

// Double-nested contravariant wrapper.
class DoubleContraBound<X extends Contravariant<Contravariant<X>>> {}

// Explicit outer variance parameter combined with inner wrapper variance.
// Combinations that reject swapping are in
// `variance_super_bounded_error_test.dart`.
class CovParamContraBound<out X extends Contravariant<X>> {}

class ContraParamInvNeverBound<in X extends Invariant<Never>> {}

// Function parameter contravariance combined with inner wrapper variance.
// Uses `int` instead of `void` as the return type so only the parameter flips.
class FuncCovBound<X extends int Function(Covariant<X>)> {}

class FuncContraBound<X extends int Function(Contravariant<X>)> {}

class FuncInvNeverBound<X extends int Function(Invariant<Never>)> {}

class FuncInvMixinNeverBound<X extends int Function(MInvariant<Never>)> {}

class FuncInvETNeverBound<X extends int Function(InvET<Never>)> {}

// Mixin wrappers.
class CovMixinBound<X extends MCovariant<X>> {}

class ContraMixinBound<X extends MContravariant<X>> {}

class InvMixinNeverBound<X extends MInvariant<Never>> {}

// Mixin class wrappers.
mixin class CovMixinClass<out T> {}

mixin class ContraMixinClass<in T> {}

mixin class InvMixinClass<inout T> {}

class CovMixinClassBound<X extends CovMixinClass<X>> {}

class ContraMixinClassBound<X extends ContraMixinClass<X>> {}

class InvMixinClassNeverBound<X extends InvMixinClass<Never>> {}

// Mixin application class wrappers.
class CovMixinApplication<out T> = Object with MCovariant<T>;

class ContraMixinApplication<in T> = Object with MContravariant<T>;

class InvMixinApplication<inout T> = Object with MInvariant<T>;

class CovMixinApplicationBound<X extends CovMixinApplication<X>> {}

class ContraMixinApplicationBound<X extends ContraMixinApplication<X>> {}

class InvMixinApplicationNeverBound<X extends InvMixinApplication<Never>> {}

// Enum wrappers.
enum CovEnum<out T> { a }

enum ContraEnum<in T> { a }

enum InvEnum<inout T> { a }

class CovEnumBound<X extends CovEnum<X>> {}

class ContraEnumBound<X extends ContraEnum<X>> {}

class InvEnumNeverBound<X extends InvEnum<Never>> {}

// Type alias wrappers.
typedef CovAlias<T> = Covariant<T>;

typedef ContraAlias<T> = Contravariant<T>;

typedef InvAlias<T> = Invariant<T>;

class CovAliasBound<X extends CovAlias<X>> {}

class ContraAliasBound<X extends ContraAlias<X>> {}

class InvAliasNeverBound<X extends InvAlias<Never>> {}

// Extension type wrappers.
extension type CovET<out T>(Object? it) {}

extension type ContraET<in T>(Object? it) {}

extension type InvET<inout T>(Object? it) {}

class CovETBound<X extends CovET<X>> {}

class ContraETBound<X extends ContraET<X>> {}

class InvETNeverBound<X extends InvET<Never>> {}

// `X` is `out`, so `Object?` occurs in a covariant position and is replaced
// with `Never`, yielding `CovParamSimple<Never>`, which is regular-bounded.
CovParamSimple<Object?>? covParamSimple;

// `X` is `inout`, so `Object?` occurs in an invariant position, which is
// non-contravariant, and is replaced with `Never`, yielding
// `InvParamSimple<Never>`, which is regular-bounded.
InvParamSimple<Object?>? invParamSimple;

// `X` is `out`, so `Object?` occurs in a covariant position and is replaced
// with `Never`, yielding `MCovParamSimple<Never>`, which is regular-bounded.
MCovParamSimple<Object?>? mixinCovParamSimple;

// `X` is `inout`, so `Object?` occurs in an invariant position, which is
// non-contravariant, and is replaced with `Never`, yielding
// `MInvParamSimple<Never>`, which is regular-bounded.
MInvParamSimple<Object?>? mixinInvParamSimple;

// `Object?` occurs in a covariant position, so replacing it with `Never`
// yields `CovBound<Covariant<Never>>`, which is regular-bounded.
CovBound<Covariant<Object?>>? covObject;

// `Never` occurs in a contravariant position, so replacing it with `Object?`
// yields `ContraBound<Contravariant<Object?>>`, which is regular-bounded.
ContraBound<Contravariant<Never>>? contraNever;

// `Object?` occurs in an invariant position, which is non-contravariant, so
// replacing it with `Never` yields `InvNeverBound<Invariant<Never>>`, which is
// regular-bounded.
InvNeverBound<Invariant<Object?>>? invNeverObject;

// Each type argument uses its own parameter's variance: `out` and `inout` map
// `Object?` to `Never`, and `in` maps `Never` to `Object?`.
MultiBound<Multi<Object?, Object?, Never>>? multiMixed;

// Raw type instantiated to bounds yields a super-bounded type that inverts to
// a regular-bounded type.
ContraBound? rawContra;

// Raw type instantiated to bounds yields a super-bounded type that inverts to
// a regular-bounded type.
DoubleContraBound? rawDoubleContra;

// Raw type instantiated to bounds yields a super-bounded type that inverts to
// a regular-bounded type.
FuncContraBound? rawFuncContra;

// Two `in` modifiers compose to a covariant position, so replacing `Object?`
// with `Never` yields `DoubleContraBound<Contravariant<Contravariant<Never>>>`,
// which is regular-bounded.
DoubleContraBound<Contravariant<Contravariant<Object?>>>? doubleContraObject;

// `X` is `out` and `Contravariant` is `in`, so `Never` occurs in a
// contravariant position and is replaced with `Object?`, yielding
// `CovParamContraBound<Contravariant<Object?>>`, which is regular-bounded.
CovParamContraBound<Contravariant<Never>>? covParamContraNever;

// `X` is `in` and `Invariant` is `inout`, so `Object?` occurs in an invariant
// position rather than a contravariant one and is replaced with `Never`,
// yielding `ContraParamInvNeverBound<Invariant<Never>>`, which is
// regular-bounded.
ContraParamInvNeverBound<Invariant<Object?>>? contraParamInvNeverObject;

// Function parameter contravariance and `Covariant`'s `out` compose to a
// contravariant position, so replacing `Never` with `Object?` yields a
// regular-bounded type.
FuncCovBound<int Function(Covariant<Never>)>? funcCovNever;

// Function parameter contravariance and `Contravariant`'s `in` compose to a
// covariant position, so replacing `Object?` with `Never` yields a
// regular-bounded type.
FuncContraBound<int Function(Contravariant<Object?>)>? funcContraObject;

// Function parameter contravariance and `inout` compose to an invariant
// position, which is non-contravariant, so replacing `Object?` with `Never`
// yields a regular-bounded type.
FuncInvNeverBound<int Function(Invariant<Object?>)>? funcInvNeverObject;

// Function parameter contravariance and `inout` compose to an invariant
// position, which is non-contravariant, so replacing `Object?` with `Never`
// yields a regular-bounded type.
FuncInvMixinNeverBound<int Function(MInvariant<Object?>)>?
funcInvMixinNeverObject;

// Function parameter contravariance and `inout` compose to an invariant
// position, which is non-contravariant, so replacing `Object?` with `Never`
// yields a regular-bounded type.
FuncInvETNeverBound<int Function(InvET<Object?>)>? funcInvETNeverObject;

// `Object?` is in a covariant position of the mixin wrapper, so it becomes
// `Never`.
CovMixinBound<MCovariant<Object?>>? covMixinObject;

// `Never` is in a contravariant position of the mixin wrapper, so it becomes
// `Object?`.
ContraMixinBound<MContravariant<Never>>? contraMixinNever;

// `Object?` is in an invariant position of the mixin wrapper, so it becomes
// `Never`.
InvMixinNeverBound<MInvariant<Object?>>? invMixinNeverObject;

// `Object?` is in a covariant position of the mixin class wrapper, so it
// becomes `Never`.
CovMixinClassBound<CovMixinClass<Object?>>? covMixinClassObject;

// `Never` is in a contravariant position of the mixin class wrapper, so it
// becomes `Object?`.
ContraMixinClassBound<ContraMixinClass<Never>>? contraMixinClassNever;

// `Object?` is in an invariant position of the mixin class wrapper, so it
// becomes `Never`.
InvMixinClassNeverBound<InvMixinClass<Object?>>? invMixinClassNeverObject;

// `Object?` is in a covariant position of the mixin application class wrapper,
// so it becomes `Never`.
CovMixinApplicationBound<CovMixinApplication<Object?>>?
covMixinApplicationObject;

// `Never` is in a contravariant position of the mixin application class
// wrapper, so it becomes `Object?`.
ContraMixinApplicationBound<ContraMixinApplication<Never>>?
contraMixinApplicationNever;

// `Object?` is in an invariant position of the mixin application class wrapper,
// so it becomes `Never`.
InvMixinApplicationNeverBound<InvMixinApplication<Object?>>?
invMixinApplicationNeverObject;

// `Object?` is in a covariant position of the enum wrapper, so it becomes
// `Never`.
CovEnumBound<CovEnum<Object?>>? covEnumObject;

// `Never` is in a contravariant position of the enum wrapper, so it becomes
// `Object?`.
ContraEnumBound<ContraEnum<Never>>? contraEnumNever;

// `Object?` is in an invariant position of the enum wrapper, so it becomes
// `Never`.
InvEnumNeverBound<InvEnum<Object?>>? invEnumNeverObject;

// `Object?` is in a covariant position preserved by the type alias wrapper, so
// it becomes `Never`.
CovAliasBound<CovAlias<Object?>>? covAliasObject;

// `Never` is in a contravariant position preserved by the type alias wrapper,
// so it becomes `Object?`.
ContraAliasBound<ContraAlias<Never>>? contraAliasNever;

// `Object?` is in an invariant position preserved by the type alias wrapper, so
// it becomes `Never`.
InvAliasNeverBound<InvAlias<Object?>>? invAliasNeverObject;

// `Object?` is in a covariant position of the extension type wrapper, so it
// becomes `Never`.
CovETBound<CovET<Object?>>? covETObject;

// `Never` is in a contravariant position of the extension type wrapper, so it
// becomes `Object?`.
ContraETBound<ContraET<Never>>? contraETNever;

// `Object?` is in an invariant position of the extension type wrapper, so it
// becomes `Never`.
InvETNeverBound<InvET<Object?>>? invETNeverObject;

void main() {
  Expect.isNull(covParamSimple);
  Expect.isNull(invParamSimple);
  Expect.isNull(mixinCovParamSimple);
  Expect.isNull(mixinInvParamSimple);
  Expect.isNull(covObject);
  Expect.isNull(contraNever);
  Expect.isNull(invNeverObject);
  Expect.isNull(multiMixed);
  Expect.isNull(rawContra);
  Expect.isNull(rawDoubleContra);
  Expect.isNull(rawFuncContra);
  Expect.isNull(doubleContraObject);
  Expect.isNull(covParamContraNever);
  Expect.isNull(contraParamInvNeverObject);
  Expect.isNull(funcCovNever);
  Expect.isNull(funcContraObject);
  Expect.isNull(funcInvNeverObject);
  Expect.isNull(funcInvMixinNeverObject);
  Expect.isNull(funcInvETNeverObject);
  Expect.isNull(covMixinObject);
  Expect.isNull(contraMixinNever);
  Expect.isNull(invMixinNeverObject);
  Expect.isNull(covMixinClassObject);
  Expect.isNull(contraMixinClassNever);
  Expect.isNull(invMixinClassNeverObject);
  Expect.isNull(covMixinApplicationObject);
  Expect.isNull(contraMixinApplicationNever);
  Expect.isNull(invMixinApplicationNeverObject);
  Expect.isNull(covEnumObject);
  Expect.isNull(contraEnumNever);
  Expect.isNull(invEnumNeverObject);
  Expect.isNull(covAliasObject);
  Expect.isNull(contraAliasNever);
  Expect.isNull(invAliasNeverObject);
  Expect.isNull(covETObject);
  Expect.isNull(contraETNever);
  Expect.isNull(invETNeverObject);

  // Representative nested type-argument checks.
  List<ContraBound<Contravariant<Never>>> contraNeverList = [];
  Expect.isTrue(contraNeverList.isEmpty);

  List<MultiBound<Multi<Object?, Object?, Never>>> multiMixedList = [];
  Expect.isTrue(multiMixedList.isEmpty);

  List<FuncContraBound<int Function(Contravariant<Object?>)>>
  funcContraObjectList = [];
  Expect.isTrue(funcContraObjectList.isEmpty);

  List<FuncInvNeverBound<int Function(Invariant<Object?>)>>
  funcInvNeverObjectList = [];
  Expect.isTrue(funcInvNeverObjectList.isEmpty);

  List<ContraMixinBound<MContravariant<Never>>> contraMixinNeverList = [];
  Expect.isTrue(contraMixinNeverList.isEmpty);

  List<ContraETBound<ContraET<Never>>> contraETNeverList = [];
  Expect.isTrue(contraETNeverList.isEmpty);
}
