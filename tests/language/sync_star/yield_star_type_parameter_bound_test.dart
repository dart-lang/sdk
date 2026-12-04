// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Test that when the return type of a `sync*` function literal is inferred,
/// a `yield*` whose operand has a type parameter type (or promoted type
/// parameter type) bounded by an `Iterable` contributes the bound's element
/// type (https://github.com/dart-lang/sdk/issues/65134).

import 'package:expect/expect.dart';
import 'package:expect/static_type_helper.dart';

void bound<T extends Iterable<int>>(T t) {
  var g = () sync* {
    yield* t;
  };
  g.expectStaticType<Exactly<Iterable<int> Function()>>();
  Expect.listEquals([1, 2], g().toList());
}

void subtypeBound<T extends List<int>>(T t) {
  var g = () sync* {
    yield* t;
  };
  g.expectStaticType<Exactly<Iterable<int> Function()>>();
  Expect.listEquals([1, 2], g().toList());
}

void promoted<T>(T t) {
  if (t is Iterable<int>) {
    var g = () sync* {
      yield* t;
    };
    g.expectStaticType<Exactly<Iterable<int> Function()>>();
    Expect.listEquals([1, 2], g().toList());
  } else {
    Expect.fail('Should be an Iterable<int>');
  }
}

void chainedBound<U extends Iterable<int>, T extends U>(T t) {
  var g = () sync* {
    yield* t;
  };
  g.expectStaticType<Exactly<Iterable<int> Function()>>();
  Expect.listEquals([1, 2], g().toList());
}

main() {
  bound([1, 2]);
  subtypeBound([1, 2]);
  promoted([1, 2]);
  chainedBound<List<int>, List<int>>([1, 2]);
}
