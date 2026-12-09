// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart';

class Base {
  @pragma('wasm:never-inline')
  int getValue() => 42;

  @pragma('wasm:never-inline')
  bool getFlag() => true;

  @pragma('wasm:never-inline')
  String getString() => 'hello';
}

class NeverSub extends Base {
  @override
  @pragma('wasm:never-inline')
  Never getValue() => throw UnsupportedError('no value');

  @override
  @pragma('wasm:never-inline')
  Never getFlag() => throw StateError('no flag');

  @override
  @pragma('wasm:never-inline')
  Never getString() => throw UnsupportedError('no string');
}

class NormalEquals {
  final int id;
  NormalEquals(this.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(Object other) => other is NormalEquals && other.id == id;
}

class ThrowingEquals {
  @override
  @pragma('wasm:never-inline')
  Never operator ==(Object other) => throw StateError('throwing ==');
}

void main() {
  final objects = <Base>[Base(), NeverSub()];
  Expect.equals(42, objects[0].getValue());
  Expect.throwsUnsupportedError(() => objects[1].getValue());
  Expect.isTrue(objects[0].getFlag());
  Expect.throwsStateError(() => objects[1].getFlag());
  Expect.equals('hello', objects[0].getString());
  Expect.throwsUnsupportedError(() => objects[1].getString());

  // Polymorphic `==` in the same selector must still return unboxed `bool`.
  final normal1 = NormalEquals(int.parse('1'));
  final normal2 = NormalEquals(int.parse('1'));
  final equalsObjects = <Object>[normal1, ThrowingEquals()];
  Expect.isTrue(equalsObjects[0] == normal2);
  Expect.throwsStateError(() => equalsObjects[1] == normal2);
}
