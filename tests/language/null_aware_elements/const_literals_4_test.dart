// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// `==` on constant records compares the fields.
//
// See https://github.com/dart-lang/sdk/issues/65101.

class ConstAssert {
  const ConstAssert(bool ok) : assert(ok);
}

const pair = (1, 2);
const pair2 = (1, 2);
const named = (a: 1, b: 2);
const named2 = (b: 2, a: 1);

void main() {
  const ConstAssert(pair == (1, 2));
  const ConstAssert(named == (b: 2, a: 1));
  const ConstAssert(pair != (1, 3));
  const ConstAssert(pair == pair2);
  const ConstAssert(named == named2);
  const ConstAssert((1, 2) == (1, 2));
  const ConstAssert((1, 2) != (1, 3));
  const ConstAssert((a: 1, b: 2) == (b: 2, a: 1));
  const ConstAssert((a: 1, b: 2) != (b: 1, a: 2));
}
