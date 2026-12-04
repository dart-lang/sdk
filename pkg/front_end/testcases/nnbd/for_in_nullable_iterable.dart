// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// A for-in iterable that would be an `Iterable` (or `Stream`) if it weren't
// nullable gets a specific error message, while one that wouldn't be an
// `Iterable` even if it weren't nullable (including one that can only be
// `null`) gets the general one. Each loop gets exactly one error.

test<
  T extends Iterable<int>?,
  S extends Iterable<int>,
  U extends Stream<int>?,
  N extends Null
>(T t, S? s, U u, Null n, N nt, Never? nq, Object? o, int? i, dynamic d) async {
  // Nullable or potentially nullable iterables.
  for (var x in t) {}
  for (var x in s) {}
  for (var (x) in t) {}
  for (var (x) in s) {}
  await for (var x in u) {}
  await for (var (x) in u) {}

  // Can only be `null`.
  for (var x in null) {}
  for (var x in n) {}
  for (var x in nt) {}
  for (var x in nq) {}
  for (var (x) in null) {}
  for (var (x) in n) {}
  for (var (x) in nt) {}
  for (var (x) in nq) {}

  // Not iterable even if non-nullable.
  for (var x in o) {}
  for (var x in i) {}

  // No error.
  for (var x in d) {}
}

main() {}
