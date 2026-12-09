// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Test that an ambiguous set or map literal (`{}`) is disambiguated using the
/// bound of a type parameter type in its context
/// (https://github.com/dart-lang/sdk/issues/65134).

import 'dart:async';

import 'package:expect/expect.dart';
import 'package:expect/static_type_helper.dart';

void setBound<T extends Set<int>>(T? t) {
  var s = t ?? {};
  s.expectStaticType<Exactly<Set<dynamic>>>();
  Expect.type<Set<dynamic>>(s);
}

void iterableBound<T extends Iterable<int>>(T? t) {
  var s = t ?? {};
  Expect.type<Set<dynamic>>(s);
}

void mapBound<T extends Map<String, int>>(T? t) {
  var s = t ?? {};
  s.expectStaticType<Exactly<Map<dynamic, dynamic>>>();
  Expect.type<Map<dynamic, dynamic>>(s);
}

void futureOrOfBound<T extends Set<int>>(FutureOr<T>? t) {
  var s = t ?? {};
  Expect.type<Set<dynamic>>(s);
}

void chainedBound<U extends Set<int>, T extends U>(T? t) {
  var s = t ?? {};
  s.expectStaticType<Exactly<Set<dynamic>>>();
  Expect.type<Set<dynamic>>(s);
}

bool constPattern<T extends Set<dynamic>>(T t) {
  switch (t) {
    case const {}:
      return true;
    default:
      return false;
  }
}

main() {
  setBound(null);
  iterableBound(null);
  mapBound(null);
  futureOrOfBound<Set<int>>(null);
  chainedBound<Set<int>, Set<int>>(null);
  Expect.isTrue(constPattern(const <dynamic>{}));
}
