// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// functionFilter=try(Catch|Finally)
// typeFilter=NoMatch
// globalFilter=NoMatch

void main(List<String> args) {
  final x = args.length;
  print(tryCatchSimple(x));
  print(tryCatchRethrow(x));
  print(tryFinally(x));
}

@pragma('wasm:never-inline')
void mayThrow(int x) {
  if (x == 1) throw 'error';
}

/// Catch-all (`catch (e)`) with a local variable (`local`) live into the
/// [CatchBlock] (`Parameter(local)`) and updated between throwing calls.
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
int tryCatchSimple(int x) {
  int local = 10;
  try {
    mayThrow(x);
    local = 20;
    mayThrow(x - 1);
  } catch (e) {
    return local + 1;
  }
  return local;
}

/// Catch binding `e` with conditional `rethrow` (`catch_ref` + `throw_ref`).
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
Object? tryCatchRethrow(int x) {
  try {
    mayThrow(x);
  } catch (e) {
    if (x < 0) rethrow;
    return e;
  }
  return null;
}

/// `try/finally` with early `return`, normal fallthrough, and `rethrow`.
@pragma('wasm:cfg')
@pragma('wasm:never-inline')
int tryFinally(int x) {
  try {
    if (x == 0) return 10;
    mayThrow(x);
  } finally {
    mayThrow(0);
  }
  return 20;
}
