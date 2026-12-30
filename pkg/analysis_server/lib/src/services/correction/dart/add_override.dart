// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/scanner/token.dart';
import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/protocol/protocol_common.dart';
import 'package:analyzer_plugin/src/utilities/change_builder/change_builder_dart.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

class AddOverride extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  FixKind get fixKind => DartFixKind.addOverride;

  @override
  FixKind get multiFixKind => DartFixKind.addOverrideMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var member = node.thisOrAncestorOfType<ClassMember>();
    if (member == null) {
      return;
    }

    // TODO(pq): migrate annotation edit building to change_builder

    // Handle doc comments.
    var token = member.beginToken;
    if (token is CommentToken) {
      token = token.parent!;
    }

    var exitPosition = Position(file, token.offset - 1);
    var indent = utils.oneIndent;
    var added = false;
    await builder.addDartFileEdit(file, (builder) {
      var eol = builder.eol;
      var replacement = '@override$eol$indent';
      if (builder is DartFileEditBuilderImpl &&
          builder.fileEdit.edits.any(
            (edit) =>
                edit.offset == token.offset &&
                edit.length == 0 &&
                edit.replacement == replacement,
          )) {
        return;
      }
      builder.addSimpleReplacement(range.startLength(token, 0), replacement);
      added = true;
    });
    if (added) {
      builder.setSelection(exitPosition);
    }
  }
}
