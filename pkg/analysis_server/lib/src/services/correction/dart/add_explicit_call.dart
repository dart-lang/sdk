// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/precedence.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

/// Adds an explicit `.call` to an expression that implicitly tears off a
/// callable object's `call` method.
///
/// Inserts `.call` immediately after the target expression and before any
/// explicit type arguments (for example, changing `C()` to `C().call` and
/// `c<int>` to `c.call<int>`). Wraps the target expression in parentheses when
/// needed so that `.call` applies to the entire expression (for example,
/// changing `await c` to `(await c).call` or `c1 ?? c2` to `(c1 ?? c2).call`).
class AddExplicitCall extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  FixKind get fixKind => DartFixKind.addExplicitCall;

  @override
  FixKind get multiFixKind => DartFixKind.addExplicitCallMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    AstNode? current = node;
    while (current != null && current is! ImplicitCallReference) {
      current = current.parent;
    }
    if (current == null) return;
    var implicitReference = current as ImplicitCallReference;
    var expression = implicitReference.expression;
    var needsParens = expression.precedence < Precedence.postfix;
    await builder.addDartFileEdit(file, (builder) {
      var sourceRange = range.node(expression);
      if (needsParens) {
        builder.addInsertion(sourceRange.offset, (builder) {
          builder.write('(');
        });
      }
      builder.addInsertion(sourceRange.end, (builder) {
        if (needsParens) {
          builder.write(')');
        }
        builder.write('.call');
      });
    });
  }
}
