// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Test that when the return type of an `async*` function literal is
/// inferred, a `yield*` whose operand has a type parameter type (or promoted
/// type parameter type) bounded by a `Stream` contributes the bound's element
/// type (https://github.com/dart-lang/sdk/issues/65134).

import 'dart:async';

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';
import 'package:expect/static_type_helper.dart';

Future<void> bound<T extends Stream<int>>(T Function() makeStream) async {
  var g = () async* {
    yield* makeStream();
  };
  g.expectStaticType<Exactly<Stream<int> Function()>>();
  Expect.listEquals([1, 2], await g().toList());
}

Future<void> subtypeBound<T extends StreamView<int>>(
  T Function() makeStream,
) async {
  var g = () async* {
    yield* makeStream();
  };
  g.expectStaticType<Exactly<Stream<int> Function()>>();
  Expect.listEquals([1, 2], await g().toList());
}

Future<void> promoted<T>(T t) async {
  if (t is Stream<int>) {
    var g = () async* {
      yield* t;
    };
    g.expectStaticType<Exactly<Stream<int> Function()>>();
    Expect.listEquals([1, 2], await g().toList());
  } else {
    Expect.fail('Should be a Stream<int>');
  }
}

Future<void> chainedBound<U extends Stream<int>, T extends U>(
  T Function() makeStream,
) async {
  var g = () async* {
    yield* makeStream();
  };
  g.expectStaticType<Exactly<Stream<int> Function()>>();
  Expect.listEquals([1, 2], await g().toList());
}

main() {
  asyncTest(() async {
    await bound(() => Stream.fromIterable([1, 2]));
    await subtypeBound(() => StreamView(Stream.fromIterable([1, 2])));
    await promoted(Stream.fromIterable([1, 2]));
    await chainedBound<Stream<int>, Stream<int>>(
      () => Stream.fromIterable([1, 2]),
    );
  });
}
