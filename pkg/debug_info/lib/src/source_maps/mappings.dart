// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:typed_data' show Int32List, Uint8List;

import 'code_point.dart';
import 'indices.dart';
import 'utils.dart';
import 'vlq.dart';

/// A decoded Source Map v3 JSON object.
class SourceMapV3 {
  final String? file;
  final String? sourceRoot;
  final List<String?> sources;
  final List<String?> sourcesContent;
  final List<String> names;
  final List<int> ignoreList;
  final SourceMapMappings mappings;
  final List<String?> scopes;
  final List<String> ranges;

  /// Top-level JSON extension properties with keys starting with `x_`.
  final Map<String, Object?> extensions;

  SourceMapV3({
    this.file,
    this.sourceRoot,
    required this.sources,
    required this.sourcesContent,
    required this.names,
    required this.ignoreList,
    required this.mappings,
    this.scopes = const [],
    this.ranges = const [],
    this.extensions = const {},
  });

  /// Parses a Source Map v3 JSON string.
  factory SourceMapV3.parseJsonString(String string) {
    final object = jsonDecode(string);
    if (object is Map<String, Object?>) {
      return SourceMapV3.parseJson(object);
    }
    throw FormatException('Expected a JSON object, got ${object.runtimeType}');
  }

  /// Parses a decoded Source Map v3 JSON object.
  factory SourceMapV3.parseJson(Map<String, Object?> json) {
    final version = _requiredInteger(json, 'version');
    if (version != 3) {
      throw FormatException('Bad "version": $version');
    }
    final file = _optionalString(json, 'file');
    final sourceRoot = _optionalString(json, 'sourceRoot');
    final names = _optionalListOf<String>(json, 'names', 'string');
    final sources = _requiredListOf<String?>(json, 'sources', 'string or null');
    final sourcesContent = _optionalListOf<String?>(
      json,
      'sourcesContent',
      'string or null',
    );
    final ignoreList = _optionalListOf<int>(json, 'ignoreList', 'integer');
    final mappingsString = _requiredString(json, 'mappings');
    final scopes = _optionalListOf<String?>(json, 'scopes', 'string or null');
    final ranges = _optionalListOf<String>(json, 'ranges', 'string');

    Map<String, Object?>? extensions;
    for (final MapEntry(:key, :value) in json.entries) {
      if (key.startsWith('x_')) {
        (extensions ??= {})[key] = value;
      }
    }

    return SourceMapV3(
      file: file,
      sourceRoot: sourceRoot,
      sources: sources,
      sourcesContent: sourcesContent,
      names: names,
      ignoreList: ignoreList,
      mappings: MappingsDecoder.decode(
        mappingsString,
        sourceCount: sources.length,
        nameCount: names.length,
      ),
      scopes: scopes,
      ranges: ranges,
      extensions: extensions == null
          ? const {}
          : Map<String, Object?>.unmodifiable(extensions),
    );
  }

  static int _requiredInteger(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is int) return value;
    _requiredError(json, key, 'an integer');
  }

  static String _requiredString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is String) return value;
    _requiredError(json, key, 'a string');
  }

  static List<T> _requiredListOf<T>(
    Map<String, Object?> json,
    String key,
    String description,
  ) {
    final value = json[key];
    if (value is List) {
      return _validateListOf<T>(value, key, description);
    }
    _requiredError(json, key, 'a list');
  }

  static Never _requiredError(
    Map<String, Object?> json,
    String key,
    String description,
  ) {
    if (!json.containsKey(key)) {
      throw FormatException('"$key": missing');
    }
    throw FormatException(
      'Key is not $description: "$key": ${safeToString(json[key])}',
    );
  }

  static String? _optionalString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is String) return value;
    _optionalError(json, key, 'a string');
  }

  static List<T> _optionalListOf<T>(
    Map<String, Object?> json,
    String key,
    String description,
  ) {
    final value = json[key];
    if (value == null) return List.unmodifiable([]);
    if (value is List) {
      return _validateListOf<T>(value, key, description);
    }
    _optionalError(json, key, 'a list');
  }

  static Never _optionalError(
    Map<String, Object?> json,
    String key,
    String description,
  ) {
    throw FormatException(
      'Optional key is not $description: "$key": ${safeToString(json[key])}',
    );
  }

  static List<T> _validateListOf<T>(
    List<Object?> value,
    String key,
    String description,
  ) {
    final List<T> result = [];
    for (final element in value) {
      if (element is! T) {
        throw FormatException(
          'List element is not a $description: "$key": ${safeToString(element)}',
        );
      }
      result.add(element);
    }
    return List.unmodifiableOf(result);
  }
}

/// Decoded compact tabular storage for generated line and column mappings.
///
/// Mappings are numbered in generated order, by line and then by column.
class SourceMapMappings {
  // `_lineStarts[i]` and `_lineStarts[i + 1]` give the half-open index range
  // for the mappings on line `i`.
  final Int32List _lineStarts;

  final Int32List _columns;

  final _MappingData _data;

  SourceMapMappings._(int lineCount, int mappingCount)
    : _lineStarts = Int32List(lineCount + 1),
      _columns = Int32List(mappingCount),
      _data = _MappingData(mappingCount);

  int get length => _columns.length;

  bool get isEmpty => length == 0;

  /// The number of generated lines.
  int get lineCount => _lineStarts.length - 1;

  /// The first mapping on generated [line], which is also the mapping after
  /// the last mapping on the line before.
  int lineStart(int line) => _lineStarts[line];

  /// The generated line of [mapping].
  int generatedLine(MappingIndex mapping) {
    // The line before the first line that starts after `mapping`.
    final nextLine = binarySearchFirstWhere(
      0,
      lineCount,
      (line) => _lineStarts[line] > mapping.index,
    );
    return nextLine - 1;
  }

  int generatedColumn(MappingIndex mapping) => _columns[mapping.index];

  /// The index into `sources` of the source of [mapping], or
  /// [SourceIndex.none] if [mapping] has no source position.
  SourceIndex sourceIndex(MappingIndex mapping) =>
      SourceIndex(_data.sourceIndex(mapping.index));

  int sourceLine(MappingIndex mapping) => _data.sourceLine(mapping.index);

  int sourceColumn(MappingIndex mapping) => _data.sourceColumn(mapping.index);

  /// The index into `names` of the name of [mapping], or [NameIndex.none].
  NameIndex nameIndex(MappingIndex mapping) =>
      NameIndex(_data.nameIndex(mapping.index));

  /// The last mapping at or before [line] and [column] in generated order, or
  /// [MappingIndex.none] if there is none.
  ///
  /// Mappings are in generated order, so the mapping before the first mapping
  /// on [line] is the last mapping of the earlier lines. When multiple
  /// mappings share a generated position, the last one takes precedence.
  MappingIndex mappingAt(int line, int column) {
    if (line < 0) return MappingIndex.none;
    if (line >= lineCount) return MappingIndex(length - 1);
    final firstAfter = binarySearchFirstWhere(
      _lineStarts[line],
      _lineStarts[line + 1],
      (mapping) => _columns[mapping] > column,
    );
    return MappingIndex(firstAfter - 1);
  }
}

/// The mappings ordered by original position, for finding generated positions
/// by original position.
///
/// [_order] holds the mappings that have a source position, grouped by source
/// and in generated order until the first lookup in a source sorts its group by
/// original line and column. Mappings at the same original position stay in
/// generated order.
class MappingsReverseIndex {
  final SourceMapMappings _mappings;

  // Where the group of each source starts in `_order`, then where the last
  // group ends.
  final Int32List _groupStarts;

  final Int32List _order;

  final Uint8List _isSorted;

  MappingsReverseIndex._(this._mappings, this._groupStarts, this._order)
    : _isSorted = Uint8List(_groupStarts.length - 1);

  factory MappingsReverseIndex(SourceMapMappings mappings, int sourceCount) {
    // Count the mappings of each source, then place them.
    final groupStarts = Int32List(sourceCount + 1);
    for (int i = 0; i < mappings.length; i++) {
      final sourceIndex = mappings.sourceIndex(MappingIndex(i));
      if (sourceIndex.isValid) groupStarts[sourceIndex.index + 1]++;
    }
    for (int i = 0; i < sourceCount; i++) {
      groupStarts[i + 1] += groupStarts[i];
    }
    final next = Int32List.fromList(groupStarts);
    final order = Int32List(groupStarts[sourceCount]);
    for (int i = 0; i < mappings.length; i++) {
      final sourceIndex = mappings.sourceIndex(MappingIndex(i));
      if (sourceIndex.isValid) order[next[sourceIndex.index]++] = i;
    }
    return MappingsReverseIndex._(mappings, groupStarts, order);
  }

  /// The distinct generated positions of the mappings at [line] of the source
  /// at [sourceIndex], and at [column] if given, in generated order.
  List<GeneratedPosition> generatedPositions(
    SourceIndex sourceIndex,
    int line,
    int? column,
  ) {
    final mappings = _mappings;
    final index = sourceIndex.index;
    final start = _groupStarts[index];
    final end = _groupStarts[index + 1];
    if (_isSorted[index] == 0) {
      Int32List.sublistView(_order, start, end).sort((a, b) {
        final mappingA = MappingIndex(a);
        final mappingB = MappingIndex(b);
        final lineOrder =
            mappings.sourceLine(mappingA) - mappings.sourceLine(mappingB);
        if (lineOrder != 0) return lineOrder;
        final columnOrder =
            mappings.sourceColumn(mappingA) - mappings.sourceColumn(mappingB);
        if (columnOrder != 0) return columnOrder;
        return a - b;
      });
      _isSorted[index] = 1;
    }
    final first = binarySearchFirstWhere(start, end, (i) {
      final mapping = MappingIndex(_order[i]);
      final mappingLine = mappings.sourceLine(mapping);
      if (mappingLine != line) return mappingLine > line;
      return column == null || mappings.sourceColumn(mapping) >= column;
    });
    final matches = <int>[];
    for (int i = first; i < end; i++) {
      final mappingIndex = _order[i];
      final mapping = MappingIndex(mappingIndex);
      if (mappings.sourceLine(mapping) != line) break;
      if (column != null && mappings.sourceColumn(mapping) != column) break;
      matches.add(mappingIndex);
    }
    // Generated order, without repeating a position.
    matches.sort();
    final positions = <GeneratedPosition>[];
    for (final mappingIndex in matches) {
      final mapping = MappingIndex(mappingIndex);
      final position = GeneratedPosition(
        mappings.generatedLine(mapping),
        mappings.generatedColumn(mapping),
      );
      if (positions.isEmpty || positions.last != position) {
        positions.add(position);
      }
    }
    return positions;
  }
}

/// Decodes the `mappings` VLQ string of a source map into [SourceMapMappings].
class MappingsDecoder extends VlqScanner {
  final SourceMapMappings _mappings;
  final int _sourceCount;
  final int _nameCount;

  MappingsDecoder._(
    this._mappings,
    super.string,
    this._sourceCount,
    this._nameCount,
  );

  static SourceMapMappings decode(
    String string, {
    required int sourceCount,
    required int nameCount,
  }) {
    final (lineCount, mappingCount) = _analyze(string);
    return MappingsDecoder._(
      SourceMapMappings._(lineCount, mappingCount),
      string,
      sourceCount,
      nameCount,
    )._run();
  }

  SourceMapMappings _run() {
    final lineStarts = _mappings._lineStarts;
    final columns = _mappings._columns;
    final data = _mappings._data;
    final mappingCount = columns.length;

    int nextGeneratedLine = 0;
    int nextGeneratedColumn = 0;
    int nextSourceIndex = 0;
    int nextSourceLine = 0;
    int nextSourceColumn = 0;
    int nextNameIndex = 0;

    int mappingIndex = 0;

    void endLine() {
      // Only the generated column restarts on each line. The other fields are
      // relative to their previous occurrence across lines.
      nextGeneratedLine += 1;
      nextGeneratedColumn = 0;
      lineStarts[nextGeneratedLine] = mappingIndex;

      final start = lineStarts[nextGeneratedLine - 1];
      final end = lineStarts[nextGeneratedLine];
      // Ensure mappings are ordered by position. Most generators already emit
      // sorted mappings but that is not _required_.
      _sortByColumn(columns, data, start, end);
    }

    while (true) {
      while (current == Token.semicolon) {
        accept();
        endLine();
      }

      if (current == Token.end) break;

      // Mapping entries are 1, 4, or 5 VLQ values.
      final column = nextGeneratedColumn += expectVlqs();
      if (column < 0 || column > 0x7FFFFFFF) {
        throw FormatException('Generated column out of range: $column');
      }
      int sourceIndex = -1;
      int sourceLine = -1;
      int sourceColumn = -1;
      int nameIndex = -1;
      if (current.isVlq) {
        sourceIndex = nextSourceIndex += expectVlqs();
        if (sourceIndex < 0 || sourceIndex >= _sourceCount) {
          throw FormatException('Source index out of range: $sourceIndex');
        }
        sourceLine = nextSourceLine += expectVlqs();
        if (sourceLine < 0 || sourceLine > 0x7FFFFFFF) {
          throw FormatException('Original line out of range: $sourceLine');
        }
        sourceColumn = nextSourceColumn += expectVlqs();
        if (sourceColumn < 0 || sourceColumn > 0x7FFFFFFF) {
          throw FormatException('Original column out of range: $sourceColumn');
        }
        if (current.isVlq) {
          nameIndex = nextNameIndex += expectVlqs();
          if (nameIndex < 0 || nameIndex >= _nameCount) {
            throw FormatException('Name index out of range: $nameIndex');
          }
        }
      }

      columns[mappingIndex] = column;
      data.set(
        mappingIndex,
        sourceIndex: sourceIndex,
        sourceLine: sourceLine,
        sourceColumn: sourceColumn,
        nameIndex: nameIndex,
      );
      mappingIndex++;

      if (current == Token.comma) {
        accept();
      } else if (current != Token.semicolon && current != Token.end) {
        unexpected();
      }
    }
    endLine();
    assert(mappingIndex == mappingCount, '$mappingIndex : $mappingCount');

    return _mappings;
  }

  static (int, int) _analyze(String string) {
    // We can scan the string and determine how many lines and mappings there
    // are. Each mapping is terminated by `','`, `';'`, or end of string. Lines
    // are separated by `';'`, so N semicolons make N + 1 lines. The last line
    // is empty when the string ends with `';'`.

    int lines = 1;
    int mappings = 0;
    int pendingMapping = 0;
    for (int i = 0; i < string.length; i++) {
      final char = string.codeUnitAt(i);
      if (char == CodePoint.comma) {
        mappings += pendingMapping;
        pendingMapping = 0;
      } else if (char == CodePoint.semicolon) {
        mappings += pendingMapping;
        pendingMapping = 0;
        lines += 1;
      } else {
        // Anything else is part of a mapping.
        pendingMapping = 1;
      }
    }
    return (lines, mappings + pendingMapping);
  }

  static void _sortByColumn(
    Int32List columns,
    _MappingData data,
    int start,
    int end,
  ) {
    final length = end - start;
    if (length <= 1) return;

    // Lines are usually already sorted, and checking is much cheaper than
    // sorting.
    if (_isSortedByColumn(columns, start, end)) return;

    int compare(int indexA, int indexB) {
      final columnA = columns[indexA + start];
      final columnB = columns[indexB + start];
      if (columnA != columnB) return columnA - columnB;
      // Mappings at the same column keep their input order.
      return indexA - indexB;
    }

    final indexes = List.generate(length, (i) => i);
    // Breaking column ties with indexA - indexB keeps the sort stable.
    indexes.sort(compare);

    final oldColumns = columns.sublist(start, end);
    final oldData = data.sublist(start, end);

    for (int i = 0; i < length; i++) {
      final index = indexes[i];
      if (index != i) {
        columns[start + i] = oldColumns[index];
        data.copyFrom(start + i, oldData, index);
      }
    }
  }

  static bool _isSortedByColumn(Int32List columns, int start, int end) {
    int previous = columns[start];
    for (int i = start + 1; i < end; i++) {
      final column = columns[i];
      if (previous > column) return false;
      previous = column;
    }
    return true;
  }
}

/// Packed storage for the source index, source line, source column, and name
/// index of each mapping.
extension type _MappingData._(Int32List _values) {
  static const int _sourceIndex = 0;
  static const int _sourceLine = 1;
  static const int _sourceColumn = 2;
  static const int _nameIndex = 3;
  static const int _stride = 4;

  _MappingData(int length) : _values = Int32List(length * _stride);

  int sourceIndex(int mapping) => _values[mapping * _stride + _sourceIndex];

  int sourceLine(int mapping) => _values[mapping * _stride + _sourceLine];

  int sourceColumn(int mapping) => _values[mapping * _stride + _sourceColumn];

  int nameIndex(int mapping) => _values[mapping * _stride + _nameIndex];

  void set(
    int mapping, {
    required int sourceIndex,
    required int sourceLine,
    required int sourceColumn,
    required int nameIndex,
  }) {
    final base = mapping * _stride;
    _values[base + _sourceIndex] = sourceIndex;
    _values[base + _sourceLine] = sourceLine;
    _values[base + _sourceColumn] = sourceColumn;
    _values[base + _nameIndex] = nameIndex;
  }

  _MappingData sublist(int start, int end) =>
      _MappingData._(_values.sublist(start * _stride, end * _stride));

  void copyFrom(int toMapping, _MappingData source, int fromMapping) {
    final to = toMapping * _stride;
    _values.setRange(to, to + _stride, source._values, fromMapping * _stride);
  }
}
