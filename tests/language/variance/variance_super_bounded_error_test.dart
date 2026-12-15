// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests types that aren't well-bounded when positions are defined by variance
// modifiers, and super-bounded types in positions that require regular-bounded
// types.

// SharedOptions=--enable-experiment=variance

import "variance_helper.dart";

// Simple bounds on `in` outer parameters.
// The `out` and `inout` counterparts are valid super-bounded types in
// `variance_super_bounded_test.dart`.
class ContraParamSimple<in X extends num> {}

mixin MContraParamSimple<in X extends num> {}

// Multi-parameter mixed variance.
class MultiParam<out T extends num, inout U extends num, in V extends num> {}

class MultiInvBound<X extends Multi<Never, Object?, Object?>> {}

// Class wrappers with an unmodified outer type parameter.
class ContraBound<X extends Contravariant<X>> {}

class InvObjectBound<X extends Invariant<Object?>> {}

// Explicit outer variance parameters combined with inner wrapper variance.
class ContraParamCovBound<in X extends Covariant<X>> {}

class ContraParamContraBound<in X extends Contravariant<X>> {}

class InvParamContraBound<inout X extends Contravariant<X>> {}

class ContraParamInvObjectBound<in X extends Invariant<Object?>> {}

// Function parameter contravariance combined with `inout` wrappers.
// Uses `int` instead of `void` as the return type so only the parameter flips.
class FuncInvObjectBound<X extends int Function(Invariant<Object?>)> {}

class FuncInvMixinObjectBound<X extends int Function(MInvariant<Object?>)> {}

class FuncInvETObjectBound<X extends int Function(InvET<Object?>)> {}

// Mixin wrapper.
class InvMixinObjectBound<X extends MInvariant<Object?>> {}

// Mixin class wrapper.
mixin class InvMixinClass<inout T> {}

class InvMixinClassObjectBound<X extends InvMixinClass<Object?>> {}

// Mixin application class wrapper.
class InvMixinApplication<inout T> = Object with MInvariant<T>;

class InvMixinApplicationObjectBound<X extends InvMixinApplication<Object?>> {}

// Enum wrapper.
enum InvEnum<inout T> { a }

class InvEnumObjectBound<X extends InvEnum<Object?>> {}

// Type alias wrapper.
typedef InvAlias<T> = Invariant<T>;

class InvAliasObjectBound<X extends InvAlias<Object?>> {}

// Extension type wrapper.
extension type InvET<inout T>(Object? it) {}

class InvETObjectBound<X extends InvET<Object?>> {}

// `X` is contravariant on `ContraParamSimple`, so `Object?` occurs in a
// contravariant position and isn't replaced with `Never`.
ContraParamSimple<Object?>? contraParamObject;
// [error column 1]
// [cfe] Type argument 'Object?' doesn't conform to the bound 'num' of the type variable 'X' on 'ContraParamSimple'.
//                ^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `X` is contravariant on `MContraParamSimple`, so `Object?` occurs in a
// contravariant position and isn't replaced with `Never`.
MContraParamSimple<Object?>? mixinContraParamObject;
// [error column 1]
// [cfe] Type argument 'Object?' doesn't conform to the bound 'num' of the type variable 'X' on 'MContraParamSimple'.
//                 ^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// The third type parameter `V` is `in`, so `Object?` stays unchanged and fails
// `num` even though earlier parameters `T` and `U` are `out` and `inout`.
MultiParam<int, int, Object?>? multiParamObject;
// [error column 1]
// [cfe] Type argument 'Object?' doesn't conform to the bound 'num' of the type variable 'V' on 'MultiParam'.
//                   ^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `out` replaces `Object?` with `Never` and `in` replaces `Never` with
// `Object?`, while `U` is `inout`, so `Never` stays and fails `Object?`.
MultiInvBound<Multi<Object?, Never, Never>>? multiInvNever;
// [error column 1]
// [cfe] Type argument 'Multi<Object?, Never, Never>' doesn't conform to the bound 'Multi<Never, Object?, Object?>' of the type variable 'X' on 'MultiInvBound'.
//            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `Never` occurs in an invariant position, so it isn't replaced with
// `Object?`, and `Invariant<Never>` isn't a subtype of `Invariant<Object?>`.
InvObjectBound<Invariant<Never>>? invNever;
// [error column 1]
// [cfe] Type argument 'Invariant<Never>' doesn't conform to the bound 'Invariant<Object?>' of the type variable 'X' on 'InvObjectBound'.
//             ^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `X` is contravariant on `ContraParamCovBound`, so `Object?` occurs in a
// contravariant position rather than a covariant one and isn't replaced.
ContraParamCovBound<Covariant<Object?>>? contraParamCovObject;
// [error column 1]
// [cfe] Type argument 'Covariant<Object?>' doesn't conform to the bound 'Covariant<X>' of the type variable 'X' on 'ContraParamCovBound'.
//                  ^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `X` is contravariant and `Contravariant` is contravariant, so `Never` occurs
// in a covariant position rather than a contravariant one and isn't replaced.
ContraParamContraBound<Contravariant<Never>>? contraParamContraNever;
// [error column 1]
// [cfe] Type argument 'Contravariant<Never>' doesn't conform to the bound 'Contravariant<X>' of the type variable 'X' on 'ContraParamContraBound'.
//                     ^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `X` is invariant on `InvParamContraBound`, so `Never` occurs in an invariant
// position rather than a contravariant one and isn't replaced.
InvParamContraBound<Contravariant<Never>>? invParamContraNever;
// [error column 1]
// [cfe] Type argument 'Contravariant<Never>' doesn't conform to the bound 'Contravariant<X>' of the type variable 'X' on 'InvParamContraBound'.
//                  ^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `X` is `in` and `Invariant` is `inout`, so `Never` occurs in an invariant
// position rather than a contravariant one and isn't replaced with `Object?`.
ContraParamInvObjectBound<Invariant<Never>>? contraParamInvNever;
// [error column 1]
// [cfe] Type argument 'Invariant<Never>' doesn't conform to the bound 'Invariant<Object?>' of the type variable 'X' on 'ContraParamInvObjectBound'.
//                        ^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// Function parameter contravariance and `inout` compose to an invariant
// position, so `Never` isn't replaced with `Object?`.
FuncInvObjectBound<int Function(Invariant<Never>)>? funcInvNever;
// [error column 1]
// [cfe] Type argument 'int Function(Invariant<Never>)' doesn't conform to the bound 'int Function(Invariant<Object?>)' of the type variable 'X' on 'FuncInvObjectBound'.
//                 ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// Function parameter contravariance and `inout` compose to an invariant
// position, so `Never` isn't replaced with `Object?`.
FuncInvMixinObjectBound<int Function(MInvariant<Never>)>? funcInvMixinNever;
// [error column 1]
// [cfe] Type argument 'int Function(MInvariant<Never>)' doesn't conform to the bound 'int Function(MInvariant<Object?>)' of the type variable 'X' on 'FuncInvMixinObjectBound'.
//                      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// Function parameter contravariance and `inout` compose to an invariant
// position, so `Never` isn't replaced with `Object?`.
FuncInvETObjectBound<int Function(InvET<Never>)>? funcInvETNever;
// [error column 1]
// [cfe] Type argument 'int Function(InvET<Never>)' doesn't conform to the bound 'int Function(InvET<Object?>)' of the type variable 'X' on 'FuncInvETObjectBound'.
//                   ^^^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `Never` occurs in an invariant position of the mixin wrapper, so it isn't
// replaced with `Object?`.
InvMixinObjectBound<MInvariant<Never>>? invMixinNever;
// [error column 1]
// [cfe] Type argument 'MInvariant<Never>' doesn't conform to the bound 'MInvariant<Object?>' of the type variable 'X' on 'InvMixinObjectBound'.
//                  ^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `Never` occurs in an invariant position of the mixin class wrapper, so it
// isn't replaced with `Object?`.
InvMixinClassObjectBound<InvMixinClass<Never>>? invMixinClassNever;
// [error column 1]
// [cfe] Type argument 'InvMixinClass<Never>' doesn't conform to the bound 'InvMixinClass<Object?>' of the type variable 'X' on 'InvMixinClassObjectBound'.
//                       ^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `Never` occurs in an invariant position of the mixin application class
// wrapper, so it isn't replaced with `Object?`.
InvMixinApplicationObjectBound<InvMixinApplication<Never>>?
// [error column 1]
// [cfe] Type argument 'InvMixinApplication<Never>' doesn't conform to the bound 'InvMixinApplication<Object?>' of the type variable 'X' on 'InvMixinApplicationObjectBound'.
//                             ^^^^^^^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS
invMixinApplicationNever;

// `Never` occurs in an invariant position of the enum wrapper, so it isn't
// replaced with `Object?`.
InvEnumObjectBound<InvEnum<Never>>? invEnumNever;
// [error column 1]
// [cfe] Type argument 'InvEnum<Never>' doesn't conform to the bound 'InvEnum<Object?>' of the type variable 'X' on 'InvEnumObjectBound'.
//                 ^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `Never` occurs in an invariant position of the type alias wrapper, so it
// isn't replaced with `Object?`.
InvAliasObjectBound<InvAlias<Never>>? invAliasNever;
// [error column 1]
// [cfe] Type argument 'InvAlias<Never>' doesn't conform to the bound 'Invariant<Object?>' of the type variable 'X' on 'InvAliasObjectBound'.
//                  ^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `Never` occurs in an invariant position of the extension type wrapper, so it
// isn't replaced with `Object?`.
InvETObjectBound<InvET<Never>>? invETNever;
// [error column 1]
// [cfe] Type argument 'InvET<Never>' doesn't conform to the bound 'InvET<Object?>' of the type variable 'X' on 'InvETObjectBound'.
//               ^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `ContraBound<Contravariant<Never>>` is super-bounded, not regular-bounded,
// so it isn't allowed in constructor invocations.
var superBoundedContraCtor = ContraBound<Contravariant<Never>>();
//                           ^
// [cfe] Type argument 'Contravariant<Never>' doesn't conform to the bound 'Contravariant<X>' of the type variable 'X' on 'ContraBound'.
//                                       ^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS

// `ContraBound<Contravariant<Never>>` is super-bounded, not regular-bounded,
// so it isn't allowed as a superclass.
class SubContra extends ContraBound<Contravariant<Never>> {}
//                      ^
// [cfe] Type argument 'Contravariant<Never>' doesn't conform to the bound 'Contravariant<X>' of the type variable 'X' on 'ContraBound'.
//                                  ^^^^^^^^^^^^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.TYPE_ARGUMENT_NOT_MATCHING_BOUNDS
