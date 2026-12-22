// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

/// Adds an empty argument or parameter list (`()`) where one is missing.
///
/// * For an annotation referencing a constructor without arguments (such as
///   `@A`), appends `()` to the annotation, producing `@A()`.
/// * For a legacy function-type `typedef` missing its parameter list (such as
///   `typedef F<E>;`), inserts `()` before the trailing `;`, producing
///   `typedef F<E>();`. Does nothing when legacy function-type `typedef`
///   syntax is not supported.
class AddEmptyArgumentList extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  FixKind get fixKind => DartFixKind.addEmptyArgumentList;

  @override
  FixKind get multiFixKind => DartFixKind.addEmptyArgumentListMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var node = this.node;
    int? offset;
    if (node is AnnotationImpl) {
      offset = node.end;
    } else if (node is FunctionTypeAlias) {
      if (isEnabled(Feature.remove_old_function_syntax)) return;
      // endToken is the trailing `;`.
      offset = node.endToken.previous?.end;
    }
    if (offset == null) return;

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleInsertion(offset!, '()');
    });
  }
}
