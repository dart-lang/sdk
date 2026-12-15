// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65172.
//
// An `async` or `sync*` override with covariant parameters in a dispatch-table
// selector that merges additional named parameters sorting earlier must agree
// with callers on the selector's parameter layout.

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';
import 'package:expect/variations.dart' as v;

// 1. Original repro from #65172.
abstract class Sink<T> {
  Future<void> put(T value, {bool flag = false});
}

abstract class Labelled {
  Future<void> put(String value, {String? label, bool flag = false});
}

String? observedState;

abstract class Base<T> implements Sink<T> {
  Future<void> run(T value) => put(value, state: 'set');

  @override
  Future<void> put(T value, {String? state, bool flag = false}) async {
    observedState = state;
  }
}

class A extends Base<String> {
  @override
  Future<void> put(String value, {String? state, bool flag = false}) async {
    await super.put(value, state: state, flag: flag);
  }
}

abstract class Mid<T> extends Base<T> {
  @override
  Future<void> put(
    T value, {
    T? label,
    String? state,
    bool flag = false,
  }) async {
    await super.put(value, state: state, flag: flag);
  }
}

class B extends Mid<String> implements Labelled {}

// 2. Mixed sync + async overrides in the same selector (the sync override
// enables multiple entry points on the selector while the async override still
// uses a single normal entry point).
abstract class MixedBase<T> {
  Future<String?> callViaThis(T x, {String? b}) => m(x, b: b);
  Future<String?> m(T x, {String? b});
}

class MixedAsync extends MixedBase<String> {
  @override
  Future<String?> m(String x, {String? b}) async => b;
}

class MixedSync extends MixedBase<String> {
  @override
  Future<String?> m(String x, {String? a, String? b}) => Future.value('$a:$b');
}

// 3. `sync*` generator method in the same situation.
abstract class SyncStarBase {
  Iterable<String?> gen(Object x, {String? b});
}

class SyncStarA implements SyncStarBase {
  @override
  Iterable<String?> gen(covariant String x, {String? b}) sync* {
    yield b;
  }
}

class SyncStarB implements SyncStarBase {
  @override
  Iterable<String?> gen(Object x, {String? a, String? b}) sync* {
    yield '$a:$b';
  }
}

// 4. `async` and `sync*` overrides with differing default values for an
// optional parameter (exercises `defaultValueSentinel` alongside
// `paramInfoForDirectCall`).
abstract class DefaultBase<T> {
  Future<String?> asyncDef(T x, {String? b = 'base'});
  Iterable<String?> syncStarDef(T x, {String? b = 'base'});
}

class DefaultA extends DefaultBase<String> {
  @override
  Future<String?> asyncDef(String x, {String? b = 'asyncA'}) async => b;

  @override
  Iterable<String?> syncStarDef(String x, {String? b = 'syncStarA'}) sync* {
    yield b;
  }
}

class DefaultB extends DefaultBase<String> {
  @override
  Future<String?> asyncDef(String x, {String? a, String? b = 'asyncB'}) async =>
      '$a:$b';

  @override
  Iterable<String?> syncStarDef(
    String x, {
    String? a,
    String? b = 'syncStarB',
  }) sync* {
    yield '$a:$b';
  }
}

Future<void> main() async {
  asyncStart();

  // Case 1: Original repro.
  await A().run('a');
  Expect.equals('set', observedState);

  final Labelled labelled = B();
  await labelled.put('c', label: 'l');
  final Sink<String> sink = A();
  await sink.put('d', flag: true);

  if (v.checkedParameters) {
    final Sink<Object> unsafeSink = A();
    Expect.throwsTypeError(() => unsafeSink.put(123));
  }

  // Case 2: Mixed sync + async in the same selector (checked, unchecked via
  // `this`, and direct calls).
  final Object val = int.parse('1') == 1 ? 'x' : 123;
  final MixedBase<Object> mixed = int.parse('1') == 1
      ? MixedAsync()
      : MixedSync();
  Expect.equals('ok', await mixed.m(val, b: 'ok'));
  final MixedBase<String> mixedThis1 = int.parse('1') == 1
      ? MixedAsync()
      : MixedSync();
  final MixedBase<String> mixedThis2 = int.parse('1') == 0
      ? MixedAsync()
      : MixedSync();
  Expect.equals('viaThis', await mixedThis1.callViaThis('x', b: 'viaThis'));
  Expect.equals(
    'null:viaThis',
    await mixedThis2.callViaThis('x', b: 'viaThis'),
  );
  Expect.equals(null, await MixedAsync().m('x', b: null));
  Expect.equals('direct', await MixedAsync().m('x', b: 'direct'));
  Expect.equals('hi:ok', await MixedSync().m('x', a: 'hi', b: 'ok'));

  if (v.checkedParameters) {
    final MixedBase<Object> badMixed = int.parse('1') == 1
        ? MixedAsync()
        : MixedSync();
    Expect.throwsTypeError(() => badMixed.m(123, b: 'ok'));
  }

  // Case 3: `sync*` generator override.
  final SyncStarBase syncStar = int.parse('1') == 1 ? SyncStarA() : SyncStarB();
  Expect.listEquals(['ok'], syncStar.gen(val, b: 'ok').toList());
  Expect.listEquals([null], SyncStarA().gen('x', b: null).toList());
  Expect.listEquals(['direct'], SyncStarA().gen('x', b: 'direct').toList());
  Expect.listEquals(['hi:null'], SyncStarB().gen(123, a: 'hi').toList());

  if (v.checkedParameters) {
    final SyncStarBase badSyncStar = int.parse('1') == 1
        ? SyncStarA()
        : SyncStarB();
    Expect.throwsTypeError(() => badSyncStar.gen(123, b: 'ok').toList());
  }

  // Case 4: `async` / `sync*` overrides with differing default values.
  final DefaultBase<Object> def1 = int.parse('1') == 1
      ? DefaultA()
      : DefaultB();
  final DefaultBase<Object> def2 = int.parse('1') == 0
      ? DefaultA()
      : DefaultB();
  Expect.equals('asyncA', await def1.asyncDef(val));
  Expect.equals(null, await def1.asyncDef(val, b: null));
  Expect.equals('explicit', await def1.asyncDef(val, b: 'explicit'));
  Expect.equals('null:asyncB', await def2.asyncDef(val));
  Expect.equals('asyncA', await DefaultA().asyncDef('x'));
  Expect.equals(null, await DefaultA().asyncDef('x', b: null));
  Expect.equals('direct', await DefaultA().asyncDef('x', b: 'direct'));
  Expect.equals('hi:asyncB', await DefaultB().asyncDef('x', a: 'hi'));

  Expect.listEquals(['syncStarA'], def1.syncStarDef(val).toList());
  Expect.listEquals([null], def1.syncStarDef(val, b: null).toList());
  Expect.listEquals([
    'explicit',
  ], def1.syncStarDef(val, b: 'explicit').toList());
  Expect.listEquals(['null:syncStarB'], def2.syncStarDef(val).toList());
  Expect.listEquals(['syncStarA'], DefaultA().syncStarDef('x').toList());
  Expect.listEquals([null], DefaultA().syncStarDef('x', b: null).toList());
  Expect.listEquals([
    'direct',
  ], DefaultA().syncStarDef('x', b: 'direct').toList());
  Expect.listEquals([
    'hi:syncStarB',
  ], DefaultB().syncStarDef('x', a: 'hi').toList());

  if (v.checkedParameters) {
    Expect.throwsTypeError(() => def1.asyncDef(123));
    Expect.throwsTypeError(() => def1.syncStarDef(123).toList());
  }

  asyncEnd();
}
