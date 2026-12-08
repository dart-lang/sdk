// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// dart2wasmOptions=--extra-compiler-option=--cfg

const int noThrow = 0;
const int throwStr = 1;

// The tests that need features only the production compiler supports are in
// `../cfg/try_catch_test.dart`.
void main() {
  // 1 -> 2 -> 1 (throws) -> 9 -> 2 -> 1
  expectEquals(121921, switchWithTry(opaque(1), opaque(5)));
  // 1 (throws) -> 9 -> 2 -> 1
  expectEquals(1921, switchWithTry(opaque(1), opaque(3)));
  // 2 -> 1 -> 2
  expectEquals(212, switchWithTry(opaque(2), opaque(3)));

  expectEquals(14, tryInLoopHeader(opaque(3)));

  expectEquals(1020, nestedTryInCatch(throwInner: true));
  expectEquals(1030, nestedTryInCatch(throwInner: false));
}

/// Irreducible `switch`/`continue` loop combined with `try`/`catch`.
///
/// Records the visited cases (and `9` for the `catch`) as base-10 digits.
@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int switchWithTry(int startCase, int steps) {
  int trace = 0;
  outer:
  switch (startCase) {
    caseA:
    case 1:
      try {
        trace = trace * 10 + 1;
        if (--steps <= 0) break outer;
        _throw(steps == 2 ? throwStr : noThrow);
        continue caseB;
      } catch (e) {
        trace = trace * 10 + 9;
        continue caseB;
      }
    caseB:
    case 2:
      trace = trace * 10 + 2;
      if (--steps <= 0) break outer;
      continue caseA;
  }
  return trace;
}

/// Loop header whose terminal instruction is `TryEntry`.
@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int tryInLoopHeader(int limit) {
  int i = 0;
  int caught = 0;
  while (true) {
    try {
      i++;
      if (i > limit) break;
      _throw(i == 2 ? throwStr : noThrow);
    } catch (e) {
      caught++;
    }
  }
  return caught * 10 + i;
}

/// Inner `try` inside a `catch` modifying the same local variable must not
/// clobber the outer catch parameter's SSA value.
@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int nestedTryInCatch({required bool throwInner}) {
  int x = 1;
  try {
    x = 10;
    _throw(throwStr);
    x = 99;
  } catch (e) {
    final outerX = x;
    try {
      x = 20;
      if (throwInner) _throw(throwStr);
      x = 30;
    } catch (e2) {
      return outerX * 100 + x;
    }
    return outerX * 100 + x;
  }
  return x;
}

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
void _throw(int kind) {
  if (kind == throwStr) throw 'string error';
}

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
int opaque(int x) => x;

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
void expectEquals(int expected, int actual) {
  if (expected != actual) {
    print('expectEquals failed');
    _trap();
  }
}

@pragma('wasm:never-inline')
@pragma('wasm:cfg')
void _trap() => _trap();
