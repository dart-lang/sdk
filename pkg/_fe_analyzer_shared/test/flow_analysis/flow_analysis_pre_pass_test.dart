// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass.dart';
import 'package:test/test.dart';

main() {
  test('readCapturedAnywhere records reads in closures', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.declare(v3);
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.read(v3);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readCapturedAnywhere, {
      flowAnalysisPrePass.keyForVariable(v2),
    });
  });

  test('readCapturedAnywhere does not record variables local to a closure', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.read(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readCapturedAnywhere, {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('capturedAnywhere records assignments in closures', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.declare(v3);
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.write(v3);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.capturedAnywhere, {
      flowAnalysisPrePass.keyForVariable(v2),
    });
  });

  test('capturedAnywhere does not record variables local to a closure', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.write(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.capturedAnywhere, {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('readAnywhere records all reads', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.declare(v3);
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.read(v3);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readAnywhere, {
      flowAnalysisPrePass.keyForVariable(v1),
      flowAnalysisPrePass.keyForVariable(v2),
      flowAnalysisPrePass.keyForVariable(v3),
    });
  });

  test('writtenAnywhere records all assignments', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.declare(v3);
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.write(v3);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.writtenAnywhere, {
      flowAnalysisPrePass.keyForVariable(v1),
      flowAnalysisPrePass.keyForVariable(v2),
      flowAnalysisPrePass.keyForVariable(v3),
    });
  });

  test('readInNode ignores reads outside the node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.beginNode();
    var node = _Node();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.read(v2);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readInNode(node), isEmpty);
  });

  test('readInNode records reads inside the node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    var node = _Node();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readInNode(node), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('readInNode records reads in a nested node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.endNode(_Node());
    var node = _Node();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readInNode(node), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('readInNode records reads in a closure', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    var node = _Node();
    flowAnalysisPrePass.endNode(node, isClosureOrLateVariableInitializer: true);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readInNode(node), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('writtenInNode ignores assignments outside the node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.beginNode();
    var node = _Node();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.write(v2);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.writtenInNode(node), isEmpty);
  });

  test('writtenInNode records assignments inside the node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    var node = _Node();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.writtenInNode(node), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('writtenInNode records assignments in a nested node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.endNode(_Node());
    var node = _Node();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.writtenInNode(node), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('writtenInNode records assignments in a closure', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    var node = _Node();
    flowAnalysisPrePass.endNode(node, isClosureOrLateVariableInitializer: true);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.writtenInNode(node), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('readCapturedInNode ignores reads in non-nested closures', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.beginNode();
    var node = _Node();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readCapturedInNode(node), isEmpty);
  });

  test('readCapturedInNode records assignments in nested closures', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    var innerNode = _Node();
    flowAnalysisPrePass.endNode(innerNode);
    var outerNode = _Node();
    flowAnalysisPrePass.endNode(outerNode);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.readCapturedInNode(innerNode), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
    expect(flowAnalysisPrePass.readCapturedInNode(outerNode), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  test('capturedInNode ignores assignments in non-nested closures', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.beginNode();
    var node = _Node();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.capturedInNode(node), isEmpty);
  });

  test('capturedInNode records assignments in nested closures', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    var innerNode = _Node();
    flowAnalysisPrePass.endNode(innerNode);
    var outerNode = _Node();
    flowAnalysisPrePass.endNode(outerNode);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.capturedInNode(innerNode), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
    expect(flowAnalysisPrePass.capturedInNode(outerNode), {
      flowAnalysisPrePass.keyForVariable(v1),
    });
  });

  group(
    'Variables do not percolate beyond the scope they were declared in',
    () {
      test('Non-closure scope', () {
        var flowAnalysisPrePass =
            FlowAnalysisPrePassForTesting<_Node, _Variable>();
        var v1 = _Variable('v1');
        var v2 = _Variable('v2');
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.declare(v1);
        flowAnalysisPrePass.declare(v2);
        flowAnalysisPrePass.read(v1);
        flowAnalysisPrePass.write(v1);
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.read(v2);
        flowAnalysisPrePass.write(v2);
        flowAnalysisPrePass.endNode(
          _Node(),
          isClosureOrLateVariableInitializer: true,
        );
        var innerNode = _Node();
        flowAnalysisPrePass.endNode(
          innerNode,
          isClosureOrLateVariableInitializer: false,
        );
        var outerNode = _Node();
        flowAnalysisPrePass.endNode(outerNode);
        flowAnalysisPrePass.finish();
        expect(flowAnalysisPrePass.readInNode(innerNode), isEmpty);
        expect(flowAnalysisPrePass.writtenInNode(innerNode), isEmpty);
        expect(flowAnalysisPrePass.readCapturedInNode(innerNode), isEmpty);
        expect(flowAnalysisPrePass.capturedInNode(innerNode), isEmpty);
        expect(flowAnalysisPrePass.readInNode(outerNode), isEmpty);
        expect(flowAnalysisPrePass.writtenInNode(outerNode), isEmpty);
        expect(flowAnalysisPrePass.readCapturedInNode(outerNode), isEmpty);
        expect(flowAnalysisPrePass.capturedInNode(outerNode), isEmpty);
      });

      test('Closure scope', () {
        var flowAnalysisPrePass =
            FlowAnalysisPrePassForTesting<_Node, _Variable>();
        var v1 = _Variable('v1');
        var v2 = _Variable('v2');
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.declare(v1);
        flowAnalysisPrePass.declare(v2);
        flowAnalysisPrePass.read(v1);
        flowAnalysisPrePass.write(v1);
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.read(v2);
        flowAnalysisPrePass.write(v2);
        flowAnalysisPrePass.endNode(
          _Node(),
          isClosureOrLateVariableInitializer: true,
        );
        var innerNode = _Node();
        flowAnalysisPrePass.endNode(
          innerNode,
          isClosureOrLateVariableInitializer: true,
        );
        var outerNode = _Node();
        flowAnalysisPrePass.endNode(outerNode);
        flowAnalysisPrePass.finish();
        expect(flowAnalysisPrePass.readInNode(innerNode), isEmpty);
        expect(flowAnalysisPrePass.writtenInNode(innerNode), isEmpty);
        expect(flowAnalysisPrePass.readCapturedInNode(innerNode), isEmpty);
        expect(flowAnalysisPrePass.capturedInNode(innerNode), isEmpty);
        expect(flowAnalysisPrePass.readInNode(outerNode), isEmpty);
        expect(flowAnalysisPrePass.writtenInNode(outerNode), isEmpty);
        expect(flowAnalysisPrePass.readCapturedInNode(outerNode), isEmpty);
        expect(flowAnalysisPrePass.capturedInNode(outerNode), isEmpty);
      });
    },
  );

  test('discardNode percolates declarations to enclosing node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.discardNode();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(
      flowAnalysisPrePass.declaredInNode(node),
      unorderedEquals([
        flowAnalysisPrePass.keyForVariable(v1),
        flowAnalysisPrePass.keyForVariable(v2),
      ]),
    );
  });

  test('discardNode percolates reads to enclosing node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.read(v2);
    flowAnalysisPrePass.discardNode();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(
      flowAnalysisPrePass.readInNode(node),
      unorderedEquals([
        flowAnalysisPrePass.keyForVariable(v1),
        flowAnalysisPrePass.keyForVariable(v2),
      ]),
    );
  });

  test('discardNode percolates writes to enclosing node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.write(v2);
    flowAnalysisPrePass.discardNode();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(
      flowAnalysisPrePass.writtenInNode(node),
      unorderedEquals([
        flowAnalysisPrePass.keyForVariable(v1),
        flowAnalysisPrePass.keyForVariable(v2),
      ]),
    );
  });

  test('discardNode percolates read captures to enclosing node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.read(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.discardNode();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(
      flowAnalysisPrePass.readCapturedInNode(node),
      unorderedEquals([
        flowAnalysisPrePass.keyForVariable(v1),
        flowAnalysisPrePass.keyForVariable(v2),
      ]),
    );
  });

  test('discardNode percolates write captures to enclosing node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.write(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.discardNode();
    flowAnalysisPrePass.endNode(node);
    flowAnalysisPrePass.finish();
    expect(
      flowAnalysisPrePass.capturedInNode(node),
      unorderedEquals([
        flowAnalysisPrePass.keyForVariable(v1),
        flowAnalysisPrePass.keyForVariable(v2),
      ]),
    );
  });

  test('deferNode allows deferring of node info', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    var v4 = _Variable('v4');
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.declare(v4);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.declare(v3);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v2);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    var info = flowAnalysisPrePass.deferNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v4);
    flowAnalysisPrePass.endNode(_Node());
    var node = _Node();
    flowAnalysisPrePass.storeInfo(node, info);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.declaredInNode(node), [
      flowAnalysisPrePass.keyForVariable(v3),
    ]);
    expect(
      flowAnalysisPrePass.writtenInNode(node),
      unorderedEquals([
        flowAnalysisPrePass.keyForVariable(v1),
        flowAnalysisPrePass.keyForVariable(v2),
      ]),
    );
    expect(flowAnalysisPrePass.capturedInNode(node), [
      flowAnalysisPrePass.keyForVariable(v2),
    ]);
  });

  test('moveDeclarationIntoCurrentNode moves a declaration from the '
      'enclosing node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var outerNode = _Node();
    var innerNode = _Node();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.declare(v2);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.moveDeclarationIntoCurrentNode(v1);
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.endNode(innerNode);
    flowAnalysisPrePass.endNode(outerNode);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.declaredInNode(innerNode), [
      flowAnalysisPrePass.keyForVariable(v1),
    ]);
    expect(flowAnalysisPrePass.writtenInNode(innerNode), isEmpty);
    expect(flowAnalysisPrePass.declaredInNode(outerNode), [
      flowAnalysisPrePass.keyForVariable(v2),
    ]);
    expect(flowAnalysisPrePass.writtenInNode(outerNode), isEmpty);
  });

  test('moveDeclarationIntoCurrentNode moves reads, writes, and captures '
      'from the enclosing node', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var outerNode = _Node();
    var innerNode = _Node();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.moveDeclarationIntoCurrentNode(v1);
    flowAnalysisPrePass.endNode(innerNode);
    flowAnalysisPrePass.endNode(outerNode);
    // If the reads, writes, and captures weren't moved, they would be
    // reported in `outerNode` (and `finish` would complain that `v1` is read
    // but not declared).
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.declaredInNode(innerNode), [
      flowAnalysisPrePass.keyForVariable(v1),
    ]);
    expect(flowAnalysisPrePass.declaredInNode(outerNode), isEmpty);
    expect(flowAnalysisPrePass.readInNode(outerNode), isEmpty);
    expect(flowAnalysisPrePass.writtenInNode(outerNode), isEmpty);
    expect(flowAnalysisPrePass.readCapturedInNode(outerNode), isEmpty);
    expect(flowAnalysisPrePass.capturedInNode(outerNode), isEmpty);
  });

  test('discardNode restores the reads, writes, and captures moved by '
      'moveDeclarationIntoCurrentNode', () {
    var flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var outerNode = _Node();
    var enclosingNode = _Node();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.declare(v1);
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.read(v1);
    flowAnalysisPrePass.write(v1);
    flowAnalysisPrePass.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    flowAnalysisPrePass.beginNode();
    flowAnalysisPrePass.moveDeclarationIntoCurrentNode(v1);
    flowAnalysisPrePass.discardNode();
    flowAnalysisPrePass.endNode(outerNode);
    flowAnalysisPrePass.endNode(enclosingNode);
    flowAnalysisPrePass.finish();
    expect(flowAnalysisPrePass.declaredInNode(outerNode), [
      flowAnalysisPrePass.keyForVariable(v1),
    ]);
    // Since `v1` is declared in `outerNode` again, its reads, writes, and
    // captures aren't reported in `enclosingNode` (and `finish` doesn't
    // complain that `v1` is read but not declared).
    expect(flowAnalysisPrePass.readInNode(enclosingNode), isEmpty);
    expect(flowAnalysisPrePass.writtenInNode(enclosingNode), isEmpty);
    expect(flowAnalysisPrePass.readCapturedInNode(enclosingNode), isEmpty);
    expect(flowAnalysisPrePass.capturedInNode(enclosingNode), isEmpty);
  });

  group('hasErrors:', () {
    test('is initially false', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.hasErrors, isFalse);
    });

    test('is set by markHasErrors before finish', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.markHasErrors();
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.hasErrors, isTrue);
    });

    test('is set by markHasErrors after finish', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.finish();
      flowAnalysisPrePass.markHasErrors();
      expect(flowAnalysisPrePass.hasErrors, isTrue);
    });

    test('is not set by moveDeclarationIntoCurrentNode if it only moves a '
        'declaration', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var v1 = _Variable('v1');
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.declare(v1);
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.moveDeclarationIntoCurrentNode(v1);
      flowAnalysisPrePass.read(v1);
      flowAnalysisPrePass.write(v1);
      flowAnalysisPrePass.endNode(_Node());
      flowAnalysisPrePass.endNode(_Node());
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.hasErrors, isFalse);
    });

    // Reads and writes that moveDeclarationIntoCurrentNode moves into the
    // current node can only come from invalid code, and flow analysis sees
    // them in the enclosing node.

    test('is set by moveDeclarationIntoCurrentNode if it moves a read', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var v1 = _Variable('v1');
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.declare(v1);
      flowAnalysisPrePass.read(v1);
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.moveDeclarationIntoCurrentNode(v1);
      flowAnalysisPrePass.endNode(_Node());
      flowAnalysisPrePass.endNode(_Node());
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.hasErrors, isTrue);
    });

    test('is set by moveDeclarationIntoCurrentNode if it moves a write', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var v1 = _Variable('v1');
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.declare(v1);
      flowAnalysisPrePass.write(v1);
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.moveDeclarationIntoCurrentNode(v1);
      flowAnalysisPrePass.endNode(_Node());
      flowAnalysisPrePass.endNode(_Node());
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.hasErrors, isTrue);
    });
  });

  group('implicitLoopWrites:', () {
    test('is empty if no implicit loop writes are recorded', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var v = _Variable('v');
      flowAnalysisPrePass.declare(v);
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      var loopNode = _Node();
      flowAnalysisPrePass.endNode(loopNode, isLoop: true);
      flowAnalysisPrePass.finish();
      expect(
        flowAnalysisPrePass.getInfoForNode(loopNode).implicitLoopWrites,
        isEmpty,
      );
    });

    test('contains the recorded implicit loop writes', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var v = _Variable('v');
      flowAnalysisPrePass.declare(v);
      flowAnalysisPrePass.beginNode();
      var loopNode = _Node();
      flowAnalysisPrePass.endNode(loopNode, isLoop: true);
      var loopInfo = flowAnalysisPrePass.getInfoForNode(loopNode);
      flowAnalysisPrePass.recordImplicitLoopWrite(loopInfo, v);
      flowAnalysisPrePass.finish();
      expect(loopInfo.implicitLoopWrites, {
        flowAnalysisPrePass.keyForVariable(v),
      });
      // The implicit write is not considered to be inside the loop.
      expect(loopInfo.written, isEmpty);
    });
  });

  group('thisVariables:', () {
    test('records variables declared with isThisVariable', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var thisVariable = _Variable('this');
      var v = _Variable('v');
      flowAnalysisPrePass.declare(thisVariable, isThisVariable: true);
      flowAnalysisPrePass.declare(v);
      flowAnalysisPrePass.read(thisVariable);
      flowAnalysisPrePass.read(v);
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.thisVariables, {
        flowAnalysisPrePass.keyForVariable(thisVariable),
      });
    });

    test('records this variables that are never read', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var thisVariable = _Variable('this');
      flowAnalysisPrePass.declare(thisVariable, isThisVariable: true);
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.thisVariables, {
        flowAnalysisPrePass.keyForVariable(thisVariable),
      });
    });

    test('is empty if no this variables are declared', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var v = _Variable('v');
      flowAnalysisPrePass.declare(v);
      flowAnalysisPrePass.read(v);
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.thisVariables, isEmpty);
    });

    test('reads of this variables are still recorded', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var thisVariable = _Variable('this');
      flowAnalysisPrePass.declare(thisVariable, isThisVariable: true);
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.read(thisVariable);
      var node = _Node();
      flowAnalysisPrePass.endNode(
        node,
        isClosureOrLateVariableInitializer: true,
      );
      flowAnalysisPrePass.finish();
      var key = flowAnalysisPrePass.keyForVariable(thisVariable);
      expect(flowAnalysisPrePass.readInNode(node), {key});
      expect(flowAnalysisPrePass.readCapturedInNode(node), isEmpty);
      expect(flowAnalysisPrePass.readAnywhere, {key});
      expect(flowAnalysisPrePass.readCapturedAnywhere, {key});
      expect(flowAnalysisPrePass.declaredAtTopLevel, {key});
    });
  });

  group('writtenAfter:', () {
    late FlowAnalysisPrePassForTesting<_Node, _Variable> flowAnalysisPrePass;
    late _Variable v;

    setUp(() {
      flowAnalysisPrePass = FlowAnalysisPrePassForTesting<_Node, _Variable>();
      v = _Variable('v');
      flowAnalysisPrePass.declare(v);
    });

    /// Records a closure with an empty body, and returns its node.
    _Node closure() {
      var node = _Node();
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.endNode(
        node,
        isClosureOrLateVariableInitializer: true,
      );
      return node;
    }

    Set<_Variable> writtenAfter(_Node node) => {
      for (var key in flowAnalysisPrePass.writtenAfterNode(node)!)
        flowAnalysisPrePass.variableForKey(key),
    };

    test('ignores writes before the closure', () {
      flowAnalysisPrePass.write(v);
      var node = closure();
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes writes after the closure', () {
      var node = closure();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
    });

    test('ignores writes inside the closure', () {
      var node = _Node();
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.endNode(
        node,
        isClosureOrLateVariableInitializer: true,
      );
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes writes before the closure in an enclosing loop', () {
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      var node = closure();
      flowAnalysisPrePass.endNode(_Node(), isLoop: true);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
    });

    test('includes writes after the closure in an enclosing loop', () {
      flowAnalysisPrePass.beginNode();
      var node = closure();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.endNode(_Node(), isLoop: true);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
    });

    test('includes writes in a loop that is not the immediate parent', () {
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.beginNode();
      var node = closure();
      flowAnalysisPrePass.endNode(_Node());
      flowAnalysisPrePass.endNode(_Node(), isLoop: true);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
    });

    test('ignores writes before the closure in an enclosing non-loop', () {
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      var node = closure();
      flowAnalysisPrePass.endNode(_Node());
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('ignores earlier writes to variables declared inside the loop', () {
      var v2 = _Variable('v2');
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.declare(v2);
      flowAnalysisPrePass.write(v2);
      var node = closure();
      flowAnalysisPrePass.endNode(_Node(), isLoop: true);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes later writes to variables declared inside the loop', () {
      var v2 = _Variable('v2');
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.declare(v2);
      var node = closure();
      flowAnalysisPrePass.write(v2);
      flowAnalysisPrePass.endNode(_Node(), isLoop: true);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v2});
    });

    test('ignores earlier writes to variables whose declaration was moved '
        'into the loop', () {
      var v2 = _Variable('v2');
      flowAnalysisPrePass.declare(v2);
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.moveDeclarationIntoCurrentNode(v2);
      flowAnalysisPrePass.write(v2);
      var node = closure();
      flowAnalysisPrePass.endNode(_Node(), isLoop: true);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes writes in a loop after the closure', () {
      var node = closure();
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.endNode(_Node(), isLoop: true);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
    });

    test('ignores writes in a loop before the closure', () {
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.endNode(_Node(), isLoop: true);
      var node = closure();
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes writes after a nested closure inside the outer one', () {
      var outerNode = _Node();
      flowAnalysisPrePass.beginNode();
      var innerNode = closure();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.endNode(
        outerNode,
        isClosureOrLateVariableInitializer: true,
      );
      flowAnalysisPrePass.finish();
      expect(writtenAfter(innerNode), {v});
      expect(writtenAfter(outerNode), isEmpty);
    });

    test('ignores earlier writes inside an enclosing closure', () {
      // Mimics `void g() { v = ...; () {}; }`. Even though `g` might be
      // called again after the inner closure is created, `writtenAfter`
      // doesn't need to account for that, because `v` is written in a
      // function other than the one that declares it, so it's in
      // `capturedAnywhere`.
      var outerNode = _Node();
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      var innerNode = closure();
      flowAnalysisPrePass.endNode(
        outerNode,
        isClosureOrLateVariableInitializer: true,
      );
      flowAnalysisPrePass.finish();
      expect(writtenAfter(innerNode), isEmpty);
      expect(flowAnalysisPrePass.capturedAnywhere, {
        flowAnalysisPrePass.keyForVariable(v),
      });
    });

    test('ignores writes inside an earlier closure', () {
      // Mimics `void h() { v = ...; } () {};`. Even though `h` might be
      // called after the closure is created, `writtenAfter` doesn't need to
      // account for that, because `v` is written in a function other than
      // the one that declares it, so it's in `capturedAnywhere`.
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.endNode(
        _Node(),
        isClosureOrLateVariableInitializer: true,
      );
      var node = closure();
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
      expect(flowAnalysisPrePass.capturedAnywhere, {
        flowAnalysisPrePass.keyForVariable(v),
      });
    });

    test('includes implicit loop writes for closures in the loop', () {
      // This mimics the analyzer's handling of `for (v in ...) { () {}; }`:
      // the explicit write is recorded before the loop node begins.
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.beginNode();
      var node = closure();
      var loopNode = _Node();
      flowAnalysisPrePass.endNode(loopNode, isLoop: true);
      flowAnalysisPrePass.recordImplicitLoopWrite(
        flowAnalysisPrePass.getInfoForNode(loopNode),
        v,
      );
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
      // The implicit write is not considered to be inside the loop.
      expect(flowAnalysisPrePass.writtenInNode(loopNode), isEmpty);
    });

    test('ignores implicit loop writes for closures after the loop', () {
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.beginNode();
      var loopNode = _Node();
      flowAnalysisPrePass.endNode(loopNode, isLoop: true);
      flowAnalysisPrePass.recordImplicitLoopWrite(
        flowAnalysisPrePass.getInfoForNode(loopNode),
        v,
      );
      var node = closure();
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('works with deferNode', () {
      // This mimics the way the CFE uses deferNode and storeInfo.
      flowAnalysisPrePass.beginNode();
      var node = closure();
      var info = flowAnalysisPrePass.deferNode(isLoop: true);
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.storeInfo(_Node(), info);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
    });

    test('uses the reserved write count for a write reserved before the '
        'closure', () {
      // This mimics the CFE's handling of `[v = e, () {}]`: the write is
      // registered after the closure is visited.
      var writeCount = flowAnalysisPrePass.reserveWriteCount();
      var node = closure();
      flowAnalysisPrePass.write(v, writeCount: writeCount);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), isEmpty);
      expect(flowAnalysisPrePass.writtenAnywhere, {
        flowAnalysisPrePass.keyForVariable(v),
      });
    });

    test('uses the reserved write count for a write reserved after the '
        'closure', () {
      var node = closure();
      var writeCount = flowAnalysisPrePass.reserveWriteCount();
      flowAnalysisPrePass.write(v, writeCount: writeCount);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
    });

    test('keeps write counts sorted when a reserved write is registered '
        'late', () {
      // The write at `writeCount` is registered after a later write, so it
      // must be inserted rather than appended; otherwise the last write would
      // appear to be before the closure.
      var writeCount = flowAnalysisPrePass.reserveWriteCount();
      var node = closure();
      flowAnalysisPrePass.write(v);
      flowAnalysisPrePass.write(v, writeCount: writeCount);
      flowAnalysisPrePass.finish();
      expect(writtenAfter(node), {v});
    });

    test('writtenAfterNode returns null for non-closures', () {
      var node = _Node();
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.endNode(node, isLoop: true);
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.writtenAfterNode(node), isNull);
    });

    group('exclusive groups:', () {
      test('ignores writes in a later arm', () {
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), isEmpty);
      });

      test('ignores writes later in the group but outside any arm', () {
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), isEmpty);
      });

      test('includes writes later in the same arm', () {
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes writes after the group', () {
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes writes in a later arm for closures outside any arm', () {
        flowAnalysisPrePass.beginExclusiveGroup();
        var node = closure();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('ignores writes in later arms of all enclosing groups', () {
        var v2 = _Variable('v2');
        flowAnalysisPrePass.declare(v2);
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.write(v2);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), isEmpty);
      });

      test('includes writes between the inner group and the end of the outer '
          'arm', () {
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('uses the outer arm for closures in an inner group but outside any '
          'inner arm', () {
        var v2 = _Variable('v2');
        flowAnalysisPrePass.declare(v2);
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.beginExclusiveGroup();
        var node = closure();
        flowAnalysisPrePass.beginArm();
        // Not excluded, since the closure isn't in an arm of the inner group.
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.beginArm();
        // Excluded, since the closure is in an earlier arm of the outer group.
        flowAnalysisPrePass.write(v2);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes a variable if only some later writes are excluded', () {
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes a variable if its last write is excluded but an earlier '
          'one is not', () {
        // The last write to `v` is excluded, but an earlier one (which is
        // still after the closure) is not.
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes writes in a later arm if the group is in a loop', () {
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        var node = closure();
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        flowAnalysisPrePass.endNode(_Node(), isLoop: true);
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('ignores writes in a later arm when using deferNode', () {
        // This mimics the way the CFE uses deferNode and storeInfo.
        flowAnalysisPrePass.beginExclusiveGroup();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.beginNode();
        var info = flowAnalysisPrePass.deferNode(
          isClosureOrLateVariableInitializer: true,
        );
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.beginArm();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.endArm();
        flowAnalysisPrePass.endExclusiveGroup();
        var node = _Node();
        flowAnalysisPrePass.storeInfo(node, info);
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), isEmpty);
      });
    });

    group('deferred function literal arguments:', () {
      /// Records a function literal argument (with an empty body), followed
      /// by a write to [v] in a later argument, and returns the function
      /// literal's node.
      _Node argumentList() {
        var node = closure();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(node),
        );
        return node;
      }

      void confirm(_Node node) =>
          flowAnalysisPrePass.confirmDeferredFunctionLiteralArgument(
            flowAnalysisPrePass.getInfoForNode(node),
          );

      test('includes writes later in the argument list if not confirmed', () {
        var node = argumentList();
        flowAnalysisPrePass.finish();
        expect(writtenAfter(node), {v});
      });

      test('ignores writes later in the argument list if confirmed', () {
        var node = argumentList();
        flowAnalysisPrePass.finish();
        confirm(node);
        expect(writtenAfter(node), isEmpty);
      });

      test('includes writes after the argument list', () {
        var node = argumentList();
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.finish();
        confirm(node);
        expect(writtenAfter(node), {v});
      });

      test('ignores writes later in the argument list for nested closures', () {
        var outerNode = _Node();
        flowAnalysisPrePass.beginNode();
        var innerNode = closure();
        flowAnalysisPrePass.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(outerNode),
        );
        flowAnalysisPrePass.finish();
        confirm(outerNode);
        expect(writtenAfter(innerNode), isEmpty);
      });

      test('includes writes inside the deferred literal after a nested '
          'closure', () {
        var v2 = _Variable('v2');
        var outerNode = _Node();
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.declare(v2);
        var innerNode = closure();
        flowAnalysisPrePass.write(v2);
        flowAnalysisPrePass.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(outerNode),
        );
        flowAnalysisPrePass.finish();
        confirm(outerNode);
        expect(writtenAfter(innerNode), {v2});
      });

      test('ignores writes later in the argument lists of all enclosing '
          'deferred literals', () {
        var v2 = _Variable('v2');
        flowAnalysisPrePass.declare(v2);
        var outerNode = _Node();
        flowAnalysisPrePass.beginNode();
        var middleNode = _Node();
        flowAnalysisPrePass.beginNode();
        var innerNode = closure();
        flowAnalysisPrePass.endNode(
          middleNode,
          isClosureOrLateVariableInitializer: true,
        );
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(middleNode),
        );
        flowAnalysisPrePass.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        flowAnalysisPrePass.write(v2);
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(outerNode),
        );
        flowAnalysisPrePass.finish();
        confirm(outerNode);
        confirm(middleNode);
        expect(writtenAfter(innerNode), isEmpty);
      });

      test('includes writes later in the argument list of an unconfirmed '
          'enclosing literal', () {
        var v2 = _Variable('v2');
        flowAnalysisPrePass.declare(v2);
        var outerNode = _Node();
        flowAnalysisPrePass.beginNode();
        var middleNode = _Node();
        flowAnalysisPrePass.beginNode();
        var innerNode = closure();
        flowAnalysisPrePass.endNode(
          middleNode,
          isClosureOrLateVariableInitializer: true,
        );
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(middleNode),
        );
        flowAnalysisPrePass.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        flowAnalysisPrePass.write(v2);
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(outerNode),
        );
        flowAnalysisPrePass.finish();
        confirm(middleNode);
        expect(writtenAfter(innerNode), {v2});
      });

      test('ignores writes later in the argument list for closures in a loop '
          'inside the deferred literal', () {
        var v2 = _Variable('v2');
        flowAnalysisPrePass.declare(v2);
        var outerNode = _Node();
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.beginNode();
        flowAnalysisPrePass.write(v2);
        var innerNode = closure();
        flowAnalysisPrePass.endNode(_Node(), isLoop: true);
        flowAnalysisPrePass.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        flowAnalysisPrePass.write(v);
        flowAnalysisPrePass.recordFunctionLiteralArgument(
          flowAnalysisPrePass.getInfoForNode(outerNode),
        );
        flowAnalysisPrePass.finish();
        confirm(outerNode);
        // `v2` is still included, because of the loop.
        expect(writtenAfter(innerNode), {v2});
      });

      test('may be confirmed more than once', () {
        var node = argumentList();
        flowAnalysisPrePass.finish();
        confirm(node);
        expect(writtenAfter(node), isEmpty);
        confirm(node);
        expect(writtenAfter(node), isEmpty);
      });
    });

    group('for loop header variables:', () {
      late _Variable h;
      late _Node loopNode;

      setUp(() {
        h = _Variable('h');
        loopNode = _Node();
      });

      /// Mimics the pre-traversal of `for (var h = D; E; U) S`, where the
      /// callbacks visit `D`, `E`, `U`, and `S`.
      ///
      /// The updaters are visited before the body (as the CFE does) unless
      /// [updatersLast] is `true`, in which case they're visited after it (as
      /// the analyzer does).
      void forLoop({
        required bool updatersLast,
        void Function()? initializer,
        void Function()? condition,
        void Function()? updaters,
        void Function()? body,
      }) {
        flowAnalysisPrePass.declare(h);
        initializer?.call();
        flowAnalysisPrePass.beginNode();
        condition?.call();
        void visitUpdaters() {
          flowAnalysisPrePass.beginForLoopUpdaters();
          updaters?.call();
          flowAnalysisPrePass.endForLoopUpdaters();
        }

        if (!updatersLast) visitUpdaters();
        body?.call();
        if (updatersLast) visitUpdaters();
        flowAnalysisPrePass.endNode(loopNode, isLoop: true);
        flowAnalysisPrePass.recordForLoopHeaderVariables(
          flowAnalysisPrePass.getInfoForNode(loopNode),
          [h],
        );
      }

      void writeH() => flowAnalysisPrePass.write(h);

      for (var updatersLast in [false, true]) {
        group(
          updatersLast ? 'updaters visited last:' : 'updaters visited first:',
          () {
            test('closure in initializer, write in condition', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                initializer: () => node = closure(),
                condition: writeH,
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in initializer, write in body', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                initializer: () => node = closure(),
                body: writeH,
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in initializer, write in updaters', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                initializer: () => node = closure(),
                updaters: writeH,
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in condition, earlier write in condition', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                condition: () {
                  writeH();
                  node = closure();
                },
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in condition, later write in condition', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                condition: () {
                  node = closure();
                  writeH();
                },
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in condition, write in body', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                condition: () => node = closure(),
                body: writeH,
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in condition, write in updaters', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                condition: () => node = closure(),
                updaters: writeH,
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in body, write in condition', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                condition: writeH,
                body: () => node = closure(),
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in body, earlier write in body', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                body: () {
                  writeH();
                  node = closure();
                },
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in body, later write in body', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                body: () {
                  node = closure();
                  writeH();
                },
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in body, write in updaters', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                updaters: writeH,
                body: () => node = closure(),
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in updaters, write in initializer', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                initializer: writeH,
                updaters: () => node = closure(),
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in updaters, write in condition', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                condition: writeH,
                updaters: () => node = closure(),
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in updaters, write in body', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                updaters: () => node = closure(),
                body: writeH,
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in updaters, earlier write in updaters', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                updaters: () {
                  writeH();
                  node = closure();
                },
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in updaters, later write in updaters', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                updaters: () {
                  node = closure();
                  writeH();
                },
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure after the loop, write in updaters', () {
              forLoop(updatersLast: updatersLast, updaters: writeH);
              var node = closure();
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('other variables are unaffected', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                condition: () => flowAnalysisPrePass.write(v),
                updaters: () => flowAnalysisPrePass.write(v),
                body: () => node = closure(),
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {v});
            });

            test('closure and earlier write in a nested loop in the body', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                body: () {
                  flowAnalysisPrePass.beginNode();
                  writeH();
                  node = closure();
                  flowAnalysisPrePass.endNode(_Node(), isLoop: true);
                },
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in a nested loop in the updaters, write in body', () {
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                updaters: () {
                  flowAnalysisPrePass.beginNode();
                  node = closure();
                  flowAnalysisPrePass.endNode(_Node(), isLoop: true);
                },
                body: writeH,
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {h});
            });

            test('closure in updaters, write to a body variable', () {
              // The variable is declared in the body. The body executes before
              // the updaters in each iteration, and has a fresh copy of the
              // variable each time, so the write isn't after the closure (even
              // though the CFE visits it after).
              var w = _Variable('w');
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                updaters: () => node = closure(),
                body: () {
                  flowAnalysisPrePass.declare(w);
                  flowAnalysisPrePass.write(w);
                },
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('closure in body, write to an updater variable', () {
              // The variable is declared in the updaters. The updaters execute
              // after the body in each iteration, so the write is after the
              // closure (even though the CFE visits it before).
              var w = _Variable('w');
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                updaters: () {
                  flowAnalysisPrePass.declare(w);
                  flowAnalysisPrePass.write(w);
                },
                body: () => node = closure(),
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), {w});
            });

            test('closure in body, nested header write in updaters', () {
              // The write is in the updaters of a loop nested in the updaters,
              // to that loop's header variable, so it operates on a copy of the
              // variable that didn't exist when the closure was created.
              var h2 = _Variable('h2');
              var nestedLoop = _Node();
              late _Node node;
              forLoop(
                updatersLast: updatersLast,
                updaters: () {
                  flowAnalysisPrePass.declare(h2);
                  flowAnalysisPrePass.beginNode();
                  flowAnalysisPrePass.beginForLoopUpdaters();
                  flowAnalysisPrePass.write(h2);
                  flowAnalysisPrePass.endForLoopUpdaters();
                  flowAnalysisPrePass.endNode(nestedLoop, isLoop: true);
                  flowAnalysisPrePass.recordForLoopHeaderVariables(
                    flowAnalysisPrePass.getInfoForNode(nestedLoop),
                    [h2],
                  );
                },
                body: () => node = closure(),
              );
              flowAnalysisPrePass.finish();
              expect(writtenAfter(node), isEmpty);
            });

            test('header variable is still written in the loop node', () {
              forLoop(updatersLast: updatersLast, updaters: writeH);
              flowAnalysisPrePass.finish();
              expect(flowAnalysisPrePass.writtenInNode(loopNode), {
                flowAnalysisPrePass.keyForVariable(h),
              });
            });
          },
        );
      }
    });
  });

  group('Final assertions:', () {
    bool assertionsEnabled = false;
    assert(assertionsEnabled = true);
    var asserts = assertionsEnabled
        ? throwsA(TypeMatcher<AssertionError>())
        : returnsNormally;

    test('finish may not be called twice', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.finish();
      expect(flowAnalysisPrePass.finish, asserts);
    });

    test('recordForLoopHeaderVariables requires the updaters to be marked', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var h = _Variable('h');
      var loopNode = _Node();
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.declare(h);
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.endNode(loopNode, isLoop: true);
      expect(
        () => flowAnalysisPrePass.recordForLoopHeaderVariables(
          flowAnalysisPrePass.getInfoForNode(loopNode),
          [h],
        ),
        asserts,
      );
    });

    test('all deferred infos must be stored', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginNode();
      flowAnalysisPrePass.deferNode();
      expect(flowAnalysisPrePass.finish, asserts);
    });

    test('all open nodes must be closed or deferred', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginNode();
      expect(flowAnalysisPrePass.finish, asserts);
    });

    test('all read variables must be declared', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var v1 = _Variable('v1');
      flowAnalysisPrePass.read(v1);
      expect(flowAnalysisPrePass.finish, asserts);
    });

    test('all written variables must be declared', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      var v1 = _Variable('v1');
      flowAnalysisPrePass.write(v1);
      expect(flowAnalysisPrePass.finish, asserts);
    });

    test('writtenAfter may not be queried before finish', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginNode();
      var info = flowAnalysisPrePass.deferNode(
        isClosureOrLateVariableInitializer: true,
      );
      expect(() => flowAnalysisPrePass.writtenAfter(info), asserts);
    });

    test('writtenAfter may only be queried for closures', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginNode();
      var info = flowAnalysisPrePass.deferNode(isLoop: true);
      flowAnalysisPrePass.storeInfo(_Node(), info);
      flowAnalysisPrePass.finish();
      expect(() => flowAnalysisPrePass.writtenAfter(info), asserts);
    });

    test('all exclusive groups must be ended', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginExclusiveGroup();
      expect(flowAnalysisPrePass.finish, asserts);
    });

    test('all arms must be ended', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginExclusiveGroup();
      flowAnalysisPrePass.beginArm();
      expect(flowAnalysisPrePass.endExclusiveGroup, asserts);
    });

    test('arms must be inside exclusive groups', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      expect(flowAnalysisPrePass.beginArm, asserts);
    });

    test('arms of the same exclusive group may not nest', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginExclusiveGroup();
      flowAnalysisPrePass.beginArm();
      expect(flowAnalysisPrePass.beginArm, asserts);
    });

    test('only closures may be recorded as function literal arguments', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginNode();
      var info = flowAnalysisPrePass.deferNode(isLoop: true);
      expect(
        () => flowAnalysisPrePass.recordFunctionLiteralArgument(info),
        asserts,
      );
    });

    test('function literal arguments may not be confirmed before finish', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginNode();
      var info = flowAnalysisPrePass.deferNode(
        isClosureOrLateVariableInitializer: true,
      );
      flowAnalysisPrePass.recordFunctionLiteralArgument(info);
      expect(
        () => flowAnalysisPrePass.confirmDeferredFunctionLiteralArgument(info),
        asserts,
      );
    });

    test('function literal arguments must be recorded before being '
        'confirmed', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginNode();
      var info = flowAnalysisPrePass.deferNode(
        isClosureOrLateVariableInitializer: true,
      );
      flowAnalysisPrePass.storeInfo(_Node(), info);
      flowAnalysisPrePass.finish();
      expect(
        () => flowAnalysisPrePass.confirmDeferredFunctionLiteralArgument(info),
        asserts,
      );
    });

    test('function literal arguments may not be confirmed after writtenAfter '
        'is queried', () {
      var flowAnalysisPrePass =
          FlowAnalysisPrePassForTesting<_Node, _Variable>();
      flowAnalysisPrePass.beginNode();
      var info = flowAnalysisPrePass.deferNode(
        isClosureOrLateVariableInitializer: true,
      );
      flowAnalysisPrePass.recordFunctionLiteralArgument(info);
      flowAnalysisPrePass.storeInfo(_Node(), info);
      flowAnalysisPrePass.finish();
      flowAnalysisPrePass.writtenAfter(info);
      expect(
        () => flowAnalysisPrePass.confirmDeferredFunctionLiteralArgument(info),
        asserts,
      );
    });
  });
}

class _Node {}

class _Variable {
  final String name;

  new(this.name);

  @override
  String toString() => name;
}
