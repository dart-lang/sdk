// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:dart2wasm/class_info.dart';
import 'package:expect/expect.dart';
import 'package:kernel/ast.dart';

void main() {
  testPartiallyCoveredSubclassRange();
  testOverlappingAndDisjointRanges();
}

Class newClass(String name) => Class(name: name, fileUri: Uri.parse('test:'));

void testPartiallyCoveredSubclassRange() {
  final parent = newClass('Parent');
  final child = newClass('Child');
  final implementor = newClass('Implementor');
  final ranges = computeConcreteClassIdRanges(
    [parent, child, implementor],
    subclassRanges: {
      parent: [Range(2, 3)],
      child: [Range(3, 3)],
      implementor: [Range(4, 4)],
    },
    subclasses: {
      parent: [child],
    },
    implementors: {
      child: [implementor],
    },
  );

  Expect.listEquals([Range(3, 4)], ranges[child]!);
  Expect.listEquals([Range(2, 4)], ranges[parent]!);
}

void testOverlappingAndDisjointRanges() {
  final a = newClass('A');
  final b = newClass('B');
  final c = newClass('C');
  final d = newClass('D');
  final e = newClass('E');
  final unused = newClass('Unused');
  final ranges = computeConcreteClassIdRanges(
    // The implementors can precede their interfaces in inheritance DFS order.
    [c, d, e, a, b, unused],
    subclassRanges: {
      a: [Range(2, 2)],
      b: [Range(2, 2)],
      c: [Range(5, 6)],
      d: [Range(6, 6)],
      e: [Range(8, 8), Range(10, 11)],
    },
    subclasses: {
      a: [b],
      c: [d],
    },
    implementors: {
      a: [e],
      b: [c, e],
    },
  );

  Expect.listEquals([
    Range(2, 2),
    Range(5, 6),
    Range(8, 8),
    Range(10, 11),
  ], ranges[a]!);
  Expect.listEquals(ranges[a]!, ranges[b]!);
  Expect.listEquals([Range(5, 6)], ranges[c]!);
  Expect.listEquals([Range(6, 6)], ranges[d]!);
  Expect.listEquals([Range(8, 8), Range(10, 11)], ranges[e]!);
  Expect.isEmpty(ranges[unused]!);
}
