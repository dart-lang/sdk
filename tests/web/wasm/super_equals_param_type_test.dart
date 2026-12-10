// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart';

// Each base class is abstract and its subclass overrides `operator ==`, so the
// base `operator ==` is not in the dispatch table and is only called directly
// via `super ==`.

// Superclass `operator ==` with a nullable parameter (`Object?`).
abstract class NullableParamBase {
  final int id;
  NullableParamBase(this.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(Object? other) {
    final result = other is NullableParamBase && other.id == id;
    // Also check reassigning a nullable parameter to `null` inside the body.
    other = null;
    return result && other == null;
  }
}

class NullableParamSub extends NullableParamBase {
  NullableParamSub(super.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(Object? other) => false;

  @pragma('wasm:never-inline')
  bool checkSuper(Object? other) => super == other;
}

// Superclass `operator ==` with a `dynamic` parameter.
abstract class DynamicParamBase {
  final int id;
  DynamicParamBase(this.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(dynamic other) =>
      other is DynamicParamBase && other.id == id;
}

class DynamicParamSub extends DynamicParamBase {
  DynamicParamSub(super.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(dynamic other) => false;

  @pragma('wasm:never-inline')
  bool checkSuper(Object? other) => super == other;
}

// Superclass `operator ==` whose parameter TFA can infer as unboxed `int`.
abstract class UnboxedParamBase {
  final int id;
  UnboxedParamBase(this.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(Object other) => other is int && other == id;
}

class UnboxedParamSub extends UnboxedParamBase {
  UnboxedParamSub(super.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(Object other) => false;

  @pragma('wasm:never-inline')
  bool checkSuper(int? other) => super == other;
}

// Superclass `operator ==(Object? other)` called only with `int?` (TFA infers
// nullable `int?`, which dart2wasm narrows to unboxed `int`).
abstract class NullableUnboxedParamBase {
  final int id;
  NullableUnboxedParamBase(this.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(Object? other) => other is int && other == id;
}

class NullableUnboxedParamSub extends NullableUnboxedParamBase {
  NullableUnboxedParamSub(super.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(Object? other) => false;

  @pragma('wasm:never-inline')
  bool checkSuper(int? other) => super == other;
}

// Covariant `operator ==(covariant int other)` called only with `int?` (TFA
// infers nullable `int?`, so the checked/unchecked entries and shared body all
// narrow it to unboxed `int`).
class CovariantInt {
  final int id;
  CovariantInt(this.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(covariant int other) => other == id;
}

class CovariantIntSub extends CovariantInt {
  CovariantIntSub(super.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(covariant int other) => false;

  @pragma('wasm:never-inline')
  bool checkSuper(int? other) => super == other;
}

// Covariant `operator ==(covariant int other)` also called with a non-int via
// `Object` so the checked entry cannot skip the runtime type check.
class CovariantIntChecked {
  final int id;
  CovariantIntChecked(this.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(covariant int other) => other == id;
}

class CovariantIntCheckedSub extends CovariantIntChecked {
  CovariantIntCheckedSub(super.id);

  @override
  @pragma('wasm:never-inline')
  bool operator ==(covariant int other) => false;

  @pragma('wasm:never-inline')
  bool checkSuper(int? other) => super == other;
}

@pragma('wasm:never-inline')
bool dynamicEquals(Object a, Object? b) => a == b;

void main() {
  final a = NullableParamSub(int.parse('1'));
  final b = NullableParamSub(int.parse('1'));
  final c = NullableParamSub(int.parse('2'));
  Expect.isFalse(a.checkSuper(null));
  Expect.isTrue(a.checkSuper(b));
  Expect.isFalse(a.checkSuper(c));

  final d1 = DynamicParamSub(int.parse('1'));
  final d2 = DynamicParamSub(int.parse('1'));
  final d3 = DynamicParamSub(int.parse('2'));
  Expect.isFalse(d1.checkSuper(null));
  Expect.isTrue(d1.checkSuper(d2));
  Expect.isFalse(d1.checkSuper(d3));

  final u = UnboxedParamSub(int.parse('42'));
  final int? maybeInt = int.parse('1') == 1 ? int.parse('42') : null;
  final int? maybeNull = int.parse('1') == 2 ? int.parse('42') : null;
  Expect.isFalse(u.checkSuper(null));
  Expect.isFalse(u.checkSuper(maybeNull));
  Expect.isTrue(u.checkSuper(maybeInt));
  Expect.isFalse(u.checkSuper(int.parse('7')));

  final nu = NullableUnboxedParamSub(int.parse('42'));
  Expect.isFalse(nu.checkSuper(null));
  Expect.isFalse(nu.checkSuper(maybeNull));
  Expect.isTrue(nu.checkSuper(maybeInt));
  Expect.isFalse(nu.checkSuper(int.parse('7')));

  final cov = CovariantInt(int.parse('42'));
  Expect.isFalse(cov == maybeNull);
  Expect.isTrue(cov == maybeInt);
  Expect.isFalse(cov == int.parse('7'));

  final covSub = CovariantIntSub(int.parse('42'));
  Expect.isFalse(covSub.checkSuper(null));
  Expect.isFalse(covSub.checkSuper(maybeNull));
  Expect.isTrue(covSub.checkSuper(maybeInt));
  Expect.isFalse(covSub.checkSuper(int.parse('7')));

  final covChecked = CovariantIntChecked(int.parse('42'));
  Expect.isFalse(dynamicEquals(covChecked, null));
  Expect.isTrue(dynamicEquals(covChecked, maybeInt));
  Expect.isFalse(dynamicEquals(covChecked, int.parse('7')));
  Expect.throwsTypeError(() => dynamicEquals(covChecked, 'not an int'));

  final covCheckedSub = CovariantIntCheckedSub(int.parse('42'));
  Expect.isFalse(covCheckedSub.checkSuper(null));
  Expect.isFalse(covCheckedSub.checkSuper(maybeNull));
  Expect.isTrue(covCheckedSub.checkSuper(maybeInt));
  Expect.isFalse(covCheckedSub.checkSuper(int.parse('7')));
}
