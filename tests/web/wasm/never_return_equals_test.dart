// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart';

abstract class ThrowingEqualsBase {
  @override
  @pragma('wasm:never-inline')
  Never operator ==(Object other) => throw UnsupportedError('base ==');
}

class ThrowingEqualsSub extends ThrowingEqualsBase {
  @override
  @pragma('wasm:never-inline')
  Never operator ==(Object other) => throw StateError('sub ==');

  @pragma('wasm:never-inline')
  bool checkSuperEqualsNullable(Object? other) => super == other;

  @pragma('wasm:never-inline')
  bool checkSuperEqualsNonNullable(Object other) => super == other;
}

class NormalEquals {
  final int id;
  NormalEquals(this.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(Object other) => other is NormalEquals && other.id == id;
}

void main() {
  final sub = ThrowingEqualsSub();
  final normal1 = NormalEquals(int.parse('1'));
  final normal2 = NormalEquals(int.parse('1'));

  // `super == other` targeting an abstract superclass's `Never operator ==`.
  Expect.isFalse(sub.checkSuperEqualsNullable(null));
  Expect.throwsUnsupportedError(() => sub.checkSuperEqualsNullable(sub));
  Expect.throwsUnsupportedError(() => sub.checkSuperEqualsNonNullable(sub));

  // Direct `==` calls on `ThrowingEqualsSub` (non-nullable and nullable).
  final ThrowingEqualsSub? maybeSub = int.parse('1') == 1 ? sub : null;
  final ThrowingEqualsSub? maybeSubNull = int.parse('1') == 2 ? sub : null;
  final Object? maybeNull = int.parse('1') == 1 ? null : normal1;
  final Object? maybeNormal = int.parse('1') == 1 ? normal1 : null;
  Expect.isFalse(maybeSub == null);
  Expect.isFalse(sub == maybeNull);
  Expect.isTrue(maybeSubNull == maybeNull);
  Expect.isFalse(maybeSubNull == maybeNormal);
  Expect.throwsStateError(() => sub == normal1);
  Expect.throwsStateError(() => maybeSub == normal1);
  Expect.throwsStateError(() => maybeSub == maybeNormal);

  // Polymorphic `==` in the same selector must still return unboxed `bool`.
  final objects = <Object>[normal1, sub];
  Expect.isTrue(objects[0] == normal2);
  Expect.throwsStateError(() => objects[1] == normal2);
}
