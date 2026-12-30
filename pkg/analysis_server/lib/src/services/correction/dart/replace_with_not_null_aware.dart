// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

class ReplaceWithNotNullAware extends ResolvedCorrectionProducer {
  /// The operator that will replace the existing operator.
  String _newOperator = '';

  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  List<String> get fixArguments => [_newOperator];

  @override
  FixKind get fixKind => DartFixKind.replaceWithNotNullAware;

  @override
  FixKind get multiFixKind => DartFixKind.replaceWithNotNullAwareMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var node = coveringNode;
    if (node is MethodInvocation) {
      var operator = node.operator;
      if (operator != null) {
        _newOperator = operator.type == TokenType.QUESTION_PERIOD ? '.' : '..';
        await builder.addDartFileEdit(file, (builder) {
          builder.addSimpleReplacement(range.token(operator), _newOperator);
        });
      }
    } else if (node is PropertyAccess) {
      _newOperator = node.operator.type == TokenType.QUESTION_PERIOD
          ? '.'
          : '..';
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(range.token(node.operator), _newOperator);
      });
    } else if (node is IndexExpression) {
      var period = node.period;
      var question = node.question;
      if (period != null) {
        _newOperator = '..';
        await builder.addDartFileEdit(file, (builder) {
          builder.addSimpleReplacement(range.token(period), '..');
        });
      } else if (question != null) {
        _newOperator = '[';
        await builder.addDartFileEdit(file, (builder) {
          builder.addDeletion(range.token(question));
        });
      }
    } else if (node is ConstructorName) {
      var period = node.period;
      if (period != null) {
        _newOperator = '.';
        await builder.addDartFileEdit(file, (builder) {
          builder.addSimpleReplacement(range.token(period), _newOperator);
        });
      }
    } else if (node is SpreadElement) {
      _newOperator = '...';
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(
          range.token(node.spreadOperator),
          _newOperator,
        );
      });
    }
  }
}
