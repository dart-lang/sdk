// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/resolver/applicable_extensions.dart';
import 'package:analyzer/src/utilities/extensions/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

/// Adds an extension override to disambiguate an extension member access.
///
/// When a method, getter, or setter access matches multiple extensions
/// applicable to the target's type, offers a fix for each applicable named
/// extension in scope:
///
/// * Wraps an explicit target expression in an extension override (for
///   example, changing `x.foo()` to `E(x).foo()`), reusing existing
///   parentheses if the target is already parenthesized (changing `(0).a` to
///   `E(0).a`).
/// * Inserts an explicit `this` override before an unqualified member access
///   (for example, changing `value` to `E(this).value`).
///
/// Unnamed extensions are omitted because they cannot be referenced by name.
/// Because selecting the intended extension requires a user decision, fixes
/// are only offered at a single location and cannot be applied in bulk.
class AddExtensionOverride extends MultiCorrectionProducer {
  new({required super.context});

  @override
  Future<List<ResolvedCorrectionProducer>> get producers async {
    var node = this.node;
    if (node is! SimpleIdentifier) return const [];
    var parent = node.parent;
    Expression? target;
    DartType? targetType;
    if (parent is MethodInvocation) {
      target = parent.target;
      targetType = target?.staticType;
    } else if (parent is PropertyAccess) {
      target = parent.target;
      targetType = target?.staticType;
    } else if (parent is PrefixedIdentifier) {
      target = parent.prefix;
      targetType = target.staticType;
    }
    targetType ??= node.enclosingInstanceElement?.thisType;
    if (targetType == null) return const [];

    var dartFixContext = context.dartFixContext;
    if (dartFixContext == null) return const [];

    var libraryFragment = dartFixContext.unitResult.unit.declaredFragment!;
    var libraryElement = libraryFragment.element;

    var nodeName = Name(libraryElement.uri, node.name);
    var extensions = libraryFragment.accessibleExtensions
        .havingMemberWithBaseName(nodeName)
        .applicableTo(targetLibrary: libraryElement, targetType: targetType);
    var producers = <ResolvedCorrectionProducer>[];
    for (var extension in extensions) {
      var name = extension.extension.name;
      if (name != null) {
        producers.add(_AddOverride(target, name, context: context));
      }
    }
    return producers;
  }
}

/// A correction processor that can make one of the possible changes computed by
/// the [AddExtensionOverride] producer.
class _AddOverride extends ResolvedCorrectionProducer {
  /// The expression around which to add the override.
  final Expression? _expression;

  /// The extension name to be inserted.
  final String _name;

  new(this._expression, this._name, {required super.context});

  @override
  CorrectionApplicability get applicability =>
      // TODO(applicability): comment on why.
      CorrectionApplicability.singleLocation;

  @override
  List<String> get fixArguments => [_name];

  @override
  FixKind get fixKind => DartFixKind.addExtensionOverride;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var needsParentheses = _expression is! ParenthesizedExpression;
    var offset = _expression?.offset ?? node.offset;
    var endOffset = _expression?.end ?? node.offset;
    await builder.addDartFileEdit(file, (builder) {
      builder.addInsertion(offset, (builder) {
        builder.write(_name);
        if (needsParentheses) {
          builder.write('(');
        }
        if (_expression == null) {
          builder.write('this');
        }
        if (offset == endOffset && needsParentheses) {
          builder.write(').');
        }
      });
      if (needsParentheses && offset != endOffset) {
        builder.addSimpleInsertion(endOffset, ')');
      }
    });
  }
}
