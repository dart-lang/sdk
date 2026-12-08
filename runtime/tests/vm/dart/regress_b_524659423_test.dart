// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for b/524659423.
//
// VMOptions=
// VMOptions=--optimization-counter-threshold=100 --no-background-compilation --no-use-osr

import 'package:expect/expect.dart';

class G<T> {
  T? slot;

  void put(T x) {
    slot = x;
  }
}

class C extends G<Object> {}

class D extends G<int> {}

class E<T> extends G<T> {}

@pragma('vm:never-inline')
void callPutCold(G<Object> g, Object x, bool call) {
  if (call) {
    g.put(x);
  }
}

@pragma('vm:never-inline')
void callPutHot(G<Object> g, Object x) {
  g.put(x);
}

@pragma('vm:never-inline')
void callPutTrivial(G<Object> g, Object x) {
  g.put(x);
}

@pragma('vm:never-inline')
void callSetterCold(G<Object> g, Object x, bool call) {
  if (call) {
    g.slot = x;
  }
}

@pragma('vm:never-inline')
void callSetterHot(G<Object> g, Object x) {
  g.slot = x;
}

@pragma('vm:never-inline')
void callSetterTrivial(G<Object> g, Object x) {
  g.slot = x;
}

void main() {
  // Allocate all subclasses so G has multiple concrete implementors
  // (ToNullableCid(G<Object>) == kDynamicCid). Neither overrides put/slot and
  // G is never implemented, so CHA makes CheckForInstanceCall return kNoCheck
  // (eliding CheckClass) while IC feedback remains monomorphic on C with
  // HasExactSuperType exactness (or on G with TriviallyExact exactness).
  final g = G<Object>();
  final c = C();
  final d = D();
  final eInt = E<int>();
  final eObj = E<Object>();
  d.slot = 42;
  eInt.slot = 42;

  // Populate the IC with a single miss on C (count == 1, avoiding any IC stub
  // hit), then optimize callPutCold on the cold branch. Optimized code must
  // not devirtualize g.put(x) to kUnchecked without checking receiver cid == C.
  callPutCold(c, 'ok', true);
  for (int i = 0; i < 20000; i++) {
    callPutCold(c, c, false);
  }
  Expect.throwsTypeError(() => callPutCold(d, 'bad', true));
  Expect.equals(42, d.slot);

  // Repeatedly hit the exactness-checking IC stub with C (verifying collapsed
  // HasExactSuperType handling on stub hits), then optimize with CHA kNoCheck.
  for (int i = 0; i < 20000; i++) {
    callPutHot(c, 'ok');
  }
  Expect.throwsTypeError(() => callPutHot(d, 'bad'));
  Expect.equals(42, d.slot);

  // TriviallyExact IC on G<Object> with CHA kNoCheck: exactness guard compares
  // type arguments directly, allowing E<Object> while rejecting D and E<int>.
  for (int i = 0; i < 20000; i++) {
    callPutTrivial(g, 'ok');
  }
  Expect.throwsTypeError(() => callPutTrivial(d, 'bad'));
  Expect.equals(42, d.slot);
  Expect.throwsTypeError(() => callPutTrivial(eInt, 'bad'));
  Expect.equals(42, eInt.slot);
  callPutTrivial(eObj, 'ok');
  Expect.equals('ok', eObj.slot);

  // Same single-hit IC + CHA kNoCheck setup for implicit setter inlining:
  // TryInlineInstanceSetter must keep AssertAssignable when cid is unchecked.
  callSetterCold(c, 'ok', true);
  for (int i = 0; i < 20000; i++) {
    callSetterCold(c, c, false);
  }
  Expect.throwsTypeError(() => callSetterCold(d, 'bad', true));
  Expect.equals(42, d.slot);

  // Same multi-hit IC + CHA kNoCheck setup for implicit setter inlining.
  for (int i = 0; i < 20000; i++) {
    callSetterHot(c, 'ok');
  }
  Expect.throwsTypeError(() => callSetterHot(d, 'bad'));
  Expect.equals(42, d.slot);

  // TriviallyExact IC on G<Object> for implicit setter inlining.
  for (int i = 0; i < 20000; i++) {
    callSetterTrivial(g, 'ok');
  }
  Expect.throwsTypeError(() => callSetterTrivial(d, 'bad'));
  Expect.equals(42, d.slot);
  Expect.throwsTypeError(() => callSetterTrivial(eInt, 'bad'));
  Expect.equals(42, eInt.slot);
  callSetterTrivial(eObj, 'ok2');
  Expect.equals('ok2', eObj.slot);
}
