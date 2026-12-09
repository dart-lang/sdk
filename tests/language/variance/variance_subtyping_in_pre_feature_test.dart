// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Subtyping in a pre-feature library respects the variance modifiers of
// imported types.

// SharedOptions=--enable-experiment=variance

// @dart=3.0

import "package:expect/expect.dart";

import "variance_helper.dart";

void main() {
  Contravariant<int> contravariantFromNum = Contravariant<num>();

  Object contraInt = Contravariant<int>();
  Expect.isFalse(contraInt is Contravariant<num>);

  Object contraNum = Contravariant<num>();
  Expect.isTrue(contraNum is Contravariant<int>);

  Object invariantInt = Invariant<int>();
  Expect.isFalse(invariantInt is Invariant<num>);
}
