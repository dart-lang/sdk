// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65156
//
// A structural type parameter `T extends U` where `U extends Never` must
// normalize to `Never`, in both constant evaluation and runtime `Type`
// objects.

import 'package:expect/expect.dart';

typedef A = void Function<U extends Never, T extends U>(T);
typedef B = void Function<U extends Never, T extends Never>(Never);
typedef F<R, P> = R Function(P);

class Chk {
  const new(bool b) : assert(b);
}

void main() {
  // Check constant evaluation and canonicalization (also exercises analyzer).
  const Chk(A == B);
  const Chk(identical(A, B));
  const Chk(List<A> == List<B>);
  const Chk(F<A, A> == F<B, B>);

  // Check both direct `==` (which CFE may constant-fold) and `Expect.equals`.
  Expect.isTrue(A == B);
  Expect.equals(B, A);
  Expect.equals(List<B>, List<A>);
  Expect.equals(F<B, B>, F<A, A>);
}
