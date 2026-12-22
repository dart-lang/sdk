// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'scopes_constants.dart';
import 'vlq.dart';

/// Encodes generated ranges into an ECMA-426 `ranges` segment string.
///
/// Positions passed to [startRange] and [endRange] must be non-decreasing in
/// line, then column order.
class RangesEncoder {
  final StringBuffer _buffer = StringBuffer();

  int _lastLine = 0;
  int _lastColumn = 0;
  int _lastSourceIndex = 0;
  int _lastScopeIndex = 0;
  bool _firstItem = true;

  bool get isEmpty => _buffer.isEmpty;
  bool get isNotEmpty => _buffer.isNotEmpty;

  /// Writes a `GeneratedRangeStart` item at [line] and [column].
  ///
  /// Pass [definitionSourceIndex] >= 0 and [definitionScopeIndex] >= 0 to
  /// attach an original scope definition.
  void startRange({
    int line = 0,
    required int column,
    int definitionSourceIndex = -1,
    int definitionScopeIndex = -1,
    bool isStackFrame = false,
    bool isHidden = false,
  }) {
    assert(line >= _lastLine);
    assert(column >= 0);
    assert(line > _lastLine || column >= _lastColumn);
    final hasDefinition = definitionSourceIndex >= 0;
    assert(!hasDefinition || definitionScopeIndex >= 0);
    assert(!isHidden || isStackFrame);
    _startItem(ScopesTag.generatedRangeStart);
    final lineDelta = line - _lastLine;
    final hasLine = lineDelta != 0;
    int flags = 0;
    if (hasLine) flags |= RangeFlag.hasLine;
    if (hasDefinition) flags |= RangeFlag.hasDefinition;
    if (isStackFrame) flags |= RangeFlag.isStackFrame;
    if (isHidden) flags |= RangeFlag.isHidden;
    encodeUnsignedVlq(_buffer, flags);

    if (hasLine) {
      encodeUnsignedVlq(_buffer, lineDelta);
      encodeUnsignedVlq(_buffer, column);
    } else {
      encodeUnsignedVlq(_buffer, column - _lastColumn);
    }
    _lastLine = line;
    _lastColumn = column;

    if (hasDefinition) {
      final sourceDelta = definitionSourceIndex - _lastSourceIndex;
      encodeSignedVlq(_buffer, sourceDelta);
      _lastSourceIndex = definitionSourceIndex;
      if (sourceDelta == 0) {
        encodeSignedVlq(_buffer, definitionScopeIndex - _lastScopeIndex);
      } else {
        encodeUnsignedVlq(_buffer, definitionScopeIndex);
      }
      _lastScopeIndex = definitionScopeIndex;
    }
  }

  /// Writes an absolute `GeneratedRangeCallSite` item for the innermost open
  /// range.
  void addCallSite({
    required int sourceIndex,
    required int line,
    required int column,
  }) {
    assert(sourceIndex >= 0);
    assert(line >= 0);
    assert(column >= 0);
    // TODO(sra): Encode the call site relative to the start of the enclosing scope
    // with a `J` item, once debuggers support it. Chrome DevTools ignores `J`
    // items, so the call site would be lost.
    _startItem(ScopesTag.generatedRangeCallSite);
    encodeUnsignedVlq(_buffer, sourceIndex);
    encodeUnsignedVlq(_buffer, line);
    encodeUnsignedVlq(_buffer, column);
  }

  /// Writes a `GeneratedRangeEnd` item at [line] and [column].
  void endRange({int line = 0, required int column}) {
    assert(line >= _lastLine);
    assert(column >= 0);
    assert(line > _lastLine || column >= _lastColumn);
    _startItem(ScopesTag.generatedRangeEnd);
    final lineDelta = line - _lastLine;
    if (lineDelta != 0) {
      encodeUnsignedVlq(_buffer, lineDelta);
      encodeUnsignedVlq(_buffer, column);
    } else {
      encodeUnsignedVlq(_buffer, column - _lastColumn);
    }
    _lastLine = line;
    _lastColumn = column;
  }

  void _startItem(int tag) {
    if (!_firstItem) _buffer.write(',');
    _firstItem = false;
    encodeUnsignedVlq(_buffer, tag);
  }

  @override
  String toString() => _buffer.toString();
}
