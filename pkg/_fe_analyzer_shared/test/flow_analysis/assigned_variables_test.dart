// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/type_inference/assigned_variables.dart';
import 'package:test/test.dart';

main() {
  test('readCapturedAnywhere records reads in closures', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.declare(v3);
    assignedVariables.read(v1);
    assignedVariables.beginNode();
    assignedVariables.read(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.read(v3);
    assignedVariables.finish();
    expect(assignedVariables.readCapturedAnywhere, {
      assignedVariables.keyForVariable(v2),
    });
  });

  test('readCapturedAnywhere does not record variables local to a closure', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.declare(v2);
    assignedVariables.read(v1);
    assignedVariables.read(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.finish();
    expect(assignedVariables.readCapturedAnywhere, {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('capturedAnywhere records assignments in closures', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.declare(v3);
    assignedVariables.write(v1);
    assignedVariables.beginNode();
    assignedVariables.write(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.write(v3);
    assignedVariables.finish();
    expect(assignedVariables.capturedAnywhere, {
      assignedVariables.keyForVariable(v2),
    });
  });

  test('capturedAnywhere does not record variables local to a closure', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.declare(v2);
    assignedVariables.write(v1);
    assignedVariables.write(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.finish();
    expect(assignedVariables.capturedAnywhere, {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('readAnywhere records all reads', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.declare(v3);
    assignedVariables.read(v1);
    assignedVariables.beginNode();
    assignedVariables.read(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.read(v3);
    assignedVariables.finish();
    expect(assignedVariables.readAnywhere, {
      assignedVariables.keyForVariable(v1),
      assignedVariables.keyForVariable(v2),
      assignedVariables.keyForVariable(v3),
    });
  });

  test('writtenAnywhere records all assignments', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.declare(v3);
    assignedVariables.write(v1);
    assignedVariables.beginNode();
    assignedVariables.write(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.write(v3);
    assignedVariables.finish();
    expect(assignedVariables.writtenAnywhere, {
      assignedVariables.keyForVariable(v1),
      assignedVariables.keyForVariable(v2),
      assignedVariables.keyForVariable(v3),
    });
  });

  test('readInNode ignores reads outside the node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.read(v1);
    assignedVariables.beginNode();
    var node = _Node();
    assignedVariables.endNode(node);
    assignedVariables.read(v2);
    assignedVariables.finish();
    expect(assignedVariables.readInNode(node), isEmpty);
  });

  test('readInNode records reads inside the node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    var node = _Node();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(assignedVariables.readInNode(node), {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('readInNode records reads in a nested node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    assignedVariables.endNode(_Node());
    var node = _Node();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(assignedVariables.readInNode(node), {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('readInNode records reads in a closure', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    var node = _Node();
    assignedVariables.endNode(node, isClosureOrLateVariableInitializer: true);
    assignedVariables.finish();
    expect(assignedVariables.readInNode(node), {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('writtenInNode ignores assignments outside the node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.write(v1);
    assignedVariables.beginNode();
    var node = _Node();
    assignedVariables.endNode(node);
    assignedVariables.write(v2);
    assignedVariables.finish();
    expect(assignedVariables.writtenInNode(node), isEmpty);
  });

  test('writtenInNode records assignments inside the node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    var node = _Node();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(assignedVariables.writtenInNode(node), {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('writtenInNode records assignments in a nested node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    assignedVariables.endNode(_Node());
    var node = _Node();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(assignedVariables.writtenInNode(node), {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('writtenInNode records assignments in a closure', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    var node = _Node();
    assignedVariables.endNode(node, isClosureOrLateVariableInitializer: true);
    assignedVariables.finish();
    expect(assignedVariables.writtenInNode(node), {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('readCapturedInNode ignores reads in non-nested closures', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.beginNode();
    var node = _Node();
    assignedVariables.endNode(node);
    assignedVariables.beginNode();
    assignedVariables.read(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.finish();
    expect(assignedVariables.readCapturedInNode(node), isEmpty);
  });

  test('readCapturedInNode records assignments in nested closures', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    var innerNode = _Node();
    assignedVariables.endNode(innerNode);
    var outerNode = _Node();
    assignedVariables.endNode(outerNode);
    assignedVariables.finish();
    expect(assignedVariables.readCapturedInNode(innerNode), {
      assignedVariables.keyForVariable(v1),
    });
    expect(assignedVariables.readCapturedInNode(outerNode), {
      assignedVariables.keyForVariable(v1),
    });
  });

  test('capturedInNode ignores assignments in non-nested closures', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.beginNode();
    var node = _Node();
    assignedVariables.endNode(node);
    assignedVariables.beginNode();
    assignedVariables.write(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.finish();
    expect(assignedVariables.capturedInNode(node), isEmpty);
  });

  test('capturedInNode records assignments in nested closures', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    assignedVariables.declare(v1);
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    var innerNode = _Node();
    assignedVariables.endNode(innerNode);
    var outerNode = _Node();
    assignedVariables.endNode(outerNode);
    assignedVariables.finish();
    expect(assignedVariables.capturedInNode(innerNode), {
      assignedVariables.keyForVariable(v1),
    });
    expect(assignedVariables.capturedInNode(outerNode), {
      assignedVariables.keyForVariable(v1),
    });
  });

  group(
    'Variables do not percolate beyond the scope they were declared in',
    () {
      test('Non-closure scope', () {
        var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
        var v1 = _Variable('v1');
        var v2 = _Variable('v2');
        assignedVariables.beginNode();
        assignedVariables.beginNode();
        assignedVariables.declare(v1);
        assignedVariables.declare(v2);
        assignedVariables.read(v1);
        assignedVariables.write(v1);
        assignedVariables.beginNode();
        assignedVariables.read(v2);
        assignedVariables.write(v2);
        assignedVariables.endNode(
          _Node(),
          isClosureOrLateVariableInitializer: true,
        );
        var innerNode = _Node();
        assignedVariables.endNode(
          innerNode,
          isClosureOrLateVariableInitializer: false,
        );
        var outerNode = _Node();
        assignedVariables.endNode(outerNode);
        assignedVariables.finish();
        expect(assignedVariables.readInNode(innerNode), isEmpty);
        expect(assignedVariables.writtenInNode(innerNode), isEmpty);
        expect(assignedVariables.readCapturedInNode(innerNode), isEmpty);
        expect(assignedVariables.capturedInNode(innerNode), isEmpty);
        expect(assignedVariables.readInNode(outerNode), isEmpty);
        expect(assignedVariables.writtenInNode(outerNode), isEmpty);
        expect(assignedVariables.readCapturedInNode(outerNode), isEmpty);
        expect(assignedVariables.capturedInNode(outerNode), isEmpty);
      });

      test('Closure scope', () {
        var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
        var v1 = _Variable('v1');
        var v2 = _Variable('v2');
        assignedVariables.beginNode();
        assignedVariables.beginNode();
        assignedVariables.declare(v1);
        assignedVariables.declare(v2);
        assignedVariables.read(v1);
        assignedVariables.write(v1);
        assignedVariables.beginNode();
        assignedVariables.read(v2);
        assignedVariables.write(v2);
        assignedVariables.endNode(
          _Node(),
          isClosureOrLateVariableInitializer: true,
        );
        var innerNode = _Node();
        assignedVariables.endNode(
          innerNode,
          isClosureOrLateVariableInitializer: true,
        );
        var outerNode = _Node();
        assignedVariables.endNode(outerNode);
        assignedVariables.finish();
        expect(assignedVariables.readInNode(innerNode), isEmpty);
        expect(assignedVariables.writtenInNode(innerNode), isEmpty);
        expect(assignedVariables.readCapturedInNode(innerNode), isEmpty);
        expect(assignedVariables.capturedInNode(innerNode), isEmpty);
        expect(assignedVariables.readInNode(outerNode), isEmpty);
        expect(assignedVariables.writtenInNode(outerNode), isEmpty);
        expect(assignedVariables.readCapturedInNode(outerNode), isEmpty);
        expect(assignedVariables.capturedInNode(outerNode), isEmpty);
      });
    },
  );

  test('discardNode percolates declarations to enclosing node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.discardNode();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(
      assignedVariables.declaredInNode(node),
      unorderedEquals([
        assignedVariables.keyForVariable(v1),
        assignedVariables.keyForVariable(v2),
      ]),
    );
  });

  test('discardNode percolates reads to enclosing node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    assignedVariables.read(v2);
    assignedVariables.discardNode();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(
      assignedVariables.readInNode(node),
      unorderedEquals([
        assignedVariables.keyForVariable(v1),
        assignedVariables.keyForVariable(v2),
      ]),
    );
  });

  test('discardNode percolates writes to enclosing node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    assignedVariables.write(v2);
    assignedVariables.discardNode();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(
      assignedVariables.writtenInNode(node),
      unorderedEquals([
        assignedVariables.keyForVariable(v1),
        assignedVariables.keyForVariable(v2),
      ]),
    );
  });

  test('discardNode percolates read captures to enclosing node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    assignedVariables.read(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.discardNode();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(
      assignedVariables.readCapturedInNode(node),
      unorderedEquals([
        assignedVariables.keyForVariable(v1),
        assignedVariables.keyForVariable(v2),
      ]),
    );
  });

  test('discardNode percolates write captures to enclosing node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var node = _Node();
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    assignedVariables.write(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.discardNode();
    assignedVariables.endNode(node);
    assignedVariables.finish();
    expect(
      assignedVariables.capturedInNode(node),
      unorderedEquals([
        assignedVariables.keyForVariable(v1),
        assignedVariables.keyForVariable(v2),
      ]),
    );
  });

  test('deferNode allows deferring of node info', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var v3 = _Variable('v3');
    var v4 = _Variable('v4');
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.declare(v4);
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    assignedVariables.declare(v3);
    assignedVariables.beginNode();
    assignedVariables.write(v2);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    var info = assignedVariables.deferNode();
    assignedVariables.beginNode();
    assignedVariables.write(v4);
    assignedVariables.endNode(_Node());
    var node = _Node();
    assignedVariables.storeInfo(node, info);
    assignedVariables.finish();
    expect(assignedVariables.declaredInNode(node), [
      assignedVariables.keyForVariable(v3),
    ]);
    expect(
      assignedVariables.writtenInNode(node),
      unorderedEquals([
        assignedVariables.keyForVariable(v1),
        assignedVariables.keyForVariable(v2),
      ]),
    );
    expect(assignedVariables.capturedInNode(node), [
      assignedVariables.keyForVariable(v2),
    ]);
  });

  test('moveDeclarationIntoCurrentNode moves a declaration from the '
      'enclosing node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var v2 = _Variable('v2');
    var outerNode = _Node();
    var innerNode = _Node();
    assignedVariables.beginNode();
    assignedVariables.declare(v1);
    assignedVariables.declare(v2);
    assignedVariables.beginNode();
    assignedVariables.moveDeclarationIntoCurrentNode(v1);
    assignedVariables.write(v1);
    assignedVariables.endNode(innerNode);
    assignedVariables.endNode(outerNode);
    assignedVariables.finish();
    expect(assignedVariables.declaredInNode(innerNode), [
      assignedVariables.keyForVariable(v1),
    ]);
    expect(assignedVariables.writtenInNode(innerNode), isEmpty);
    expect(assignedVariables.declaredInNode(outerNode), [
      assignedVariables.keyForVariable(v2),
    ]);
    expect(assignedVariables.writtenInNode(outerNode), isEmpty);
  });

  test('moveDeclarationIntoCurrentNode moves reads, writes, and captures '
      'from the enclosing node', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var outerNode = _Node();
    var innerNode = _Node();
    assignedVariables.beginNode();
    assignedVariables.declare(v1);
    assignedVariables.read(v1);
    assignedVariables.write(v1);
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.beginNode();
    assignedVariables.write(v1);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.beginNode();
    assignedVariables.moveDeclarationIntoCurrentNode(v1);
    assignedVariables.endNode(innerNode);
    assignedVariables.endNode(outerNode);
    // If the reads, writes, and captures weren't moved, they would be
    // reported in `outerNode` (and `finish` would complain that `v1` is read
    // but not declared).
    assignedVariables.finish();
    expect(assignedVariables.declaredInNode(innerNode), [
      assignedVariables.keyForVariable(v1),
    ]);
    expect(assignedVariables.declaredInNode(outerNode), isEmpty);
    expect(assignedVariables.readInNode(outerNode), isEmpty);
    expect(assignedVariables.writtenInNode(outerNode), isEmpty);
    expect(assignedVariables.readCapturedInNode(outerNode), isEmpty);
    expect(assignedVariables.capturedInNode(outerNode), isEmpty);
  });

  test('discardNode restores the reads, writes, and captures moved by '
      'moveDeclarationIntoCurrentNode', () {
    var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
    var v1 = _Variable('v1');
    var outerNode = _Node();
    var enclosingNode = _Node();
    assignedVariables.beginNode();
    assignedVariables.beginNode();
    assignedVariables.declare(v1);
    assignedVariables.read(v1);
    assignedVariables.write(v1);
    assignedVariables.beginNode();
    assignedVariables.read(v1);
    assignedVariables.write(v1);
    assignedVariables.endNode(
      _Node(),
      isClosureOrLateVariableInitializer: true,
    );
    assignedVariables.beginNode();
    assignedVariables.moveDeclarationIntoCurrentNode(v1);
    assignedVariables.discardNode();
    assignedVariables.endNode(outerNode);
    assignedVariables.endNode(enclosingNode);
    assignedVariables.finish();
    expect(assignedVariables.declaredInNode(outerNode), [
      assignedVariables.keyForVariable(v1),
    ]);
    // Since `v1` is declared in `outerNode` again, its reads, writes, and
    // captures aren't reported in `enclosingNode` (and `finish` doesn't
    // complain that `v1` is read but not declared).
    expect(assignedVariables.readInNode(enclosingNode), isEmpty);
    expect(assignedVariables.writtenInNode(enclosingNode), isEmpty);
    expect(assignedVariables.readCapturedInNode(enclosingNode), isEmpty);
    expect(assignedVariables.capturedInNode(enclosingNode), isEmpty);
  });

  group('writtenAfter:', () {
    late AssignedVariablesForTesting<_Node, _Variable> assignedVariables;
    late _Variable v;

    setUp(() {
      assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      v = _Variable('v');
      assignedVariables.declare(v);
    });

    /// Records a closure with an empty body, and returns its node.
    _Node closure() {
      var node = _Node();
      assignedVariables.beginNode();
      assignedVariables.endNode(node, isClosureOrLateVariableInitializer: true);
      return node;
    }

    Set<_Variable> writtenAfter(_Node node) => {
      for (var key in assignedVariables.writtenAfterNode(node)!)
        assignedVariables.variableForKey(key),
    };

    test('ignores writes before the closure', () {
      assignedVariables.write(v);
      var node = closure();
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes writes after the closure', () {
      var node = closure();
      assignedVariables.write(v);
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
    });

    test('ignores writes inside the closure', () {
      var node = _Node();
      assignedVariables.beginNode();
      assignedVariables.write(v);
      assignedVariables.endNode(node, isClosureOrLateVariableInitializer: true);
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes writes before the closure in an enclosing loop', () {
      assignedVariables.beginNode();
      assignedVariables.write(v);
      var node = closure();
      assignedVariables.endNode(_Node(), isLoop: true);
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
    });

    test('includes writes after the closure in an enclosing loop', () {
      assignedVariables.beginNode();
      var node = closure();
      assignedVariables.write(v);
      assignedVariables.endNode(_Node(), isLoop: true);
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
    });

    test('includes writes in a loop that is not the immediate parent', () {
      assignedVariables.beginNode();
      assignedVariables.write(v);
      assignedVariables.beginNode();
      var node = closure();
      assignedVariables.endNode(_Node());
      assignedVariables.endNode(_Node(), isLoop: true);
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
    });

    test('ignores writes before the closure in an enclosing non-loop', () {
      assignedVariables.beginNode();
      assignedVariables.write(v);
      var node = closure();
      assignedVariables.endNode(_Node());
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('ignores earlier writes to variables declared inside the loop', () {
      var v2 = _Variable('v2');
      assignedVariables.beginNode();
      assignedVariables.declare(v2);
      assignedVariables.write(v2);
      var node = closure();
      assignedVariables.endNode(_Node(), isLoop: true);
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes later writes to variables declared inside the loop', () {
      var v2 = _Variable('v2');
      assignedVariables.beginNode();
      assignedVariables.declare(v2);
      var node = closure();
      assignedVariables.write(v2);
      assignedVariables.endNode(_Node(), isLoop: true);
      assignedVariables.finish();
      expect(writtenAfter(node), {v2});
    });

    test('ignores earlier writes to variables whose declaration was moved '
        'into the loop', () {
      var v2 = _Variable('v2');
      assignedVariables.declare(v2);
      assignedVariables.beginNode();
      assignedVariables.moveDeclarationIntoCurrentNode(v2);
      assignedVariables.write(v2);
      var node = closure();
      assignedVariables.endNode(_Node(), isLoop: true);
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes writes in a loop after the closure', () {
      var node = closure();
      assignedVariables.beginNode();
      assignedVariables.write(v);
      assignedVariables.endNode(_Node(), isLoop: true);
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
    });

    test('ignores writes in a loop before the closure', () {
      assignedVariables.beginNode();
      assignedVariables.write(v);
      assignedVariables.endNode(_Node(), isLoop: true);
      var node = closure();
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('includes writes after a nested closure inside the outer one', () {
      var outerNode = _Node();
      assignedVariables.beginNode();
      var innerNode = closure();
      assignedVariables.write(v);
      assignedVariables.endNode(
        outerNode,
        isClosureOrLateVariableInitializer: true,
      );
      assignedVariables.finish();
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
      assignedVariables.beginNode();
      assignedVariables.write(v);
      var innerNode = closure();
      assignedVariables.endNode(
        outerNode,
        isClosureOrLateVariableInitializer: true,
      );
      assignedVariables.finish();
      expect(writtenAfter(innerNode), isEmpty);
      expect(assignedVariables.capturedAnywhere, {
        assignedVariables.keyForVariable(v),
      });
    });

    test('ignores writes inside an earlier closure', () {
      // Mimics `void h() { v = ...; } () {};`. Even though `h` might be
      // called after the closure is created, `writtenAfter` doesn't need to
      // account for that, because `v` is written in a function other than
      // the one that declares it, so it's in `capturedAnywhere`.
      assignedVariables.beginNode();
      assignedVariables.write(v);
      assignedVariables.endNode(
        _Node(),
        isClosureOrLateVariableInitializer: true,
      );
      var node = closure();
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
      expect(assignedVariables.capturedAnywhere, {
        assignedVariables.keyForVariable(v),
      });
    });

    test('includes implicit loop writes for closures in the loop', () {
      // This mimics the analyzer's handling of `for (v in ...) { () {}; }`:
      // the explicit write is recorded before the loop node begins.
      assignedVariables.write(v);
      assignedVariables.beginNode();
      var node = closure();
      var loopNode = _Node();
      assignedVariables.endNode(loopNode, isLoop: true);
      assignedVariables.recordImplicitLoopWrite(
        assignedVariables.getInfoForNode(loopNode),
        v,
      );
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
      // The implicit write is not considered to be inside the loop.
      expect(assignedVariables.writtenInNode(loopNode), isEmpty);
    });

    test('ignores implicit loop writes for closures after the loop', () {
      assignedVariables.write(v);
      assignedVariables.beginNode();
      var loopNode = _Node();
      assignedVariables.endNode(loopNode, isLoop: true);
      assignedVariables.recordImplicitLoopWrite(
        assignedVariables.getInfoForNode(loopNode),
        v,
      );
      var node = closure();
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
    });

    test('works with deferNode', () {
      // This mimics the way the CFE uses deferNode and storeInfo.
      assignedVariables.beginNode();
      var node = closure();
      var info = assignedVariables.deferNode(isLoop: true);
      assignedVariables.write(v);
      assignedVariables.storeInfo(_Node(), info);
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
    });

    test('uses the reserved write count for a write reserved before the '
        'closure', () {
      // This mimics the CFE's handling of `[v = e, () {}]`: the write is
      // registered after the closure is visited.
      var writeCount = assignedVariables.reserveWriteCount();
      var node = closure();
      assignedVariables.write(v, writeCount: writeCount);
      assignedVariables.finish();
      expect(writtenAfter(node), isEmpty);
      expect(assignedVariables.writtenAnywhere, {
        assignedVariables.keyForVariable(v),
      });
    });

    test('uses the reserved write count for a write reserved after the '
        'closure', () {
      var node = closure();
      var writeCount = assignedVariables.reserveWriteCount();
      assignedVariables.write(v, writeCount: writeCount);
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
    });

    test('keeps write counts sorted when a reserved write is registered '
        'late', () {
      // The write at `writeCount` is registered after a later write, so it
      // must be inserted rather than appended; otherwise the last write would
      // appear to be before the closure.
      var writeCount = assignedVariables.reserveWriteCount();
      var node = closure();
      assignedVariables.write(v);
      assignedVariables.write(v, writeCount: writeCount);
      assignedVariables.finish();
      expect(writtenAfter(node), {v});
    });

    test('writtenAfterNode returns null for non-closures', () {
      var node = _Node();
      assignedVariables.beginNode();
      assignedVariables.endNode(node, isLoop: true);
      assignedVariables.finish();
      expect(assignedVariables.writtenAfterNode(node), isNull);
    });

    group('exclusive groups:', () {
      test('ignores writes in a later arm', () {
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.endArm();
        assignedVariables.beginArm();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.finish();
        expect(writtenAfter(node), isEmpty);
      });

      test('ignores writes later in the group but outside any arm', () {
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.endArm();
        assignedVariables.write(v);
        assignedVariables.endExclusiveGroup();
        assignedVariables.finish();
        expect(writtenAfter(node), isEmpty);
      });

      test('includes writes later in the same arm', () {
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes writes after the group', () {
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.write(v);
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes writes in a later arm for closures outside any arm', () {
        assignedVariables.beginExclusiveGroup();
        var node = closure();
        assignedVariables.beginArm();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('ignores writes in later arms of all enclosing groups', () {
        var v2 = _Variable('v2');
        assignedVariables.declare(v2);
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.endArm();
        assignedVariables.beginArm();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.endArm();
        assignedVariables.beginArm();
        assignedVariables.write(v2);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.finish();
        expect(writtenAfter(node), isEmpty);
      });

      test('includes writes between the inner group and the end of the outer '
          'arm', () {
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('uses the outer arm for closures in an inner group but outside any '
          'inner arm', () {
        var v2 = _Variable('v2');
        assignedVariables.declare(v2);
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        assignedVariables.beginExclusiveGroup();
        var node = closure();
        assignedVariables.beginArm();
        // Not excluded, since the closure isn't in an arm of the inner group.
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.endArm();
        assignedVariables.beginArm();
        // Excluded, since the closure is in an earlier arm of the outer group.
        assignedVariables.write(v2);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes a variable if only some later writes are excluded', () {
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.endArm();
        assignedVariables.beginArm();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.write(v);
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes a variable if its last write is excluded but an earlier '
          'one is not', () {
        // The last write to `v` is excluded, but an earlier one (which is
        // still after the closure) is not.
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.beginArm();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('includes writes in a later arm if the group is in a loop', () {
        assignedVariables.beginNode();
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        var node = closure();
        assignedVariables.endArm();
        assignedVariables.beginArm();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        assignedVariables.endNode(_Node(), isLoop: true);
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('ignores writes in a later arm when using deferNode', () {
        // This mimics the way the CFE uses deferNode and storeInfo.
        assignedVariables.beginExclusiveGroup();
        assignedVariables.beginArm();
        assignedVariables.beginNode();
        var info = assignedVariables.deferNode(
          isClosureOrLateVariableInitializer: true,
        );
        assignedVariables.endArm();
        assignedVariables.beginArm();
        assignedVariables.write(v);
        assignedVariables.endArm();
        assignedVariables.endExclusiveGroup();
        var node = _Node();
        assignedVariables.storeInfo(node, info);
        assignedVariables.finish();
        expect(writtenAfter(node), isEmpty);
      });
    });

    group('deferred function literal arguments:', () {
      /// Records a function literal argument (with an empty body), followed
      /// by a write to [v] in a later argument, and returns the function
      /// literal's node.
      _Node argumentList() {
        var node = closure();
        assignedVariables.write(v);
        assignedVariables.recordFunctionLiteralArgument(
          assignedVariables.getInfoForNode(node),
        );
        return node;
      }

      void confirm(_Node node) =>
          assignedVariables.confirmDeferredFunctionLiteralArgument(
            assignedVariables.getInfoForNode(node),
          );

      test('includes writes later in the argument list if not confirmed', () {
        var node = argumentList();
        assignedVariables.finish();
        expect(writtenAfter(node), {v});
      });

      test('ignores writes later in the argument list if confirmed', () {
        var node = argumentList();
        assignedVariables.finish();
        confirm(node);
        expect(writtenAfter(node), isEmpty);
      });

      test('includes writes after the argument list', () {
        var node = argumentList();
        assignedVariables.write(v);
        assignedVariables.finish();
        confirm(node);
        expect(writtenAfter(node), {v});
      });

      test('ignores writes later in the argument list for nested closures', () {
        var outerNode = _Node();
        assignedVariables.beginNode();
        var innerNode = closure();
        assignedVariables.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        assignedVariables.write(v);
        assignedVariables.recordFunctionLiteralArgument(
          assignedVariables.getInfoForNode(outerNode),
        );
        assignedVariables.finish();
        confirm(outerNode);
        expect(writtenAfter(innerNode), isEmpty);
      });

      test('includes writes inside the deferred literal after a nested '
          'closure', () {
        var v2 = _Variable('v2');
        var outerNode = _Node();
        assignedVariables.beginNode();
        assignedVariables.declare(v2);
        var innerNode = closure();
        assignedVariables.write(v2);
        assignedVariables.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        assignedVariables.write(v);
        assignedVariables.recordFunctionLiteralArgument(
          assignedVariables.getInfoForNode(outerNode),
        );
        assignedVariables.finish();
        confirm(outerNode);
        expect(writtenAfter(innerNode), {v2});
      });

      test('ignores writes later in the argument lists of all enclosing '
          'deferred literals', () {
        var v2 = _Variable('v2');
        assignedVariables.declare(v2);
        var outerNode = _Node();
        assignedVariables.beginNode();
        var middleNode = _Node();
        assignedVariables.beginNode();
        var innerNode = closure();
        assignedVariables.endNode(
          middleNode,
          isClosureOrLateVariableInitializer: true,
        );
        assignedVariables.write(v);
        assignedVariables.recordFunctionLiteralArgument(
          assignedVariables.getInfoForNode(middleNode),
        );
        assignedVariables.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        assignedVariables.write(v2);
        assignedVariables.recordFunctionLiteralArgument(
          assignedVariables.getInfoForNode(outerNode),
        );
        assignedVariables.finish();
        confirm(outerNode);
        confirm(middleNode);
        expect(writtenAfter(innerNode), isEmpty);
      });

      test('includes writes later in the argument list of an unconfirmed '
          'enclosing literal', () {
        var v2 = _Variable('v2');
        assignedVariables.declare(v2);
        var outerNode = _Node();
        assignedVariables.beginNode();
        var middleNode = _Node();
        assignedVariables.beginNode();
        var innerNode = closure();
        assignedVariables.endNode(
          middleNode,
          isClosureOrLateVariableInitializer: true,
        );
        assignedVariables.write(v);
        assignedVariables.recordFunctionLiteralArgument(
          assignedVariables.getInfoForNode(middleNode),
        );
        assignedVariables.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        assignedVariables.write(v2);
        assignedVariables.recordFunctionLiteralArgument(
          assignedVariables.getInfoForNode(outerNode),
        );
        assignedVariables.finish();
        confirm(middleNode);
        expect(writtenAfter(innerNode), {v2});
      });

      test('ignores writes later in the argument list for closures in a loop '
          'inside the deferred literal', () {
        var v2 = _Variable('v2');
        assignedVariables.declare(v2);
        var outerNode = _Node();
        assignedVariables.beginNode();
        assignedVariables.beginNode();
        assignedVariables.write(v2);
        var innerNode = closure();
        assignedVariables.endNode(_Node(), isLoop: true);
        assignedVariables.endNode(
          outerNode,
          isClosureOrLateVariableInitializer: true,
        );
        assignedVariables.write(v);
        assignedVariables.recordFunctionLiteralArgument(
          assignedVariables.getInfoForNode(outerNode),
        );
        assignedVariables.finish();
        confirm(outerNode);
        // `v2` is still included, because of the loop.
        expect(writtenAfter(innerNode), {v2});
      });

      test('may be confirmed more than once', () {
        var node = argumentList();
        assignedVariables.finish();
        confirm(node);
        expect(writtenAfter(node), isEmpty);
        confirm(node);
        expect(writtenAfter(node), isEmpty);
      });
    });
  });

  group('Final assertions:', () {
    bool assertionsEnabled = false;
    assert(assertionsEnabled = true);
    var asserts = assertionsEnabled
        ? throwsA(TypeMatcher<AssertionError>())
        : returnsNormally;

    test('finish may not be called twice', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.finish();
      expect(assignedVariables.finish, asserts);
    });

    test('all deferred infos must be stored', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginNode();
      assignedVariables.deferNode();
      expect(assignedVariables.finish, asserts);
    });

    test('all open nodes must be closed or deferred', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginNode();
      expect(assignedVariables.finish, asserts);
    });

    test('all read variables must be declared', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      var v1 = _Variable('v1');
      assignedVariables.read(v1);
      expect(assignedVariables.finish, asserts);
    });

    test('all written variables must be declared', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      var v1 = _Variable('v1');
      assignedVariables.write(v1);
      expect(assignedVariables.finish, asserts);
    });

    test('writtenAfter may not be queried before finish', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginNode();
      var info = assignedVariables.deferNode(
        isClosureOrLateVariableInitializer: true,
      );
      expect(() => assignedVariables.writtenAfter(info), asserts);
    });

    test('writtenAfter may only be queried for closures', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginNode();
      var info = assignedVariables.deferNode(isLoop: true);
      assignedVariables.storeInfo(_Node(), info);
      assignedVariables.finish();
      expect(() => assignedVariables.writtenAfter(info), asserts);
    });

    test('all exclusive groups must be ended', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginExclusiveGroup();
      expect(assignedVariables.finish, asserts);
    });

    test('all arms must be ended', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginExclusiveGroup();
      assignedVariables.beginArm();
      expect(assignedVariables.endExclusiveGroup, asserts);
    });

    test('arms must be inside exclusive groups', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      expect(assignedVariables.beginArm, asserts);
    });

    test('arms of the same exclusive group may not nest', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginExclusiveGroup();
      assignedVariables.beginArm();
      expect(assignedVariables.beginArm, asserts);
    });

    test('only closures may be recorded as function literal arguments', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginNode();
      var info = assignedVariables.deferNode(isLoop: true);
      expect(
        () => assignedVariables.recordFunctionLiteralArgument(info),
        asserts,
      );
    });

    test('function literal arguments may not be confirmed before finish', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginNode();
      var info = assignedVariables.deferNode(
        isClosureOrLateVariableInitializer: true,
      );
      assignedVariables.recordFunctionLiteralArgument(info);
      expect(
        () => assignedVariables.confirmDeferredFunctionLiteralArgument(info),
        asserts,
      );
    });

    test('function literal arguments must be recorded before being '
        'confirmed', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginNode();
      var info = assignedVariables.deferNode(
        isClosureOrLateVariableInitializer: true,
      );
      assignedVariables.storeInfo(_Node(), info);
      assignedVariables.finish();
      expect(
        () => assignedVariables.confirmDeferredFunctionLiteralArgument(info),
        asserts,
      );
    });

    test('function literal arguments may not be confirmed after writtenAfter '
        'is queried', () {
      var assignedVariables = AssignedVariablesForTesting<_Node, _Variable>();
      assignedVariables.beginNode();
      var info = assignedVariables.deferNode(
        isClosureOrLateVariableInitializer: true,
      );
      assignedVariables.recordFunctionLiteralArgument(info);
      assignedVariables.storeInfo(_Node(), info);
      assignedVariables.finish();
      assignedVariables.writtenAfter(info);
      expect(
        () => assignedVariables.confirmDeferredFunctionLiteralArgument(info),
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
