// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server/src/utilities/extensions/object.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

/// Adds a `base`, `final`, or `sealed` modifier to a class or mixin
/// declaration that subtypes a `base` or `final` type.
///
/// Places the modifier after any leading comments and metadata annotations.
/// Supports three modes corresponding to its constructors:
///
/// * `baseModifier`: adds `base` to a class, mixin application class, or mixin
///   declaration (for example, `class B extends A {}` to
///   `base class B extends A {}`, or `mixin B implements A {}` to
///   `base mixin B implements A {}`).
/// * `finalModifier`: adds `final` to a class or mixin application class
///   declaration (for example, `class B extends A {}` to
///   `final class B extends A {}`).
/// * `sealedModifier`: adds `sealed` to a class or mixin application class
///   declaration (for example, `class B extends A {}` to
///   `sealed class B extends A {}`).
///
/// Can be applied at a single location or across a single file, but not in
/// bulk across files because choosing between `base`, `final`, and `sealed`
/// depends on the intended class hierarchy.
class AddClassModifier extends ResolvedCorrectionProducer {
  final String modifier;

  @override
  final FixKind fixKind;

  @override
  final FixKind multiFixKind;

  new baseModifier({required CorrectionProducerContext context})
    : this._(
        context: context,
        modifier: 'base',
        fixKind: DartFixKind.addClassModifierBase,
        multiFixKind: DartFixKind.addClassModifierBaseMulti,
      );
  new finalModifier({required CorrectionProducerContext context})
    : this._(
        context: context,
        modifier: 'final',
        fixKind: DartFixKind.addClassModifierFinal,
        multiFixKind: DartFixKind.addClassModifierFinalMulti,
      );
  new sealedModifier({required CorrectionProducerContext context})
    : this._(
        context: context,
        modifier: 'sealed',
        fixKind: DartFixKind.addClassModifierSealed,
        multiFixKind: DartFixKind.addClassModifierSealedMulti,
      );

  new _({
    required super.context,
    required this.modifier,
    required this.fixKind,
    required this.multiFixKind,
  });

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.acrossSingleFile;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var node = this.node;

    var declaration = node.ifTypeOrNull<CompilationUnitMember>() ?? node.parent;
    if (declaration is! CompilationUnitMember) return;

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleInsertion(
        declaration.firstTokenAfterCommentAndMetadata.offset,
        '$modifier ',
      );
    });
  }
}
