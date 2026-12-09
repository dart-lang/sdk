// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class Invariant<inout T> {}

class OutCovariantVar<out T>(covariant var T x);

class InCovariantVarContra<in T>(covariant var void Function(T) f);

class InoutCovariantVar<inout T>(covariant var T x);

class OutCovariantVarContra<out T>(covariant var void Function(T) f);

class InCovariantVar<in T>(covariant var T x);

class OutCovariantVarInv<out T>(covariant var Invariant<T> x);

class InCovariantVarInv<in T>(covariant var Invariant<T> x);

void test() {}
