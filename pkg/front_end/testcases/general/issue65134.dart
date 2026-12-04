// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

// Bounded type parameters whose bounds are `Iterable`, `Stream`, `List`,
// `Set`, or `Map` types should be looked through when finding supertype
// instantiations.

Iterable<int> yieldStarSync<T extends Iterable<int>>(T t) sync* {
  yield* t;
}

Stream<int> yieldStarAsync<T extends Stream<int>>(T t) async* {
  yield* t;
}

Iterable<int> yieldStarSyncPromoted<T>(T t) sync* {
  if (t is Iterable<int>) {
    yield* t;
  }
}

void inferredYieldStar<T extends Iterable<int>, S extends Stream<int>>(
  T t,
  S s,
) {
  var g1 = () sync* {
    yield* t;
  };
  var g2 = () async* {
    yield* s;
  };
}

Future<void> awaitFor<T extends Stream<int>>(T t) async {
  await for (int x in t) {}
  await for (var (x) in t) {}
}

void forIn<T extends Iterable<int>>(T t) {
  for (int x in t) {}
  for (var (x) in t) {}
}

void patterns<L extends List<int>, M extends Map<String, int>>(L l, M m) {
  var [a] = l;
  var {'key': b} = m;
}

void setOrMap<S extends Set<int>, I extends Iterable<int>,
    M extends Map<String, int>>(S? s, I? i, M? m) {
  var s2 = s ?? {};
  var i2 = i ?? {};
  var m2 = m ?? {};
}

main() {}
