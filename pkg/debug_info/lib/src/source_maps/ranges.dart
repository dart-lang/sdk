// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'indices.dart';
import 'scopes_constants.dart';
import 'utils.dart';
import 'vlq.dart';

/// One segment from the source map `ranges` list, decoded independently on
/// first use.
class RangeSegment {
  final List<String> _names;
  final int _sourceCount;

  // The encoded segment, cleared once decoded or after a decode failure.
  String? _encoded;

  List<GeneratedRange>? _decodedRoots;
  Object? _decodeError;

  bool _hasStart = false;
  GeneratedPosition? _start;

  RangeSegment(String this._encoded, this._names, {required this._sourceCount});

  /// The generated position of the first range of this segment, or `null` if
  /// it has no ranges. Before the segment is decoded, this reads only its
  /// first range.
  GeneratedPosition? get start {
    if (_hasStart) return _start;
    final error = _decodeError;
    if (error != null) throw error;
    final decoded = _decodedRoots;
    if (decoded != null) {
      _hasStart = true;
      return _start = decoded.isEmpty
          ? null
          : GeneratedPosition(
              decoded.first.startLine,
              decoded.first.startColumn,
            );
    }
    try {
      final result = RangesDecoder.firstStart(_encoded!);
      _hasStart = true;
      return _start = result;
    } catch (e) {
      _encoded = null;
      _decodeError = e;
      rethrow;
    }
  }

  /// The root ranges of this segment, decoded on first access.
  List<GeneratedRange> get roots {
    ensureFullyDecoded();
    return _decodedRoots!;
  }

  void ensureFullyDecoded() {
    if (_decodedRoots != null) return;
    final error = _decodeError;
    if (error != null) throw error;
    final encoded = _encoded!;
    _encoded = null;
    try {
      _decodedRoots = RangesDecoder.decode(
        encoded,
        _names,
        sourceCount: _sourceCount,
      );
    } catch (e) {
      _decodeError = e;
      rethrow;
    }
  }

  /// The innermost range in this segment that contains the position at [line]
  /// and [column], or `null` if there is none.
  GeneratedRange? innermostAt(int line, int column) {
    // Ranges are start-inclusive, end-exclusive, non-overlapping, and in
    // generated order; taking the last sibling starting at or before the
    // position also skips preceding empty ranges at the same start.
    GeneratedRange? current;
    var candidates = roots;
    while (candidates.isNotEmpty) {
      final firstAfter = binarySearchFirstWhere(
        0,
        candidates.length,
        (i) => isBefore(
          line,
          column,
          candidates[i].startLine,
          candidates[i].startColumn,
        ),
      );
      if (firstAfter == 0) break;
      final candidate = candidates[firstAfter - 1];
      if (!isBefore(line, column, candidate.endLine, candidate.endColumn)) {
        break;
      }
      current = candidate;
      candidates = candidate.children;
    }
    return current;
  }
}

/// A decoded generated range from a segment of the `ranges` field.
///
/// Corresponds to a Generated Range Record in the ECMA-426 Scopes proposal:
/// https://tc39.es/ecma426/branch/proposal-scopes/#sec-generated-range-record-type
final class GeneratedRange {
  static const List<GeneratedRange> _empty = [];
  static const List<BindingRecord> _emptyBindings = [];
  static const List<List<BindingRecord>> _emptyVariableBindings = [];

  final GeneratedRange? parent;
  final int startLine;
  final int startColumn;
  int _endLine = 0;
  int _endColumn = 0;
  final StackFrameType stackFrameType;

  /// The index into `sources` of the defining scope's source, or
  /// [SourceIndex.none].
  final SourceIndex definitionSourceIndex;

  /// The index of the defining scope within its source, or [ScopeIndex.none].
  final ScopeIndex definitionScopeIndex;

  RawCallSite? _callSite;
  List<List<BindingRecord>> _bindings = _emptyVariableBindings;
  List<GeneratedRange> _children = _empty;

  GeneratedRange._(
    this.parent,
    this.startLine,
    this.startColumn, {
    required this.stackFrameType,
    required this.definitionSourceIndex,
    required this.definitionScopeIndex,
  });

  int get endLine => _endLine;
  int get endColumn => _endColumn;
  RawCallSite? get callSite => _callSite;

  /// Per-variable binding timelines matching the defining scope's variables, or
  /// empty if no binding items were present.
  ///
  /// See https://tc39.es/ecma426/branch/proposal-scopes/#sec-GeneratedRangeBindings
  List<List<BindingRecord>> get bindings => _bindings;
  List<GeneratedRange> get children => _children;

  bool get hasDefinition => definitionSourceIndex.isValid;

  /// Whether this range suppresses its frame from stack traces, covering both
  /// [StackFrameType.hidden] and [StackFrameType.reserved].
  bool get isHidden => stackFrameType == .hidden || stackFrameType == .reserved;

  void _finish(
    int endLine,
    int endColumn,
    List<GeneratedRange> children,
    List<List<BindingRecord>> bindings,
  ) {
    _endLine = endLine;
    _endColumn = endColumn;
    _children = children;
    _bindings = bindings;
  }
}

/// The stack frame type of a generated range in the ECMA-426 Scopes extension.
///
/// - [none]: not a generated stack frame, such as a block or inlined body.
/// - [original]: a generated stack frame shown in stack traces.
/// - [reserved]: hidden bit set without the stack-frame bit.
/// - [hidden]: a generated stack frame omitted from stack traces.
enum StackFrameType { none, original, reserved, hidden }

/// A decoded call site before resolving relative positions against the
/// enclosing stack frame's defining scope.
///
/// `sourceIndex` is [SourceIndex.none] for relative call sites. When `line` is
/// also -1, `column` is relative to the enclosing scope's start column on its
/// start line; otherwise `line` is a line offset from the scope start and
/// `column` is absolute.
final class const RawCallSite(
  final SourceIndex sourceIndex,
  final int line,
  final int column,
);

/// A variable binding expression active from a generated position, or `null`
/// [binding] when the variable is unavailable, for instance before it is
/// initialized, when optimized out, or later in a range after its register or
/// local is reused.
///
/// Corresponds to a Binding Record in the ECMA-426 Scopes proposal:
/// https://tc39.es/ecma426/branch/proposal-scopes/#sec-binding-record-type
final class const BindingRecord(
  final int fromLine,
  final int fromColumn,
  final String? binding,
);

/// Decodes a segment of the `ranges` field of a source map.
///
/// Implements the generated range grammar and decoding algorithm:
/// https://tc39.es/ecma426/branch/proposal-scopes/#sec-generated-range-grammar
/// https://tc39.es/ecma426/branch/proposal-scopes/#sec-DecodeGeneratedRanges
class RangesDecoder extends VlqScanner {
  static const _rangeStartTag = Token.vlq(ScopesTag.generatedRangeStart);
  static const _rangeEndTag = Token.vlq(ScopesTag.generatedRangeEnd);
  static const _rangeBindingsTag = Token.vlq(ScopesTag.generatedRangeBindings);
  static const _subRangeBindingTag = Token.vlq(
    ScopesTag.generatedSubRangeBinding,
  );
  static const _rangeCallSiteTag = Token.vlq(ScopesTag.generatedRangeCallSite);
  static const _rangeRelativeCallSiteTag = Token.vlq(
    ScopesTag.generatedRangeRelativeCallSite,
  );
  static const int maxPosition = 0x7FFFFFFF;
  static const int _maxNestingDepth = 512;
  static const int _maxVariableIndex = 1000;
  static const int _stackFrameMask =
      RangeFlag.isStackFrame | RangeFlag.isHidden;

  final List<String> _names;
  final int _sourceCount;

  GeneratedRange? _current;

  // Flat stack of completed children; `_childStarts` marks each open range's
  // slice in `_pendingChildren`.
  final List<GeneratedRange> _pendingChildren = [];
  final List<int> _childStarts = [];
  final List<List<List<BindingRecord>?>?> _openBindings = [];

  // Segment-wide delta accumulators for generated positions and definitions.
  int _rangeLine = 0;
  int _rangeColumn = 0;
  int _sourceIndex = 0;
  int _scopeIndex = 0;

  RangesDecoder._(super.string, this._names, this._sourceCount);

  /// Decodes all generated ranges in [encoded] using [names] for bindings.
  static List<GeneratedRange> decode(
    String encoded,
    List<String> names, {
    required int sourceCount,
  }) => RangesDecoder._(encoded, names, sourceCount)._run();

  /// The generated position of the first range in [encoded], read without
  /// decoding the rest, or `null` if there are no ranges.
  static GeneratedPosition? firstStart(String encoded) {
    final scanner = VlqScanner(encoded);
    while (scanner.current.isVlq) {
      if (scanner.current == _rangeStartTag) {
        scanner.accept();
        final flags = scanner.expectVlqu();
        final line = flags & RangeFlag.hasLine != 0 ? scanner.expectVlqu() : 0;
        final column = scanner.expectVlqu();
        if (line > maxPosition || column > maxPosition) {
          scanner.unexpected('out-of-range generated position $line:$column');
        }
        return GeneratedPosition(line, column);
      }
      if (scanner.current == _rangeEndTag ||
          scanner.current == _rangeBindingsTag ||
          scanner.current == _subRangeBindingTag ||
          scanner.current == _rangeCallSiteTag) {
        scanner.unexpected();
      }
      // Skip leading vendor extension or unknown items.
      scanner
        ..accept()
        ..skipTrailingVlqList()
        ..endItem();
    }
    if (scanner.current != .end) {
      scanner.unexpected();
    }
    return null;
  }

  List<GeneratedRange> _run() {
    while (current.isVlq) {
      switch (current) {
        case _rangeStartTag:
          _decodeRangeStart();
        case _rangeEndTag:
          _decodeRangeEnd();
        case _rangeBindingsTag:
          unexpected(
            'GeneratedRangeBindings must immediately follow GeneratedRangeStart',
          );
        case _subRangeBindingTag:
          _decodeSubRangeBinding();
        case _rangeCallSiteTag:
          _decodeCallSite();
        case _rangeRelativeCallSiteTag:
          // TODO(sra): Implement GeneratedRangeRelativeCallSite decoding.
          accept();
          skipTrailingVlqList();
          endItem();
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
      unexpected('Missing GeneratedRangeEnd item');
    }
    assert(_childStarts.isEmpty);
    assert(_openBindings.isEmpty);
    return takeFixedTail(_pendingChildren, 0, GeneratedRange._empty);
  }

  void _decodeRangeStart() {
    if (_childStarts.length >= _maxNestingDepth) {
      unexpected('GeneratedRange nesting depth exceeding $_maxNestingDepth');
    }
    accept();

    final flags = expectVlqu();
    final hasLine = flags & RangeFlag.hasLine != 0;
    final hasDefinition = flags & RangeFlag.hasDefinition != 0;
    final StackFrameType stackFrameType = switch (flags & _stackFrameMask) {
      0 => .none,
      RangeFlag.isStackFrame => .original,
      RangeFlag.isHidden => .reserved,
      _stackFrameMask => .hidden,
      _ => throw StateError('Unreachable'),
    };

    final int line = hasLine ? expectVlqu() : 0;
    final int column = expectVlqu();
    _advancePosition(line, column);

    var definitionSourceIndex = SourceIndex.none;
    var definitionScopeIndex = ScopeIndex.none;
    if (hasDefinition) {
      // Signed delta in the same source, unsigned index in a new source:
      // https://tc39.es/ecma426/branch/proposal-scopes/#sec-GeneratedRangeDefinition
      final sourceOffset = expectVlqs();
      if (sourceOffset == 0) {
        _scopeIndex += expectVlqs();
      } else {
        _sourceIndex += sourceOffset;
        _scopeIndex = expectVlqu();
      }
      if (_sourceIndex < 0 || _sourceIndex >= _sourceCount) {
        unexpected('out-of-range source index $_sourceIndex');
      }
      if (_scopeIndex < 0) {
        unexpected('negative scope index $_scopeIndex');
      }
      definitionSourceIndex = SourceIndex(_sourceIndex);
      definitionScopeIndex = ScopeIndex(_scopeIndex);
    }

    final range = GeneratedRange._(
      _current,
      _rangeLine,
      _rangeColumn,
      stackFrameType: stackFrameType,
      definitionSourceIndex: definitionSourceIndex,
      definitionScopeIndex: definitionScopeIndex,
    );
    _childStarts.add(_pendingChildren.length);
    _openBindings.add(null);
    _current = range;

    // Ignore future trailing fields: https://github.com/tc39/ecma426/issues/272
    skipTrailingVlqList();
    endItem();

    if (current == _rangeBindingsTag) {
      _decodeRangeBindings();
    }
  }

  void _decodeRangeBindings() {
    accept();
    int variableIndex = 0;
    while (current.isVlq) {
      // 0 encodes unavailable, n > 0 encodes `_names[n - 1]`:
      // https://tc39.es/ecma426/branch/proposal-scopes/#sec-BindingExpression
      final bindingIndex = NameIndex(expectVlqu() - 1);
      _storeBinding(
        VariableIndex(variableIndex++),
        _rangeLine,
        _rangeColumn,
        bindingIndex,
      );
    }
    endItem();
  }

  void _decodeRangeEnd() {
    final range = _current;
    if (range == null) unexpected();
    accept();

    final int line;
    final int column;
    // One VLQ is a same-line column offset; two VLQs are line and column.
    final first = expectVlq();
    if (current.isVlq) {
      line = first.unsignedValue;
      column = expectVlqu();
    } else {
      line = 0;
      column = first.unsignedValue;
    }
    _advancePosition(line, column);

    final childStart = _childStarts.removeLast();
    final rawBindings = _openBindings.removeLast();
    final bindings = rawBindings == null
        ? GeneratedRange._emptyVariableBindings
        : List<List<BindingRecord>>.unmodifiableOf([
            for (final records in rawBindings)
              records == null
                  ? GeneratedRange._emptyBindings
                  : List.unmodifiableOf(records),
          ]);
    range._finish(
      _rangeLine,
      _rangeColumn,
      takeFixedTail(_pendingChildren, childStart, GeneratedRange._empty),
      bindings,
    );
    _pendingChildren.add(range);
    _current = range.parent;

    endItem();
  }

  void _decodeSubRangeBinding() {
    final range = _current;
    if (range == null) {
      unexpected('GeneratedSubRangeBinding outside of range');
    }
    accept();

    // See https://tc39.es/ecma426/branch/proposal-scopes/#sec-GeneratedSubRangeBindings
    final variableIndex = VariableIndex(expectVlqu());

    // Sub-range binding positions accumulate from this range's start, not
    // `_rangeLine` and `_rangeColumn`.
    int accumulatorLine = range.startLine;
    int accumulatorColumn = range.startColumn;
    do {
      final line = expectVlqu();
      final column = expectVlqu();
      final bindingIndex = NameIndex(expectVlqu() - 1);
      if (line != 0) accumulatorColumn = 0;
      accumulatorLine += line;
      accumulatorColumn += column;
      if (accumulatorLine > maxPosition || accumulatorColumn > maxPosition) {
        unexpected(
          'out-of-range sub-range binding position '
          '$accumulatorLine:$accumulatorColumn',
        );
      }
      _storeBinding(
        variableIndex,
        accumulatorLine,
        accumulatorColumn,
        bindingIndex,
      );
    } while (current.isVlq);

    endItem();
  }

  void _decodeCallSite() {
    final range = _current;
    if (range == null) {
      unexpected('GeneratedRangeCallSite outside of range');
    }
    if (range._callSite != null) {
      unexpected('GeneratedRangeCallSite duplicate');
    }

    // One VLQ is a same-line column offset; two VLQs are line offset and
    // absolute column; three VLQs are source, line, and column.
    // See https://tc39.es/ecma426/branch/proposal-scopes/#sec-GeneratedRangeCallSite
    accept();
    final first = expectVlq();
    if (current.isVlq) {
      final second = expectVlq();
      if (current.isVlq) {
        final third = expectVlq();
        final sourceIndex = first.unsignedValue;
        if (sourceIndex >= _sourceCount) {
          unexpected('out-of-range source index $sourceIndex');
        }
        final line = second.unsignedValue;
        final column = third.unsignedValue;
        if (line > maxPosition || column > maxPosition) {
          unexpected('out-of-range call site position $line:$column');
        }
        range._callSite = RawCallSite(SourceIndex(sourceIndex), line, column);
      } else {
        final lineOffset = first.unsignedValue;
        final column = second.unsignedValue;
        if (lineOffset > maxPosition || column > maxPosition) {
          unexpected('out-of-range call site position $lineOffset:$column');
        }
        range._callSite = RawCallSite(SourceIndex.none, lineOffset, column);
      }
    } else {
      final columnOffset = first.unsignedValue;
      if (columnOffset > maxPosition) {
        unexpected('out-of-range call site column offset $columnOffset');
      }
      range._callSite = RawCallSite(SourceIndex.none, -1, columnOffset);
    }
    endItem();
  }

  void _advancePosition(int line, int column) {
    if (line != 0) _rangeColumn = 0;
    _rangeLine += line;
    _rangeColumn += column;
    if (_rangeLine < 0 ||
        _rangeLine > maxPosition ||
        _rangeColumn < 0 ||
        _rangeColumn > maxPosition) {
      unexpected('out-of-range generated position $_rangeLine:$_rangeColumn');
    }
  }

  // `NameIndex.none` means the variable is unavailable.
  void _storeBinding(
    VariableIndex variableIndex,
    int fromLine,
    int fromColumn,
    NameIndex bindingIndex,
  ) {
    if (variableIndex.index > _maxVariableIndex) {
      unexpected('out-of-range binding variable index ${variableIndex.index}');
    }
    final bindings = _openBindings.last ??= [];
    while (bindings.length <= variableIndex.index) {
      bindings.add(null);
    }
    (bindings[variableIndex.index] ??= []).add(
      BindingRecord(fromLine, fromColumn, _nameOrNull(bindingIndex)),
    );
  }

  String? _nameOrNull(NameIndex nameIndex) {
    if (nameIndex.isNone) return null;
    if (nameIndex.index >= _names.length) {
      unexpected('out-of-range name index ${nameIndex.index}');
    }
    return _names[nameIndex.index];
  }
}
