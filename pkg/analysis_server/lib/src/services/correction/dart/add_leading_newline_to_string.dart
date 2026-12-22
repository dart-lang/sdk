// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

/// Adds a leading newline to a multiline string literal.
///
/// Inserts a newline immediately after the opening triple quotes (such as
/// `'''`, `"""`, `r'''`, or `r"""`) so the string's content starts on the next
/// line. Because Dart ignores a newline immediately following the opening
/// quotes of a multiline string, this preserves the string's value.
class AddLeadingNewlineToString extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  FixKind get fixKind => DartFixKind.addLeadingNewlineToString;

  @override
  FixKind get multiFixKind => DartFixKind.addLeadingNewlineToStringMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var stringLiteral = coveringNode;
    if (stringLiteral is! SimpleStringLiteral) {
      return;
    }

    await builder.addDartFileEdit(file, (builder) {
      var eol = builder.eol;
      builder.addSimpleInsertion(stringLiteral.contentsOffset, eol);
    });
  }
}
