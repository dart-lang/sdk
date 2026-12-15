// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'scopes_constants.dart';
import 'vlq.dart';

/// Encodes original scopes of one source file into an ECMA-426 `scopes` entry.
///
/// Positions passed to [startScope] and [endScope] must be non-decreasing in
/// line, then column order.
class ScopesEncoder {
  final StringBuffer _buffer = StringBuffer();

  int _lastLine = 0;
  int _lastColumn = 0;
  int _lastNameIndex = 0;
  int _lastKindIndex = 0;
  bool _firstItem = true;

  /// Writes an `OriginalScopeStart` item.
  ///
  /// Pass [nameIndex] < 0 or [kindIndex] < 0 to omit the respective field.
  void startScope({
    required int startLine,
    required int startColumn,
    int nameIndex = -1,
    int kindIndex = -1,
    bool isStackFrame = false,
  }) {
    _startItem(ScopesTag.originalScopeStart);
    int flags = 0;
    if (nameIndex >= 0) flags |= ScopeFlag.hasName;
    if (kindIndex >= 0) flags |= ScopeFlag.hasKind;
    if (isStackFrame) flags |= ScopeFlag.isStackFrame;
    encodeUnsignedVlq(_buffer, flags);
    _writePosition(startLine, startColumn);
    if (nameIndex >= 0) {
      encodeSignedVlq(_buffer, nameIndex - _lastNameIndex);
      _lastNameIndex = nameIndex;
    }
    if (kindIndex >= 0) {
      encodeSignedVlq(_buffer, kindIndex - _lastKindIndex);
      _lastKindIndex = kindIndex;
    }
  }

  /// Writes an `OriginalScopeEnd` item.
  void endScope({required int endLine, required int endColumn}) {
    _startItem(ScopesTag.originalScopeEnd);
    _writePosition(endLine, endColumn);
  }

  void _startItem(int tag) {
    if (!_firstItem) _buffer.write(',');
    _firstItem = false;
    encodeUnsignedVlq(_buffer, tag);
  }

  void _writePosition(int line, int column) {
    assert(line >= _lastLine);
    assert(column >= 0);
    assert(line > _lastLine || column >= _lastColumn);
    final lineDelta = line - _lastLine;
    final columnDelta = lineDelta == 0 ? column - _lastColumn : column;
    encodeUnsignedVlq(_buffer, lineDelta);
    encodeUnsignedVlq(_buffer, columnDelta);
    _lastLine = line;
    _lastColumn = column;
  }

  @override
  String toString() => _buffer.toString();
}
