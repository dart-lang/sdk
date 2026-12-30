// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Generative constructors of enums can't be redirected to. There should be no
// other errors, even if the types also don't match.

abstract class C {
  factory C.toNamed() = E.named;
  factory C.toNamedWithParameter(int value) = E.named;
  factory C.toUnnamed() = E;
  factory C.toFactory() = E.create;
}

enum E {
  element.named();

  const E();
  const E.named();

  factory E.create() => element;
  factory E.toNamed() = E.named;
  factory E.toNamedWithParameter(int value) = E.named;
}
