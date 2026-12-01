// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Type parameters from a pre-feature library are treated as covariant, so an
// `in` type parameter cannot be passed to them in a superinterface.

// SharedOptions=--enable-experiment=variance

import "variance_pre_feature_lib.dart";

class FromLegacyIn<in T> extends Legacy<T>;
//    ^
// [cfe] Can't use 'in' type variable 'T' in an 'out' position in supertype 'Legacy'.
//                    ^
// [analyzer] COMPILE_TIME_ERROR.WRONG_EXPLICIT_TYPE_PARAMETER_VARIANCE_IN_SUPERINTERFACE
