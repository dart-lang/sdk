// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

class ReplaceWithNamedConstant extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      // TODO(applicability): comment on why.
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => DartFixKind.useNamedConstants;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var diagnostic = this.diagnostic;
    if (diagnostic is Diagnostic) {
      String? correctionMessage = diagnostic.correctionMessage;
      if (correctionMessage == null) {
        return;
      }

      String? correction = _getCorrection(correctionMessage);
      if (correction == null) {
        return;
      }

      var node = this.node;
      // In `case const A(0)` the `const` belongs to the pattern, and can't be
      // followed by a reference to a constant, so it is removed, up to a
      // comment before the invocation, if any.
      Token? patternConst;
      if (node.parent case ConstantPattern(:var constKeyword?)) {
        patternConst = constKeyword;
      }

      // A dot shorthand right after a `?`, as in `b?.zero`, would be a
      // null-aware access instead of a conditional expression.
      var previous = (patternConst ?? node.beginToken).previous;
      var replacement = correction;
      if (replacement.startsWith('.') &&
          previous != null &&
          previous.type == TokenType.QUESTION &&
          previous.end == (patternConst ?? node.beginToken).offset) {
        replacement = ' $replacement';
      }
      // The name of the constant right before an identifier or a keyword, as
      // in `case C.zerowhen`, would be a different name.
      var next = node.endToken.next;
      if (next != null &&
          next.isKeywordOrIdentifier &&
          next.offset == node.end) {
        replacement = '$replacement ';
      }

      await builder.addDartFileEdit(file, (builder) {
        if (patternConst != null) {
          var next = patternConst.next!;
          builder.addDeletion(
            range.startOffsetEndOffset(
              patternConst.offset,
              (next.precedingComments ?? next).offset,
            ),
          );
        }
        builder.addSimpleReplacement(range.diagnostic(diagnostic), replacement);
      });
    }
  }

  static String? _getCorrection(String message) {
    var match = RegExp(r"'(.*)'").firstMatch(message);
    if (match == null) {
      return null;
    }
    return match[1];
  }
}
