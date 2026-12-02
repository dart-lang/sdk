// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Constant maps with the same entries in a different order are different
// objects.
//
// See https://github.com/dart-lang/sdk/issues/65094.

import 'package:expect/expect.dart';

class ConstAssert {
  const ConstAssert(bool ok) : assert(ok);
}

const ab = {1: 1, 2: 2};
const ba = {2: 2, 1: 1};

void main() {
  const ConstAssert(!identical(ab, ba));
  Expect.isFalse(identical(ab, ba));
  Expect.listEquals([1, 2], ab.keys.toList());
  Expect.listEquals([2, 1], ba.keys.toList());

  // Different objects are not duplicate elements or keys.
  Expect.equals(2, const {ab, ba}.length);
  Expect.equals(2, const {ab: 1, ba: 1}.length);
}
