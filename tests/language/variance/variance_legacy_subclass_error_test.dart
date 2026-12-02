// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests erroneous subclass usage for type parameters without a variance
// modifier, which are covariant, with superinterfaces whose type parameters
// have variance modifiers.

// SharedOptions=--enable-experiment=variance

import "variance_helper.dart";

class LegacyExtendsContravariant<X> extends Contravariant<X>;
//    ^
// [cfe] Can't use implicitly 'out' variable 'X' in an 'in' position in supertype 'Contravariant'.
//                               ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_IN_SUPERINTERFACE

class LegacyExtendsInvariant<X> extends Invariant<X>;
//    ^
// [cfe] Can't use implicitly 'out' variable 'X' in an 'inout' position in supertype 'Invariant'.
//                           ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_IN_SUPERINTERFACE

class LegacyImplementsContravariant<X> implements Contravariant<X>;
//    ^
// [cfe] Can't use implicitly 'out' variable 'X' in an 'in' position in supertype 'Contravariant'.
//                                  ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_IN_SUPERINTERFACE

class LegacyImplementsInvariant<X> implements Invariant<X>;
//    ^
// [cfe] Can't use implicitly 'out' variable 'X' in an 'inout' position in supertype 'Invariant'.
//                              ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_IN_SUPERINTERFACE

class LegacyWithContravariant<X> with MContravariant<X>;
//    ^
// [cfe] Can't use implicitly 'out' variable 'X' in an 'in' position in supertype 'MContravariant'.
//                            ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_IN_SUPERINTERFACE

class LegacyWithInvariant<X> with MInvariant<X>;
//    ^
// [cfe] Can't use implicitly 'out' variable 'X' in an 'inout' position in supertype 'MInvariant'.
//                        ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_TYPE_PARAMETER_VARIANCE_IN_SUPERINTERFACE
