// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server/src/services/correction/util.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/resolver/scope.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:collection/collection.dart';

typedef _DirectiveNamespace = ({
  Map<String, Element> namespace,
  Namespace originalNamespace,
});

class MergeCombinators extends MultiCorrectionProducer {
  static final _namespaceBuilder = NamespaceBuilder();

  new({required super.context});

  @override
  Future<List<ResolvedCorrectionProducer>> get producers async {
    var node = this.node;
    NamespaceDirective? directive;
    if (node case Combinator(:NamespaceDirective parent)) {
      directive = parent;
    } else if (node is NamespaceDirective) {
      directive = node;
    } else {
      return const [];
    }

    var combinators = directive.combinators;
    if (combinators.length < 2) {
      return const [];
    }

    var resolvedNamespace = _resolveNamespace(directive);
    if (resolvedNamespace == null) return const [];

    // A `show` combinator cannot express an empty namespace when the referenced
    // library exports names: dropping all combinators would expose everything.
    var hasEmptyShow =
        resolvedNamespace.namespace.isEmpty &&
        resolvedNamespace.originalNamespace.definedNames2.isNotEmpty;

    if (combinators.whereType<ShowCombinator>().isEmpty) {
      return [
        _MergeCombinators(
          DartFixKind.mergeCombinatorsHideHide,
          directive,
          resolvedNamespace,
          mergeWithShow: false,
          applicability: CorrectionApplicability.acrossFiles,
          multiFixKind: DartFixKind.mergeCombinatorsHideHideMulti,
          context: context,
        ),
        if (!hasEmptyShow)
          _MergeCombinators(
            DartFixKind.mergeCombinatorsShowHide,
            directive,
            resolvedNamespace,
            mergeWithShow: true,
            applicability: CorrectionApplicability.singleLocation,
            context: context,
          ),
      ];
    }

    if (hasEmptyShow) {
      return [
        _MergeCombinators(
          DartFixKind.mergeCombinatorsHideShow,
          directive,
          resolvedNamespace,
          mergeWithShow: false,
          applicability: CorrectionApplicability.acrossFiles,
          multiFixKind: DartFixKind.mergeCombinatorsHideShowMulti,
          context: context,
        ),
      ];
    }

    return [
      _MergeCombinators(
        DartFixKind.mergeCombinatorsShowShow,
        directive,
        resolvedNamespace,
        mergeWithShow: true,
        applicability: CorrectionApplicability.acrossFiles,
        multiFixKind: DartFixKind.mergeCombinatorsShowShowMulti,
        context: context,
      ),
      _MergeCombinators(
        DartFixKind.mergeCombinatorsHideShow,
        directive,
        resolvedNamespace,
        mergeWithShow: false,
        applicability: CorrectionApplicability.singleLocation,
        context: context,
      ),
    ];
  }

  static _DirectiveNamespace? _resolveNamespace(NamespaceDirective directive) {
    LibraryElement? element;
    switch (directive) {
      case ExportDirective(:LibraryExportImpl libraryExport):
        element = libraryExport.exportedLibrary;
        if (element case LibraryElementImpl(:var exportNamespace)) {
          var namespace = _namespaceBuilder
              .createExportNamespaceForDirective2(libraryExport)
              .definedNames2;
          return (namespace: namespace, originalNamespace: exportNamespace);
        }
      case ImportDirective(:var libraryImport?):
        element = libraryImport.importedLibrary;
        if (element case LibraryElementImpl(:var exportNamespace)) {
          var namespace = getImportNamespace(libraryImport);
          return (namespace: namespace, originalNamespace: exportNamespace);
        }
      default:
        return null;
    }
    return null;
  }
}

class _MergeCombinators extends ResolvedCorrectionProducer {
  @override
  final FixKind fixKind;

  @override
  final FixKind? multiFixKind;

  @override
  final CorrectionApplicability applicability;

  final bool mergeWithShow;
  final NamespaceDirective directive;
  final _DirectiveNamespace _resolvedNamespace;

  new(
    this.fixKind,
    this.directive,
    this._resolvedNamespace, {
    required this.mergeWithShow,
    required this.applicability,
    this.multiFixKind,
    required super.context,
  });

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var (:namespace, :originalNamespace) = _resolvedNamespace;

    if (mergeWithShow) {
      var referencedNames = namespace.keys.toList();
      if (referencedNames.isEmpty &&
          originalNamespace.definedNames2.isNotEmpty) {
        return;
      }
      await _buildNewCombinator(builder, Keyword.SHOW, referencedNames);
      return;
    }

    var explicitlyHiddenNames = directive.hideCombinators.hiddenNames;

    var hiddenNames = {
      ...explicitlyHiddenNames,
      ...originalNamespace.hiddenNames({
        ...explicitlyHiddenNames,
        ...namespace.keys,
      }),
    }.toList();
    await _buildNewCombinator(builder, Keyword.HIDE, hiddenNames);
  }

  Future<void> _buildNewCombinator(
    ChangeBuilder builder,
    Keyword keyword,
    List<String> names,
  ) async {
    if (getCodeStyleOptions(unitResult.file).sortCombinators) {
      names.sort();
    }
    await builder.addDartFileEdit(file, (builder) {
      var combinators = directive.combinators;
      if (names.isNotEmpty) {
        builder.addSimpleReplacement(
          range.startOffsetEndOffset(combinators.offset, combinators.end),
          '${keyword.lexeme} ${names.join(', ')}',
        );
        return;
      }

      var beginToken = combinators.beginToken!;
      var previous = beginToken.precedingComments == null
          ? directive.findPrevious(beginToken)
          : null;
      var startOffset = previous?.end ?? combinators.offset;
      builder.addSimpleReplacement(
        range.startOffsetEndOffset(startOffset, combinators.end),
        '',
      );
    });
  }
}

extension on Namespace {
  Iterable<String> hiddenNames(Set<String> currentNames) {
    return definedNames2.keys.whereNot(currentNames.contains);
  }
}

extension on NodeList<Combinator> {
  int get end => endToken!.end;
  int get offset => beginToken!.offset;
}

extension on NamespaceDirective {
  Iterable<HideCombinator> get hideCombinators {
    return combinators.whereType<HideCombinator>();
  }
}

extension on Iterable<HideCombinator> {
  Set<String> get hiddenNames {
    var set = <String>{};
    for (var combinator in this) {
      set.addAll(combinator.hiddenNames.map((identifier) => identifier.name));
    }
    return set;
  }
}
