// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that a constant constructor tear-off written as a dot shorthand is
// identical to the tear-off of the same constructor with the class name.

import 'package:expect/expect.dart';

const Object explicit = Object.new;
const Object shorthand = .new;

const isIdentical = identical(explicit, shorthand);
const isEqual = explicit == shorthand;

class Check {
  const Check()
    : assert(identical(Object.new, shorthand)),
      assert(explicit == shorthand);
}

void main() {
  Expect.isTrue(isIdentical);
  Expect.isTrue(isEqual);
  Expect.identical(explicit, shorthand);
  Expect.isNotNull(const Check());
}
