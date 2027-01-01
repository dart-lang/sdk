// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that a constructor tear-off or a type literal through a deferred prefix
// is not a constant expression, even where it would not be evaluated.

import 'constructor_tear_off_lib.dart';
import 'constructor_tear_off_lib.dart' deferred as p;

const Object? zero = 0;

const evaluatedNamed = p.A.named;
//                     ^
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
//                       ^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE_FROM_DEFERRED_LIBRARY
// [cfe] Constant evaluation error:

const evaluatedUnnamed = p.A.new;
//                       ^
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
//                         ^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE_FROM_DEFERRED_LIBRARY
// [cfe] Constant evaluation error:
//                           ^
// [cfe] 'new' can only be used as a constructor reference.

const evaluatedTypeAlias = p.X.named;
//                         ^
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
//                           ^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE_FROM_DEFERRED_LIBRARY
// [cfe] Constant evaluation error:

const evaluatedGeneric = p.G.named;
//                       ^
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
//                         ^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE_FROM_DEFERRED_LIBRARY
// [cfe] Constant evaluation error:

const G<int> Function() evaluatedGenericInferred = p.G.named;
//                                                 ^
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
//                                                   ^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE_FROM_DEFERRED_LIBRARY
// [cfe] Constant evaluation error:

const evaluatedGenericTypeArguments = p.G<int>.named;
//                                    ^
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
//                                      ^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE_FROM_DEFERRED_LIBRARY
//                                       ^
// [cfe] The static type of the explicit instantiation operand must be a generic function type but is 'Type'.

const evaluatedTypeLiteral = p.A;
//                           ^
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
//                             ^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE_FROM_DEFERRED_LIBRARY
// [cfe] Constant evaluation error:

const conditional = true ? 0 : p.A.named;
//                             ^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const conditionalTypeLiteral = true ? 0 : p.A;
//                                        ^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const ifNull = zero ?? p.A.named;
//                     ^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const ifNullTypeLiteral = zero ?? p.A;
//                                ^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const logicalAnd = false && (zero == p.A.named);
//                                   ^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const logicalAndTypeLiteral = false && (zero == p.A);
//                                              ^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const logicalOr = true || (zero == p.A.named);
//                                 ^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const logicalOrTypeLiteral = true || (zero == p.A);
//                                            ^^^
// [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const listElement = [if (false) p.A.named];
//                              ^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_LIST_ELEMENT
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const listElementTypeLiteral = [if (false) p.A];
//                                         ^^^
// [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_LIST_ELEMENT
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const mapValue = {if (false) 0: p.A.named};
//                              ^^^^^^^^^
// [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_MAP_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

const mapValueTypeLiteral = {if (false) 0: p.A};
//                                         ^^^
// [analyzer] COMPILE_TIME_ERROR.NON_CONSTANT_MAP_VALUE
// [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

class FieldInitializer {
  final Object f;

  const FieldInitializer() : f = p.A.named;
  //                             ^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_CONSTANT
  // [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

  const FieldInitializer.typeLiteral() : f = p.A;
  //                                         ^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_CONSTANT
  // [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
}

class AssertInitializer {
  const AssertInitializer(Object x) : assert(x == p.A.named);
  //                                              ^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_CONSTANT
  // [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.

  const AssertInitializer.typeLiteral(Object x) : assert(x == p.A);
  //                                                          ^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_CONSTANT
  // [cfe] 'p' can't be used in a constant expression because it's marked as 'deferred' which means it isn't available until loaded.
}

void main() {}
