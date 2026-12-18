// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:core' as core;
import 'dart:core';

import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis.dart';
import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_operations.dart';
import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass.dart';
import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass_checker.dart';
import 'package:_fe_analyzer_shared/src/flow_analysis/flow_link.dart';
import 'package:_fe_analyzer_shared/src/type_inference/promotion_key_store.dart';
import 'package:_fe_analyzer_shared/src/types/shared_type.dart';
import 'package:test/test.dart';

import '../mini_ast.dart';
import '../mini_types.dart';
import 'flow_analysis_mini_ast.dart';

main() {
  late FlowAnalysisTestHarness h;

  setUp(() {
    TypeRegistry.init();
    TypeRegistry.addInterfaceTypeName('A');
    TypeRegistry.addInterfaceTypeName('B');
    TypeRegistry.addInterfaceTypeName('C');
    TypeRegistry.addInterfaceTypeName('D');
    TypeRegistry.addInterfaceTypeName('E');
    TypeRegistry.addInterfaceTypeName('F');
    h = FlowAnalysisTestHarness();
  });

  tearDown(() {
    TypeRegistry.uninit();
  });

  group('API', () {
    test('asExpression_end promotes variables', () {
      var x = Var('x');
      late ValueVersion versionBeforePromotion;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => versionBeforePromotion = nodes[x]!),
        x.as_('int'),
        checkPromoted(x, 'int'),
        getVersions((nodes) => expect(nodes[x], same(versionBeforePromotion))),
      ]);
    });

    test('asExpression_end handles other expressions', () {
      h.run([expr('Object').as_('int')]);
    });

    test("asExpression_end() sets reachability for Never", () {
      // Note: this is handled by the general mechanism that marks control flow
      // as reachable after any expression with static type `Never`.  This is
      // implemented in the flow analysis client, but we test it here anyway as
      // a validation of the "mini AST" logic.
      h.run([
        checkReachable(true),
        expr('int').as_('Never'),
        checkReachable(false),
      ]);
    });

    test('assert_afterCondition promotes', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        assert_(
          x.eq(nullLiteral),
          second(checkPromoted(x, 'int'), expr('String')),
        ),
      ]);
    });

    test('assert_end joins previous and ifTrue states', () {
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        z.as_('int'),
        assert_(
          second(
            listLiteral(elementType: 'dynamic', [
              x.write(expr('int?')),
              z.write(expr('int?')),
            ]),
            expr('bool'),
          ).and(x.notEq(nullLiteral).and(y.notEq(nullLiteral))),
        ),
        // x should be promoted because it was promoted before the assert, and
        // it is re-promoted within the assert (if it passes)
        checkPromoted(x, 'int'),
        // y should not be promoted because it was not promoted before the
        // assert.
        checkNotPromoted(y),
        // z should not be promoted because it is demoted in the assert
        // condition.
        checkNotPromoted(z),
      ]);
    });

    test('conditional_thenBegin promotes true branch', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x
            .notEq(nullLiteral)
            .conditional(
              second(checkPromoted(x, 'int'), expr('int')),
              second(checkNotPromoted(x), expr('int')),
            ),
        checkNotPromoted(x),
      ]);
    });

    test('conditional_elseBegin promotes false branch', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x
            .eq(nullLiteral)
            .conditional(
              second(checkNotPromoted(x), expr('Null')),
              second(checkPromoted(x, 'int'), expr('Null')),
            ),
        checkNotPromoted(x),
      ]);
    });

    test(
      'conditional_end keeps promotions common to true and false branches',
      () {
        var x = Var('x');
        var y = Var('y');
        var z = Var('z');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          declare(y, type: 'int?', initializer: expr('int?')),
          declare(z, type: 'int?', initializer: expr('int?')),
          expr('bool').conditional(
            second(
              listLiteral(elementType: 'dynamic', [x.as_('int'), y.as_('int')]),
              expr('Null'),
            ),
            second(
              listLiteral(elementType: 'dynamic', [x.as_('int'), z.as_('int')]),
              expr('Null'),
            ),
          ),
          checkPromoted(x, 'int'),
          checkNotPromoted(y),
          checkNotPromoted(z),
        ]);
      },
    );

    test('conditional joins true states', () {
      // if (... ? (x != null && y != null) : (x != null && z != null)) {
      //   promotes x, but not y or z
      // }

      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        if_(
          expr('bool').conditional(
            x.notEq(nullLiteral).and(y.notEq(nullLiteral)),
            x.notEq(nullLiteral).and(z.notEq(nullLiteral)),
          ),
          [checkPromoted(x, 'int'), checkNotPromoted(y), checkNotPromoted(z)],
        ),
      ]);
    });

    test('conditional joins false states', () {
      // if (... ? (x == null || y == null) : (x == null || z == null)) {
      // } else {
      //   promotes x, but not y or z
      // }

      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        if_(
          expr('bool').conditional(
            x.eq(nullLiteral).or(y.eq(nullLiteral)),
            x.eq(nullLiteral).or(z.eq(nullLiteral)),
          ),
          [],
          [checkPromoted(x, 'int'), checkNotPromoted(y), checkNotPromoted(z)],
        ),
      ]);
    });

    test('declare() sets value version', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'Object'),
        getVersions((nodes) {
          expect(nodes[x], isNotNull);
        }),
      ]);
    });

    test('equalityOp(x != null) promotes true branch', () {
      var x = Var('x');
      late ValueVersion versionBeforePromotion;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => versionBeforePromotion = nodes[x]!),
        if_(
          x.notEq(nullLiteral),
          [
            checkReachable(true),
            checkPromoted(x, 'int'),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
          [
            checkReachable(true),
            checkNotPromoted(x),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
        ),
      ]);
    });

    test('equalityOp(x != null) when x is non-nullable', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int', initializer: expr('int')),
        if_(
          x.notEq(nullLiteral),
          [checkReachable(true), checkNotPromoted(x)],
          [checkReachable(false), checkNotPromoted(x)],
        ),
      ]);
    });

    test('equalityOp(<expr> == <expr>) has no special effect', () {
      h.run([
        if_(
          expr('int?').eq(expr('int?')),
          [checkReachable(true)],
          [checkReachable(true)],
        ),
      ]);
    });

    test('equalityOp(<expr> != <expr>) has no special effect', () {
      h.run([
        if_(
          expr('int?').notEq(expr('int?')),
          [checkReachable(true)],
          [checkReachable(true)],
        ),
      ]);
    });

    test('equalityOp(x != <null expr>) does not promote', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(
          x.notEq(expr('Null')),
          [checkNotPromoted(x)],
          [checkNotPromoted(x)],
        ),
      ]);
    });

    test('equalityOp(x == null) promotes false branch', () {
      var x = Var('x');
      late ValueVersion versionBeforePromotion;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => versionBeforePromotion = nodes[x]!),
        if_(
          x.eq(nullLiteral),
          [
            checkReachable(true),
            checkNotPromoted(x),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
          [
            checkReachable(true),
            checkPromoted(x, 'int'),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
        ),
      ]);
    });

    test('equalityOp(x == null) when x is an assignment expression', () {
      // int? x;
      // if ((x = <int?>) == null) {
      //   return;
      // }
      // x is promoted to `int`.

      var x = Var('x');
      h.run([
        declare(x, type: 'int?'),
        if_(x.write(expr('int?')).eq(nullLiteral), [return_()]),
        checkPromoted(x, 'int'),
      ]);
    });

    test('equalityOp(x == null) when x is an assignment expression'
        'and inference-update-4 is disabled', () {
      var x = Var('x');
      h.disableInferenceUpdate4();
      h.run([
        declare(x, type: 'int?'),
        if_(x.write(expr('int?')).eq(nullLiteral), [return_()]),
        checkNotPromoted(x),
      ]);
    });

    test('equalityOp(x == null) when x is non-nullable', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int', initializer: expr('int')),
        if_(
          x.eq(nullLiteral),
          [checkReachable(false), checkNotPromoted(x)],
          [checkReachable(true), checkNotPromoted(x)],
        ),
      ]);
    });

    test('equalityOp(null != x) promotes true branch', () {
      var x = Var('x');
      late ValueVersion versionBeforePromotion;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => versionBeforePromotion = nodes[x]!),
        if_(
          nullLiteral.notEq(x),
          [
            checkPromoted(x, 'int'),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
          [
            checkNotPromoted(x),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
        ),
      ]);
    });

    test('equalityOp(<null expr> != x) does not promote', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(
          expr('Null').notEq(x),
          [checkNotPromoted(x)],
          [checkNotPromoted(x)],
        ),
      ]);
    });

    test('equalityOp(null == x) promotes false branch', () {
      var x = Var('x');
      late ValueVersion versionBeforePromotion;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => versionBeforePromotion = nodes[x]!),
        if_(
          nullLiteral.eq(x),
          [
            checkNotPromoted(x),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
          [
            checkPromoted(x, 'int'),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
        ),
      ]);
    });

    test('equalityOp(null == null) equivalent to true', () {
      h.run([
        if_(
          expr('Null').eq(expr('Null')),
          [checkReachable(true)],
          [checkReachable(false)],
        ),
      ]);
    });

    test('equalityOp(null != null) equivalent to false', () {
      h.run([
        if_(
          expr('Null').notEq(expr('Null')),
          [checkReachable(false)],
          [checkReachable(true)],
        ),
      ]);
    });

    test('conditionEqNull() does not promote write-captured vars', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.notEq(nullLiteral), [checkPromoted(x, 'int')]),
        localFunction([x.write(expr('int?'))]),
        if_(x.notEq(nullLiteral), [checkNotPromoted(x)]),
      ]);
    });

    test('declare(initialized: false) assigns new value versions', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?'),
        declare(y, type: 'int?'),
        getVersions((nodes) => expect(nodes[y], isNot(nodes[x]))),
      ]);
    });

    test('declare(initialized: true) assigns new value versions', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => expect(nodes[y], isNot(nodes[x]))),
      ]);
    });

    test('doStatement_bodyBegin() un-promotes', () {
      var x = Var('x');
      late ValueVersion versionBeforeLoop;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        getVersions((nodes) => versionBeforeLoop = nodes[x]!),
        do_([
          getVersions((nodes) => expect(nodes[x], isNot(versionBeforeLoop))),
          checkNotPromoted(x),
          x.write(expr('Null')),
        ], expr('bool')),
      ]);
    });

    test('doStatement_bodyBegin() handles write captures in the loop', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        do_([
          x.as_('int'),
          // The promotion should have no effect, because the second time
          // through the loop, x has been write-captured.
          checkNotPromoted(x),
          localFunction([x.write(expr('int?'))]),
        ], expr('bool')),
      ]);
    });

    test('doStatement_conditionBegin() joins continue state', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        do_(
          [
            if_(x.notEq(nullLiteral), [continue_()]),
            return_(),
            checkReachable(false),
            checkNotPromoted(x),
          ],
          second(
            listLiteral(elementType: 'dynamic', [
              checkReachable(true),
              checkPromoted(x, 'int'),
            ]),
            expr('bool'),
          ),
        ),
      ]);
    });

    test('doStatement_end() promotes', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        do_(
          [],
          second(checkNotPromoted(x), expr('bool')).or(x.eq(nullLiteral)),
        ),
        checkPromoted(x, 'int'),
      ]);
    });

    test('equalityOp_end on property get preserves target variable', () {
      // This is a regression test for a mistake made during the implementation
      // of "why not promoted" functionality: when storing information about an
      // attempt to promote a field (e.g. `x.y != null`) we need to make sure we
      // don't wipe out information about the target variable (`x`).
      h.addMember('C', 'y', 'Object?');
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        checkAssigned(x, true),
        if_(
          x.property('y').notEq(nullLiteral),
          [checkAssigned(x, true)],
          [checkAssigned(x, true)],
        ),
      ]);
    });

    test('equalityOp_end does not set reachability for `this`', () {
      // Note: sound flow analysis changes this behavior.
      h.disableSoundFlowAnalysis();
      h.thisType = 'C';
      h.addSuperInterfaces('C', (_) => [Type('Object')]);
      h.run([
        if_(this_.is_('Null', isInverted: true), [
          if_(
            this_.eq(nullLiteral),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]),
      ]);
    });

    group('equalityOp_end does not set reachability for property gets', () {
      test('on a variable', () {
        h.addMember('C', 'f', 'Object?');
        var x = Var('x');
        h.run([
          declare(x, type: 'C', initializer: expr('C')),
          if_(x.property('f').is_('Null'), [
            if_(
              x.property('f').eq(nullLiteral),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]),
        ]);
      });

      test('on an arbitrary expression', () {
        h.addMember('C', 'f', 'Object?');
        h.run([
          if_(expr('C').property('f').is_('Null'), [
            if_(
              expr('C').property('f').eq(nullLiteral),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]),
        ]);
      });

      test('on explicit this', () {
        h.thisType = 'C';
        h.addMember('C', 'f', 'Object?');
        h.run([
          if_(this_.property('f').is_('Null'), [
            if_(
              this_.property('f').eq(nullLiteral),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]),
        ]);
      });

      test('on implicit this/super', () {
        h.thisType = 'C';
        h.addMember('C', 'f', 'Object?');
        h.run([
          if_(thisProperty('f').is_('Null'), [
            if_(
              thisProperty('f').eq(nullLiteral),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]),
        ]);
      });
    });

    test('finish checks proper nesting', () {
      var e = expr('Null');
      var s = if_(e, []);
      var flow = FlowAnalysis<Node, Statement, Expression, Var>(
        h.typeOperations,
        FlowAnalysisPrePass<Node, Var>(),
        typeAnalyzerOptions: h.computeTypeAnalyzerOptions(),
        enableLog: true,
      );
      flow.ifStatement_conditionBegin(offset: 1);
      flow.ifStatement_thenBegin(null, s, offset: 2);
      expect(() => flow.finish(), _asserts);
    });

    group('Undeclared variables:', () {
      // These tests call flow analysis directly (rather than through the
      // harness), since the harness's pre-traversal would itself complain
      // about the undeclared variable.
      late FlowAnalysis<Node, Statement, Expression, Var> flow;
      late Var x;

      setUp(() {
        flow = FlowAnalysis<Node, Statement, Expression, Var>(
          h.typeOperations,
          FlowAnalysisPrePass<Node, Var>()..finish(),
          typeAnalyzerOptions: h.computeTypeAnalyzerOptions(),
          enableLog: false,
        );
        x = Var('x')..type = Type('int?');
      });

      test('variableRead asserts that the variable is declared', () {
        expect(() => flow.variableRead(x), _asserts);
      });

      test('variableRead allows mayBeUndeclared', () {
        flow.variableRead(x, mayBeUndeclared: true);
      });

      test('write asserts that the variable is declared', () {
        expect(
          () => flow.write(expr('int'), x, SharedTypeView(Type('int')), null),
          _asserts,
        );
      });

      test('write allows mayBeUndeclared', () {
        flow.write(
          expr('int'),
          x,
          SharedTypeView(Type('int')),
          null,
          mayBeUndeclared: true,
        );
      });
    });

    test('for_conditionBegin() un-promotes', () {
      var x = Var('x');
      late ValueVersion versionBeforeLoop;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        getVersions((nodes) => versionBeforeLoop = nodes[x]!),
        for_(
          null,
          second(
            listLiteral(elementType: 'dynamic', [
              checkNotPromoted(x),
              getVersions(
                (nodes) => expect(nodes[x], isNot(versionBeforeLoop)),
              ),
            ]),
            expr('bool'),
          ),
          null,
          [x.write(expr('int?'))],
        ),
      ]);
    });

    test('for_conditionBegin() handles write captures in the loop', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        for_(
          null,
          second(
            listLiteral(elementType: 'dynamic', [
              x.as_('int'),
              checkNotPromoted(x),
              localFunction([x.write(expr('int?'))]),
            ]),
            expr('bool'),
          ),
          null,
          [],
        ),
      ]);
    });

    test('for_bodyBegin() handles empty condition', () {
      h.run([
        for_(null, null, second(checkReachable(true), expr('Null')), []),
        checkReachable(false),
      ]);
    });

    test('for_bodyBegin() promotes', () {
      var x = Var('x');
      h.run([
        for_(
          declare(x, type: 'int?', initializer: expr('int?')),
          x.notEq(nullLiteral),
          null,
          [checkPromoted(x, 'int')],
        ),
      ]);
    });

    test('for_bodyBegin() can be used with a null statement', () {
      // This is needed for collection elements that are for-loops.

      var x = Var('x');
      h.run([
        for_(
          declare(x, type: 'int?', initializer: expr('int?')),
          x.notEq(nullLiteral),
          null,
          [],
          forCollection: true,
        ),
      ]);
    });

    test('for_updaterBegin() joins current and continue states', () {
      // To test that the states are properly joined, we have three variables:
      // x, y, and z.  We promote x and y in the continue path, and x and z in
      // the current path.  Inside the updater, only x should be promoted.

      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        for_(
          null,
          expr('bool'),
          second(
            listLiteral(elementType: 'dynamic', [
              checkPromoted(x, 'int'),
              checkNotPromoted(y),
              checkNotPromoted(z),
            ]),
            expr('Null'),
          ),
          [
            if_(expr('bool'), [x.as_('int'), y.as_('int'), continue_()]),
            x.as_('int'),
            z.as_('int'),
          ],
        ),
      ]);
    });

    test('for_end() joins break and condition-false states', () {
      // To test that the states are properly joined, we have three variables:
      // x, y, and z.  We promote x and y in the break path, and x and z in the
      // condition-false path.  After the loop, only x should be promoted.

      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        for_(null, x.eq(nullLiteral).or(z.eq(nullLiteral)), null, [
          if_(expr('bool'), [x.as_('int'), y.as_('int'), break_()]),
        ]),
        checkPromoted(x, 'int'),
        checkNotPromoted(y),
        checkNotPromoted(z),
      ]);
    });

    test('for_end() with break updates value versions of modified vars', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion xVersionInsideLoop;
      late ValueVersion yVersionInsideLoop;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        for_(null, expr('bool'), null, [
          x.write(expr('int?')),
          if_(expr('bool'), [break_()]),
          getVersions((nodes) {
            xVersionInsideLoop = nodes[x]!;
            yVersionInsideLoop = nodes[y]!;
          }),
        ]),
        getVersions((nodes) {
          // x's value version should have been changed because of the join at
          // the end of of the loop. y's should not, since it retains the value
          // it had prior to the loop.
          expect(nodes[x], isNot(xVersionInsideLoop));
          expect(nodes[y], same(yVersionInsideLoop));
        }),
      ]);
    });

    test('for_end() with break updates value versions of modified vars when '
        'types were tested', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion xVersionInsideLoop;
      late ValueVersion yVersionInsideLoop;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        for_(null, expr('bool'), null, [
          x.write(expr('int?')),
          if_(expr('bool'), [break_()]),
          if_(x.is_('int'), []),
          getVersions((nodes) {
            xVersionInsideLoop = nodes[x]!;
            yVersionInsideLoop = nodes[y]!;
          }),
        ]),
        getVersions((nodes) {
          // x's value version should have been changed because of the join at
          // the end of the loop. y's should not, since it retains the value it
          // had prior to the loop.
          expect(nodes[x], isNot(xVersionInsideLoop));
          expect(nodes[y], same(yVersionInsideLoop));
        }),
      ]);
    });

    test('forEach_bodyBegin() un-promotes', () {
      var x = Var('x');
      late ValueVersion versionBeforeLoop;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        getVersions((nodes) => versionBeforeLoop = nodes[x]!),
        forEachWithNonVariable(expr('List<int?>'), [
          checkNotPromoted(x),
          getVersions((nodes) => expect(nodes[x], isNot(versionBeforeLoop))),
          x.write(expr('int?')),
        ]),
      ]);
    });

    test('forEach_bodyBegin() handles write captures in the loop', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        forEachWithNonVariable(expr('List<int?>'), [
          x.as_('int'),
          checkNotPromoted(x),
          localFunction([x.write(expr('int?'))]),
        ]),
      ]);
    });

    test('forEach_bodyBegin() writes to loop variable', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?'),
        checkAssigned(x, false),
        forEachWithVariableSet(x, expr('List<int?>'), [checkAssigned(x, true)]),
        checkAssigned(x, false),
      ]);
    });

    test('forEach_bodyBegin() does not write capture loop variable', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?'),
        checkAssigned(x, false),
        forEachWithVariableSet(x, expr('List<int?>'), [
          checkAssigned(x, true),
          if_(x.notEq(nullLiteral), [checkPromoted(x, 'int')]),
        ]),
        checkAssigned(x, false),
      ]);
    });

    test(
      'forEach_bodyBegin() does not write capture declared loop variable',
      () {
        // Each iteration gets a fresh copy of `x`, so a closure created later
        // in the loop body can't affect the promotion.
        var x = Var('x');
        h.run([
          forEachWithVariableDecl(x, expr('List<int?>'), [
            if_(x.notEq(nullLiteral), [checkPromoted(x, 'int')]),
            localFunction([x.write(expr('int?'))]),
          ]),
        ]);
      },
    );

    test('forEach_bodyBegin() declared loop variable: write capture earlier '
        'in the iteration', () {
      var x = Var('x');
      h.run([
        forEachWithVariableDecl(x, expr('List<int?>'), [
          localFunction([x.write(expr('int?'))]),
          if_(x.notEq(nullLiteral), [checkNotPromoted(x)]),
        ]),
      ]);
    });

    test('forEach_bodyBegin() declared loop variable: write capture in a '
        'nested loop', () {
      // A closure created in an earlier iteration of the inner loop writes
      // the same copy of `x`.
      var x = Var('x');
      h.run([
        forEachWithVariableDecl(x, expr('List<int?>'), [
          while_(expr('bool'), [
            if_(x.notEq(nullLiteral), [checkNotPromoted(x)]),
            localFunction([x.write(expr('int?'))]),
          ]),
        ]),
      ]);
    });

    test('forEach_bodyBegin() pushes conservative join state', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int'),
        checkUnassigned(x, true),
        forEachWithNonVariable(expr('List<int>'), [
          // Since a write to x occurs somewhere in the loop, x should no
          // longer be considered unassigned.
          checkUnassigned(x, false),
          break_(), x.write(expr('int')),
        ]),
        // Even though the write to x is unreachable (since it occurs after a
        // break), x should still be considered "possibly assigned" because of
        // the conservative join done at the top of the loop.
        checkUnassigned(x, false),
      ]);
    });

    test('forEach_end() restores state before loop', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        forEachWithNonVariable(expr('List<int?>'), [
          x.as_('int'),
          checkPromoted(x, 'int'),
        ]),
        checkNotPromoted(x),
      ]);
    });

    test(
      'functionExpression_begin() cancels promotions of self-captured vars',
      () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          declare(y, type: 'int?', initializer: expr('int?')),
          x.as_('int'),
          y.as_('int'),
          checkPromoted(x, 'int'),
          checkPromoted(y, 'int'),
          getVersions((nodes) {
            expect(nodes[x], isNotNull);
            expect(nodes[y], isNotNull);
          }),
          localFunction([
            // x is unpromoted within the local function
            checkNotPromoted(x), checkPromoted(y, 'int'),
            getVersions((nodes) {
              expect(nodes[x], isNull);
              expect(nodes[y], isNotNull);
            }),
            x.write(expr('int?')), x.as_('int'),
          ]),
          // x is unpromoted after the local function too
          checkNotPromoted(x), checkPromoted(y, 'int'),
          getVersions((nodes) {
            expect(nodes[x], isNull);
            expect(nodes[y], isNotNull);
          }),
        ]);
      },
    );

    test(
      'functionExpression_begin() cancels promotions of other-captured vars',
      () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          declare(y, type: 'int?', initializer: expr('int?')),
          x.as_('int'), y.as_('int'),
          checkPromoted(x, 'int'), checkPromoted(y, 'int'),
          localFunction([
            // x is unpromoted within the local function, because the write
            // might have been captured by the time the local function executes.
            checkNotPromoted(x), checkPromoted(y, 'int'),
            // And any effort to promote x fails, because there is no way of
            // knowing when the captured write might occur.
            x.as_('int'),
            checkNotPromoted(x), checkPromoted(y, 'int'),
          ]),
          // x is still promoted after the local function, though, because the
          // write hasn't been captured yet.
          checkPromoted(x, 'int'), checkPromoted(y, 'int'),
          localFunction([
            // x is unpromoted inside this local function too.
            checkNotPromoted(x), checkPromoted(y, 'int'),
            x.write(expr('int?')),
          ]),
          // And since the second local function captured x, it remains
          // unpromoted.
          checkNotPromoted(x), checkPromoted(y, 'int'),
        ]);
      },
    );

    test('functionExpression_begin() cancels promotions of written vars', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion versionBeforeFunction;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        x.as_('int'), y.as_('int'),
        checkPromoted(x, 'int'),
        getVersions((nodes) => versionBeforeFunction = nodes[x]!),
        checkPromoted(y, 'int'),
        localFunction([
          // x is unpromoted within the local function, because the write
          // might have happened by the time the local function executes.
          checkNotPromoted(x),
          getVersions(
            (nodes) => expect(nodes[x], isNot(versionBeforeFunction)),
          ),
          checkPromoted(y, 'int'),
          // But it can be re-promoted because the write isn't captured.
          x.as_('int'),
          checkPromoted(x, 'int'), checkPromoted(y, 'int'),
        ]),
        // x is still promoted after the local function, though, because the
        // write hasn't occurred yet.
        checkPromoted(x, 'int'),
        getVersions((nodes) => expect(nodes[x], same(versionBeforeFunction))),
        checkPromoted(y, 'int'),
        x.write(expr('int?')),
        // x is unpromoted now.
        checkNotPromoted(x), checkPromoted(y, 'int'),
      ]);
    });

    test('functionExpression_begin() cancels promotions of final vars'
        ' with inference-update-4 disabled', () {
      // See test for "functionExpression_begin() preserves promotions of final
      // variables" for enabled behavior.
      var x = Var('x', isFinal: true);
      h.disableInferenceUpdate4();
      h.run([
        declare(x, type: 'num'),
        if_(expr('bool'), [x.write(expr('int'))], [x.write(expr('double'))]),
        if_(
          x.is_('int'),
          [
            localFunction([checkNotPromoted(x)]),
          ],
          [
            localFunction([checkNotPromoted(x)]),
          ],
        ),
      ]);
    });

    test('functionExpression_begin() cancels promotions of non-final vars', () {
      // num x;
      // if (<bool>) {
      //   x = <int>;
      // } else {
      //   x = <double>;
      // }
      // if (x is int) {
      //   () => x is not promoted
      // } else {
      //   () => x is not promoted
      // }

      var x = Var('x');
      h.run([
        declare(x, type: 'num'),
        if_(expr('bool'), [x.write(expr('int'))], [x.write(expr('double'))]),
        if_(
          x.is_('int'),
          [
            localFunction([checkNotPromoted(x)]),
          ],
          [
            localFunction([checkNotPromoted(x)]),
          ],
        ),
      ]);
    });

    test(
      'functionExpression_begin() preserves promotions of final variables',
      () {
        // final num x;
        // if (<bool>) {
        //   x = <int>;
        // } else {
        //   x = <double>;
        // }
        // if (x is int) {
        //   () => x is promoted to int
        // } else {
        //   () => x is not promoted
        // }

        var x = Var('x', isFinal: true);
        h.run([
          declare(x, type: 'num'),
          if_(expr('bool'), [x.write(expr('int'))], [x.write(expr('double'))]),
          if_(
            x.is_('int'),
            [
              localFunction([checkPromoted(x, 'int')]),
            ],
            [
              localFunction([checkNotPromoted(x)]),
            ],
          ),
        ]);
      },
    );

    test('functionExpression_begin() marks final vars that are not definitely '
        'assigned as not definitely unassigned', () {
      // final int? x;
      // () {
      //   x is not definitely unassigned (the closure might execute after
      //   the assignment below)
      // };
      // x = <int>;
      var x = Var('x', isFinal: true);
      h.run([
        declare(x, type: 'int?'),
        checkUnassigned(x, true),
        localFunction([checkUnassigned(x, false)]),
        checkUnassigned(x, true),
        x.write(expr('int')),
      ]);
    });

    test('functionExpression_begin() marks final vars that are not definitely '
        'assigned as not definitely unassigned with inference-update-4 '
        'disabled', () {
      // See test for "functionExpression_begin() marks final vars that are not
      // definitely assigned as not definitely unassigned" for enabled
      // behavior.
      var x = Var('x', isFinal: true);
      h.disableInferenceUpdate4();
      h.run([
        declare(x, type: 'int?'),
        checkUnassigned(x, true),
        localFunction([checkUnassigned(x, false)]),
        checkUnassigned(x, true),
        x.write(expr('int')),
      ]);
    });

    test('functionExpression_begin() preserves promotions of potentially '
        'assigned late final vars', () {
      // late final int? x;
      // if (<bool>) x = <int>;
      // if (x != null) {
      //   () => x is promoted to int (because the read of `x` succeeded,
      //         `x` has been assigned, and can't be assigned again)
      // }
      var x = Var('x', isFinal: true);
      h.run([
        declare(x, isLate: true, type: 'int?'),
        if_(expr('bool'), [x.write(expr('int'))]),
        checkAssigned(x, false),
        checkUnassigned(x, false),
        if_(x.notEq(nullLiteral), [
          localFunction([checkPromoted(x, 'int')]),
        ]),
      ]);
    });

    test('functionExpression_begin() cancels promotions of potentially '
        'assigned late final vars with inference-update-4 disabled', () {
      // See test for "functionExpression_begin() preserves promotions of
      // potentially assigned late final vars" for enabled behavior.
      var x = Var('x', isFinal: true);
      h.disableInferenceUpdate4();
      h.run([
        declare(x, isLate: true, type: 'int?'),
        if_(expr('bool'), [x.write(expr('int'))]),
        if_(x.notEq(nullLiteral), [
          checkPromoted(x, 'int'),
          localFunction([checkNotPromoted(x)]),
        ]),
      ]);
    });

    test(
      'functionExpression_begin() preserves promotions of initialized vars',
      () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          declare(y, type: 'int?', initializer: expr('int?'), isLate: true),
          x.as_('int'),
          y.as_('int'),
          checkPromoted(x, 'int'),
          checkPromoted(y, 'int'),
          localFunction([
            // x and y remain promoted within the local function, because the
            // assignment that happens implicitly as part of the initialization
            // definitely happens before anything else, and hence the promotions
            // are still valid whenever the local function executes.
            checkPromoted(x, 'int'),
            checkPromoted(y, 'int'),
          ]),
          // x and y remain promoted after the local function too.
          checkPromoted(x, 'int'),
          checkPromoted(y, 'int'),
        ]);
      },
    );

    test('functionExpression_begin() handles not-yet-seen variables', () {
      var x = Var('x');
      h.run([
        localFunction([]),
        // x is declared after the local function, so the local function
        // cannot possibly write to x.
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'), x.write(expr('Null')),
      ]);
    });

    test(
      'functionExpression_begin() handles not-yet-seen write-captured vars',
      () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          declare(y, type: 'int?', initializer: expr('int?')),
          y.as_('int'),
          getVersions((nodes) => expect(nodes[x], isNotNull)),
          localFunction([
            getVersions((nodes) => expect(nodes[x], isNot(nodes[y]))),
            x.as_('int'),
            // Promotion should not occur, because x might be write-captured by
            // the time this code is reached.
            checkNotPromoted(x),
          ]),
          localFunction([x.write(expr('Null'))]),
        ]);
      },
    );

    test('functionExpression_end does not propagate "definitely unassigned" '
        'data', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int'),
        checkUnassigned(x, true),
        localFunction([
          // The function expression could be called at any time, so x might
          // be assigned now.
          checkUnassigned(x, false),
        ]),
        // But now that we are back outside the function expression, we once
        // again know that x is unassigned.
        checkUnassigned(x, true),
        x.write(expr('int')),
        checkUnassigned(x, false),
      ]);
    });

    test('handleBreak handles deep nesting', () {
      h.run([
        while_(booleanLiteral(true), [
          if_(expr('bool'), [
            if_(expr('bool'), [break_()]),
          ]),
          return_(),
          checkReachable(false),
        ]),
        checkReachable(true),
      ]);
    });

    test('handleBreak handles mixed nesting', () {
      h.run([
        while_(booleanLiteral(true), [
          if_(expr('bool'), [
            if_(expr('bool'), [break_()]),
            break_(),
          ]),
          break_(),
          checkReachable(false),
        ]),
        checkReachable(true),
      ]);
    });

    test('handleBreak handles null target', () {
      h.run([
        while_(booleanLiteral(true), [
          checkReachable(true),
          break_(Label.unbound()),
          checkReachable(false),
        ]),
        checkReachable(false),
      ]);
    });

    test('handleContinue handles deep nesting', () {
      h.run([
        do_([
          if_(expr('bool'), [
            if_(expr('bool'), [continue_()]),
          ]),
          return_(),
          checkReachable(false),
        ], second(checkReachable(true), expr('bool')).or(booleanLiteral(true))),
        checkReachable(false),
      ]);
    });

    test('handleContinue handles mixed nesting', () {
      h.run([
        do_([
          if_(expr('bool'), [
            if_(expr('bool'), [continue_()]),
            continue_(),
          ]),
          continue_(),
          checkReachable(false),
        ], second(checkReachable(true), expr('bool')).or(booleanLiteral(true))),
        checkReachable(false),
      ]);
    });

    test('handleContinue handles null target', () {
      h.run([
        for_(
          null,
          booleanLiteral(true),
          second(checkReachable(false), expr('Object?')),
          [
            checkReachable(true),
            continue_(Label.unbound()),
            checkReachable(false),
          ],
        ),
        checkReachable(false),
      ]);
    });

    test('ifNullExpression allows ensure guarding', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x
            .ifNull(
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  x.write(expr('int')),
                  checkPromoted(x, 'int'),
                ]),
                expr('int?'),
              ),
            )
            .thenStmt(block([checkReachable(true), checkPromoted(x, 'int')])),
      ]);
    });

    test('ifNullExpression allows promotion of tested var', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x
            .ifNull(
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  x.as_('int'),
                  checkPromoted(x, 'int'),
                ]),
                expr('int?'),
              ),
            )
            .thenStmt(block([checkReachable(true), checkPromoted(x, 'int')])),
      ]);
    });

    test('ifNullExpression discards promotions unrelated to tested expr', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        expr('int?')
            .ifNull(
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  x.as_('int'),
                  checkPromoted(x, 'int'),
                ]),
                expr('int?'),
              ),
            )
            .thenStmt(block([checkReachable(true), checkNotPromoted(x)])),
      ]);
    });

    test('ifNullExpression does not detect when RHS is unreachable', () {
      // Note: sound flow analysis changes this behavior.
      h.disableSoundFlowAnalysis();
      h.run([
        expr('int')
            .ifNull(second(checkReachable(true), expr('int')))
            .thenStmt(checkReachable(true)),
      ]);
    });

    test(
      'ifNullExpression determines reachability correctly for `Null` type',
      () {
        h.run([
          expr('Null')
              .ifNull(second(checkReachable(true), expr('Null')))
              .thenStmt(checkReachable(true)),
        ]);
      },
    );

    test(
      'ifNullExpression sets shortcut reachability correctly for `Null` type',
      () {
        h.run([
          expr('Null')
              .ifNull(second(checkReachable(true), throw_(expr('Object'))))
              .thenStmt(checkReachable(false)),
        ]);
      },
    );

    test('ifNullExpression sets shortcut reachability correctly for non-null '
        'type', () {
      // Note: sound flow analysis changes this behavior.
      h.disableSoundFlowAnalysis();
      h.run([
        expr('Object')
            .ifNull(second(checkReachable(true), throw_(expr('Object'))))
            .thenStmt(checkReachable(true)),
      ]);
    });

    test('ifStatement with early exit promotes in unreachable code', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        return_(),
        checkReachable(false),
        if_(x.eq(nullLiteral), [return_()]),
        checkReachable(false),
        checkPromoted(x, 'int'),
      ]);
    });

    test('ifStatement_end(false) keeps else branch if then branch exits', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.eq(nullLiteral), [return_()]),
        checkPromoted(x, 'int'),
      ]);
    });

    test('ifStatement_end() discards non-matching expression info from joined '
        'branches', () {
      var w = Var('w');
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      late ValueVersion xVersionBeforeIf;
      h.run([
        declare(w, type: 'Object', initializer: expr('Object')),
        declare(x, type: 'bool', initializer: expr('bool')),
        declare(y, type: 'bool', initializer: expr('bool')),
        declare(z, type: 'bool', initializer: expr('bool')),
        x.write(w.is_('int')),
        getVersions((nodes) {
          xVersionBeforeIf = nodes[x]!;
          expect(xVersionBeforeIf.conditionVariableState, isNotNull);
        }),
        if_(expr('bool'), [y.write(w.is_('String'))], [z.write(w.is_('bool'))]),
        getVersions((nodes) {
          expect(nodes[x], same(xVersionBeforeIf));
          expect(nodes[y]!.conditionVariableState, isNull);
          expect(nodes[z]!.conditionVariableState, isNull);
        }),
      ]);
    });

    test('ifStatement_end() ignores non-matching value version info from '
        '"then" path if unreachable', () {
      var x = Var('x');
      late ValueVersion xVersionBeforeIf;
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        getVersions((nodes) {
          xVersionBeforeIf = nodes[x]!;
        }),
        if_(expr('bool'), [x.write(expr('Object')), return_()]),
        getVersions((nodes) {
          expect(nodes[x], same(xVersionBeforeIf));
        }),
      ]);
    });

    test('ifStatement_end() ignores non-matching value version info from '
        '"else" path if unreachable', () {
      var x = Var('x');
      late ValueVersion xVersionBeforeIf;
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        getVersions((nodes) {
          xVersionBeforeIf = nodes[x]!;
        }),
        if_(expr('bool'), [], [x.write(expr('Object')), return_()]),
        getVersions((nodes) {
          expect(nodes[x], same(xVersionBeforeIf));
        }),
      ]);
    });

    test('initialize() promotes when not final', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int')),
        checkPromoted(x, 'int'),
      ]);
    });

    test('initialize() does not promote when final', () {
      var x = Var('x');
      h.run([
        declare(x, isFinal: true, type: 'int?', initializer: expr('int')),
        checkNotPromoted(x),
      ]);
    });

    group(
      'initialize() promotes implicitly typed vars to type parameter types',
      () {
        test('when not final', () {
          TypeRegistry.addTypeParameter('T');
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('T&int')),
            checkPromoted(x, 'T&int'),
          ]);
        });

        test('when final', () {
          TypeRegistry.addTypeParameter('T');
          var x = Var('x');
          h.run([
            declare(
              x,
              isFinal: true,
              initializer: expr('T&int'),
              expectInferredType: 'T',
            ),
            checkPromoted(x, 'T&int'),
          ]);
        });
      },
    );

    group("initialize() doesn't promote explicitly typed vars to type "
        'parameter types', () {
      test('when not final', () {
        var x = Var('x');
        TypeRegistry.addTypeParameter('T');
        h.run([
          declare(x, type: 'T', initializer: expr('T&int')),
          checkNotPromoted(x),
        ]);
      });

      test('when final', () {
        var x = Var('x');
        TypeRegistry.addTypeParameter('T');
        h.run([
          declare(x, isFinal: true, type: 'T', initializer: expr('T&int')),
          checkNotPromoted(x),
        ]);
      });
    });

    group(
      "initialize() doesn't promote implicitly typed vars to ordinary types",
      () {
        test('when not final', () {
          var x = Var('x');
          h.run([
            declare(
              x,
              initializer: expr('Null'),
              expectInferredType: 'dynamic',
            ),
            checkNotPromoted(x),
          ]);
        });

        test('when final', () {
          var x = Var('x');
          h.run([
            declare(
              x,
              isFinal: true,
              initializer: expr('Null'),
              expectInferredType: 'dynamic',
            ),
            checkNotPromoted(x),
          ]);
        });
      },
    );

    test('initialize() stores expressionInfo when not late', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(x, type: 'Object', initializer: y.eq(nullLiteral)),
        getVersions((nodes) {
          var info = nodes[x]!.conditionVariableState!;
          var key = h.promotionKeyStore.keyForVariable(y);
          expect(
            info.ifTrue.promotionInfo!.get(h, key)!.promotedTypes,
            isEmpty,
          );
          expect(
            info.ifFalse.promotionInfo!
                .get(h, key)!
                .promotedTypes
                .single
                .unwrapTypeView<Type>()
                .type,
            'int',
          );
        }),
      ]);
    });

    test('initialize() does not store expressionInfo when late', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(
          x,
          isLate: true,
          type: 'Object',
          initializer: y.eq(nullLiteral),
        ),
        getVersions((nodes) {
          expect(nodes[x]!.conditionVariableState, isNull);
        }),
      ]);
    });

    test('initialize() does not store expressionInfo for implicitly typed '
        'vars, pre-bug fix', () {
      h.disableRespectImplicitlyTypedVarInitializers();
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(x, initializer: y.eq(nullLiteral), expectInferredType: 'bool'),
        getVersions((nodes) {
          expect(nodes[x]!.conditionVariableState, isNull);
        }),
      ]);
    });

    test('initialize() stores expressionInfo for implicitly typed '
        'vars, post-bug fix', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(x, initializer: y.eq(nullLiteral), expectInferredType: 'bool'),
        getVersions((nodes) {
          expect(nodes[x]!.conditionVariableState, isNotNull);
        }),
      ]);
    });

    test('initialize() stores expressionInfo for explicitly typed '
        'vars, pre-bug fix', () {
      h.disableRespectImplicitlyTypedVarInitializers();
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(x, type: 'Object', initializer: y.eq(nullLiteral)),
        getVersions((nodes) {
          expect(nodes[x]!.conditionVariableState, isNotNull);
        }),
      ]);
    });

    test(
      'initialize() does not store expressionInfo for trivial expressions',
      () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(y, type: 'int?', initializer: expr('int?')),
          localFunction([y.write(expr('int?'))]),
          declare(
            x,
            type: 'Object',
            // `y == null` is a trivial expression because y has been write
            // captured.
            initializer: y
                .eq(nullLiteral)
                .getExpressionInfo((info) => expect(info, isNotNull)),
          ),
          getVersions((nodes) {
            expect(nodes[x]!.conditionVariableState, isNull);
          }),
        ]);
      },
    );

    void _checkIs(
      String declaredType,
      String tryPromoteType,
      String? expectedPromotedTypeThen,
      String? expectedPromotedTypeElse, {
      bool inverted = false,
      bool expectedReachableThen = true,
      bool expectedReachableElse = true,
    }) {
      var x = Var('x');
      late ValueVersion versionBeforePromotion;
      h.run([
        declare(x, type: declaredType, initializer: expr(declaredType)),
        getVersions((nodes) => versionBeforePromotion = nodes[x]!),
        if_(
          x.is_(tryPromoteType, isInverted: inverted),
          [
            checkReachable(expectedReachableThen),
            checkPromoted(x, expectedPromotedTypeThen),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
          [
            checkReachable(expectedReachableElse),
            checkPromoted(x, expectedPromotedTypeElse),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ],
        ),
      ]);
    }

    test('isExpression_end promotes to a subtype', () {
      _checkIs('int?', 'int', 'int', 'Never?');
    });

    test('isExpression_end promotes to a subtype, inverted', () {
      _checkIs('int?', 'int', 'Never?', 'int', inverted: true);
    });

    test('isExpression_end does not promote to a supertype', () {
      _checkIs('int', 'int?', null, null, expectedReachableElse: false);
    });

    test('isExpression_end does not promote to a supertype, inverted', () {
      _checkIs(
        'int',
        'int?',
        null,
        null,
        inverted: true,
        expectedReachableThen: false,
      );
    });

    test('isExpression_end does not promote to an unrelated type', () {
      _checkIs('int', 'String', null, null);
    });

    test(
      'isExpression_end does not promote to an unrelated type, inverted',
      () {
        _checkIs('int', 'String', null, null, inverted: true);
      },
    );

    test('isExpression_end() does not promote write-captured vars', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.is_('int'), [checkPromoted(x, 'int')]),
        localFunction([x.write(expr('int?'))]),
        if_(x.is_('int'), [checkNotPromoted(x)]),
      ]);
    });

    test('isExpression_end() sets reachability for `this`', () {
      h.thisType = 'C';
      h.run([
        if_(
          this_.is_('Never'),
          [checkReachable(false)],
          [checkReachable(true)],
        ),
      ]);
    });

    group('isExpression_end() sets reachability for property gets', () {
      test('on a variable', () {
        h.addMember('C', 'f', 'Object?');
        var x = Var('x');
        h.run([
          declare(x, type: 'C', initializer: expr('C')),
          if_(
            x.property('f').is_('Never'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test(
        'isExpression_end() variables in assignment expressions are promoted',
        () {
          // num x;
          // if ((x = <int>) is int) {
          //   x is promoted to `int`.
          // }
          // x is not promoted

          var x = Var('x');
          h.run([
            declare(x, type: 'num'),
            if_(x.write(expr('int')).is_('int'), [checkPromoted(x, 'int')]),
            checkNotPromoted(x),
          ]);
        },
      );

      test('isExpression_end() variables in assignment expressions are not'
          ' promoted when inference-update-4 is disabled', () {
        var x = Var('x');
        h.disableInferenceUpdate4();
        h.run([
          declare(x, type: 'num'),
          if_(x.write(expr('int')).is_('int'), [checkNotPromoted(x)]),
          checkNotPromoted(x),
        ]);
      });

      test('on an arbitrary expression', () {
        h.addMember('C', 'f', 'Object?');
        h.run([
          if_(
            expr('C').property('f').is_('Never'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('on explicit this', () {
        h.thisType = 'C';
        h.addMember('C', 'f', 'Object?');
        h.run([
          if_(
            this_.property('f').is_('Never'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('on implicit this/super', () {
        h.thisType = 'C';
        h.addMember('C', 'f', 'Object?');
        h.run([
          if_(
            thisProperty('f').is_('Never'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    test('isExpression_end() sets reachability for arbitrary exprs', () {
      h.run([
        if_(
          expr('int').is_('Never'),
          [checkReachable(false)],
          [checkReachable(true)],
        ),
      ]);
    });

    test('labeledBlock without break', () {
      var x = Var('x');
      var l = Label('l');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.isNot('int'), [l.thenStmt(return_())]),
        checkPromoted(x, 'int'),
      ]);
    });

    test('labeledBlock with break joins', () {
      var x = Var('x');
      var l = Label('l');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.isNot('int'), [
          l.thenStmt(
            block([
              if_(expr('bool'), [break_(l)]),
              return_(),
            ]),
          ),
        ]),
        checkNotPromoted(x),
      ]);
    });

    test('logicalBinaryOp_rightBegin(isAnd: true) promotes in RHS', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.notEq(nullLiteral).and(second(checkPromoted(x, 'int'), expr('bool'))),
      ]);
    });

    test('logicalBinaryOp_rightEnd(isAnd: true) keeps promotions from RHS', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(expr('bool').and(x.notEq(nullLiteral)), [checkPromoted(x, 'int')]),
      ]);
    });

    test(
      'logicalBinaryOp_rightEnd(isAnd: false) keeps promotions from RHS',
      () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          if_(expr('bool').or(x.eq(nullLiteral)), [], [
            checkPromoted(x, 'int'),
          ]),
        ]);
      },
    );

    test('logicalBinaryOp_rightBegin(isAnd: false) promotes in RHS', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.eq(nullLiteral).or(second(checkPromoted(x, 'int'), expr('bool'))),
      ]);
    });

    test('logicalBinaryOp(isAnd: true) joins promotions', () {
      // if (x != null && y != null) {
      //   promotes x and y
      // }

      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        if_(x.notEq(nullLiteral).and(y.notEq(nullLiteral)), [
          checkPromoted(x, 'int'),
          checkPromoted(y, 'int'),
        ]),
      ]);
    });

    test('logicalBinaryOp(isAnd: false) joins promotions', () {
      // if (x == null || y == null) {} else {
      //   promotes x and y
      // }

      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        if_(x.eq(nullLiteral).or(y.eq(nullLiteral)), [], [
          checkPromoted(x, 'int'),
          checkPromoted(y, 'int'),
        ]),
      ]);
    });

    test('logicalNot_end() inverts a condition', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(
          x.eq(nullLiteral).not,
          [checkPromoted(x, 'int')],
          [checkNotPromoted(x)],
        ),
      ]);
    });

    test('logicalNot_end() handles null literals', () {
      h.run([
        // `!null` would be a compile error, but we need to make sure we don't
        // crash.
        if_(nullLiteral.not, [], []),
      ]);
    });

    test('nonNullAssert_end(x) promotes', () {
      var x = Var('x');
      late ValueVersion versionBeforePromotion;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => versionBeforePromotion = nodes[x]!),
        x.nonNullAssert,
        checkPromoted(x, 'int'),
        getVersions((nodes) => expect(nodes[x], same(versionBeforePromotion))),
      ]);
    });

    test('nonNullAssert_end sets reachability if type is `Null`', () {
      // Note: this is handled by the general mechanism that marks control flow
      // as reachable after any expression with static type `Never`.  This is
      // implemented in the flow analysis client, but we test it here anyway as
      // a validation of the "mini AST" logic.
      h.run([expr('Null').nonNullAssert.thenStmt(checkReachable(false))]);
    });

    test('nullAwareAccess temporarily promotes', () {
      var x = Var('x');
      late ValueVersion versionBeforePromotion;
      h.addMember('int', 'f', 'Null Function(Object?)');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => versionBeforePromotion = nodes[x]!),
        x.invokeMethod('f', [
          listLiteral(elementType: 'dynamic', [
            checkReachable(true),
            checkPromoted(x, 'int'),
            getVersions(
              (nodes) => expect(nodes[x], same(versionBeforePromotion)),
            ),
          ]),
        ], isNullAware: true),
        checkNotPromoted(x),
        getVersions((nodes) => expect(nodes[x], same(versionBeforePromotion))),
      ]);
    });

    test('nullAwareAccess promotes the target of a cascade', () {
      var x = Var('x');
      h.addMember('int', 'f', 'Null Function(Object?)');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.cascade([
          (placeholder) => placeholder.invokeMethod('f', [
            listLiteral(elementType: 'dynamic', [
              checkReachable(true),
              checkPromoted(x, 'int'),
            ]),
          ]),
        ], isNullAware: true),
      ]);
    });

    test('nullAwareAccess preserves demotions', () {
      var x = Var('x');
      h.addMember('int', 'f', 'Null Function(Object?)');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        expr('int').invokeMethod('f', [
          listLiteral(elementType: 'dynamic', [
            checkReachable(true),
            checkPromoted(x, 'int'),
            x.write(expr('int?')),
          ]),
        ], isNullAware: true),
        checkNotPromoted(x),
      ]);
    });

    test('nullAwareAccess sets reachability correctly for `Null` type', () {
      h.addMember('Never', 'f', 'Null Function(Object?)');
      h.run([
        expr('Null')
            .invokeMethod('f', [checkReachable(false)], isNullAware: true),
        checkReachable(true),
      ]);
    });

    test('parenthesizedExpression preserves promotion behaviors', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.parenthesized.notEq(nullLiteral.parenthesized).parenthesized, [
          checkPromoted(x, 'int'),
        ]),
      ]);
    });

    test('ifCase splits control flow', () {
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      var w = Var('w');
      h.run([
        declare(x, type: 'int'),
        declare(y, type: 'int'),
        declare(z, type: 'int'),
        ifCase(
          expr('num'),
          w.pattern(type: 'int'),
          [x.write(expr('int')), y.write(expr('int'))],
          [y.write(expr('int')), z.write(expr('int'))],
        ),
        checkAssigned(x, false),
        checkAssigned(y, true),
        checkAssigned(z, false),
      ]);
    });

    test('ifCase does not promote when expression true', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        ifCase(x.notEq(nullLiteral), intLiteral(0).pattern, [
          checkNotPromoted(x),
        ]),
      ]);
    });

    test('promote promotes to a subtype and sets type of interest', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'num?', initializer: expr('num?')),
        checkNotPromoted(x),
        x.as_('num'),
        checkPromoted(x, 'num'),
        // Check that it's a type of interest by promoting and de-promoting.
        if_(x.is_('int'), [
          checkPromoted(x, 'int'),
          x.write(expr('num')),
          checkPromoted(x, 'num'),
        ]),
      ]);
    });

    test('promote does not promote to a non-subtype', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'num?', initializer: expr('num?')),
        checkNotPromoted(x),
        x.as_('String'),
        checkNotPromoted(x),
      ]);
    });

    test('promote does not promote if variable is write-captured', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'num?', initializer: expr('num?')),
        checkNotPromoted(x),
        localFunction([x.write(expr('num'))]),
        x.as_('num'),
        checkNotPromoted(x),
      ]);
    });

    test('promotedType handles not-yet-seen variables', () {
      // Note: this is needed for error recovery in the analyzer.

      var x = Var('x');
      h.run([
        checkNotPromoted(x),
        declare(x, type: 'int', initializer: expr('int')),
      ]);
    });

    test('postIncDec() does not store expressionInfo in the write', () {
      // num x;
      // if (x++ is int) {
      //   x is not promoted.
      // }

      var x = Var('x');
      h.run([
        declare(x, type: 'num'),
        if_(
          x
              .postIncDec()
              .is_('int')
              .getExpressionInfo((info) => expect(info, isNull)),
          [checkNotPromoted(x)],
        ),
        checkNotPromoted(x),
      ]);
    });

    test('postIncDec() demotes to the written type', () {
      // If `x` has type B, but is promoted to subtype C and then D, and D
      // has a `+` operator that returns C, then after `x++`, `x` should be
      // demoted to C.
      var x = Var('x');
      h.addSuperInterfaces('B', (_) => [Type('Object')]);
      h.addSuperInterfaces('C', (_) => [Type('B'), Type('Object')]);
      h.addSuperInterfaces('D', (_) => [Type('C'), Type('B'), Type('Object')]);
      h.addMember('D', '+', 'C Function(int)');
      h.run([
        declare(x, initializer: expr('B')),
        x.as_('C'),
        x.as_('D'),
        x.postIncDec(),
        checkPromoted(x, 'C'),
      ]);
    });

    test('preIncDec() stores expressionInfo in the write', () {
      // num x;
      // if (++x is int) {
      //   x is promoted.
      // }

      var x = Var('x');
      h.run([
        declare(x, type: 'num'),
        if_(
          x
              .preIncDec()
              .is_('int')
              .getExpressionInfo((info) => expect(info, isNotNull)),
          [checkPromoted(x, 'int')],
        ),
        checkNotPromoted(x),
      ]);
    });

    test('preIncDec() demotes to the written type', () {
      // If `x` has type B, but is promoted to subtype C and then D, and D
      // has a `+` operator that returns C, then after `++x`, `x` should be
      // demoted to C.
      var x = Var('x');
      h.addSuperInterfaces('B', (_) => [Type('Object')]);
      h.addSuperInterfaces('C', (_) => [Type('B'), Type('Object')]);
      h.addSuperInterfaces('D', (_) => [Type('C'), Type('B'), Type('Object')]);
      h.addMember('D', '+', 'C Function(int)');
      h.run([
        declare(x, initializer: expr('B')),
        x.as_('C'),
        x.as_('D'),
        x.preIncDec(),
        checkPromoted(x, 'C'),
      ]);
    });

    group('suspension:', () {
      group('await:', () {
        test('demotes variables written to in an outer function', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            localFunction([
              x.as_('int'),
              checkPromoted(x, 'int'),
              await_(expr('Future<void>')),
              checkNotPromoted(x),
            ]),
            x.write(expr('Object?')),
          ]);
        });

        test(
          'unnecessary to demote variables written to in an inner function',
          () {
            // No demotion is necessary in this case because it's not sound to
            // promote the variable in the first place.
            var x = Var('x');
            h.run([
              declare(x, initializer: expr('Object?')),
              localFunction([
                x.as_('int'),
                // As far as flow analysis knows, evaluation of any nontrivial
                // expression in this local function could potentially cause
                // another instance of this local function to be invoked, which
                // could in turn potentially write to `x`. So it's not sound to
                // promote `x` to `int`.
                checkNotPromoted(x),
                await_(expr('Future<void>')),
                checkNotPromoted(x),
                x.write(expr('Object?')),
                checkNotPromoted(x),
              ]),
            ]);
          },
        );

        test('demotes after the await operand', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            localFunction([
              x.as_('int'),
              checkPromoted(x, 'int'),
              await_(second(checkPromoted(x, 'int'), expr('Future<void>'))),
              checkNotPromoted(x),
            ]),
            x.write(expr('Object?')),
          ]);
        });

        test('does not demote variables declared in the current function', () {
          var x = Var('x');
          h.run([
            localFunction([
              declare(x, initializer: expr('Object?')),
              x.as_('int'),
              checkPromoted(x, 'int'),
              await_(expr('Future<void>')),
              checkPromoted(x, 'int'),
              x.write(expr('Object?')),
            ]),
          ]);
        });

        test('does not demote variables that are not written anywhere', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            localFunction([
              x.as_('int'),
              checkPromoted(x, 'int'),
              await_(expr('Future<void>')),
              checkPromoted(x, 'int'),
            ]),
          ]);
        });
      });

      group('yield:', () {
        test('demotes variables written to in an outer function', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            localFunction([
              x.as_('int'),
              checkPromoted(x, 'int'),
              yield_(expr('Future<void>')),
              checkNotPromoted(x),
            ]),
            x.write(expr('Object?')),
          ]);
        });

        test(
          'unnecessary to demote variables written to in an inner function',
          () {
            // No demotion is necessary in this case because it's not sound to
            // promote the variable in the first place.
            var x = Var('x');
            h.run([
              declare(x, initializer: expr('Object?')),
              localFunction([
                x.as_('int'),
                // As far as flow analysis knows, evaluation of any nontrivial
                // expression in this local function could potentially cause
                // another instance of this local function to be invoked, which
                // could in turn potentially write to `x`. So it's not sound to
                // promote `x` to `int`.
                checkNotPromoted(x),
                yield_(expr('Future<void>')),
                checkNotPromoted(x),
                x.write(expr('Object?')),
                checkNotPromoted(x),
              ]),
            ]);
          },
        );

        test('demotes after the yield operand', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            localFunction([
              x.as_('int'),
              checkPromoted(x, 'int'),
              yield_(second(checkPromoted(x, 'int'), expr('Future<void>'))),
              checkNotPromoted(x),
            ]),
            x.write(expr('Object?')),
          ]);
        });

        test('does not demote variables declared in the current function', () {
          var x = Var('x');
          h.run([
            localFunction([
              declare(x, initializer: expr('Object?')),
              x.as_('int'),
              checkPromoted(x, 'int'),
              yield_(expr('Future<void>')),
              checkPromoted(x, 'int'),
              x.write(expr('Object?')),
            ]),
          ]);
        });

        test('does not demote variables that are not written anywhere', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            localFunction([
              x.as_('int'),
              checkPromoted(x, 'int'),
              yield_(expr('Future<void>')),
              checkPromoted(x, 'int'),
            ]),
          ]);
        });
      });
    });

    test('switchExpression throw in scrutinee makes all cases unreachable', () {
      h.run([
        switchExpr(throw_(expr('C')), [
          intLiteral(0).pattern
              .thenExpr(second(checkReachable(false), intLiteral(1))),
          wildcard().thenExpr(second(checkReachable(false), intLiteral(2))),
        ]),
        checkReachable(false),
      ]);
    });

    test('switchExpression throw in case body has isolated effect', () {
      h.run([
        switchExpr(expr('int'), [
          intLiteral(0).pattern.thenExpr(throw_(expr('C'))),
          wildcard().thenExpr(second(checkReachable(true), intLiteral(2))),
        ]),
        checkReachable(true),
      ]);
    });

    test('switchExpression throw in all case bodies affects flow after', () {
      h.run([
        switchExpr(expr('int'), [
          intLiteral(0).pattern.thenExpr(throw_(expr('C'))),
          wildcard().thenExpr(throw_(expr('C'))),
        ]),
        checkReachable(false),
      ]);
    });

    test('switchExpression var promotes', () {
      var x = Var('x');
      h.run([
        switchExpr(expr('int'), [
          x
              .pattern(type: 'int?')
              .thenExpr(second(checkPromoted(x, 'int'), nullLiteral)),
        ]),
      ]);
    });

    test('switchStatement throw in scrutinee makes all cases unreachable', () {
      h.run([
        switch_(throw_(expr('int')), [
          intLiteral(0).pattern.then([checkReachable(false)]),
          intLiteral(1).pattern.then([checkReachable(false)]),
        ]),
        checkReachable(false),
      ]);
    });

    test('switchStatement var promotes', () {
      var x = Var('x');
      h.run([
        switch_(expr('int'), [
          x.pattern(type: 'int?').then([checkPromoted(x, 'int')]),
        ]),
      ]);
    });

    test('switchStatement_afterWhen() promotes', () {
      var x = Var('x');
      h.run([
        switch_(expr('num'), [
          x.pattern().when(x.is_('int')).then([checkPromoted(x, 'int')]),
        ]),
      ]);
    });

    test('switchStatement_afterWhen() called for switch expressions', () {
      var x = Var('x');
      h.run([
        switchExpr(expr('num'), [
          x
              .pattern()
              .when(x.is_('int'))
              .thenExpr(second(checkPromoted(x, 'int'), expr('String'))),
        ]),
      ]);
    });

    test('switchStatement_beginCase(false) restores previous promotions', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        switch_(expr('int'), [
          intLiteral(0).pattern.then([
            checkPromoted(x, 'int'),
            x.write(expr('int?')),
            checkNotPromoted(x),
          ]),
          intLiteral(1).pattern.then([
            checkPromoted(x, 'int'),
            x.write(expr('int?')),
            checkNotPromoted(x),
          ]),
        ]),
      ]);
    });

    test('switchStatement_beginCase(false) does not un-promote', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        switch_(expr('int'), [
          intLiteral(0).pattern.then([
            checkPromoted(x, 'int'),
            x.write(expr('int?')),
            checkNotPromoted(x),
          ]),
        ]),
      ]);
    });

    test(
      'switchStatement_beginCase(false) handles write captures in cases',
      () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          x.as_('int'),
          switch_(expr('int'), [
            intLiteral(0).pattern.then([
              checkPromoted(x, 'int'),
              localFunction([x.write(expr('int?'))]),
              checkNotPromoted(x),
            ]),
          ]),
        ]);
      },
    );

    test('switchStatement_beginCase(true) un-promotes', () {
      var x = Var('x');
      late ValueVersion versionBeforeSwitch;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        switch_(
          expr('int').thenStmt(
            block([
              checkPromoted(x, 'int'),
              getVersions((nodes) => versionBeforeSwitch = nodes[x]!),
            ]),
          ),
          [
            switchStatementMember(
              [intLiteral(0).pattern],
              [
                checkNotPromoted(x),
                getVersions(
                  (nodes) => expect(nodes[x], isNot(versionBeforeSwitch)),
                ),
                x.write(expr('int?')),
                checkNotPromoted(x),
              ],
              hasLabels: true,
            ),
          ],
        ),
      ]);
    });

    test('switchStatement_beginCase(true) handles write captures in cases', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        switch_(expr('int'), [
          switchStatementMember(
            [intLiteral(0).pattern],
            [
              x.as_('int'),
              checkNotPromoted(x),
              localFunction([x.write(expr('int?'))]),
              checkNotPromoted(x),
            ],
            hasLabels: true,
          ),
        ]),
      ]);
    });

    test('switchStatement_end(false) joins break and default', () {
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        y.as_('int'),
        z.as_('int'),
        switch_(expr('int'), [
          intLiteral(0).pattern
              .then([x.as_('int'), y.write(expr('int?')), break_()]),
        ]),
        checkNotPromoted(x),
        checkNotPromoted(y),
        checkPromoted(z, 'int'),
      ]);
    });

    test('switchStatement_end(true) joins breaks', () {
      var w = Var('w');
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(w, type: 'int?', initializer: expr('int?')),
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        y.as_('int'),
        z.as_('int'),
        switch_(expr('int'), [
          intLiteral(0).pattern.then([
            w.as_('int'),
            y.as_('int'),
            x.write(expr('int?')),
            break_(),
          ]),
          default_.then([
            w.as_('int'),
            x.as_('int'),
            y.write(expr('int?')),
            break_(),
          ]),
        ]),
        checkPromoted(w, 'int'),
        checkNotPromoted(x),
        checkNotPromoted(y),
        checkPromoted(z, 'int'),
      ]);
    });

    test('switchStatement_end(true) allows fall-through of last case', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        switch_(expr('int'), [
          intLiteral(0).pattern.then([x.as_('int'), break_()]),
          default_.then([]),
        ]),
        checkNotPromoted(x),
      ]);
    });

    test('switchStatement_endAlternative() joins branches', () {
      var x1 = Var('x', identity: 'x1');
      var x2 = Var('x', identity: 'x2');
      PatternVariableJoin('x', expectedComponents: [x1, x2]);
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(y, type: 'num'),
        declare(z, type: 'num'),
        switch_(expr('num'), [
          switchStatementMember(
            [
              x1.pattern().when(x1.is_('int').and(y.is_('int'))),
              x2.pattern().when(y.is_('int').and(z.is_('int'))),
            ],
            [
              checkNotPromoted(x2),
              checkPromoted(y, 'int'),
              checkNotPromoted(z),
            ],
          ),
        ]),
      ]);
    });

    test('switchStatement_endAlternatives() gives pattern variables state when '
        'labeled', () {
      var x = Var('x');
      PatternVariableJoin('x', expectedComponents: [x]);
      h.run([
        switch_(expr('Object?'), [
          switchStatementMember(
            [x.pattern(type: 'int?')],
            [
              checkAssigned(x, false),
              checkUnassigned(x, true),
              x.write(expr('int')),
              checkAssigned(x, true),
              checkPromoted(x, 'int'),
            ],
            hasLabels: true,
          ),
        ]),
      ]);
    });

    test('switchStatement_endAlternatives() gives pattern variables state with '
        'default', () {
      var x = Var('x');
      PatternVariableJoin('x', expectedComponents: [x]);
      h.run([
        switch_(expr('Object?'), [
          switchStatementMember(
            [x.pattern(type: 'int?'), default_],
            [
              checkAssigned(x, false),
              checkUnassigned(x, true),
              x.write(expr('int')),
              checkAssigned(x, true),
              checkPromoted(x, 'int'),
            ],
          ),
        ]),
      ]);
    });

    test('tryCatchStatement_bodyEnd() restores pre-try state', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        y.as_('int'),
        try_([x.as_('int'), checkPromoted(x, 'int'), checkPromoted(y, 'int')])
            .catch_(
              type: 'dynamic',
              body: [checkNotPromoted(x), checkPromoted(y, 'int')],
            ),
      ]);
    });

    test(
      'tryCatchStatement_bodyEnd() un-promotes variables assigned in body',
      () {
        var x = Var('x');
        late ValueVersion versionAfterTry;
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          x.as_('int'),
          checkPromoted(x, 'int'),
          try_([
            x.write(expr('int?')),
            x.as_('int'),
            checkPromoted(x, 'int'),
            getVersions((nodes) => versionAfterTry = nodes[x]!),
          ]).catch_(
            type: 'dynamic',
            body: [
              checkNotPromoted(x),
              getVersions((nodes) => expect(nodes[x], isNot(versionAfterTry))),
            ],
          ),
        ]);
      },
    );

    test('tryCatchStatement_bodyEnd() marks final vars assigned in body as not '
        'definitely unassigned', () {
      // final int? x;
      // try {
      //   x = <int>;
      // } catch (_) {
      //   x is not definitely unassigned
      // }
      var x = Var('x', isFinal: true);
      h.run([
        declare(x, type: 'int?'),
        checkUnassigned(x, true),
        try_([x.write(expr('int'))])
            .catch_(type: 'dynamic', body: [checkUnassigned(x, false)]),
      ]);
    });

    test('tryCatchStatement_bodyEnd() marks final vars assigned in body as not '
        'definitely unassigned with inference-update-4 disabled', () {
      // See test for "tryCatchStatement_bodyEnd() marks final vars assigned in
      // body as not definitely unassigned" for enabled behavior.
      var x = Var('x', isFinal: true);
      h.disableInferenceUpdate4();
      h.run([
        declare(x, type: 'int?'),
        checkUnassigned(x, true),
        try_([x.write(expr('int'))])
            .catch_(type: 'dynamic', body: [checkUnassigned(x, false)]),
      ]);
    });

    test('tryCatchStatement_bodyEnd() preserves write captures in body', () {
      // Note: it's not necessary for the write capture to survive to the end of
      // the try body, because an exception could occur at any time.  We check
      // this by putting an exit in the try body.

      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        try_([
          localFunction([x.write(expr('int?'))]),
          return_(),
        ]).catch_(type: 'dynamic', body: [x.as_('int'), checkNotPromoted(x)]),
      ]);
    });

    test(
      'tryCatchStatement_catchBegin() restores previous post-body state',
      () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          try_([])
              .catch_(
                type: 'dynamic',
                body: [x.as_('int'), checkPromoted(x, 'int')],
              )
              .catch_(type: 'dynamic', body: [checkNotPromoted(x)]),
        ]);
      },
    );

    test('tryCatchStatement_catchBegin() initializes vars', () {
      var e = Var('e');
      var st = Var('st');
      h.run([
        try_([]).catch_(
          exception: e,
          stackTrace: st,
          body: [checkAssigned(e, true), checkAssigned(st, true)],
        ),
      ]);
    });

    test('Exception variable is promotable', () {
      var e = Var('e');
      h.run([
        try_([]).catch_(
          exception: e,
          body: [checkNotPromoted(e), e.as_('int'), checkPromoted(e, 'int')],
        ),
      ]);
    });

    test('Exception variable is promotable', () {
      var e = Var('e');
      h.run([
        try_([]).catch_(
          type: 'Object',
          exception: e,
          body: [
            e.checkType('Object'),
            checkNotPromoted(e),
            e.as_('String'),
            checkPromoted(e, 'String'),
          ],
        ),
      ]);
    });

    test('StackTrace variable is promotable', () {
      TypeRegistry.addInterfaceTypeName('StackTraceSubtype');
      h.addSuperInterfaces(
        'StackTraceSubtype',
        (_) => [Type('StackTrace'), Type('Object')],
      );
      var e = Var('e');
      var st = Var('st');
      h.run([
        try_([]).catch_(
          exception: e,
          stackTrace: st,
          body: [
            st.checkType('StackTrace'),
            checkNotPromoted(st),
            st.as_('StackTraceSubtype'),
            checkPromoted(st, 'StackTraceSubtype'),
          ],
        ),
      ]);
    });

    test(
      'tryCatchStatement_catchEnd() joins catch state with after-try state',
      () {
        var x = Var('x');
        var y = Var('y');
        var z = Var('z');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          declare(y, type: 'int?', initializer: expr('int?')),
          declare(z, type: 'int?', initializer: expr('int?')),
          try_([x.as_('int'), y.as_('int')])
              .catch_(type: 'dynamic', body: [x.as_('int'), z.as_('int')]),
          // Only x should be promoted, because it's the only variable
          // promoted in both the try body and the catch handler.
          checkPromoted(x, 'int'), checkNotPromoted(y), checkNotPromoted(z),
        ]);
      },
    );

    test('tryCatchStatement_catchEnd() joins catch states', () {
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        try_([return_()])
            .catch_(type: 'dynamic', body: [x.as_('int'), y.as_('int')])
            .catch_(type: 'dynamic', body: [x.as_('int'), z.as_('int')]),
        // Only x should be promoted, because it's the only variable promoted
        // in both catch handlers.
        checkPromoted(x, 'int'), checkNotPromoted(y), checkNotPromoted(z),
      ]);
    });

    test('tryFinallyStatement_finallyBegin() restores pre-try state', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        y.as_('int'),
        try_([x.as_('int'), checkPromoted(x, 'int'), checkPromoted(y, 'int')])
            .finally_([checkNotPromoted(x), checkPromoted(y, 'int')]),
      ]);
    });

    test('tryFinallyStatement_finallyBegin() un-promotes variables assigned in '
        'body', () {
      var x = Var('x');
      late ValueVersion versionAtStartOfTry;
      late ValueVersion versionAfterTry;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        try_([
          getVersions((nodes) => versionAtStartOfTry = nodes[x]!),
          x.write(expr('int?')),
          x.as_('int'),
          checkPromoted(x, 'int'),
          getVersions((nodes) => versionAfterTry = nodes[x]!),
        ]).finally_([
          checkNotPromoted(x),
          // The value version for X should be different from what it was at any
          // time during the try block, because there is no telling at what
          // point an exception might have occurred.
          getVersions((nodes) {
            expect(nodes[x], isNot(versionAtStartOfTry));
            expect(nodes[x], isNot(versionAfterTry));
          }),
        ]),
      ]);
    });

    test(
      'tryFinallyStatement_finallyBegin() preserves write captures in body',
      () {
        // Note: it's not necessary for the write capture to survive to the end
        // of the try body, because an exception could occur at any time.  We
        // check this by putting an exit in the try body.

        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          try_([
            localFunction([x.write(expr('int?'))]),
            return_(),
          ]).finally_([x.as_('int'), checkNotPromoted(x)]),
        ]);
      },
    );

    test('tryFinallyStatement_end() restores promotions from try body', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        try_([x.as_('int'), checkPromoted(x, 'int')]).finally_([
          checkNotPromoted(x),
          y.as_('int'),
          checkPromoted(y, 'int'),
        ]),
        // Both x and y should now be promoted.
        checkPromoted(x, 'int'), checkPromoted(y, 'int'),
      ]);
    });

    test('tryFinallyStatement_end() does not restore try body promotions for '
        'variables assigned in finally', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion xVersionAtEndOfFinally;
      late ValueVersion yVersionAtEndOfFinally;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        try_([x.as_('int'), checkPromoted(x, 'int')]).finally_([
          checkNotPromoted(x),
          x.write(expr('int?')),
          y.write(expr('int?')),
          y.as_('int'),
          checkPromoted(y, 'int'),
          getVersions((nodes) {
            xVersionAtEndOfFinally = nodes[x]!;
            yVersionAtEndOfFinally = nodes[y]!;
          }),
        ]),
        // x should not be re-promoted, because it might have been assigned a
        // non-promoted value in the "finally" block.  But y's promotion still
        // stands, because y was promoted in the finally block.
        checkNotPromoted(x), checkPromoted(y, 'int'),
        // Both x and y should have the same value versions they had at the end
        // of the finally block, since the finally block is guaranteed to have
        // executed.
        getVersions((nodes) {
          expect(nodes[x], same(xVersionAtEndOfFinally));
          expect(nodes[y], same(yVersionAtEndOfFinally));
        }),
      ]);
    });

    group('allowLocalBooleanVarsToPromote', () {
      test('tryFinallyStatement_end() restores value versions from try block '
          'when it is sound to do so', () {
        var x = Var('x');
        var y = Var('y');
        late ValueVersion xVersionAtEndOfTry;
        late ValueVersion yVersionAtEndOfTry;
        late ValueVersion xVersionAtEndOfFinally;
        late ValueVersion yVersionAtEndOfFinally;
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          declare(y, type: 'int?', initializer: expr('int?')),
          try_([
            x.write(expr('int?')),
            y.write(expr('int?')),
            getVersions((nodes) {
              xVersionAtEndOfTry = nodes[x]!;
              yVersionAtEndOfTry = nodes[y]!;
            }),
          ]).finally_([
            if_(expr('bool'), [x.write(expr('int?'))]),
            if_(expr('bool'), [y.write(expr('int?')), return_()]),
            getVersions((nodes) {
              xVersionAtEndOfFinally = nodes[x]!;
              yVersionAtEndOfFinally = nodes[y]!;
              expect(xVersionAtEndOfFinally, isNot(same(xVersionAtEndOfTry)));
              expect(yVersionAtEndOfFinally, isNot(same(yVersionAtEndOfTry)));
            }),
          ]),
          // x's value version should still match what it was at the end of the
          // finally block, because it might have been written to. But y can't
          // have been written to, because once we reach here, we know that the
          // finally block completed normally, and the write to y always leads
          // to the explicit return. So y's value version should be restored
          // back to match that from the end of the try block.
          getVersions((nodes) {
            expect(nodes[x], same(xVersionAtEndOfFinally));
            expect(nodes[y], same(yVersionAtEndOfTry));
          }),
        ]);
      });

      test('tryFinallyStatement_end() sets unreachable if end of try block '
          'unreachable', () {
        h.run([
          try_([return_(), checkReachable(false)])
              .finally_([checkReachable(true)]),
          checkReachable(false),
        ]);
      });

      test('tryFinallyStatement_end() sets unreachable if end of finally block '
          'unreachable', () {
        h.run([
          try_([checkReachable(true)])
              .finally_([return_(), checkReachable(false)]),
          checkReachable(false),
        ]);
      });

      test('tryFinallyStatement_end() handles a variable declared only in the '
          'try block', () {
        var x = Var('x');
        h.run([
          try_([declare(x, type: 'int?', initializer: expr('int?'))])
              .finally_([]),
        ]);
      });

      test('tryFinallyStatement_end() handles a variable declared only in the '
          'finally block', () {
        var x = Var('x');
        h.run([
          try_([])
              .finally_([declare(x, type: 'int?', initializer: expr('int?'))]),
        ]);
      });

      test('tryFinallyStatement_end() handles a variable that was write '
          'captured in the try block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          try_([
            localFunction([x.write(expr('int?'))]),
          ]).finally_([]),
          if_(x.notEq(nullLiteral), [checkNotPromoted(x)]),
        ]);
      });

      test('tryFinallyStatement_end() handles a variable that was write '
          'captured in the finally block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          try_([]).finally_([
            localFunction([x.write(expr('int?'))]),
          ]),
          if_(x.notEq(nullLiteral), [checkNotPromoted(x)]),
        ]);
      });

      test('tryFinallyStatement_end() handles a variable that was promoted in '
          'the try block and write captured in the finally block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          try_([
            if_(x.eq(nullLiteral), [return_()]),
            checkPromoted(x, 'int'),
          ]).finally_([
            localFunction([x.write(expr('int?'))]),
          ]),
          // The capture in the `finally` cancels old promotions and prevents
          // future promotions.
          checkNotPromoted(x),
          if_(x.notEq(nullLiteral), [checkNotPromoted(x)]),
        ]);
      });

      test('tryFinallyStatement_end() keeps promotions from both try and '
          'finally blocks when there is no write in the finally block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object', initializer: expr('Object')),
          try_([
            if_(x.is_('num', isInverted: true), [return_()]),
            checkPromoted(x, 'num'),
          ]).finally_([
            if_(x.is_('int', isInverted: true), [return_()]),
          ]),
          // The promotion chain now contains both `num` and `int`.
          checkPromoted(x, 'int'),
          x.write(expr('num')),
          checkPromoted(x, 'num'),
        ]);
      });

      test('tryFinallyStatement_end() keeps promotions from the finally block '
          'when there is a write in the finally block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object', initializer: expr('Object')),
          try_([
            if_(x.is_('String', isInverted: true), [return_()]),
            checkPromoted(x, 'String'),
          ]).finally_([
            x.write(expr('Object')),
            if_(x.is_('int', isInverted: true), [return_()]),
          ]),
          checkPromoted(x, 'int'),
        ]);
      });

      test(
        'tryFinallyStatement_end() keeps tests from both the try and finally '
        'blocks',
        () {
          var x = Var('x');
          h.run([
            declare(x, type: 'Object', initializer: expr('Object')),
            try_([
              if_(x.is_('String', isInverted: true), []),
              checkNotPromoted(x),
            ]).finally_([
              if_(x.is_('int', isInverted: true), []),
              checkNotPromoted(x),
            ]),
            checkNotPromoted(x),
            if_(
              expr('bool'),
              [x.write(expr('String')), checkPromoted(x, 'String')],
              [x.write(expr('int')), checkPromoted(x, 'int')],
            ),
          ]);
        },
      );

      test(
        'tryFinallyStatement_end() handles variables not definitely assigned '
        'in either the try or finally block',
        () {
          var x = Var('x');
          h.run([
            declare(x, type: 'Object'),
            checkAssigned(x, false),
            try_([
              if_(expr('bool'), [x.write(expr('Object'))]),
              checkAssigned(x, false),
            ]).finally_([
              if_(expr('bool'), [x.write(expr('Object'))]),
              checkAssigned(x, false),
            ]),
            checkAssigned(x, false),
          ]);
        },
      );

      test('tryFinallyStatement_end() handles variables definitely assigned in '
          'the try block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object'),
          checkAssigned(x, false),
          try_([x.write(expr('Object')), checkAssigned(x, true)]).finally_([
            if_(expr('bool'), [x.write(expr('Object'))]),
            checkAssigned(x, false),
          ]),
          checkAssigned(x, true),
        ]);
      });

      test('tryFinallyStatement_end() handles variables definitely assigned in '
          'the finally block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object'),
          checkAssigned(x, false),
          try_([
            if_(expr('bool'), [x.write(expr('Object'))]),
            checkAssigned(x, false),
          ]).finally_([x.write(expr('Object')), checkAssigned(x, true)]),
          checkAssigned(x, true),
        ]);
      });

      test('tryFinallyStatement_end() handles variables definitely unassigned '
          'in both the try and finally blocks', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object'),
          checkUnassigned(x, true),
          try_([checkUnassigned(x, true)]).finally_([checkUnassigned(x, true)]),
          checkUnassigned(x, true),
        ]);
      });

      test('tryFinallyStatement_end() handles variables definitely unassigned '
          'in the try but not the finally block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object'),
          checkUnassigned(x, true),
          try_([checkUnassigned(x, true)]).finally_([
            if_(expr('bool'), [x.write(expr('Object'))]),
            checkUnassigned(x, false),
          ]),
          checkUnassigned(x, false),
        ]);
      });

      test('tryFinallyStatement_end() handles variables definitely unassigned '
          'in the finally but not the try block', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object'),
          checkUnassigned(x, true),
          try_([
            if_(expr('bool'), [x.write(expr('Object'))]),
            checkUnassigned(x, false),
          ]).finally_([checkUnassigned(x, false)]),
          checkUnassigned(x, false),
        ]);
      });
    });

    test('variableRead() restores promotions from previous write()', () {
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'bool', initializer: expr('bool')),
        // Create a variable that promotes x if its value is true, and y if its
        // value is false.
        z.write(
          x
              .notEq(nullLiteral)
              .conditional(
                booleanLiteral(true),
                y
                    .notEq(nullLiteral)
                    .conditional(booleanLiteral(false), throw_(expr('Object'))),
              ),
        ),
        checkNotPromoted(x),
        checkNotPromoted(y),
        // Simply reading the variable shouldn't promote anything.
        z,
        checkNotPromoted(x),
        checkNotPromoted(y),
        // But reading it in an "if" condition should promote.
        if_(
          z,
          [checkPromoted(x, 'int'), checkNotPromoted(y)],
          [checkNotPromoted(x), checkPromoted(y, 'int')],
        ),
      ]);
    });

    test('variableRead() restores promotions from previous initialization', () {
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        // Create a variable that promotes x if its value is true, and y if its
        // value is false.
        declare(
          z,
          initializer: x
              .notEq(nullLiteral)
              .conditional(
                booleanLiteral(true),
                y
                    .notEq(nullLiteral)
                    .conditional(booleanLiteral(false), throw_(expr('Object'))),
              ),
        ),
        checkNotPromoted(x),
        checkNotPromoted(y),
        // Simply reading the variable shouldn't promote anything.
        z,
        checkNotPromoted(x),
        checkNotPromoted(y),
        // But reading it in an "if" condition should promote.
        if_(
          z,
          [checkPromoted(x, 'int'), checkNotPromoted(y)],
          [checkNotPromoted(x), checkPromoted(y, 'int')],
        ),
      ]);
    });

    test('variableRead() rebases old promotions', () {
      var w = Var('w');
      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(w, type: 'int?', initializer: expr('int?')),
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'bool', initializer: expr('bool')),
        // Create a variable that promotes x if its value is true, and y if its
        // value is false.
        z.write(
          x
              .notEq(nullLiteral)
              .conditional(
                booleanLiteral(true),
                y
                    .notEq(nullLiteral)
                    .conditional(booleanLiteral(false), throw_(expr('Object'))),
              ),
        ),
        checkNotPromoted(w),
        checkNotPromoted(x),
        checkNotPromoted(y),
        w.nonNullAssert,
        checkPromoted(w, 'int'),
        // Reading the value of z in an "if" condition should promote x or y,
        // and keep the promotion of w.
        if_(
          z,
          [
            checkPromoted(w, 'int'),
            checkPromoted(x, 'int'),
            checkNotPromoted(y),
          ],
          [
            checkPromoted(w, 'int'),
            checkNotPromoted(x),
            checkPromoted(y, 'int'),
          ],
        ),
      ]);
    });

    test(
      "variableRead() doesn't restore the notion of whether a value is null",
      () {
        // Note: we have the available infrastructure to do this if we want, but
        // we think it will give an inconsistent feel because comparisons like
        // `if (i == null)` *don't* promote.

        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          declare(y, type: 'int?', initializer: expr('int?')),
          y.write(nullLiteral),
          checkNotPromoted(x),
          checkNotPromoted(y),
          if_(
            x.eq(y),
            [checkNotPromoted(x), checkNotPromoted(y)],
            [
              // Even though x != y and y is known to contain the value `null`,
              // we don't promote x.
              checkNotPromoted(x),
              checkNotPromoted(y),
            ],
          ),
        ]);
      },
    );

    test('whileStatement_conditionBegin() un-promotes', () {
      var x = Var('x');
      late ValueVersion versionBeforeLoop;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        getVersions((nodes) => versionBeforeLoop = nodes[x]!),
        while_(
          second(
            listLiteral(elementType: 'dynamic', [
              checkNotPromoted(x),
              getVersions(
                (nodes) => expect(nodes[x], isNot(versionBeforeLoop)),
              ),
            ]),
            expr('bool'),
          ),
          [x.write(expr('Null'))],
        ),
      ]);
    });

    test(
      'whileStatement_conditionBegin() handles write captures in the loop',
      () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          x.as_('int'),
          checkPromoted(x, 'int'),
          while_(
            second(
              listLiteral(elementType: 'dynamic', [
                x.as_('int'),
                checkNotPromoted(x),
                localFunction([x.write(expr('int?'))]),
              ]),
              expr('bool'),
            ),
            [],
          ),
        ]);
      },
    );

    test(
      'whileStatement_conditionBegin() marks final vars assigned in the loop '
      'as not definitely unassigned',
      () {
        // final int? x;
        // while (<bool>) {
        //   x is not definitely unassigned
        //   x = <int>;
        // }
        var x = Var('x', isFinal: true);
        h.run([
          declare(x, type: 'int?'),
          checkUnassigned(x, true),
          while_(expr('bool'), [
            checkUnassigned(x, false),
            x.write(expr('int')),
          ]),
        ]);
      },
    );

    test(
      'whileStatement_conditionBegin() marks final vars assigned in the loop '
      'as not definitely unassigned with inference-update-4 disabled',
      () {
        // See test for "whileStatement_conditionBegin() marks final vars
        // assigned in the loop as not definitely unassigned" for enabled
        // behavior.
        var x = Var('x', isFinal: true);
        h.disableInferenceUpdate4();
        h.run([
          declare(x, type: 'int?'),
          checkUnassigned(x, true),
          while_(expr('bool'), [
            checkUnassigned(x, false),
            x.write(expr('int')),
          ]),
        ]);
      },
    );

    test('whileStatement_conditionBegin() preserves promotions of potentially '
        'assigned late final vars', () {
      // late final int? x;
      // if (<bool>) x = <int>;
      // if (x != null) {
      //   while (<bool>) {
      //     x is promoted to int (because the read of `x` succeeded, `x`
      //     has been assigned, so the assignment below will throw)
      //     x = <int?>;
      //   }
      // }
      var x = Var('x', isFinal: true);
      h.run([
        declare(x, isLate: true, type: 'int?'),
        if_(expr('bool'), [x.write(expr('int'))]),
        if_(x.notEq(nullLiteral), [
          while_(expr('bool'), [
            checkPromoted(x, 'int'),
            x.write(expr('int?')),
          ]),
        ]),
      ]);
    });

    test('whileStatement_conditionBegin() cancels promotions of potentially '
        'assigned late final vars with inference-update-4 disabled', () {
      // See test for "whileStatement_conditionBegin() preserves promotions of
      // potentially assigned late final vars" for enabled behavior.
      var x = Var('x', isFinal: true);
      h.disableInferenceUpdate4();
      h.run([
        declare(x, isLate: true, type: 'int?'),
        if_(expr('bool'), [x.write(expr('int'))]),
        if_(x.notEq(nullLiteral), [
          checkPromoted(x, 'int'),
          while_(expr('bool'), [checkNotPromoted(x), x.write(expr('int?'))]),
        ]),
      ]);
    });

    test('whileStatement_bodyBegin() promotes', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        while_(x.notEq(nullLiteral), [checkPromoted(x, 'int')]),
      ]);
    });

    test('whileStatement_end() joins break and condition-false states', () {
      // To test that the states are properly joined, we have three variables:
      // x, y, and z.  We promote x and y in the break path, and x and z in the
      // condition-false path.  After the loop, only x should be promoted.

      var x = Var('x');
      var y = Var('y');
      var z = Var('z');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        declare(z, type: 'int?', initializer: expr('int?')),
        while_(x.eq(nullLiteral).or(z.eq(nullLiteral)), [
          if_(expr('bool'), [x.as_('int'), y.as_('int'), break_()]),
        ]),
        checkPromoted(x, 'int'),
        checkNotPromoted(y),
        checkNotPromoted(z),
      ]);
    });

    test('whileStatement_end() with break updates value versions of modified '
        'vars', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion xVersionInsideLoop;
      late ValueVersion yVersionInsideLoop;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        while_(expr('bool'), [
          x.write(expr('int?')),
          if_(expr('bool'), [break_()]),
          getVersions((nodes) {
            xVersionInsideLoop = nodes[x]!;
            yVersionInsideLoop = nodes[y]!;
          }),
        ]),
        getVersions((nodes) {
          // x's value version should have been changed because of the join at
          // the end of the loop. y's should not, since it retains the value it
          // had prior to the loop.
          expect(nodes[x], isNot(xVersionInsideLoop));
          expect(nodes[y], same(yVersionInsideLoop));
        }),
      ]);
    });

    test('whileStatement_end() with break updates value versions of modified '
        'vars when types were tested', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion xVersionInsideLoop;
      late ValueVersion yVersionInsideLoop;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        while_(expr('bool'), [
          x.write(expr('int?')),
          if_(expr('bool'), [break_()]),
          if_(x.is_('int'), []),
          getVersions((nodes) {
            xVersionInsideLoop = nodes[x]!;
            yVersionInsideLoop = nodes[y]!;
          }),
        ]),
        getVersions((nodes) {
          // x's value version should have been changed because of the join at
          // the end of the loop. y's should not, since it retains the value it
          // had prior to the loop.
          expect(nodes[x], isNot(xVersionInsideLoop));
          expect(nodes[y], same(yVersionInsideLoop));
        }),
      ]);
    });

    test('write() de-promotes and updates value version of a promoted '
        'variable', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion versionBeforeWrite;
      late ExpressionInfo writtenValueInfo;
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        declare(y, type: 'int?', initializer: expr('int?')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        getVersions((nodes) => versionBeforeWrite = nodes[x]!),
        x.write(
          y.eq(nullLiteral).getExpressionInfo((info) {
            expect(info, isNotNull);
            writtenValueInfo = info!;
          }),
        ),
        checkNotPromoted(x),
        getVersions((nodes) {
          expect(nodes[x], isNot(versionBeforeWrite));
          expect(nodes[x]!.conditionVariableState, same(writtenValueInfo));
        }),
      ]);
    });

    test('write() updates value version', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion versionBeforeWrite;
      late ExpressionInfo writtenValueInfo;
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        declare(y, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) => versionBeforeWrite = nodes[x]!),
        x.write(
          y.eq(nullLiteral).getExpressionInfo((info) {
            expect(info, isNotNull);
            writtenValueInfo = info!;
          }),
        ),
        getVersions((nodes) {
          expect(nodes[x], isNot(versionBeforeWrite));
          expect(nodes[x]!.conditionVariableState, same(writtenValueInfo));
        }),
      ]);
    });

    test('write() does not copy value versions from one variable to '
        'another', () {
      // We could do so, and it would enable us to promote in slightly more
      // situations, e.g.:
      //   bool b = x != null;
      //   if (b) { /* x promoted here */ }
      //   var tmp = x;
      //   x = ...;
      //   if (b) { /* x not promoted here */ }
      //   x = tmp;
      //   if (b) { /* x promoted again */ }
      // But there are a lot of corner cases to test and it's not clear how much
      // the benefit will be, so for now we're not doing it.

      var x = Var('x');
      var y = Var('y');
      late ValueVersion xVersionBeforeWrite;
      late ValueVersion yVersion;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        getVersions((nodes) {
          xVersionBeforeWrite = nodes[x]!;
          yVersion = nodes[y]!;
        }),
        x.write(y),
        getVersions((nodes) {
          expect(nodes[x], isNot(xVersionBeforeWrite));
          expect(nodes[x], isNot(yVersion));
        }),
      ]);
    });

    test('write() does not store expressionInfo for trivial expressions', () {
      var x = Var('x');
      var y = Var('y');
      late ValueVersion versionBeforeWrite;
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        declare(y, type: 'int?', initializer: expr('int?')),
        localFunction([y.write(expr('int?'))]),
        getVersions((nodes) => versionBeforeWrite = nodes[x]!),
        // `y == null` is a trivial expression because y has been write
        // captured.
        x.write(
          y
              .eq(nullLiteral)
              .getExpressionInfo((info) => expect(info, isNotNull)),
        ),
        getVersions((nodes) {
          expect(nodes[x], isNot(versionBeforeWrite));
          expect(nodes[x]!.conditionVariableState, isNull);
        }),
      ]);
    });

    test('Infinite loop does not implicitly assign variables', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int'),
        while_(booleanLiteral(true), [x.write(expr('Null'))]),
        checkAssigned(x, false),
      ]);
    });

    test('If(false) does not discard promotions', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        x.as_('int'),
        checkPromoted(x, 'int'),
        if_(booleanLiteral(false), [checkPromoted(x, 'int')]),
      ]);
    });

    test('Promotions do not occur when a variable is write-captured', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        localFunction([x.write(expr('Object'))]),
        getVersions((nodes) => expect(nodes[x], isNull)),
        x.as_('int'),
        checkNotPromoted(x),
        getVersions((nodes) => expect(nodes[x], isNull)),
      ]);
    });

    test('Promotion cancellation of write-captured vars survives join', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        if_(
          expr('bool'),
          [
            localFunction([x.write(expr('Object'))]),
          ],
          [
            // Promotion should work here because the write capture is in the
            // other branch.
            x.as_('int'), checkPromoted(x, 'int'),
          ],
        ),
        // But the promotion should be cancelled now, after the join.
        checkNotPromoted(x),
        // And further attempts to promote should fail due to the write capture.
        x.as_('int'), checkNotPromoted(x),
      ]);
    });

    test('issue 47991', () {
      var b = Var('b');
      var i = Var('i');
      h.run([
        localFunction([
          declare(b, type: 'bool', initializer: expr('bool').or(expr('bool'))),
          declare(i, isFinal: true, type: 'int'),
          if_(
            b,
            [checkUnassigned(i, true), i.write(expr('int'))],
            [checkUnassigned(i, true), i.write(expr('int'))],
          ),
        ]),
      ]);
    });
  });

  group('Reachability', () {
    test('initial state', () {
      expect(Reachability.initial.parent, isNull);
      expect(Reachability.initial.locallyReachable, true);
      expect(Reachability.initial.overallReachable, true);
    });

    test('split', () {
      var reachableSplit = Reachability.initial.split();
      expect(reachableSplit.parent, same(Reachability.initial));
      expect(reachableSplit.overallReachable, true);
      expect(reachableSplit.locallyReachable, true);
      var unreachable = reachableSplit.setUnreachable();
      var unreachableSplit = unreachable.split();
      expect(unreachableSplit.parent, same(unreachable));
      expect(unreachableSplit.overallReachable, false);
      expect(unreachableSplit.locallyReachable, true);
    });

    test('unsplit', () {
      var base = Reachability.initial.split();
      var reachableSplit = base.split();
      var reachableSplitUnsplit = reachableSplit.unsplit();
      expect(reachableSplitUnsplit.parent, same(base.parent));
      expect(reachableSplitUnsplit.overallReachable, true);
      expect(reachableSplitUnsplit.locallyReachable, true);
      var reachableSplitUnreachable = reachableSplit.setUnreachable();
      var reachableSplitUnreachableUnsplit = reachableSplitUnreachable
          .unsplit();
      expect(reachableSplitUnreachableUnsplit.parent, same(base.parent));
      expect(reachableSplitUnreachableUnsplit.overallReachable, false);
      expect(reachableSplitUnreachableUnsplit.locallyReachable, false);
      var unreachable = base.setUnreachable();
      var unreachableSplit = unreachable.split();
      var unreachableSplitUnsplit = unreachableSplit.unsplit();
      expect(unreachableSplitUnsplit, same(unreachable));
      var unreachableSplitUnreachable = unreachableSplit.setUnreachable();
      var unreachableSplitUnreachableUnsplit = unreachableSplitUnreachable
          .unsplit();
      expect(unreachableSplitUnreachableUnsplit, same(unreachable));
    });

    test('setUnreachable', () {
      var reachable = Reachability.initial.split();
      var unreachable = reachable.setUnreachable();
      expect(unreachable.parent, same(reachable.parent));
      expect(unreachable.locallyReachable, false);
      expect(unreachable.overallReachable, false);
      expect(unreachable.setUnreachable(), same(unreachable));
      var provisionallyReachable = unreachable.split();
      var provisionallyUnreachable = provisionallyReachable.setUnreachable();
      expect(
        provisionallyUnreachable.parent,
        same(provisionallyReachable.parent),
      );
      expect(provisionallyUnreachable.locallyReachable, false);
      expect(provisionallyUnreachable.overallReachable, false);
      expect(
        provisionallyUnreachable.setUnreachable(),
        same(provisionallyUnreachable),
      );
    });

    test('rebaseForward', () {
      var previous = Reachability.initial;
      var reachable = previous.split();
      var reachable2 = previous.split();
      var unreachable = reachable.setUnreachable();
      var unreachablePrevious = previous.setUnreachable();
      var reachable3 = unreachablePrevious.split();
      expect(reachable.rebaseForward(reachable), same(reachable));
      expect(reachable.rebaseForward(reachable2), same(reachable2));
      expect(reachable.rebaseForward(unreachable), same(unreachable));
      expect(unreachable.rebaseForward(reachable).parent, same(previous));
      expect(unreachable.rebaseForward(reachable).locallyReachable, false);
      expect(unreachable.rebaseForward(unreachable), same(unreachable));
      expect(
        reachable.rebaseForward(unreachablePrevious),
        same(unreachablePrevious),
      );
      expect(
        unreachablePrevious.rebaseForward(reachable).parent,
        same(previous),
      );
      expect(
        unreachablePrevious.rebaseForward(reachable).locallyReachable,
        false,
      );
      expect(reachable.rebaseForward(reachable3), same(reachable3));
      expect(reachable3.rebaseForward(reachable).parent, same(previous));
      expect(reachable3.rebaseForward(reachable).locallyReachable, false);
    });

    test('commonAncestor', () {
      var parent1 = Reachability.initial;
      var parent2 = parent1.setUnreachable();
      var child1 = parent1.split();
      var child2 = parent1.split();
      var child3 = child1.split();
      var child4 = child2.split();
      expect(Reachability.commonAncestor(null, null), null);
      expect(Reachability.commonAncestor(null, parent1), null);
      expect(Reachability.commonAncestor(parent1, null), null);
      expect(Reachability.commonAncestor(null, child1), null);
      expect(Reachability.commonAncestor(child1, null), null);
      expect(Reachability.commonAncestor(null, child3), null);
      expect(Reachability.commonAncestor(child3, null), null);
      expect(Reachability.commonAncestor(parent1, parent1), same(parent1));
      expect(Reachability.commonAncestor(parent1, parent2), null);
      expect(Reachability.commonAncestor(parent2, child1), null);
      expect(Reachability.commonAncestor(child1, parent2), null);
      expect(Reachability.commonAncestor(parent2, child3), null);
      expect(Reachability.commonAncestor(child3, parent2), null);
      expect(Reachability.commonAncestor(parent1, child1), same(parent1));
      expect(Reachability.commonAncestor(child1, parent1), same(parent1));
      expect(Reachability.commonAncestor(parent1, child3), same(parent1));
      expect(Reachability.commonAncestor(child3, parent1), same(parent1));
      expect(Reachability.commonAncestor(child1, child1), same(child1));
      expect(Reachability.commonAncestor(child1, child2), same(parent1));
      expect(Reachability.commonAncestor(child1, child3), same(child1));
      expect(Reachability.commonAncestor(child3, child1), same(child1));
      expect(Reachability.commonAncestor(child1, child4), same(parent1));
      expect(Reachability.commonAncestor(child4, child1), same(parent1));
      expect(Reachability.commonAncestor(child3, child3), same(child3));
      expect(Reachability.commonAncestor(child3, child4), same(parent1));
    });
  });

  group('State', () {
    late Var intVar;
    late Var intQVar;
    late Var objectQVar;
    late Var nullVar;

    setUp(() {
      intVar = Var('x')..type = Type('int');
      intQVar = Var('x')..type = Type('int?');
      objectQVar = Var('x')..type = Type('Object?');
      nullVar = Var('x')..type = Type('Null');
    });

    group('setUnreachable', () {
      var unreachable = FlowModel(Reachability.initial.setUnreachable());
      var reachable = FlowModel(Reachability.initial);
      test('unchanged', () {
        expect(unreachable.setUnreachable(), same(unreachable));
      });

      test('changed', () {
        void _check(FlowModel initial) {
          var s = initial.setUnreachable();
          expect(s, isNot(same(initial)));
          expect(s.reachable.overallReachable, false);
          expect(s.promotionInfo, same(initial.promotionInfo));
        }

        _check(reachable);
      });
    });

    test('split', () {
      var s1 = FlowModel(Reachability.initial);
      var s2 = s1.split();
      expect(s2.reachable.parent, same(s1.reachable));
    });

    test('unsplit', () {
      var s1 = FlowModel(Reachability.initial.split());
      var s2 = s1.unsplit();
      expect(s2.reachable, same(Reachability.initial));
    });

    group('unsplitTo', () {
      test('no change', () {
        var s1 = FlowModel(Reachability.initial.split());
        var result = s1.unsplitTo(s1.reachable.parent!);
        expect(result, same(s1));
      });

      test('unsplit once, reachable', () {
        var s1 = FlowModel(Reachability.initial.split());
        var s2 = s1.split();
        var result = s2.unsplitTo(s1.reachable.parent!);
        expect(result.reachable, same(s1.reachable));
      });

      test('unsplit once, unreachable', () {
        var s1 = FlowModel(Reachability.initial.split());
        var s2 = s1.split().setUnreachable();
        var result = s2.unsplitTo(s1.reachable.parent!);
        expect(result.reachable.locallyReachable, false);
        expect(result.reachable.parent, same(s1.reachable.parent));
      });

      test('unsplit twice, reachable', () {
        var s1 = FlowModel(Reachability.initial.split());
        var s2 = s1.split();
        var s3 = s2.split();
        var result = s3.unsplitTo(s1.reachable.parent!);
        expect(result.reachable, same(s1.reachable));
      });

      test('unsplit twice, top unreachable', () {
        var s1 = FlowModel(Reachability.initial.split());
        var s2 = s1.split();
        var s3 = s2.split().setUnreachable();
        var result = s3.unsplitTo(s1.reachable.parent!);
        expect(result.reachable.locallyReachable, false);
        expect(result.reachable.parent, same(s1.reachable.parent));
      });

      test('unsplit twice, previous unreachable', () {
        var s1 = FlowModel(Reachability.initial.split());
        var s2 = s1.split().setUnreachable();
        var s3 = s2.split();
        var result = s3.unsplitTo(s1.reachable.parent!);
        expect(result.reachable.locallyReachable, false);
        expect(result.reachable.parent, same(s1.reachable.parent));
      });
    });

    group('tryPromoteForTypeCheck', () {
      test('unpromoted -> unchanged (same)', () {
        var s1 = FlowModel(Reachability.initial);
        var s2 = s1._tryPromoteForTypeCheck(h, intVar, 'int').ifTrue;
        expect(s2, same(s1));
      });

      test('unpromoted -> unchanged (supertype)', () {
        var s1 = FlowModel(Reachability.initial);
        var s2 = s1._tryPromoteForTypeCheck(h, intVar, 'Object').ifTrue;
        expect(s2, same(s1));
      });

      test('unpromoted -> unchanged (unrelated)', () {
        var s1 = FlowModel(Reachability.initial);
        var s2 = s1._tryPromoteForTypeCheck(h, intVar, 'String').ifTrue;
        expect(s2, same(s1));
      });

      test('unpromoted -> subtype', () {
        var s1 = FlowModel(Reachability.initial);
        var s2 = s1._tryPromoteForTypeCheck(h, intQVar, 'int').ifTrue;
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(intQVar): _matchVariableModel(
            chain: ['int'],
            ofInterest: ['int'],
          ),
        });
      });

      test('promoted -> unchanged (same)', () {
        var s1 = FlowModel(Reachability.initial)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue;
        var s2 = s1._tryPromoteForTypeCheck(h, objectQVar, 'int').ifTrue;
        expect(s2, same(s1));
      });

      test('promoted -> unchanged (supertype)', () {
        var s1 = FlowModel(Reachability.initial)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue;
        var s2 = s1._tryPromoteForTypeCheck(h, objectQVar, 'Object').ifTrue;
        expect(s2, same(s1));
      });

      test('promoted -> unchanged (unrelated)', () {
        var s1 = FlowModel(Reachability.initial)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue;
        var s2 = s1._tryPromoteForTypeCheck(h, objectQVar, 'String').ifTrue;
        expect(s2, same(s1));
      });

      test('promoted -> subtype', () {
        var s1 = FlowModel(Reachability.initial)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int?')
            .ifTrue;
        var s2 = s1._tryPromoteForTypeCheck(h, objectQVar, 'int').ifTrue;
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['int?', 'int'],
            ofInterest: ['int?', 'int'],
          ),
        });
      });
    });

    group('write', () {
      late Var objectQVar;

      setUp(() {
        objectQVar = Var('x')..type = Type('Object?');
      });

      test('without declaration', () {
        // This should not happen in valid code, but test that we don't crash.

        var s = FlowModel(Reachability.initial)._write(
          h,
          null,
          objectQVar,
          SharedTypeView(Type('Object?')),
          new ValueVersion(),
        );
        expect(
          s.promotionInfo?.get(
            h,
            h.promotionKeyStore.keyForVariable(objectQVar),
          ),
          isNull,
        );
      });

      test('unchanged', () {
        var s1 = FlowModel(Reachability.initial)._declare(h, objectQVar, true);
        var s2 = s1._write(
          h,
          null,
          objectQVar,
          SharedTypeView(Type('Object?')),
          new ValueVersion(),
        );
        expect(s2, isNot(same(s1)));
        expect(s2.reachable, same(s1.reachable));
        expect(
          s2._infoFor(h, objectQVar),
          _matchVariableModel(
            chain: isEmpty,
            ofInterest: isEmpty,
            assigned: true,
            unassigned: false,
          ),
        );
      });

      test('marks as assigned', () {
        var s1 = FlowModel(Reachability.initial)._declare(h, objectQVar, false);
        var s2 = s1._write(
          h,
          null,
          objectQVar,
          SharedTypeView(Type('int?')),
          new ValueVersion(),
        );
        expect(s2.reachable.overallReachable, true);
        expect(
          s2._infoFor(h, objectQVar),
          _matchVariableModel(
            chain: isEmpty,
            ofInterest: isEmpty,
            assigned: true,
            unassigned: false,
          ),
        );
      });

      test('un-promotes fully', () {
        var s1 = FlowModel(Reachability.initial)
            ._declare(h, objectQVar, true)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue;
        expect(
          s1.promotionInfo.unwrap(h),
          contains(h.promotionKeyStore.keyForVariable(objectQVar)),
        );
        var s2 = s1._write(
          h,
          _MockNonPromotionReason(),
          objectQVar,
          SharedTypeView(Type('int?')),
          new ValueVersion(),
        );
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: isEmpty,
            ofInterest: [Type('int')],
            assigned: true,
            unassigned: false,
          ),
        });
      });

      test('un-promotes partially, when no exact match', () {
        var s1 = FlowModel(Reachability.initial)
            ._declare(h, objectQVar, true)
            ._tryPromoteForTypeCheck(h, objectQVar, 'num?')
            .ifTrue
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue;
        expect(s1.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'int'],
            ofInterest: ['num?', 'int'],
            assigned: true,
            unassigned: false,
          ),
        });
        var s2 = s1._write(
          h,
          _MockNonPromotionReason(),
          objectQVar,
          SharedTypeView(Type('num')),
          new ValueVersion(),
        );
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'num'],
            ofInterest: ['num?', 'int'],
            assigned: true,
            unassigned: false,
          ),
        });
      });

      test('un-promotes partially, when exact match', () {
        var s1 = FlowModel(Reachability.initial)
            ._declare(h, objectQVar, true)
            ._tryPromoteForTypeCheck(h, objectQVar, 'num?')
            .ifTrue
            ._tryPromoteForTypeCheck(h, objectQVar, 'num')
            .ifTrue
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue;
        expect(s1.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'num', 'int'],
            ofInterest: ['num?', 'num', 'int'],
            assigned: true,
            unassigned: false,
          ),
        });
        var s2 = s1._write(
          h,
          _MockNonPromotionReason(),
          objectQVar,
          SharedTypeView(Type('num')),
          new ValueVersion(),
        );
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'num'],
            ofInterest: ['num?', 'num', 'int'],
            assigned: true,
            unassigned: false,
          ),
        });
      });

      test('leaves promoted, when exact match', () {
        var s1 = FlowModel(Reachability.initial)
            ._declare(h, objectQVar, true)
            ._tryPromoteForTypeCheck(h, objectQVar, 'num?')
            .ifTrue
            ._tryPromoteForTypeCheck(h, objectQVar, 'num')
            .ifTrue;
        expect(s1.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'num'],
            ofInterest: ['num?', 'num'],
            assigned: true,
            unassigned: false,
          ),
        });
        var s2 = s1._write(
          h,
          null,
          objectQVar,
          SharedTypeView(Type('num')),
          new ValueVersion(),
        );
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo, isNot(same(s1.promotionInfo)));
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'num'],
            ofInterest: ['num?', 'num'],
            assigned: true,
            unassigned: false,
          ),
        });
      });

      test('leaves promoted, when writing a subtype', () {
        var s1 = FlowModel(Reachability.initial)
            ._declare(h, objectQVar, true)
            ._tryPromoteForTypeCheck(h, objectQVar, 'num?')
            .ifTrue
            ._tryPromoteForTypeCheck(h, objectQVar, 'num')
            .ifTrue;
        expect(s1.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'num'],
            ofInterest: ['num?', 'num'],
            assigned: true,
            unassigned: false,
          ),
        });
        var s2 = s1._write(
          h,
          null,
          objectQVar,
          SharedTypeView(Type('int')),
          new ValueVersion(),
        );
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo, isNot(same(s1.promotionInfo)));
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'num'],
            ofInterest: ['num?', 'num'],
            assigned: true,
            unassigned: false,
          ),
        });
      });

      group('Promotes to NonNull of a type of interest', () {
        test('when declared type', () {
          var x = Var('x')..type = Type('int?');

          var s1 = FlowModel(Reachability.initial)._declare(h, x, true);
          expect(s1.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
              chain: isEmpty,
            ),
          });

          var s2 = s1._write(
            h,
            null,
            x,
            SharedTypeView(Type('int')),
            new ValueVersion(),
          );
          expect(s2.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
              chain: ['int'],
            ),
          });
        });

        test('when declared type, if write-captured', () {
          var x = Var('x')..type = Type('int?');

          var s1 = FlowModel(Reachability.initial)._declare(h, x, true);
          expect(s1.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
              chain: isEmpty,
            ),
          });

          var s2 = s1._conservativeJoin(h, [], [x]);
          expect(s2.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
              chain: isEmpty,
              writeCaptured: true,
            ),
          });

          // 'x' is write-captured, so not promoted
          var s3 = s2._write(
            h,
            null,
            x,
            SharedTypeView(Type('int')),
            new ValueVersion(),
          );
          expect(s3.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
              chain: isEmpty,
              writeCaptured: true,
            ),
          });
        });

        test('when promoted', () {
          var s1 = FlowModel(Reachability.initial)
              ._declare(h, objectQVar, true)
              ._tryPromoteForTypeCheck(h, objectQVar, 'int?')
              .ifTrue;
          expect(s1.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
              chain: ['int?'],
              ofInterest: ['int?'],
            ),
          });
          var s2 = s1._write(
            h,
            null,
            objectQVar,
            SharedTypeView(Type('int')),
            new ValueVersion(),
          );
          expect(s2.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
              chain: ['int?', 'int'],
              ofInterest: ['int?'],
            ),
          });
        });

        test('when not promoted', () {
          var s1 = FlowModel(Reachability.initial)
              ._declare(h, objectQVar, true)
              ._tryPromoteForTypeCheck(h, objectQVar, 'int?')
              .ifFalse;
          expect(s1.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
              chain: ['Object'],
              ofInterest: ['int?'],
            ),
          });
          var s2 = s1._write(
            h,
            null,
            objectQVar,
            SharedTypeView(Type('int')),
            new ValueVersion(),
          );
          expect(s2.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
              chain: ['Object', 'int'],
              ofInterest: ['int?'],
            ),
          });
        });
      });

      test('Promotes to type of interest when not previously promoted', () {
        var s1 = FlowModel(Reachability.initial)
            ._declare(h, objectQVar, true)
            ._tryPromoteForTypeCheck(h, objectQVar, 'num?')
            .ifFalse;
        expect(s1.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['Object'],
            ofInterest: ['num?'],
          ),
        });
        var s2 = s1._write(
          h,
          _MockNonPromotionReason(),
          objectQVar,
          SharedTypeView(Type('num?')),
          new ValueVersion(),
        );
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?'],
            ofInterest: ['num?'],
          ),
        });
      });

      test('Promotes to type of interest when previously promoted', () {
        var s1 = FlowModel(Reachability.initial)
            ._declare(h, objectQVar, true)
            ._tryPromoteForTypeCheck(h, objectQVar, 'num?')
            .ifTrue
            ._tryPromoteForTypeCheck(h, objectQVar, 'int?')
            .ifFalse;
        expect(s1.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'num'],
            ofInterest: ['num?', 'int?'],
          ),
        });
        var s2 = s1._write(
          h,
          _MockNonPromotionReason(),
          objectQVar,
          SharedTypeView(Type('int?')),
          new ValueVersion(),
        );
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['num?', 'int?'],
            ofInterest: ['num?', 'int?'],
          ),
        });
      });

      group('Multiple candidate types of interest', () {
        group('; choose most specific', () {
          setUp(() {
            // class A {}
            // class B extends A {}
            // class C extends B {}
            h.addSuperInterfaces(
              'C',
              (_) => [Type('B'), Type('A'), Type('Object')],
            );
            h.addSuperInterfaces('B', (_) => [Type('A'), Type('Object')]);
            h.addSuperInterfaces('A', (_) => [Type('Object')]);
          });

          test('; first', () {
            var x = Var('x')..type = Type('Object?');

            var s1 = FlowModel(Reachability.initial)
                ._declare(h, x, true)
                ._tryPromoteForTypeCheck(h, x, 'B?')
                .ifFalse
                ._tryPromoteForTypeCheck(h, x, 'A?')
                .ifFalse;
            expect(s1.promotionInfo.unwrap(h), {
              h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
                chain: ['Object'],
                ofInterest: ['A?', 'B?'],
              ),
            });

            var s2 = s1._write(
              h,
              null,
              x,
              SharedTypeView(Type('C')),
              new ValueVersion(),
            );
            expect(s2.promotionInfo.unwrap(h), {
              h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
                chain: ['Object', 'B'],
                ofInterest: ['A?', 'B?'],
              ),
            });
          });

          test('; second', () {
            var x = Var('x')..type = Type('Object?');

            var s1 = FlowModel(Reachability.initial)
                ._declare(h, x, true)
                ._tryPromoteForTypeCheck(h, x, 'A?')
                .ifFalse
                ._tryPromoteForTypeCheck(h, x, 'B?')
                .ifFalse;
            expect(s1.promotionInfo.unwrap(h), {
              h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
                chain: ['Object'],
                ofInterest: ['A?', 'B?'],
              ),
            });

            var s2 = s1._write(
              h,
              null,
              x,
              SharedTypeView(Type('C')),
              new ValueVersion(),
            );
            expect(s2.promotionInfo.unwrap(h), {
              h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
                chain: ['Object', 'B'],
                ofInterest: ['A?', 'B?'],
              ),
            });
          });

          test('; nullable and non-nullable', () {
            var x = Var('x')..type = Type('Object?');

            var s1 = FlowModel(Reachability.initial)
                ._declare(h, x, true)
                ._tryPromoteForTypeCheck(h, x, 'A')
                .ifFalse
                ._tryPromoteForTypeCheck(h, x, 'A?')
                .ifFalse;
            expect(s1.promotionInfo.unwrap(h), {
              h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
                chain: ['Object'],
                ofInterest: ['A', 'A?'],
              ),
            });

            var s2 = s1._write(
              h,
              null,
              x,
              SharedTypeView(Type('B')),
              new ValueVersion(),
            );
            expect(s2.promotionInfo.unwrap(h), {
              h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
                chain: ['Object', 'A'],
                ofInterest: ['A', 'A?'],
              ),
            });
          });
        });

        group('; ambiguous', () {
          test('; no promotion', () {
            var s1 = FlowModel(Reachability.initial)
                ._declare(h, objectQVar, true)
                ._tryPromoteForTypeCheck(h, objectQVar, 'List<Object?>')
                .ifFalse
                ._tryPromoteForTypeCheck(h, objectQVar, 'List<dynamic>')
                .ifFalse;
            expect(s1.promotionInfo.unwrap(h), {
              h.promotionKeyStore.keyForVariable(
                objectQVar,
              ): _matchVariableModel(
                ofInterest: ['List<Object?>', 'List<dynamic>'],
              ),
            });
            var s2 = s1._write(
              h,
              null,
              objectQVar,
              SharedTypeView(Type('List<int>')),
              new ValueVersion(),
            );
            // It's ambiguous whether to promote to List<Object?> or
            // List<dynamic>, so we don't promote.
            expect(s2, isNot(same(s1)));
            expect(s2.promotionInfo.unwrap(h), {
              h.promotionKeyStore.keyForVariable(
                objectQVar,
              ): _matchVariableModel(
                ofInterest: ['List<Object?>', 'List<dynamic>'],
              ),
            });
          });
        });

        test('exact match', () {
          var s1 = FlowModel(Reachability.initial)
              ._declare(h, objectQVar, true)
              ._tryPromoteForTypeCheck(h, objectQVar, 'List<Object?>')
              .ifFalse
              ._tryPromoteForTypeCheck(h, objectQVar, 'List<dynamic>')
              .ifFalse;
          expect(s1.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
              ofInterest: ['List<Object?>', 'List<dynamic>'],
            ),
          });
          var s2 = s1._write(
            h,
            _MockNonPromotionReason(),
            objectQVar,
            SharedTypeView(Type('List<Object?>')),
            new ValueVersion(),
          );
          // It's ambiguous whether to promote to List<Object?> or
          // List<dynamic>, but since the written type is exactly List<Object?>,
          // we use that.
          expect(s2.promotionInfo.unwrap(h), {
            h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
              chain: ['List<Object?>'],
              ofInterest: ['List<Object?>', 'List<dynamic>'],
            ),
          });
        });
      });
    });

    group('demotion, to NonNull', () {
      test('when promoted via test', () {
        var x = Var('x')..type = Type('Object?');

        var s1 = FlowModel(Reachability.initial)
            ._declare(h, x, true)
            ._tryPromoteForTypeCheck(h, x, 'num?')
            .ifTrue
            ._tryPromoteForTypeCheck(h, x, 'int?')
            .ifTrue;
        expect(s1.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
            chain: ['num?', 'int?'],
            ofInterest: ['num?', 'int?'],
          ),
        });

        var s2 = s1._write(
          h,
          _MockNonPromotionReason(),
          x,
          SharedTypeView(Type('double')),
          new ValueVersion(),
        );
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(x): _matchVariableModel(
            chain: ['num?', 'num'],
            ofInterest: ['num?', 'int?'],
          ),
        });
      });
    });

    group('declare', () {
      late Var objectQVar;

      setUp(() {
        objectQVar = Var('x')..type = Type('Object?');
      });

      test('initialized', () {
        var s = FlowModel(Reachability.initial)._declare(h, objectQVar, true);
        expect(s.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            assigned: true,
            unassigned: false,
          ),
        });
      });

      test('not initialized', () {
        var s = FlowModel(Reachability.initial)._declare(h, objectQVar, false);
        expect(s.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            assigned: false,
            unassigned: true,
          ),
        });
      });
    });

    group('markNonNullable', () {
      test('unpromoted -> unchanged', () {
        var s1 = FlowModel(Reachability.initial);
        var s2 = s1._tryMarkNonNullable(h, intVar).ifTrue;
        expect(s2, same(s1));
      });

      test('unpromoted -> promoted', () {
        var s1 = FlowModel(Reachability.initial);
        var s2 = s1._tryMarkNonNullable(h, intQVar).ifTrue;
        expect(s2.reachable.overallReachable, true);
        expect(
          s2._infoFor(h, intQVar),
          _matchVariableModel(chain: ['int'], ofInterest: []),
        );
      });

      test('promoted -> unchanged', () {
        var s1 = FlowModel(Reachability.initial)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue;
        var s2 = s1._tryMarkNonNullable(h, objectQVar).ifTrue;
        expect(s2, same(s1));
      });

      test('promoted -> re-promoted', () {
        var s1 = FlowModel(Reachability.initial)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int?')
            .ifTrue;
        var s2 = s1._tryMarkNonNullable(h, objectQVar).ifTrue;
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['int?', 'int'],
            ofInterest: ['int?'],
          ),
        });
      });

      test('promote to Never', () {
        var s1 = FlowModel(Reachability.initial);
        var s2 = s1._tryMarkNonNullable(h, nullVar).ifTrue;
        expect(s2.reachable.overallReachable, true);
        expect(
          s2._infoFor(h, nullVar),
          _matchVariableModel(chain: ['Never'], ofInterest: []),
        );
      });
    });

    group('conservativeJoin', () {
      test('unchanged', () {
        var s1 = FlowModel(Reachability.initial)
            ._declare(h, intQVar, true)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue;
        var s2 = s1._conservativeJoin(h, [intQVar], []);
        expect(s2, isNot(same(s1)));
        expect(s2.reachable, same(s1.reachable));
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['int'],
            ofInterest: ['int'],
          ),
          h.promotionKeyStore.keyForVariable(intQVar): _matchVariableModel(
            chain: isEmpty,
            ofInterest: [],
          ),
        });
      });

      test('written', () {
        var s1 = FlowModel(Reachability.initial)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue
            ._tryPromoteForTypeCheck(h, intQVar, 'int')
            .ifTrue;
        var s2 = s1._conservativeJoin(h, [intQVar], []);
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['int'],
            ofInterest: ['int'],
          ),
          h.promotionKeyStore.keyForVariable(intQVar): _matchVariableModel(
            chain: isEmpty,
            ofInterest: ['int'],
          ),
        });
      });

      test('write captured', () {
        var s1 = FlowModel(Reachability.initial)
            ._tryPromoteForTypeCheck(h, objectQVar, 'int')
            .ifTrue
            ._tryPromoteForTypeCheck(h, intQVar, 'int')
            .ifTrue;
        var s2 = s1._conservativeJoin(h, [], [intQVar]);
        expect(s2.reachable.overallReachable, true);
        expect(s2.promotionInfo.unwrap(h), {
          h.promotionKeyStore.keyForVariable(objectQVar): _matchVariableModel(
            chain: ['int'],
            ofInterest: ['int'],
          ),
          h.promotionKeyStore.keyForVariable(intQVar): _matchVariableModel(
            chain: isEmpty,
            ofInterest: isEmpty,
            unassigned: false,
          ),
        });
      });
    });

    group('rebaseForward', () {
      test('reachability', () {
        var reachable = FlowModel(Reachability.initial);
        var unreachable = reachable.setUnreachable();
        expect(reachable.rebaseForward(h, reachable), same(reachable));
        expect(reachable.rebaseForward(h, unreachable), same(unreachable));
        expect(
          unreachable.rebaseForward(h, reachable).reachable.overallReachable,
          false,
        );
        expect(
          unreachable.rebaseForward(h, reachable).promotionInfo,
          same(unreachable.promotionInfo),
        );
        expect(unreachable.rebaseForward(h, unreachable), same(unreachable));
      });

      test('assignments', () {
        var a = Var('a')..type = Type('int');
        var b = Var('b')..type = Type('int');
        var c = Var('c')..type = Type('int');
        var d = Var('d')..type = Type('int');
        var s0 = FlowModel(Reachability.initial)
            ._declare(h, a, false)
            ._declare(h, b, false)
            ._declare(h, c, false)
            ._declare(h, d, false);
        var s1 = s0
            ._write(h, null, a, SharedTypeView(Type('int')), new ValueVersion())
            ._write(
              h,
              null,
              b,
              SharedTypeView(Type('int')),
              new ValueVersion(),
            );
        var s2 = s0
            ._write(h, null, a, SharedTypeView(Type('int')), new ValueVersion())
            ._write(
              h,
              null,
              c,
              SharedTypeView(Type('int')),
              new ValueVersion(),
            );
        var result = s1.rebaseForward(h, s2);
        expect(result._infoFor(h, a).assigned, true);
        expect(result._infoFor(h, b).assigned, true);
        expect(result._infoFor(h, c).assigned, true);
        expect(result._infoFor(h, d).assigned, false);
      });

      test('write captured', () {
        var a = Var('a')..type = Type('int');
        var b = Var('b')..type = Type('int');
        var c = Var('c')..type = Type('int');
        var d = Var('d')..type = Type('int');
        var s0 = FlowModel(Reachability.initial)
            ._declare(h, a, false)
            ._declare(h, b, false)
            ._declare(h, c, false)
            ._declare(h, d, false);
        // In s1, a and b are write captured.  In s2, a and c are.
        var s1 = s0._conservativeJoin(h, [a, b], [a, b]);
        var s2 = s1._conservativeJoin(h, [a, c], [a, c]);
        var result = s1.rebaseForward(h, s2);
        expect(
          result._infoFor(h, a),
          _matchVariableModel(writeCaptured: true, unassigned: false),
        );
        expect(
          result._infoFor(h, b),
          _matchVariableModel(writeCaptured: true, unassigned: false),
        );
        expect(
          result._infoFor(h, c),
          _matchVariableModel(writeCaptured: true, unassigned: false),
        );
        expect(
          result._infoFor(h, d),
          _matchVariableModel(writeCaptured: false, unassigned: true),
        );
      });

      test('write captured and promoted', () {
        var a = Var('a')..type = Type('num');
        var s0 = FlowModel(Reachability.initial)._declare(h, a, false);
        // In s1, a is write captured.  In s2 it's promoted.
        var s1 = s0._conservativeJoin(h, [a], [a]);
        var s2 = s0._tryPromoteForTypeCheck(h, a, 'int').ifTrue;
        expect(
          s1.rebaseForward(h, s2)._infoFor(h, a),
          _matchVariableModel(writeCaptured: true, chain: isEmpty),
        );
        expect(
          s2.rebaseForward(h, s1)._infoFor(h, a),
          _matchVariableModel(writeCaptured: true, chain: isEmpty),
        );
      });

      test('promotion', () {
        void _check(
          String? thisType,
          String? otherType,
          bool unsafe,
          List<String>? expectedChain,
        ) {
          var x = Var('x')..type = Type('Object?');
          var s0 = FlowModel(Reachability.initial)._declare(h, x, true);
          var s1 = s0;
          if (unsafe) {
            s1 = s1._write(
              h,
              null,
              x,
              SharedTypeView(Type('Object?')),
              new ValueVersion(),
            );
          }
          if (thisType != null) {
            s1 = s1._tryPromoteForTypeCheck(h, x, thisType).ifTrue;
          }
          var s2 = otherType == null
              ? s0
              : s0._tryPromoteForTypeCheck(h, x, otherType).ifTrue;
          var result = s2.rebaseForward(h, s1);
          if (expectedChain == null) {
            expect(
              result.promotionInfo.unwrap(h),
              contains(h.promotionKeyStore.keyForVariable(x)),
            );
            expect(result._infoFor(h, x).promotedTypes, isEmpty);
          } else {
            expect(
              result
                  ._infoFor(h, x)
                  .promotedTypes
                  .map((t) => t.unwrapTypeView<Type>().type)
                  .toList(),
              expectedChain,
            );
          }
        }

        _check(null, null, false, null);
        _check(null, null, true, null);
        _check('int', null, false, ['int']);
        _check('int', null, true, ['int']);
        _check(null, 'int', false, ['int']);
        _check(null, 'int', true, null);
        _check('int?', 'int', false, ['int?', 'int']);
        _check('int', 'int?', false, ['int']);
        _check('int', 'String', false, ['int']);
        _check('int?', 'int', true, ['int?']);
        _check('int', 'int?', true, ['int']);
        _check('int', 'String', true, ['int']);
      });

      test('promotion chains', () {
        // Verify that the given promotion chain matches the expected list of
        // strings.
        void _checkChain(List<SharedTypeView> chain, List<String> expected) {
          var strings = chain
              .map((t) => t.unwrapTypeView<Type>().type)
              .toList();
          expect(strings, expected);
        }

        // Test the following scenario:
        // - Prior to the try/finally block, the sequence of promotions in
        //   [before] is done.
        // - During the try block, the sequence of promotions in [inTry] is
        //   done.
        // - During the finally block, the sequence of promotions in
        //   [inFinally] is done.
        // - After calling `restrict` to refine the state from the finally
        //   block, the expected promotion chain is [expectedResult].
        void _check(
          List<String> before,
          List<String> inTry,
          List<String> inFinally,
          List<String> expectedResult,
        ) {
          var x = Var('x')..type = Type('Object?');
          var initialModel = FlowModel(Reachability.initial)
              ._declare(h, x, true);
          for (var t in before) {
            initialModel = initialModel._tryPromoteForTypeCheck(h, x, t).ifTrue;
          }
          _checkChain(initialModel._infoFor(h, x).promotedTypes, before);
          var tryModel = initialModel;
          for (var t in inTry) {
            tryModel = tryModel._tryPromoteForTypeCheck(h, x, t).ifTrue;
          }
          var expectedTryChain = before.toList()..addAll(inTry);
          _checkChain(tryModel._infoFor(h, x).promotedTypes, expectedTryChain);
          var finallyModel = initialModel;
          for (var t in inFinally) {
            finallyModel = finallyModel._tryPromoteForTypeCheck(h, x, t).ifTrue;
          }
          var expectedFinallyChain = before.toList()..addAll(inFinally);
          _checkChain(
            finallyModel._infoFor(h, x).promotedTypes,
            expectedFinallyChain,
          );
          var result = tryModel.rebaseForward(h, finallyModel);
          _checkChain(result._infoFor(h, x).promotedTypes, expectedResult);
          // And verify that the inputs are unchanged.
          _checkChain(initialModel._infoFor(h, x).promotedTypes, before);
          _checkChain(tryModel._infoFor(h, x).promotedTypes, expectedTryChain);
          _checkChain(
            finallyModel._infoFor(h, x).promotedTypes,
            expectedFinallyChain,
          );
        }

        _check(
          ['Object'],
          ['num', 'int'],
          ['Iterable<dynamic>', 'List<dynamic>'],
          ['Object', 'Iterable<dynamic>', 'List<dynamic>'],
        );
        _check([], ['num', 'int'], ['Iterable<dynamic>', 'List<dynamic>'], [
          'Iterable<dynamic>',
          'List<dynamic>',
        ]);
        _check(['Object'], [], ['Iterable<dynamic>', 'List<dynamic>'], [
          'Object',
          'Iterable<dynamic>',
          'List<dynamic>',
        ]);
        _check(
          [],
          [],
          ['Iterable<dynamic>', 'List<dynamic>'],
          ['Iterable<dynamic>', 'List<dynamic>'],
        );
        _check(['Object'], ['num', 'int'], [], ['Object', 'num', 'int']);
        _check([], ['num', 'int'], [], ['num', 'int']);
        _check(['Object'], [], [], ['Object']);
        _check([], [], [], []);
        _check([], ['num', 'int'], ['Object', 'Iterable<dynamic>'], [
          'Object',
          'Iterable<dynamic>',
        ]);
        _check([], ['num', 'int'], ['Object'], ['Object', 'num', 'int']);
        _check([], ['Object', 'Iterable<dynamic>'], ['num', 'int'], [
          'num',
          'int',
        ]);
        _check([], ['Object'], ['num', 'int'], ['num', 'int']);
        _check([], ['num'], ['Object', 'int'], ['Object', 'int']);
        _check([], ['int'], ['Object', 'num'], ['Object', 'num', 'int']);
        _check([], ['Object', 'int'], ['num'], ['num', 'int']);
        _check([], ['Object', 'num'], ['int'], ['int']);
      });

      test('types of interest', () {
        var a = Var('a')..type = Type('Object');
        var s0 = FlowModel(Reachability.initial)._declare(h, a, false);
        var s1 = s0._tryPromoteForTypeCheck(h, a, 'int').ifFalse;
        var s2 = s0._tryPromoteForTypeCheck(h, a, 'String').ifFalse;
        expect(
          s1.rebaseForward(h, s2)._infoFor(h, a),
          _matchVariableModel(ofInterest: ['int', 'String']),
        );
        expect(
          s2.rebaseForward(h, s1)._infoFor(h, a),
          _matchVariableModel(ofInterest: ['int', 'String']),
        );
      });

      test('variable present in one state but not the other', () {
        var x = Var('x')..type = Type('Object?');
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._declare(h, x, true);
        expect(s1.rebaseForward(h, s0), same(s1));
        expect(s0.rebaseForward(h, s1), same(s1));
      });
    });
  });

  group('joinPromotionChains', () {
    late SharedTypeView doubleType;
    late SharedTypeView intType;
    late SharedTypeView numType;
    late SharedTypeView objectType;

    setUp(() {
      doubleType = SharedTypeView(Type('double'));
      intType = SharedTypeView(Type('int'));
      numType = SharedTypeView(Type('num'));
      objectType = SharedTypeView(Type('Object'));
    });

    test('should handle empty promotion chains', () {
      expect(
        PromotionModel.joinPromotedTypes([], [], h.typeOperations),
        isEmpty,
      );
      expect(
        PromotionModel.joinPromotedTypes([], [intType], h.typeOperations),
        isEmpty,
      );
      expect(
        PromotionModel.joinPromotedTypes([intType], [], h.typeOperations),
        isEmpty,
      );
    });

    test('should return empty list if there are no common types', () {
      expect(
        PromotionModel.joinPromotedTypes(
          [intType],
          [doubleType],
          h.typeOperations,
        ),
        isEmpty,
      );
    });

    test('should return common prefix if there are common types', () {
      expect(
        PromotionModel.joinPromotedTypes(
          [objectType, intType],
          [objectType, doubleType],
          h.typeOperations,
        ),
        _matchPromotionChain(['Object']),
      );
      expect(
        PromotionModel.joinPromotedTypes(
          [objectType, numType, intType],
          [objectType, numType, doubleType],
          h.typeOperations,
        ),
        _matchPromotionChain(['Object', 'num']),
      );
    });

    test('should return an input if it is a prefix of the other', () {
      var prefix = [objectType, numType];
      var largerChain = [objectType, numType, intType];
      expect(
        PromotionModel.joinPromotedTypes(prefix, largerChain, h.typeOperations),
        same(prefix),
      );
      expect(
        PromotionModel.joinPromotedTypes(largerChain, prefix, h.typeOperations),
        same(prefix),
      );
      expect(
        PromotionModel.joinPromotedTypes(prefix, prefix, h.typeOperations),
        same(prefix),
      );
    });

    test('should intersect', () {
      // F <: E <: D <: C <: B <: A
      var A = Type('A');
      var B = Type('B');
      var C = Type('C');
      var D = Type('D');
      var E = Type('E');
      var F = Type('F');
      h.addSuperInterfaces(
        'F',
        (_) => [
          Type('E'),
          Type('D'),
          Type('C'),
          Type('B'),
          Type('A'),
          Type('Object'),
        ],
      );
      h.addSuperInterfaces(
        'E',
        (_) => [Type('D'), Type('C'), Type('B'), Type('A'), Type('Object')],
      );
      h.addSuperInterfaces(
        'D',
        (_) => [Type('C'), Type('B'), Type('A'), Type('Object')],
      );
      h.addSuperInterfaces('C', (_) => [Type('B'), Type('A'), Type('Object')]);
      h.addSuperInterfaces('B', (_) => [Type('A'), Type('Object')]);
      h.addSuperInterfaces('A', (_) => [Type('Object')]);

      void check(
        List<SharedTypeView> chain1,
        List<SharedTypeView> chain2,
        Matcher matcher,
      ) {
        expect(
          PromotionModel.joinPromotedTypes(chain1, chain2, h.typeOperations),
          matcher,
        );

        expect(
          PromotionModel.joinPromotedTypes(chain2, chain1, h.typeOperations),
          matcher,
        );
      }

      {
        var chain1 = [SharedTypeView(A), SharedTypeView(B), SharedTypeView(C)];
        var chain2 = [SharedTypeView(A), SharedTypeView(C)];
        check(chain1, chain2, same(chain2));
      }

      check(
        [
          SharedTypeView(A),
          SharedTypeView(B),
          SharedTypeView(C),
          SharedTypeView(F),
        ],
        [
          SharedTypeView(A),
          SharedTypeView(D),
          SharedTypeView(E),
          SharedTypeView(F),
        ],
        _matchPromotionChain(['A', 'F']),
      );

      check(
        [
          SharedTypeView(A),
          SharedTypeView(B),
          SharedTypeView(E),
          SharedTypeView(F),
        ],
        [
          SharedTypeView(A),
          SharedTypeView(C),
          SharedTypeView(D),
          SharedTypeView(F),
        ],
        _matchPromotionChain(['A', 'F']),
      );

      check(
        [SharedTypeView(A), SharedTypeView(C), SharedTypeView(E)],
        [SharedTypeView(B), SharedTypeView(C), SharedTypeView(D)],
        _matchPromotionChain(['C']),
      );

      check(
        [
          SharedTypeView(A),
          SharedTypeView(C),
          SharedTypeView(E),
          SharedTypeView(F),
        ],
        [
          SharedTypeView(B),
          SharedTypeView(C),
          SharedTypeView(D),
          SharedTypeView(F),
        ],
        _matchPromotionChain(['C', 'F']),
      );

      check(
        [SharedTypeView(A), SharedTypeView(B), SharedTypeView(C)],
        [SharedTypeView(A), SharedTypeView(B), SharedTypeView(D)],
        _matchPromotionChain(['A', 'B']),
      );
    });

    test('divergent types followed by common types', () {
      // E <: D <: B <: A
      // E <: D <: C <: A
      // B and C are unrelated.
      var A = Type('A');
      var B = Type('B');
      var C = Type('C');
      var D = Type('D');
      var E = Type('E');
      h.addSuperInterfaces(
        'D',
        (_) => [Type('B'), Type('C'), Type('A'), Type('Object')],
      );
      h.addSuperInterfaces(
        'E',
        (_) => [Type('D'), Type('B'), Type('C'), Type('A'), Type('Object')],
      );
      h.addSuperInterfaces('B', (_) => [Type('A'), Type('Object')]);
      h.addSuperInterfaces('C', (_) => [Type('A'), Type('Object')]);
      h.addSuperInterfaces('A', (_) => [Type('Object')]);

      var chain1 = [SharedTypeView(A), SharedTypeView(B), SharedTypeView(D)];
      var chain2 = [SharedTypeView(A), SharedTypeView(C), SharedTypeView(D)];

      // When promotionChainIntersectionJoin is disabled (legacy behavior):
      // The join stops at B and C (which are unrelated) and drops D.
      expect(
        PromotionModel.joinPromotedTypes(
          chain1,
          chain2,
          h.typeOperations,
          promotionChainIntersectionJoinEnabled: false,
        ),
        _matchPromotionChain(['A']),
      );
      expect(
        PromotionModel.joinPromotedTypes(
          chain2,
          chain1,
          h.typeOperations,
          promotionChainIntersectionJoinEnabled: false,
        ),
        _matchPromotionChain(['A']),
      );

      // When promotionChainIntersectionJoin is enabled:
      // The join continues and finds common subsequence [A, D].
      expect(
        PromotionModel.joinPromotedTypes(
          chain1,
          chain2,
          h.typeOperations,
          promotionChainIntersectionJoinEnabled: true,
        ),
        _matchPromotionChain(['A', 'D']),
      );
      expect(
        PromotionModel.joinPromotedTypes(
          chain2,
          chain1,
          h.typeOperations,
          promotionChainIntersectionJoinEnabled: true,
        ),
        _matchPromotionChain(['A', 'D']),
      );

      // Multiple common types after divergence:
      var chain3 = [SharedTypeView(B), SharedTypeView(D), SharedTypeView(E)];
      var chain4 = [SharedTypeView(C), SharedTypeView(D), SharedTypeView(E)];
      expect(
        PromotionModel.joinPromotedTypes(
          chain3,
          chain4,
          h.typeOperations,
          promotionChainIntersectionJoinEnabled: false,
        ),
        isEmpty,
      );
      expect(
        PromotionModel.joinPromotedTypes(
          chain3,
          chain4,
          h.typeOperations,
          promotionChainIntersectionJoinEnabled: true,
        ),
        _matchPromotionChain(['D', 'E']),
      );
    });
  });

  group('joinTypesOfInterest', () {
    List<Type> _makeTypes(List<String> typeNames) =>
        typeNames.map((t) => Type(t)).toList();

    test('simple prefix', () {
      var s1 = _makeTypes(['double', 'int']);
      var s2 = _makeTypes(['double', 'int', 'bool']);
      var expected = _matchOfInterestSet(['double', 'int', 'bool']);
      expect(PromotionModel.joinTested(s1, s2), expected);
      expect(PromotionModel.joinTested(s2, s1), expected);
    });

    test('common prefix', () {
      var s1 = _makeTypes(['double', 'int', 'String']);
      var s2 = _makeTypes(['double', 'int', 'bool']);
      var expected = _matchOfInterestSet(['double', 'int', 'String', 'bool']);
      expect(PromotionModel.joinTested(s1, s2), expected);
      expect(PromotionModel.joinTested(s2, s1), expected);
    });

    test('order mismatch', () {
      var s1 = _makeTypes(['double', 'int']);
      var s2 = _makeTypes(['int', 'double']);
      var expected = _matchOfInterestSet(['double', 'int']);
      expect(PromotionModel.joinTested(s1, s2), expected);
      expect(PromotionModel.joinTested(s2, s1), expected);
    });

    test('small common prefix', () {
      var s1 = _makeTypes(['int', 'double', 'String', 'bool']);
      var s2 = _makeTypes(['int', 'List', 'bool', 'Future']);
      var expected = _matchOfInterestSet([
        'int',
        'double',
        'String',
        'bool',
        'List',
        'Future',
      ]);
      expect(PromotionModel.joinTested(s1, s2), expected);
      expect(PromotionModel.joinTested(s2, s1), expected);
    });
  });

  group('join', () {
    late PromotionKey x;
    late PromotionKey y;
    late PromotionKey z;
    late PromotionKey w;
    late Type intType;
    late Type intQType;
    late Type stringType;

    setUp(() {
      x = h.promotionKeyStore.keyForVariable(Var('x')..type = Type('Object?'));
      y = h.promotionKeyStore.keyForVariable(Var('y')..type = Type('Object?'));
      z = h.promotionKeyStore.keyForVariable(Var('z')..type = Type('Object?'));
      w = h.promotionKeyStore.keyForVariable(Var('w')..type = Type('Object?'));
      intType = Type('int');
      intQType = Type('int?');
      stringType = Type('String');
    });

    PromotionModel model(
      List<SharedTypeView> promotionChain, {
      List<SharedTypeView>? typesOfInterest,
      bool assigned = false,
    }) => PromotionModel(
      promotedTypes: promotionChain,
      tested: typesOfInterest ?? promotionChain,
      assigned: assigned,
      unassigned: !assigned,
      version: new ValueVersion(),
    );

    group('without input reuse', () {
      test('promoted with unpromoted', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(intType)]),
          y: model(const []),
        });
        var s2 = s0._setInfo(h, {
          x: model(const []),
          y: model([SharedTypeView(intType)]),
        });
        expect(FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h), {
          x: _matchVariableModel(chain: isEmpty, ofInterest: ['int']),
          y: _matchVariableModel(chain: isEmpty, ofInterest: ['int']),
        });
      });
    });
    group('should re-use an input if possible', () {
      test('identical inputs', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(intType)]),
          y: model([SharedTypeView(stringType)]),
        });
        expect(FlowModel.joinPromotionInfo(h, s1, s1), same(s1));
      });

      test('one input empty', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(intType)]),
          y: model([SharedTypeView(stringType)]),
        });
        var s2 = s0;
        const Null expected = null;
        expect(
          FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo,
          same(expected),
        );
        expect(
          FlowModel.joinPromotionInfo(h, s2, s1).promotionInfo,
          same(expected),
        );
      });

      test('promoted with unpromoted', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(intType)]),
        });
        var s2 = s0._setInfo(h, {x: model(const [])});
        var expected = {
          x: _matchVariableModel(chain: isEmpty, ofInterest: ['int']),
        };
        expect(
          FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h),
          expected,
        );
        expect(
          FlowModel.joinPromotionInfo(h, s2, s1).promotionInfo.unwrap(h),
          expected,
        );
      });

      test('related type chains', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(intQType), SharedTypeView(intType)]),
        });
        var s2 = s0._setInfo(h, {
          x: model([SharedTypeView(intQType)]),
        });
        var expected = {
          x: _matchVariableModel(chain: ['int?'], ofInterest: ['int?', 'int']),
        };
        expect(
          FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h),
          expected,
        );
        expect(
          FlowModel.joinPromotionInfo(h, s2, s1).promotionInfo.unwrap(h),
          expected,
        );
      });

      test('unrelated type chains', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(intType)]),
        });
        var s2 = s0._setInfo(h, {
          x: model([SharedTypeView(stringType)]),
        });
        var expected = {
          x: _matchVariableModel(chain: isEmpty, ofInterest: ['String', 'int']),
        };
        expect(
          FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h),
          expected,
        );
        expect(
          FlowModel.joinPromotionInfo(h, s2, s1).promotionInfo.unwrap(h),
          expected,
        );
      });

      test('sub-map', () {
        var s0 = FlowModel(Reachability.initial);
        var xModel = model([SharedTypeView(intType)]);
        var s1 = s0._setInfo(h, {
          x: xModel,
          y: model([SharedTypeView(stringType)]),
        });
        var s2 = s0._setInfo(h, {x: xModel});
        var expected = {x: xModel};
        expect(
          FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h),
          expected,
        );
        expect(
          FlowModel.joinPromotionInfo(h, s2, s1).promotionInfo.unwrap(h),
          expected,
        );
      });

      test('sub-map with matched subtype', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(intQType), SharedTypeView(intType)]),
          y: model([SharedTypeView(stringType)]),
        });
        var s2 = s0._setInfo(h, {
          x: model([SharedTypeView(intQType)]),
        });
        var expected = {
          x: _matchVariableModel(chain: ['int?'], ofInterest: ['int?', 'int']),
        };
        expect(
          FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h),
          expected,
        );
        expect(
          FlowModel.joinPromotionInfo(h, s2, s1).promotionInfo.unwrap(h),
          expected,
        );
      });

      test('sub-map with mismatched subtype', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(intQType)]),
          y: model([SharedTypeView(stringType)]),
        });
        var s2 = s0._setInfo(h, {
          x: model([SharedTypeView(intQType), SharedTypeView(intType)]),
        });
        var expected = {
          x: _matchVariableModel(chain: ['int?'], ofInterest: ['int?', 'int']),
        };
        expect(
          FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h),
          expected,
        );
        expect(
          FlowModel.joinPromotionInfo(h, s2, s1).promotionInfo.unwrap(h),
          expected,
        );
      });

      test('assigned', () {
        var s0 = FlowModel(Reachability.initial);
        var unassigned = model(const [], assigned: false);
        var assigned = model(const [], assigned: true);
        var s1 = s0._setInfo(h, {
          x: assigned,
          y: assigned,
          z: unassigned,
          w: unassigned,
        });
        var s2 = s0._setInfo(h, {
          x: assigned,
          y: unassigned,
          z: assigned,
          w: unassigned,
        });
        var joined = FlowModel.joinPromotionInfo(h, s1, s2);
        expect(joined.promotionInfo.unwrap(h), {
          x: same(assigned),
          y: _matchVariableModel(
            chain: isEmpty,
            assigned: false,
            unassigned: false,
          ),
          z: _matchVariableModel(
            chain: isEmpty,
            assigned: false,
            unassigned: false,
          ),
          w: same(unassigned),
        });
      });

      test('write captured', () {
        var s0 = FlowModel(Reachability.initial);
        var intQModel = model([SharedTypeView(intQType)]);
        var writeCapturedModel = intQModel.writeCapture();
        var s1 = s0._setInfo(h, {
          x: writeCapturedModel,
          y: writeCapturedModel,
          z: intQModel,
          w: intQModel,
        });
        var s2 = s0._setInfo(h, {
          x: writeCapturedModel,
          y: intQModel,
          z: writeCapturedModel,
          w: intQModel,
        });
        var joined = FlowModel.joinPromotionInfo(h, s1, s2);
        expect(joined.promotionInfo.unwrap(h), {
          x: same(writeCapturedModel),
          y: same(writeCapturedModel),
          z: same(writeCapturedModel),
          w: same(intQModel),
        });
      });
    });

    group('promotion-chain-intersection-join', () {
      late Type bType;
      late Type cType;
      late Type dType;

      setUp(() {
        bType = Type('B');
        cType = Type('C');
        dType = Type('D');
        h.addSuperInterfaces(
          'D',
          (_) => [Type('B'), Type('C'), Type('Object')],
        );
        h.addSuperInterfaces('B', (_) => [Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
      });

      test('disabled', () {
        h.disablePromotionChainIntersectionJoin();
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(bType), SharedTypeView(dType)]),
        });
        var s2 = s0._setInfo(h, {
          x: model([SharedTypeView(cType), SharedTypeView(dType)]),
        });
        expect(FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h), {
          x: _matchVariableModel(chain: isEmpty, ofInterest: ['B', 'D', 'C']),
        });
      });

      test('enabled', () {
        var s0 = FlowModel(Reachability.initial);
        var s1 = s0._setInfo(h, {
          x: model([SharedTypeView(bType), SharedTypeView(dType)]),
        });
        var s2 = s0._setInfo(h, {
          x: model([SharedTypeView(cType), SharedTypeView(dType)]),
        });
        expect(FlowModel.joinPromotionInfo(h, s1, s2).promotionInfo.unwrap(h), {
          x: _matchVariableModel(chain: ['D'], ofInterest: ['B', 'D', 'C']),
        });
      });

      test('AST disabled', () {
        h.disablePromotionChainIntersectionJoin();
        var x = Var('x');
        h.run([
          declare(x, type: 'Object', initializer: expr('Object')),
          if_(expr('bool'), [x.as_('B'), x.as_('D')], [x.as_('C'), x.as_('D')]),
          checkNotPromoted(x),
        ]);
      });

      test('AST enabled', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object', initializer: expr('Object')),
          if_(expr('bool'), [x.as_('B'), x.as_('D')], [x.as_('C'), x.as_('D')]),
          checkPromoted(x, 'D'),
        ]);
      });
    });
  });

  group('inheritTested', () {
    late PromotionKey x;
    late Type intType;
    late Type stringType;

    setUp(() {
      x = h.promotionKeyStore.keyForVariable(Var('x')..type = Type('Object?'));
      intType = Type('int');
      stringType = Type('String');
    });

    PromotionModel model(List<SharedTypeView> typesOfInterest) =>
        PromotionModel(
          promotedTypes: const [],
          tested: typesOfInterest,
          assigned: true,
          unassigned: false,
          version: new ValueVersion(),
        );

    test('inherits types of interest from other', () {
      var m0 = FlowModel(Reachability.initial);
      var m1 = m0._setInfo(h, {
        x: model([SharedTypeView(intType)]),
      });
      var m2 = m0._setInfo(h, {
        x: model([SharedTypeView(stringType)]),
      });
      expect(
        m1.inheritTested(h, m2).promotionInfo!.get(h, x)!.tested,
        _matchOfInterestSet(['int', 'String']),
      );
    });

    test('handles variable missing from other', () {
      var m0 = FlowModel(Reachability.initial);
      var m1 = m0._setInfo(h, {
        x: model([SharedTypeView(intType)]),
      });
      var m2 = m0;
      expect(m1.inheritTested(h, m2), same(m1));
    });

    test('returns identical model when no changes', () {
      var m0 = FlowModel(Reachability.initial);
      var m1 = m0._setInfo(h, {
        x: model([SharedTypeView(intType)]),
      });
      var m2 = m0._setInfo(h, {
        x: model([SharedTypeView(intType)]),
      });
      expect(m1.inheritTested(h, m2), same(m1));
    });
  });

  group('why not promoted', () {
    test('documentation links use HTTPS', () {
      for (var link in NonPromotionDocumentationLink.values) {
        expect(link.url, startsWith('https://'));
      }
    });

    test('due to assignment', () {
      var x = Var('x');
      late Expression writeExpression;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.eq(nullLiteral), [return_()]),
        checkPromoted(x, 'int'),
        (writeExpression = x.write(expr('int?'))),
        checkNotPromoted(x),
        x.whyNotPromoted((reasons) {
          expect(reasons.keys, unorderedEquals([Type('int')]));
          var nonPromotionReason =
              reasons.values.single as DemoteViaExplicitWrite<Var, Node>;
          expect(nonPromotionReason.node, same(writeExpression));
          expect(
            nonPromotionReason.documentationLink,
            NonPromotionDocumentationLink.write,
          );
        }),
      ]);
    });

    test('due to assignment, multiple demotions', () {
      var x = Var('x');
      late Expression writeExpression;
      h.run([
        declare(x, type: 'Object?', initializer: expr('Object?')),
        if_(x.isNot('int?'), [return_()]),
        if_(x.eq(nullLiteral), [return_()]),
        checkPromoted(x, 'int'),
        (writeExpression = x.write(expr('Object?'))),
        checkNotPromoted(x),
        x.whyNotPromoted((reasons) {
          expect(reasons.keys, unorderedEquals([Type('int'), Type('int?')]));
          for (var type in [
            SharedTypeView(Type('int')),
            SharedTypeView(Type('int?')),
          ]) {
            var nonPromotionReason =
                reasons[type] as DemoteViaExplicitWrite<Var, Node>;
            expect(nonPromotionReason.node, same(writeExpression));
            expect(
              nonPromotionReason.documentationLink,
              NonPromotionDocumentationLink.write,
            );
          }
        }),
      ]);
    });

    test('due to await', () {
      var x = Var('x');
      late Expression awaitExpression;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        localFunction([
          if_(x.eq(nullLiteral), [return_()]),
          checkPromoted(x, 'int'),
          (awaitExpression = await_(expr('Object?'))),
          checkNotPromoted(x),
          x.whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('int')]));
            var nonPromotionReason =
                reasons.values.single as DemoteViaSuspension<Var, Node>;
            expect(nonPromotionReason.node, same(awaitExpression));
            expect(
              nonPromotionReason.documentationLink,
              NonPromotionDocumentationLink.suspension,
            );
          }),
        ]),
        x.write(expr('int?')),
      ]);
    });

    test('due to yield', () {
      var x = Var('x');
      late Statement yieldStatement;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        localFunction([
          if_(x.eq(nullLiteral), [return_()]),
          checkPromoted(x, 'int'),
          (yieldStatement = yield_(expr('Object?'))),
          checkNotPromoted(x),
          x.whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('int')]));
            var nonPromotionReason =
                reasons.values.single as DemoteViaSuspension<Var, Node>;
            expect(nonPromotionReason.node, same(yieldStatement));
            expect(
              nonPromotionReason.documentationLink,
              NonPromotionDocumentationLink.suspension,
            );
          }),
        ]),
        x.write(expr('int?')),
      ]);
    });

    test('due to pattern assignment', () {
      var x = Var('x');
      late Pattern writePattern;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.eq(nullLiteral), [return_()]),
        checkPromoted(x, 'int'),
        (writePattern = x.pattern()).assign(expr('int?')),
        checkNotPromoted(x),
        x.whyNotPromoted((reasons) {
          expect(reasons.keys, unorderedEquals([Type('int')]));
          var nonPromotionReason =
              reasons.values.single as DemoteViaExplicitWrite<Var, Node>;
          expect(nonPromotionReason.node, same(writePattern));
          expect(
            nonPromotionReason.documentationLink,
            NonPromotionDocumentationLink.write,
          );
        }),
      ]);
    });

    test('preserved in join when one branch unreachable', () {
      var x = Var('x');
      late Expression writeExpression;
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.eq(nullLiteral), [return_()]),
        checkPromoted(x, 'int'),
        (writeExpression = x.write(expr('int?'))),
        checkNotPromoted(x),
        if_(expr('bool'), [return_()]),
        x.whyNotPromoted((reasons) {
          expect(reasons.keys, unorderedEquals([Type('int')]));
          var nonPromotionReason =
              reasons.values.single as DemoteViaExplicitWrite<Var, Node>;
          expect(nonPromotionReason.node, same(writeExpression));
          expect(
            nonPromotionReason.documentationLink,
            NonPromotionDocumentationLink.write,
          );
        }),
      ]);
    });

    test('preserved in later promotions', () {
      var x = Var('x');
      late Expression writeExpression;
      h.run([
        declare(x, type: 'Object', initializer: expr('Object')),
        if_(x.is_('int', isInverted: true), [return_()]),
        checkPromoted(x, 'int'),
        (writeExpression = x.write(expr('Object'))),
        checkNotPromoted(x),
        if_(x.is_('num', isInverted: true), [return_()]),
        checkPromoted(x, 'num'),
        x.whyNotPromoted((reasons) {
          var nonPromotionReason =
              reasons[SharedTypeView(Type('int'))]
                  as DemoteViaExplicitWrite<Var, Node>;
          expect(nonPromotionReason.node, same(writeExpression));
          expect(
            nonPromotionReason.documentationLink,
            NonPromotionDocumentationLink.write,
          );
        }),
      ]);
    });

    test('re-promotion', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        if_(x.eq(nullLiteral), [return_()]),
        checkPromoted(x, 'int'),
        x.write(expr('int?')),
        checkNotPromoted(x),
        if_(x.eq(nullLiteral), [return_()]),
        checkPromoted(x, 'int'),
        x.whyNotPromoted((reasons) {
          expect(reasons, isEmpty);
        }),
      ]);
    });

    group('field promotion disabled', () {
      test('via explicit this', () {
        h.disableFieldPromotion();
        h.thisType = 'C';
        h.addMember('C', '_field', 'Object?', promotable: true);
        h.run([
          if_(this_.property('_field').eq(nullLiteral), [return_()]),
          this_.property('_field').whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('Object')]));
            var nonPromotionReason =
                reasons.values.single
                    as PropertyNotPromotedForNonInherentReason;
            expect(nonPromotionReason.fieldPromotionEnabled, false);
          }),
        ]);
      });

      test('via implicit this/super', () {
        h.disableFieldPromotion();
        h.thisType = 'C';
        h.addMember('C', '_field', 'Object?', promotable: true);
        h.run([
          if_(thisProperty('_field').eq(nullLiteral), [return_()]),
          thisProperty('_field').whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('Object')]));
            var nonPromotionReason =
                reasons.values.single
                    as PropertyNotPromotedForNonInherentReason;
            expect(nonPromotionReason.fieldPromotionEnabled, false);
          }),
        ]);
      });

      test('via variable', () {
        h.disableFieldPromotion();
        h.addMember('C', '_field', 'Object?', promotable: true);
        var x = Var('x');
        h.run([
          declare(x, type: 'C', initializer: expr('C')),
          if_(x.property('_field').eq(nullLiteral), [return_()]),
          x.property('_field').whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('Object')]));
            var nonPromotionReason =
                reasons.values.single
                    as PropertyNotPromotedForNonInherentReason;
            expect(nonPromotionReason.fieldPromotionEnabled, false);
          }),
        ]);
      });
    });

    group('because this', () {
      test('explicit', () {
        h.disableThisPromotion();
        h.thisType = 'C';
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          if_(this_.isNot('D'), [return_()]),
          this_.whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('D')]));
            var nonPromotionReason = reasons.values.single as ThisNotPromoted;
            expect(
              nonPromotionReason.documentationLink,
              NonPromotionDocumentationLink.this_,
            );
          }),
        ]);
      });

      test('implicit', () {
        h.disableThisPromotion();
        h.thisType = 'C';
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          if_(this_.isNot('D'), [return_()]),
          implicitThis_whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('D')]));
            var nonPromotionReason = reasons.values.single as ThisNotPromoted;
            expect(
              nonPromotionReason.documentationLink,
              NonPromotionDocumentationLink.this_,
            );
          }),
        ]);
      });
    });

    group('this promotion', () {
      test('promotes this', () {
        h.thisType = 'C';
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          if_(this_.isNot('D'), [return_()]),
          checkPromoted(this_, 'D'),
          this_.checkType('D'),
          this_.whyNotPromoted((reasons) {
            expect(reasons, isEmpty);
          }),
        ]);
      });

      test('implicit this whyNotPromoted is empty', () {
        h.thisType = 'C';
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          if_(this_.isNot('D'), [return_()]),
          implicitThis_whyNotPromoted((reasons) {
            expect(reasons, isEmpty);
          }),
        ]);
      });

      test('switchStatement this promotes', () {
        h.thisType = 'C';
        h.addExhaustiveness('C', false);
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          switch_(this_, [
            wildcard(type: 'D').then([checkPromoted(this_, 'D')]),
          ]),
        ]);
      });

      test('switchStatement this does not promote when disabled', () {
        h.disableThisPromotion();
        h.thisType = 'C';
        h.addExhaustiveness('C', false);
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          switch_(this_, [
            wildcard(type: 'D').then([checkNotPromoted(this_)]),
          ]),
        ]);
      });

      test('switchExpression this promotes', () {
        h.thisType = 'C';
        h.addExhaustiveness('C', false);
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          switchExpr(this_, [
            wildcard(type: 'D').thenExpr(checkPromoted(this_, 'D')),
          ]),
        ]);
      });

      test('switchExpression this does not promote when disabled', () {
        h.disableThisPromotion();
        h.thisType = 'C';
        h.addExhaustiveness('C', false);
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          switchExpr(this_, [
            wildcard(type: 'D').thenExpr(checkNotPromoted(this_)),
          ]),
        ]);
      });

      test('ifCase this promotes', () {
        h.thisType = 'C';
        h.addExhaustiveness('C', false);
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          ifCase(this_, wildcard(type: 'D'), [checkPromoted(this_, 'D')]),
        ]);
      });

      test('ifCase this does not promote when disabled', () {
        h.disableThisPromotion();
        h.thisType = 'C';
        h.addExhaustiveness('C', false);
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          ifCase(this_, wildcard(type: 'D'), [checkNotPromoted(this_)]),
        ]);
      });

      test('nullAssertPattern this promotes', () {
        h.thisType = 'C?';
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          ifCase(this_, wildcard().nullAssert, [checkPromoted(this_, 'C')]),
        ]);
      });

      test('nullAssertPattern this does not promote when disabled', () {
        h.disableThisPromotion();
        h.thisType = 'C?';
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          ifCase(this_, wildcard().nullAssert, [checkNotPromoted(this_)]),
        ]);
      });

      test('nullCheckPattern this promotes', () {
        h.thisType = 'C?';
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          ifCase(this_, wildcard().nullCheck, [checkPromoted(this_, 'C')]),
        ]);
      });

      test('nullCheckPattern this does not promote when disabled', () {
        h.disableThisPromotion();
        h.thisType = 'C?';
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          ifCase(this_, wildcard().nullCheck, [checkNotPromoted(this_)]),
        ]);
      });

      test('switchStatement nullAssertPattern this promotes', () {
        h.thisType = 'C?';
        h.addExhaustiveness('C?', false);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          switch_(this_, [
            wildcard().nullAssert.then([checkPromoted(this_, 'C')]),
          ]),
        ]);
      });

      test('switchStatement nullAssertPattern this does not promote when '
          'disabled', () {
        h.disableThisPromotion();
        h.thisType = 'C?';
        h.addExhaustiveness('C?', false);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          switch_(this_, [
            wildcard().nullAssert.then([checkNotPromoted(this_)]),
          ]),
        ]);
      });

      test('patternAssignment this promotes', () {
        h.thisType = 'C?';
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([wildcard().nullAssert.assign(this_), checkPromoted(this_, 'C')]);
      });

      test('patternAssignment this does not promote when disabled', () {
        h.disableThisPromotion();
        h.thisType = 'C?';
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([wildcard().nullAssert.assign(this_), checkNotPromoted(this_)]);
      });

      test('relationalPattern this promotes', () {
        h.thisType = 'C?';
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          ifCase(this_, relationalPattern('!=', nullLiteral), [
            checkPromoted(this_, 'C'),
          ]),
        ]);
      });

      test('relationalPattern this does not promote when disabled', () {
        h.disableThisPromotion();
        h.thisType = 'C?';
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.run([
          ifCase(this_, relationalPattern('!=', nullLiteral), [
            checkNotPromoted(this_),
          ]),
        ]);
      });

      test('listPattern element does not promote this', () {
        // Equivalent Dart code:
        //     extension on Object? {
        //       f() {
        //         if (this case [int _]) {
        //           // `this` is a `List<Object?>`, but nothing is known about
        //           // it beyond that; in particular it is *not* an `int`.
        //         }
        //       }
        //     }
        h.thisType = 'Object?';
        h.run([
          ifCase(
            this_,
            listPattern([wildcard(type: 'int')], elementType: 'Object?'),
            [checkPromoted(this_, 'List<Object?>')],
          ),
        ]);
      });
    });
  });

  group('Field promotion', () {
    test('promotable field', () {
      h.addMember('C', '_field', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field').eq(nullLiteral), [return_()]),
        checkPromoted(x.property('_field'), 'Object'),
        x.property('_field').checkType('Object'),
      ]);
    });

    test('promotable field, this', () {
      h.thisType = 'C';
      h.addMember('C', '_field', 'Object?', promotable: true);
      h.run([
        if_(thisProperty('_field').eq(nullLiteral), [return_()]),
        checkPromoted(thisProperty('_field'), 'Object'),
        thisProperty('_field').checkType('Object'),
      ]);
    });

    test('non-promotable field', () {
      h.addMember('C', '_field', 'Object?', promotable: false);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field').eq(nullLiteral), [return_()]),
        checkNotPromoted(x.property('_field')),
        x.property('_field').checkType('Object?'),
      ]);
    });

    test('non-promotable field, this', () {
      h.thisType = 'C';
      h.addMember('C', '_field', 'Object?', promotable: false);
      h.run([
        if_(thisProperty('_field').eq(nullLiteral), [return_()]),
        checkNotPromoted(thisProperty('_field')),
        thisProperty('_field').checkType('Object?'),
      ]);
    });

    test('multiply promoted', () {
      h.addMember('C', '_field', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field').eq(nullLiteral), [return_()]),
        if_(x.property('_field').isNot('int'), [return_()]),
        checkPromoted(x.property('_field'), 'int'),
        x.property('_field').checkType('int'),
      ]);
    });

    test('multiply promoted, this', () {
      h.thisType = 'C';
      h.addMember('C', '_field', 'Object?', promotable: true);
      h.run([
        if_(thisProperty('_field').eq(nullLiteral), [return_()]),
        if_(thisProperty('_field').isNot('int'), [return_()]),
        checkPromoted(thisProperty('_field'), 'int'),
        thisProperty('_field').checkType('int'),
      ]);
    });

    test('promotion of target breaks field promotion', () {
      h.addMember('B', '_field', 'Object?', promotable: true);
      h.addMember('C', '_field', 'num?', promotable: true);
      h.addSuperInterfaces('C', (_) => [Type('B'), Type('Object')]);
      h.addSuperInterfaces('B', (_) => [Type('Object')]);
      var x = Var('x');
      h.run([
        declare(x, type: 'B', initializer: expr('B')),
        if_(x.property('_field').eq(nullLiteral), [return_()]),
        checkPromoted(x.property('_field'), 'Object'),
        x.property('_field').checkType('Object'),
        if_(x.isNot('C'), [return_()]),
        checkNotPromoted(x.property('_field')),
        x.property('_field').checkType('num?'),
      ]);
    });

    test('promotion of target does not break field promotion', () {
      h.addMember('B', '_field', 'Object?', promotable: true);
      h.addMember('C', '_field', 'num?', promotable: true);
      h.addSuperInterfaces('C', (_) => [Type('B'), Type('Object')]);
      h.addSuperInterfaces('B', (_) => [Type('Object')]);
      var x = Var('x');
      h.run([
        declare(x, type: 'B', initializer: expr('B')),
        if_(x.property('_field').isNot('int'), [return_()]),
        checkPromoted(x.property('_field'), 'int'),
        x.property('_field').checkType('int'),
        if_(x.isNot('C'), [return_()]),
        checkPromoted(x.property('_field'), 'int'),
        x.property('_field').checkType('int'),
      ]);
    });

    group('promotion after promotion of target:', () {
      // These tests exercise the situation where a property is promoted, then
      // its target is promoted, causing the property's unpromoted type to
      // change, and then the property is promoted again.
      //
      // When the promotion-chain-intersection-join feature is enabled, and the
      // last type in the property's promotion chain isn't a subtype of the
      // property's new unpromoted type, types in the property's promotion
      // chain that the new promoted type is not a strict subtype of are
      // discarded, so that the promotion chain remains valid (each type is a
      // strict subtype of the previous one). See
      // `FlowModel._filterPropertyPromotionChain`.

      void setUpClasses({required String cFieldType}) {
        h.addMember('B', '_field', 'Object?', promotable: true);
        h.addMember('C', '_field', cFieldType, promotable: true);
        h.addSuperInterfaces('C', (_) => [Type('B'), Type('Object')]);
        h.addSuperInterfaces('B', (_) => [Type('Object')]);
      }

      /// Statements that promote `x._field` to [type] (while `x` has type
      /// `B`), then promote `x` to `C`, then promote `x._field` to non-null.
      List<ProtoStatement> promoteFieldThenTargetThenField(
        Var x,
        String type,
      ) => [
        if_(x.property('_field').isNot(type), [return_()]),
        if_(x.isNot('C'), [return_()]),
        if_(x.property('_field').eq(nullLiteral), [return_()]),
      ];

      test('stale promotion discarded', () {
        setUpClasses(cFieldType: 'String?');
        var x = Var('x');
        h.run([
          declare(x, type: 'B', initializer: expr('B')),
          if_(x.property('_field').isNot('num'), [return_()]),
          checkPromotionChain(x.property('_field'), ['num']),
          if_(x.isNot('C'), [return_()]),
          // `num` is not a subtype of `String?`, so the promotion is ignored.
          checkNotPromoted(x.property('_field')),
          x.property('_field').checkType('String?'),
          if_(x.property('_field').eq(nullLiteral), [return_()]),
          checkPromotionChain(x.property('_field'), ['String']),
          checkPromoted(x.property('_field'), 'String'),
          x.property('_field').checkType('String'),
        ]);
      });

      test('stale promotion not discarded when disabled', () {
        h.disablePromotionChainIntersectionJoin();
        setUpClasses(cFieldType: 'String?');
        var x = Var('x');
        h.run([
          declare(x, type: 'B', initializer: expr('B')),
          ...promoteFieldThenTargetThenField(x, 'num'),
          checkPromotionChain(x.property('_field'), ['num', 'String']),
          checkPromoted(x.property('_field'), 'String'),
          x.property('_field').checkType('String'),
        ]);
      });

      test('promotion that is a strict supertype kept', () {
        setUpClasses(cFieldType: 'int?');
        var x = Var('x');
        h.run([
          declare(x, type: 'B', initializer: expr('B')),
          if_(x.property('_field').isNot('num'), [return_()]),
          if_(x.isNot('C'), [return_()]),
          // `num` is not a subtype of `int?`, so the promotion is ignored.
          checkNotPromoted(x.property('_field')),
          x.property('_field').checkType('int?'),
          if_(x.property('_field').eq(nullLiteral), [return_()]),
          // But `int` is a strict subtype of `num`, so `num` is kept.
          checkPromotionChain(x.property('_field'), ['num', 'int']),
          checkPromoted(x.property('_field'), 'int'),
          x.property('_field').checkType('int'),
        ]);
      });

      test('promotion that is a strict supertype survives join', () {
        setUpClasses(cFieldType: 'int?');
        var x = Var('x');
        h.run([
          declare(x, type: 'B', initializer: expr('B')),
          if_(x.property('_field').isNot('num'), [return_()]),
          if_(x.is_('C'), [
            if_(x.property('_field').eq(nullLiteral), [return_()]),
            checkPromotionChain(x.property('_field'), ['num', 'int']),
          ]),
          checkPromotionChain(x.property('_field'), ['num']),
          checkPromoted(x.property('_field'), 'num'),
          x.property('_field').checkType('num'),
        ]);
      });

      group('join is independent of order:', () {
        // In each branch, `x._field` is promoted to some type while `x` has
        // type `B`, then `x` is promoted to `C`, then `x._field` is promoted to
        // `String`. Without filtering, the promotion chains for `x._field` in
        // the two branches would be `[int, String]` and `[num, String]`, which
        // aren't valid promotion chains, and the join algorithm would produce
        // different results depending on the order of the branches.
        void checkJoin(String thenType, String elseType) {
          setUpClasses(cFieldType: 'String?');
          var x = Var('x');
          h.run([
            declare(x, type: 'B', initializer: expr('B')),
            if_(
              expr('bool'),
              promoteFieldThenTargetThenField(x, thenType),
              promoteFieldThenTargetThenField(x, elseType),
            ),
            checkPromotionChain(x.property('_field'), ['String']),
            checkPromoted(x.property('_field'), 'String'),
            x.property('_field').checkType('String'),
          ]);
        }

        test('int then num', () {
          checkJoin('int', 'num');
        });

        test('num then int', () {
          checkJoin('num', 'int');
        });

        // Without filtering, the promotion chains for `x._field` would be
        // `[int, String]` and `[String]`, and the join algorithm would fail to
        // find the common type `String`.
        void checkJoinWithUnpromoted({required bool promoteInThen}) {
          setUpClasses(cFieldType: 'String?');
          var x = Var('x');
          List<ProtoStatement> promoteTargetThenField = [
            if_(x.isNot('C'), [return_()]),
            if_(x.property('_field').eq(nullLiteral), [return_()]),
          ];
          List<ProtoStatement> promoteFieldFirst =
              promoteFieldThenTargetThenField(x, 'int');
          h.run([
            declare(x, type: 'B', initializer: expr('B')),
            if_(
              expr('bool'),
              promoteInThen ? promoteFieldFirst : promoteTargetThenField,
              promoteInThen ? promoteTargetThenField : promoteFieldFirst,
            ),
            checkPromotionChain(x.property('_field'), ['String']),
            checkPromoted(x.property('_field'), 'String'),
            x.property('_field').checkType('String'),
          ]);
        }

        test('promoted before target in then branch only', () {
          checkJoinWithUnpromoted(promoteInThen: true);
        });

        test('promoted before target in else branch only', () {
          checkJoinWithUnpromoted(promoteInThen: false);
        });
      });

      test('stale promotions partially discarded', () {
        setUpClasses(cFieldType: 'String?');
        var x = Var('x');
        h.run([
          declare(x, type: 'B', initializer: expr('B')),
          if_(x.property('_field').isNot('Object'), [return_()]),
          if_(x.property('_field').isNot('int'), [return_()]),
          checkPromotionChain(x.property('_field'), ['Object', 'int']),
          if_(x.isNot('C'), [return_()]),
          // `int` is not a subtype of `String?`, so the promotion is ignored.
          checkPromoted(x.property('_field'), null),
          x.property('_field').checkType('String?'),
          if_(x.property('_field').eq(nullLiteral), [return_()]),
          // `String` is a strict subtype of `Object` but not of `int`, so only
          // `int` is discarded.
          checkPromotionChain(x.property('_field'), ['Object', 'String']),
          checkPromoted(x.property('_field'), 'String'),
        ]);
      });

      group('promotion lost after join:', () {
        // When the promotion-chain-intersection-join feature is enabled,
        // discarding stale promotions can cause promotions to be lost after a
        // join, since a promotion chain can't represent an intersection of
        // unrelated types.
        void setUpUnrelatedInterfaces() {
          h.addSuperInterfaces('E', (_) => [Type('Object')]);
          h.addSuperInterfaces('F', (_) => [Type('Object')]);
          setUpClasses(cFieldType: 'F?');
        }

        List<ProtoStatement> promoteThenJoin(Var x) => [
          declare(x, type: 'B', initializer: expr('B')),
          if_(x.property('_field').isNot('E'), [return_()]),
          if_(x.is_('C').and(x.property('_field').notEq(nullLiteral)), []),
        ];

        test('when enabled', () {
          setUpUnrelatedInterfaces();
          var x = Var('x');
          h.run([
            ...promoteThenJoin(x),
            // Joining `[F]` with `[E]` produces `[]`.
            checkPromotionChain(x.property('_field'), []),
            checkNotPromoted(x.property('_field')),
          ]);
        });

        test('when disabled', () {
          h.disablePromotionChainIntersectionJoin();
          setUpUnrelatedInterfaces();
          var x = Var('x');
          h.run([
            ...promoteThenJoin(x),
            // Joining `[E, F]` with `[E]` produces `[E]`.
            checkPromotionChain(x.property('_field'), ['E']),
            checkPromoted(x.property('_field'), 'E'),
          ]);
        });
      });
    });

    group('pattern promotions of property not filtered:', () {
      // When a pattern promotes a property more than once, the target of the
      // property access hasn't been promoted, so the last type in the
      // property's promotion chain is a subtype of the property's unpromoted
      // type, and the property's promotion chain is not filtered (see
      // `FlowModel._filterPropertyPromotionChain`). Each promotion is computed
      // relative to the property's current type (see
      // `FlowModel._currentTypeForPromotion`), so the promotion chain remains
      // valid. These tests verify that promotions that are valid before the
      // pattern survive joins.
      test('logical-and pattern with unrelated types', () {
        h.addSuperInterfaces('A', (_) => [Type('Object')]);
        h.addSuperInterfaces('B', (_) => [Type('Object')]);
        h.addMember('D', '_field', 'Object?', promotable: true);
        var x = Var('x');
        h.run([
          declare(x, type: 'D', initializer: expr('D')),
          if_(
            expr('bool'),
            [
              if_(x.property('_field').isNot('A'), [return_()]),
            ],
            [
              ifCase(
                x.property('_field'),
                wildcard(type: 'A').and(wildcard(type: 'B')),
                [
                  checkPromotionChain(x.property('_field'), ['A']),
                ],
                [return_()],
              ),
            ],
          ),
          checkPromoted(x.property('_field'), 'A'),
        ]);
      });

      test('logical-and pattern with subtype then supertype', () {
        h.addSuperInterfaces('A', (_) => [Type('Object')]);
        h.addSuperInterfaces('B', (_) => [Type('A'), Type('Object')]);
        h.addMember('D', '_field', 'Object?', promotable: true);
        var x = Var('x');
        h.run(
          [
            declare(x, type: 'D', initializer: expr('D')),
            if_(
              expr('bool'),
              [
                if_(x.property('_field').isNot('B'), [return_()]),
              ],
              [
                ifCase(
                  x.property('_field'),
                  wildcard(type: 'B')
                      .and(wildcard(type: 'A')..errorId = 'WILDCARD'),
                  [
                    checkPromotionChain(x.property('_field'), ['B']),
                  ],
                  [return_()],
                ),
              ],
            ),
            checkPromoted(x.property('_field'), 'B'),
          ],
          expectedErrors: {
            'unnecessaryWildcardPattern(pattern: WILDCARD, '
                'kind: logicalAndPatternOperand)',
          },
        );
      });

      test('switch cases', () {
        h.addMember('D', '_field', 'FutureOr<num>?', promotable: true);
        var x = Var('x');
        h.run([
          declare(x, type: 'D', initializer: expr('D')),
          if_(
            expr('bool'),
            [
              if_(x.property('_field').eq(nullLiteral), [return_()]),
            ],
            [
              switch_(x.property('_field'), [
                nullLiteral.pattern.then([return_()]),
                objectPattern(
                  requiredType: 'Future<num>',
                  fields: [],
                ).then([return_()]),
                default_.then([
                  checkPromotionChain(x.property('_field'), [
                    'FutureOr<num>',
                    'num',
                  ]),
                  break_(),
                ]),
              ]),
            ],
          ),
          checkPromoted(x.property('_field'), 'FutureOr<num>'),
        ]);
      });
    });

    test('field not promotable after outer variable demoted', () {
      h.addMember('B', '_field', 'Object?', promotable: false);
      h.addMember('C', '_field', 'Object?', promotable: true);
      h.addSuperInterfaces('C', (_) => [Type('B'), Type('Object')]);
      h.addSuperInterfaces('B', (_) => [Type('Object')]);
      var x = Var('x');
      h.run([
        declare(x, type: 'B', initializer: expr('B')),
        if_(x.is_('C'), [
          if_(x.property('_field').notEq(nullLiteral), [
            checkPromoted(x.property('_field'), 'Object'),
            x.property('_field').checkType('Object'),
          ]),
        ]),
        if_(x.property('_field').notEq(nullLiteral), [
          checkNotPromoted(x.property('_field')),
          x.property('_field').checkType('Object?'),
        ]),
      ]);
    });

    test('field promotable after outer variable promoted', () {
      h.addMember('B', '_field', 'Object?', promotable: false);
      h.addMember('C', '_field', 'Object?', promotable: true);
      h.addSuperInterfaces('C', (_) => [Type('B'), Type('Object')]);
      h.addSuperInterfaces('B', (_) => [Type('Object')]);
      var x = Var('x');
      h.run([
        declare(x, type: 'B', initializer: expr('B')),
        if_(x.property('_field').notEq(nullLiteral), [
          checkNotPromoted(x.property('_field')),
          x.property('_field').checkType('Object?'),
        ]),
        if_(x.is_('C'), [
          if_(x.property('_field').notEq(nullLiteral), [
            checkPromoted(x.property('_field'), 'Object'),
            x.property('_field').checkType('Object'),
          ]),
        ]),
      ]);
    });

    test('promotion targets properly distinguished', () {
      h.thisType = 'C';
      h.addMember('C', '_field1', 'Object?', promotable: true);
      h.addMember('C', '_field2', 'Object?', promotable: true);
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        declare(y, type: 'C', initializer: expr('C')),
        if_(thisProperty('_field1').isNot('String'), [return_()]),
        if_(this_.property('_field2').isNot('String?'), [return_()]),
        if_(x.property('_field1').isNot('int'), [return_()]),
        if_(y.property('_field1').isNot('double'), [return_()]),
        checkPromoted(thisProperty('_field1'), 'String'),
        thisProperty('_field1').checkType('String'),
        checkPromoted(this_.property('_field1'), 'String'),
        this_.property('_field1').checkType('String'),
        checkPromoted(thisProperty('_field2'), 'String?'),
        thisProperty('_field2').checkType('String?'),
        checkPromoted(this_.property('_field2'), 'String?'),
        this_.property('_field2').checkType('String?'),
        checkPromoted(x.property('_field1'), 'int'),
        x.property('_field1').checkType('int'),
        checkNotPromoted(x.property('_field2')),
        x.property('_field2').checkType('Object?'),
        checkPromoted(y.property('_field1'), 'double'),
        y.property('_field1').checkType('double'),
        checkNotPromoted(y.property('_field2')),
        y.property('_field2').checkType('Object?'),
      ]);
    });

    test('cancelled by write to local var', () {
      h.thisType = 'C';
      h.addMember('C', '_field', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field').isNot('String'), [return_()]),
        checkPromoted(x.property('_field'), 'String'),
        x.property('_field').checkType('String'),
        x.write(expr('C')),
        checkNotPromoted(x.property('_field')),
        x.property('_field').checkType('Object?'),
      ]);
    });

    test('cancelled by write to local var, nested', () {
      h.thisType = 'C';
      h.addMember('C', '_field1', 'D', promotable: true);
      h.addMember('D', '_field2', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field1').property('_field2').isNot('String'), [
          return_(),
        ]),
        checkPromoted(x.property('_field1').property('_field2'), 'String'),
        x.property('_field1').property('_field2').checkType('String'),
        x.write(expr('C')),
        checkNotPromoted(x.property('_field1').property('_field2')),
        x.property('_field1').property('_field2').checkType('Object?'),
      ]);
    });

    test('cancelled by write to local var later in loop', () {
      h.thisType = 'C';
      h.addMember('C', '_field', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field').isNot('String'), [return_()]),
        checkPromoted(x.property('_field'), 'String'),
        x.property('_field').checkType('String'),
        while_(expr('bool'), [
          checkNotPromoted(x.property('_field')),
          x.property('_field').checkType('Object?'),
          x.write(expr('C')),
        ]),
      ]);
    });

    test('cancelled by write to local var later in loop, nested', () {
      h.thisType = 'C';
      h.addMember('C', '_field1', 'D', promotable: true);
      h.addMember('D', '_field2', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field1').property('_field2').isNot('String'), [
          return_(),
        ]),
        checkPromoted(x.property('_field1').property('_field2'), 'String'),
        x.property('_field1').property('_field2').checkType('String'),
        while_(expr('bool'), [
          checkNotPromoted(x.property('_field1').property('_field2')),
          x.property('_field1').property('_field2').checkType('Object?'),
          x.write(expr('C')),
        ]),
      ]);
    });

    test('cancelled by capture of local var', () {
      h.thisType = 'C';
      h.addMember('C', '_field', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field').isNot('String'), [return_()]),
        checkPromoted(x.property('_field'), 'String'),
        x.property('_field').checkType('String'),
        localFunction([x.write(expr('C'))]),
        checkNotPromoted(x.property('_field')),
        x.property('_field').checkType('Object?'),
      ]);
    });

    test('cancelled by capture of local var, nested', () {
      h.thisType = 'C';
      h.addMember('C', '_field1', 'D', promotable: true);
      h.addMember('D', '_field2', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        if_(x.property('_field1').property('_field2').isNot('String'), [
          return_(),
        ]),
        checkPromoted(x.property('_field1').property('_field2'), 'String'),
        x.property('_field1').property('_field2').checkType('String'),
        localFunction([x.write(expr('C'))]),
        checkNotPromoted(x.property('_field1').property('_field2')),
        x.property('_field1').property('_field2').checkType('Object?'),
      ]);
    });

    test('prevented by previous capture of local var', () {
      h.thisType = 'C';
      h.addMember('C', '_field', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        localFunction([x.write(expr('C'))]),
        if_(x.property('_field').isNot('String'), [return_()]),
        checkNotPromoted(x.property('_field')),
        x.property('_field').checkType('Object?'),
      ]);
    });

    test('prevented by previous capture of local var, nested', () {
      h.thisType = 'C';
      h.addMember('C', '_field1', 'D', promotable: true);
      h.addMember('D', '_field2', 'Object?', promotable: true);
      var x = Var('x');
      h.run([
        declare(x, type: 'C', initializer: expr('C')),
        localFunction([x.write(expr('C'))]),
        if_(x.property('_field1').property('_field2').isNot('String'), [
          return_(),
        ]),
        checkNotPromoted(x.property('_field1').property('_field2')),
        x.property('_field1').property('_field2').checkType('Object?'),
      ]);
    });

    test('prevented by non-promotability of target', () {
      h.thisType = 'C';
      h.addMember('C', '_field1', 'D', promotable: false);
      h.addMember('D', '_field2', 'Object?', promotable: true);
      h.run([
        if_(thisProperty('_field1').property('_field2').isNot('String'), [
          return_(),
        ]),
        checkNotPromoted(thisProperty('_field1').property('_field2')),
        thisProperty('_field1').property('_field2').checkType('Object?'),
      ]);
    });

    test('super tracked separately', () {
      // This test verifies that promotion of `this._field` and promotion of
      // `super._field` are tracked separately. This is necessary in case
      // `this._field` overrides `super._field` (and hence the two accesses
      // refer to different underlying fields).
      h.thisType = 'C';
      h.addMember('C', '_field', 'int?', promotable: true);
      h.run([
        if_(thisProperty('_field').notEq(nullLiteral), [
          checkPromoted(thisProperty('_field'), 'int'),
          this_.property('_field').checkType('int'),
          checkNotPromoted(superProperty('_field')),
        ]),
        if_(superProperty('_field').notEq(nullLiteral), [
          checkPromoted(superProperty('_field'), 'int'),
          checkNotPromoted(thisProperty('_field')),
          this_.property('_field').checkType('int?'),
        ]),
      ]);
    });

    group('cascades:', () {
      group('not null-aware:', () {
        test('cascaded access receives the benefit of promotion', () {
          h.addMember('C', '_field', 'Object?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            x.property('_field').as_('int'),
            checkPromoted(x.property('_field'), 'int'),
            x.cascade([
              (v) => v.property('_field').checkType('int'),
              (v) => v.property('_field').checkType('int'),
            ]),
          ]);
        });

        test('field access on cascade expression retains promotion', () {
          h.addMember('C', '_field', 'Object?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            x.property('_field').as_('int'),
            checkPromoted(x.property('_field'), 'int'),
            x
                .cascade([(v) => v.property('_field').checkType('int')])
                .property('_field')
                .checkType('int'),
          ]);
        });

        test('a cascade expression is not promotable', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('int?')),
            x.cascade([(v) => v.invokeMethod('toString', [])]).nonNullAssert,
            checkNotPromoted(x),
          ]);
        });

        test('even a field of an ephemeral object can be promoted', () {
          h.addMember('C', '_field', 'int?', promotable: true);
          h.run([
            expr('C')
                .cascade([
                  (v) => v.property('_field').checkType('int?').nonNullAssert,
                  (v) => v.property('_field').checkType('int'),
                ])
                .property('_field')
                .checkType('int'),
          ]);
        });

        test('even a field of a write captured variable can be promoted', () {
          h.addMember('C', '_field', 'int?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            localFunction([x.write(expr('C'))]),
            x
                .cascade([
                  (v) => v.property('_field').checkType('int?').nonNullAssert,
                  (v) => v.property('_field').checkType('int'),
                ])
                .property('_field')
                .checkType('int'),
          ]);
        });
      });

      group('null-aware:', () {
        test('cascaded access receives the benefit of promotion', () {
          h.addMember('C', '_field', 'Object?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            x.property('_field').as_('int'),
            checkPromoted(x.property('_field'), 'int'),
            x.cascade(isNullAware: true, [
              (v) => v.property('_field').checkType('int'),
              (v) => v.property('_field').checkType('int'),
            ]),
          ]);
        });

        test('field access on cascade expression retains promotion', () {
          h.addMember('C', '_field', 'Object?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            x.property('_field').as_('int'),
            checkPromoted(x.property('_field'), 'int'),
            x
                .cascade(isNullAware: true, [
                  (v) => v.property('_field').checkType('int'),
                ])
                .property('_field')
                .checkType('int'),
          ]);
        });

        test('a cascade expression is not promotable', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('int?')),
            x.cascade(isNullAware: true, [
              (v) => v.invokeMethod('toString', []),
            ]).nonNullAssert,
            checkNotPromoted(x),
          ]);
        });

        test('even a field of an ephemeral object can be promoted', () {
          h.addMember('C', '_field', 'int?', promotable: true);
          h.addSuperInterfaces('C', (_) => [Type('Object')]);
          h.run([
            expr('C?')
                .cascade(isNullAware: true, [
                  (v) => v.property('_field').checkType('int?').nonNullAssert,
                  (v) => v.property('_field').checkType('int'),
                ])
                // But the promotion doesn't survive beyond the cascade
                // expression, because of the implicit control flow join implied
                // by the null-awareness of the cascade. (In principle it would
                // be sound to preserve the promotion, but it's extra work to do
                // so, and it's not clear that there would be enough user
                // benefit to justify the work).
                .nonNullAssert
                .property('_field')
                .checkType('int?'),
          ]);
        });

        test('even a field of a write captured variable can be promoted', () {
          h.addSuperInterfaces('C', (_) => [Type('Object')]);
          h.addMember('C', '_field', 'int?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C?')),
            localFunction([x.write(expr('C?'))]),
            x
                .cascade(isNullAware: true, [
                  (v) => v.property('_field').checkType('int?').nonNullAssert,
                  (v) => v.property('_field').checkType('int'),
                ])
                // But the promotion doesn't survive beyond the cascade
                // expression, because of the implicit control flow join implied
                // by the null-awareness of the cascade. (In principle it would
                // be sound to preserve the promotion, but it's extra work to do
                // so, and it's not clear that there would be enough user
                // benefit to justify the work).
                .nonNullAssert
                .property('_field')
                .checkType('int?'),
          ]);
        });
      });

      test('unstable target', () {
        h.addMember('C', 'd', 'D', promotable: false);
        h.addMember('D', '_i', 'int?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          // The value of `c.d` is cached in a temporary variable, call it `t0`.
          c.property('d').cascade([
            // `t0._i` could be null at this point.
            (t0) => t0.property('_i').checkType('int?'),
            // But now we promote it to non-null
            (t0) => t0.property('_i').nonNullAssert,
            // And the promotion sticks for the duration of the cascade.
            (t0) => t0.property('_i').checkType('int'),
          ]),
          // Now, a new value of `c.d` is computed, and cached in a new
          // temporary variable, call it `t1`.
          c.property('d').cascade([
            // even though `t0._i` was promoted above, `t1._i` could still be
            // null at this point.
            (t1) => t1.property('_i').checkType('int?'),
            // But now we promote it to non-null
            (t1) => t1.property('_i').nonNullAssert,
            // And the promotion sticks for the duration of the cascade.
            (t1) => t1.property('_i').checkType('int'),
          ]),
        ]);
      });
    });

    test('field becomes promotable after type test', () {
      // In this test, `C._property` is not promotable, but `D` extends `C`, and
      // `D._property` is promotable. (This could happen if, for example,
      // `C._property` is an abstract getter, and `D._property` is a final
      // field). If `_property` is type-tested while the type of the target is
      // `C`, but then `_property` is accessed while the type of the target is
      // `D`, no promotion occurs, because the thing that is type tested is
      // non-promotable.
      h.addMember('C', '_property', 'int?', promotable: false);
      h.addMember('D', '_property', 'int?', promotable: true);
      h.addSuperInterfaces('C', (_) => [Type('Object')]);
      h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
      var x = Var('x');
      h.run([
        declare(x, initializer: expr('C')),
        x.property('_property').nonNullAssert,
        x.as_('D'),
        checkNotPromoted(x.property('_property')),
        x.property('_property').nonNullAssert,
        checkPromoted(x.property('_property'), 'int'),
      ]);
    });

    group('Preserved by join:', () {
      test('Property', () {
        h.addMember('C', '_field', 'int?', promotable: true);
        var x = Var('x');
        // Even though the two branches of the "if" assign different values to
        // `x` (and hence the value versions associated with `x._field` in the
        // two branches are different), the promotion is still preserved by the
        // join.
        h.run([
          declare(x, type: 'C'),
          if_(
            expr('bool'),
            [x.write(expr('C')), x.property('_field').nonNullAssert],
            [x.write(expr('C')), x.property('_field').nonNullAssert],
          ),
          checkPromoted(x.property('_field'), 'int'),
        ]);
      });

      test('Property of property', () {
        h.addMember('C', '_i', 'int?', promotable: true);
        h.addMember('D', '_c', 'C', promotable: true);
        var x = Var('x');
        // Even though the two branches of the "if" assign different values to
        // `x` (and hence the value versions associated with `x._c._i` in the
        // two branches are different), the promotion is still preserved by the
        // join.
        h.run([
          declare(x, type: 'D'),
          if_(
            expr('bool'),
            [x.write(expr('D')), x.property('_c').property('_i').nonNullAssert],
            [x.write(expr('D')), x.property('_c').property('_i').nonNullAssert],
          ),
          checkPromoted(x.property('_c').property('_i'), 'int'),
        ]);
      });

      test('Property promoted only in first joined control flow path', () {
        h.addMember('C', '_field', 'int?', promotable: true);
        var x = Var('x');
        // No promotion because the property is only promoted in one control
        // flow path.
        h.run([
          declare(x, type: 'C'),
          if_(
            expr('bool'),
            [x.write(expr('C')), x.property('_field').nonNullAssert],
            [x.write(expr('C')), x.property('_field')],
          ),
          checkNotPromoted(x.property('_field')),
        ]);
      });

      test('Property promoted only in second joined control flow path', () {
        h.addMember('C', '_field', 'int?', promotable: true);
        var x = Var('x');
        // No promotion because the property is only promoted in one control
        // flow path.
        h.run([
          declare(x, type: 'C'),
          if_(
            expr('bool'),
            [x.write(expr('C')), x.property('_field')],
            [x.write(expr('C')), x.property('_field').nonNullAssert],
          ),
          checkNotPromoted(x.property('_field')),
        ]);
      });

      test('Property accessed only in first joined control flow path', () {
        h.addMember('C', '_field', 'int?', promotable: true);
        var x = Var('x');
        // No promotion because the property is only promoted in one control
        // flow path.
        h.run([
          declare(x, type: 'C'),
          if_(
            expr('bool'),
            [x.write(expr('C')), x.property('_field').nonNullAssert],
            [x.write(expr('C'))],
          ),
          checkNotPromoted(x.property('_field')),
        ]);
      });

      test('Property accessed only in second joined control flow path', () {
        h.addMember('C', '_field', 'int?', promotable: true);
        var x = Var('x');
        // No promotion because the property is only promoted in one control
        // flow path.
        h.run([
          declare(x, type: 'C'),
          if_(
            expr('bool'),
            [x.write(expr('C'))],
            [x.write(expr('C')), x.property('_field').nonNullAssert],
          ),
          checkNotPromoted(x.property('_field')),
        ]);
      });
    });

    group('In try/finally:', () {
      // In a try/finally statement, the `finally` clause is analyzed as though
      // the `try` block hasn't executed yet (and any variables written inside
      // the `try` block have been de-promoted), to account for the fact that
      // an exception might occur at any time during the `try` block. However,
      // after the `finally` block is finished, any flow model changes that
      // occurred during the `finally` block are rewound and re-applied to the
      // flow model state after the `try` block, to account for the fact that
      // if the try/finally statement completes normally, it is known that the
      // `try` block executed fully.
      //
      // We need to verify that this rebasing logic handles all the possible
      // ways that field promotion can occur relative to a try/finally
      // statement.

      test('Promoted in try', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          try_([
            checkNotPromoted(c.property('_property')),
            c.property('_property').nonNullAssert,
            checkPromoted(c.property('_property'), 'int'),
          ]).finally_([checkNotPromoted(c.property('_property'))]),
          checkPromoted(c.property('_property'), 'int'),
        ]);
      });

      test('Promoted in try, nested', () {
        h.addMember('C', '_i', 'int?', promotable: true);
        h.addMember('D', '_c', 'C', promotable: true);
        var d = Var('d');
        h.run([
          declare(d, initializer: expr('D')),
          try_([
            checkNotPromoted(d.property('_c').property('_i')),
            d.property('_c').property('_i').nonNullAssert,
            checkPromoted(d.property('_c').property('_i'), 'int'),
          ]).finally_([checkNotPromoted(d.property('_c').property('_i'))]),
          checkPromoted(d.property('_c').property('_i'), 'int'),
        ]);
      });

      test('Promoted before try/finally', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          c.property('_property').nonNullAssert,
          checkPromoted(c.property('_property'), 'int'),
          try_([checkPromoted(c.property('_property'), 'int')])
              .finally_([checkPromoted(c.property('_property'), 'int')]),
          checkPromoted(c.property('_property'), 'int'),
        ]);
      });

      test('Promoted before try/finally and in try', () {
        h.addMember('C', '_property', 'num?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          c.property('_property').nonNullAssert,
          checkPromoted(c.property('_property'), 'num'),
          try_([
            checkPromoted(c.property('_property'), 'num'),
            c.property('_property').as_('int'),
            checkPromoted(c.property('_property'), 'int'),
          ]).finally_([checkPromoted(c.property('_property'), 'num')]),
          checkPromoted(c.property('_property'), 'int'),
        ]);
      });

      group('Promoted in both try and finally:', () {
        test('same type', () {
          h.addMember('C', '_property', 'int?', promotable: true);
          var c = Var('c');
          h.run([
            declare(c, initializer: expr('C')),
            try_([
              checkNotPromoted(c.property('_property')),
              c.property('_property').nonNullAssert,
              checkPromoted(c.property('_property'), 'int'),
            ]).finally_([
              checkNotPromoted(c.property('_property')),
              c.property('_property').nonNullAssert,
              checkPromoted(c.property('_property'), 'int'),
            ]),
            checkPromoted(c.property('_property'), 'int'),
          ]);
        });

        test('finally type is subtype of try type', () {
          h.addMember('C', '_property', 'num?', promotable: true);
          var c = Var('c');
          h.run([
            declare(c, initializer: expr('C')),
            try_([
              checkNotPromoted(c.property('_property')),
              c.property('_property').nonNullAssert,
              checkPromoted(c.property('_property'), 'num'),
            ]).finally_([
              checkNotPromoted(c.property('_property')),
              c.property('_property').as_('int'),
              checkPromoted(c.property('_property'), 'int'),
            ]),
            checkPromoted(c.property('_property'), 'int'),
          ]);
        });

        test('finally type is supertype of try type', () {
          h.addMember('C', '_property', 'num?', promotable: true);
          var c = Var('c');
          h.run([
            declare(c, initializer: expr('C')),
            try_([
              checkNotPromoted(c.property('_property')),
              c.property('_property').as_('int'),
              checkPromoted(c.property('_property'), 'int'),
            ]).finally_([
              checkNotPromoted(c.property('_property')),
              c.property('_property').nonNullAssert,
              checkPromoted(c.property('_property'), 'num'),
            ]),
            checkPromoted(c.property('_property'), 'int'),
          ]);
        });
      });

      test('Promoted in finally', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          try_([checkNotPromoted(c.property('_property'))]).finally_([
            checkNotPromoted(c.property('_property')),
            c.property('_property').nonNullAssert,
            checkPromoted(c.property('_property'), 'int'),
          ]),
          checkPromoted(c.property('_property'), 'int'),
        ]);
      });

      test('Promoted in finally, nested', () {
        h.addMember('C', '_i', 'int?', promotable: true);
        h.addMember('D', '_c', 'C', promotable: true);
        var d = Var('d');
        h.run([
          declare(d, initializer: expr('D')),
          try_([checkNotPromoted(d.property('_c').property('_i'))]).finally_([
            checkNotPromoted(d.property('_c').property('_i')),
            d.property('_c').property('_i').nonNullAssert,
            checkPromoted(d.property('_c').property('_i'), 'int'),
          ]),
          checkPromoted(d.property('_c').property('_i'), 'int'),
        ]);
      });

      test('Promoted before try/finally, assigned in try', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          c.property('_property').nonNullAssert,
          checkPromoted(c.property('_property'), 'int'),
          try_([
            checkPromoted(c.property('_property'), 'int'),
            c.write(expr('C')),
            checkNotPromoted(c.property('_property')),
          ]).finally_([checkNotPromoted(c.property('_property'))]),
          checkNotPromoted(c.property('_property')),
        ]);
      });

      test('Promoted before try/finally, assigned and re-promoted in try', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          c.property('_property').nonNullAssert,
          checkPromoted(c.property('_property'), 'int'),
          try_([
            checkPromoted(c.property('_property'), 'int'),
            c.write(expr('C')),
            c.property('_property').nonNullAssert,
            checkPromoted(c.property('_property'), 'int'),
          ]).finally_([checkNotPromoted(c.property('_property'))]),
          checkPromoted(c.property('_property'), 'int'),
        ]);
      });

      test('Assigned in try, promoted in finally', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          try_([
            // Note: no calls to `checkNotPromoted` here, because we want to
            // trigger the code path where flow analysis doesn't even know about
            // the property until the finally block
            c.write(expr('C')),
          ]).finally_([
            c.property('_property').nonNullAssert,
            checkPromoted(c.property('_property'), 'int'),
          ]),
          checkPromoted(c.property('_property'), 'int'),
        ]);
      });

      test('Assigned in try, promoted in finally, nested', () {
        h.addMember('C', '_i', 'int?', promotable: true);
        h.addMember('D', '_c', 'C', promotable: true);
        var d = Var('d');
        h.run([
          declare(d, initializer: expr('D')),
          try_([
            // Note: no calls to `checkNotPromoted` here, because we want to
            // trigger the code path where flow analysis doesn't even know about
            // the property until the finally block
            d.write(expr('D')),
          ]).finally_([
            d.property('_c').property('_i').nonNullAssert,
            checkPromoted(d.property('_c').property('_i'), 'int'),
          ]),
          checkPromoted(d.property('_c').property('_i'), 'int'),
        ]);
      });

      test('Assigned but not promotable in try, promoted in finally', () {
        h.addMember('C', '_property', 'int?', promotable: false);
        h.addMember('D', '_property', 'int?', promotable: true);
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          try_([
            c.write(expr('C')),
            c.property('_property').nonNullAssert,
            checkNotPromoted(c.property('_property')),
          ]).finally_([
            c.as_('D'),
            c.property('_property').nonNullAssert,
            checkPromoted(c.property('_property'), 'int'),
          ]),
          checkPromoted(c.property('_property'), 'int'),
        ]);
      });

      test('Assigned and promoted in try, promoted to subtype in finally', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          try_([
            checkNotPromoted(c.property('_property')),
            c.write(expr('C')),
            checkNotPromoted(c.property('_property')),
            c.property('_property').as_('num'),
            checkPromoted(c.property('_property'), 'num'),
          ]).finally_([
            c.property('_property').as_('int'),
            checkPromoted(c.property('_property'), 'int'),
          ]),
          checkPromoted(c.property('_property'), 'int'),
        ]);
      });
    });

    group('Via local condition variable:', () {
      group('without intervening promotion:', () {
        // These tests exercise the code path in `FlowModel.rebaseForward` where
        // `this` model (which represents the state captured at the time the
        // condition variable is written) contains a promotion key for the
        // field, but the `base` model (which represents state just prior to
        // reading from the condition variable) doesn't contain any promotion
        // key for the field. Furthermore, since no other promotions occur
        // between writing and reading the condition variable, `rebaseForward`
        // will not create a fresh `FlowModel`; it will simply return `this`
        // model.
        test('using null check', () {
          h.addMember('C', '_field', 'int?', promotable: true);
          var c = Var('c');
          var b = Var('b');
          h.run([
            declare(c, initializer: expr('C')),
            declare(b, initializer: c.property('_field').notEq(nullLiteral)),
            if_(b, [checkPromoted(c.property('_field'), 'int')]),
          ]);
        });

        test('using `is` test', () {
          h.addMember('C', '_field', 'Object', promotable: true);
          h.addSuperInterfaces('C', (_) => [Type('Object')]);
          var c = Var('c');
          var b = Var('b');
          h.run([
            declare(c, initializer: expr('C')),
            declare(b, initializer: c.property('_field').is_('int')),
            if_(b, [checkPromoted(c.property('_field'), 'int')]),
          ]);
        });
      });

      group('with intervening related promotion:', () {
        // These tests exercise the code path in `FlowModel.rebaseForward` where
        // `this` model (which represents the state captured at the time the
        // condition variable is written) and the `base` model (which represents
        // state just prior to reading from the condition variable) both contain
        // a promotion key for the field.
        test('using null check', () {
          h.addMember('C', '_field', 'int?', promotable: true);
          var c = Var('c');
          var b = Var('b');
          h.run([
            declare(c, initializer: expr('C')),
            declare(b, initializer: c.property('_field').notEq(nullLiteral)),
            if_(c.property('_field').notEq(nullLiteral), [
              checkPromoted(c.property('_field'), 'int'),
            ]),
            if_(b, [checkPromoted(c.property('_field'), 'int')]),
          ]);
        });

        test('using `is` test', () {
          h.addMember('C', '_field', 'Object', promotable: true);
          h.addSuperInterfaces('C', (_) => [Type('Object')]);
          var c = Var('c');
          var b = Var('b');
          h.run([
            declare(c, initializer: expr('C')),
            declare(b, initializer: c.property('_field').is_('int')),
            if_(c.property('_field').is_('int'), [
              checkPromoted(c.property('_field'), 'int'),
            ]),
            if_(b, [checkPromoted(c.property('_field'), 'int')]),
          ]);
        });
      });

      group('with intervening unrelated promotion:', () {
        // These tests exercise the code path in `FlowModel.rebaseForward` where
        // `this` model (which represents the state captured at the time the
        // condition variable is written) contains a promotion key for the
        // field, but the `base` model (which represents state just prior to
        // reading from the condition variable) doesn't contain any promotion
        // key for the field. Since a different variable is promoted in between
        // writing and reading the condition variable, `rebaseForward` will be
        // forced to create a fresh `FlowModel`; it will not be able to simply
        // return `this` model.
        test('using null check', () {
          h.addMember('C', '_field', 'int?', promotable: true);
          var c = Var('c');
          var unrelated = Var('unrelated');
          var b = Var('b');
          h.run([
            declare(c, initializer: expr('C')),
            declare(unrelated, initializer: expr('int?')),
            declare(b, initializer: c.property('_field').notEq(nullLiteral)),
            unrelated.nonNullAssert,
            if_(b, [checkPromoted(c.property('_field'), 'int')]),
          ]);
        });

        test('using `is` test', () {
          h.addMember('C', '_field', 'Object', promotable: true);
          h.addSuperInterfaces('C', (_) => [Type('Object')]);
          var c = Var('c');
          var unrelated = Var('unrelated');
          var b = Var('b');
          h.run([
            declare(c, initializer: expr('C')),
            declare(unrelated, initializer: expr('int?')),
            declare(b, initializer: c.property('_field').is_('int')),
            unrelated.nonNullAssert,
            if_(b, [checkPromoted(c.property('_field'), 'int')]),
          ]);
        });
      });

      group('disabled by intervening assignment:', () {
        test('using null check', () {
          h.addMember('C', '_field', 'int?', promotable: true);
          var c = Var('c');
          var b = Var('b');
          h.run([
            declare(c, initializer: expr('C')),
            declare(b, initializer: c.property('_field').notEq(nullLiteral)),
            if_(c.property('_field').notEq(nullLiteral), [
              checkPromoted(c.property('_field'), 'int'),
            ]),
            c.write(expr('C')),
            if_(b, [checkNotPromoted(c.property('_field'))]),
          ]);
        });

        test('using `is` test', () {
          h.addMember('C', '_field', 'Object', promotable: true);
          h.addSuperInterfaces('C', (_) => [Type('Object')]);
          var c = Var('c');
          var b = Var('b');
          h.run([
            declare(c, initializer: expr('C')),
            declare(b, initializer: c.property('_field').is_('int')),
            if_(c.property('_field').is_('int'), [
              checkPromoted(c.property('_field'), 'int'),
            ]),
            c.write(expr('C')),
            if_(b, [checkNotPromoted(c.property('_field'))]),
          ]);
        });
      });
    });

    group('And list pattern:', () {
      test('No promotion from element subpattern', () {
        // Equivalent Dart code:
        //     f(C c) {
        //       if (c._property case [int _]) {
        //         // `c._property` is a `List<Object?>`, but nothing is known
        //         // about it beyond that; in particular it is *not* an `int`.
        //       }
        //     }
        h.addMember('C', '_property', 'Object?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(
            c.property('_property'),
            listPattern([wildcard(type: 'int')], elementType: 'Object?'),
            [checkPromoted(c.property('_property'), 'List<Object?>')],
          ),
        ]);
      });

      test('No promotion from element subpattern null assert', () {
        // Equivalent Dart code:
        //     f(C c) {
        //       if (c._property case [_!]) {
        //         // `c._property` is a `List<Object?>`; the null assert
        //         // applies to the list element, not to `c._property`.
        //       }
        //     }
        h.addMember('C', '_property', 'Object?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(
            c.property('_property'),
            listPattern([wildcard().nullAssert], elementType: 'Object?'),
            [checkPromoted(c.property('_property'), 'List<Object?>')],
          ),
        ]);
      });

      test('Scrutinee restored after list pattern', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<int>?')),
          ifCase(
            x,
            listPattern([wildcard(type: 'int')], elementType: 'int').or(
              // After visiting the list pattern, the scrutinee should now be
              // restored to point to `x`, so this null check should promote
              // `x` to `List<int>`.
              wildcard().nullCheck,
            ),
            [checkPromoted(x, 'List<int>')],
          ),
        ]);
      });
    });

    group('And map pattern:', () {
      test('No promotion from value subpattern', () {
        // Equivalent Dart code:
        //     f(C c) {
        //       if (c._property case {0: int _}) {
        //         // `c._property` is a `Map<Object?, Object?>`, but nothing is
        //         // known about it beyond that.
        //       }
        //     }
        h.addMember('C', '_property', 'Object?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(
            c.property('_property'),
            mapPattern([mapPatternEntry(intLiteral(0), wildcard(type: 'int'))]),
            [checkPromoted(c.property('_property'), 'Map<Object?, Object?>')],
          ),
        ]);
      });
    });

    group('And object pattern:', () {
      test('Promotion via object promotion', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        h.addDownwardInfer(name: 'C', context: 'C', result: 'C');
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('C')),
          ifCase(
            x,
            objectPattern(
              requiredType: 'C',
              fields: [wildcard().nullCheck.recordField('_property')],
            ),
            [checkPromoted(x.property('_property'), 'int')],
            [checkNotPromoted(x.property('_property'))],
          ),
        ]);
      });

      test('Scrutinee restored after object pattern', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        h.addDownwardInfer(name: 'C', context: 'C?', result: 'C');
        h.addSuperInterfaces('C', (_) => [Type('Object')]);
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('C?')),
          ifCase(
            x,
            objectPattern(
              requiredType: 'C',
              fields: [wildcard().nullCheck.recordField('_property')],
            ).or(
              // After visiting the object pattern, the scrutinee should now
              // be restored to point to the `x`, so this null check should
              // promote `x` to `C`.
              wildcard().nullCheck,
            ),
            [checkPromoted(x, 'C')],
            [checkNotPromoted(x)],
          ),
        ]);
      });

      test('Subpattern matched value type accounts for previous promotion', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        h.addDownwardInfer(name: 'C', context: 'C', result: 'C');
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, initializer: expr('C')),
          x.property('_property').nonNullAssert,
          checkPromoted(x.property('_property'), 'int'),
          ifCase(
            x,
            objectPattern(
              requiredType: 'C',
              fields: [
                y.pattern(expectInferredType: 'int').recordField('_property'),
              ],
            ),
            [],
          ),
        ]);
      });
    });

    group('non promotion reasons:', () {
      test('inherent reason', () {
        // It's only necessary to test one of the inherent reasons, because flow
        // analysis just passes it through.
        h.thisType = 'C';
        h.addMember(
          'C',
          '_field',
          'Object?',
          whyNotPromotable: PropertyNonPromotabilityReason.isNotFinal,
        );
        h.run([
          if_(thisProperty('_field').eq(nullLiteral), [return_()]),
          thisProperty('_field').whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('Object')]));
            var nonPromotionReason =
                reasons.values.single as PropertyNotPromotedForInherentReason;
            expect(
              nonPromotionReason.whyNotPromotable,
              PropertyNonPromotabilityReason.isNotFinal,
            );
          }),
        ]);
      });

      test('due to conflict', () {
        h.thisType = 'C';
        h.addMember('C', '_field', 'Object?', whyNotPromotable: null);
        h.run([
          if_(thisProperty('_field').eq(nullLiteral), [return_()]),
          thisProperty('_field').whyNotPromoted((reasons) {
            expect(reasons.keys, unorderedEquals([Type('Object')]));
            var nonPromotionReason =
                reasons.values.single
                    as PropertyNotPromotedForNonInherentReason;
            expect(nonPromotionReason.fieldPromotionEnabled, true);
          }),
        ]);
      });
    });

    group('and equality:', () {
      test('promoted type accounted for on LHS', () {
        // Flow analysis understands when an `if` test is guaranteed to succeed
        // (or fail) based on the static types of the LHS and RHS. Make sure
        // this works when the LHS or RHS is a property reference.
        h.addMember('C', 'f', 'Object?', promotable: true);
        h.thisType = 'C';
        h.run([
          if_(thisProperty('f').isNot('Null'), [return_()]),
          checkPromoted(thisProperty('f'), 'Null'),
          if_(
            thisProperty('f').eq(nullLiteral),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('promoted type accounted for on RHS', () {
        // Flow analysis understands when an `if` test is guaranteed to succeed
        // (or fail) based on the static types of the LHS and RHS. Make sure
        // this works when the LHS or RHS is a property reference.
        h.addMember('C', 'f', 'Object?', promotable: true);
        h.thisType = 'C';
        h.run([
          if_(thisProperty('f').isNot('Null'), [return_()]),
          checkPromoted(thisProperty('f'), 'Null'),
          if_(
            nullLiteral.eq(thisProperty('f')),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });
  });

  group('Patterns:', () {
    group('Scrutinee promoted relative to its current type:', () {
      // When a pattern promotes its scrutinee more than once (e.g. in a
      // logical-and pattern, or in successive `switch` cases), the reference
      // used to promote the scrutinee is created when the pattern begins, so
      // its type doesn't reflect promotions made by earlier subpatterns or
      // cases. When the promotion-chain-intersection-join feature is enabled,
      // each promotion is computed relative to the scrutinee's current type
      // instead (see `FlowModel._currentTypeForPromotion`), as it would be for
      // an equivalent sequence of `is` checks, so the promotion chain remains
      // valid. When the feature is disabled, each promotion is computed
      // relative to the scrutinee's type before the pattern. See
      // https://github.com/dart-lang/sdk/issues/64812.
      for (var property in [false, true]) {
        group(property ? 'Property:' : 'Variable:', () {
          late Var x;

          setUp(() {
            x = Var('x');
          });

          /// Statements declaring `x`, so that the scrutinee (see [scrutinee])
          /// has static type [type].
          List<ProtoStatement> declareScrutinee(String type) {
            if (property) {
              h.addMember('D', '_field', type, promotable: true);
              return [declare(x, type: 'D', initializer: expr('D'))];
            } else {
              return [declare(x, type: type, initializer: expr(type))];
            }
          }

          /// The scrutinee: either `x` or `x._field`.
          ProtoExpression scrutinee() => property ? x.property('_field') : x;

          /// The scrutinee, as a [Promotable].
          Promotable promotable() => property ? x.property('_field') : x;

          for (var enabled in [true, false]) {
            group(enabled ? 'When enabled:' : 'When disabled:', () {
              setUp(() {
                if (!enabled) h.disablePromotionChainIntersectionJoin();
              });

              test('Logical-and pattern with unrelated types', () {
                h.addSuperInterfaces('A', (_) => [Type('Object')]);
                h.addSuperInterfaces('B', (_) => [Type('Object')]);
                h.run([
                  ...declareScrutinee('Object?'),
                  ifCase(
                    scrutinee(),
                    wildcard(type: 'A').and(wildcard(type: 'B')),
                    [
                      // `B` isn't a subtype of `A`, so when enabled, the
                      // second promotion doesn't happen.
                      checkPromotionChain(
                        promotable(),
                        enabled ? ['A'] : ['A', 'B'],
                      ),
                    ],
                  ),
                ]);
              });

              test('Logical-and pattern with subtype then supertype', () {
                h.addSuperInterfaces('A', (_) => [Type('Object')]);
                h.addSuperInterfaces('B', (_) => [Type('A'), Type('Object')]);
                h.run(
                  [
                    ...declareScrutinee('Object?'),
                    ifCase(
                      scrutinee(),
                      wildcard(type: 'B')
                          .and(wildcard(type: 'A')..errorId = 'WILDCARD'),
                      [
                        // `A` isn't a subtype of `B`, so when enabled, the
                        // second promotion doesn't happen, and the scrutinee
                        // remains promoted to `B`.
                        checkPromotionChain(
                          promotable(),
                          enabled ? ['B'] : ['B', 'A'],
                        ),
                        checkPromoted(promotable(), enabled ? 'B' : 'A'),
                      ],
                    ),
                  ],
                  expectedErrors: {
                    'unnecessaryWildcardPattern(pattern: WILDCARD, '
                        'kind: logicalAndPatternOperand)',
                  },
                );
              });

              test('Switch cases', () {
                h.run([
                  ...declareScrutinee('FutureOr<num>?'),
                  switch_(scrutinee(), [
                    nullLiteral.pattern.then([return_()]),
                    objectPattern(
                      requiredType: 'Future<num>',
                      fields: [],
                    ).then([return_()]),
                    default_.then([
                      // The first case promotes the scrutinee to
                      // `FutureOr<num>`. When enabled, the second case factors
                      // `Future<num>` out of `FutureOr<num>`, producing `num`;
                      // when disabled, it factors it out of `FutureOr<num>?`,
                      // producing `num?`.
                      checkPromotionChain(
                        promotable(),
                        enabled
                            ? ['FutureOr<num>', 'num']
                            : ['FutureOr<num>', 'num?'],
                      ),
                      break_(),
                    ]),
                  ]),
                ]);
              });

              group('Guard promotes scrutinee:', () {
                // A guard can promote the scrutinee, but not the matched value,
                // so the scrutinee's current type can be more precise than the
                // matched value's. In these tests, when the first case's guard
                // is false, the scrutinee is promoted to `B`. So when enabled,
                // the second case's type test (`A _`) can't fail for the
                // scrutinee. But exhaustiveness analysis ignores guards, so
                // the code after it is still considered reachable, based on
                // the matched value's type (`Object?`).
                setUp(() {
                  h.addSuperInterfaces('A', (_) => [Type('Object')]);
                  h.addSuperInterfaces('B', (_) => [Type('A'), Type('Object')]);
                });

                test('Switch statement', () {
                  h.run([
                    ...declareScrutinee('Object?'),
                    switch_(scrutinee(), [
                      wildcard().when(scrutinee().isNot('B')).then([return_()]),
                      wildcard(type: 'A').then([return_()]),
                      default_.then([
                        checkReachable(true),
                        checkPromotionChain(promotable(), ['B']),
                        break_(),
                      ]),
                    ]),
                  ]);
                });

                test('Switch expression', () {
                  h.run([
                    ...declareScrutinee('Object?'),
                    switchExpr(scrutinee(), [
                      wildcard()
                          .when(scrutinee().isNot('B'))
                          .thenExpr(intLiteral(0)),
                      wildcard(type: 'A').thenExpr(intLiteral(1)),
                      wildcard().thenExpr(
                        second(checkReachable(true), intLiteral(2)),
                      ),
                    ]),
                  ]);
                });

                test('Null check pattern', () {
                  h.run([
                    ...declareScrutinee('Object?'),
                    switch_(scrutinee(), [
                      wildcard().when(scrutinee().isNot('int?')).then([
                        return_(),
                      ]),
                      wildcard().nullCheck.then([
                        // When enabled, the null check promotes the
                        // scrutinee's current type (`int?`, from the guard) to
                        // `int`; when disabled, it promotes the scrutinee's
                        // type before the pattern (`Object?`) to `Object`.
                        checkPromoted(promotable(), enabled ? 'int' : 'Object'),
                        break_(),
                      ]),
                    ]),
                  ]);
                });
              });
            });
          }

          group('Join is independent of order:', () {
            // In each branch, the scrutinee is promoted to `B` or `A` (where
            // `B` is a subtype of `A`) and then to `C` (which is unrelated to
            // both). Since `C` isn't a subtype of `A` or `B`, the second
            // promotion doesn't happen, so the promotion chains are `[B]` and
            // `[A]`, and their join is `[]`, regardless of the order of the
            // branches. (Previously, the promotion chains were `[B, C]` and
            // `[A, C]`, and their join was `[C]` in one order and `[]` in the
            // other.)
            void checkJoin(String thenType, String elseType) {
              h.addSuperInterfaces('A', (_) => [Type('Object')]);
              h.addSuperInterfaces('B', (_) => [Type('A'), Type('Object')]);
              h.addSuperInterfaces('C', (_) => [Type('Object')]);
              h.run([
                ...declareScrutinee('Object?'),
                if_(
                  expr('bool'),
                  [
                    ifCase(
                      scrutinee(),
                      wildcard(type: thenType).and(wildcard(type: 'C')),
                      [],
                      [return_()],
                    ),
                  ],
                  [
                    ifCase(
                      scrutinee(),
                      wildcard(type: elseType).and(wildcard(type: 'C')),
                      [],
                      [return_()],
                    ),
                  ],
                ),
                checkPromotionChain(promotable(), []),
                checkNotPromoted(promotable()),
              ]);
            }

            test('B then A', () {
              checkJoin('B', 'A');
            });

            test('A then B', () {
              checkJoin('A', 'B');
            });
          });
        });
      }

      for (var enabled in [true, false]) {
        group(enabled ? 'When enabled:' : 'When disabled:', () {
          setUp(() {
            if (!enabled) h.disablePromotionChainIntersectionJoin();
          });

          test('This', () {
            h.thisType = 'Object';
            h.addSuperInterfaces('A', (_) => [Type('Object')]);
            h.addSuperInterfaces('B', (_) => [Type('A'), Type('Object')]);
            h.run(
              [
                ifCase(
                  this_,
                  wildcard(type: 'B')
                      .and(wildcard(type: 'A')..errorId = 'WILDCARD'),
                  [
                    // When enabled, `A` isn't a subtype of `B` (the current
                    // type of `this`), so the second promotion doesn't
                    // happen.
                    checkPromotionChain(this_, enabled ? ['B'] : ['A']),
                    checkPromoted(this_, enabled ? 'B' : 'A'),
                  ],
                ),
              ],
              expectedErrors: {
                'unnecessaryWildcardPattern(pattern: WILDCARD, '
                    'kind: logicalAndPatternOperand)',
              },
            );
          });

          test('Property whose target is promoted by a guard', () {
            // The scrutinee's reference records the unpromoted type of
            // `x._f` when `x` has type `D` (`Object?`). The guard promotes
            // `x` to `E`, so a fresh `x._f` would have unpromoted type `num?`
            // instead, but the scrutinee's reference isn't updated. The
            // promotions are still computed relative to the property's last
            // promoted type (`Object`, from the first case), which is sound,
            // and the promotion chain remains valid.
            h.addSuperInterfaces('D', (_) => [Type('Object')]);
            h.addSuperInterfaces('E', (_) => [Type('D'), Type('Object')]);
            h.addMember('D', '_f', 'Object?', promotable: true);
            h.addMember('E', '_f', 'num?', promotable: true);
            var x = Var('x');
            h.run([
              declare(x, type: 'D', initializer: expr('D')),
              switch_(x.property('_f'), [
                nullLiteral.pattern.then([return_()]),
                wildcard().when(x.isNot('E')).then([return_()]),
                wildcard(type: 'int').then([
                  checkPromoted(x, 'E'),
                  checkPromotionChain(x.property('_f'), ['Object', 'int']),
                  checkPromoted(x.property('_f'), 'int'),
                  break_(),
                ]),
              ]),
            ]);
          });
        });
      }
    });

    group('Assignment:', () {
      group('Demotion', () {
        test('Demoting', () {
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            x.nonNullAssert,
            checkPromoted(x, 'int'),
            x.pattern().assign(expr('int?')),
            checkNotPromoted(x),
          ]);
        });

        test('Non-demoting', () {
          var x = Var('x');
          h.run([
            declare(x, type: 'num?'),
            x.nonNullAssert,
            checkPromoted(x, 'num'),
            x.pattern().assign(expr('int')),
            checkPromoted(x, 'num'),
          ]);
        });
      });

      group('Schema:', () {
        test('Not promoted', () {
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            x.pattern().assign(expr('int').checkSchema('int?')),
          ]);
        });

        test('Promoted', () {
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            x.nonNullAssert,
            checkPromoted(x, 'int'),
            x.pattern().assign(expr('int').checkSchema('int')),
          ]);
        });
      });

      group('Promotion:', () {
        test('Type of interest', () {
          var x = Var('x');
          h.run([
            declare(x, type: 'num'),
            if_(x.is_('int'), []),
            checkNotPromoted(x),
            x.pattern().assign(expr('int')),
            checkPromoted(x, 'int'),
          ]);
        });

        test('Not a type of interest', () {
          var x = Var('x');
          h.run([
            declare(x, type: 'num'),
            x.pattern().assign(expr('int')),
            checkNotPromoted(x),
          ]);
        });

        test('Promotes matched value', () {
          // The code below is equivalent to:
          //     int x;
          //     (x && _!) = ... as dynamic;
          // There should be an "unnecessary !" warning, because the `x` pattern
          // implicitly promotes the matched value to type `int`.
          var x = Var('x');
          h.run(
            [
              declare(x, type: 'int'),
              x
                  .pattern()
                  .and(wildcard().nullAssert..errorId = 'NULLASSERT')
                  .assign(expr('dynamic')),
            ],
            expectedErrors: {
              'matchedTypeIsStrictlyNonNullable(pattern: NULLASSERT, '
                  'matchedType: int)',
            },
          );
        });

        test('Does not promote scrutinee', () {
          // The code below is equivalent to:
          //     int x;
          //     dynamic y = ...;
          //     (x && _) = y;
          //     // y is *not* promoted to `int`.
          // Although the assignment to `x` performs an implicit downcast, we
          // don't promote `y` because patterns in irrefutable contexts don't
          // trigger scrutinee promotion.
          var x = Var('x');
          var y = Var('y');
          h.run(
            [
              declare(x, type: 'int'),
              declare(y, initializer: expr('dynamic')),
              x.pattern().and(wildcard()..errorId = 'WILDCARD').assign(y),
              checkNotPromoted(y),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });
      });

      test('Definite assignment', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int'),
          checkAssigned(x, false),
          x.pattern().assign(expr('int')),
          checkAssigned(x, true),
        ]);
      });

      group('Boolean condition:', () {
        test('As main pattern', () {
          var b = Var('b');
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            declare(b, type: 'bool'),
            b.pattern().assign(x.notEq(nullLiteral)),
            if_(b, [
              // `x` is promoted because `b` is known to equal `x != null`.
              checkPromoted(x, 'int'),
            ]),
          ]);
        });

        test('As parenthesized pattern', () {
          var b = Var('b');
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            declare(b, type: 'bool'),
            b.pattern().parenthesized.assign(x.notEq(nullLiteral)),
            if_(b, [
              // `x` is promoted because `b` is known to equal `x != null`.
              checkPromoted(x, 'int'),
            ]),
          ]);
        });

        test('As subpattern', () {
          h.addMember('bool', 'foo', 'bool');
          var b = Var('b');
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            declare(b, type: 'bool'),
            objectPattern(
              requiredType: 'bool',
              fields: [b.pattern().recordField('foo')],
            ).assign(x.notEq(nullLiteral)),
            if_(b, [
              // Even though the RHS of the pattern is `x != null`, `x` is not
              // promoted because the pattern for `b` is in a subpattern
              // position.
              checkNotPromoted(x),
            ]),
          ]);
        });
      });

      group('Demonstrated type:', () {
        test('Subtype of matched value type', () {
          var x = Var('x');
          var y = Var('y');
          h.run(
            [
              declare(x, initializer: expr('(dynamic,)')),
              declare(y, type: 'int'),
              recordPattern([y.pattern().recordField()])
                  .and(
                    wildcard(expectInferredType: '(int,)')
                      ..errorId = 'WILDCARD',
                  )
                  .assign(x),
              checkNotPromoted(x),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('Supertype of matched value type', () {
          var x = Var('x');
          var y = Var('y');
          h.run(
            [
              declare(x, initializer: expr('(int,)')),
              declare(y, type: 'num'),
              recordPattern([y.pattern().recordField()])
                  .and(
                    wildcard(expectInferredType: '(int,)')
                      ..errorId = 'WILDCARD',
                  )
                  .assign(x),
              checkNotPromoted(x),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });
      });
    });

    group('Cast pattern:', () {
      test('Subtype', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object?'),
          ifCase(x, wildcard(expectInferredType: 'String').as_('String'), [
            checkPromoted(x, 'String'),
          ]),
        ]);
      });

      test('Supertype', () {
        var x = Var('x');
        h.run(
          [
            declare(x, type: 'num'),
            ifCase(
              x,
              wildcard(expectInferredType: 'Object').as_('Object')
                ..errorId = 'PATTERN',
              [checkNotPromoted(x)],
            ),
          ],
          expectedErrors: {
            'matchedTypeIsSubtypeOfRequired(pattern: PATTERN, '
                'matchedType: num, requiredType: Object)',
          },
        );
      });

      test('Unrelated type', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'num'),
          ifCase(x, wildcard(expectInferredType: 'String').as_('String'), [
            checkNotPromoted(x),
          ]),
        ]);
      });

      test('Inner promotions have no effect', () {
        var x = Var('x');
        h.run(
          [
            declare(x, type: 'Object?'),
            ifCase(
              x,
              objectPattern(requiredType: 'int', fields: [])
                  .as_('num')
                  .and(
                    wildcard(expectInferredType: 'num')..errorId = 'WILDCARD',
                  ),
              [checkPromoted(x, 'num')],
            ),
          ],
          expectedErrors: {
            'unnecessaryWildcardPattern(pattern: WILDCARD, '
                'kind: logicalAndPatternOperand)',
          },
        );
      });

      test('Match failure unreachable', () {
        // Cast patterns don't fail; they throw exceptions.  So the "match
        // failure" code path should be unreachable.
        h.run([
          ifCase(
            expr('Object?'),
            wildcard().as_('int'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        h.run(
          [
            declare(x, initializer: expr('Object?')),
            ifCase(
              x,
              wildcard()
                  .as_('int')
                  .and(wildcard().as_('num')..errorId = 'AS_NUM')
                  .and(y.pattern(expectInferredType: 'int')),
              [checkPromoted(x, 'int')],
            ),
          ],
          expectedErrors: {
            'matchedTypeIsSubtypeOfRequired(pattern: AS_NUM, matchedType: int, '
                'requiredType: num)',
          },
        );
      });

      group('Demonstrated type:', () {
        test('Subtype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(x, recordPattern([wildcard().as_('int').recordField()]), [
              checkPromoted(x, '(int,)'),
            ]),
          ]);
        });

        test('Supertype of matched value type', () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('(num,)')),
              ifCase(
                x,
                recordPattern([
                  (wildcard().as_('Object')..errorId = 'CAST').recordField(),
                ]),
                [checkNotPromoted(x)],
              ),
            ],
            expectedErrors: {
              'matchedTypeIsSubtypeOfRequired(pattern: CAST, matchedType: num, '
                  'requiredType: Object)',
            },
          );
        });

        test('Unrelated to matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(x, recordPattern([wildcard().as_('String').recordField()]), [
              checkNotPromoted(x),
            ]),
          ]);
        });
      });

      test('Error type does not trigger unnecessary cast warning', () {
        h.run([ifCase(expr('int'), wildcard().as_('error'), [])]);
      });

      test('Promotable property', () {
        h.addMember('C', '_property', 'int?', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), wildcard().as_('int'), [
            checkPromoted(c.property('_property'), 'int'),
          ]),
        ]);
      });

      test('Promotable property, target changed', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          switch_(c.property('_property'), [
            wildcard().as_('num').when(expr('bool')).then([
              checkPromoted(c.property('_property'), 'num'),
            ]),
            wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
              break_(),
            ]),
            wildcard().as_('int').then([
              checkNotPromoted(c.property('_property')),
            ]),
          ]),
        ]);
      });

      test('Non-promotable property', () {
        h.addMember('C', '_property', 'int?', promotable: false);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), wildcard().as_('int'), [
            checkNotPromoted(c.property('_property')),
          ]),
        ]);
      });
    });

    group('Constant pattern:', () {
      test('Guaranteed match due to Null type', () {
        h.run([
          ifCase(
            expr('Null'),
            nullLiteral.pattern,
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test(
        'Not guaranteed to match due to Null type with old language version',
        () {
          h.disablePatterns();
          h.run([
            switch_(expr('Null'), [
              nullLiteral.pattern.then([checkReachable(true), break_()]),
              default_.then([checkReachable(true), break_()]),
            ], isLegacyExhaustive: true),
          ]);
        },
      );

      test('In the general case, may or may not match', () {
        h.run([
          ifCase(
            expr('Object?'),
            intLiteral(0).pattern,
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('Null pattern promotes unchanged scrutinee', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('int?')),
          ifCase(
            x,
            nullLiteral.pattern,
            [checkReachable(true), checkNotPromoted(x)],
            [checkReachable(true), checkPromoted(x, 'int')],
          ),
        ]);
      });

      test(
        "Null pattern doesn't promote scrutinee with old language version",
        () {
          h.disablePatterns();
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('int?')),
            switch_(x, [
              nullLiteral.pattern.then([
                checkReachable(true),
                checkNotPromoted(x),
                break_(),
              ]),
              default_.then([
                checkReachable(true),
                checkNotPromoted(x),
                break_(),
              ]),
            ], isLegacyExhaustive: true),
          ]);
        },
      );

      test("Null pattern doesn't promote changed scrutinee", () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('int?')),
          switch_(x, [
            wildcard().when(second(x.write(expr('int?')), expr('bool'))).then([
              break_(),
            ]),
            nullLiteral.pattern.then([
              checkReachable(true),
              checkNotPromoted(x),
            ]),
            wildcard(expectInferredType: 'int')
                .then([checkReachable(true), checkNotPromoted(x)]),
          ]),
        ]);
      });

      test('Null pattern promotes matched pattern var', () {
        h.run([
          ifCase(
            expr('int?'),
            nullLiteral.pattern.or(wildcard(expectInferredType: 'int')),
            [],
          ),
        ]);
      });

      test('Demonstrated type', () {
        // The demonstrated type of a constant pattern is the matched value
        // type.  We don't want to promote to the constant type because doing so
        // might be unsound if the user overrides `operator==`.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('(Object,)')),
          ifCase(x, recordPattern([intLiteral(1).pattern.recordField()]), [
            checkNotPromoted(x),
          ]),
        ]);
      });
    });

    group('For-in statement:', () {
      test('does not promote iterable', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<dynamic>')),
          patternForIn(wildcard(type: 'int'), x, []),
          checkNotPromoted(x),
        ]);
      });

      test(
        'reachable after the loop even if matching makes flow unreachable',
        () {
          // If the iterable is empty, the pattern is never matched, so the code
          // after the loop is reachable (see
          // https://github.com/dart-lang/sdk/issues/64689).
          h.run([
            patternForIn(wildcard().nullAssert, expr('List<Null>'), [
              checkReachable(false),
            ]),
            checkReachable(true),
          ]);
        },
      );

      test('pattern variable written in a later closure: not promoted', () {
        // The loop's conservative join applies to the pattern's variables, so
        // a pattern variable that a closure anywhere in the loop writes is
        // write captured on entry to the body. This isn't necessary for
        // soundness, since each iteration gets fresh copies of the pattern's
        // variables; it replicates the demotions of previously shipped
        // versions of Dart, to reduce users' migration cost.
        var x = Var('x');
        h.run([
          patternForIn(x.pattern(), expr('List<Object?>'), [
            x.as_('int'),
            checkNotPromoted(x),
            localFunction([x.write(expr('Object?'))]),
          ]),
        ]);
      });

      test('pattern variable written in the body: promotion from matching '
          'discarded on entry', () {
        // Matching `int? x` against `int` promotes `x` to `int`. The loop's
        // conservative join applies to the pattern's variables, so since `x`
        // is written in the loop, the promotion is discarded on entry to the
        // body. As with write capture (see above), this isn't necessary for
        // soundness; it replicates the demotions of previously shipped
        // versions of Dart, to reduce users' migration cost.
        var x = Var('x');
        h.run([
          patternForIn(x.pattern(type: 'int?'), expr('List<int>'), [
            checkNotPromoted(x),
            x.write(nullLiteral),
          ]),
        ]);
      });

      test('outer variable written in the body: demoted on entry and after '
          'the loop', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          x.as_('int'),
          checkPromoted(x, 'int'),
          patternForIn(wildcard(), expr('List<int>'), [
            checkNotPromoted(x),
            x.write(expr('Object')),
          ]),
          checkNotPromoted(x),
        ]);
      });

      test('outer variable demoted and re-promoted in the body: not promoted '
          'after the loop', () {
        // The state for zero iterations (the iterable is empty) is the result
        // of the loop's conservative join, so it doesn't retain the promotion
        // from before the loop, even though the body restores it.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          x.as_('int'),
          checkPromoted(x, 'int'),
          patternForIn(wildcard(), expr('List<int>'), [
            x.write(expr('Object')),
            x.as_('int'),
            checkPromoted(x, 'int'),
          ]),
          checkNotPromoted(x),
        ]);
      });
    });

    group('For-in collection element:', () {
      test('does not promote iterable', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<dynamic>')),
          listLiteral(elementType: 'Object', [
            patternForInElement(wildcard(type: 'int'), x, expr('Object')),
          ]),
          checkNotPromoted(x),
        ]);
      });

      test(
        'reachable after the loop even if matching makes flow unreachable',
        () {
          // See https://github.com/dart-lang/sdk/issues/64689.
          h.run([
            listLiteral(elementType: 'dynamic', [
              patternForInElement(
                wildcard().nullAssert,
                expr('List<Null>'),
                checkReachable(false),
              ),
            ]),
            checkReachable(true),
          ]);
        },
      );
    });

    group('If-case element:', () {
      test('guarded', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?'),
          listLiteral(elementType: 'String', [
            ifCaseElement(
              expr('Object'),
              wildcard().when(x.notEq(nullLiteral)),
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  checkPromoted(x, 'int'),
                ]),
                expr('String'),
              ),
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  checkNotPromoted(x),
                ]),
                expr('String'),
              ),
            ),
          ]),
        ]);
      });

      test('promotes', () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'num'),
          listLiteral(elementType: 'String', [
            ifCaseElement(
              x,
              y.pattern(type: 'int'),
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  checkPromoted(x, 'int'),
                ]),
                expr('String'),
              ),
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  checkNotPromoted(x),
                ]),
                expr('String'),
              ),
            ),
          ]),
        ]);
      });
    });

    group('If-case statement:', () {
      test('guarded', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?'),
          ifCase(
            expr('Object'),
            wildcard().when(x.notEq(nullLiteral)),
            [checkReachable(true), checkPromoted(x, 'int')],
            [checkReachable(true), checkNotPromoted(x)],
          ),
        ]);
      });

      test('promotes', () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'num'),
          ifCase(
            x,
            y.pattern(type: 'int'),
            [checkReachable(true), checkPromoted(x, 'int')],
            [checkReachable(true), checkNotPromoted(x)],
          ),
        ]);
      });

      test('promotion in both pattern and guard', () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'int?'),
          declare(y, type: 'String?'),
          ifCase(
            x,
            wildcard(type: 'int').when(y.notEq(nullLiteral)),
            [
              checkReachable(true),
              checkPromoted(x, 'int'),
              checkPromoted(y, 'String'),
            ],
            [checkReachable(true), checkNotPromoted(x), checkNotPromoted(y)],
          ),
        ]);
      });
    });

    group('Logical-and pattern:', () {
      group('promotion of matched value type:', () {
        test('when scrutinee is promotable', () {
          var x = Var('x');
          h.run(
            [
              declare(x, type: 'num'),
              ifCase(
                x,
                wildcard(type: 'int').and(
                  wildcard(expectInferredType: 'int')..errorId = 'WILDCARD',
                ),
                [checkPromoted(x, 'int')],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('when scrutinee is not promotable', () {
          h.run(
            [
              ifCase(
                expr('num'),
                wildcard(type: 'int').and(
                  wildcard(expectInferredType: 'int')..errorId = 'WILDCARD',
                ),
                [],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });
      });

      test('double promotion of matched value type', () {
        var x = Var('x');
        h.run(
          [
            declare(x, type: 'Object'),
            ifCase(
              x,
              wildcard(type: 'num').and(
                wildcard(type: 'int').and(
                  wildcard(expectInferredType: 'int')..errorId = 'WILDCARD',
                ),
              ),
              [checkPromoted(x, 'int')],
            ),
          ],
          expectedErrors: {
            'unnecessaryWildcardPattern(pattern: WILDCARD, '
                'kind: logicalAndPatternOperand)',
          },
        );
      });

      group('Demonstrated type:', () {
        test('LHS <: RHS, both could promote', () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('(Object,)')),
              ifCase(
                x,
                recordPattern([
                  wildcard(type: 'int')
                      .and(wildcard(type: 'num')..errorId = 'NUM')
                      .recordField(),
                ]),
                [checkPromoted(x, '(int,)')],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: NUM, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('RHS <: LHS, both could promote', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Object,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'num').and(wildcard(type: 'int')).recordField(),
              ]),
              [checkPromoted(x, '(int,)')],
            ),
          ]);
        });

        test('LHS <: RHS, RHS == declared type', () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('(num,)')),
              ifCase(
                x,
                recordPattern([
                  wildcard(type: 'int')
                      .and(wildcard(type: 'num')..errorId = 'NUM')
                      .recordField(),
                ]),
                [checkPromoted(x, '(int,)')],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: NUM, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('RHS <: LHS, LHS == declared type', () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('(num,)')),
              ifCase(
                x,
                recordPattern([
                  (wildcard(
                    type: 'num',
                  )..errorId = 'NUM').and(wildcard(type: 'int')).recordField(),
                ]),
                [checkPromoted(x, '(int,)')],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: NUM, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('LHS <: RHS, only LHS could promote', () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('(num,)')),
              ifCase(
                x,
                recordPattern([
                  wildcard(type: 'int')
                      .and(wildcard(type: 'Object')..errorId = 'OBJECT')
                      .recordField(),
                ]),
                [checkPromoted(x, '(int,)')],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: OBJECT, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('RHS <: LHS, only RHS could promote', () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('(num,)')),
              ifCase(
                x,
                recordPattern([
                  (wildcard(type: 'Object')..errorId = 'OBJECT')
                      .and(wildcard(type: 'int'))
                      .recordField(),
                ]),
                [checkPromoted(x, '(int,)')],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: OBJECT, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('LHS <: RHS, neither could promote', () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('(int,)')),
              ifCase(
                x,
                recordPattern([
                  (wildcard(type: 'num')..errorId = 'NUM')
                      .and(wildcard(type: 'Object')..errorId = 'OBJECT')
                      .recordField(),
                ]),
                [checkNotPromoted(x)],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: NUM, '
                  'kind: logicalAndPatternOperand)',
              'unnecessaryWildcardPattern(pattern: OBJECT, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('RHS <: LHS, neither could promote', () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('(int,)')),
              ifCase(
                x,
                recordPattern([
                  (wildcard(type: 'Object')..errorId = 'OBJECT')
                      .and(wildcard(type: 'num')..errorId = 'NUM')
                      .recordField(),
                ]),
                [checkNotPromoted(x)],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: OBJECT, '
                  'kind: logicalAndPatternOperand)',
              'unnecessaryWildcardPattern(pattern: NUM, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });
      });
    });

    group('Logical-or pattern:', () {
      group('Joins promotions of scrutinee:', () {
        test('LHS more promoted', () {
          var x = Var('x');
          // `(num() && int()) || num()` retains promotion to `num`
          h.run([
            declare(x, initializer: expr('Object')),
            ifCase(
              x,
              objectPattern(requiredType: 'num', fields: [])
                  .and(objectPattern(requiredType: 'int', fields: []))
                  .or(objectPattern(requiredType: 'num', fields: [])),
              [checkPromoted(x, 'num')],
            ),
          ]);
        });

        test('RHS more promoted', () {
          var x = Var('x');
          // `num() || (num() && int())` retains promotion to `num`
          h.run([
            declare(x, initializer: expr('Object')),
            ifCase(
              x,
              objectPattern(requiredType: 'num', fields: []).or(
                objectPattern(
                  requiredType: 'num',
                  fields: [],
                ).and(objectPattern(requiredType: 'int', fields: [])),
              ),
              [checkPromoted(x, 'num')],
            ),
          ]);
        });
      });

      group('Joins promotions of implicit temporary match variable:', () {
        test('LHS more promoted', () {
          // `(num() && int()) || num()` retains promotion to `num`
          h.run(
            [
              ifCase(
                expr('Object'),
                objectPattern(requiredType: 'num', fields: [])
                    .and(objectPattern(requiredType: 'int', fields: []))
                    .or(objectPattern(requiredType: 'num', fields: []))
                    .and(
                      wildcard(expectInferredType: 'num')..errorId = 'WILDCARD',
                    ),
                [],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('RHS more promoted', () {
          // `num() || (num() && int())` retains promotion to `num`
          h.run(
            [
              ifCase(
                expr('Object'),
                objectPattern(requiredType: 'num', fields: [])
                    .or(
                      objectPattern(
                        requiredType: 'num',
                        fields: [],
                      ).and(objectPattern(requiredType: 'int', fields: [])),
                    )
                    .and(
                      wildcard(expectInferredType: 'num')..errorId = 'WILDCARD',
                    ),
                [],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });
      });

      group('Joins explicitly declared variables:', () {
        test('LHS promoted', () {
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            ifCase(
              expr('int?'),
              x1.pattern(type: 'int?').nullCheck.or(x2.pattern(type: 'int?')),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('RHS promoted', () {
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            ifCase(
              expr('int?'),
              x1.pattern(type: 'int?').or(x2.pattern(type: 'int?').nullCheck),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('Both sides promoted', () {
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            ifCase(
              expr('int?'),
              x1
                  .pattern(type: 'int?')
                  .nullCheck
                  .or(x2.pattern(type: 'int?').nullCheck),
              [checkPromoted(x, 'int')],
            ),
          ]);
        });

        test('Join variable is promotable', () {
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            ifCase(
              expr('int?'),
              x1.pattern(type: 'int?').nullCheck.or(x2.pattern(type: 'int?')),
              [checkNotPromoted(x), x.nonNullAssert, checkPromoted(x, 'int')],
            ),
          ]);
        });
      });

      group('Sets join variable assigned even if variable appears on only one '
          'side:', () {
        test('Variable on LHS only', () {
          var x1 = Var('x', identity: 'x1')..errorId = 'X1';
          var x = PatternVariableJoin('x', expectedComponents: [x1]);
          // `x` is considered assigned inside the `true` branch (even though
          // it's not actually assigned on both sides of the or-pattern) because
          // this avoids redundant errors.
          h.run(
            [
              ifCase(
                expr('num?'),
                (x1.pattern().nullCheck.or(wildcard()))..errorId = 'OR',
                [
                  checkAssigned(x, true),
                  // Also verify that the join variable is promotable
                  checkNotPromoted(x),
                  x.as_('int'),
                  checkPromoted(x, 'int'),
                ],
              ),
            ],
            expectedErrors: {
              'logicalOrPatternBranchMissingVariable(node: OR, hasInLeft: '
                  'true, name: x, variable: X1)',
            },
          );
        });

        test('Variable on RHS only', () {
          var x1 = Var('x', identity: 'x1')..errorId = 'X1';
          var x = PatternVariableJoin('x', expectedComponents: [x1]);
          // `x` is considered assigned inside the `true` branch (even though
          // it's not actually assigned on both sides of the or-pattern) because
          // this avoids redundant errors.
          h.run(
            [
              ifCase(
                expr('int?'),
                (wildcard().nullCheck.or(x1.pattern()))..errorId = 'OR',
                [
                  checkAssigned(x, true),
                  // Also verify that the join variable is promotable
                  checkNotPromoted(x),
                  x.nonNullAssert,
                  checkPromoted(x, 'int'),
                ],
              ),
            ],
            expectedErrors: {
              'logicalOrPatternBranchMissingVariable(node: OR, hasInLeft: '
                  'false, name: x, variable: X1)',
            },
          );
        });
      });

      group('Demonstrated type:', () {
        test('LHS <: RHS, both could promote', () {
          // In the circumstance where the LHS and RHS of the logical-or pattern
          // promote the matched value to different types, we don't retain any
          // promotion.  This is similar to how we don't retain any promotion
          // for a test like `if (x is int || x is num)`.
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Object,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'int').or(wildcard(type: 'num')).recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('RHS <: LHS, both could promote', () {
          // In the circumstance where the LHS and RHS of the logical-or pattern
          // promote the matched value to different types, we don't retain any
          // promotion.  This is similar to how we don't retain any promotion
          // for a test like `if (x is int || x is num)`.
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Object,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'num').or(wildcard(type: 'int')).recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('LHS == RHS, could promote', () {
          // In the circumstance where the LHS and RHS of the logical-or pattern
          // promote the matched value to the same type, we do retain the
          // promotion.  This is similar to how we retain the promotion for a
          // test like `if (x is num || x is num)`.
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Object,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'num').or(wildcard(type: 'num')).recordField(),
              ]),
              [checkPromoted(x, '(num,)')],
            ),
          ]);
        });

        test('LHS <: RHS, only LHS could promote', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'int')
                    .or(wildcard(type: 'Object'))
                    .recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('RHS <: LHS, only RHS could promote', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'Object')
                    .or(wildcard(type: 'int'))
                    .recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('LHS <: RHS, neither could promote', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(int,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'num')
                    .or(wildcard(type: 'Object'))
                    .recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('RHS <: LHS, neither could promote', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(int,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'Object')
                    .or(wildcard(type: 'num'))
                    .recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('Does not promote to LUB', () {
          // `if (x case (int _ || double _,)` doesn't promote `x` to `(num,)`.
          // Rationale: we want to be consistent with the behavior of
          // `if (x case int _ || double _)`, which doesn't promote to `num`.
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Object?,)')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'int')
                    .or(wildcard(type: 'double'))
                    .recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });
      });
    });

    group('List pattern:', () {
      group('Not guaranteed to match:', () {
        group('Empty list:', () {
          test('matched value type is non-nullable list', () {
            h.run([
              switch_(expr('List<Object>'), [
                listPattern([]).then([break_()]),
                default_.then([checkReachable(true)]),
              ]),
            ]);
          });

          test('matched value type is nullable list', () {
            var x = Var('x');
            h.run([
              declare(x, initializer: expr('List<Object?>?')),
              switch_(x, [
                listPattern([]).then([
                  checkReachable(true),
                  checkPromoted(x, 'List<Object?>'),
                ]),
                default_.then([checkReachable(true), checkNotPromoted(x)]),
              ]),
            ]);
          });
        });

        test('Single non-rest element', () {
          h.run([
            switch_(expr('List<Object>'), [
              listPattern([wildcard()]).then([break_()]),
              default_.then([checkReachable(true)]),
            ]),
          ]);
        });

        test('Rest pattern with subpattern that may fail to match', () {
          h.run([
            switch_(expr('List<Object>'), [
              listPattern([restPattern(listPattern([]))]).then([break_()]),
              default_.then([checkReachable(true)]),
            ]),
          ]);
        });
      });

      group('Guaranteed to match:', () {
        test('Rest pattern with no subpattern', () {
          h.run([
            switch_(expr('List<Object>'), [
              listPattern([restPattern()]).then([break_()]),
              default_.then([checkReachable(false)]),
            ]),
          ]);
        });

        test('Rest pattern with subpattern that always matches', () {
          h.run([
            switch_(expr('List<Object>'), [
              listPattern([restPattern(wildcard())]).then([break_()]),
              default_.then([checkReachable(false)]),
            ]),
          ]);
        });
      });

      test('Promotes', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(x, listPattern([wildcard()], elementType: 'int'), [
            checkPromoted(x, 'List<int>'),
          ]),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(
            x,
            wildcard()
                .as_('List<int>')
                .and(listPattern([], elementType: 'num'))
                .and(y.pattern(expectInferredType: 'List<int>')),
            [checkPromoted(x, 'List<int>')],
          ),
        ]);
      });

      test('Reachability', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<int>')),
          ifCase(
            x,
            listPattern([], elementType: 'int'),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });

      group('Demonstrated type:', () {
        test('Subtype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Iterable<Object>,)')),
            ifCase(
              x,
              recordPattern([
                listPattern([
                  wildcard(type: 'int'),
                ], elementType: 'num').recordField(),
              ]),
              [checkPromoted(x, '(List<num>,)')],
            ),
          ]);
        });

        test('Supertype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(List<num>,)')),
            ifCase(
              x,
              recordPattern([
                listPattern([
                  wildcard(type: 'int'),
                ], elementType: 'Object').recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('Unrelated to matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(List<int?>,)')),
            ifCase(
              x,
              recordPattern([
                listPattern([
                  wildcard(type: 'int'),
                ], elementType: 'num').recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });
      });

      test('Promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), listPattern([]), [
            checkPromoted(c.property('_property'), 'List<Object?>'),
          ]),
        ]);
      });

      test('Promotable property, target changed', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          switch_(c.property('_property'), [
            listPattern([]).when(expr('bool')).then([
              checkPromoted(c.property('_property'), 'List<Object?>'),
            ]),
            wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
              break_(),
            ]),
            listPattern([]).then([checkNotPromoted(c.property('_property'))]),
          ]),
        ]);
      });

      test('Non-promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: false);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), listPattern([]), [
            checkNotPromoted(c.property('_property')),
          ]),
        ]);
      });
    });

    group('Null-aware map entry:', () {
      test('Promotes key within value', () {
        var a = Var('a');

        h.run([
          declare(a, type: 'String?', initializer: expr('String?')),
          mapLiteral(keyType: 'String', valueType: 'dynamic', [
            mapEntry(a, checkPromoted(a, 'String'), isKeyNullAware: true),
          ]),
          checkNotPromoted(a),
        ]);
      });

      test('Non-null-aware key', () {
        var a = Var('a');

        h.run([
          declare(a, type: 'String?', initializer: expr('String?')),
          mapLiteral(keyType: 'String?', valueType: 'dynamic', [
            mapEntry(a, checkNotPromoted(a), isKeyNullAware: false),
          ]),
          checkNotPromoted(a),
        ]);
      });

      test('Promotes', () {
        var a = Var('a');
        var x = Var('x');

        h.run([
          declare(a, type: 'String', initializer: expr('String')),
          declare(x, type: 'num', initializer: expr('num')),
          mapLiteral(keyType: 'String', valueType: 'dynamic', [
            mapEntry(a, x.as_('int'), isKeyNullAware: true),
          ]),
          checkPromoted(x, 'int'),
        ]);
      });

      test('Affects promotion', () {
        var a = Var('a');
        var x = Var('x');

        h.run([
          declare(a, type: 'String?', initializer: expr('String?')),
          declare(x, type: 'num', initializer: expr('num')),
          mapLiteral(keyType: 'String', valueType: 'dynamic', [
            mapEntry(a, x.as_('int'), isKeyNullAware: true),
          ]),
          checkNotPromoted(x),
        ]);
      });

      test('Unreachable', () {
        var a = Var('a');
        h.run([
          declare(a, type: 'String', initializer: expr('String')),
          mapLiteral(keyType: 'String', valueType: 'dynamic', [
            mapEntry(a, throw_(expr('Object')), isKeyNullAware: true),
          ]),
          checkReachable(false),
        ]);
      });

      test('Reachable', () {
        var a = Var('a');
        h.run([
          declare(a, type: 'String?', initializer: expr('String?')),
          mapLiteral(keyType: 'String', valueType: 'dynamic', [
            mapEntry(a, throw_(expr('Object')), isKeyNullAware: true),
          ]),
          checkReachable(true),
        ]);
      });
    });

    group('Map pattern:', () {
      test('Promotes', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(
            x,
            mapPattern(
              [mapPatternEntry(intLiteral(0), wildcard())],
              keyType: 'int',
              valueType: 'String',
            ),
            [checkPromoted(x, 'Map<int, String>')],
          ),
        ]);
      });

      test('Match failure reachable', () {
        h.run([
          ifCase(
            expr('Object?'),
            mapPattern([mapPatternEntry(expr('Object'), wildcard())]),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(
            x,
            wildcard()
                .as_('Map<int, int>')
                .and(
                  mapPattern(
                    [mapPatternEntry(expr('Object'), wildcard())],
                    keyType: 'num',
                    valueType: 'num',
                  ),
                )
                .and(y.pattern(expectInferredType: 'Map<int, int>')),
            [checkPromoted(x, 'Map<int, int>')],
          ),
        ]);
      });

      test('Reachability', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Map<int, int>')),
          ifCase(
            x,
            mapPattern(
              [mapPatternEntry(expr('Object'), wildcard())],
              keyType: 'int',
              valueType: 'int',
            ),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });

      group('Demonstrated type:', () {
        test('Subtype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Map<num?, Object>?,)')),
            ifCase(
              x,
              recordPattern([
                mapPattern(
                  [mapPatternEntry(intLiteral(0), wildcard(type: 'int'))],
                  keyType: 'int?',
                  valueType: 'num',
                ).recordField(),
              ]),
              [checkPromoted(x, '(Map<int?, num>,)')],
            ),
          ]);
        });

        test('Supertype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Map<int, num>,)')),
            ifCase(
              x,
              recordPattern([
                mapPattern(
                  [mapPatternEntry(intLiteral(0), wildcard(type: 'int'))],
                  keyType: 'int',
                  valueType: 'Object',
                ).recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('Unrelated to matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(Map<int, int?>,)')),
            ifCase(
              x,
              recordPattern([
                mapPattern(
                  [mapPatternEntry(intLiteral(0), wildcard(type: 'int'))],
                  keyType: 'int',
                  valueType: 'num',
                ).recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });
      });

      test('Promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(
            c.property('_property'),
            mapPattern([mapPatternEntry(intLiteral(0), wildcard())]),
            [checkPromoted(c.property('_property'), 'Map<Object?, Object?>')],
          ),
        ]);
      });

      test('Promotable property, target changed', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          switch_(c.property('_property'), [
            mapPattern([
              mapPatternEntry(intLiteral(0), wildcard()),
            ]).when(expr('bool')).then([
              checkPromoted(c.property('_property'), 'Map<Object?, Object?>'),
            ]),
            wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
              break_(),
            ]),
            mapPattern([mapPatternEntry(intLiteral(0), wildcard())])
                .then([checkNotPromoted(c.property('_property'))]),
          ]),
        ]);
      });

      test('Non-promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: false);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(
            c.property('_property'),
            mapPattern([mapPatternEntry(intLiteral(0), wildcard())]),
            [checkNotPromoted(c.property('_property'))],
          ),
        ]);
      });
    });

    group('Null-assert:', () {
      test('Throws if not null', () {
        h.run([
          ifCase(expr('Object?'), wildcard().nullAssert, [], [
            checkReachable(false),
          ]),
        ]);
      });

      group('Scrutinee promotion:', () {
        test('If changed', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            switch_(x, [
              wildcard()
                  .when(second(x.write(expr('Object?')), expr('bool')))
                  .then([break_()]),
              wildcard().nullAssert.then([checkNotPromoted(x)]),
            ]),
          ]);
        });

        test('If unchanged', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            ifCase(
              x,
              wildcard().nullAssert,
              [checkPromoted(x, 'Object')],
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('If subpattern', () {
          // Equivalent Dart code:
          //     typedef T = int?;
          //     extension on T {
          //       dynamic get foo { ... }
          //     }
          //     f(Object? x) {
          //       if (x case T(foo: _!)) {
          //         // x still might be `null`
          //       }
          //     }
          TypeRegistry.addInterfaceTypeName('T');
          h.addDownwardInfer(name: 'T', context: 'Object?', result: 'int?');
          h.addMember('int?', 'foo', 'dynamic');
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            ifCase(
              x,
              objectPattern(
                requiredType: 'T',
                fields: [wildcard().nullAssert.recordField('foo')],
              ),
              [checkPromoted(x, 'int?')],
            ),
          ]);
        });

        test('If promotable property', () {
          h.addMember('C', '_property', 'int?', promotable: true);
          var c = Var('c');
          h.run([
            declare(c, initializer: expr('C')),
            ifCase(c.property('_property'), wildcard().nullAssert, [
              checkPromoted(c.property('_property'), 'int'),
            ]),
          ]);
        });

        test('If promotable property, target changed', () {
          h.addMember('C', '_property', 'int?', promotable: true);
          var c = Var('c');
          h.run(
            [
              declare(c, initializer: expr('C')),
              switch_(c.property('_property'), [
                wildcard().nullAssert.when(expr('bool')).then([
                  checkPromoted(c.property('_property'), 'int'),
                ]),
                wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
                  break_(),
                ]),
                (wildcard().nullAssert..errorId = 'SECOND_NULL_ASSERT').then([
                  checkNotPromoted(c.property('_property')),
                ]),
              ]),
            ],
            expectedErrors: {
              'matchedTypeIsStrictlyNonNullable('
                  'pattern: SECOND_NULL_ASSERT, matchedType: int)',
            },
          );
        });

        test('If non-promotable property', () {
          h.addMember('C', '_property', 'int?', promotable: false);
          var c = Var('c');
          h.run([
            declare(c, initializer: expr('C')),
            ifCase(c.property('_property'), wildcard().nullAssert, [
              checkNotPromoted(c.property('_property')),
            ]),
          ]);
        });
      });

      test('Promotes temporary variable', () {
        h.run(
          [
            ifCase(
              expr('Object?'),
              wildcard().nullAssert.and(
                wildcard(expectInferredType: 'Object')..errorId = 'WILDCARD',
              ),
              [],
            ),
          ],
          expectedErrors: {
            'unnecessaryWildcardPattern(pattern: WILDCARD, '
                'kind: logicalAndPatternOperand)',
          },
        );
      });

      test('Unreachable if null', () {
        h.run([
          ifCase(expr('Null'), wildcard().nullAssert, [checkReachable(false)]),
        ]);
      });

      test('Reachable otherwise', () {
        h.run([
          ifCase(expr('Object?'), wildcard().nullAssert, [
            checkReachable(true),
          ]),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(
            x,
            wildcard()
                .as_('int?')
                .and(wildcard().nullAssert)
                .and(y.pattern(expectInferredType: 'int')),
            [checkPromoted(x, 'int')],
          ),
        ]);
      });

      test('Demonstrated type', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('(int?,)')),
          ifCase(x, recordPattern([wildcard().nullAssert.recordField()]), [
            checkPromoted(x, '(int,)'),
          ]),
        ]);
      });
    });

    group('Null-check:', () {
      test('Might not match', () {
        h.run([
          ifCase(expr('Object?'), wildcard().nullCheck, [], [
            checkReachable(true),
          ]),
        ]);
      });

      group('Scrutinee promotion:', () {
        test('If changed', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            switch_(x, [
              wildcard()
                  .when(second(x.write(expr('Object?')), expr('bool')))
                  .then([break_()]),
              wildcard().nullCheck.then([checkNotPromoted(x)]),
            ]),
          ]);
        });

        test('If unchanged', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            ifCase(
              x,
              wildcard().nullCheck,
              [checkPromoted(x, 'Object')],
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('If subpattern', () {
          // Equivalent Dart code:
          //     typedef T = int?;
          //     extension on T {
          //       dynamic get foo { ... }
          //     }
          //     f(Object? x) {
          //       if (x case T(foo: _?)) {
          //         // x still might be `null`
          //       }
          //     }
          TypeRegistry.addInterfaceTypeName('T');
          h.addDownwardInfer(name: 'T', context: 'Object?', result: 'int?');
          h.addMember('int?', 'foo', 'dynamic');
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            ifCase(
              x,
              objectPattern(
                requiredType: 'T',
                fields: [wildcard().nullCheck.recordField('foo')],
              ),
              [checkPromoted(x, 'int?')],
            ),
          ]);
        });

        test('If promotable property', () {
          h.addMember('C', '_property', 'int?', promotable: true);
          var c = Var('c');
          h.run([
            declare(c, initializer: expr('C')),
            ifCase(c.property('_property'), wildcard().nullCheck, [
              checkPromoted(c.property('_property'), 'int'),
            ]),
          ]);
        });

        test('If promotable property, target changed', () {
          h.addMember('C', '_property', 'int?', promotable: true);
          var c = Var('c');
          h.run([
            declare(c, initializer: expr('C')),
            switch_(c.property('_property'), [
              wildcard().nullCheck.when(expr('bool')).then([
                checkPromoted(c.property('_property'), 'int'),
              ]),
              wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
                break_(),
              ]),
              wildcard().nullCheck.then([
                checkNotPromoted(c.property('_property')),
              ]),
            ]),
          ]);
        });

        test('If non-promotable property', () {
          h.addMember('C', '_property', 'int?', promotable: false);
          var c = Var('c');
          h.run([
            declare(c, initializer: expr('C')),
            ifCase(c.property('_property'), wildcard().nullCheck, [
              checkNotPromoted(c.property('_property')),
            ]),
          ]);
        });
      });

      test('Promotes temporary variable', () {
        h.run(
          [
            ifCase(
              expr('Object?'),
              wildcard().nullCheck.and(
                wildcard(expectInferredType: 'Object')..errorId = 'WILDCARD',
              ),
              [],
            ),
          ],
          expectedErrors: {
            'unnecessaryWildcardPattern(pattern: WILDCARD, '
                'kind: logicalAndPatternOperand)',
          },
        );
      });

      test('Unreachable if null', () {
        h.run([
          ifCase(expr('Null'), wildcard().nullCheck, [checkReachable(false)]),
        ]);
      });

      test('Reachable otherwise', () {
        h.run([
          ifCase(expr('Object?'), wildcard().nullCheck, [checkReachable(true)]),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(
            x,
            wildcard()
                .as_('int?')
                .and(wildcard().nullCheck)
                .and(y.pattern(expectInferredType: 'int')),
            [checkPromoted(x, 'int')],
          ),
        ]);
      });

      test('Demonstrated type', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('(int?,)')),
          ifCase(x, recordPattern([wildcard().nullCheck.recordField()]), [
            checkPromoted(x, '(int,)'),
          ]),
        ]);
      });
    });

    group('Object pattern:', () {
      test('Promotes', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(x, objectPattern(requiredType: 'int', fields: []), [
            checkPromoted(x, 'int'),
          ]),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(
            x,
            wildcard()
                .as_('int')
                .and(objectPattern(requiredType: 'num', fields: []))
                .and(y.pattern(expectInferredType: 'int')),
            [checkPromoted(x, 'int')],
          ),
        ]);
      });

      group('Demonstrated type:', () {
        test('Subtype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(
              x,
              recordPattern([
                objectPattern(requiredType: 'int', fields: []).recordField(),
              ]),
              [checkPromoted(x, '(int,)')],
            ),
          ]);
        });

        test('Supertype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(
              x,
              recordPattern([
                objectPattern(requiredType: 'Object', fields: []).recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('Unrelated to matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(
              x,
              recordPattern([
                objectPattern(requiredType: 'String', fields: []).recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });
      });

      test('Read of Never typed getter makes unreachable', () {
        h.addDownwardInfer(name: 'A', context: 'Object', result: 'A');
        h.addMember('A', 'foo', 'Never');
        h.run([
          ifCase(
            expr('Object'),
            objectPattern(
              requiredType: 'A',
              fields: [Var('foo').pattern().recordField('foo')],
            ),
            [checkReachable(false)],
          ),
        ]);
      });

      test('Promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(
            c.property('_property'),
            objectPattern(requiredType: 'int', fields: []),
            [checkPromoted(c.property('_property'), 'int')],
          ),
        ]);
      });

      test('Promotable property, target changed', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          switch_(c.property('_property'), [
            objectPattern(requiredType: 'int', fields: [])
                .when(expr('bool'))
                .then([checkPromoted(c.property('_property'), 'int')]),
            wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
              break_(),
            ]),
            objectPattern(
              requiredType: 'int',
              fields: [],
            ).then([checkNotPromoted(c.property('_property'))]),
          ]),
        ]);
      });

      test('Non-promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: false);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(
            c.property('_property'),
            objectPattern(requiredType: 'int', fields: []),
            [checkNotPromoted(c.property('_property'))],
          ),
        ]);
      });
    });

    group('Pattern assignment:', () {
      test('Does not promote RHS', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('num')),
          wildcard().as_('int').assign(x),
          checkNotPromoted(x),
        ]);
      });
    });

    group('Pattern variable declaration:', () {
      test('Does not promote RHS', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('num')),
          patternVariableDeclaration(wildcard().as_('int'), x),
          checkNotPromoted(x),
        ]);
      });
    });

    group('Record pattern:', () {
      test('Simple promotion', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(x, recordPattern([wildcard().recordField()]), [
            checkPromoted(x, '(Object?,)'),
          ]),
        ]);
      });

      group('Promote to demonstrated type:', () {
        test('Unnamed fields', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'int').recordField(),
                wildcard(type: 'String').recordField(),
              ]),
              [checkPromoted(x, '(int, String)')],
            ),
          ]);
        });

        test('Named fields', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            ifCase(
              x,
              recordPattern([
                wildcard(type: 'int').recordField('i'),
                wildcard(type: 'String').recordField('s'),
              ]),
              [checkPromoted(x, '({int i, String s})')],
            ),
          ]);
        });
      });

      test('Required type is a type of interest', () {
        // The required type is `(Object?,)`.  Since that's the type used in the
        // desugared type test, it's considered a type of interest even though
        // the scrutinee is initially promoted to `(int,)`.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          ifCase(x, recordPattern([wildcard(type: 'int').recordField()]), [
            checkPromoted(x, '(int,)'),
            x.write(expr('(num,)')),
            checkPromoted(x, '(Object?,)'),
          ]),
        ]);
      });

      test('Promotion to demonstrated type cannot fail', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('(Object?,)')),
          ifCase(
            x,
            recordPattern([wildcard().as_('int').recordField()]),
            [checkPromoted(x, '(int,)')],
            [checkReachable(false)],
          ),
        ]);
      });

      test('Match failure reachable', () {
        h.run([
          ifCase(
            expr('Object?'),
            recordPattern([wildcard().recordField()]),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(
            x,
            wildcard()
                .as_('(int,)')
                .and(recordPattern([wildcard().recordField()]))
                .and(y.pattern(expectInferredType: '(int,)')),
            [checkPromoted(x, '(int,)')],
          ),
        ]);
      });

      group('Demonstrated type:', () {
        test('Subtype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('((num,),)')),
            ifCase(
              x,
              recordPattern([
                recordPattern([wildcard(type: 'int').recordField()])
                    .recordField(),
              ]),
              [checkPromoted(x, '((int,),)')],
            ),
          ]);
        });

        test('Supertype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Never')),
            ifCase(
              x,
              recordPattern([
                recordPattern([wildcard(type: 'num').recordField()])
                    .recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('Unrelated to matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('String')),
            ifCase(
              x,
              recordPattern([
                recordPattern([wildcard(type: 'num').recordField()])
                    .recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });
      });

      test('Error type does not alter previous reachability conclusions', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('(Null, Object?)')),
          ifCase(
            x,
            recordPattern([
              relationalPattern('!=', nullLiteral).recordField(),
              wildcard(type: 'error').recordField(),
            ]),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('Promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), recordPattern([]), [
            checkPromoted(c.property('_property'), '()'),
          ]),
        ]);
      });

      test('Promotable property, target changed', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          switch_(c.property('_property'), [
            recordPattern([])
                .when(expr('bool'))
                .then([checkPromoted(c.property('_property'), '()')]),
            wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
              break_(),
            ]),
            recordPattern([]).then([checkNotPromoted(c.property('_property'))]),
          ]),
        ]);
      });

      test('Non-promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: false);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), recordPattern([]), [
            checkNotPromoted(c.property('_property')),
          ]),
        ]);
      });
    });

    group('Relational pattern:', () {
      group('==:', () {
        test('Guaranteed match due to Null type', () {
          h.run([
            ifCase(
              expr('Null'),
              relationalPattern('==', nullLiteral),
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ]);
        });

        test('Guaranteed match due to Null type in subpattern', () {
          h.run([
            ifCase(
              expr('(Null,)'),
              recordPattern([
                relationalPattern('==', nullLiteral).recordField(),
              ]),
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ]);
        });

        test('In the general case, may or may not match', () {
          h.run([
            ifCase(
              expr('Object?'),
              relationalPattern('==', intLiteral(0)),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]);
        });

        test('Using dot shorthands in relational pattern', () {
          h.addMember('C', 'field', 'C');
          h.run([
            ifCase(
              expr('C'),
              relationalPattern('==', dotShorthandHead('field').dotShorthand),
              [checkReachable(true)],
            ),
          ]);
        });

        test('Null pattern promotes unchanged scrutinee', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('int?')),
            ifCase(
              x,
              relationalPattern('==', nullLiteral),
              [checkReachable(true), checkNotPromoted(x)],
              [checkReachable(true), checkPromoted(x, 'int')],
            ),
          ]);
        });

        test("Null pattern doesn't promote changed scrutinee", () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('int?')),
            switch_(x, [
              wildcard().when(second(x.write(expr('int?')), expr('bool'))).then(
                [break_()],
              ),
              relationalPattern(
                '==',
                nullLiteral,
              ).then([checkReachable(true), checkNotPromoted(x)]),
              wildcard(expectInferredType: 'int')
                  .then([checkReachable(true), checkNotPromoted(x)]),
            ]),
          ]);
        });

        test('Null pattern promotes matched pattern var', () {
          h.run([
            ifCase(
              expr('int?'),
              relationalPattern(
                '==',
                nullLiteral,
              ).or(wildcard(expectInferredType: 'int')),
              [],
            ),
          ]);
        });

        group('Demonstrated type:', () {
          test('== value', () {
            // The demonstrated type of a relational pattern using `==` is the
            // matched value type.
            var x = Var('x');
            h.run([
              declare(x, initializer: expr('(Object?,)')),
              ifCase(
                x,
                recordPattern([
                  relationalPattern('==', expr('Object')).recordField(),
                ]),
                [checkNotPromoted(x)],
              ),
            ]);
          });

          test('== null', () {
            // The demonstrated type of a relational pattern using `==` is the
            // matched value type, even in the case of `== null`, because we
            // don't promote to the `Null` type.
            var x = Var('x');
            h.run([
              declare(x, initializer: expr('(Object?,)')),
              ifCase(
                x,
                recordPattern([
                  relationalPattern('==', nullLiteral).recordField(),
                ]),
                [checkNotPromoted(x)],
              ),
            ]);
          });
        });
      });

      group('!=:', () {
        test('Guaranteed mismatch due to Null type', () {
          h.run([
            ifCase(
              expr('Null'),
              relationalPattern('!=', nullLiteral),
              [checkReachable(false)],
              [checkReachable(true)],
            ),
          ]);
        });

        test('In the general case, may or may not match', () {
          h.run([
            ifCase(
              expr('Object?'),
              relationalPattern('!=', intLiteral(0)),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]);
        });

        test('Null pattern promotes unchanged scrutinee', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('int?')),
            ifCase(
              x,
              relationalPattern('!=', nullLiteral),
              [checkReachable(true), checkPromoted(x, 'int')],
              [checkReachable(true), checkNotPromoted(x)],
            ),
          ]);
        });

        test("Null pattern doesn't promote changed scrutinee", () {
          var x = Var('x');
          h.run(
            [
              declare(x, initializer: expr('int?')),
              switch_(x, [
                wildcard()
                    .when(second(x.write(expr('int?')), expr('bool')))
                    .then([break_()]),
                relationalPattern('!=', nullLiteral)
                    .and(
                      wildcard(expectInferredType: 'int')..errorId = 'WILDCARD',
                    )
                    .then([checkReachable(true), checkNotPromoted(x)]),
              ]),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        test('Null pattern promotes matched pattern var', () {
          h.run(
            [
              ifCase(
                expr('int?'),
                relationalPattern('!=', nullLiteral).and(
                  wildcard(expectInferredType: 'int')..errorId = 'WILDCARD',
                ),
                [],
              ),
            ],
            expectedErrors: {
              'unnecessaryWildcardPattern(pattern: WILDCARD, '
                  'kind: logicalAndPatternOperand)',
            },
          );
        });

        group('Demonstrated type:', () {
          test('!= value', () {
            // The demonstrated type of a relational pattern using `!=` is
            // usually the matched value type.
            var x = Var('x');
            h.run([
              declare(x, initializer: expr('(Object?,)')),
              ifCase(
                x,
                recordPattern([
                  relationalPattern('!=', expr('Object')).recordField(),
                ]),
                [checkNotPromoted(x)],
              ),
            ]);
          });

          test('!= null', () {
            // The demonstrated type of the relational pattern `!= null` is the
            // matched value type promoted to non-nullable.
            var x = Var('x');
            h.run([
              declare(x, initializer: expr('(Object?,)')),
              ifCase(
                x,
                recordPattern([
                  relationalPattern('!=', nullLiteral).recordField(),
                ]),
                [checkPromoted(x, '(Object,)')],
              ),
            ]);
          });
        });
      });

      group('other:', () {
        test('Does not assume anything, even though == or != would', () {
          // This is a bit of a contrived test case, since it exercises
          // `null < null`.  But such a thing is possible with extension
          // methods.
          h.addMember('Null', '<', 'bool Function(Object?)');
          h.run([
            ifCase(
              expr('Null'),
              relationalPattern('<', nullLiteral),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]);
        });

        test('Demonstrated type', () {
          // The demonstrated type of a relational pattern using a
          // non-equality operator is the matched value type.
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(int,)')),
            ifCase(
              x,
              recordPattern([
                relationalPattern('>', intLiteral(0)).recordField(),
              ]),
              [checkNotPromoted(x)],
            ),
          ]);
        });
      });
    });

    group('Switch expression:', () {
      test('guarded', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?'),
          switchExpr(expr('Object'), [
            wildcard()
                .when(x.notEq(nullLiteral))
                .thenExpr(
                  second(
                    listLiteral(elementType: 'dynamic', [
                      checkReachable(true),
                      checkPromoted(x, 'int'),
                    ]),
                    expr('String'),
                  ),
                ),
            wildcard().thenExpr(
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  checkNotPromoted(x),
                ]),
                expr('String'),
              ),
            ),
          ]),
        ]);
      });

      test('guarded with logical or join', () {
        var x1 = Var('x', identity: 'x1');
        var x2 = Var('x', identity: 'x2');
        var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
        h.run([
          switchExpr(expr('int?'), [
            x1
                .pattern(type: 'int?')
                .nullCheck
                .or(x2.pattern(type: 'int?'))
                .when(expr('bool'))
                .thenExpr(checkNotPromoted(x)),
          ]),
        ]);
      });

      group('guard promotes later cases:', () {
        test('when pattern fully covers the scrutinee type', () {
          // `case _ when x == null:` promotes `x` to non-null in later cases,
          // because the implicit type of `_` fully covers the scrutinee type.
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            switchExpr(expr('Object?'), [
              wildcard().when(x.eq(nullLiteral)).thenExpr(intLiteral(0)),
              wildcard().thenExpr(
                second(checkPromoted(x, 'int'), intLiteral(1)),
              ),
            ]),
          ]);
        });

        test('when pattern does not fully cover the scrutinee type', () {
          // `case String _ when x == null:` does not promote `y` to non-null in
          // later cases, because the type `String` does not fully cover the
          // scrutinee type.
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            switchExpr(expr('Object?'), [
              wildcard(type: 'String')
                  .when(x.eq(nullLiteral))
                  .thenExpr(intLiteral(0)),
              wildcard().thenExpr(
                second(
                  listLiteral(elementType: 'dynamic', [checkNotPromoted(x)]),
                  intLiteral(1),
                ),
              ),
            ]),
          ]);
        });
      });

      test('promotes scrutinee', () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'num'),
          switchExpr(x, [
            y
                .pattern(type: 'int')
                .thenExpr(
                  second(
                    listLiteral(elementType: 'dynamic', [
                      checkReachable(true),
                      checkPromoted(x, 'int'),
                    ]),
                    expr('String'),
                  ),
                ),
            wildcard().thenExpr(
              second(
                listLiteral(elementType: 'dynamic', [
                  checkReachable(true),
                  checkNotPromoted(x),
                ]),
                expr('String'),
              ),
            ),
          ]),
        ]);
      });

      test('reassigned scrutinee var no longer promotes', () {
        var x = Var('x');
        // Note that the second `wildcard(type: 'int')` doesn't promote `x`
        // because it's been reassigned.  But it does still promote the
        // scrutinee in the RHS of the `&&`.
        h.run(
          [
            declare(x, initializer: expr('Object')),
            switchExpr(x, [
              wildcard(type: 'int')
                  .and(
                    wildcard(expectInferredType: 'int')..errorId = 'WILDCARD1',
                  )
                  .thenExpr(second(checkPromoted(x, 'int'), intLiteral(0))),
              wildcard()
                  .when(second(x.write(expr('Object')), expr('bool')))
                  .thenExpr(intLiteral(1)),
              wildcard(type: 'int')
                  .and(
                    wildcard(expectInferredType: 'int')..errorId = 'WILDCARD2',
                  )
                  .thenExpr(second(checkNotPromoted(x), intLiteral(2))),
              wildcard().thenExpr(intLiteral(3)),
            ]),
          ],
          expectedErrors: {
            'unnecessaryWildcardPattern(pattern: WILDCARD1, '
                'kind: logicalAndPatternOperand)',
            'unnecessaryWildcardPattern(pattern: WILDCARD2, '
                'kind: logicalAndPatternOperand)',
          },
        );
      });

      test('cached scrutinee retains promoted type even if scrutinee var '
          'reassigned', () {
        var x = Var('x');
        var y = Var('y');
        // `x` is promoted at the time the scrutinee is cached.  Therefore, even
        // though `case _ where f(x = ...)` de-promotes `x`, the promoted type
        // is still used for type inference in the later `case var y`.
        h.run([
          declare(x, initializer: expr('Object')),
          x.as_('int'),
          checkPromoted(x, 'int'),
          switchExpr(x, [
            wildcard()
                .when(second(x.write(expr('Object')), expr('bool')))
                .thenExpr(intLiteral(0)),
            y
                .pattern(expectInferredType: 'int')
                .thenExpr(second(checkNotPromoted(x), intLiteral(1))),
          ]),
        ]);
      });

      test('no cases', () {
        h.run([switchExpr(expr('A'), []), checkReachable(false)]);
      });

      test('error type does not make following cases unreachable', () {
        // We don't know the correct type, so recover by expecting that the
        // following cases still will be useful once the error is fixed.
        h.run([
          switchExpr(expr('num'), [
            wildcard(type: 'error')
                .thenExpr(second(checkReachable(true), intLiteral(0))),
            wildcard().thenExpr(second(checkReachable(true), intLiteral(1))),
          ]),
        ]);
      });
    });

    group('Switch statement:', () {
      test('guarded', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?'),
          switch_(expr('Object'), [
            switchStatementMember(
              [wildcard().when(x.notEq(nullLiteral))],
              [checkReachable(true), checkPromoted(x, 'int')],
            ),
            switchStatementMember(
              [default_],
              [checkReachable(true), checkNotPromoted(x)],
            ),
          ]),
        ]);
      });

      group('guard promotes later cases:', () {
        test('when pattern fully covers the scrutinee type', () {
          // `case _ when x == null:` promotes `x` to non-null in later cases,
          // because the implicit type of `_` fully covers the scrutinee type.
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            switch_(expr('Object?'), [
              wildcard().when(x.eq(nullLiteral)).then([break_()]),
              wildcard().then([checkPromoted(x, 'int')]),
            ]),
          ]);
        });

        test('when pattern does not fully cover the scrutinee type', () {
          // `case String _ when x == null:` does not promote `x` to non-null in
          // later cases, because the type `String` does not fully cover the
          // scrutinee type.
          var x = Var('x');
          h.run([
            declare(x, type: 'int?'),
            switch_(expr('Object?'), [
              wildcard(type: 'String').when(x.eq(nullLiteral)).then([break_()]),
              wildcard().then([checkNotPromoted(x)]),
            ]),
          ]);
        });
      });

      test('promotes scrutinee', () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, type: 'num'),
          switch_(x, [
            switchStatementMember(
              [y.pattern(type: 'int')],
              [checkReachable(true), checkPromoted(x, 'int')],
            ),
            switchStatementMember(
              [default_],
              [checkReachable(true), checkNotPromoted(x)],
            ),
          ]),
        ]);
      });

      test('implicit break', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'Object'),
          switch_(expr('Object'), [
            switchStatementMember([wildcard(type: 'int')], [x.as_('int')]),
            switchStatementMember([default_], [return_()]),
          ]),
          checkReachable(true),
          checkPromoted(x, 'int'),
        ]);
      });

      group('exhaustiveness:', () {
        test('exhaustive', () {
          h.addExhaustiveness('E', true);
          h.run([
            switch_(expr('E'), [
              switchStatementMember([expr('E').pattern], [return_()]),
            ]),
            checkReachable(false),
          ]);
        });

        test('non-exhaustive', () {
          h.run([
            switch_(expr('int'), [
              switchStatementMember([intLiteral(0).pattern], [return_()]),
            ]),
            checkReachable(true),
          ]);
        });
      });

      group('pre-patterns exhaustiveness:', () {
        test('exhaustive', () {
          h.disablePatterns();
          h.run([
            switch_(expr('E'), [
              switchStatementMember([expr('E').pattern], [return_()]),
            ], isLegacyExhaustive: true),
            checkReachable(false),
          ]);
        });

        test('non-exhaustive', () {
          h.disablePatterns();
          h.run([
            switch_(expr('E'), [
              switchStatementMember([expr('E').pattern], [return_()]),
            ], isLegacyExhaustive: false),
            checkReachable(true),
          ]);
        });
      });

      test('empty exhaustive', () {
        // This can happen if a class is marked `sealed` but has no subclasses.
        // Note that exhaustiveness checking of "always exhaustive" types is
        // deferred until a later analysis stage (so that it can take constant
        // evaluation into account), so flow analysis simply assumes that the
        // switch is exhaustive without checking, and sets the
        // `requiresExhaustivenessValidation` flag to let the client know that
        // exhaustiveness checking must be performed later.  Had this been a
        // real compilation (and not just a unit test), exhaustiveness checking
        // would later confirm that the class `C` has no subclasses, or report
        // a compile-time error.
        h.addExhaustiveness('C', true);
        h.run([
          switch_(expr('C'), [], expectRequiresExhaustivenessValidation: true),
          checkReachable(false),
        ]);
      });

      group('Nested:', () {
        test('scrutinee type', () {
          // Verify that the inner switch's matched value type doesn't bleed out
          // to the next case in the outer switch.
          h.run([
            switch_(expr('int'), [
              wildcard(expectInferredType: 'int').when(expr('bool')).then([
                switch_(expr('String'), [
                  wildcard(expectInferredType: 'String').then([]),
                ]),
              ]),
              wildcard(expectInferredType: 'int').then([]),
            ]),
          ]);
        });

        test('scrutinee reference', () {
          // Verify that the inner switch's scrutinee reference is properly
          // distinguished from the outer switch's scrutinee reference.
          var x = Var('x');
          var y = Var('x');
          h.run([
            declare(x, initializer: expr('Object')),
            declare(y, initializer: expr('Object')),
            switch_(x, [
              wildcard(type: 'num').then([
                checkPromoted(x, 'num'),
                checkNotPromoted(y),
                switch_(y, [
                  wildcard(type: 'int')
                      .then([checkPromoted(x, 'num'), checkPromoted(y, 'int')]),
                  default_.then([return_()]),
                ]),
                checkPromoted(x, 'num'),
                checkPromoted(y, 'int'),
              ]),
              wildcard(type: 'String')
                  .then([checkPromoted(x, 'String'), checkNotPromoted(y)]),
            ]),
          ]);
        });
      });

      test('reassigned scrutinee var no longer promotes', () {
        var x = Var('x');
        // Note that the second `wildcard(type: 'int')` doesn't promote `x`
        // because it's been reassigned.  But it does still promote the
        // scrutinee in the RHS of the `&&`.
        h.run(
          [
            declare(x, initializer: expr('Object')),
            switch_(x, [
              wildcard(type: 'int')
                  .and(
                    wildcard(expectInferredType: 'int')..errorId = 'WILDCARD1',
                  )
                  .then([checkPromoted(x, 'int')]),
              wildcard()
                  .when(second(x.write(expr('Object')), expr('bool')))
                  .then([break_()]),
              wildcard(type: 'int')
                  .and(
                    wildcard(expectInferredType: 'int')..errorId = 'WILDCARD2',
                  )
                  .then([checkNotPromoted(x)]),
            ]),
          ],
          expectedErrors: {
            'unnecessaryWildcardPattern(pattern: WILDCARD1, '
                'kind: logicalAndPatternOperand)',
            'unnecessaryWildcardPattern(pattern: WILDCARD2, '
                'kind: logicalAndPatternOperand)',
          },
        );
      });

      test('cached scrutinee retains promoted type even if scrutinee var '
          'reassigned', () {
        var x = Var('x');
        var y = Var('y');
        // `x` is promoted at the time the scrutinee is cached.  Therefore, even
        // though `case _ where f(x = ...)` de-promotes `x`, the promoted type
        // is still used for type inference in the later `case var y`.
        h.run([
          declare(x, initializer: expr('Object')),
          x.as_('int'),
          checkPromoted(x, 'int'),
          switch_(x, [
            wildcard().when(second(x.write(expr('Object')), expr('bool'))).then(
              [break_()],
            ),
            y.pattern(expectInferredType: 'int').then([checkNotPromoted(x)]),
          ]),
        ]);
      });

      test('synthetic break inserted even in unreachable cases', () {
        // In this example, the second case is unreachable, so technically it
        // doesn't matter whether it ends in a synthetic break.  However, to
        // avoid confusion on the part of the CFE and back-end developers, we go
        // ahead and put in the synthetic break anyhow.
        h.run([
          switch_(expr('Object'), [
            wildcard().then([intLiteral(0)]),
            wildcard().then([intLiteral(1)]),
          ]).checkIR(
            'switch(expr(Object), '
            'case(heads(head(wildcardPattern(matchedType: Object), true, '
            'variables()), variables()), block(stmt(0), synthetic-break())), '
            'case(heads(head(wildcardPattern(matchedType: Object), true, '
            'variables()), variables()), '
            'block(stmt(1), synthetic-break())))',
          ),
        ]);
      });

      test('error type does not make following cases unreachable', () {
        // We don't know the correct type, so recover by expecting that the
        // following cases still will be useful once the error is fixed.
        h.run([
          switch_(expr('num'), [
            wildcard(type: 'error').then([checkReachable(true)]),
            wildcard().then([checkReachable(true)]),
          ]),
        ]);
      });

      group('Joins promotions of scrutinee:', () {
        test('First case more promoted', () {
          var x = Var('x');
          // ` case num() && int(): case num():` retains promotion to `num`
          h.run([
            declare(x, initializer: expr('Object')),
            switch_(x, [
              switchStatementMember(
                [
                  objectPattern(
                    requiredType: 'num',
                    fields: [],
                  ).and(objectPattern(requiredType: 'int', fields: [])),
                  objectPattern(requiredType: 'num', fields: []),
                ],
                [checkPromoted(x, 'num')],
              ),
            ]),
          ]);
        });

        test('Second case more promoted', () {
          var x = Var('x');
          // `case num(): case num() && int():` retains promotion to `num`
          h.run([
            declare(x, initializer: expr('Object')),
            switch_(x, [
              switchStatementMember(
                [
                  objectPattern(requiredType: 'num', fields: []),
                  objectPattern(
                    requiredType: 'num',
                    fields: [],
                  ).and(objectPattern(requiredType: 'int', fields: [])),
                ],
                [checkPromoted(x, 'num')],
              ),
            ]),
          ]);
        });
      });

      group('Joins explicitly declared variables:', () {
        test('First var promoted', () {
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            switch_(expr('(int, int?)'), [
              switchStatementMember(
                [
                  recordPattern([
                    intLiteral(0).pattern.recordField(),
                    x1.pattern(type: 'int?').nullCheck.recordField(),
                  ]),
                  recordPattern([
                    intLiteral(1).pattern.recordField(),
                    x2.pattern(type: 'int?').recordField(),
                  ]),
                ],
                [checkNotPromoted(x)],
              ),
            ]),
          ]);
        });

        test('Second var promoted', () {
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            switch_(expr('(int, int?)'), [
              switchStatementMember(
                [
                  recordPattern([
                    intLiteral(0).pattern.recordField(),
                    x1.pattern(type: 'int?').recordField(),
                  ]),
                  recordPattern([
                    intLiteral(1).pattern.recordField(),
                    x2.pattern(type: 'int?').nullCheck.recordField(),
                  ]),
                ],
                [checkNotPromoted(x)],
              ),
            ]),
          ]);
        });

        test('Both vars promoted', () {
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            switch_(expr('int?'), [
              switchStatementMember(
                [
                  x1.pattern(type: 'int?').nullCheck,
                  x2.pattern(type: 'int?').nullCheck,
                ],
                [checkPromoted(x, 'int')],
              ),
            ]),
          ]);
        });

        test('Promoted via when clause', () {
          // Equivalent Dart code:
          //     switch (... as (int, int?)) {
          //       case (0, int? x?):
          //       case (1, int? x) where x != null:
          //         x; // Should be promoted to non-null
          //     }
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            switch_(expr('(int, int?)'), [
              switchStatementMember(
                [
                  recordPattern([
                    intLiteral(0).pattern.recordField(),
                    x1.pattern(type: 'int?').nullCheck.recordField(),
                  ]),
                  recordPattern([
                    intLiteral(1).pattern.recordField(),
                    x2.pattern(type: 'int?').recordField(),
                  ]).when(x2.notEq(nullLiteral)),
                ],
                [checkPromoted(x, 'int')],
              ),
            ]),
          ]);
        });

        test('Complex example', () {
          // This is based on the code sample from
          // https://github.com/dart-lang/sdk/issues/51644, except that the type
          // of the scrutinee has been changed from `dynamic` to `Object?`.
          var a1 = Var('a', identity: 'a1');
          var a2 = Var('a', identity: 'a2');
          var a3 = Var('a', identity: 'a3');
          var a = PatternVariableJoin('a', expectedComponents: [a1, a2, a3]);
          h.run([
            switch_(expr('Object?'), [
              switchStatementMember(
                [
                  a1.pattern(type: 'String?').nullCheck.when(a1.is_('Never')),
                  a2.pattern(type: 'String?').when(a2.notEq(nullLiteral)),
                  a3
                      .pattern(type: 'String?')
                      .nullAssert
                      .when(a3.eq(intLiteral(1))),
                ],
                [checkPromoted(a, 'String')],
              ),
            ]),
          ]);
        });

        test('Join variable is promotable', () {
          var x1 = Var('x', identity: 'x1');
          var x2 = Var('x', identity: 'x2');
          var x = PatternVariableJoin('x', expectedComponents: [x1, x2]);
          h.run([
            switch_(expr('int?'), [
              switchStatementMember(
                [x1.pattern(type: 'int?').nullCheck, x2.pattern(type: 'int?')],
                [checkNotPromoted(x), x.nonNullAssert, checkPromoted(x, 'int')],
              ),
            ]),
          ]);
        });
      });

      group("Sets join variable assigned even if variable doesn't appear in "
          "every case", () {
        test('Variable in first case only', () {
          var x1 = Var('x', identity: 'x1');
          var x = PatternVariableJoin('x', expectedComponents: [x1]);
          // `x` is considered assigned inside the case body (even though it's
          // not actually assigned by both patterns) because this avoids
          // redundant errors.
          h.run([
            switch_(expr('num?'), [
              switchStatementMember(
                [x1.pattern().nullCheck, wildcard()],
                [
                  checkAssigned(x, true),
                  // Also verify that the join variable is promotable
                  checkNotPromoted(x),
                  x.as_('int'),
                  checkPromoted(x, 'int'),
                ],
              ),
            ]),
          ]);
        });

        test('Variable in second case only', () {
          var x1 = Var('x', identity: 'x1');
          var x = PatternVariableJoin('x', expectedComponents: [x1]);
          // `x` is considered assigned inside the case body (even though it's
          // not actually assigned by both patterns) because this avoids
          // redundant errors.
          h.run([
            switch_(expr('int?'), [
              switchStatementMember(
                [wildcard().nullCheck, x1.pattern()],
                [
                  checkAssigned(x, true),
                  // Also verify that the join variable is promotable
                  checkNotPromoted(x),
                  x.nonNullAssert,
                  checkPromoted(x, 'int'),
                ],
              ),
            ]),
          ]);
        });
      });

      group('Trivial exhaustiveness:', () {
        // Although flow analysis doesn't attempt to do full exhaustiveness
        // checking on switch statements, it understands that if any single case
        // fully covers the matched value type, the switch statement is
        // exhaustive.  (Such a switch is called "trivially exhaustive").
        //
        // Note that we don't test all possible patterns, because the flow
        // analysis logic for detecting trivial exhaustiveness builds on the
        // logic for tracking the "unmatched" state, which is tested elsewhere.
        test('exhaustive', () {
          h.run([
            switch_(expr('Object'), [
              wildcard().then([return_()]),
            ]),
            checkReachable(false),
          ]);
        });

        test('exhaustive but a reachable switch case completes', () {
          // In this case, even though the switch is trivially exhaustive, the
          // code after the switch is reachable because one of the reachable
          // switch cases completes normally.
          h.run([
            switch_(expr('Object'), [
              wildcard(type: 'int').then([checkReachable(true)]),
              wildcard().then([return_()]),
            ]),
            checkReachable(true),
          ]);
        });

        test('exhaustive but an unreachable switch case completes', () {
          // In this case, even though the `int` case completes normally, that
          // case is unreachable, so the code after the switch is unreachable.
          h.run([
            switch_(expr('Object'), [
              wildcard().then([return_()]),
              wildcard(type: 'int').then([checkReachable(false)]),
            ]),
            checkReachable(false),
          ]);
        });

        test('exhaustive but a reachable switch case breaks', () {
          // In this case, even though the switch is trivially exhaustive, the
          // code after the switch is reachable because one of the reachable
          // switch cases ends in a break.
          h.run([
            switch_(expr('Object'), [
              wildcard(type: 'int').then([checkReachable(true), break_()]),
              wildcard().then([return_()]),
            ]),
            checkReachable(true),
          ]);
        });

        test('exhaustive but an unreachable switch case breaks', () {
          // In this case, even though the `int` case breaks, that case is
          // unreachable, so the code after the switch is unreachable.
          h.run([
            switch_(expr('Object'), [
              wildcard().then([return_()]),
              wildcard(type: 'int').then([checkReachable(false), break_()]),
            ]),
            checkReachable(false),
          ]);
        });

        test('not exhaustive', () {
          h.run([
            switch_(expr('Object'), [
              wildcard(type: 'int').then([return_()]),
            ]),
            checkReachable(true),
          ]);
        });
      });
    });

    group('Variable pattern:', () {
      group('covers matched type:', () {
        test('without promotion candidate', () {
          // In `if(<some int> case num x) ...`, the `else` branch should be
          // unreachable because the type `num` fully covers the type `int`.
          var x = Var('x');
          h.run([
            ifCase(
              expr('int'),
              x.pattern(type: 'num'),
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ]);
        });

        test('with promotion candidate', () {
          // In `if(x case num y) ...`, the `else` branch should be unreachable
          // because the type `num` fully covers the type `int`.
          var x = Var('x');
          var y = Var('y');
          h.run([
            declare(x, type: 'int'),
            ifCase(
              x,
              y.pattern(type: 'num'),
              [checkReachable(true), checkNotPromoted(x)],
              [checkReachable(false), checkNotPromoted(x)],
            ),
          ]);
        });

        test('matched type is extension type', () {
          h.addSuperInterfaces('E', (_) => [Type('Object?')]);
          h.addExtensionTypeErasure('E', 'int');
          var x = Var('x');
          h.run([
            ifCase(
              expr('E'),
              x.pattern(type: 'int'),
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ]);
        });

        test('known type is extension type', () {
          h.addSuperInterfaces('E', (_) => [Type('Object?')]);
          h.addExtensionTypeErasure('E', 'int');
          var x = Var('x');
          h.run([
            ifCase(
              expr('int'),
              x.pattern(type: 'E'),
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ]);
        });
      });

      group("doesn't cover matched type:", () {
        test('without promotion candidate', () {
          // In `if(<some num> case int x) ...`, the `else` branch should be
          // reachable because the type `int` doesn't fully cover the type
          // `num`.
          var x = Var('x');
          h.run([
            ifCase(
              expr('num'),
              x.pattern(type: 'int'),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]);
        });

        group('with promotion candidate:', () {
          test('without factor', () {
            var x = Var('x');
            var y = Var('y');
            h.run([
              declare(x, type: 'num'),
              ifCase(
                x,
                y.pattern(type: 'int'),
                [checkReachable(true), checkPromoted(x, 'int')],
                [checkReachable(true), checkNotPromoted(x)],
              ),
            ]);
          });

          test('with factor', () {
            var x = Var('x');
            var y = Var('y');
            h.run([
              declare(x, type: 'int?'),
              ifCase(
                x,
                y.pattern(type: 'Null'),
                [checkReachable(true), checkPromoted(x, 'Null')],
                [checkReachable(true), checkPromoted(x, 'int')],
              ),
            ]);
          });
        });
      });

      test("Subpattern doesn't promote scrutinee", () {
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(x, initializer: expr('Object')),
          ifCase(
            x,
            objectPattern(
              requiredType: 'num',
              fields: [y.pattern(type: 'int').recordField('sign')],
            ),
            [
              checkPromoted(x, 'num'),
              // TODO(paulberry): should promote `x.sign` to `int`.
            ],
          ),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        var z = Var('z');
        h.run([
          declare(x, initializer: expr('Object?')),
          ifCase(
            x,
            wildcard()
                .as_('int')
                .and(y.pattern(type: 'num'))
                .and(z.pattern(expectInferredType: 'int')),
            [checkPromoted(x, 'int')],
          ),
        ]);
      });

      test('Promotes to non-nullable if matched type is non-nullable', () {
        // When the matched value type is non-nullable, and the variable's
        // declared type is nullable, a successful match promotes the variable.
        // This allows a case pattern of the form `T? x?` to promote `x` to
        // non-nullable `T`.
        var x = Var('x');
        h.run([
          ifCase(expr('Object'), x.pattern(type: 'int?'), [
            checkPromoted(x, 'int'),
          ]),
        ]);
      });

      test('Does not promote to non-nullable if matched type is `Null`', () {
        // Since `Null` is handled specially by `TypeOperations.classifyType`,
        // make sure that we don't accidentally promote the variable to
        // non-nullable when the matched value type is `Null`.
        var x = Var('x');
        h.run([
          ifCase(expr('Null'), x.pattern(type: 'int?'), [checkNotPromoted(x)]),
        ]);
      });

      group('Demonstrated type:', () {
        test('Subtype of matched value type', () {
          var x = Var('x');
          var y = Var('y');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(x, recordPattern([y.pattern(type: 'int').recordField()]), [
              checkPromoted(x, '(int,)'),
            ]),
          ]);
        });

        test('Supertype of matched value type', () {
          var x = Var('x');
          var y = Var('y');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(
              x,
              recordPattern([y.pattern(type: 'Object').recordField()]),
              [checkNotPromoted(x)],
            ),
          ]);
        });

        test('Unrelated to matched value type', () {
          var x = Var('x');
          var y = Var('y');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(
              x,
              recordPattern([y.pattern(type: 'String').recordField()]),
              [checkNotPromoted(x)],
            ),
          ]);
        });
      });

      test('Promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        var x = Var('x');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), x.pattern(type: 'int'), [
            checkPromoted(c.property('_property'), 'int'),
          ]),
        ]);
      });

      test('Promotable property, target changed', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        var x = Var('x');
        var y = Var('y');
        h.run([
          declare(c, initializer: expr('C')),
          switch_(c.property('_property'), [
            x.pattern(type: 'int').when(expr('bool')).then([
              checkPromoted(c.property('_property'), 'int'),
            ]),
            wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
              break_(),
            ]),
            y.pattern(type: 'int').then([
              checkNotPromoted(c.property('_property')),
            ]),
          ]),
        ]);
      });

      test('Non-promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: false);
        var c = Var('c');
        var x = Var('x');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), x.pattern(type: 'int'), [
            checkNotPromoted(c.property('_property')),
          ]),
        ]);
      });
    });

    group('Wildcard pattern:', () {
      group('covers matched type:', () {
        test('without promotion candidate', () {
          // In `if(<some int> case num _) ...`, the `else` branch should be
          // unreachable because the type `num` fully covers the type `int`.
          h.run([
            ifCase(
              expr('int'),
              wildcard(type: 'num'),
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ]);
        });

        test('with promotion candidate', () {
          // In `if(x case num _) ...`, the `else` branch should be unreachable
          // because the type `num` fully covers the type `int`.
          var x = Var('x');
          h.run([
            declare(x, type: 'int'),
            ifCase(
              x,
              wildcard(type: 'num'),
              [checkReachable(true), checkNotPromoted(x)],
              [checkReachable(false), checkNotPromoted(x)],
            ),
          ]);
        });
      });

      group("doesn't cover matched type:", () {
        test('without promotion candidate', () {
          // In `if(<some num> case int _) ...`, the `else` branch should be
          // reachable because the type `int` doesn't fully cover the type
          // `num`.
          h.run([
            ifCase(
              expr('num'),
              wildcard(type: 'int'),
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ]);
        });

        group('with promotion candidate:', () {
          test('without factor', () {
            var x = Var('x');
            h.run([
              declare(x, type: 'num'),
              ifCase(
                x,
                wildcard(type: 'int'),
                [checkReachable(true), checkPromoted(x, 'int')],
                [checkReachable(true), checkNotPromoted(x)],
              ),
            ]);
          });

          test('with factor', () {
            var x = Var('x');
            h.run([
              declare(x, type: 'int?'),
              ifCase(
                x,
                wildcard(type: 'Null'),
                [checkReachable(true), checkPromoted(x, 'Null')],
                [checkReachable(true), checkPromoted(x, 'int')],
              ),
            ]);
          });
        });
      });

      test("Subpattern doesn't promote scrutinee", () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          ifCase(
            x,
            objectPattern(
              requiredType: 'num',
              fields: [wildcard(type: 'int').recordField('sign')],
            ),
            [
              checkPromoted(x, 'num'),
              // TODO(paulberry): should promote `x.sign` to `int`.
            ],
          ),
        ]);
      });

      test("Doesn't demote", () {
        var x = Var('x');
        var y = Var('y');
        h.run(
          [
            declare(x, initializer: expr('Object?')),
            ifCase(
              x,
              wildcard()
                  .as_('int')
                  .and(wildcard(type: 'num')..errorId = 'WILDCARD')
                  .and(y.pattern(expectInferredType: 'int')),
              [checkPromoted(x, 'int')],
            ),
          ],
          expectedErrors: {
            'unnecessaryWildcardPattern(pattern: WILDCARD, '
                'kind: logicalAndPatternOperand)',
          },
        );
      });

      group('Demonstrated type:', () {
        test('Subtype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(x, recordPattern([wildcard(type: 'int').recordField()]), [
              checkPromoted(x, '(int,)'),
            ]),
          ]);
        });

        test('Supertype of matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(x, recordPattern([wildcard(type: 'Object').recordField()]), [
              checkNotPromoted(x),
            ]),
          ]);
        });

        test('Unrelated to matched value type', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('(num,)')),
            ifCase(x, recordPattern([wildcard(type: 'String').recordField()]), [
              checkNotPromoted(x),
            ]),
          ]);
        });
      });

      test('Promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), wildcard(type: 'int'), [
            checkPromoted(c.property('_property'), 'int'),
          ]),
        ]);
      });

      test('Promotable property, target changed', () {
        h.addMember('C', '_property', 'Object', promotable: true);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          switch_(c.property('_property'), [
            wildcard(type: 'int')
                .when(expr('bool'))
                .then([checkPromoted(c.property('_property'), 'int')]),
            wildcard().when(second(c.write(expr('C')), expr('bool'))).then([
              break_(),
            ]),
            wildcard(type: 'int')
                .then([checkNotPromoted(c.property('_property'))]),
          ]),
        ]);
      });

      test('Non-promotable property', () {
        h.addMember('C', '_property', 'Object', promotable: false);
        var c = Var('c');
        h.run([
          declare(c, initializer: expr('C')),
          ifCase(c.property('_property'), wildcard(type: 'int'), [
            checkNotPromoted(c.property('_property')),
          ]),
        ]);
      });
    });

    test('Pattern inside guard', () {
      // Roughly equivalent Dart code:
      //     FutureOr<int> x = ...;
      //     FutureOr<String> y = ...;
      //     if (x case int _ when f(() {
      //           if (y case String _) {
      //             /* x promoted to `int` */
      //             /* y promoted to `String` */
      //           } else {
      //             /* x promoted to `int` */
      //             /* y promoted to `Future<String>` */
      //           }
      //         }, throw ...)) {
      //       /* unreachable (due to `throw`) */
      //     } else {
      //       /* x promoted to `Future<int>` */
      //     }
      // For this to be analyzed correctly, flow analysis needs to avoid mixing
      // up the "unmatched" state from the outer and inner pattern matches.
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, initializer: expr('FutureOr<int>')),
        declare(y, initializer: expr('FutureOr<String>')),
        ifCase(
          x,
          wildcard(type: 'int').when(
            second(
              localFunction([
                ifCase(
                  y,
                  wildcard(type: 'String'),
                  [checkPromoted(x, 'int'), checkPromoted(y, 'String')],
                  [checkPromoted(x, 'int'), checkPromoted(y, 'Future<String>')],
                ),
              ]),
              throw_(expr('Object')),
            ),
          ),
          [checkReachable(false)],
          [checkReachable(true), checkPromoted(x, 'Future<int>')],
        ),
      ]);
    });

    test('Error type does not trigger unnecessary wildcard warning', () {
      h.run([
        ifCase(
          expr('num'),
          wildcard(type: 'int').and(wildcard(type: 'error')),
          [],
        ),
      ]);
    });

    group('Split points:', () {
      test('Guarded', () {
        // This test verifies that for a guarded pattern, the join of the two
        // "unmatched" control flow paths corresponds to a split point at the
        // beginning of the pattern.
        var i = Var('i');
        h.run([
          declare(i, initializer: expr('int?')),
          ifCase(
            second(throw_(expr('Object')), expr('int')).checkType('int'),
            objectPattern(
              requiredType: 'int',
              fields: [],
            ).when(i.eq(nullLiteral)),
            [],
            [
              // There is a join point here, joining the flow control paths
              // where (a) the pattern `int()` failed to match and (b) the
              // guard `i == null` was not satisfied. Since the scrutinee has
              // type `int`, and the pattern is `int()`, the pattern is
              // guaranteed to match, so path (a) is unreachable. Path (b) is
              // also unreachable due to the fact that the scrutinee throws,
              // but since the split point is the beginning of the pattern,
              // path (b) is reachable from the split point. So the promotion
              // implied by (b) is preserved after the join.
              checkPromoted(i, 'int'),
              // Note that due to the `throw` in the scrutinee, this code is
              // unreachable.
              checkReachable(false),
            ],
          ),
        ]);
      });

      test('Logical-or', () {
        // This test verifies that for a logical-or pattern, the join of the two
        // "matched" control flow paths corresponds to a split point at the
        // beginning of the top level pattern.
        var x = Var('x');
        h.run([
          ifCase(
            expr('(Null, Null, int?)'),
            recordPattern([
                  relationalPattern('!=', nullLiteral).recordField(),
                  wildcard().recordField(),
                  wildcard().recordField(),
                ])
                // At this point, control flow is unreachable due to the fact
                // that the `!= null` pattern in the first field of the
                // record pattern above can never match the type `Null`.
                .and(
                  recordPattern([
                    wildcard().recordField(),
                    relationalPattern('!=', nullLiteral).recordField(),
                    wildcard().recordField(),
                  ])
                  // At this point, control flow is unreachable for a
                  // second reason: because the `!= null` pattern in the
                  // second field of the record pattern above can never
                  // match the type `Null`.
                  .or(
                    recordPattern([
                      wildcard().recordField(),
                      wildcard().recordField(),
                      wildcard().nullCheck.recordField(),
                    ]),
                    // At this point, the third field of the scrutinee
                    // is promoted from `int?` to `int`, due to the
                    // null check pattern.
                  ),
                  // At this point, there is a control flow join between the
                  // two branches of the logical-or pattern. Since the split
                  // point corresponding to the control flow join is at the
                  // beginning of the top level pattern, both branches are
                  // considered unreachable, so neither is favored in the
                  // join, and therefore, the promotion from the second
                  // branch is lost.
                )
                .and(
                  // The record pattern below matches `x` to the unpromoted
                  // type of the third field of the scrutinee, so we just
                  // have to verify that it has the expected type of `int?`.
                  recordPattern([
                    wildcard().recordField(),
                    wildcard().recordField(),
                    x.pattern(expectInferredType: 'int?').recordField(),
                  ]),
                ),
            [
              // As a sanity check, confirm that the overall pattern
              // can't ever match.
              checkReachable(false),
            ],
          ),
        ]);
      });
    });
  });

  group('Sound flow analysis:', () {
    group('<nonNull> as Null:', () {
      test('When enabled, is guaranteed to throw', () {
        h.run([expr('int').as_('Null'), checkReachable(false)]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([expr('int').as_('Null'), checkReachable(true)]);
      });
    });

    group('<Null> as <nonNullable>:', () {
      test('When enabled, is guaranteed to throw', () {
        h.run([expr('Null').as_('int'), checkReachable(false)]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([expr('Null').as_('int'), checkReachable(true)]);
      });
    });

    group('<nonNull> is Null:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('int').is_('Null'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('int').is_('Null'),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<nonNull> is! Null:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('int').is_('Null', isInverted: true),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('int').is_('Null', isInverted: true),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<Null> is <nonNullable>:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('Null').is_('int'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('Null').is_('int'),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<Null> is! <nonNullable>:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('Null').is_('int', isInverted: true),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('Null').is_('int', isInverted: true),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<nonNullable> == <Null>:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('int').eq(expr('Null')),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('int').eq(expr('Null')),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<nonNullable> != <Null>:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('int').notEq(expr('Null')),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('int').notEq(expr('Null')),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<Null> == <nonNullable>:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('Null').eq(expr('int')),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('Null').eq(expr('int')),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<Null> != <nonNullable>:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('Null').notEq(expr('int')),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, no effect', () {
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('Null').notEq(expr('int')),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<Null> == <Null>:', () {
      test('When enabled, is guaranteed true', () {
        h.run([
          if_(
            expr('Null').eq(expr('Null')),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, is guaranteed true', () {
        // Flow analysis has considered `<Null> == <Null>` as "guaranteed to be
        // true" since its inception.
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('Null').eq(expr('Null')),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('<Null> != <Null>:', () {
      test('When enabled, is guaranteed false', () {
        h.run([
          if_(
            expr('Null').notEq(expr('Null')),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, is guaranteed false', () {
        // Flow analysis has considered `<Null> != <Null>` as "guaranteed to be
        // false" since its inception.
        h.disableSoundFlowAnalysis();
        h.run([
          if_(
            expr('Null').notEq(expr('Null')),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('== pattern:', () {
      test("When enabled, null pattern can't match non-nullable types", () {
        h.run([
          ifCase(
            expr('int'),
            relationalPattern('==', nullLiteral),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, null pattern can even match non-nullable types', () {
        // Due to mixed mode unsoundness, attempting to match `null` to a
        // non-nullable type can still succeed, so in order to avoid
        // unsoundness escalation, it's important that the matching case is
        // considered reachable.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('int'),
            relationalPattern('==', nullLiteral),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('!= pattern:', () {
      test("When enabled, null pattern can't match non-nullable types", () {
        h.run([
          ifCase(
            expr('int'),
            relationalPattern('!=', nullLiteral),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, null pattern can even match non-nullable types', () {
        // Due to mixed mode unsoundness, attempting to match `null` to a
        // non-nullable type can still succeed, so in order to avoid
        // unsoundness escalation, it's important that the matching case is
        // considered reachable.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('int'),
            relationalPattern('!=', nullLiteral),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('null pattern:', () {
      test("When enabled, null pattern can't match non-nullable types", () {
        h.run([
          ifCase(
            expr('int'),
            nullLiteral.pattern,
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, null pattern can even match non-nullable types', () {
        // Due to mixed mode unsoundness, attempting to match `null` to a
        // non-nullable type can still succeed, so in order to avoid unsoundness
        // escalation, it's important that the matching case is considered
        // reachable.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('int'),
            nullLiteral.pattern,
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('<nonNull>?.foo(<expr>)', () {
      test('When enabled, guaranteed to execute <expr>', () {
        h.addMember('C', 'foo', 'dynamic');
        var x = Var('x');
        h.run([
          declare(x, type: 'int'),
          expr('C')
              .invokeMethod(isNullAware: true, 'foo', [x.write(expr('int'))]),
          checkAssigned(x, true),
        ]);
      });

      test('When disabled, not guaranteed to execute <expr>', () {
        h.disableSoundFlowAnalysis();
        h.addMember('C', 'foo', 'dynamic');
        var x = Var('x');
        h.run([
          declare(x, type: 'int'),
          expr('C')
              .invokeMethod(isNullAware: true, 'foo', [x.write(expr('int'))]),
          checkAssigned(x, false),
        ]);
      });
    });

    group('<nonNull>?..foo(<expr>)', () {
      test('When enabled, guaranteed to execute <expr>', () {
        h.addMember('C', 'foo', 'dynamic');
        var x = Var('x');
        h.run([
          declare(x, type: 'int'),
          expr('C').cascade(isNullAware: true, [
            (e) => e.invokeMethod('foo', [x.write(expr('int'))]),
          ]),
          checkAssigned(x, true),
        ]);
      });

      test('When disabled, not guaranteed to execute <expr>', () {
        h.disableSoundFlowAnalysis();
        h.addMember('C', 'foo', 'dynamic');
        var x = Var('x');
        h.run([
          declare(x, type: 'int'),
          expr('C').cascade(isNullAware: true, [
            (e) => e.invokeMethod('foo', [x.write(expr('int'))]),
          ]),
          checkAssigned(x, false),
        ]);
      });
    });

    group('<nonNullable> ?? <expr>', () {
      test('When enabled, <expr> is dead', () {
        h.run([expr('int').ifNull(checkReachable(false))]);
      });

      test('When disabled, <expr> is live', () {
        h.disableSoundFlowAnalysis();
        h.run([expr('int').ifNull(checkReachable(true))]);
      });
    });

    group('{ ?<nonNullable>: <expr> }', () {
      test('When enabled, guaranteed to execute <expr>', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int'),
          mapLiteral(keyType: 'dynamic', valueType: 'dynamic', [
            mapEntry(expr('int'), x.write(expr('int')), isKeyNullAware: true),
          ]),
          checkAssigned(x, true),
        ]);
      });

      test('When disabled, guaranteed to execute <expr>', () {
        // Flow analysis has considered `{ ?<nonNullable>: <expr> }` as
        // guaranteed to execute <expr> since null-aware map entries were added
        // to the language.
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          declare(x, type: 'int'),
          mapLiteral(keyType: 'dynamic', valueType: 'dynamic', [
            mapEntry(expr('int'), x.write(expr('int')), isKeyNullAware: true),
          ]),
          checkAssigned(x, true),
        ]);
      });
    });

    group('{ ?<Null>: <expr> }', () {
      test('When enabled, guaranteed to skip execution of <expr>', () {
        h.run([
          mapLiteral(keyType: 'dynamic', valueType: 'dynamic', [
            mapEntry(expr('Null'), checkReachable(false), isKeyNullAware: true),
          ]),
        ]);
      });

      test('When disabled, not guaranteed to skip execution of <expr>', () {
        // Note: it would always have been sound for flow analysis to reason
        // that `{ ?<Null>: <expr> }` was guaranteed to skip execution of
        // `<expr>` (even when flow analysis had to assume that code might be
        // running in unsound null safety mode). But this functionality wasn't
        // implemented. It's been added as part of `sound-flow-analysis`; this
        // test verifies that the old behavior is preserved when
        // `sound-flow-analysis` is disabled.
        h.disableSoundFlowAnalysis();
        h.run([
          mapLiteral(keyType: 'dynamic', valueType: 'dynamic', [
            mapEntry(expr('Null'), checkReachable(true), isKeyNullAware: true),
          ]),
        ]);
      });
    });

    group('? pattern applied to non-nullable type', () {
      test('When enabled, guaranteed to match', () {
        h.run(
          [
            ifCase(
              expr('int'),
              wildcard().nullCheck..errorId = 'nullCheck',
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ],
          expectedErrors: {
            'matchedTypeIsStrictlyNonNullable(pattern: nullCheck, '
                'matchedType: int)',
          },
        );
      });

      test('When disabled, not guaranteed to match', () {
        h.disableSoundFlowAnalysis();
        h.run(
          [
            ifCase(
              expr('int'),
              wildcard().nullCheck..errorId = 'nullCheck',
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ],
          expectedErrors: {
            'matchedTypeIsStrictlyNonNullable(pattern: nullCheck, '
                'matchedType: int)',
          },
        );
      });
    });

    group('Map pattern', () {
      test('When enabled, guaranteed to match non-nullable map', () {
        h.run(
          [
            ifCase(
              expr('Map<int, int>'),
              mapPattern([])..errorId = 'mapPattern',
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ],
          expectedErrors: {'emptyMapPattern(pattern: mapPattern)'},
        );
      });

      test('When disabled, not guaranteed to match non-nullable map', () {
        h.disableSoundFlowAnalysis();
        h.run(
          [
            ifCase(
              expr('Map<int, int>'),
              mapPattern([])..errorId = 'mapPattern',
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ],
          expectedErrors: {'emptyMapPattern(pattern: mapPattern)'},
        );
      });
    });

    group('Null() pattern with non-nullable matched value type', () {
      test('When enabled, guaranteed not to match', () {
        h.run([
          ifCase(
            expr('int'),
            objectPattern(requiredType: 'Null', fields: []),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('int'),
            objectPattern(requiredType: 'Null', fields: []),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('Null _ pattern with non-nullable matched value type', () {
      test('When enabled, guaranteed not to match', () {
        h.run([
          ifCase(
            expr('int'),
            wildcard(type: 'Null'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('int'),
            wildcard(type: 'Null'),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('Null variable pattern with non-nullable matched value type', () {
      test('When enabled, guaranteed not to match', () {
        var x = Var('x');
        h.run([
          ifCase(
            expr('int'),
            x.pattern(type: 'Null'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          ifCase(
            expr('int'),
            x.pattern(type: 'Null'),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('Non-nullable cast pattern with Null matched value type', () {
      test('When enabled, guaranteed not to match', () {
        h.run([
          ifCase(
            expr('Null'),
            wildcard().as_('int'),
            [checkReachable(false)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        // Note: it would always have been sound for flow analysis to reason
        // that `_ as int` was guaranteed not to match `Null` (even when flow
        // analysis had to assume that code might be running in unsound null
        // safety mode). But this functionality wasn't implemented. It's been
        // added as part of `sound-flow-analysis`; this test verifies that the
        // old behavior is preserved when `sound-flow-analysis` is disabled.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            wildcard().as_('int'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Nullable cast pattern with Null matched value type', () {
      test('When enabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable cast
        // patterns is not over-broad.
        h.run(
          [
            ifCase(
              expr('Null'),
              wildcard().as_('int?')..errorId = 'castPattern',
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ],
          expectedErrors: {
            'matchedTypeIsSubtypeOfRequired(pattern: castPattern, '
                'matchedType: Null, requiredType: int?)',
          },
        );
      });

      test('When disabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable cast
        // patterns is not over-broad.
        h.disableSoundFlowAnalysis();
        h.run(
          [
            ifCase(
              expr('Null'),
              wildcard().as_('int?')..errorId = 'castPattern',
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ],
          expectedErrors: {
            'matchedTypeIsSubtypeOfRequired(pattern: castPattern, '
                'matchedType: Null, requiredType: int?)',
          },
        );
      });
    });

    group('Null cast pattern with Null matched value type', () {
      test('When enabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable cast
        // patterns is not over-broad.
        h.run(
          [
            ifCase(
              expr('Null'),
              wildcard().as_('Null')..errorId = 'castPattern',
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ],
          expectedErrors: {
            'matchedTypeIsSubtypeOfRequired(pattern: castPattern, '
                'matchedType: Null, requiredType: Null)',
          },
        );
      });

      test('When disabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable cast
        // patterns is not over-broad.
        h.disableSoundFlowAnalysis();
        h.run(
          [
            ifCase(
              expr('Null'),
              wildcard().as_('Null')..errorId = 'castPattern',
              [checkReachable(true)],
              [checkReachable(false)],
            ),
          ],
          expectedErrors: {
            'matchedTypeIsSubtypeOfRequired(pattern: castPattern, '
                'matchedType: Null, requiredType: Null)',
          },
        );
      });
    });

    group('Non-nullable variable pattern with Null matched value type', () {
      test('When enabled, guaranteed not to match', () {
        var x = Var('x');
        h.run([
          ifCase(
            expr('Null'),
            x.pattern(type: 'int'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        // Note: it would always have been sound for flow analysis to reason
        // that `int x` was guaranteed not to match `Null` (even when flow
        // analysis had to assume that code might be running in unsound null
        // safety mode). But this functionality wasn't implemented. It's been
        // added as part of `sound-flow-analysis`; this test verifies that the
        // old behavior is preserved when `sound-flow-analysis` is disabled.
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          ifCase(
            expr('Null'),
            x.pattern(type: 'int'),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('Nullable variable pattern with Null matched value type', () {
      test('When enabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable variable
        // patterns is not over-broad.
        var x = Var('x');
        h.run([
          ifCase(
            expr('Null'),
            x.pattern(type: 'int?'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable variable
        // patterns is not over-broad.
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          ifCase(
            expr('Null'),
            x.pattern(type: 'int?'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Null variable pattern with Null matched value type', () {
      test('When enabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable variable
        // patterns is not over-broad.
        var x = Var('x');
        h.run([
          ifCase(
            expr('Null'),
            x.pattern(type: 'Null'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable variable
        // patterns is not over-broad.
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          ifCase(
            expr('Null'),
            x.pattern(type: 'Null'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('List pattern with Null matched value type', () {
      test('When enabled, guaranteed not to match', () {
        h.run([
          ifCase(
            expr('Null'),
            listPattern([]),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        // Note: it would always have been sound for flow analysis to reason
        // that `[]` was guaranteed not to match `Null` (even when flow analysis
        // had to assume that code might be running in unsound null safety
        // mode). But this functionality wasn't implemented. It's been added as
        // part of `sound-flow-analysis`; this test verifies that the old
        // behavior is preserved when `sound-flow-analysis` is disabled.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            listPattern([]),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('Map pattern with Null matched value type', () {
      test('When enabled, guaranteed not to match', () {
        h.run(
          [
            ifCase(
              expr('Null'),
              mapPattern([])..errorId = 'mapPattern',
              [checkReachable(false)],
              [checkReachable(true)],
            ),
          ],
          expectedErrors: {'emptyMapPattern(pattern: mapPattern)'},
        );
      });

      test('When disabled, might match', () {
        // Note: it would always have been sound for flow analysis to reason
        // that `{}` was guaranteed not to match `Null` (even when flow analysis
        // had to assume that code might be running in unsound null safety
        // mode). But this functionality wasn't implemented. It's been added as
        // part of `sound-flow-analysis`; this test verifies that the old
        // behavior is preserved when `sound-flow-analysis` is disabled.
        h.disableSoundFlowAnalysis();
        h.run(
          [
            ifCase(
              expr('Null'),
              mapPattern([])..errorId = 'mapPattern',
              [checkReachable(true)],
              [checkReachable(true)],
            ),
          ],
          expectedErrors: {'emptyMapPattern(pattern: mapPattern)'},
        );
      });
    });

    group('Non-nullable object pattern with Null matched value type', () {
      test('When enabled, guaranteed not to match', () {
        h.run([
          ifCase(
            expr('Null'),
            objectPattern(requiredType: 'int', fields: []),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        // Note: it would always have been sound for flow analysis to reason
        // that `int()` was guaranteed not to match `Null` (even when flow
        // analysis had to assume that code might be running in unsound null
        // safety mode). But this functionality wasn't implemented. It's been
        // added as part of `sound-flow-analysis`; this test verifies that the
        // old behavior is preserved when `sound-flow-analysis` is disabled.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            objectPattern(requiredType: 'int', fields: []),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('Nullable object pattern with Null matched value type', () {
      test('When enabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable object
        // patterns is not over-broad.
        h.run([
          ifCase(
            expr('Null'),
            objectPattern(requiredType: 'dynamic', fields: []),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable object
        // patterns is not over-broad.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            objectPattern(requiredType: 'dynamic', fields: []),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Null object pattern with Null matched value type', () {
      test('When enabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable object
        // patterns is not over-broad.
        h.run([
          ifCase(
            expr('Null'),
            objectPattern(requiredType: 'Null', fields: []),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable object
        // patterns is not over-broad.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            objectPattern(requiredType: 'Null', fields: []),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Record pattern with Null matched value type', () {
      test('When enabled, guaranteed not to match', () {
        h.run([
          ifCase(
            expr('Null'),
            recordPattern([wildcard().recordField()]),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        // Note: it would always have been sound for flow analysis to reason
        // that `(_,)` was guaranteed not to match `Null` (even when flow
        // analysis had to assume that code might be running in unsound null
        // safety mode). But this functionality wasn't implemented. It's been
        // added as part of `sound-flow-analysis`; this test verifies that the
        // old behavior is preserved when `sound-flow-analysis` is disabled.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            recordPattern([wildcard().recordField()]),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('Non-nullable wildcard pattern with Null matched value type', () {
      test('When enabled, guaranteed not to match', () {
        h.run([
          ifCase(
            expr('Null'),
            wildcard(type: 'int'),
            [checkReachable(false)],
            [checkReachable(true)],
          ),
        ]);
      });

      test('When disabled, might match', () {
        // Note: it would always have been sound for flow analysis to reason
        // that `int _` was guaranteed not to match `Null` (even when flow
        // analysis had to assume that code might be running in unsound null
        // safety mode). But this functionality wasn't implemented. It's been
        // added as part of `sound-flow-analysis`; this test verifies that the
        // old behavior is preserved when `sound-flow-analysis` is disabled.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            wildcard(type: 'int'),
            [checkReachable(true)],
            [checkReachable(true)],
          ),
        ]);
      });
    });

    group('Nullable wildcard pattern with Null matched value type', () {
      test('When enabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable wildcard
        // patterns is not over-broad.
        h.run([
          ifCase(
            expr('Null'),
            wildcard(type: 'int?'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable wildcard
        // patterns is not over-broad.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            wildcard(type: 'int?'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Null wildcard pattern with Null matched value type', () {
      test('When enabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable wildcard
        // patterns is not over-broad.
        h.run([
          ifCase(
            expr('Null'),
            wildcard(type: 'Null'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // This is just to check that the logic to handle non-nullable wildcard
        // patterns is not over-broad.
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('Null'),
            wildcard(type: 'Null'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Declared variable pattern with matching non-nullable types', () {
      test('When enabled, guaranteed to match', () {
        var x = Var('x');
        h.run([
          ifCase(
            expr('int'),
            x.pattern(type: 'int'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // Flow analysis has considered `int x` as guaranteed to match a value
        // with static type `int` since patterns were added to the language
        // (even though that was not technically guaranteed to be the case when
        // running in unsound null safety mode).
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          ifCase(
            expr('int'),
            x.pattern(type: 'int'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('List pattern', () {
      test('When enabled, guaranteed to match non-nullable list', () {
        h.run([
          ifCase(
            expr('List<int>'),
            listPattern([restPattern()]),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match non-nullable list', () {
        // Flow analysis has considered a list pattern as guaranteed to match a
        // value with static type `List` since patterns were added to the
        // language (even though that was not technically guaranteed to be the
        // case when running in unsound null safety mode).
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('List<int>'),
            listPattern([restPattern()]),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Object pattern with matching non-nullable types', () {
      test('When enabled, guaranteed to match', () {
        h.run([
          ifCase(
            expr('int'),
            objectPattern(requiredType: 'int', fields: []),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // Flow analysis has considered an object pattern as guaranteed to match
        // a value with a matching static type since patterns were added to the
        // language (even though that was not technically guaranteed to be the
        // case when running in unsound null safety mode).
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('int'),
            objectPattern(requiredType: 'int', fields: []),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Record pattern with matching non-nullable type', () {
      test('When enabled, guaranteed to match', () {
        h.run([
          ifCase(
            expr('(int,)'),
            recordPattern([wildcard(type: 'int').recordField()]),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // Flow analysis has considered a record pattern as guaranteed to match
        // a value with a matching static type since patterns were added to the
        // language (even though that was not technically guaranteed to be the
        // case when running in unsound null safety mode).
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('(int,)'),
            recordPattern([wildcard(type: 'int').recordField()]),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Wildcard pattern with matching non-nullable types', () {
      test('When enabled, guaranteed to match', () {
        h.run([
          ifCase(
            expr('int'),
            wildcard(type: 'int'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });

      test('When disabled, guaranteed to match', () {
        // Flow analysis has considered `int _` as guaranteed to match a value
        // with static type `int` since patterns were added to the language
        // (even though that was not technically guaranteed to be the case when
        // running in unsound null safety mode).
        h.disableSoundFlowAnalysis();
        h.run([
          ifCase(
            expr('int'),
            wildcard(type: 'int'),
            [checkReachable(true)],
            [checkReachable(false)],
          ),
        ]);
      });
    });

    group('Null aware field access:', () {
      group('Non-cascaded:', () {
        test('When disabled, does not see previous promotions', () {
          h.disableSoundFlowAnalysis();
          h.addMember('A', '_i', 'int?', promotable: true);
          var a = Var('a');
          h.run([
            declare(a, initializer: expr('A')),
            a.property('_i').nonNullAssert,
            // `a._i` is promoted now.
            a.property('_i').checkType('int'),
            // But `a?._i` is not.
            a.property('_i', isNullAware: true).checkType('int?'),
          ]);
        });

        test('When enabled, sees previous promotions', () {
          h.addMember('A', '_i', 'int?', promotable: true);
          var a = Var('a');
          h.run([
            declare(a, initializer: expr('A')),
            a.property('_i').nonNullAssert,
            // `a._i` is promoted now.
            a.property('_i').checkType('int'),
            // And so is `a?._i`.
            a.property('_i', isNullAware: true).checkType('int'),
          ]);
        });

        test('When disabled, cannot promote', () {
          h.disableSoundFlowAnalysis();
          h.addMember('A', '_i', 'int?', promotable: true);
          var a = Var('a');
          h.run([
            declare(a, initializer: expr('A')),
            a.property('_i', isNullAware: true).nonNullAssert,
            // `a._i` is not promoted.
            a.property('_i').checkType('int?'),
            // But had the field access not been null aware, it would have been
            // promoted.
            a.property('_i').nonNullAssert,
            a.property('_i').checkType('int'),
          ]);
        });

        test('When enabled, can promote', () {
          h.addMember('A', '_i', 'int?', promotable: true);
          var a = Var('a');
          h.run([
            declare(a, initializer: expr('A')),
            a.property('_i').checkType('int?'),
            a.property('_i', isNullAware: true).nonNullAssert,
            // `a._i` is promoted.
            a.property('_i').checkType('int'),
          ]);
        });

        test('In conditional expression', () {
          h.addMember('A', '_i', 'int?', promotable: true);
          var a = Var('a');
          h.run([
            declare(a, initializer: expr('A')),
            expr('bool')
                .conditional(nullLiteral, a.property('_i', isNullAware: true)),
          ]);
        });
      });

      group('Cascaded:', () {
        test('When disabled, sees previous promotions', () {
          h.disableSoundFlowAnalysis();
          h.addMember('A', '_i', 'int?', promotable: true);
          var a = Var('a');
          h.run([
            declare(a, initializer: expr('A')),
            a.property('_i').nonNullAssert,
            // `a._i` is promoted now.
            a.property('_i').checkType('int'),
            // And `a?.._i` is promoted.
            a.cascade(isNullAware: true, [
              (placeholder) => placeholder.property('_i').checkType('int'),
            ]),
          ]);
        });

        test('When enabled, sees previous promotions', () {
          h.addMember('A', '_i', 'int?', promotable: true);
          var a = Var('a');
          h.run([
            declare(a, initializer: expr('A')),
            a.property('_i').nonNullAssert,
            // `a._i` is promoted now.
            a.property('_i').checkType('int'),
            // And `a?.._i` is promoted.
            a.cascade(isNullAware: true, [
              (placeholder) => placeholder.property('_i').checkType('int'),
            ]),
          ]);
        });
      });
    });

    group('When disabled, may promote to mutual subtypes:', () {
      test('Type cast', () {
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<Object?>')),
          x.as_('List<dynamic>'),
          checkPromoted(x, 'List<dynamic>'),
        ]);
      });

      test('Type check', () {
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<Object?>')),
          if_(x.is_(isInverted: true, 'List<dynamic>'), [return_()]),
          checkPromoted(x, 'List<dynamic>'),
        ]);
      });

      test('Type of interest promotion', () {
        // Note: to work around the fact that a full demotion clears types of
        // interest (see https://github.com/dart-lang/language/issues/4380),
        // this test starts with a variable of type `dynamic` and promotes it
        // first to `List<Object?>?` and then to `List<dynamic>`. This ensures
        // that the write that follows (which writes a value of type
        // `List<Object?>?`) does not fully demote the variable, so the types of
        // interest will be preserved.
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('dynamic')),
          x.as_('List<Object?>?'),
          // `x` is now promoted to `List<Object?>?` and `List<Object?>` is a
          // type of interest
          checkPromoted(x, 'List<Object?>?'),
          x.as_('List<dynamic>'),
          // `x` is now promoted to `List<dynamic>` and `List<dynamic>` is a
          // type of interest.
          checkPromoted(x, 'List<dynamic>'),
          x.write(expr('List<Object?>?')),
          // `x` is now demoted back to `List<Object?>?`.
          checkPromoted(x, 'List<Object?>?'),
          x.write(expr('List<Object?>')),
          // `x` is now promoted to `List<Object?>`.
          checkPromoted(x, 'List<Object?>'),
          x.write(expr('List<void>')),
          // Type of interest promotion rejected `List<Object?>` (because it was
          // the already-promoted type), but accepted `List<dynamic>`.
          checkPromoted(x, 'List<dynamic>'),
        ]);
      });

      group('Finally clause:', () {
        test('Variable', () {
          h.disableSoundFlowAnalysis();
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            try_([x.as_('List<Object?>'), checkPromoted(x, 'List<Object?>')])
                .finally_([
                  checkNotPromoted(x),
                  x.as_('List<dynamic>'),
                  checkPromoted(x, 'List<dynamic>'),
                ]),
            // After the try/finally, the promotions in the try block are
            // layered over the promotions in the finally block (see
            // https://github.com/dart-lang/language/issues/4382), so the
            // promotion to `List<Object?>` layers over the promotion to
            // `List<dynamic>`.
            checkPromoted(x, 'List<Object?>'),
          ]);
        });

        test('Promotable property of unmodified variable', () {
          h.disableSoundFlowAnalysis();
          h.addMember('C', '_property', 'Object?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            try_([
              x.property('_property').as_('List<Object?>'),
              checkPromoted(x.property('_property'), 'List<Object?>'),
            ]).finally_([
              checkNotPromoted(x),
              x.property('_property').as_('List<dynamic>'),
              checkPromoted(x.property('_property'), 'List<dynamic>'),
            ]),
            // After the try/finally, the promotions in the try block are
            // layered over the promotions in the finally block (see
            // https://github.com/dart-lang/language/issues/4382), so the
            // promotion to `List<Object?>` layers over the promotion to
            // `List<dynamic>`.
            checkPromoted(x.property('_property'), 'List<Object?>'),
          ]);
        });

        test('Promotable property of modified variable', () {
          h.disableSoundFlowAnalysis();
          h.addMember('C', '_property', 'Object?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            try_([
              x.write(expr('C')),
              x.property('_property').as_('List<dynamic>'),
              checkPromoted(x.property('_property'), 'List<dynamic>'),
            ]).finally_([
              checkNotPromoted(x),
              x.property('_property').as_('List<Object?>'),
              checkPromoted(x.property('_property'), 'List<Object?>'),
            ]),
            // After the try/finally, the promotions in the finally block are
            // layered over the promotions in the try block (see
            // https://github.com/dart-lang/language/issues/4382), so the
            // promotion to `List<Object?>` layers over the promotion to
            // `List<dynamic>`.
            checkPromoted(x.property('_property'), 'List<Object?>'),
          ]);
        });
      });

      test('Boolean variable', () {
        h.disableSoundFlowAnalysis();
        var x = Var('x');
        var b = Var('b');
        h.run([
          declare(x, initializer: expr('Object?')),
          declare(b, initializer: x.is_('List<Object?>')),
          checkNotPromoted(x),
          x.as_('List<dynamic>'),
          checkPromoted(x, 'List<dynamic>'),
          if_(b, [
            // The promotion to `List<Object?>`, captured at the declaration
            // site of `b`, is layered over the promotion to `List<dynamic>`.
            checkPromoted(x, 'List<Object?>'),
          ]),
        ]);
      });
    });

    group('When enabled, do not promote to mutual subtypes:', () {
      test('Type cast', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<Object?>')),
          x.as_('List<dynamic>'),
          checkNotPromoted(x),
        ]);
      });

      test('Type check', () {
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<Object?>')),
          if_(x.is_(isInverted: true, 'List<dynamic>'), [return_()]),
          checkNotPromoted(x),
        ]);
      });

      test('Type of interest promotion', () {
        // Note: to work around the fact that a full demotion clears types of
        // interest (see https://github.com/dart-lang/language/issues/4380),
        // this test starts with a variable of type `dynamic` and promotes it
        // first to `List<Object?>?` and then to `List<dynamic>`. This ensures
        // that the write that follows (which writes a value of type
        // `List<Object?>?`) does not fully demote the variable, so the types of
        // interest will be preserved.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('dynamic')),
          x.as_('List<Object?>?'),
          // `x` is now promoted to `List<Object?>?` and `List<Object?>` is a
          // type of interest
          checkPromoted(x, 'List<Object?>?'),
          x.as_('List<dynamic>'),
          // `x` is now promoted to `List<dynamic>` and `List<dynamic>` is a
          // type of interest.
          checkPromoted(x, 'List<dynamic>'),
          x.write(expr('List<Object?>?')),
          // `x` is now demoted back to `List<Object?>?`.
          checkPromoted(x, 'List<Object?>?'),
          x.write(expr('List<Object?>')),
          // `x` is now promoted to `List<Object?>`.
          checkPromoted(x, 'List<Object?>'),
          x.write(expr('List<void>')),
          // Type of interest promotion rejected `List<Object?>` (because it was
          // the already-promoted type) and `List<dynamic>` (because it is a
          // mutual subtype with the already-promoted type).
          checkPromoted(x, 'List<Object?>'),
        ]);
      });

      group('Finally clause:', () {
        test('Variable', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('Object?')),
            try_([x.as_('List<Object?>'), checkPromoted(x, 'List<Object?>')])
                .finally_([
                  checkNotPromoted(x),
                  x.as_('List<dynamic>'),
                  checkPromoted(x, 'List<dynamic>'),
                ]),
            // After the try/finally, the promotions in the finally block are
            // layered over the promotions in the try block, so the
            // promotion to `List<dynamic>` layers over the promotion to
            // `List<Object?>`. But since the two types are mutual subtypes, the
            // promotion to `List<dynamic>` is discarded, leaving only the
            // promotion to `List<Object?>`.
            checkPromoted(x, 'List<Object?>'),
          ]);
        });

        test('Promotable property of unmodified variable', () {
          h.addMember('C', '_property', 'Object?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            try_([
              x.property('_property').as_('List<Object?>'),
              checkPromoted(x.property('_property'), 'List<Object?>'),
            ]).finally_([
              checkNotPromoted(x),
              x.property('_property').as_('List<dynamic>'),
              checkPromoted(x.property('_property'), 'List<dynamic>'),
            ]),
            // After the try/finally, the promotions in the finally block are
            // layered over the promotions in the try block, so the
            // promotion to `List<dynamic>` layers over the promotion to
            // `List<Object?>`. But since the two types are mutual subtypes, the
            // promotion to `List<dynamic>` is discarded, leaving only the
            // promotion to `List<Object?>`.
            checkPromoted(x.property('_property'), 'List<Object?>'),
          ]);
        });

        test('Promotable property of modified variable', () {
          h.addMember('C', '_property', 'Object?', promotable: true);
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('C')),
            try_([
              x.write(expr('C')),
              x.property('_property').as_('List<dynamic>'),
              checkPromoted(x.property('_property'), 'List<dynamic>'),
            ]).finally_([
              checkNotPromoted(x),
              x.property('_property').as_('List<Object?>'),
              checkPromoted(x.property('_property'), 'List<Object?>'),
            ]),
            // After the try/finally, the promotions in the finally block are
            // layered over the promotions in the try block (see
            // https://github.com/dart-lang/language/issues/4382), so the
            // promotion to `List<Object?>` layers over the promotion to
            // `List<dynamic>`. But since the two types are mutual subtypes, the
            // promotion to `List<Object?>` is discarded, leaving only the
            // promotion to `List<dynamic>`.
            checkPromoted(x.property('_property'), 'List<dynamic>'),
          ]);
        });
      });

      test('Boolean variable', () {
        var x = Var('x');
        var b = Var('b');
        h.run([
          declare(x, initializer: expr('Object?')),
          declare(b, initializer: x.is_('List<Object?>')),
          checkNotPromoted(x),
          x.as_('List<dynamic>'),
          checkPromoted(x, 'List<dynamic>'),
          if_(b, [
            // The promotion to `List<Object?>`, captured at the declaration
            // site of `b`, is layered over the promotion to `List<dynamic>`.
            // But since the two types are mutual subtypes, the promotion to
            // `List<Object?>` is discarded, leaving only the promotion to
            // `List<dynamic>`.
            checkPromoted(x, 'List<dynamic>'),
          ]),
        ]);
      });
    });

    group('Try/finally layering order:', () {
      group('Local variables:', () {
        late Var x, y;

        setUp(() {
          x = Var('x');
          y = Var('y');
        });

        void checkPromotionsAfterTryFinally(List<ProtoStatement> expectations) {
          h.run([
            declare(x, initializer: expr('Object')),
            declare(y, initializer: expr('Object')),
            try_([
              x.as_('num'),
              y.as_('int'),
              checkPromoted(x, 'num'),
              checkPromoted(y, 'int'),
            ]).finally_([
              // Neither `x` nor `y` is promoted at this point, because in
              // principle an exception could have occurred at any point in the
              // `try` block.
              checkNotPromoted(x),
              checkNotPromoted(y),
              x.as_('int'),
              y.as_('num'),
              checkPromoted(x, 'int'),
              checkPromoted(y, 'num'),
            ]),
            ...expectations,
          ]);
        }

        test('When disabled, promotions in `finally` applied first', () {
          h.disableSoundFlowAnalysis();
          checkPromotionsAfterTryFinally([
            // After the try/finally, both `x` and `y` are fully promoted to
            // `int`. But since the promotions from the `try` block are layered
            // over the promotions from the `finally` block, `x` has promotion
            // chain `[int]`, whereas `y` has promotion chain `[num, int]`.
            checkPromotionChain(x, ['int']),
            checkPromotionChain(y, ['num', 'int']),
          ]);
        });

        test('When enabled, promotions in `try` applied first', () {
          checkPromotionsAfterTryFinally([
            // After the try/finally, both `x` and `y` are fully promoted to
            // `int`. But since the promotions from the `finally` block are
            // layered over the promotions from the `try` block, `x` has
            // promotion chain `[num, int]`, whereas `y` has promotion chain
            // `[int]`.
            checkPromotionChain(x, ['num', 'int']),
            checkPromotionChain(y, ['int']),
          ]);
        });
      });

      group('Fields of unmodified local variables:', () {
        late Var x, y;

        setUp(() {
          x = Var('x');
          y = Var('y');
        });

        void checkPromotionsAfterTryFinally(List<ProtoStatement> expectations) {
          h.addMember('C', '_f', 'Object', promotable: true);
          h.run([
            declare(x, initializer: expr('C')),
            declare(y, initializer: expr('C')),
            try_([
              x.property('_f').as_('num'),
              y.property('_f').as_('int'),
              checkPromoted(x.property('_f'), 'num'),
              checkPromoted(y.property('_f'), 'int'),
            ]).finally_([
              // Neither `x._f` nor `y._f` is promoted at this point, because in
              // principle an exception could have occurred at any point in the
              // `try` block.
              checkNotPromoted(x.property('_f')),
              checkNotPromoted(y.property('_f')),
              x.property('_f').as_('int'),
              y.property('_f').as_('num'),
              checkPromoted(x.property('_f'), 'int'),
              checkPromoted(y.property('_f'), 'num'),
            ]),
            ...expectations,
          ]);
        }

        test('When disabled, promotions in `finally` applied first', () {
          h.disableSoundFlowAnalysis();
          checkPromotionsAfterTryFinally([
            // After the try/finally, both `x._f` and `y._f` are fully promoted
            // to `int`. But since the promotions from the `try` block are
            // layered over the promotions from the `finally` block, `x._f` has
            // promotion chain `[int]`, whereas `y._f` has promotion chain
            // `[num, int]`.
            checkPromotionChain(x.property('_f'), ['int']),
            checkPromotionChain(y.property('_f'), ['num', 'int']),
          ]);
        });

        test('When enabled, promotions in `try` applied first', () {
          checkPromotionsAfterTryFinally([
            // After the try/finally, both `x._f` and `y._f` are fully promoted
            // to `int`. But since the promotions from the `finally` block are
            // layered over the promotions from the `try` block, `x._f` has
            // promotion chain `[num, int]`, whereas `y._f` has promotion chain
            // `[int]`.
            checkPromotionChain(x.property('_f'), ['num', 'int']),
            checkPromotionChain(y.property('_f'), ['int']),
          ]);
        });
      });

      group('Fields of local variables modified in try clause:', () {
        late Var x, y;

        setUp(() {
          x = Var('x');
          y = Var('y');
        });

        void checkPromotionsAfterTryFinally(List<ProtoStatement> expectations) {
          h.addMember('C', '_f', 'Object', promotable: true);
          h.run([
            declare(x, initializer: expr('C')),
            declare(y, initializer: expr('C')),
            try_([
              x.write(expr('C')),
              y.write(expr('C')),
              x.property('_f').as_('num'),
              y.property('_f').as_('int'),
              checkPromoted(x.property('_f'), 'num'),
              checkPromoted(y.property('_f'), 'int'),
            ]).finally_([
              // Neither `x._f` nor `y._f` is promoted at this point, because in
              // principle an exception could have occurred at any point in the
              // `try` block.
              checkNotPromoted(x.property('_f')),
              checkNotPromoted(y.property('_f')),
              x.property('_f').as_('int'),
              y.property('_f').as_('num'),
              checkPromoted(x.property('_f'), 'int'),
              checkPromoted(y.property('_f'), 'num'),
            ]),
            ...expectations,
          ]);
        }

        test('When disabled, promotions in `try` applied first', () {
          h.disableSoundFlowAnalysis();
          checkPromotionsAfterTryFinally([
            // After the try/finally, both `x._f` and `y._f` are fully promoted
            // to `int`. But since the promotions from the `finally` block are
            // layered over the promotions from the `try` block, `x._f` has
            // promotion chain `[num, int]`, whereas `y._f` has promotion chain
            // `[int]`.
            checkPromotionChain(x.property('_f'), ['num', 'int']),
            checkPromotionChain(y.property('_f'), ['int']),
          ]);
        });

        test('When enabled, promotions in `try` applied first', () {
          checkPromotionsAfterTryFinally([
            // After the try/finally, both `x._f` and `y._f` are fully promoted
            // to `int`. But since the promotions from the `finally` block are
            // layered over the promotions from the `try` block, `x._f` has
            // promotion chain `[num, int]`, whereas `y._f` has promotion chain
            // `[int]`.
            checkPromotionChain(x.property('_f'), ['num', 'int']),
            checkPromotionChain(y.property('_f'), ['int']),
          ]);
        });
      });
    });

    test('When disabled, full demotion clears types of interest', () {
      var x = Var('x');
      h.disableSoundFlowAnalysis();
      h.run([
        declare(x, initializer: expr('Object')),
        x.as_('num'),
        checkPromoted(x, 'num'),
        x.write(expr('String')),
        checkNotPromoted(x),
        x.write(expr('num')),
        checkNotPromoted(x),
      ]);
    });

    test('When enabled, full demotion preserves types of interest', () {
      var x = Var('x');
      h.run([
        declare(x, initializer: expr('Object')),
        x.as_('num'),
        checkPromoted(x, 'num'),
        x.write(expr('String')),
        checkNotPromoted(x),
        x.write(expr('num')),
        checkPromoted(x, 'num'),
      ]);
    });

    group('False branch for trivially satisfied "is" test:', () {
      group('When enabled, sets unreachable:', () {
        test('Promotable target', () {
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('int')),
            if_(x.is_('int', isInverted: true), [
              checkNotPromoted(x),
              checkReachable(false),
            ]),
          ]);
        });

        test('Non-promotable target', () {
          h.run([
            if_(expr('int').is_('int', isInverted: true), [
              checkReachable(false),
            ]),
          ]);
        });
      });

      group('When disabled, leaves reachable:', () {
        test('Promotable target', () {
          h.disableSoundFlowAnalysis();
          var x = Var('x');
          h.run([
            declare(x, initializer: expr('int')),
            if_(x.is_('int', isInverted: true), [
              checkNotPromoted(x),
              checkReachable(true),
            ]),
          ]);
        });

        test('Non-promotable target', () {
          h.disableSoundFlowAnalysis();
          h.run([
            if_(expr('int').is_('int', isInverted: true), [
              checkReachable(true),
            ]),
          ]);
        });
      });
    });
  });

  group('Demotion and type of interest promotion:', () {
    test('Partial demotion', () {
      // Promote `Object` to `num`, and then `int`, then assigning a `double`
      // demotes to `num`.
      var x = Var('x');
      h.run([
        declare(x, initializer: expr('Object')),
        x.as_('num'),
        x.as_('int'),
        checkPromoted(x, 'int'),
        x.write(expr('double')),
        checkPromoted(x, 'num'),
      ]);
    });

    test('Full demotion', () {
      // Promote `Object` to `num` and then `int`, then assigning a `String`
      // demotes to `Object`
      var x = Var('x');
      h.run([
        declare(x, initializer: expr('Object')),
        x.as_('num'),
        x.as_('int'),
        checkPromoted(x, 'int'),
        x.write(expr('String')),
        checkNotPromoted(x),
      ]);
    });

    group('Types of interest:', () {
      test('NonNull(declared) is a type of interest', () {
        // Declared type is `num?`; assigning a `num` promotes to `num`.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('num?')),
          checkNotPromoted(x),
          x.write(expr('num')),
          checkPromoted(x, 'num'),
        ]);
      });

      test('Invalid type does not promote on assignment', () {
        // Declared type is `num?`; assigning an invalid type does not promote
        // to `num`.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('num?')),
          checkNotPromoted(x),
          x.write(expr('error')),
          checkNotPromoted(x),
        ]);
      });

      test('Invalid type does not promote on declaration', () {
        // Declared type is `num?`; initializing an invalid type does not
        // promote to `num`.
        var x = Var('x');
        h.run([
          declare(x, type: 'num?', initializer: expr('error')),
          checkNotPromoted(x),
        ]);
      });

      test('Untested type is not a type of interest', () {
        // Declared type is `Object`; assigning an `int` does not promote.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          checkNotPromoted(x),
          x.write(expr('int')),
          checkNotPromoted(x),
        ]);
      });

      test('Tested type is a type of interest', () {
        // Declared type is `Object`; assigning an `int` after testing `int`
        // promotes.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          if_(x.is_('int'), [], []),
          checkNotPromoted(x),
          x.write(expr('int')),
          checkPromoted(x, 'int'),
        ]);
      });

      test('NonNull of tested type is a type of interest', () {
        // Declared type is `Object`; assigning an `int` after testing `int?`
        // promotes to `int`.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          if_(x.is_('int?'), [], []),
          checkNotPromoted(x),
          x.write(expr('int')),
          checkPromoted(x, 'int'),
        ]);
      });
    });

    group('Choosing among types of interest:', () {
      test('If one type is a subtype of all the others, it is chosen', () {
        // Types of interest are `List<num>` and `List<Object>`; writing
        // `List<int>` causes promotion to `List<num>`, because `List<num>` is a
        // subtype of `List<Object>`.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          if_(x.is_('List<num>'), [], []),
          if_(x.is_('List<Object>'), [], []),
          checkNotPromoted(x),
          x.write(expr('List<int>')),
          checkPromoted(x, 'List<num>'),
        ]);
      });

      test('If no type is a subtype of all the others, no promotion', () {
        // Types of interest are `List<Object?>` and `List<dynamic>`. Since
        // these are mutual subytpes, neither is preferred over the other. So
        // assignment of `List<int>` does not promote, even though both
        // `List<Object?>` and `List<dynamic>` are promotion candidates.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          if_(x.is_('List<Object?>'), [], []),
          if_(x.is_('List<dynamic>'), [], []),
          checkNotPromoted(x),
          x.write(expr('List<int>')),
          checkNotPromoted(x),
        ]);
      });

      test('If a type of interest matches exactly, it is chosen', () {
        // Types of interest are `List<Object?>` and `List<dynamic>`. Since
        // these are mutual subytpes, neither is preferred over the other. But
        // assignment of `List<Object?>` promotes, because it matches one of the
        // types of interest exactly.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          if_(x.is_('List<Object?>'), [], []),
          if_(x.is_('List<dynamic>'), [], []),
          checkNotPromoted(x),
          x.write(expr('List<Object?>')),
          checkPromoted(x, 'List<Object?>'),
        ]);
      });

      test('Only supertypes of written type are considered', () {
        // Types of interest are `num` and `String`; writing `int` causes
        // promotion to `num`, because `int` is not a subtype of `String`.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('Object')),
          if_(x.is_('num'), [], []),
          if_(x.is_('String'), [], []),
          checkNotPromoted(x),
          x.write(expr('int')),
          checkPromoted(x, 'num'),
        ]);
      });

      test('Only subtypes of declared type are considered', () {
        // Declared type is `List<Object>`. Types of interest are `List<num>`
        // and `List<int?>`, but `List<int?>` is not a subtype of
        // `List<Object>`. Writing `List<int>` (which is a subtype of both types
        // of interest) causes promotion to `List<num>`, because `List<int?>` is
        // not a subtype of the declared type.
        var x = Var('x');
        h.run([
          declare(x, initializer: expr('List<Object>')),
          if_(x.is_('List<num>'), [], []),
          if_(x.is_('List<int?>'), [], []),
          checkNotPromoted(x),
          x.write(expr('List<int>')),
          checkPromoted(x, 'List<num>'),
        ]);
      });
    });
  });

  group('Anonymous methods:', () {
    test('Nested return targets', () {
      var branch1 = Var('branch1');
      var branch2 = Var('branch2');
      var branch3 = Var('branch3');
      h.run([
        declare(branch1),
        declare(branch2),
        declare(branch3),
        expr('int').invokeAnonymousMethod([
          if_(expr('bool'), [branch1.write(expr('int')), return_()]), // (1)
          expr('int').invokeAnonymousMethod([
            if_(expr('bool'), [branch2.write(expr('int')), return_()]), // (2)
          ], returnType: 'void'),
          // (2) jumps to here, but not (1) or (3)
          checkUnassigned(branch1, true),
          checkUnassigned(branch2, false),
          checkUnassigned(branch3, true),
          if_(expr('bool'), [branch3.write(expr('int')), return_()]), // (3)
        ], returnType: 'void'),
        // (1) and (3) jump to here
        checkUnassigned(branch1, false),
        checkUnassigned(branch2, false),
        checkUnassigned(branch3, false),
      ]);
    });

    test('Function expression inside an anonymous method', () {
      var branch1 = Var('branch1');
      var branch2 = Var('branch2');
      var branch3 = Var('branch3');
      h.run([
        declare(branch1),
        declare(branch2),
        declare(branch3),
        expr('int').invokeAnonymousMethod([
          if_(expr('bool'), [branch1.write(expr('int')), return_()]), // (1)
          localFunction([]),
          if_(expr('bool'), [branch2.write(expr('int')), return_()]), // (2)
        ], returnType: 'void'),
        // (1) and (2) jump to here
        checkUnassigned(branch1, false),
        checkUnassigned(branch2, false),
        expr('int').invokeAnonymousMethod([
          localFunction([
            if_(expr('bool'), [
              branch3.write(expr('int')),
              checkReachable(true),
              return_(),
            ]), // (3)
          ]),
          throw_(expr('int')),
        ], returnType: 'void'),
        // (3) does not jump to here
        checkReachable(false),
      ]);
    });

    test('Null-aware anonymous method invocation', () {
      var branch1 = Var('branch1');
      h.run([
        declare(branch1),
        expr('int?')
            .invokeAnonymousMethod(isNullAware: true, [
              branch1.write(expr('int')),
              checkUnassigned(branch1, false),
              checkAssigned(branch1, true),
              return_(),
            ], returnType: 'int')
            .invokeAnonymousMethod([
              // Null shorting has not terminated yet, so `branch1` is still
              // known to be assigned.
              checkUnassigned(branch1, false),
              checkAssigned(branch1, true),
            ], returnType: 'int'),
        // Null shorting has now terminated, so `branch1` is now neither
        // definitely assigned nor definitely unassigned.
        checkUnassigned(branch1, false),
        checkAssigned(branch1, false),
      ]);
    });

    test('Anonymous method with target having no ExpressionInfo', () {
      h.run([
        expr('A')
            .invokeAnonymousMethod([checkReachable(true)], returnType: 'void'),
      ]);
    });

    test('Anonymous method has a different notion of this', () {
      h.addMember('C', '_field', 'Object', promotable: true);
      h.thisType = 'C';
      h.run([
        this_.as_('C'),
        this_.property('_field').as_('num'),
        checkPromoted(this_.property('_field'), 'num'),
        expr('C').invokeAnonymousMethod([
          checkNotPromoted(this_.property('_field')),
          this_.property('_field').as_('int'),
          checkPromoted(this_.property('_field'), 'int'),
        ], returnType: 'void'),
        checkPromoted(this_.property('_field'), 'num'),
      ]);
    });

    test(
      'Anonymous method with target having ExpressionInfo but not a Reference',
      () {
        h.addMember('C', '_field', 'Object', promotable: true);
        h.thisType = 'C';
        h.run([
          this_.as_('C'),
          this_.property('_field').as_('num'),
          checkPromoted(this_.property('_field'), 'num'),
          expr('bool').conditional(expr('C'), expr('C')).invokeAnonymousMethod([
            checkNotPromoted(this_.property('_field')),
            this_.property('_field').as_('int'),
            checkPromoted(this_.property('_field'), 'int'),
          ], returnType: 'void'),
          checkPromoted(this_.property('_field'), 'num'),
        ]);
      },
    );

    test('Anonymous method promotes this._field '
        'from localVariable._field and vice versa', () {
      var x = Var('x');
      h.addMember('A', '_field', 'Object', promotable: true);
      h.run([
        declare(x, type: 'A', initializer: expr('A')),
        x.property('_field').as_('num'),
        x.invokeAnonymousMethod([
          checkPromoted(this_.property('_field'), 'num'),
          this_.property('_field').as_('int'),
        ], returnType: 'void'),
        checkPromoted(x.property('_field'), 'int'),
      ]);
    });

    test('Anonymous method promotes this._field '
        'from instanceVariable._field and vice versa', () {
      h.addMember('A', '_field', 'Object', promotable: true);
      h.addMember('B', '_subField', 'Object', promotable: true);
      h.thisType = 'A';
      h.run([
        this_.as_('A'),
        this_.property('_field').as_('B'),
        this_.property('_field').property('_subField').as_('num'),
        this_.property('_field').invokeAnonymousMethod([
          checkPromoted(this_.property('_subField'), 'num'),
          this_.property('_subField').as_('int'),
        ], returnType: 'void'),
        checkPromoted(this_.property('_field').property('_subField'), 'int'),
      ]);
    });

    test('Parameterized anonymous method has the same notion of this', () {
      h.addMember('C', '_field', 'Object', promotable: true);
      h.thisType = 'C';
      h.run([
        this_.as_('C'),
        this_.property('_field').as_('num'),
        checkPromoted(this_.property('_field'), 'num'),
        expr('C').invokeAnonymousMethod(isParameterless: false, [
          checkPromoted(this_.property('_field'), 'num'),
          this_.property('_field').as_('int'),
          checkPromoted(this_.property('_field'), 'int'),
        ], returnType: 'void'),
        checkPromoted(this_.property('_field'), 'int'),
      ]);
    });

    test('Parameterized anonymous method with target having ExpressionInfo '
        'but not a Reference', () {
      h.addMember('C', '_field', 'Object', promotable: true);
      h.thisType = 'C';
      h.run([
        this_.as_('C'),
        this_.property('_field').as_('num'),
        checkPromoted(this_.property('_field'), 'num'),
        expr('bool')
            .conditional(expr('C'), expr('C'))
            .invokeAnonymousMethod(isParameterless: false, [
              checkPromoted(this_.property('_field'), 'num'),
              this_.property('_field').as_('int'),
              checkPromoted(this_.property('_field'), 'int'),
            ], returnType: 'void'),
        checkPromoted(this_.property('_field'), 'int'),
      ]);
    });

    test('Parameterized anonymous method parameter '
        'does not inherit promotion', () {
      var x = Var('x');
      var p = Var('p');
      h.addMember('A', '_field', 'Object', promotable: true);
      h.thisType = 'A';
      h.run([
        declare(x, type: 'A', initializer: expr('A')),
        x.property('_field').as_('num'),
        x.invokeAnonymousMethod(isParameterless: false, parameter: p, [
          checkNotPromoted(p.property('_field')),
          p.property('_field').as_('int'),
        ], returnType: 'void'),
        checkPromoted(x.property('_field'), 'num'),
      ]);
    });

    test('Parameterized anonymous method does not promote parameter._field '
        'from instanceVariable._field or vice versa', () {
      var p = Var('p');
      h.addMember('A', '_field', 'B', promotable: true);
      h.addMember('B', '_subField', 'Object', promotable: true);
      h.thisType = 'A';
      h.run([
        this_.as_('A'),
        this_.property('_field').as_('B'),
        this_.property('_field').property('_subField').as_('num'),
        this_.property('_field').invokeAnonymousMethod(
          isParameterless: false,
          parameter: p,
          [
            checkNotPromoted(p.property('_subField')),
            p.property('_subField').as_('int'),
          ],
          returnType: 'void',
        ),
        checkPromoted(this_.property('_field').property('_subField'), 'num'),
      ]);
    });

    test('Anonymous method this serves as condition variable', () {
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        x.eq(nullLiteral).not.invokeAnonymousMethod(isParameterless: true, [
          this_.conditional(checkPromoted(x, 'int'), expr('bool')),
        ], returnType: 'bool'),
      ]);
    });

    test('Anonymous method this promotion tracked independently', () {
      h.addSuperInterfaces('C', (_) => [Type('Object')]);
      h.addSuperInterfaces('D', (_) => [Type('C'), Type('Object')]);
      h.addSuperInterfaces('E', (_) => [Type('C'), Type('Object')]);
      h.thisType = 'C';
      h.run([
        this_.as_('D'),
        checkPromoted(this_, 'D'),
        expr('C').invokeAnonymousMethod([
          checkNotPromoted(this_),
          this_.as_('E'),
          checkPromoted(this_, 'E'),
        ], returnType: 'void'),
        checkPromoted(this_, 'D'),
      ]);
    });
  });

  group('Horizontal inference:', () {
    test('Two arguments, second argument analyzed before first', () {
      h.addMember('C', 'm', 'void Function(void Function(), int)');
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'num', initializer: expr('num')),
        declare(y, type: 'num', initializer: expr('num')),
        // Promote y so that there will be an observable state change when the
        // write capture it becomes live.
        y.as_('int'),
        expr('C').invokeMethod(
          'm',
          [
            localFunction([
              checkPromoted(x, 'int'),
              checkNotPromoted(y),
              y.write(expr('num')),
            ]),
            x.as_('int'),
          ],
          argumentVisitOrder: [1, 0],
        ),
      ]);
    });

    test('Three arguments, last argument analyzed first', () {
      h.addMember(
        'C',
        'm',
        'void Function(void Function(), void Function(), int)',
      );
      var x = Var('x');
      h.run([
        declare(x, type: 'num', initializer: expr('num')),
        expr('C').invokeMethod(
          'm',
          [
            localFunction([checkPromoted(x, 'int')]),
            localFunction([checkPromoted(x, 'int')]),
            x.as_('int'),
          ],
          // Note that argument 1 is analyzed immediately after argument 0, but
          // it is still out of order, because argument 2 was analyzed first.
          argumentVisitOrder: [2, 0, 1],
        ),
        checkPromoted(x, 'int'),
      ]);
    });

    test('Out of order argument followed by in order arguments', () {
      h.addMember('C', 'm', 'void Function(void Function(), int, int, int)');
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'num', initializer: expr('num')),
        declare(y, type: 'num', initializer: expr('num')),
        // Promote y so that there will be an observable state change when the
        // write capture becomes live.
        y.as_('int'),
        expr('C').invokeMethod(
          'm',
          [
            localFunction([y.write(expr('num'))]),
            x.as_('int'),
            // These arguments are visited in order, and they have no flow
            // analysis effects of their own, so they don't record anything in
            // the log. Therefore the write capture performed by argument 0
            // (which escapes argument 0's out of order region) has to be
            // accounted for before argument 2 is visited.
            expr('int'),
            expr('int'),
          ],
          // Note that even though the last argument in source order is also the
          // last argument to be visited, argument 0 was visited out of order,
          // so its write capture needs to be accounted for at argument 2. No
          // further bookkeeping is needed at argument 3, since argument 2 was
          // visited immediately before it.
          argumentVisitOrder: [1, 0, 2, 3],
        ),
        checkNotPromoted(y),
      ]);
    });

    test('Nested out of order arguments', () {
      h.addMember('C', 'm', 'void Function(void Function(), int)');
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'num', initializer: expr('num')),
        declare(y, type: 'num', initializer: expr('num')),
        expr('C').invokeMethod(
          'm',
          [
            localFunction([
              checkPromoted(x, 'int'),
              checkNotPromoted(y),
              expr('C').invokeMethod(
                'm',
                [
                  localFunction([
                    checkPromoted(x, 'int'),
                    checkPromoted(y, 'int'),
                  ]),
                  y.as_('int'),
                ],
                argumentVisitOrder: [1, 0],
              ),
              checkPromoted(y, 'int'),
            ]),
            x.as_('int'),
          ],
          argumentVisitOrder: [1, 0],
        ),
        checkPromoted(x, 'int'),
        checkNotPromoted(y),
      ]);
    });
  });

  group('writtenAfter matches the visit order:', () {
    // These tests don't check anything explicitly. Instead, they rely on the
    // `FlowAnalysisPrePassChecker` (which is active when assertions are
    // enabled) to verify that the `writtenAfter` sets computed by mini_ast's
    // pre-pass are consistent with the order in which flow analysis visits the
    // code.

    group('write before closure in loop:', () {
      test('do', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          do_([x.write(expr('int?')), localFunction([])], expr('bool')),
        ]);
      });

      test('for', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          for_(null, expr('bool'), null, [
            x.write(expr('int?')),
            localFunction([]),
          ]),
        ]);
      });

      test('for each', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          forEachWithNonVariable(expr('List<int>'), [
            x.write(expr('int?')),
            localFunction([]),
          ]),
        ]);
      });

      test('pattern for-in', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          patternForIn(wildcard(type: 'int'), expr('List<int>'), [
            x.write(expr('int?')),
            localFunction([]),
          ]),
        ]);
      });

      test('pattern for-in element', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          listLiteral(elementType: 'dynamic', [
            patternForInElement(
              wildcard(type: 'int'),
              expr('List<int>'),
              second(x.write(expr('int?')), localFunction([])),
            ),
          ]),
        ]);
      });

      test('switch with labels', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          switch_(expr('int'), [
            switchStatementMember(
              [intLiteral(0).pattern],
              [x.write(expr('int?')), localFunction([])],
              hasLabels: true,
            ),
          ]),
        ]);
      });

      test('while', () {
        var x = Var('x');
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          while_(expr('bool'), [x.write(expr('int?')), localFunction([])]),
        ]);
      });
    });

    test('for each with variable declaration', () {
      // The loop variable is declared inside the loop (each iteration gets a
      // fresh copy of it), so a write to it before the closure in the same
      // iteration isn't in the closure's `writtenAfter` set.
      var x = Var('x');
      h.run([
        forEachWithVariableDecl(x, expr('List<int?>'), [
          x.write(expr('int?')),
          localFunction([]),
        ]),
      ]);
    });

    test('pattern for-in with variable, enabled', () {
      // With the "closure-creation-order" feature, the pattern's variables are
      // declared inside the loop, so a write to one of them before the closure
      // in the same iteration isn't in the closure's `writtenAfter` set.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(), expr('List<Object?>'), [
          x.write(expr('Object?')),
          localFunction([]),
        ]),
      ]);
    });

    test('pattern for-in with variable, disabled', () {
      // Without the "closure-creation-order" feature, the pattern's variables
      // are declared outside the loop, so a write to one of them anywhere in
      // the loop is in the closure's `writtenAfter` set.
      var x = Var('x');
      h.disableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(), expr('List<Object?>'), [
          x.write(expr('Object?')),
          localFunction([]),
        ]),
      ]);
    });

    test('pattern for-in element with variable, enabled', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        listLiteral(elementType: 'dynamic', [
          patternForInElement(
            x.pattern(),
            expr('List<Object?>'),
            second(x.write(expr('Object?')), localFunction([])),
          ),
        ]),
      ]);
    });

    group(
      'pattern for-in with variable used later in the pattern, enabled:',
      () {
        // This is invalid code, since a refutable pattern can't be used in an
        // irrefutable context. Since mini_ast's pre-pass (like the CFE's)
        // visits the pattern before the loop node begins, the uses of `x` are
        // initially recorded outside the loop node. They need to be moved into
        // the loop node along with the declaration of `x`; otherwise the
        // pre-pass's sanity checks fail.
        for (var (description, makeOperand)
            in <(String, ProtoExpression Function(Var))>[
              ('read', (x) => x),
              ('write', (x) => x.write(intLiteral(0))),
              ('read captured', (x) => localFunction([x])),
              (
                'write captured',
                (x) => localFunction([x.write(intLiteral(0))]),
              ),
            ]) {
          test(description, () {
            var x = Var('x');
            h.enableClosureCreationOrder();
            h.run(
              [
                patternForIn(
                  x
                      .pattern(type: 'int')
                      .and(
                        relationalPattern(
                          '==',
                          makeOperand(x),
                          errorId: 'PATTERN',
                        ),
                      ),
                  expr('List<int>'),
                  [],
                )..errorId = 'CONTEXT',
              ],
              expectedErrors: {
                'refutablePatternInIrrefutableContext(pattern: PATTERN, '
                    'context: CONTEXT)',
              },
            );
          });
        }
      },
    );

    test('for each with variable set', () {
      // The implicit write to `x` happens at the start of each loop
      // iteration, so it's after the closure is created.
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        forEachWithVariableSet(x, expr('List<int?>'), [localFunction([])]),
      ]);
    });

    test('pattern assignment', () {
      // The pattern's write to `x` happens after the right hand side is
      // evaluated, so it's after the closure is created.
      var x = Var('x');
      h.run([
        declare(x, type: 'Object?', initializer: expr('Object?')),
        x.pattern().assign(localFunction([])),
      ]);
    });

    group('write or closure inside an irrefutable pattern:', () {
      // The only expressions allowed inside an irrefutable pattern are
      // constants, so a write or a closure there is a compile-time error.
      // Since mini_ast's pre-pass (like the CFE's) visits the pattern before
      // the initializer, right hand side, or iterable, it disagrees with the
      // visit order of flow analysis. So the check is turned off.

      test('pattern variable declaration, write in pattern', () {
        var y = Var('y');
        h.run(
          [
            declare(y, type: 'int', initializer: expr('int')),
            patternVariableDeclaration(
              relationalPattern('==', y.write(expr('int')), errorId: 'PATTERN'),
              localFunction([]),
            )..errorId = 'CONTEXT',
          ],
          expectedErrors: {
            'refutablePatternInIrrefutableContext(pattern: PATTERN, '
                'context: CONTEXT)',
          },
        );
      });

      test('pattern variable declaration, closure in pattern', () {
        var y = Var('y');
        h.run(
          [
            declare(y, type: 'int', initializer: expr('int')),
            patternVariableDeclaration(
              relationalPattern('==', localFunction([]), errorId: 'PATTERN'),
              y.write(expr('int')),
            )..errorId = 'CONTEXT',
          ],
          expectedErrors: {
            'refutablePatternInIrrefutableContext(pattern: PATTERN, '
                'context: CONTEXT)',
          },
        );
      });

      test('pattern assignment, write in pattern', () {
        var y = Var('y');
        h.run(
          [
            declare(y, type: 'int', initializer: expr('int')),
            relationalPattern(
              '==',
              y.write(expr('int')),
              errorId: 'PATTERN',
            ).assign(localFunction([]))..errorId = 'CONTEXT',
          ],
          expectedErrors: {
            'refutablePatternInIrrefutableContext(pattern: PATTERN, '
                'context: CONTEXT)',
          },
        );
      });

      test('pattern assignment nested in a pattern variable declaration', () {
        // The write performed by the inner pattern assignment's pattern is
        // inside two irrefutable patterns.
        var x = Var('x');
        h.run(
          [
            declare(x, type: 'int', initializer: expr('int')),
            patternVariableDeclaration(
              relationalPattern(
                '==',
                x.pattern().assign(expr('int')),
                errorId: 'PATTERN',
              ),
              localFunction([]),
            )..errorId = 'CONTEXT',
          ],
          expectedErrors: {
            'refutablePatternInIrrefutableContext(pattern: PATTERN, '
                'context: CONTEXT)',
          },
        );
      });

      test('pattern for-in, write in pattern', () {
        var y = Var('y');
        h.run(
          [
            declare(y, type: 'int', initializer: expr('int')),
            patternForIn(
              relationalPattern('==', y.write(expr('int')), errorId: 'PATTERN'),
              second(localFunction([]), expr('List<int>')),
              [],
            )..errorId = 'CONTEXT',
          ],
          expectedErrors: {
            'refutablePatternInIrrefutableContext(pattern: PATTERN, '
                'context: CONTEXT)',
          },
        );
      });

      test('pattern for-in element, write in pattern', () {
        var y = Var('y');
        h.run(
          [
            declare(y, type: 'int', initializer: expr('int')),
            listLiteral(elementType: 'dynamic', [
              patternForInElement(
                relationalPattern(
                  '==',
                  y.write(expr('int')),
                  errorId: 'PATTERN',
                ),
                second(localFunction([]), expr('List<int>')),
                intLiteral(0),
              )..errorId = 'CONTEXT',
            ]),
          ],
          expectedErrors: {
            'refutablePatternInIrrefutableContext(pattern: PATTERN, '
                'context: CONTEXT)',
          },
        );
      });
    });

    test('switch expression arms', () {
      // A write in a later arm is excluded from the closure's `writtenAfter`
      // set.
      var x = Var('x');
      h.addLub('Object?', 'void Function()', 'Object?');
      h.run([
        declare(x, type: 'Object?', initializer: expr('Object?')),
        switchExpr(expr('int'), [
          intLiteral(0).pattern.thenExpr(localFunction([])),
          wildcard().thenExpr(x.write(expr('Object?'))),
        ]),
      ]);
    });

    test('switch statement arms', () {
      // A write in a later arm is excluded from the closure's `writtenAfter`
      // set.
      var x = Var('x');
      h.run([
        declare(x, type: 'Object?', initializer: expr('Object?')),
        switch_(expr('int'), [
          intLiteral(0).pattern.then([localFunction([])]),
          intLiteral(1).pattern.then([x.write(expr('Object?'))]),
        ]),
      ]);
    });

    test('try statement catch clauses', () {
      // A write in a later catch clause is excluded from the closure's
      // `writtenAfter` set.
      var x = Var('x');
      h.run([
        declare(x, type: 'Object?', initializer: expr('Object?')),
        try_([])
            .catch_(type: 'dynamic', body: [localFunction([])])
            .catch_(type: 'dynamic', body: [x.write(expr('Object?'))]),
      ]);
    });

    test(
      'checker reports an extra variable',
      () {
        // This test deliberately misuses flow analysis, to check that the
        // checker reports an imprecise `writtenAfter` set. The function
        // literal is visited after the write, but flow analysis isn't told
        // that it's deferred. So the pre-traversal considers the write to be
        // after the closure, but in the visit order, it's before the closure.
        var x = Var('x');
        h.addMember('C', 'f', 'void Function(Object?, Object?)');
        h.enableClosureCreationOrder();
        expect(
          () => h.run([
            declare(x, type: 'int?', initializer: expr('int?')),
            expr('C').invokeMethod(
              'f',
              [localFunction([]), x.write(expr('int'))],
              argumentVisitOrder: [1, 0],
            ),
          ]),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('extra (imprecise)'),
            ),
          ),
        );
      },
      skip: _isPrePassCheckerActive
          ? false
          : 'The writtenAfter checker is inactive',
    );

    test(
      'checker reports a missing variable',
      () {
        // This test deliberately misuses flow analysis, to check that the
        // checker reports an unsound `writtenAfter` set. The write precedes
        // the function literal in the argument list, but it's visited after
        // the function literal. So the pre-traversal considers the write to be
        // before the closure, but in the visit order, it's after the closure.
        var x = Var('x');
        h.addMember('C', 'f', 'void Function(Object?, Object?)');
        h.enableClosureCreationOrder();
        expect(
          () => h.run([
            declare(x, type: 'int?', initializer: expr('int?')),
            expr('C').invokeMethod(
              'f',
              [x.write(expr('int')), localFunction([])],
              argumentVisitOrder: [1, 0],
            ),
          ]),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('missing (unsound)'),
            ),
          ),
        );
      },
      skip: _isPrePassCheckerActive
          ? false
          : 'The writtenAfter checker is inactive',
    );

    test(
      'checker reports a missing variable after irrefutable patterns',
      () {
        // Like the test above, but the misuse is preceded by valid code
        // containing irrefutable patterns. This checks that the checker is
        // only turned off by writes and closures inside an irrefutable
        // pattern if they're invalid; in particular, the writes performed by
        // a pattern assignment's own pattern don't turn it off.
        var x = Var('x');
        var y = Var('y');
        var z = Var('z');
        var w = Var('w');
        h.addMember('C', 'f', 'void Function(Object?, Object?)');
        h.enableClosureCreationOrder();
        expect(
          () => h.run([
            declare(x, type: 'int?', initializer: expr('int?')),
            declare(y, type: 'int?', initializer: expr('int?')),
            y.pattern().assign(expr('int?')),
            patternVariableDeclaration(z.pattern(), expr('int')),
            patternForIn(w.pattern(), expr('List<int>'), []),
            expr('C').invokeMethod(
              'f',
              [x.write(expr('int')), localFunction([])],
              argumentVisitOrder: [1, 0],
            ),
          ]),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              contains('missing (unsound)'),
            ),
          ),
        );
      },
      skip: _isPrePassCheckerActive
          ? false
          : 'The writtenAfter checker is inactive',
    );

    group('for loop header variables:', () {
      // Each iteration of `for (D; E; U) S` gets a fresh copy of each variable
      // declared in `D`, and `U` operates on the next iteration's copy (see
      // `FlowAnalysisPrePass.recordForLoopHeaderVariables`). The CFE's
      // pre-traversal visits `U` before `S`, and the analyzer's visits it
      // after, so both orders are tested.
      for (var preVisitUpdaterLast in [false, true]) {
        group(
          preVisitUpdaterLast
              ? 'updater pre-visited last:'
              : 'updater pre-visited first:',
          () {
            for (var writeIn in ['condition', 'updater', 'body']) {
              test('closures everywhere, write in $writeIn', () {
                var x = Var('x');
                // Wraps [value] with a closure before and after it, with a
                // write to `x` in between if [name] is [writeIn].
                ProtoExpression part(String name, ProtoExpression value) =>
                    second(
                      localFunction([]),
                      second(
                        writeIn == name ? x.write(expr('int')) : expr('int'),
                        second(localFunction([]), value),
                      ),
                    );
                h.run([
                  for_(
                    declare(
                      x,
                      type: 'int',
                      initializer: part('initializer', expr('int')),
                    ),
                    part('condition', expr('bool')),
                    part('updater', expr('int')),
                    [part('body', expr('int'))],
                    preVisitUpdaterLast: preVisitUpdaterLast,
                  ),
                ]);
              });
            }

            test('pattern variable declaration', () {
              var x = Var('x');
              h.run([
                for_(
                  patternVariableDeclaration(
                    x.pattern(type: 'int'),
                    expr('int'),
                  ),
                  second(localFunction([]), expr('bool')),
                  second(x.write(expr('int')), localFunction([])),
                  [x.write(expr('int')), localFunction([])],
                  preVisitUpdaterLast: preVisitUpdaterLast,
                ),
              ]);
            });

            test('nested loops in the body and updater', () {
              var x = Var('x');
              h.run([
                for_(
                  declare(x, type: 'int', initializer: expr('int')),
                  expr('bool'),
                  listLiteral(elementType: 'dynamic', [
                    patternForInElement(
                      wildcard(type: 'int'),
                      expr('List<int>'),
                      second(localFunction([]), x.write(expr('int'))),
                    ),
                  ]),
                  [
                    while_(expr('bool'), [
                      localFunction([]),
                      x.write(expr('int')),
                    ]),
                  ],
                  preVisitUpdaterLast: preVisitUpdaterLast,
                ),
              ]);
            });

            test('closure in updater of an inner loop', () {
              var x = Var('x');
              var y = Var('y');
              h.run([
                for_(
                  declare(x, type: 'int', initializer: expr('int')),
                  second(x.write(expr('int')), expr('bool')),
                  null,
                  [
                    for_(
                      declare(y, type: 'int', initializer: expr('int')),
                      second(y.write(expr('int')), expr('bool')),
                      second(localFunction([]), x.write(expr('int'))),
                      [],
                      preVisitUpdaterLast: preVisitUpdaterLast,
                    ),
                  ],
                  preVisitUpdaterLast: preVisitUpdaterLast,
                ),
              ]);
            });
          },
        );
      }
    });
  });

  group('Per-node pre-pass sets match the visit order:', () {
    // These tests check that the pre-pass checker (which is active when
    // assertions are enabled) agrees with the pre-traversal about the sets of
    // variables read, written, captured, and declared in each node, for each
    // kind of node that flow analysis looks up. They pass if no exception is
    // thrown.

    test('do loop', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        do_([
          declare(y, type: 'int?', initializer: x),
          x.write(y),
          localFunction([x.write(expr('int?'))]),
        ], x.eq(nullLiteral)),
      ]);
    });

    test('for loop', () {
      var x = Var('x');
      var i = Var('i');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        for_(
          declare(i, type: 'int', initializer: expr('int')),
          i.eq(x),
          i.write(expr('int')),
          [declare(y, type: 'int?', initializer: x), x.write(y)],
        ),
      ]);
    });

    test('while loop', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        while_(x.eq(nullLiteral), [
          declare(y, type: 'int?', initializer: x),
          localFunction([y.write(expr('int?')), x.write(expr('int?'))]),
        ]),
      ]);
    });

    test('for-in loop with a declared variable', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        forEachWithVariableDecl(y, expr('List<int?>'), [x.write(y)]),
      ]);
    });

    test('for-in loop with an identifier', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', initializer: expr('int?')),
        forEachWithVariableSet(y, expr('List<int?>'), [x.write(y)]),
      ]);
    });

    test('pattern for-in loop', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        patternForIn(y.pattern(), expr('List<int?>'), [
          x.write(y),
          localFunction([y.write(expr('int?'))]),
        ]),
      ]);
    });

    test('pattern for-in loop, with closure-creation-order', () {
      var x = Var('x');
      var y = Var('y');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        patternForIn(y.pattern(), expr('List<int?>'), [
          x.write(y),
          localFunction([y.write(expr('int?'))]),
        ]),
      ]);
    });

    test('switch statement without labels, in a loop', () {
      // The pre-traversals track every switch statement, so its node is
      // checked even though flow analysis doesn't use its info.
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        while_(x.eq(nullLiteral), [
          switch_(expr('Object'), [
            y.pattern(type: 'int').then([x.write(y)]),
            default_.then([break_()]),
          ]),
        ]),
      ]);
    });

    test('switch statement with labels', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        switch_(expr('int'), [
          intLiteral(0).pattern.then([break_()]),
          switchStatementMember(
            [intLiteral(1).pattern],
            [declare(y, type: 'int?', initializer: x), x.write(y)],
            hasLabels: true,
          ),
        ]),
      ]);
    });

    test('switch expression in a loop', () {
      // Switch expressions don't have nodes in the pre-traversals.
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'Object?', initializer: expr('Object?')),
        while_(x.eq(nullLiteral), [
          switchExpr(expr('Object'), [
            y.pattern(type: 'int').thenExpr(x.write(y)),
            wildcard().thenExpr(expr('int')),
          ]),
        ]),
      ]);
    });

    test('try/catch statement in a loop', () {
      var x = Var('x');
      var e = Var('e');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        while_(x.eq(nullLiteral), [
          try_([x.write(expr('int?'))]).catch_(
            exception: e,
            body: [
              declare(y, type: 'Object', initializer: e),
              x.write(expr('int?')),
            ],
          ),
        ]),
      ]);
    });

    test('try/finally statement', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        try_([declare(y, type: 'int?', initializer: x), x.write(y)])
            .finally_([x.write(expr('int?'))]),
      ]);
    });

    test('try/catch/finally statement', () {
      var x = Var('x');
      var e = Var('e');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        try_([x.write(expr('int?'))])
            .catch_(exception: e, body: [x.write(expr('int?'))])
            .finally_([x.write(expr('int?'))]),
      ]);
    });

    test('try/catch statement directly inside a try/finally statement', () {
      // The calls to `tryFinallyStatement_bodyBegin` and
      // `tryCatchStatement_bodyBegin` are consecutive, just like for a
      // try/catch/finally statement.
      var x = Var('x');
      var e = Var('e');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        try_([
          try_([x.write(expr('int?'))])
              .catch_(exception: e, body: [x.write(expr('int?'))]),
        ]).finally_([x.write(expr('int?'))]),
      ]);
    });

    test('late variable initializer', () {
      var x = Var('x');
      var y = Var('y');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        declare(y, type: 'int?', isLate: true, initializer: x.write(x)),
      ]);
    });

    test('checker reports a missing read', () {
      // This test deliberately misuses flow analysis, to check that the
      // checker reports a read that the pre-traversal didn't record.
      var x = Var('x');
      expect(
        () => h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          while_(expr('bool'), [prePassSkip(x)]),
        ]),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('read disagrees with flow analysis for the node'),
              contains('anywhere.read disagrees with flow analysis'),
              contains('missing (unsound): var x'),
            ),
          ),
        ),
      );
    }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

    test('checker reports an extra write', () {
      // This test deliberately misuses flow analysis, to check that the
      // checker reports a write that the pre-traversal recorded but flow
      // analysis didn't visit.
      var x = Var('x');
      expect(
        () => h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          while_(expr('bool'), [flowSkip(x.write(expr('int?')))]),
        ]),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('written disagrees with flow analysis for the node'),
              contains('extra (imprecise): var x'),
            ),
          ),
        ),
      );
    }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

    test('checker reports an extra capture', () {
      // This test deliberately misuses flow analysis, to check that the
      // checker reports a captured write that the pre-traversal recorded but
      // flow analysis didn't visit.
      var x = Var('x');
      expect(
        () => h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          flowSkip(localFunction([x.write(expr('int?'))])),
        ]),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('anywhere.captured disagrees with flow analysis'),
              contains('extra (imprecise): var x'),
            ),
          ),
        ),
      );
    }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

    test('checker reports a missing captured read', () {
      // This test deliberately misuses flow analysis, to check that the
      // checker reports a read inside a closure that the pre-traversal didn't
      // record.
      var x = Var('x');
      expect(
        () => h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          localFunction([prePassSkip(x)]),
        ]),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('anywhere.readCaptured disagrees with flow analysis'),
              contains('missing (unsound): var x'),
            ),
          ),
        ),
      );
    }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

    test('checker ignores reads of `this` variables', () {
      // Flow analysis visits reads of a variable representing `this` as `this`
      // expressions rather than as variable reads (see
      // `FlowAnalysisPrePass.declare`). This test simulates that by hiding the
      // reads from flow analysis, and checks that the checker doesn't report
      // them, either inside or outside a closure.
      var x = Var('x');
      h.run([
        declare(
          x,
          type: 'Object',
          initializer: expr('Object'),
          isThisVariable: true,
        ),
        flowSkip(x),
        localFunction([flowSkip(x)]),
      ]);
    });

    group('checker compares the node for:', () {
      // These tests deliberately misuse flow analysis, by hiding a read inside
      // each kind of node from the pre-traversal. They check that the checker
      // reports the disagreement for the node itself (and not just for
      // `anywhere`), which ensures that flow analysis tells the checker about
      // each kind of node.
      void checkNodeIsCompared(
        List<ProtoStatement> Function(Var x) statements, {
        bool closureCreationOrder = false,
      }) {
        var x = Var('x');
        if (closureCreationOrder) h.enableClosureCreationOrder();
        expect(
          () => h.run([
            declare(x, type: 'int?', initializer: expr('int?')),
            ...statements(x),
          ]),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              allOf(
                contains('read disagrees with flow analysis for the node'),
                contains('missing (unsound): var x'),
              ),
            ),
          ),
        );
      }

      test('do loop', () {
        checkNodeIsCompared(
          (x) => [
            do_([prePassSkip(x)], expr('bool')),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('for loop', () {
        checkNodeIsCompared(
          (x) => [
            for_(null, expr('bool'), null, [prePassSkip(x)]),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('for-in loop', () {
        var y = Var('y');
        checkNodeIsCompared(
          (x) => [
            forEachWithVariableDecl(y, expr('List<int>'), [prePassSkip(x)]),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('pattern for-in loop', () {
        var y = Var('y');
        checkNodeIsCompared(
          (x) => [
            patternForIn(y.pattern(), expr('List<int>'), [prePassSkip(x)]),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('pattern for-in loop, with closure-creation-order', () {
        var y = Var('y');
        checkNodeIsCompared(
          (x) => [
            patternForIn(y.pattern(), expr('List<int>'), [prePassSkip(x)]),
          ],
          closureCreationOrder: true,
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('switch statement', () {
        checkNodeIsCompared(
          (x) => [
            switch_(expr('int'), [
              intLiteral(0).pattern.then([prePassSkip(x)]),
            ]),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('try/catch statement', () {
        var e = Var('e');
        checkNodeIsCompared(
          (x) => [
            try_([prePassSkip(x)]).catch_(exception: e, body: []),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('try/finally statement', () {
        checkNodeIsCompared(
          (x) => [
            try_([prePassSkip(x)]).finally_([]),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('try/catch/finally statement, in the catch clause', () {
        var e = Var('e');
        checkNodeIsCompared(
          (x) => [
            try_([]).catch_(exception: e, body: [prePassSkip(x)]).finally_([]),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('local function', () {
        checkNodeIsCompared(
          (x) => [
            localFunction([prePassSkip(x)]),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');

      test('late variable initializer', () {
        var y = Var('y');
        checkNodeIsCompared(
          (x) => [
            declare(y, type: 'int?', isLate: true, initializer: prePassSkip(x)),
          ],
        );
      }, skip: _isPrePassCheckerActive ? false : 'The checker is inactive');
    });

    test('checker ignores a missing read in code with errors', () {
      // Error recovery can cause flow analysis to visit code that the
      // pre-traversal skipped, so if the pre-traversal has been told that the
      // code has errors, the disagreement isn't reported.
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        while_(expr('bool'), [prePassSkip(x, hasErrors: true)]),
      ]);
    });

    test('checker ignores an extra write in code with errors', () {
      // Error recovery can cause flow analysis to skip code that the
      // pre-traversal visited, so if the pre-traversal has been told that the
      // code has errors, the disagreement isn't reported.
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        while_(expr('bool'), [
          flowSkip(x.write(expr('int?')), hasErrors: true),
        ]),
      ]);
    });

    test('checker ignores an imprecise writtenAfter in code with errors', () {
      // Error recovery can cause flow analysis to skip a write after a closure
      // that the pre-traversal visited, so if the pre-traversal has been told
      // that the code has errors, the disagreement isn't reported.
      var x = Var('x');
      h.run([
        declare(x, type: 'int?', initializer: expr('int?')),
        localFunction([]),
        flowSkip(x.write(expr('int?')), hasErrors: true),
      ]);
    });
  });

  group('Closure creation order:', () {
    test('write before closure: promoted when enabled', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.write(expr('Object?')),
        x.as_('int'),
        localFunction([checkPromoted(x, 'int')]),
      ]);
    });

    test('write before closure: not promoted when disabled', () {
      var x = Var('x');
      h.disableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.write(expr('Object?')),
        x.as_('int'),
        localFunction([checkNotPromoted(x)]),
      ]);
    });

    test('write after closure: not promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        localFunction([checkNotPromoted(x)]),
        x.write(expr('Object?')),
      ]);
    });

    test('write captured by an earlier closure: not promoted', () {
      // Write-capture is unaffected by the experiment.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        localFunction([x.write(expr('Object?'))]),
        x.as_('int'),
        checkNotPromoted(x),
        localFunction([checkNotPromoted(x)]),
      ]);
    });

    test('write before closure in an enclosing loop: not promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        while_(expr('bool'), [
          x.write(expr('Object?')),
          x.as_('int'),
          localFunction([checkNotPromoted(x)]),
        ]),
      ]);
    });

    test('write in a loop before closure: promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        while_(expr('bool'), [x.write(expr('Object?'))]),
        x.as_('int'),
        localFunction([checkPromoted(x, 'int')]),
      ]);
    });

    test('write in a loop after closure: not promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        localFunction([checkNotPromoted(x)]),
        do_([x.write(expr('Object?'))], expr('bool')),
      ]);
    });

    test('implicit write of for-in loop variable: not promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        forEachWithVariableSet(x, expr('List<Object?>'), [
          x.as_('int'),
          localFunction([checkNotPromoted(x)]),
        ]),
      ]);
    });

    test('variable declared inside the loop, written before closure: '
        'promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        while_(expr('bool'), [
          declare(x, initializer: expr('Object?')),
          x.write(expr('Object?')),
          x.as_('int'),
          localFunction([checkPromoted(x, 'int')]),
        ]),
      ]);
    });

    test('for-in loop variable, written before closure: promoted', () {
      // Each iteration gets a fresh copy of `x`, so the write can't happen
      // after the closure is created.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        forEachWithVariableDecl(x, expr('List<Object?>'), [
          x.write(expr('Object?')),
          x.as_('int'),
          localFunction([checkPromoted(x, 'int')]),
        ]),
      ]);
    });

    test('for-in loop variable, written after closure: not promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        forEachWithVariableDecl(x, expr('List<Object?>'), [
          x.as_('int'),
          localFunction([checkNotPromoted(x)]),
          x.write(expr('Object?')),
        ]),
      ]);
    });

    group('for loop header variable:', () {
      // Each iteration of `for (D; E; U) S` gets a fresh copy of each variable
      // declared in `D`, and `U` operates on the next iteration's copy.
      test('written in condition and updater, closure in body: promoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          for_(
            declare(x, type: 'Object?', initializer: expr('Object?')),
            second(x.write(expr('Object?')), expr('bool')),
            x.write(expr('Object?')),
            [
              x.as_('int'),
              localFunction([checkPromoted(x, 'int')]),
            ],
          ),
        ]);
      });

      test('written in updater, closure in body: not promoted when '
          'disabled', () {
        var x = Var('x');
        h.disableClosureCreationOrder();
        h.run([
          for_(
            declare(x, type: 'Object?', initializer: expr('Object?')),
            expr('bool'),
            x.write(expr('Object?')),
            [
              x.as_('int'),
              localFunction([checkNotPromoted(x)]),
            ],
          ),
        ]);
      });

      test('written later in body, closure in body: not promoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          for_(
            declare(x, type: 'Object?', initializer: expr('Object?')),
            expr('bool'),
            null,
            [
              x.as_('int'),
              localFunction([checkNotPromoted(x)]),
              x.write(expr('Object?')),
            ],
          ),
        ]);
      });

      test('written in body, closure in updater: not promoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          for_(
            declare(x, type: 'Object?', initializer: expr('Object?')),
            expr('bool'),
            second(x.as_('int'), localFunction([checkNotPromoted(x)])),
            [x.write(expr('Object?'))],
          ),
        ]);
      });

      test('written earlier in updater, closure in updater: promoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          for_(
            declare(x, type: 'Object?', initializer: expr('Object?')),
            expr('bool'),
            second(
              x.write(expr('Object?')),
              second(x.as_('int'), localFunction([checkPromoted(x, 'int')])),
            ),
            [],
          ),
        ]);
      });

      test('written in updater, closure in condition: promoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          for_(
            declare(x, type: 'Object?', initializer: expr('Object?')),
            second(
              x.as_('int'),
              second(localFunction([checkPromoted(x, 'int')]), expr('bool')),
            ),
            x.write(expr('Object?')),
            [],
          ),
        ]);
      });
    });

    test('pattern for-in variable, write captured later in the body: '
        'promoted when enabled', () {
      // Each iteration gets fresh copies of the pattern's variables, so the
      // loop's conservative join isn't applied to them (see
      // https://github.com/dart-lang/language/issues/4821).
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(), expr('List<Object?>'), [
          x.as_('int'),
          checkPromoted(x, 'int'),
          localFunction([x.write(expr('Object?'))]),
        ]),
      ]);
    });

    test('pattern for-in variable, write captured later in the body: '
        'not promoted when disabled', () {
      var x = Var('x');
      h.disableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(), expr('List<Object?>'), [
          x.as_('int'),
          checkNotPromoted(x),
          localFunction([x.write(expr('Object?'))]),
        ]),
      ]);
    });

    test('pattern for-in variable, written later in the body: promotion from '
        'matching kept when enabled', () {
      // Matching `int? x` against `int` promotes `x` to `int`. Since the
      // loop's conservative join isn't applied to `x`, the promotion is kept
      // until `x` is written (see
      // https://github.com/dart-lang/language/issues/4821).
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(type: 'int?'), expr('List<int>'), [
          checkPromoted(x, 'int'),
          x.write(nullLiteral),
          checkNotPromoted(x),
        ]),
      ]);
    });

    test('pattern for-in variable, written later in the body: promotion from '
        'matching discarded when disabled', () {
      var x = Var('x');
      h.disableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(type: 'int?'), expr('List<int>'), [
          checkNotPromoted(x),
          x.write(nullLiteral),
        ]),
      ]);
    });

    test('pattern for-in element variable, write captured later: promoted '
        'when enabled', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        listLiteral(elementType: 'dynamic', [
          patternForInElement(
            x.pattern(),
            expr('List<Object?>'),
            second(
              x.as_('int'),
              second(
                x.readAndCheckPromotedType((t) => expect(t?.type, 'int')),
                localFunction([x.write(expr('Object?'))]),
              ),
            ),
          ),
        ]),
      ]);
    });

    test('pattern for-in element variable, write captured later: not '
        'promoted when disabled', () {
      var x = Var('x');
      h.disableClosureCreationOrder();
      h.run([
        listLiteral(elementType: 'dynamic', [
          patternForInElement(
            x.pattern(),
            expr('List<Object?>'),
            second(
              x.as_('int'),
              second(
                x.readAndCheckPromotedType((t) => expect(t, isNull)),
                localFunction([x.write(expr('Object?'))]),
              ),
            ),
          ),
        ]),
      ]);
    });

    test('pattern for-in variable, write captured earlier in the body: not '
        'promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(), expr('List<Object?>'), [
          localFunction([x.write(expr('Object?'))]),
          x.as_('int'),
          checkNotPromoted(x),
        ]),
      ]);
    });

    test('pattern for-in variable, write captured in a nested loop: not '
        'promoted', () {
      // A closure created in an earlier iteration of the inner loop writes the
      // same copy of `x`.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(), expr('List<Object?>'), [
          while_(expr('bool'), [
            x.as_('int'),
            checkNotPromoted(x),
            localFunction([x.write(expr('Object?'))]),
          ]),
        ]),
      ]);
    });

    test('pattern for-in variable, written before closure: promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(), expr('List<Object?>'), [
          x.write(expr('Object?')),
          x.as_('int'),
          localFunction([checkPromoted(x, 'int')]),
        ]),
      ]);
    });

    test('pattern for-in variable, written after closure: not promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        patternForIn(x.pattern(), expr('List<Object?>'), [
          x.as_('int'),
          localFunction([checkNotPromoted(x)]),
          x.write(expr('Object?')),
        ]),
      ]);
    });

    test('write in a later branch of an if statement: promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        if_(
          expr('bool'),
          [
            localFunction([checkPromoted(x, 'int')]),
          ],
          [x.write(expr('Object?'))],
        ),
      ]);
    });

    test('write in a later branch of an if statement: not promoted when '
        'disabled', () {
      var x = Var('x');
      h.disableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        if_(
          expr('bool'),
          [
            localFunction([checkNotPromoted(x)]),
          ],
          [x.write(expr('Object?'))],
        ),
      ]);
    });

    test('write after an if statement containing the closure: not '
        'promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        if_(expr('bool'), [
          localFunction([checkNotPromoted(x)]),
        ]),
        x.write(expr('Object?')),
      ]);
    });

    test('write in a later branch of a conditional expression: '
        'promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.addLub('Object?', 'void Function()', 'Object?');
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        expr('bool').conditional(
          localFunction([checkPromoted(x, 'int')]),
          x.write(expr('Object?')),
        ),
      ]);
    });

    test('write in a later case of a switch statement: promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        switch_(expr('int'), [
          intLiteral(0).pattern.then([
            localFunction([checkPromoted(x, 'int')]),
          ]),
          intLiteral(1).pattern.then([x.write(expr('Object?'))]),
        ]),
      ]);
    });

    test('write in the guard of a later case of a switch statement: '
        'promoted', () {
      // Once a case's body has executed, no later case's guard can execute.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        switch_(expr('int'), [
          intLiteral(0).pattern.then([
            localFunction([checkPromoted(x, 'int')]),
          ]),
          intLiteral(1).pattern
              .when(second(x.write(expr('Object?')), expr('bool')))
              .then([]),
        ]),
      ]);
    });

    test('write in a later case of a switch statement, closure in an earlier '
        'guard: not promoted', () {
      // A guard isn't part of its case's arm, since later cases may execute
      // after it.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        switch_(expr('int'), [
          intLiteral(0).pattern
              .when(second(localFunction([checkNotPromoted(x)]), expr('bool')))
              .then([break_()]),
          intLiteral(1).pattern.then([x.write(expr('Object?'))]),
        ]),
      ]);
    });

    test('write in a later case of a switch expression: promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.addLub('Object?', 'void Function()', 'Object?');
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        switchExpr(expr('int'), [
          intLiteral(0).pattern
              .thenExpr(localFunction([checkPromoted(x, 'int')])),
          wildcard().thenExpr(x.write(expr('Object?'))),
        ]),
      ]);
    });

    test('write in a later case of a switch expression, closure in an '
        'earlier guard: not promoted', () {
      // A guard isn't part of its case's arm, since later cases may execute
      // after it.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        switchExpr(expr('int'), [
          intLiteral(0).pattern
              .when(second(localFunction([checkNotPromoted(x)]), expr('bool')))
              .thenExpr(expr('Object?')),
          wildcard().thenExpr(x.write(expr('Object?'))),
        ]),
      ]);
    });

    test('write in a later catch clause: promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        try_([])
            .catch_(
              type: 'dynamic',
              body: [
                localFunction([checkPromoted(x, 'int')]),
              ],
            )
            .catch_(type: 'dynamic', body: [x.write(expr('Object?'))]),
      ]);
    });

    test('write in a catch clause, closure in the try block: not '
        'promoted', () {
      // The try block isn't mutually exclusive with the catch clauses, since a
      // catch clause can run after part of the try block has executed.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        try_([
          localFunction([checkNotPromoted(x)]),
        ]).catch_(type: 'dynamic', body: [x.write(expr('Object?'))]),
      ]);
    });

    test('write in a finally block, closure in a catch clause: not '
        'promoted', () {
      // The finally block isn't part of the group formed by the catch
      // clauses, since it can run after a catch clause has executed.
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        try_([])
            .catch_(
              type: 'dynamic',
              body: [
                localFunction([checkNotPromoted(x)]),
              ],
            )
            .finally_([x.write(expr('Object?'))]),
      ]);
    });

    test('late initializer, write before: promoted', () {
      var x = Var('x');
      var y = Var('y');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.write(expr('Object?')),
        x.as_('int'),
        declare(
          y,
          isLate: true,
          initializer: second(checkPromoted(x, 'int'), expr('int')),
        ),
      ]);
    });

    test('late initializer, write after: not promoted', () {
      var x = Var('x');
      var y = Var('y');
      h.enableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        x.as_('int'),
        declare(
          y,
          isLate: true,
          initializer: second(checkNotPromoted(x), expr('int')),
        ),
        x.write(expr('Object?')),
      ]);
    });

    test('nested closure, write in outer closure before inner one: '
        'promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        localFunction([
          declare(x, initializer: expr('Object?')),
          x.write(expr('Object?')),
          x.as_('int'),
          localFunction([checkPromoted(x, 'int')]),
        ]),
      ]);
    });

    test('nested closure, write in outer closure after inner one: not '
        'promoted', () {
      var x = Var('x');
      h.enableClosureCreationOrder();
      h.run([
        localFunction([
          declare(x, initializer: expr('Object?')),
          x.as_('int'),
          localFunction([checkNotPromoted(x)]),
          x.write(expr('Object?')),
        ]),
      ]);
    });

    group('field promotion:', () {
      test('write before closure: promoted when enabled', () {
        h.addMember('C', '_field', 'Object?', promotable: true);
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          declare(x, type: 'C', initializer: expr('C')),
          x.write(expr('C')),
          if_(x.property('_field').eq(nullLiteral), [return_()]),
          localFunction([checkPromoted(x.property('_field'), 'Object')]),
        ]);
      });

      test('write before closure: not promoted when disabled', () {
        h.addMember('C', '_field', 'Object?', promotable: true);
        var x = Var('x');
        h.disableClosureCreationOrder();
        h.run([
          declare(x, type: 'C', initializer: expr('C')),
          x.write(expr('C')),
          if_(x.property('_field').eq(nullLiteral), [return_()]),
          localFunction([checkNotPromoted(x.property('_field'))]),
        ]);
      });

      test('write after closure: not promoted', () {
        h.addMember('C', '_field', 'Object?', promotable: true);
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          declare(x, type: 'C', initializer: expr('C')),
          if_(x.property('_field').eq(nullLiteral), [return_()]),
          localFunction([checkNotPromoted(x.property('_field'))]),
          x.write(expr('C')),
        ]);
      });
    });

    group('suspension:', () {
      test('write before closure: not demoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          declare(x, initializer: expr('Object?')),
          x.write(expr('Object?')),
          localFunction([
            x.as_('int'),
            await_(expr('Future<void>')),
            checkPromoted(x, 'int'),
          ]),
        ]);
      });

      test('write before closure: demoted when disabled', () {
        var x = Var('x');
        h.disableClosureCreationOrder();
        h.run([
          declare(x, initializer: expr('Object?')),
          x.write(expr('Object?')),
          localFunction([
            x.as_('int'),
            await_(expr('Future<void>')),
            checkNotPromoted(x),
          ]),
        ]);
      });

      test('write after closure: demoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          declare(x, initializer: expr('Object?')),
          localFunction([
            x.as_('int'),
            await_(expr('Future<void>')),
            checkNotPromoted(x),
          ]),
          x.write(expr('Object?')),
        ]);
      });
    });

    group('Deferred function literal arguments:', () {
      setUp(() {
        h.addMember('C', 'f', 'void Function(Object?, Object?)');
      });

      test('write later in argument list: promoted when enabled', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          expr('C').invokeMethod('f', [
            localFunction([checkPromoted(x, 'int')]),
            x.write(expr('int')),
          ], deferFunctionLiterals: true),
        ]);
      });

      test('write later in argument list: not promoted when disabled', () {
        var x = Var('x');
        h.disableClosureCreationOrder();
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          expr('C').invokeMethod('f', [
            localFunction([checkNotPromoted(x)]),
            x.write(expr('int')),
          ], deferFunctionLiterals: true),
        ]);
      });

      test('write after the invocation: not promoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          expr('C').invokeMethod('f', [
            localFunction([checkNotPromoted(x)]),
            x.write(expr('int')),
          ], deferFunctionLiterals: true),
          x.write(expr('int?')),
        ]);
      });

      test('nested closure, write later in argument list: promoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          declare(x, type: 'int?', initializer: expr('int?')),
          expr('C').invokeMethod('f', [
            localFunction([
              localFunction([checkPromoted(x, 'int')]),
            ]),
            x.write(expr('int')),
          ], deferFunctionLiterals: true),
        ]);
      });

      test('nested closure, write inside the deferred literal after it: '
          'not promoted', () {
        var y = Var('y');
        h.enableClosureCreationOrder();
        h.run([
          expr('C').invokeMethod('f', [
            localFunction([
              declare(y, type: 'int?', initializer: expr('int?')),
              y.write(expr('int')),
              checkPromoted(y, 'int'),
              localFunction([checkNotPromoted(y)]),
              y.write(expr('int?')),
            ]),
            expr('Object?'),
          ], deferFunctionLiterals: true),
        ]);
      });

      test('suspension in deferred literal, write later in argument list: '
          'promoted', () {
        var x = Var('x');
        h.enableClosureCreationOrder();
        h.run([
          declare(x, initializer: expr('Object?')),
          expr('C').invokeMethod('f', [
            localFunction([
              x.as_('int'),
              await_(expr('Future<void>')),
              checkPromoted(x, 'int'),
            ]),
            x.write(expr('Object?')),
          ], deferFunctionLiterals: true),
        ]);
      });
    });
  });

  group('Closure promotion soundness:', () {
    /// Enables the "closure-creation-order" feature, and enables the
    /// "closure-promotion-soundness" experiment if [enabled] is `true`.
    void enable(bool enabled) {
      h.enableClosureCreationOrder();
      if (enabled) h.enableClosurePromotionSoundness();
    }

    /// Checks whether [x] (which was just promoted to `int` by the caller) is
    /// promoted, as [isPromoted] dictates.
    Expression checkPromotedIf(Var x, bool isPromoted) =>
        isPromoted ? checkPromoted(x, 'int') : checkNotPromoted(x);

    // In each of these tests, `x` is written after the closure is created, so
    // the experiment prevents it from being promoted inside the closure.
    // Suspension points (`await` and `yield`) don't affect that.
    for (var enabled in [true, false]) {
      var mode = enabled ? 'enabled' : 'disabled';
      var isPromoted = !enabled;

      test('write after closure: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
          x.write(expr('Object?')),
        ]);
      });

      test('write after closure and await: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
          await_(expr('Future<void>')),
          x.write(expr('Object?')),
        ]);
      });

      test('write after closure and yield: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
          yield_(expr('int')),
          x.write(expr('Object?')),
        ]);
      });

      test('write after closure, followed by await: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
          x.write(expr('Object?')),
          await_(expr('Future<void>')),
        ]);
      });

      test('write after closure, in a loop: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          while_(expr('bool'), [
            localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
            x.write(expr('Object?')),
            await_(expr('Future<void>')),
          ]),
        ]);
      });

      test('variable declared in a loop, written after closure: $mode', () {
        // Each iteration has a fresh copy of `x`, but within an iteration, the
        // write is still after the closure is created.
        var x = Var('x');
        enable(enabled);
        h.run([
          while_(expr('bool'), [
            declare(x, initializer: expr('Object?')),
            localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
            x.write(expr('Object?')),
            await_(expr('Future<void>')),
          ]),
        ]);
      });

      test('await before closure: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          await_(expr('Future<void>')),
          localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
          x.write(expr('Object?')),
        ]);
      });

      test('await in a nested closure: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
          localFunction([await_(expr('Future<void>'))]),
          x.write(expr('Object?')),
        ]);
      });

      test('await in a later arm: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          if_(
            expr('bool'),
            [
              localFunction([x.as_('int'), checkPromotedIf(x, isPromoted)]),
            ],
            [await_(expr('Future<void>'))],
          ),
          x.write(expr('Object?')),
        ]);
      });

      test('late initializer: $mode', () {
        var x = Var('x');
        var y = Var('y');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          declare(
            y,
            isLate: true,
            initializer: second(
              x.as_('int'),
              second(checkPromotedIf(x, isPromoted), expr('int')),
            ),
          ),
          x.write(expr('Object?')),
        ]);
      });
    }

    // In each of these tests, `x` can be promoted inside the closure whether
    // or not the experiment is enabled.
    for (var enabled in [true, false]) {
      var mode = enabled ? 'enabled' : 'disabled';

      test('write before closure: $mode', () {
        var x = Var('x');
        enable(enabled);
        h.run([
          declare(x, initializer: expr('Object?')),
          x.write(expr('Object?')),
          localFunction([x.as_('int'), checkPromoted(x, 'int')]),
          await_(expr('Future<void>')),
        ]);
      });

      test('late final variable: $mode', () {
        var x = Var('x', isFinal: true);
        enable(enabled);
        h.run([
          declare(x, type: 'Object?', isLate: true, isFinal: true),
          localFunction([x.as_('int'), checkPromoted(x, 'int')]),
          await_(expr('Future<void>')),
          x.write(expr('Object?')),
        ]);
      });

      test('late final variable, without inference-update-4: $mode', () {
        // The exemption for final variables doesn't depend on the
        // "inference-update-4" feature.
        var x = Var('x', isFinal: true);
        enable(enabled);
        h.disableInferenceUpdate4();
        h.run([
          declare(x, type: 'Object?', isLate: true, isFinal: true),
          localFunction([x.as_('int'), checkPromoted(x, 'int')]),
          await_(expr('Future<void>')),
          x.write(expr('Object?')),
        ]);
      });
    }

    test('enabled, without closure-creation-order', () {
      var x = Var('x');
      h.disableClosureCreationOrder();
      h.enableClosurePromotionSoundness();
      h.run([
        declare(x, initializer: expr('Object?')),
        localFunction([x.as_('int'), checkNotPromoted(x)]),
        x.write(expr('Object?')),
      ]);
    });

    test('disabled, without closure-creation-order', () {
      var x = Var('x');
      h.disableClosureCreationOrder();
      h.run([
        declare(x, initializer: expr('Object?')),
        localFunction([x.as_('int'), checkPromoted(x, 'int')]),
        await_(expr('Future<void>')),
        x.write(expr('Object?')),
      ]);
    });
  });
}

/// Returns the appropriate matcher for expecting an assertion error to be
/// thrown or not, based on whether assertions are enabled.
Matcher get _asserts {
  var matcher = throwsA(TypeMatcher<AssertionError>());
  bool assertionsEnabled = false;
  assert(assertionsEnabled = true);
  if (!assertionsEnabled) {
    matcher = isNot(matcher);
  }
  return matcher;
}

/// Whether flow analysis checks `writtenAfter` against the visit order (see
/// [FlowAnalysisPrePassChecker]).
bool get _isPrePassCheckerActive {
  bool assertionsEnabled = false;
  assert(assertionsEnabled = true);
  return assertionsEnabled || forceFlowAnalysisPrePassCheck;
}

String _describeMatcher(Matcher matcher) {
  var description = StringDescription();
  matcher.describe(description);
  return description.toString();
}

Matcher _matchOfInterestSet(List<String> expectedTypes) {
  return predicate(
    (List<SharedTypeView> x) =>
        unorderedEquals(expectedTypes)
            .matches(x.map((t) => t.unwrapTypeView<Type>().type).toList(), {}),
    'interest set $expectedTypes',
  );
}

Matcher _matchPromotionChain(List<String> expectedTypes) {
  return predicate(
    (List<SharedTypeView> x) =>
        equals(expectedTypes)
            .matches(x.map((t) => t.unwrapTypeView<Type>().type).toList(), {}),
    'promotion chain $expectedTypes',
  );
}

Matcher _matchVariableModel({
  Object? chain,
  Object? ofInterest,
  Object? assigned,
  Object? unassigned,
  Object? writeCaptured,
}) {
  chain ??= anything;
  ofInterest ??= anything;
  assigned ??= anything;
  unassigned ??= anything;
  writeCaptured ??= anything;
  Matcher chainMatcher = chain is List<String>
      ? _matchPromotionChain(chain)
      : wrapMatcher(chain);
  Matcher ofInterestMatcher = ofInterest is List<String>
      ? _matchOfInterestSet(ofInterest)
      : wrapMatcher(ofInterest);
  Matcher assignedMatcher = wrapMatcher(assigned);
  Matcher unassignedMatcher = wrapMatcher(unassigned);
  Matcher writeCapturedMatcher = wrapMatcher(writeCaptured);
  return predicate(
    (PromotionModel model) {
      if (!chainMatcher.matches(model.promotedTypes, {})) return false;
      if (!ofInterestMatcher.matches(model.tested, {})) return false;
      if (!assignedMatcher.matches(model.assigned, {})) return false;
      if (!unassignedMatcher.matches(model.unassigned, {})) return false;
      if (!writeCapturedMatcher.matches(model.writeCaptured, {})) return false;
      return true;
    },
    'VariableModel(chain: ${_describeMatcher(chainMatcher)}, '
    'ofInterest: ${_describeMatcher(ofInterestMatcher)}, '
    'assigned: ${_describeMatcher(assignedMatcher)}, '
    'unassigned: ${_describeMatcher(unassignedMatcher)}, '
    'writeCaptured: ${_describeMatcher(writeCapturedMatcher)})',
  );
}

class _MockNonPromotionReason extends NonPromotionReason {
  @override
  NonPromotionDocumentationLink get documentationLink =>
      fail('Unexpected call to documentationLink');

  @override
  String get shortName => fail('Unexpected call to shortName');

  @override
  R accept<R, Node extends Object, Variable extends Object>(
    NonPromotionReasonVisitor<R, Node, Variable> visitor,
  ) => fail('Unexpected call to accept');
}

extension on FlowModel {
  FlowModel _conservativeJoin(
    FlowAnalysisTestHarness h,
    Iterable<Var> writtenVariables,
    Iterable<Var> capturedVariables,
  ) => conservativeJoin(
    h,
    [for (Var v in writtenVariables) h.promotionKeyStore.keyForVariable(v)],
    [for (Var v in capturedVariables) h.promotionKeyStore.keyForVariable(v)],
  );

  FlowModel _declare(
    FlowAnalysisTestHarness h,
    Var variable,
    bool initialized,
  ) => this.declare(
    h,
    h.promotionKeyStore.keyForVariable(variable),
    initialized,
  );

  PromotionModel _infoFor(FlowAnalysisTestHarness h, Var variable) => infoFor(
    h,
    h.promotionKeyStore.keyForVariable(variable),
    version: new ValueVersion(),
  );

  FlowModel _setInfo(
    FlowAnalysisTestHarness h,
    Map<PromotionKey, PromotionModel> newInfo,
  ) {
    var result = this;
    for (var core.MapEntry(:key, :value) in newInfo.entries) {
      if (result.promotionInfo?.get(h, key) != value) {
        result = result.updatePromotionInfo(h, key, value);
      }
    }
    return result;
  }

  ExpressionInfo _tryMarkNonNullable(FlowAnalysisTestHarness h, Var variable) =>
      tryMarkNonNullable(h, _varRefWithType(h, variable));

  ExpressionInfo _tryPromoteForTypeCheck(
    FlowAnalysisTestHarness h,
    Var variable,
    String type,
  ) => tryPromoteForTypeCheck(
    h,
    _varRefWithType(h, variable),
    SharedTypeView(Type(type)),
  );

  PromotionKey _varRef(FlowAnalysisTestHarness h, Var variable) =>
      h.promotionKeyStore.keyForVariable(variable);

  TrivialVariableReference _varRefWithType(
    FlowAnalysisTestHarness h,
    Var variable,
  ) => new TrivialVariableReference(
    promotionKey: _varRef(h, variable),
    model: this,
    type:
        promotionInfo
            ?.get(h, h.promotionKeyStore.keyForVariable(variable))
            ?.promotedTypes
            .lastOrNull ??
        SharedTypeView(variable.type),
    isThisOrSuper: false,
    version: ValueVersion(),
    unpromotedType: SharedTypeView(variable.type),
  );

  FlowModel _write(
    FlowAnalysisTestHarness h,
    NonPromotionReason? nonPromotionReason,
    Var variable,
    SharedTypeView writtenType,
    ValueVersion newVersion,
  ) => write(
    h,
    nonPromotionReason,
    h.promotionKeyStore.keyForVariable(variable),
    writtenType,
    newVersion,
    unpromotedType: SharedTypeView(variable.type),
  );
}

extension on PromotionInfo? {
  Map<PromotionKey, PromotionModel> unwrap(FlowAnalysisTestHarness h) => {
    for (var FlowLinkDiffEntry(:int key, right: second!)
        in h.reader.diff(null, this).entries)
      PromotionKey(key): second.model,
  };
}
