// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Test that patterns look through type parameter bounds and promotions to
/// find the element type of an `Iterable` or `Stream` in a pattern for-in
/// loop, and the element, key, and value types of a `List` or `Map` matched
/// by a list or map pattern (https://github.com/dart-lang/sdk/issues/65134).

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';
import 'package:expect/static_type_helper.dart';

void forIn_bound<T extends Iterable<int>>(T t) {
  var result = <int>[];
  for (var (x) in t) {
    x.expectStaticType<Exactly<int>>();
    result.add(x);
  }
  Expect.listEquals([1, 2], result);
}

void forIn_promoted<T>(T t) {
  if (t is Iterable<int>) {
    var result = <int>[];
    for (var (x) in t) {
      x.expectStaticType<Exactly<int>>();
      result.add(x);
    }
    Expect.listEquals([1, 2], result);
  } else {
    Expect.fail('Should be an Iterable<int>');
  }
}

void forIn_chainedBound<U extends Iterable<int>, T extends U>(T t) {
  var result = <int>[];
  for (var (x) in t) {
    x.expectStaticType<Exactly<int>>();
    result.add(x);
  }
  Expect.listEquals([1, 2], result);
}

void forIn_collectionElements<T extends Iterable<int>>(T t) {
  var list = [for (var (x) in t) x];
  list.expectStaticType<Exactly<List<int>>>();
  Expect.listEquals([1, 2], list);
  var set = {for (var (x) in t) x};
  set.expectStaticType<Exactly<Set<int>>>();
  Expect.setEquals({1, 2}, set);
  var map = {for (var (x) in t) x: x};
  map.expectStaticType<Exactly<Map<int, int>>>();
  Expect.mapEquals({1: 1, 2: 2}, map);
}

Future<void> awaitFor_bound<T extends Stream<int>>(T t) async {
  var result = <int>[];
  await for (var (x) in t) {
    x.expectStaticType<Exactly<int>>();
    result.add(x);
  }
  Expect.listEquals([1, 2], result);
}

Future<void> awaitFor_promoted<T>(T t) async {
  if (t is Stream<int>) {
    var result = <int>[];
    await for (var (x) in t) {
      x.expectStaticType<Exactly<int>>();
      result.add(x);
    }
    Expect.listEquals([1, 2], result);
  } else {
    Expect.fail('Should be a Stream<int>');
  }
}

Future<void> awaitFor_chainedBound<U extends Stream<int>, T extends U>(
  T t,
) async {
  var result = <int>[];
  await for (var (x) in t) {
    x.expectStaticType<Exactly<int>>();
    result.add(x);
  }
  Expect.listEquals([1, 2], result);
}

Future<void> awaitFor_collectionElements<T extends Stream<int>>(
  T Function() makeStream,
) async {
  var list = [await for (var (x) in makeStream()) x];
  list.expectStaticType<Exactly<List<int>>>();
  Expect.listEquals([1, 2], list);
  var set = {await for (var (x) in makeStream()) x};
  set.expectStaticType<Exactly<Set<int>>>();
  Expect.setEquals({1, 2}, set);
  var map = {await for (var (x) in makeStream()) x: x};
  map.expectStaticType<Exactly<Map<int, int>>>();
  Expect.mapEquals({1: 1, 2: 2}, map);
}

void listPattern_bound<T extends List<int>>(T t) {
  var [x, y] = t;
  x.expectStaticType<Exactly<int>>();
  Expect.equals(1, x);
  Expect.equals(2, y);
  switch (t) {
    case [var a, var b]:
      a.expectStaticType<Exactly<int>>();
      Expect.equals(1, a);
      Expect.equals(2, b);
    default:
      Expect.fail('Should match');
  }
}

void listPattern_promoted<T>(T t) {
  if (t is List<int>) {
    var [x, y] = t;
    x.expectStaticType<Exactly<int>>();
    Expect.equals(1, x);
    Expect.equals(2, y);
  } else {
    Expect.fail('Should be a List<int>');
  }
}

void listPattern_chainedBound<U extends List<int>, T extends U>(T t) {
  var [x, y] = t;
  x.expectStaticType<Exactly<int>>();
  Expect.equals(1, x);
  Expect.equals(2, y);
}

void listPattern_nullableTypeParameter<T extends List<int>>(T? t) {
  switch (t) {
    case [var a, var b]:
      a.expectStaticType<Exactly<int>>();
      Expect.equals(1, a);
      Expect.equals(2, b);
    default:
      Expect.fail('Should match');
  }
}

void listPattern_nullableBound<T extends List<int>?>(T t) {
  switch (t) {
    case [var a, var b]:
      a.expectStaticType<Exactly<int>>();
      Expect.equals(1, a);
      Expect.equals(2, b);
    default:
      Expect.fail('Should match');
  }
}

void mapPattern_bound<T extends Map<String, int>>(T t) {
  var {'a': x} = t;
  x.expectStaticType<Exactly<int>>();
  Expect.equals(1, x);
  switch (t) {
    case {'a': var a}:
      a.expectStaticType<Exactly<int>>();
      Expect.equals(1, a);
    default:
      Expect.fail('Should match');
  }
}

void mapPattern_promoted<T>(T t) {
  if (t is Map<String, int>) {
    var {'a': x} = t;
    x.expectStaticType<Exactly<int>>();
    Expect.equals(1, x);
  } else {
    Expect.fail('Should be a Map<String, int>');
  }
}

void mapPattern_chainedBound<U extends Map<String, int>, T extends U>(T t) {
  var {'a': x} = t;
  x.expectStaticType<Exactly<int>>();
  Expect.equals(1, x);
}

main() {
  forIn_bound([1, 2]);
  forIn_promoted([1, 2]);
  forIn_chainedBound<List<int>, List<int>>([1, 2]);
  forIn_collectionElements([1, 2]);
  listPattern_bound([1, 2]);
  listPattern_promoted([1, 2]);
  listPattern_chainedBound<List<int>, List<int>>([1, 2]);
  listPattern_nullableTypeParameter([1, 2]);
  listPattern_nullableBound([1, 2]);
  mapPattern_bound({'a': 1});
  mapPattern_promoted({'a': 1});
  mapPattern_chainedBound<Map<String, int>, Map<String, int>>({'a': 1});
  asyncTest(() async {
    await awaitFor_bound(Stream.fromIterable([1, 2]));
    await awaitFor_promoted(Stream.fromIterable([1, 2]));
    await awaitFor_chainedBound<Stream<int>, Stream<int>>(
      Stream.fromIterable([1, 2]),
    );
    await awaitFor_collectionElements(() => Stream.fromIterable([1, 2]));
  });
}
