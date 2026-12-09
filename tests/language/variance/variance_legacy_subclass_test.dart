// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests subclass usage for type parameters without a variance modifier, which
// are covariant, with superinterfaces whose type parameters have variance
// modifiers.

// SharedOptions=--enable-experiment=variance

import "variance_helper.dart";

class LegacyExtends<X> extends Covariant<X>;
class LegacyImplements<X> implements Covariant<X>;
class LegacyWith<X> with MCovariant<X>;

// Members that a mixin supplies aren't checked against the variance of the type
// parameters of the class that applies the mixin.
mixin LegacyMixin<X> {
  void method(X x) {}
}

class MixinUser<out T> with LegacyMixin<T>;

void main() {
  Covariant<num> legacyExtends = LegacyExtends<int>();
  LegacyImplements<num> legacyImplements = LegacyImplements();
  LegacyWith<num> legacyWith = LegacyWith();
  MixinUser<int>().method(1);
}
