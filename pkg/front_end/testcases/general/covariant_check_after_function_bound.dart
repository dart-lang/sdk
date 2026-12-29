// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class Legacy<T> {
  void afterFunctionBound(
    void Function<X extends T>() first,
    void Function(T) second,
  ) {}

  void afterTypeParamBoundToParam<X extends void Function<Y extends T>()>(
    void Function(T) second,
  ) {}

  void afterTypeParamBoundToBound<
    X extends void Function<Y extends T>(),
    Z extends void Function(T)
  >() {}
}
