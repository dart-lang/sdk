// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65253.
//
// Verify that range analysis does not clamp an int64 loop phi to Smi bounds
// when breaking a non-dominating symbolic boundary in PhiInstr::InferRange.

import 'dart:typed_data';

import 'package:expect/expect.dart';
import 'package:vm/testing/il_matchers.dart';

const int kChunk = 1 << 20;
const int kTotal = (1 << 30) + (256 << 20);

final chunk = Uint8List(kChunk);

@pragma('vm:never-inline')
Future<Uint8List> read() async => chunk;

@pragma('vm:never-inline')
@pragma('vm:testing:print-flow-graph')
Future<int> walk(int total) async {
  var pos = 0;
  while (pos < total) {
    final bytes = await read();
    pos += bytes.length;
  }
  return pos;
}

Future<void> main() async {
  Expect.equals(kTotal, await walk(kTotal));
}

void matchIL$walk(FlowGraph graph) {
  graph.match([
    match.block('Graph'),
    match.block('Function'),
    match.block('Join', [
      'pos' <<
          match.Phi(
            match.any,
            match.any,
            range: match.Range(min: minInt64, max: maxInt64),
          ),
    ], isLoopHeader: true),
    match.block('Target'),
    match.block('Target', [
      match.BoxInt64(
        'pos',
        range: match.Range(min: minInt64, max: maxInt64),
        T: match.CompileType(type: 'int'),
      ),
    ]),
  ]);
}
