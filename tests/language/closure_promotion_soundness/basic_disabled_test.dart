// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The same tests as in `basic_test.dart`, but at a language version where
// neither the `closure-promotion-soundness` experiment
// (https://github.com/dart-lang/language/issues/4778) nor the
// `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) is enabled. This locks in
// the behavior from before these features: on entry to a closure, any variable
// written anywhere in the enclosing function is demoted, but inside the
// closure, a non-final variable can be promoted even if it might be written
// after the closure is created (as long as no closure writes to it). Some of
// these promotions are unsound (see `syncStarMoveNext` and `syncCompleter`).

// @dart=3.15

import 'dart:async';

import 'package:expect/static_type_helper.dart';

final List<Function> registered = [];

void register(Function f) {
  registered.add(f);
}

Iterator<int>? it;

class Box {
  final int? _value;
  Box(this._value);
}

void writeAfterClosure(int? i) {
  register(() {
    if (i != null) {
      // Promoted, even though the write is after the closure is created.
      i.expectStaticType<Exactly<int>>();
    }
  });
  i = null;
}

Future<void> writeAfterAwait(int? i, Future<void> ready) async {
  register(() {
    if (i != null) {
      i.expectStaticType<Exactly<int>>();
    }
  });
  await ready;
  i = null;
}

Future<void> writeBeforeAwait(int? i, Future<void> ready) async {
  register(() {
    if (i != null) {
      // Promoted, even though the write is after the closure is created.
      i.expectStaticType<Exactly<int>>();
    }
  });
  i = null;
  await ready;
}

Future<void> writeBeforeAwaitInLoop(
  int? i,
  bool Function() b,
  Future<void> ready,
) async {
  while (b()) {
    register(() {
      if (i != null) {
        // Promoted, even though the write is after the closure is created.
        i.expectStaticType<Exactly<int>>();
      }
    });
    i = null;
    await ready;
  }
}

Future<void> variableDeclaredInLoop(
  bool Function() b,
  Future<void> ready,
) async {
  while (b()) {
    int? i = 0;
    register(() {
      if (i != null) {
        // Promoted, even though the write is after the closure is created.
        i.expectStaticType<Exactly<int>>();
      }
    });
    i = null;
    await ready;
  }
}

Future<void> writeBeforeClosure(int? i, Future<void> ready) async {
  i ??= 0;
  // `i` is written in the enclosing function, so it's demoted on entry to the
  // closure, even though the write precedes the closure.
  register(() => i.expectStaticType<Exactly<int?>>());
  await ready;
}

Future<void> lateFinal(int? Function() compute, Future<void> ready) async {
  late final int? i;
  register(() {
    if (i != null) {
      // Promoted, even though the write is after the closure is created.
      i.expectStaticType<Exactly<int>>();
    }
  });
  await ready;
  i = compute();
}

Future<void> privateField(Box b, Box other, Future<void> ready) async {
  register(() {
    if (b._value != null) {
      b._value.expectStaticType<Exactly<int>>();
    }
    if (b case Box(_value: var v?)) {
      // `v` is a fresh variable bound by the pattern.
      v.expectStaticType<Exactly<int>>();
    }
    // The cascade target is evaluated only once, so the promotion of
    // `_value` by `!` in the first cascade section still applies in the
    // second.
    b
      .._value!
      .._value.expectStaticType<Exactly<int>>();
  });
  b = other;
}

void patternScrutinee(Object o, Object other) {
  register(() {
    if (o case int()) {
      o.expectStaticType<Exactly<int>>();
    }
    switch (o) {
      case int():
        o.expectStaticType<Exactly<int>>();
      default:
    }
  });
  o = other;
}

void lateInitializer(int? i) {
  late int? j = i != null ? i.expectStaticType<Exactly<int>>() : null;
  i = null;
  j;
}

void localFunction(int? i) {
  void f() {
    if (i != null) {
      i.expectStaticType<Exactly<int>>();
    }
  }

  register(f);
  i = null;
}

Future<void> writeAfterAwaitFor(int? i, Stream<int> s) async {
  register(() {
    if (i != null) {
      i.expectStaticType<Exactly<int>>();
    }
  });
  await for (var _ in s) {}
  i = null;
}

Future<void> writeInAwaitForBody(int? i, Stream<int> s) async {
  register(() {
    if (i != null) {
      i.expectStaticType<Exactly<int>>();
    }
  });
  await for (var _ in s) {
    i = null;
  }
}

Future<void> awaitForElement(int? i, Stream<int> s) async {
  register(() {
    if (i != null) {
      i.expectStaticType<Exactly<int>>();
    }
  });
  [await for (var e in s) e];
  i = null;
}

Iterable<int> syncStarMoveNext() sync* {
  int? i = 0;
  register(() {
    if (i != null) {
      it!.moveNext(); // Resumes `syncStarMoveNext`, which sets `i` to `null`.
      // Unsoundly promoted.
      i.expectStaticType<Exactly<int>>();
    }
  });
  yield 1;
  i = null;
  yield 2;
}

Future<void> syncCompleter(Completer<void> completer) async {
  int? i = 0;
  register(() {
    if (i != null) {
      if (!completer.isCompleted) completer.complete(null);
      // Unsoundly promoted: completing the completer synchronously resumes
      // `syncCompleter`, which sets `i` to `null`.
      i.expectStaticType<Exactly<int>>();
    }
  });
  await completer.future;
  i = null;
}

Future<void> suspensionInNestedClosure(int? i, Future<void> ready) async {
  register(() {
    if (i != null) {
      // Promoted, even though the write is after the closure is created.
      i.expectStaticType<Exactly<int>>();
    }
  });
  register(() async {
    await ready;
  });
  i = null;
}

void localVariableOfAsyncClosure(Future<void> ready) {
  register(() async {
    int? i = 0;
    register(() {
      if (i != null) {
        i.expectStaticType<Exactly<int>>();
      }
    });
    await ready;
    i = null;
  });
}

Future<void> writeInLaterArm(int? i, bool b, Future<void> ready) async {
  if (b) {
    register(() {
      if (i != null) {
        // Promoted (the write can't execute after the closure is created
        // anyway).
        i.expectStaticType<Exactly<int>>();
      }
    });
    await ready;
  } else {
    i = null;
  }
}

Future<void> awaitInLaterArm(int? i, bool b, Future<void> ready) async {
  if (b) {
    register(() {
      if (i != null) {
        // Promoted, even though the write is after the closure is created.
        i.expectStaticType<Exactly<int>>();
      }
    });
  } else {
    await ready;
  }
  i = null;
}

main() async {
  writeAfterClosure(0);
  await writeAfterAwait(0, Future.value());
  await writeBeforeAwait(0, Future.value());
  var count = 0;
  await writeBeforeAwaitInLoop(0, () => count++ < 2, Future.value());
  count = 0;
  await variableDeclaredInLoop(() => count++ < 2, Future.value());
  await writeBeforeClosure(null, Future.value());
  await lateFinal(() => 0, Future.value());
  await privateField(Box(0), Box(null), Future.value());
  patternScrutinee(0, 'a');
  lateInitializer(0);
  localFunction(0);
  await writeAfterAwaitFor(0, Stream.fromIterable([1, 2]));
  await writeInAwaitForBody(0, Stream.fromIterable([1, 2]));
  await awaitForElement(0, Stream.fromIterable([1, 2]));
  syncStarMoveNext().toList();
  await syncCompleter(Completer<void>.sync()..complete());
  await suspensionInNestedClosure(0, Future.value());
  localVariableOfAsyncClosure(Future.value());
  await writeInLaterArm(0, true, Future.value());
  await writeInLaterArm(0, false, Future.value());
  await awaitInLaterArm(0, true, Future.value());
  await awaitInLaterArm(0, false, Future.value());
}
