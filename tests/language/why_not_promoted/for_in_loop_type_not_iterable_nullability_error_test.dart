// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// This test contains a test case for each condition that can lead to the front
// end's `ForInLoopTypeNotIterableNullability` or
// `ForInLoopTypeNotIterablePartNullability` errors, for which we wish to report
// "why not promoted" context information.

class C1 {
  List<int>? bad;
  //         ^
  // [context 1] 'bad' refers to a public property so it couldn't be promoted.
  // [context 2] 'bad' refers to a public property so it couldn't be promoted.
  // [context 3] 'bad' refers to a public property so it couldn't be promoted.
  // [context 4] 'bad' refers to a public property so it couldn't be promoted.
  // [context 5] 'bad' refers to a public property so it couldn't be promoted.
  // [context 6] 'bad' refers to a public property so it couldn't be promoted.
  // [context 7] 'bad' refers to a public property so it couldn't be promoted.
  // [context 8] 'bad' refers to a public property so it couldn't be promoted.
  //         ^^^
  // [context 9] 'bad' refers to a public property so it couldn't be promoted.  See https://dart.dev/go/non-promo-public-field
  // [context 10] 'bad' refers to a public property so it couldn't be promoted.  See https://dart.dev/go/non-promo-public-field
  // [context 11] 'bad' refers to a public property so it couldn't be promoted.  See https://dart.dev/go/non-promo-public-field
  // [context 12] 'bad' refers to a public property so it couldn't be promoted.  See https://dart.dev/go/non-promo-public-field
  // [context 13] 'bad' refers to a public property so it couldn't be promoted.  See https://dart.dev/go/non-promo-public-field
  // [context 14] 'bad' refers to a public property so it couldn't be promoted.  See https://dart.dev/go/non-promo-public-field
  // [context 15] 'bad' refers to a public property so it couldn't be promoted.  See https://dart.dev/go/non-promo-public-field
  // [context 16] 'bad' refers to a public property so it couldn't be promoted.  See https://dart.dev/go/non-promo-public-field
}

forStatement(C1 c) {
  if (c.bad == null) return;
  for (var x in c.bad) {}
  //            ^^^^^
  // [analyzer 9] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  //              ^
  // [cfe 1] The type 'List<int>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
}

forElementInList(C1 c) {
  if (c.bad == null) return;
  [for (var x in c.bad) null];
  //             ^^^^^
  // [analyzer 10] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  //               ^
  // [cfe 2] The type 'List<int>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
}

forElementInSet(C1 c) {
  if (c.bad == null) return;
  <dynamic>{for (var x in c.bad) null};
  //                      ^^^^^
  // [analyzer 11] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  //                        ^
  // [cfe 3] The type 'List<int>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
}

forElementInMap(C1 c) {
  if (c.bad == null) return;
  <dynamic, dynamic>{for (var x in c.bad) null: null};
  //                               ^^^^^
  // [analyzer 12] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  //                                 ^
  // [cfe 4] The type 'List<int>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
}

forElementInAmbiguousSet_resolvableDuringParsing(C1 c) {
  if (c.bad == null) return;
  ({for (var x in c.bad) null});
  //              ^^^^^
  // [analyzer 13] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  //                ^
  // [cfe 5] The type 'List<int>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
}

forElementInAmbiguousMap_resolvableDuringParsing(C1 c) {
  if (c.bad == null) return;
  ({for (var x in c.bad) null: null});
  //              ^^^^^
  // [analyzer 14] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  //                ^
  // [cfe 6] The type 'List<int>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
}

forElementInAmbiguousSet_notResolvableDuringParsing(C1 c, List list) {
  if (c.bad == null) return;
  ({for (var x in c.bad) ...list});
  //              ^^^^^
  // [analyzer 15] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  //                ^
  // [cfe 7] The type 'List<int>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
}

forElementInAmbiguousMap_notResolvableDuringParsing(C1 c, Map map) {
  if (c.bad == null) return;
  ({for (var x in c.bad) ...map});
  //              ^^^^^
  // [analyzer 16] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
  //                ^
  // [cfe 8] The type 'List<int>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
}
