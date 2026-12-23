// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// dart2wasmOptions=--enable-deferred-loading

import '' deferred as d1;
import '' deferred as d2;

import 'package:expect/expect.dart';

const _shortConst = 'hello_world';
const _shortMainShared = 'main_shared';
const _shortSurrogate = '\uD800';
const _shortSurrogateMain = '\uD801';
const _shortSurrogatePair = '\u{1F600}';
const _shortProto = '__proto__';
const _shortCtor = 'constructor';
const _shortSingleD1 = 'only_in_d1';
const _longConst =
    'this_is_a_long_string_constant_that_exceeds_the_deduplication_'
    'threshold_so_it_stays_shared_in_a_single_deferred_module_'
    'across_multiple_deferred_imports_for_testing_purposes';

class _Holder {
  final String s;
  const _Holder(this.s);
}

const _holderD1 = _Holder(_shortConst);

@pragma('wasm:never-inline')
String getShortD1() => _shortConst;

@pragma('wasm:never-inline')
String getShortD2() => _shortConst;

@pragma('wasm:never-inline')
String getMainSharedD1() => _shortMainShared;

@pragma('wasm:never-inline')
String getMainSharedD2() => _shortMainShared;

@pragma('wasm:never-inline')
String getSurrogateMainD1() => _shortSurrogateMain;

@pragma('wasm:never-inline')
String getProtoD1() => _shortProto;

@pragma('wasm:never-inline')
String getProtoD2() => _shortProto;

@pragma('wasm:never-inline')
String getCtorD1() => _shortCtor;

@pragma('wasm:never-inline')
String getCtorD2() => _shortCtor;

@pragma('wasm:never-inline')
String getSingleD1() => _shortSingleD1;

@pragma('wasm:never-inline')
String getSingleAgainD1() => _shortSingleD1;

@pragma('wasm:prefer-inline')
String _inlinedShort() => 'inlined_short_const';

@pragma('wasm:never-inline')
String getInlinedD1() => _inlinedShort();

@pragma('wasm:never-inline')
String getInlinedD2() => _inlinedShort();

@pragma('wasm:never-inline')
String? getShortNullableD1(bool b) => b ? _shortConst : null;

@pragma('wasm:never-inline')
String? getShortNullableD2(bool b) => b ? _shortConst : null;

@pragma('wasm:never-inline')
Object? getShortAsObjectD1() => _shortConst;

@pragma('wasm:never-inline')
Object? getShortAsObjectD2() => _shortConst;

@pragma('wasm:never-inline')
String getSurrogateD1() => _shortSurrogate;

@pragma('wasm:never-inline')
String getSurrogateD2() => _shortSurrogate;

@pragma('wasm:never-inline')
String getSurrogatePairD1() => _shortSurrogatePair;

@pragma('wasm:never-inline')
String getSurrogatePairD2() => _shortSurrogatePair;

@pragma('wasm:never-inline')
String getLongD1() => _longConst;

@pragma('wasm:never-inline')
String getLongD2() => _longConst;

@pragma('wasm:never-inline')
_Holder getHolderD1() => _holderD1;

@pragma('wasm:never-inline')
Symbol getSymD1() => #shared_symbol_test;

@pragma('wasm:never-inline')
Symbol getSymD2() => #shared_symbol_test;

@pragma('wasm:never-inline')
bool identicalObj(Object? a, Object? b) => identical(a, b);

@pragma('wasm:never-inline')
bool identicalStr(String a, String b) => identical(a, b);

@pragma('wasm:never-inline')
bool identicalStrNull(String? a, String? b) => identical(a, b);

@pragma('wasm:never-inline')
bool identicalComparable(Comparable<Object> a, Comparable<Object> b) =>
    identical(a, b);

void main() async {
  await d1.loadLibrary();
  await d2.loadLibrary();

  final s1 = d1.getShortD1();
  final s2 = d2.getShortD2();
  Expect.isTrue(identical(s1, s2));
  Expect.isTrue(identicalStr(s1, s2));
  Expect.isTrue(identicalObj(s1, s2));
  Expect.isTrue(identicalObj(d1.getShortAsObjectD1(), d2.getShortAsObjectD2()));
  Expect.isTrue(
    identicalStrNull(d1.getShortNullableD1(true), d2.getShortNullableD2(true)),
  );
  Expect.isFalse(
    identicalStrNull(d1.getShortNullableD1(true), d2.getShortNullableD2(false)),
  );
  Expect.isTrue(
    identicalStrNull(
      d1.getShortNullableD1(false),
      d2.getShortNullableD2(false),
    ),
  );
  Expect.isTrue(identicalComparable(s1, s2));
  Expect.equals(identityHashCode(s1), identityHashCode(s2));

  final idMap = Map<String, int>.identity();
  idMap[s1] = 42;
  Expect.equals(42, idMap[s2]);

  Expect.isTrue(identicalObj(d1.getHolderD1().s, s2));
  Expect.isTrue(identicalObj(d1.getSymD1(), d2.getSymD2()));

  Expect.isTrue(identicalStr(d1.getSurrogateD1(), d2.getSurrogateD2()));
  Expect.isTrue(identicalObj(d1.getSurrogateD1(), d2.getSurrogateD2()));

  // Valid surrogate pairs go through the JS proxy with their value intact.
  final pair = d1.getSurrogatePairD1();
  Expect.isTrue(identicalStr(pair, d2.getSurrogatePairD2()));
  Expect.listEquals([0xD83D, 0xDE00], pair.codeUnits);

  Expect.isTrue(identicalStr(d1.getLongD1(), d2.getLongD2()));
  Expect.isTrue(identicalObj(d1.getLongD1(), d2.getLongD2()));

  // Deferred modules reuse the main module's string globals.
  Expect.isTrue(identicalStr(_shortMainShared, d1.getMainSharedD1()));
  Expect.isTrue(identicalStr(d1.getMainSharedD1(), d2.getMainSharedD2()));
  Expect.isTrue(identicalObj(_shortMainShared, d2.getMainSharedD2()));
  Expect.isTrue(identicalStr(_shortSurrogateMain, d1.getSurrogateMainD1()));

  // Prototype-named strings canonicalize cleanly through the JS proxy. Don't use
  // these directly in main, otherwise its globals are used instead.
  Expect.isTrue(identicalStr(d1.getProtoD1(), d2.getProtoD2()));
  Expect.isTrue(identicalStr(d1.getCtorD1(), d2.getCtorD2()));

  // Cross-module inlined helpers and single-module strings stay canonical.
  Expect.isTrue(identicalStr(d1.getInlinedD1(), d2.getInlinedD2()));
  Expect.isTrue(identicalStr(d1.getSingleD1(), d1.getSingleAgainD1()));

  // Dynamically constructed strings are not identical to constants.
  final dyn = ['hello', 'world'].join('_');
  Expect.isFalse(identicalStr(s1, dyn));
  Expect.isFalse(identicalObj(s1, dyn));

  Expect.isFalse(identicalStr(s1, 'other'));
  Expect.isFalse(identicalObj(s1, 123));
  Expect.isFalse(identicalObj(s1, null));
  Expect.isFalse(identicalObj(Object(), Object()));
}
