// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

/// Removes the parentheses after the name in a comment reference, such as
/// `()` in `[foo()]`.
///
/// Parentheses with content, such as `(a, b)`, are removed only at a specific
/// location, not in bulk, because their text is lost.
class RemoveCommentReferenceParentheses extends ResolvedCorrectionProducer
    with _CommentReferenceParentheses {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  FixKind get fixKind => DartFixKind.removeCommentReferenceParentheses;

  @override
  FixKind get multiFixKind =>
      DartFixKind.removeCommentReferenceParenthesesMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var reference = _reference;
    if (reference == null) return;

    var parentheses = reference.parentheses!;
    if (_canReplaceWithNew(reference, parentheses)) return;

    var isEmpty = parentheses.left.next == parentheses.right;
    if (!isEmpty && applyingBulkFixes) return;

    await builder.addDartFileEdit(file, (builder) {
      builder.addDeletion(range.endEnd(reference, parentheses.right));
    });
  }
}

/// Replaces empty parentheses after the name of a class in a comment
/// reference with `.new`, such as `[A()]` with `[A.new]`.
///
/// dartdoc links `[A()]` to the unnamed constructor of `A`, so removing the
/// parentheses would change the link target to the class.
class ReplaceCommentReferenceParenthesesWithNew
    extends ResolvedCorrectionProducer
    with _CommentReferenceParentheses {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  FixKind get fixKind => DartFixKind.replaceCommentReferenceParenthesesWithNew;

  @override
  FixKind get multiFixKind =>
      DartFixKind.replaceCommentReferenceParenthesesWithNewMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var reference = _reference;
    if (reference == null) return;

    var parentheses = reference.parentheses!;
    if (!_canReplaceWithNew(reference, parentheses)) return;

    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(
        range.endEnd(reference, parentheses.right),
        '.new',
      );
    });
  }
}

mixin _CommentReferenceParentheses on ResolvedCorrectionProducer {
  /// The comment reference whose parentheses the diagnostic is reported on.
  ///
  /// The parentheses are not part of the reference, so the diagnostic is not
  /// covered by the reference node.
  CommentReferenceImpl? get _reference {
    var comment = node.thisOrAncestorOfType<Comment>();
    if (comment == null) return null;

    for (var reference in comment.references) {
      if (reference is CommentReferenceImpl &&
          reference.parentheses?.left.offset == diagnosticOffset) {
        return reference;
      }
    }
    return null;
  }

  /// Whether the [parentheses] are empty, and [reference] is a class or an
  /// extension type, or an alias of one, that has an unnamed constructor to
  /// reference with `.new`.
  bool _canReplaceWithNew(
    CommentReferenceImpl reference,
    CommentReferenceParenthesesImpl parentheses,
  ) {
    if (parentheses.left.next != parentheses.right) {
      return false;
    }

    // ignore: experimental_member_use
    var element = reference.element;
    if (element is TypeAliasElement) {
      var aliasedType = element.aliasedType;
      if (aliasedType is! InterfaceType) return false;
      element = aliasedType.element;
    }

    if (element is! InterfaceElement) return false;
    if (element is EnumElement) return false;
    return element.unnamedConstructor != null;
  }
}
