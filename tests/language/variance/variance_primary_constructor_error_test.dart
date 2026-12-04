// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests erroneous declaring parameters of primary constructors with variance
// modifiers. A declaring parameter induces an instance variable, so its
// getter and setter are member signatures. An `inout` type parameter can
// occur in any position, so there are no `inout` cases.

// SharedOptions=--enable-experiment=variance

import "variance_helper.dart";

// The setter puts `T` in an `in` position.
class OutVar<out T>(var T x);
//                        ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'out' type variable 'T' in an 'in' position.

// The getter puts `T` in an `in` position.
class OutFinalContra<out T>(final void Function(T) f);
//                                                 ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'out' type variable 'T' in an 'in' position.

// `covariant` only applies to the setter, and the getter puts `T` in an `in`
// position.
class OutCovariantVarContra<out T>(covariant var void Function(T) f);
//                                                                ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'out' type variable 'T' in an 'in' position.

// The getter puts `T` in an `inout` position.
class OutFinalInv<out T>(final Invariant<T> x);
//                                          ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'out' type variable 'T' in an 'inout' position.

// `covariant` only applies to the setter, and the getter puts `T` in an
// `inout` position.
class OutCovariantVarInv<out T>(covariant var Invariant<T> x);
//                                                         ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'out' type variable 'T' in an 'inout' position.

// The setter puts `T` in an `out` position.
class InVarContra<in T>(var void Function(T) f);
//                                           ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'in' type variable 'T' in an 'out' position.

// The getter puts `T` in an `out` position.
class InFinal<in T>(final T x);
//                          ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'in' type variable 'T' in an 'out' position.

// `covariant` only applies to the setter, and the getter puts `T` in an `out`
// position.
class InCovariantVar<in T>(covariant var T x);
//                                         ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'in' type variable 'T' in an 'out' position.

// The getter puts `T` in an `inout` position.
class InFinalInv<in T>(final Invariant<T> x);
//                                        ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'in' type variable 'T' in an 'inout' position.

// `covariant` only applies to the setter, and the getter puts `T` in an
// `inout` position.
class InCovariantVarInv<in T>(covariant var Invariant<T> x);
//                                                       ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_POSITION
// [cfe] Can't use 'in' type variable 'T' in an 'inout' position.
