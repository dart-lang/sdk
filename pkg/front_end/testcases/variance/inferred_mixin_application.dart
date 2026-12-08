// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

class LegacyCovariant<T> {}

class Covariant<out T> {}

class Contravariant<in T> {}

class Box<out T> {}

mixin MInvariantOnLegacyCovariant<inout T> on LegacyCovariant<T> {}

mixin MInvariantOnCovariant<inout T> on Covariant<T> {}

mixin MInvariantOnContravariant<inout T> on Contravariant<T> {}

mixin MProvidesBoundFunction<inout T> on Covariant<T>
    implements Box<void Function<S extends T>()> {}

mixin MOnBox<out T> on Box<T> {}

class InferredLegacy<X> extends LegacyCovariant<X>
    with MInvariantOnLegacyCovariant {}

class InferredOut<out X> extends LegacyCovariant<X>
    with MInvariantOnLegacyCovariant {}

class InferredOutCovariant<out X> extends Covariant<X>
    with MInvariantOnCovariant {}

class InferredIn<in X> extends Contravariant<X>
    with MInvariantOnContravariant {}

class InferredInout<inout X> extends Covariant<X> with MInvariantOnCovariant {}

class NamedInferredOut<out X> = Covariant<X> with MInvariantOnCovariant;

class InferredFutureOrOut<out X> extends Covariant<FutureOr<X>>
    with MInvariantOnCovariant {}

class InferredChainedBoundFunctionOut<out X> extends Covariant<X>
    with MProvidesBoundFunction, MOnBox {}

void test() {}
