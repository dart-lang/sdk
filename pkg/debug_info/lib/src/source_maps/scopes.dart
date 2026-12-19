// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'indices.dart';
import 'scopes_constants.dart';
import 'utils.dart';
import 'vlq.dart';

/// The original scopes of one source, decoded from its entry in the source map
/// `scopes` field.
///
/// Sibling scopes may overlap or start out of order while staying inside their
/// parent.
class DecodedScopes {
  static const DecodedScopes empty = DecodedScopes._(
    OriginalScope._empty,
    OriginalScope._empty,
  );

  /// All scopes in start-item order, matching generated-range definitions.
  final List<OriginalScope> _all;
  final List<OriginalScope> roots;

  const DecodedScopes._(this._all, this.roots);

  int get length => _all.length;

  /// The scope at [index] in start-item order.
  OriginalScope operator [](ScopeIndex index) => _all[index.index];

  /// The innermost scope that contains the position at [line] and [column]
  /// and satisfies [test], if given, or `null` if there is none.
  ///
  /// Sibling scopes may overlap, so more than one scope can contain the
  /// position without one enclosing the other. Among matching scopes, this
  /// prefers the one with the latest start, then the earliest end, then the
  /// greatest nesting depth, and finally the earliest in pre-order.
  OriginalScope? innermostAt(
    int line,
    int column, [
    bool Function(OriginalScope scope)? test,
  ]) {
    OriginalScope? best;
    int bestDepth = -1;

    void visit(List<OriginalScope> siblings, int depth) {
      for (final scope in siblings) {
        if (!scope.contains(line, column)) continue;
        if (test == null || test(scope)) {
          if (best == null || _isBetter(scope, depth, best!, bestDepth)) {
            best = scope;
            bestDepth = depth;
          }
        }
        visit(scope.children, depth + 1);
      }
    }

    visit(roots, 0);
    return best;
  }

  static bool _isBetter(
    OriginalScope candidate,
    int candidateDepth,
    OriginalScope best,
    int bestDepth,
  ) {
    final startOrder = comparePositions(
      candidate.startLine,
      candidate.startColumn,
      best.startLine,
      best.startColumn,
    );
    if (startOrder != 0) return startOrder > 0;
    final endOrder = comparePositions(
      candidate.endLine,
      candidate.endColumn,
      best.endLine,
      best.endColumn,
    );
    if (endOrder != 0) return endOrder < 0;
    return candidateDepth > bestDepth;
  }
}

/// A decoded original scope from a source's entry in the source map `scopes`
/// field.
///
/// Corresponds to an Original Scope Record in the ECMA-426 Scopes proposal:
/// https://tc39.es/ecma426/branch/proposal-scopes/#sec-original-scope-record-type
final class OriginalScope {
  static const List<OriginalScope> _empty = [];
  static const List<String> _emptyVariables = [];

  final OriginalScope? parent;
  final int startLine;
  final int startColumn;
  int _endLine = 0;
  int _endColumn = 0;
  final String? name;
  final String? kind;
  final bool isStackFrame;

  /// Variable names declared in this scope, or empty if none were listed.
  final List<String> variables;
  List<OriginalScope> _children = _empty;

  OriginalScope._(
    this.parent,
    this.startLine,
    this.startColumn, {
    required this.name,
    required this.kind,
    required this.isStackFrame,
    required this.variables,
  });

  int get endLine => _endLine;
  int get endColumn => _endColumn;
  List<OriginalScope> get children => _children;

  /// Whether 0-based [line] and [column] fall within start inclusive and end
  /// exclusive.
  bool contains(int line, int column) =>
      !isBefore(line, column, startLine, startColumn) &&
      isBefore(line, column, _endLine, _endColumn);

  void _finish(int endLine, int endColumn, List<OriginalScope> children) {
    _endLine = endLine;
    _endColumn = endColumn;
    _children = children;
  }
}

/// Decodes the entry of the `scopes` field of a source map for one source.
///
/// Implements the original scope grammar and decoding algorithm:
/// https://tc39.es/ecma426/branch/proposal-scopes/#sec-original-scope-grammar
/// https://tc39.es/ecma426/branch/proposal-scopes/#sec-DecodeSourceScopes
class ScopesDecoder extends VlqScanner {
  static const _scopeStartTag = Token.vlq(ScopesTag.originalScopeStart);
  static const _scopeEndTag = Token.vlq(ScopesTag.originalScopeEnd);
  static const _scopeVariablesTag = Token.vlq(ScopesTag.originalScopeVariables);
  static const int _maxPosition = 0x7FFFFFFF;
  static const int _maxNestingDepth = 512;

  final List<String> _names;

  OriginalScope? _current;
  final List<OriginalScope> _all = [];

  // Flat stack of completed children; `_childStarts` marks each open scope's
  // slice in `_pendingChildren`.
  final List<OriginalScope> _pendingChildren = [];
  final List<int> _childStarts = [];

  // Source-wide delta accumulators.
  int _scopeLine = 0;
  int _scopeColumn = 0;
  int _scopeNameIndex = 0;
  int _scopeKindIndex = 0;
  int _scopeVariableIndex = 0;

  ScopesDecoder._(super.string, this._names);

  static DecodedScopes decode(String encoded, List<String> names) =>
      ScopesDecoder._(encoded, names)._run();

  DecodedScopes _run() {
    // Top level is an optional list of OriginalScopeTree.
    while (current.isVlq) {
      switch (current) {
        case _scopeStartTag:
          _decodeScopeStart();
        case _scopeEndTag:
          _decodeScopeEnd();
        case _scopeVariablesTag:
          unexpected(
            'OriginalScopeVariables must immediately follow OriginalScopeStart',
          );
        default:
          accept();
          // Skip over VLQs of VendorExtensionItem and IllegalItem.
          skipTrailingVlqList();
          endItem();
      }
    }
    if (current != .end) {
      unexpected();
    }
    if (_current != null) {
      unexpected('end of input before OriginalScopeEnd');
    }
    assert(_childStarts.isEmpty);
    if (_all.isEmpty) return DecodedScopes.empty;
    return DecodedScopes._(
      List.unmodifiableOf(_all),
      takeFixedTail(_pendingChildren, 0, OriginalScope._empty),
    );
  }

  void _decodeScopeStart() {
    if (_childStarts.length >= _maxNestingDepth) {
      unexpected('OriginalScope nesting depth exceeding $_maxNestingDepth');
    }
    accept();

    final flags = expectVlqu();
    final hasName = flags & ScopeFlag.hasName != 0;
    final hasKind = flags & ScopeFlag.hasKind != 0;
    final hasNegativeOffset = flags & ScopeFlag.hasNegativeOffset != 0;

    int line = expectVlqu();
    int column = expectVlqu();
    if (hasNegativeOffset) {
      // A non-zero line jump leaves column absolute rather than negated.
      if (line == 0) {
        column = -column;
      } else {
        line = -line;
      }
    }
    _advancePosition(line, column);
    final parent = _current;
    if (parent != null &&
        isBefore(
          _scopeLine,
          _scopeColumn,
          parent.startLine,
          parent.startColumn,
        )) {
      unexpected('OriginalScope starting before its parent');
    }

    String? name;
    String? kind;
    if (hasName) {
      _scopeNameIndex += expectVlqs();
      name = _nameAt(NameIndex(_scopeNameIndex));
    }
    if (hasKind) {
      _scopeKindIndex += expectVlqs();
      kind = _nameAt(NameIndex(_scopeKindIndex));
    }

    // Ignore future trailing fields: https://github.com/tc39/ecma426/issues/272
    skipTrailingVlqList();
    endItem();

    final variables = current == _scopeVariablesTag
        ? _decodeScopeVariables()
        : OriginalScope._emptyVariables;

    final scope = OriginalScope._(
      parent,
      _scopeLine,
      _scopeColumn,
      name: name,
      kind: kind,
      isStackFrame: flags & ScopeFlag.isStackFrame != 0,
      variables: variables,
    );
    _all.add(scope);
    _childStarts.add(_pendingChildren.length);
    _current = scope;
  }

  void _decodeScopeEnd() {
    final scope = _current;
    if (scope == null) unexpected('OriginalScopeEnd tag');
    accept();

    final line = expectVlqu();
    final column = expectVlqu();
    _advancePosition(line, column);

    final childStart = _childStarts.removeLast();
    _checkScopeEnd(scope, _scopeLine, _scopeColumn, childStart);
    scope._finish(
      _scopeLine,
      _scopeColumn,
      takeFixedTail(_pendingChildren, childStart, OriginalScope._empty),
    );
    _pendingChildren.add(scope);
    _current = scope.parent;

    // Ignore future trailing fields: https://github.com/tc39/ecma426/issues/272
    skipTrailingVlqList();
    endItem();
  }

  List<String> _decodeScopeVariables() {
    accept();

    final variables = <String>[];
    while (current.isVlq) {
      _scopeVariableIndex += expectVlqs();
      variables.add(_nameAt(NameIndex(_scopeVariableIndex)));
    }
    endItem();

    return variables.isEmpty
        ? OriginalScope._emptyVariables
        : List.unmodifiableOf(variables);
  }

  void _advancePosition(int line, int column) {
    if (line != 0) _scopeColumn = 0;
    _scopeLine += line;
    _scopeColumn += column;
    if (_scopeLine < 0 ||
        _scopeLine > _maxPosition ||
        _scopeColumn < 0 ||
        _scopeColumn > _maxPosition) {
      unexpected(
        'out-of-range original scope position $_scopeLine:$_scopeColumn',
      );
    }
  }

  // Overlapping sibling scopes mean an earlier child can end after a later
  // one, so check every direct child rather than only the last.
  void _checkScopeEnd(
    OriginalScope scope,
    int endLine,
    int endColumn,
    int childStart,
  ) {
    if (isBefore(endLine, endColumn, scope.startLine, scope.startColumn)) {
      unexpected('OriginalScope ending before its start');
    }
    for (int i = childStart; i < _pendingChildren.length; i++) {
      final child = _pendingChildren[i];
      if (isBefore(endLine, endColumn, child.endLine, child.endColumn)) {
        unexpected('OriginalScope ending before a child scope');
      }
    }
  }

  String _nameAt(NameIndex nameIndex) {
    final index = nameIndex.index;
    if (index < 0 || index >= _names.length) {
      unexpected('out-of-range name index $index');
    }
    return _names[index];
  }
}
