// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// dart2wasmOptions=--extra-compiler-option=--cfg

import 'dart:js_interop';

import 'package:expect/expect.dart';

const int noThrow = 0;
const int throwStr = 1;
const int throwInt = 2;
const int throwBool = 3;
const int throwJS = 4;

void main() {
  eval(
    'globalThis._throwJSError = function() { throw new Error("JS error"); };',
  );

  String logged(Object? Function() fn) {
    _log = '';
    final result = fn();
    return result == null ? _log : '$result | $_log';
  }

  Expect.equals('no-throw', tryCatchRethrow(noThrow));
  Expect.equals('string error', tryCatchRethrow(throwStr));
  Expect.equals(43, tryCatchRethrow(throwInt));
  Expect.equals('outer:int', tryCatchRethrow(throwInt, rethrowInt: true));
  Expect.equals('outer:bool', tryCatchRethrow(throwBool));
  Expect.equals('outer:other', tryCatchRethrow(throwJS));

  Expect.isNull(tryCatchStackTrace(noThrow));
  Expect.isNotNull(tryCatchStackTrace(throwStr));
  Expect.isNotNull(tryCatchStackTrace(throwJS));

  Expect.isNull(tryCatchExceptionAndStackTrace(throwInt));
  Expect.isNotNull(tryCatchExceptionAndStackTrace(throwStr));
  Expect.isNotNull(tryCatchExceptionAndStackTrace(throwJS));

  Expect.equals('ok', sequentialTry(noThrow, noThrow));
  Expect.equals('first', sequentialTry(throwStr, noThrow));
  Expect.equals('second', sequentialTry(noThrow, throwStr));
  Expect.throws<int>(() => sequentialTry(noThrow, throwInt));
  Expect.throws<String>(
    () => sequentialTry(noThrow, noThrow, throwBetween: true),
    (e) => e == 'between',
  );

  Expect.equals('done', nestedTryLocal(noThrow));
  Expect.equals('inner:int', nestedTryLocal(throwInt));
  Expect.equals('inner', nestedTryLocal(throwStr));
  Expect.equals('outer', nestedTryLocal(throwStr, modifyInner: false));
  Expect.equals('inner', nestedTryLocal(throwJS));
  Expect.equals('outer', nestedTryLocal(throwJS, modifyInner: false));

  Expect.equals('A,B,A,catch,B,A', logged(() => switchWithTry(1, 5)));
  Expect.equals('A,catch,B,A', logged(() => switchWithTry(1, 3)));
  Expect.equals('B,A,B', logged(() => switchWithTry(2, 3)));

  Expect.equals(
    'done | s0,e0,f0,s1,e1,f1,outer',
    logged(() => finallyInLoop(0)),
  );
  Expect.equals('done | s0,f0,outer', logged(() => finallyInLoop(1)));
  Expect.equals('done | s0,f0,s1,e1,f1,outer', logged(() => finallyInLoop(2)));
  Expect.equals('ret | s0,f0,outer', logged(() => finallyInLoop(3)));
  Expect.equals('done | s0,f0,catch,outer', logged(() => finallyInLoop(4)));
  Expect.equals('done | s0,f0,catch,outer', logged(() => finallyInLoop(5)));

  Expect.equals('tag-0', hoistedNonNullable(noThrow));
  Expect.equals('caught', hoistedNonNullable(throwStr));

  Expect.equals(14, tryInLoopHeader(3));

  Expect.equals(1020, nestedTryInCatch(throwInner: true));
  Expect.equals(1030, nestedTryInCatch(throwInner: false));
}

/// Typed `on T catch (e)` guards (including unboxing `int`), explicit
/// `rethrow`, and unmatched-guard fallthrough to an outer `catch`.
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
Object tryCatchRethrow(int kind, {bool rethrowInt = false}) {
  try {
    try {
      _throw(kind);
      return 'no-throw';
    } on String catch (s) {
      return s;
    } on int catch (n) {
      if (rethrowInt) rethrow;
      return n + 1;
    }
  } catch (e) {
    if (e is int) return 'outer:int';
    if (e is bool) return 'outer:bool';
    return 'outer:other';
  }
}

@pragma('wasm:cfg')
@pragma('wasm:never-inline')
StackTrace? tryCatchStackTrace(int kind) {
  try {
    _throw(kind);
    return null;
  } catch (e, st) {
    return st;
  }
}

/// Reads both the caught exception and its stack trace.
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
StackTrace? tryCatchExceptionAndStackTrace(int kind) {
  try {
    _throw(kind);
    return null;
  } catch (e, st) {
    if (e is int) return null;
    return st;
  }
}

/// Code after a `try/catch` whose `catch` returns must be hoisted out of the
/// preceding `try_table`.
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
String sequentialTry(int first, int second, {bool throwBetween = false}) {
  try {
    _throw(first);
  } catch (e) {
    return 'first';
  }
  if (throwBetween) throw 'between';
  try {
    _throw(second);
  } on String {
    return 'second';
  }
  return 'ok';
}

/// Local variable updated across nested `try` blocks (`ExceptionalInput`).
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
String nestedTryLocal(int kind, {bool modifyInner = true}) {
  String state = 'initial';
  try {
    _throw(noThrow);
    state = 'outer';
    try {
      if (modifyInner) state = 'inner';
      _throw(kind);
      state = 'done';
    } on int {
      return 'inner:int';
    }
  } catch (e) {
    return state;
  }
  return state;
}

/// Irreducible `switch`/`continue` loop combined with `try`/`catch`.
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
void switchWithTry(int startCase, int steps) {
  outer:
  switch (startCase) {
    caseA:
    case 1:
      try {
        _record('A');
        if (--steps <= 0) break outer;
        _throw(steps == 2 ? throwStr : noThrow);
        continue caseB;
      } catch (e) {
        _record('catch');
        continue caseB;
      }
    caseB:
    case 2:
      _record('B');
      if (--steps <= 0) break outer;
      continue caseA;
  }
}

/// Nested `try`/`finally` inside a loop: normal (0), `break` (1),
/// `continue` (2), `return` (3), thrown Dart exception (4), and thrown JS
/// exception (5).
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
String finallyInLoop(int mode) {
  try {
    for (int i = 0; i < 2; i++) {
      try {
        _record('s', i);
        if (mode == 1 && i == 0) break;
        if (mode == 2 && i == 0) continue;
        if (mode == 3 && i == 0) return 'ret';
        if (mode == 4 && i == 0) _throw(throwStr);
        if (mode == 5 && i == 0) _throw(throwJS);
        _record('e', i);
      } finally {
        _record('f', i);
      }
    }
  } catch (e) {
    _record('catch');
  } finally {
    _record('outer');
  }
  return 'done';
}

/// Non-constant non-nullable reference defined in `try` and read in a hoisted
/// post-`try` block.
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
String hoistedNonNullable(int kind) {
  final String value;
  try {
    _throw(kind);
    value = _makeTag(kind);
  } catch (e) {
    return 'caught';
  }
  return value;
}

/// Loop header whose terminal instruction is `TryEntry`.
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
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
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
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

@pragma('wasm:cfg')
@pragma('wasm:never-inline')
void _throw(int kind) {
  if (kind == throwStr) throw 'string error';
  if (kind == throwInt) throw 42;
  if (kind == throwBool) throw true;
  if (kind == throwJS) _throwJS();
}

@JS()
external void eval(String code);

@JS()
external void _throwJSError();

// The CFG pipeline doesn't support calls to external members yet.
@pragma('wasm:never-inline')
void _throwJS() => _throwJSError();

String _log = '';

@pragma('wasm:never-inline')
void _record(String event, [int? index]) {
  final entry = index != null ? '$event$index' : event;
  _log = _log.isEmpty ? entry : '$_log,$entry';
}

@pragma('wasm:never-inline')
String _makeTag(int x) => 'tag-$x';
