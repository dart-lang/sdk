// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class Contravariant<in T> {}

class Invariant<inout T> {}

class Box<T, in U> {
  void afterFunctionParam(covariant void Function(U) callback, T value) {}

  void afterNamedFunctionParam(
    covariant void Function({required U item}) callback,
    T value,
  ) {}

  void afterInterfaceParam(covariant Contravariant<U> container, T value) {}

  void afterInvariantInterfaceParam(
    Invariant<T> container,
    void Function(T) callback,
  ) {}

  void beforeFunctionParam(T value, covariant void Function(U) callback) {}
}
