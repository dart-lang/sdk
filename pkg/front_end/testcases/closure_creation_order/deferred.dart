// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment
// (https://github.com/dart-lang/language/issues/1536): a function literal
// argument that is deferred by horizontal inference (and any closure nested
// inside it) is created after the invocation's other arguments are evaluated,
// so writes in those arguments don't discard promotions inside it.

f(Object? a, Object? b) => a;

deferredLiteral(int? x) {
  return f(() => x.isEven, x = 0);
}

nestedClosure(int? x) {
  return f(
    () =>
        () => x.isEven,
    x = 0,
  );
}

parenthesizedArgument(int? x) {
  return f((() => x.isEven), x = 0);
}

main() {
  deferredLiteral(null);
  nestedClosure(null);
  parenthesizedArgument(null);
}
