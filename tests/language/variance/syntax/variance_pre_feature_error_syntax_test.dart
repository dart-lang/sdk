// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Variance modifiers cannot be declared in pre-feature libraries.

// SharedOptions=--enable-experiment=variance

// @dart=3.0

class OutClass<out T> {}
//             ^^^
// [analyzer] SYNTACTIC_ERROR.EXPERIMENT_NOT_ENABLED_OFF_BY_DEFAULT
// [cfe] The 'variance' language feature is disabled for this library.

mixin InMixin<in T> {}
//            ^^
// [analyzer] SYNTACTIC_ERROR.EXPERIMENT_NOT_ENABLED_OFF_BY_DEFAULT
// [cfe] The 'variance' language feature is disabled for this library.

enum InoutEnum<inout T> { a }
//             ^^^^^
// [analyzer] SYNTACTIC_ERROR.EXPERIMENT_NOT_ENABLED_OFF_BY_DEFAULT
// [cfe] The 'variance' language feature is disabled for this library.
