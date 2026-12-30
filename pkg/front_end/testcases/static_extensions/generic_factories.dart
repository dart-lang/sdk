// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class Pair<S, T> {
  final S first;
  final T second;

  new of(this.first, this.second);
}

extension E1<T> on Pair<T, List<T>> {
  factory(T value) => new Pair.of(value, <T>[value]);
  factory positional(T value, [T? other]) =>
      new Pair.of(value, <T>[value, ?other]);
  factory named(T value, {required T other}) =>
      new Pair.of(value, <T>[value, other]);
}

class Box<T> {
  final T value;
  final String name;

  new of(this.value, this.name);
}

extension E2<T extends num> on Box<T> {
  factory bounded(T value) => new Box.of(value, '$T');
}

main() {
  Pair<int, List<int>> unnamed = new Pair(1);
  expect(1, unnamed.first);
  expect(true, unnamed.second is List<int>);

  Pair<int, List<int>> positional = new Pair.positional(1, 2);
  expect(2, positional.second.length);

  Pair<int, List<int>> named = new Pair.named(1, other: 2);
  expect(2, named.second.length);

  expect('int', new Box.bounded(1).name);
}

expect(expected, actual) {
  if (expected != actual) throw 'Expected $expected, actual $actual';
}
