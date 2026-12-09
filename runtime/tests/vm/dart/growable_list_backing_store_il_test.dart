// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verify that backing arrays of large growable list literals are allocated with
// dynamic type argument vector (aka `null`).

import 'package:vm/testing/il_matchers.dart';

void main() => print(makeList(9).length);

// Use > 8 elements so list_literals_lowering does not lower to _literal1..8.
@pragma('vm:never-inline')
@pragma('vm:testing:print-flow-graph')
List<int> makeList(int x) => <int>[1, 2, 3, 4, 5, 6, 7, 8, x];

void matchIL$makeList(FlowGraph graph) {
  graph.match([
    match.block('Graph', [
      'c_null' << match.Constant(value: null),
      'c_9' << match.Constant(value: 9),
    ]),
    match.block('Function', [
      match.CreateArray('c_null', 'c_9'),
      match.DartReturn(match.any),
    ]),
  ]);
}
