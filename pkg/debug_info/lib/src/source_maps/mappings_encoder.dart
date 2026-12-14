// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'vlq.dart';

/// Encodes generated positions and optional original locations into a Source
/// Map v3 `mappings` VLQ string.
class MappingsEncoder {
  final StringBuffer _buffer = StringBuffer();

  int _lastGeneratedColumn = 0;
  int _lastSourceIndex = 0;
  int _lastSourceLine = 0;
  int _lastSourceColumn = 0;
  int _lastNameIndex = 0;
  bool _firstSegmentOnLine = true;

  /// Advances to the next generated line.
  void newLine() {
    _buffer.write(';');
    _lastGeneratedColumn = 0;
    _firstSegmentOnLine = true;
  }

  /// Writes a 1-field unmapped segment at [generatedColumn].
  void addUnmapped(int generatedColumn) {
    _startSegment(generatedColumn);
  }

  /// Writes a 4-field or 5-field mapped segment at [generatedColumn].
  ///
  /// Pass [nameIndex] < 0 to omit the name field.
  void addMapping(
    int generatedColumn,
    int sourceIndex,
    int sourceLine,
    int sourceColumn, [
    int nameIndex = -1,
  ]) {
    _startSegment(generatedColumn);
    encodeSignedVlq(_buffer, sourceIndex - _lastSourceIndex);
    _lastSourceIndex = sourceIndex;
    encodeSignedVlq(_buffer, sourceLine - _lastSourceLine);
    _lastSourceLine = sourceLine;
    encodeSignedVlq(_buffer, sourceColumn - _lastSourceColumn);
    _lastSourceColumn = sourceColumn;
    if (nameIndex >= 0) {
      encodeSignedVlq(_buffer, nameIndex - _lastNameIndex);
      _lastNameIndex = nameIndex;
    }
  }

  void _startSegment(int generatedColumn) {
    if (!_firstSegmentOnLine) {
      _buffer.write(',');
    }
    _firstSegmentOnLine = false;
    encodeSignedVlq(_buffer, generatedColumn - _lastGeneratedColumn);
    _lastGeneratedColumn = generatedColumn;
  }

  @override
  String toString() => _buffer.toString();
}
