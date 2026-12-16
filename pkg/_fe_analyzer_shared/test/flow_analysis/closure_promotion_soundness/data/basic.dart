// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-promotion-soundness" experiment
// (https://github.com/dart-lang/language/issues/4778), with the
// "closure-creation-order" experiment enabled: inside a closure, a non-final
// variable can't be promoted if it might be written after the closure is
// created.

void register(void Function() f) {}

Iterator<int>? it;

void writeAfterClosure(int? i) {
  register(() {
    if (i != null) {
      i; // unpromoted (later write)
    }
  });
  i = null;
}

Future<void> writeAfterAwait(int? i, Future<void> ready) async {
  register(() {
    if (i != null) {
      i; // unpromoted (later write)
    }
  });
  await ready;
  i = null;
}

Future<void> writeBeforeAwait(int? i, Future<void> ready) async {
  register(() {
    if (i != null) {
      i; // unpromoted (later write)
    }
  });
  i = null;
  await ready;
}

Future<void> writeBeforeClosure(int? i, Future<void> ready) async {
  i ??= 0;
  register(() {
    if ( /*int*/ i != null) {
      /*int*/
      i;
    }
  });
  await ready;
}

void lateFinal(int? Function() compute) {
  late final int? i;
  register(() {
    if (i != null) {
      /*int*/
      i;
    }
  });
  i = compute();
}

void patternScrutinee(Object o, Object other) {
  register(() {
    if (o case int()) {
      o; // unpromoted (later write)
    }
  });
  o = other;
}

void lateInitializer(int? i) {
  late Object? j = i != null ? i : 0; // second `i` unpromoted (later write)
  i = null;
  j;
}

Future<void> writeAfterAwaitFor(int? i, Stream<int> s) async {
  register(() {
    if (i != null) {
      i; // unpromoted (later write)
    }
  });
  await for (var _ in s) {}
  i = null;
}

Iterable<int> syncStar() sync* {
  int? i = 0;
  register(() {
    if (i != null) {
      it!.moveNext();
      i; // unpromoted (later write)
    }
  });
  yield 1;
  i = null;
  yield 2;
}

Future<void> variableDeclaredInLoop(bool b, Future<void> ready) async {
  while (b) {
    int? i = 0;
    register(() {
      if (i != null) {
        i; // unpromoted (later write)
      }
    });
    i = null;
    await ready;
  }
}
