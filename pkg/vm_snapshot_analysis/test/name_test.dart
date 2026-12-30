// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test/test.dart';

import 'package:vm_snapshot_analysis/name.dart';
import 'package:vm_snapshot_analysis/precompiler_trace.dart';
import 'package:vm_snapshot_analysis/program_info.dart';

void main() async {
  group('name', () {
    test('scrubbing', () async {
      expect(Name('[Optimized] [Stub] name').scrubbed, equals('name'),
          reason: 'Prefixes are removed');
      expect(
          Name('name@1234.of@5678.method@9').scrubbed, equals('name.of.method'),
          reason: 'Private keys are removed');
      expect(Name('name@1234.<anonymous closure @1234>').scrubbed,
          equals('name.<anonymous closure @1234>'),
          reason: 'Closure token positions are preserved');
    });

    test('stub-name-parsing', () async {
      expect(Name('[Stub] name').isStub, isTrue);
      expect(Name('[Stub] name').isAllocationStub, isFalse);
      expect(Name('[Stub] Allocate ').isStub, isTrue);
      expect(Name('[Stub] Allocate ').isAllocationStub, isTrue);
      expect(Name('[Optimized] name').isStub, isFalse);
      expect(Name('[Optimized] name').isAllocationStub, isFalse);
    });

    test('components with new prefix', () {
      expect(Name('new ').components, equals(['new ']));
      expect(Name('new ').rawComponents, equals(['new ']));
      expect(Name('new Foo').components, equals(['new Foo']));
      expect(Name('new Foo').rawComponents, equals(['new Foo']));
      expect(Name('new Foo.bar').components, equals(['new Foobar']));
      expect(Name('new Foo.bar').rawComponents, equals(['new Foo.bar']));
    });

    test('packageOf handles package URI without slash', () {
      expect(packageOf('package:foo/bar.dart'), equals('package:foo'));
      expect(packageOf('package:foo'), equals('package:foo'));
      expect(packageOf('package:'), equals('package:'));
      expect(packageOf('dart:core'), equals('dart:core'));
    });

    test('precompiler trace dominators handle unreachable nodes', () {
      final callGraph = loadTrace(<String, Object?>{
        'strings': <String>[
          'dart:core',
          'Object',
          'main',
          'unreachable',
          'dynSelector',
        ],
        'entities': <Object?>[
          'C', 0, 1, 0, // 0: class Object
          'F', 0, 2, 0, // 1: function main
          'F', 0, 3, 0, // 2: function unreachable
        ],
        'trace': <Object?>[
          'R', 1, // root -> main
          'C', 1, 'S', 4, // main -> dynamic selector
          'C', 2, 1, // unreachable -> main
          'E',
        ],
      });
      callGraph.computeDominators();
      expect(callGraph.root.dominated, isNotEmpty);

      final collapsed = callGraph.collapse(NodeType.functionNode,
          dropCallNodes: true)
        ..computeDominators();
      expect(collapsed.root.dominated, isNotEmpty);
    });
  });
}
