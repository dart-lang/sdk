// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// Regression test for https://github.com/dart-lang/sdk/issues/54240.
//
// Verifies that CallSpecializer::ReplaceWithInstanceOf does not expand
// CheckClass cid ranges to neighboring unrelated classes inheriting
// Object._instanceOf when replacing a type test with a constant result.

// VMOptions=--optimization-counter-threshold=100 --no-background-compilation

import 'dart:async';

import 'package:expect/expect.dart';

class A implements Exception {
  String asApiResponse() => 'A';
}

class B extends A {}

// Placed between B and C to also test gap handling between non-adjacent cids.
class X implements Exception {}

class C extends A {}

class Y implements Exception {}

@pragma('vm:never-inline')
void thrower(Object e) => throw e;

@pragma('vm:never-inline')
String catchFalsePositive(Object e) {
  try {
    thrower(e);
    return 'none';
  } on A catch (caught) {
    return caught.asApiResponse();
  } on X {
    return 'X';
  }
}

@pragma('vm:never-inline')
String catchFalseNegative(Object e) {
  try {
    thrower(e);
    return 'none';
  } on A catch (caught) {
    return caught.asApiResponse();
  } on Object {
    return 'other';
  }
}

@pragma('vm:never-inline')
bool isNullableFalsePositive(Object? e) => e is A?;

@pragma('vm:never-inline')
bool isNullableFalseNegative(Object? e) => e is A?;

@pragma('vm:never-inline')
bool isFutureOrFalsePositive(Object? e) => e is FutureOr<A>;

@pragma('vm:never-inline')
Future<String> asyncCatchFalsePositive(Object e) async {
  try {
    await Future.microtask(() => throw e);
    return 'none';
  } on A catch (caught) {
    return caught.asApiResponse();
  } on X {
    return 'X';
  }
}

Future<void> main() async {
  final b = B();
  final c = C();
  final x = X();
  final y = Y();

  // Warm up with two subtypes of A (B and C) so the functions are optimized
  // with polymorphic ICData for Object._instanceOf.
  for (var i = 0; i < 500; i++) {
    final aSub = i.isEven ? b : c;
    final nonA = i.isEven ? x : y;
    Expect.equals('A', catchFalsePositive(aSub));
    Expect.equals('other', catchFalseNegative(nonA));
    Expect.isTrue(isNullableFalsePositive(aSub));
    Expect.isFalse(isNullableFalseNegative(nonA));
    Expect.isTrue(isFutureOrFalsePositive(aSub));
    Expect.equals('A', await asyncCatchFalsePositive(aSub));
  }

  // Test with classes that should NOT match the constant result.
  Expect.equals('X', catchFalsePositive(x));
  Expect.equals('A', catchFalseNegative(b));
  Expect.equals('A', catchFalseNegative(c));
  Expect.isFalse(isNullableFalsePositive(x));
  Expect.isFalse(isNullableFalsePositive(y));
  Expect.isTrue(isNullableFalseNegative(b));
  Expect.isTrue(isNullableFalseNegative(c));
  Expect.isFalse(isFutureOrFalsePositive(x));
  Expect.isFalse(isFutureOrFalsePositive(y));
  Expect.equals('X', await asyncCatchFalsePositive(x));
}
