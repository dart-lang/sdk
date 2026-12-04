// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that "why not promoted" context information is reported for a
// pattern for-in loop whose iterable has a nullable type, even if the loop
// body changes the flow analysis state of the iterable.

abstract class MyList implements List<(int,)> {}

abstract class MyStream implements Stream<(int,)> {}

void forStatement(List<(int,)>? x) {
  if (x != null) {
    x = null;
    // [error column 5, length 8]
    // [context 1] Variable 'x' could not be promoted due to an assignment.  See https://dart.dev/go/non-promo-write
    // [context 2] Variable 'x' could not be promoted due to an assignment.
    for (var (a,) in x) {
      //             ^
      // [analyzer 1] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
      // [cfe 2] The type 'List<(int)>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
      if (x == null) return;
      if (x is MyList) {}
    }
  }
}

List<int> forElement(List<(int,)>? x) {
  if (x != null) {
    x = null;
    // [error column 5, length 8]
    // [context 3] Variable 'x' could not be promoted due to an assignment.  See https://dart.dev/go/non-promo-write
    // [context 4] Variable 'x' could not be promoted due to an assignment.
    return [
      for (var (a,) in x)
        //             ^
        // [analyzer 3] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
        // [cfe 4] The type 'List<(int)>?' used in the 'for' loop must implement 'Iterable<dynamic>', but it can be 'null'.
        if (x != null)
          if (x is MyList) 1 else 2
        else
          throw '',
    ];
  }
  return [];
}

Future<void> awaitForStatement(Stream<(int,)>? x) async {
  if (x != null) {
    x = null;
    // [error column 5, length 8]
    // [context 5] Variable 'x' could not be promoted due to an assignment.  See https://dart.dev/go/non-promo-write
    // [context 6] Variable 'x' could not be promoted due to an assignment.
    await for (var (a,) in x) {
      //                   ^
      // [analyzer 5] COMPILE_TIME_ERROR.UNCHECKED_USE_OF_NULLABLE_VALUE
      // [cfe 6] The type 'Stream<(int)>?' used in the 'for' loop must implement 'Stream<dynamic>', but it can be 'null'.
      if (x == null) return;
      if (x is MyStream) {}
    }
  }
}

main() {}
