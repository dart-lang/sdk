// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'handles.dart';

/// The text of an original source file, if provided, and whether debuggers
/// should ignore the file.
typedef OriginalSourceInfo = ({String? content, bool ignored});

/// The debug info of a program, which owns the information that the debug info
/// modules of one compilation or tool invocation share.
final class DebugInfoProgram {
  /// The names of the mappings of the modules, in the order in which the
  /// modules first used them. Context records refer to names by their index in
  /// this table.
  final NameTable _names = NameTable();

  /// Provides the content and the ignored flag of each source when the
  /// program creates it.
  final OriginalSourceInfo Function(Uri fileUri)? _sourceInfoForUri;

  /// The sources of the modules, in the order in which the modules first
  /// referred to them. Context records refer to sources by their index in this
  /// list.
  final List<OriginalSource> _sources = [];
  final Map<Uri, OriginalSource> _uriToSource = {};

  /// The scopes of the modules. Scope handles and context records refer to
  /// scopes by their index in this list.
  final List<ScopeRecord> _scopes = [];

  /// The scopes in [_scopes], deduplicated by container, range, name, kind,
  /// and stack-frame flag via [ScopeRecord.==] and [ScopeRecord.hashCode], so
  /// that building a scope equal to an existing scope returns the existing
  /// scope.
  final Set<ScopeRecord> _scopeSet = {};

  /// `sourceInfoForUri` provides the content and the ignored flag of each
  /// source file when the program first refers to the file.
  DebugInfoProgram({this._sourceInfoForUri});

  /// The [OriginalSource] corresponding to [fileUri].
  OriginalSource sourceFor(Uri fileUri) {
    return _uriToSource[fileUri] ??= _createSource(fileUri);
  }

  OriginalSource _createSource(Uri uri) {
    final index = _sources.length;
    final info = _sourceInfoForUri?.call(uri);
    final source = OriginalSource._(
      index,
      uri,
      content: info?.content,
      ignored: info?.ignored ?? false,
    );
    _sources.add(source);
    return source;
  }

  /// A scope builder for a top-level scope of [source].
  ScopeBuilder scopeBuilder(OriginalSource source) {
    assert(ownsSource(source));
    return ScopeBuilder._(this, null, source);
  }

  /// A scope builder for a child scope.
  ScopeBuilder childScopeBuilder(Scope parent) {
    return ScopeBuilder._(this, scopeFor(parent), null);
  }
}

/// Package-internal accessors for [DebugInfoProgram].
extension DebugInfoProgramInternal on DebugInfoProgram {
  NameTable get names => _names;

  OriginalSource sourceAt(int index) => _sources[index];

  bool ownsSource(OriginalSource source) =>
      identical(_uriToSource[source.fileUri], source);

  ScopeRecord scopeFor(Scope scope) => _scopes[scope.index];
}

/// Attributes of a single original source file. The modules of a program share
/// its sources.
final class OriginalSource {
  /// The index of this source in the sources of the program.
  final int _index;

  final Uri? fileUri;

  /// Whether the file is marked as ignored.
  final bool ignored;

  /// Content of the source, `null` if not provided.
  final String? content;

  OriginalSource._(
    this._index,
    this.fileUri, {
    required this.content,
    required this.ignored,
  });

  @override
  String toString() => 'OriginalSource($fileUri)';
}

/// Package-internal accessors for [OriginalSource].
extension OriginalSourceInternal on OriginalSource {
  int get index => _index;
}

/// Distinct names in the order of their first use.
class NameTable {
  final List<String> names = [];
  final Map<String, int> _indices = {};

  /// The index of [name] in [names], which is added at the end on its first
  /// use.
  int intern(String name) => _indices[name] ??= _add(name);

  int _add(String name) {
    final index = names.length;
    names.add(name);
    return index;
  }
}

class ScopeRecord(
  final int index,
  final OriginalSource source,
  final ScopeRecord? parent, {
  required final int startLine,
  required final int startColumn,
  required final int endLine,
  required final int endColumn,
  required final String? name,
  required final String? kind,
  required final bool isStackFrame,
}) {
  Scope handle() => DebugItemInternalMethods.makeScopeHandle(index);

  Scope get parentHandle => parent?.handle() ?? Scope.none;

  /// The hash of the container and range, for deduplicating scopes in
  /// [DebugInfoProgram._scopeSet].
  ///
  /// The container of a scope is its parent scope, or its source for a
  /// top-level scope. Sources are canonical, so URIs are not hashed. The name
  /// and kind are only compared in [operator ==], since scopes with equal
  /// ranges in one container are rare.
  @override
  int get hashCode => Object.hash(
    parent?.index ?? -1 - source.index,
    startLine,
    startColumn,
    endLine,
    endColumn,
  );

  /// Whether this scope and [other] have the same container, range, name,
  /// kind, and stack-frame flag.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScopeRecord &&
          identical(parent, other.parent) &&
          identical(source, other.source) &&
          startLine == other.startLine &&
          startColumn == other.startColumn &&
          endLine == other.endLine &&
          endColumn == other.endColumn &&
          isStackFrame == other.isStackFrame &&
          name == other.name &&
          kind == other.kind;

  String rangeString() =>
      '[$startLine:$startColumn\u{2013}$endLine:$endColumn)';

  @override
  String toString() => 'ScopeRecord(#$index ${name ?? ""} ${rangeString()})';
}

bool lessEqualPosition(int line1, int column1, int line2, int column2) =>
    line1 < line2 || line1 == line2 && column1 <= column2;

/// Builder for a [Scope] in a source file or parent scope.
///
/// Equal scopes deduplicate to the same [Scope]. Distinct live scopes must
/// nest without overlapping; sibling overlaps fail at emission, except
/// coincident zero-width scopes.
///
/// `isStackFrame` should be `true` for function elements like methods or
/// function expressions, and `false` for other scopes like blocks and loops.
/// For function elements, `name` should be the name of the element.
// TODO(sra): Recommend specific values, if any, for `kind`.
final class ScopeBuilder {
  final DebugInfoProgram _program;
  final ScopeRecord? _parent;
  final OriginalSource _source;

  ScopeBuilder._(this._program, this._parent, OriginalSource? source)
    : _source = source ?? _parent!.source;

  int _startLine = -1;
  int _startColumn = -1;
  int _endLine = -1;
  int _endColumn = -1;

  String? _name;
  String? _kind;

  bool _isStackFrame = false;

  Scope _built = Scope.none;

  /// Sets the 0-based start-inclusive, end-exclusive range; empty ranges are
  /// allowed. Must be called once before [build], nested in any parent scope.
  void setPositions(
    int startLine,
    int startColumn,
    int endLine,
    int endColumn,
  ) {
    if (_startLine != -1) throw StateError('setPositions only once');
    _validatePositions(startLine, startColumn, endLine, endColumn);
    _startLine = startLine;
    _startColumn = startColumn;
    _endLine = endLine;
    _endColumn = endColumn;
  }

  void _validatePositions(
    int startLine,
    int startColumn,
    int endLine,
    int endColumn,
  ) {
    String range() => '[$startLine:$startColumn\u{2013}$endLine:$endColumn)';

    if (startLine < 0 || startColumn < 0 || endLine < 0 || endColumn < 0) {
      throw ArgumentError('not natural: ${range()}');
    }
    if (!lessEqualPosition(startLine, startColumn, endLine, endColumn)) {
      throw ArgumentError('not ordered: ${range()}');
    }
    if (_parent != null) {
      late final String rangeInParent =
          '[${_parent.startLine}:${_parent.startColumn}'
          ' ${range()} '
          '${_parent.endLine}:${_parent.endColumn})';

      if (!lessEqualPosition(
        _parent.startLine,
        _parent.startColumn,
        startLine,
        startColumn,
      )) {
        throw ArgumentError('start not nested: $rangeInParent');
      }
      if (!lessEqualPosition(
        endLine,
        endColumn,
        _parent.endLine,
        _parent.endColumn,
      )) {
        throw ArgumentError('end not nested: $rangeInParent');
      }
    }
  }

  void setName(String? name) => _name = name;

  void setKind(String? kind) => _kind = kind;

  void setIsStackFrame(bool isStackFrame) => _isStackFrame = isStackFrame;

  /// Builds and returns the [Scope], deduplicating equal scopes; later calls
  /// return the same handle and ignore subsequent setter calls.
  Scope build() {
    if (_built != Scope.none) return _built;
    if (_startLine == -1) throw StateError('setPositions not called');

    final scopes = _program._scopes;
    final scope = ScopeRecord(
      scopes.length,
      _source,
      _parent,
      startLine: _startLine,
      startColumn: _startColumn,
      endLine: _endLine,
      endColumn: _endColumn,
      name: _name,
      kind: _kind,
      isStackFrame: _isStackFrame,
    );
    // A compiler can create several copies of the same code, for example from
    // a mixin applied to several classes. The copies share one scope, so an
    // equal existing scope is used instead of the new one.
    final existing = _program._scopeSet.lookup(scope);
    if (existing != null) {
      return _built = existing.handle();
    }
    scopes.add(scope);
    _program._scopeSet.add(scope);
    return _built = scope.handle();
  }
}
