// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data';

import 'context_records.dart';
import 'function.dart';
import 'handle_stream.dart';
import 'handles.dart';
import 'program.dart';

/// A finalized [DebugInfoFunction] paired with its base offset in a module and
/// the handle stream whose offsets are relative to [baseOffset].
final class AssociatedFunction(
  final int baseOffset,
  final DebugInfoFunction function,
  final Uint8List handles,
);

/// Used sources and validated scope trees collected from the functions of a
/// module.
final class UsedModuleInfo({
  /// Used sources in discovery order.
  required final List<OriginalSource> usedSources,

  /// Used scopes in discovery order, with ancestors before descendants.
  required final List<ScopeRecord> usedScopes,

  /// Validated per-source scope trees built from [usedScopes].
  required final ScopeTree scopeTree,
}) {
  bool get hasScopes => usedScopes.isNotEmpty;
}

/// The used scopes of one module, arranged into a validated tree per source.
///
/// The modules of a program share its scopes, and an emitted artifact encodes
/// the subset that its module uses, so the trees belong to one module.
final class ScopeTree {
  /// The top-level used scopes of each used source, in textual order.
  final Map<OriginalSource, List<ScopeRecord>> roots;

  /// The used children of each used scope that has any, in textual order.
  final Map<ScopeRecord, List<ScopeRecord>> children;

  ScopeTree._(this.roots, this.children);

  /// Arranges [usedScopesBySource] into per-source trees and verifies that
  /// sibling scopes do not overlap.
  ///
  /// Every scope already had its parent containment validated by
  /// [ScopeBuilder], and every non-null parent must also appear in its source's
  /// list.
  factory ScopeTree.build(
    Map<OriginalSource, List<ScopeRecord>> usedScopesBySource,
  ) {
    final roots = <OriginalSource, List<ScopeRecord>>{};
    final children = Map<ScopeRecord, List<ScopeRecord>>.identity();
    for (final MapEntry(key: source, value: scopes)
        in usedScopesBySource.entries) {
      if (scopes.isEmpty) continue;
      final sourceRoots = roots[source] = <ScopeRecord>[];
      final sourceParents = <ScopeRecord>[];
      for (final scope in scopes) {
        final parent = scope.parent;
        if (parent == null) {
          sourceRoots.add(scope);
        } else {
          final siblings = children[parent];
          if (siblings == null) {
            children[parent] = [scope];
            sourceParents.add(parent);
          } else {
            siblings.add(scope);
          }
        }
      }
      _sortAndValidateSiblings(source, sourceRoots);
      for (final parent in sourceParents) {
        _sortAndValidateSiblings(source, children[parent]!);
      }
    }
    return ScopeTree._(roots, children);
  }

  static void _sortAndValidateSiblings(
    OriginalSource source,
    List<ScopeRecord> siblings,
  ) {
    if (siblings.length <= 1) return;
    siblings.sort(_compareSiblings);
    for (int i = 1; i < siblings.length; i++) {
      final prev = siblings[i - 1];
      final curr = siblings[i];
      if (!lessEqualPosition(
        prev.endLine,
        prev.endColumn,
        curr.startLine,
        curr.startColumn,
      )) {
        throw StateError(
          'Overlapping scopes in ${source.fileUri}: '
          '${prev.rangeString()} and ${curr.rangeString()}',
        );
      }
    }
  }

  static int _compareSiblings(ScopeRecord a, ScopeRecord b) {
    int cmp = a.startLine.compareTo(b.startLine);
    if (cmp != 0) return cmp;
    cmp = a.startColumn.compareTo(b.startColumn);
    if (cmp != 0) return cmp;
    cmp = a.endLine.compareTo(b.endLine);
    if (cmp != 0) return cmp;
    cmp = a.endColumn.compareTo(b.endColumn);
    if (cmp != 0) return cmp;
    return a.index.compareTo(b.index);
  }
}

/// Walks [functions] in [program] to collect used sources and, when
/// [includeScopes] is `true`, used scopes and their validated [ScopeTree].
UsedModuleInfo collectUsedSourcesAndScopes(
  DebugInfoProgram program,
  List<AssociatedFunction> functions, {
  required bool includeScopes,
}) {
  final collector = _SourceAndScopesCollector(program, includeScopes);
  for (final entry in functions) {
    collector.setRecords(entry.function.records);
    final reader = DebugInfoHandleReader(entry.handles);
    while (reader.moveNext()) {
      collector.visit(reader.handle);
    }
  }

  final usedSources = collector._usedSources.toList();
  final scopeTree = ScopeTree.build(collector._usedScopesBySource);
  return UsedModuleInfo(
    usedSources: usedSources,
    usedScopes: collector._usedScopes,
    scopeTree: scopeTree,
  );
}

/// Streams every handle entry of [function] in offset order, invoking
/// [onEntry] with `function.baseOffset + entryOffset` and the handle.
void walkFunctionHandles(
  AssociatedFunction function,
  void Function(int offset, DebugInfo info) onEntry,
) {
  final baseOffset = function.baseOffset;
  final reader = DebugInfoHandleReader(function.handles);
  while (reader.moveNext()) {
    onEntry(baseOffset + reader.offset, reader.handle);
  }
}

/// Tracks and deduplicates effective source positions across one or more
/// functions, calling [onUnmapped] and [onMapping] when the position changes.
abstract class ModulePositionWalker {
  final DebugInfoPositionResolver _resolver;

  OriginalSource? _activeSource;
  int _activeLine = -1;
  int _activeColumn = -1;
  String? _activeName;

  ModulePositionWalker(DebugInfoProgram program)
    : _resolver = DebugInfoPositionResolver(program, _emptyBytes);

  /// Switches to [function] before visiting its handles.
  ///
  /// Pass `resetState: true` to begin an independent position sequence at the
  /// function boundary, for example for per-function DWARF `.debug_line`
  /// sequences. With `resetState: false`, identical positions are deduplicated
  /// across function boundaries.
  void startFunction(AssociatedFunction function, {bool resetState = false}) {
    _resolver.setRecords(function.function.records);
    if (resetState) {
      _activeSource = null;
      _activeLine = -1;
      _activeColumn = -1;
      _activeName = null;
    }
  }

  /// Resolves [info] at [offset] and invokes [onUnmapped] or [onMapping] if the
  /// effective position changed.
  void visitAt(int offset, DebugInfo info) {
    _resolver.resolve(info);
    final source = _resolver.source;
    if (source == null) {
      if (_activeSource == null) return;
      _activeSource = null;
      onUnmapped(offset);
      return;
    }
    final line = _resolver.line;
    final column = _resolver.column;
    final name = _resolver.name;
    if (identical(source, _activeSource) &&
        line == _activeLine &&
        column == _activeColumn &&
        name == _activeName) {
      return;
    }
    _activeSource = source;
    _activeLine = line;
    _activeColumn = column;
    _activeName = name;
    onMapping(offset, source, line, column, name);
  }

  /// Called when generated code at [offset] transitions from mapped to
  /// unmapped.
  void onUnmapped(int offset);

  /// Called when generated code at [offset] transitions to a new source
  /// position.
  void onMapping(
    int offset,
    OriginalSource source,
    int line,
    int column,
    String? name,
  );
}

/// Tracks the active stack of scopes and inlined call sites across handles,
/// emitting minimal [onRangeEnd] and [onRangeStart] transitions via the lowest
/// common ancestor of consecutive stacks.
abstract class ScopeRangeWalker {
  final DebugInfoProgram _program;
  late final _RangeRecordVisitor _visitor = _RangeRecordVisitor(
    _program,
    _openFramesByHandle,
    _root,
  );

  final _RangeFrame _root = _RangeFrame.root();
  late _RangeFrame _activeFrame = _root;

  /// Currently open frames indexed by their function-local `inScope` or
  /// `inlinedScope` handle.
  ///
  /// When a newly resolved frame matches an open frame by value, the entry is
  /// re-keyed to the new handle. Cleared on [startFunction] because handles are
  /// function-local; any frames kept open across function boundaries have their
  /// [_RangeFrame.cachedHandle] reset to [DebugInfo.none] until closed or
  /// matched.
  final Map<DebugInfo, _RangeFrame> _openFramesByHandle = {};

  int _lastOffset = -1;

  ScopeRangeWalker(this._program);

  /// Switches to [function] before visiting its handles.
  ///
  /// When [closeOpenRangesAt] is given, any open ranges from the preceding
  /// function are closed at that offset before entering [function], as needed
  /// for per-function scope trees such as DWARF debug information entries. When
  /// omitted, matching ranges continue across function boundaries, as used by
  /// Source Map v3.
  void startFunction(AssociatedFunction function, {int? closeOpenRangesAt}) {
    if (closeOpenRangesAt != null) {
      _lastOffset = closeOpenRangesAt;
      _updateRanges(closeOpenRangesAt, _root);
    }
    _visitor.setRecords(function.function.records);
    // Handles are function-local, so cached handles from the previous function
    // cannot match handles in the new function.
    _openFramesByHandle.clear();
    for (var frame = _activeFrame; frame.depth > 0; frame = frame.parent!) {
      frame.cachedHandle = DebugInfo.none;
    }
  }

  /// Transitions the active scope and inlining stack at [offset] to match
  /// [info].
  void visitAt(int offset, DebugInfo info) {
    _lastOffset = offset;
    final target = _visitor.resolveFrame(info);
    _updateRanges(offset, target);
  }

  /// Closes all remaining open ranges at [offset], or at the last visited
  /// offset if [offset] is omitted.
  void finish([int? offset]) {
    _updateRanges(offset ?? _lastOffset, _root);
    assert(identical(_activeFrame, _root) && _openFramesByHandle.isEmpty);
  }

  /// Called when generated code at [offset] enters [scope].
  ///
  /// When [isInlined] is `true`, [callSiteSource], [callSiteLine], and
  /// [callSiteColumn] describe the call site in the caller.
  void onRangeStart(
    int offset,
    ScopeRecord scope, {
    required bool isInlined,
    OriginalSource? callSiteSource,
    int callSiteLine = -1,
    int callSiteColumn = -1,
  });

  /// Called when generated code at [offset] exits the innermost open range.
  void onRangeEnd(int offset);

  _RangeFrame _findLca(_RangeFrame a, _RangeFrame b) {
    while (a.depth > b.depth) {
      a = a.parent!;
    }
    while (b.depth > a.depth) {
      b = b.parent!;
    }
    return _commonPrefix(a, b);
  }

  _RangeFrame _commonPrefix(_RangeFrame a, _RangeFrame b) {
    assert(a.depth == b.depth);
    if (identical(a, b)) return a;
    assert(a.depth > 0 && a.cachedHandle != b.cachedHandle);
    final parentLca = _commonPrefix(a.parent!, b.parent!);
    if (identical(parentLca, a.parent) && a.matches(b)) {
      return a;
    }
    return parentLca;
  }

  void _updateRanges(int offset, _RangeFrame target) {
    if (identical(_activeFrame, target)) return;
    final lca = _findLca(_activeFrame, target);
    while (_activeFrame.depth > lca.depth) {
      onRangeEnd(offset);
      _openFramesByHandle.remove(_activeFrame.cachedHandle);
      _activeFrame = _activeFrame.parent!;
    }
    // Frames of `target` that match open frames continue their ranges and
    // replace the open frames.
    var targetFrame = target;
    while (targetFrame.depth > lca.depth) {
      targetFrame = targetFrame.parent!;
    }
    for (
      var openFrame = lca;
      !identical(openFrame, targetFrame);
      openFrame = openFrame.parent!
    ) {
      _openFramesByHandle.remove(openFrame.cachedHandle);
      _openFramesByHandle[targetFrame.cachedHandle] = targetFrame;
      targetFrame = targetFrame.parent!;
    }
    _openNewFrames(offset, target, lca.depth);
    _activeFrame = target;
    assert(_openFramesByHandle.length == _activeFrame.depth);
  }

  void _openNewFrames(int offset, _RangeFrame frame, int lcaDepth) {
    if (frame.depth <= lcaDepth) return;
    _openNewFrames(offset, frame.parent!, lcaDepth);
    final scopeRecord = _program.scopeFor(frame.scope);
    onRangeStart(
      offset,
      scopeRecord,
      isInlined: frame.isInlined,
      callSiteSource: frame.callSiteSource,
      callSiteLine: frame.callSiteLine,
      callSiteColumn: frame.callSiteColumn,
    );
    assert(frame.cachedHandle != DebugInfo.none);
    assert(!_openFramesByHandle.containsKey(frame.cachedHandle));
    _openFramesByHandle[frame.cachedHandle] = frame;
  }
}

/// Collects the used sources and, with [_includeScopes], the used scopes.
class _SourceAndScopesCollector extends DebugInfoRecordVisitor {
  final bool _includeScopes;

  /// The records visited in the current function, one bit per byte offset in
  /// [bytes], reused across functions.
  _VisitedBits _visited = _VisitedBits.empty;
  final Set<OriginalSource> _usedSources = {};
  final Set<Scope> _usedScopeHandles = {};
  final List<ScopeRecord> _usedScopes = [];
  final Map<OriginalSource, List<ScopeRecord>> _usedScopesBySource = {};

  _SourceAndScopesCollector(DebugInfoProgram program, this._includeScopes)
    : super(program, _emptyBytes);

  @override
  void setRecords(Uint8List records) {
    super.setRecords(records);
    _visited = _visited.reset(records.length);
  }

  @override
  void visit(DebugInfo info) {
    if (info != DebugInfo.none && !_visited.add(info.index)) return;
    super.visit(info);
  }

  void _addScope(Scope scope) {
    if (!_includeScopes) {
      // A mapping without a source has the source of its scope.
      _usedSources.add(scopeFor(scope).source);
      return;
    }
    if (_usedScopeHandles.add(scope)) {
      final ScopeRecord record = scopeFor(scope);
      final parent = record.parentHandle;
      if (parent != Scope.none) {
        _addScope(parent);
      }
      final OriginalSource source = record.source;
      _usedSources.add(source);
      (_usedScopesBySource[source] ??= []).add(record);
      _usedScopes.add(record);
    }
  }

  @override
  void visitMapping(
    DebugInfo parent,
    OriginalSource? source,
    int line,
    int column,
    String? name,
  ) {
    if (source != null) _usedSources.add(source);
    visitParent(parent);
  }

  @override
  void visitInScope(DebugInfo parent, Scope scope) {
    _addScope(scope);
    visitParent(parent);
  }

  @override
  void visitInlinedScope(DebugInfo parent, Scope scope) {
    _addScope(scope);
    visitParent(parent);
  }
}

/// Bitset marking visited byte offsets within a function's context records.
extension type _VisitedBits._(Uint8List _bytes) {
  static final _VisitedBits empty = _VisitedBits._(_emptyBytes);

  _VisitedBits(int bitCount) : _bytes = Uint8List((bitCount + 7) >> 3);

  /// Returns a cleared bitset large enough for [bitCount] bits, reusing this
  /// buffer when possible.
  _VisitedBits reset(int bitCount) {
    final needed = (bitCount + 7) >> 3;
    if (_bytes.length < needed) return _VisitedBits(bitCount);
    _bytes.fillRange(0, needed, 0);
    return this;
  }

  /// Marks [offset] as visited, returning `true` if it was not already visited.
  bool add(int offset) {
    final index = offset >> 3;
    final bit = 1 << (offset & 7);
    final byte = _bytes[index];
    if (byte & bit != 0) return false;
    _bytes[index] = byte | bit;
    return true;
  }
}

class _RangeFrame {
  final _RangeFrame? parent;
  final int depth;
  final Scope scope;
  final bool isInlined;
  final OriginalSource? scopeSource;
  final OriginalSource? callSiteSource;
  final int callSiteLine;
  final int callSiteColumn;

  /// The function-local `inScope` or `inlinedScope` handle that produced this
  /// frame, or [DebugInfo.none] if carried over from an earlier function.
  DebugInfo cachedHandle = DebugInfo.none;

  _RangeFrame.root()
    : parent = null,
      depth = 0,
      scope = Scope.none,
      isInlined = false,
      scopeSource = null,
      callSiteSource = null,
      callSiteLine = -1,
      callSiteColumn = -1;

  _RangeFrame(
    _RangeFrame this.parent,
    this.scope, {
    required this.isInlined,
    required this.scopeSource,
    this.callSiteSource,
    this.callSiteLine = -1,
    this.callSiteColumn = -1,
  }) : depth = parent.depth + 1;

  bool matches(_RangeFrame other) =>
      identical(this, other) ||
      (scope == other.scope &&
          isInlined == other.isInlined &&
          identical(callSiteSource, other.callSiteSource) &&
          callSiteLine == other.callSiteLine &&
          callSiteColumn == other.callSiteColumn);
}

class _RangeRecordVisitor extends DebugInfoRecordVisitor {
  final Map<DebugInfo, _RangeFrame> _openFramesByHandle;
  final _RangeFrame _root;
  late _RangeFrame _currentFrame = _root;
  OriginalSource? _source;
  int _line = -1;
  int _column = -1;

  _RangeRecordVisitor(
    DebugInfoProgram program,
    this._openFramesByHandle,
    this._root,
  ) : super(program, _emptyBytes);

  _RangeFrame resolveFrame(DebugInfo info) {
    _currentFrame = _root;
    _source = null;
    _line = -1;
    _column = -1;
    visit(info);
    return _currentFrame;
  }

  @override
  void visit(DebugInfo info) {
    final existing = _openFramesByHandle[info];
    if (existing != null) {
      _currentFrame = existing;
      _source = existing.scopeSource;
      _line = -1;
      _column = -1;
      return;
    }
    super.visit(info);
    if (_currentFrame.depth > 0 &&
        _currentFrame.cachedHandle == DebugInfo.none) {
      _currentFrame.cachedHandle = info;
    }
  }

  @override
  void visitUnmapped(DebugInfo parent) {
    visitParent(parent);
    _line = -1;
    _column = -1;
  }

  @override
  void visitMapping(
    DebugInfo parent,
    OriginalSource? source,
    int line,
    int column,
    String? name,
  ) {
    visitParent(parent);
    if (source != null) _source = source;
    _line = line;
    _column = column;
  }

  @override
  void visitInScope(DebugInfo parent, Scope scope) {
    visitParent(parent);
    final scopeSource = scopeFor(scope).source;
    _currentFrame = _RangeFrame(
      _currentFrame,
      scope,
      isInlined: false,
      scopeSource: scopeSource,
    );
    _source = scopeSource;
    _line = -1;
    _column = -1;
  }

  @override
  void visitInlinedScope(DebugInfo parent, Scope scope) {
    visitParent(parent);
    if (_line < 0 || _column < 0) {
      throw StateError('Inlined call site has no position');
    }
    final callSiteSource = _source;
    if (callSiteSource == null) {
      throw StateError('Inlined call site has no source');
    }
    final scopeSource = scopeFor(scope).source;
    _currentFrame = _RangeFrame(
      _currentFrame,
      scope,
      isInlined: true,
      scopeSource: scopeSource,
      callSiteSource: callSiteSource,
      callSiteLine: _line,
      callSiteColumn: _column,
    );
    _source = scopeSource;
    _line = -1;
    _column = -1;
  }
}

final Uint8List _emptyBytes = Uint8List(0);
