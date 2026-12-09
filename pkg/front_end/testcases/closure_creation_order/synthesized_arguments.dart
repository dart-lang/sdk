// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment
// (https://github.com/dart-lang/language/issues/1536): the CFE lowers these
// constructs to invocations with synthesized argument lists, and infers a
// function literal operand as a deferred argument. They aren't syntactic
// argument lists, so the deferral isn't reported to flow analysis (which loses
// no precision, since each of them has a single argument).

extension Ext on int {
  int operator +(Object? o) => 0;
}

class A {
  int operator [](Object? o) => 0;
  int operator +(Object? o) => 0;
}

class B extends A {
  superIndex(int? x) {
    return super[() => x];
  }

  superEquals(int? x) {
    return super == (() => x);
  }

  superPlus(int? x) {
    return super + (() => x);
  }
}

explicitExtensionOperator(int i, int? x) {
  return Ext(i) + (() => x);
}

main() {
  B()
    ..superIndex(null)
    ..superEquals(null)
    ..superPlus(null);
  explicitExtensionOperator(0, null);
}
