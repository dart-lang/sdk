// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'indices.dart';
import 'mappings.dart';
import 'ranges.dart';
import 'scopes.dart';
import 'utils.dart';

export 'utils.dart' show GeneratedPosition;

/// A decoded Source Map v3 supporting forward and reverse position lookups.
class SourceMap {
  final String? generatedFileName;
  final String? sourceRoot;
  final List<String> names;
  final List<Source> sources;

  /// Top-level JSON extension properties with keys starting with `x_`.
  final Map<String, Object?> extensions;

  final SourceMapMappings _decodedMappings;
  final List<String?> _encodedScopes;
  final List<DecodedScopes?> _decodedScopes;
  Map<SourceIndex, Object>? _scopeErrors;
  final List<RangeSegment> _rangeSegments;
  List<RangeSegment>? _segmentsWithRanges;
  RangeSegment? _firstInvalidRangeSegment;
  Object? _rangeSegmentsOrderError;

  late final MappingsReverseIndex _reverseIndex = MappingsReverseIndex(
    _decodedMappings,
    sources.length,
  );

  late final Map<Source, SourceIndex> _sourceIndices = () {
    final indices = Map<Source, SourceIndex>.identity();
    for (int i = 0; i < sources.length; i++) {
      indices[sources[i]] = SourceIndex(i);
    }
    return indices;
  }();

  /// Creates a [SourceMap] from [map].
  ///
  /// Scopes and range segments decode on first use, deferring format errors.
  /// Pass `eager: true` to decode them upfront.
  SourceMap(SourceMapV3 map, {String? baseUrl, bool eager = false})
    : generatedFileName = map.file,
      sourceRoot = map.sourceRoot,
      names = map.names,
      sources = _buildSources(map, baseUrl),
      extensions = map.extensions,
      _decodedMappings = map.mappings,
      _encodedScopes = List<String?>.generate(
        map.sources.length,
        (i) => i < map.scopes.length ? map.scopes[i] : null,
        growable: false,
      ),
      _decodedScopes = List<DecodedScopes?>.filled(map.sources.length, null),
      _rangeSegments = [
        for (final string in map.ranges)
          RangeSegment(string, map.names, sourceCount: map.sources.length),
      ] {
    if (eager) {
      for (int i = 0; i < sources.length; i++) {
        _decodeScopesFor(SourceIndex(i));
      }
      GeneratedRange? previousLastRoot;
      for (final segment in _rangeSegments) {
        final roots = segment.roots;
        if (roots.isEmpty) continue;
        if (previousLastRoot != null) {
          _checkSegmentRangeOrder(previousLastRoot, roots.first);
        }
        for (final root in roots) {
          _validateRange(root);
        }
        previousLastRoot = roots.last;
      }
    }
  }

  /// Parses a Source Map v3 JSON string, resolving relative source paths
  /// against [baseUrl] when provided.
  ///
  /// Scopes and range segments decode on first use, deferring format errors.
  /// Pass `eager: true` to decode them upfront.
  factory SourceMap.parseJsonString(
    String string, {
    String? baseUrl,
    bool eager = false,
  }) => SourceMap(
    SourceMapV3.parseJsonString(string),
    baseUrl: baseUrl,
    eager: eager,
  );

  /// Parses a decoded Source Map v3 JSON object, resolving relative source
  /// paths against [baseUrl] when provided.
  ///
  /// Scopes and range segments decode on first use, deferring format errors.
  /// Pass `eager: true` to decode them upfront.
  factory SourceMap.parseJson(
    Map<String, Object?> json, {
    String? baseUrl,
    bool eager = false,
  }) => SourceMap(SourceMapV3.parseJson(json), baseUrl: baseUrl, eager: eager);

  /// Returns lookup information for generated 0-based [generatedLine] and
  /// [generatedColumn].
  ///
  /// The source position comes from the last mapping at or before
  /// [generatedLine] and [generatedColumn] in generated order, so a position
  /// before the first mapping on its line gets the last mapping of an earlier
  /// line. When several mappings share a generated position, the last one in
  /// decoded order takes precedence. Generated ranges are looked up directly
  /// at [generatedLine] and [generatedColumn], independently of mappings.
  LookupResult lookupPosition(int generatedLine, int generatedColumn) =>
      LookupResult._(
        this,
        generatedLine,
        generatedColumn,
        _decodedMappings.mappingAt(generatedLine, generatedColumn),
      );

  /// Returns lookup information for generated 0-based [byteOffset] on line 0,
  /// as [lookupPosition] does.
  LookupResult lookupOffset(int byteOffset) => lookupPosition(0, byteOffset);

  /// The distinct generated positions of the mappings to 0-based [sourceLine]
  /// of [source], or to 0-based [sourceColumn] of that line if given, in
  /// generated order.
  ///
  /// For a Wasm module, the positions are on line 0 and the columns are byte
  /// offsets.
  List<GeneratedPosition> generatedPositionsFor(
    Source source,
    int sourceLine, [
    int? sourceColumn,
  ]) {
    final index = _sourceIndices[source];
    if (index == null) {
      throw ArgumentError.value(
        source,
        'source',
        'Not a source of this source map',
      );
    }
    return _reverseIndex.generatedPositions(index, sourceLine, sourceColumn);
  }

  /// Serializes the decoded source map into a JSON-compatible map for tests
  /// and tools.
  Map<String, Object?> toDebugJson() {
    return {
      'file': generatedFileName,
      'mappings': _mappingsToDebugJson(),
      'sources': [
        for (int i = 0; i < sources.length; i++)
          {
            'url': sources[i].rawUrl,
            'content': sources[i].content,
            'ignored': sources[i].ignored,
            'rootScopes': [
              for (final root in _scopesFor(SourceIndex(i)).roots)
                _scopeToDebugJson(root),
            ],
          },
      ],
      'ranges': _rangesToDebugJson(),
    };
  }

  OriginalPosition? _positionOf(MappingIndex mapping) {
    final mappings = _decodedMappings;
    final sourceIndex = mappings.sourceIndex(mapping);
    if (sourceIndex.isNone) return null;
    return OriginalPosition(
      sources[sourceIndex.index],
      mappings.sourceLine(mapping),
      mappings.sourceColumn(mapping),
      _nameOrNull(mappings.nameIndex(mapping)),
    );
  }

  List<String> _framesOf(MappingIndex mapping, GeneratedRange? range) {
    // The original location of the innermost frame, and then of its callers.
    var locationSourceIndex = mapping.isNone
        ? SourceIndex.none
        : _decodedMappings.sourceIndex(mapping);
    var location = locationSourceIndex.isNone ? null : _positionOf(mapping);
    var hasInlined = false;
    final frames = <String>[];
    for (; range != null; range = range.parent) {
      final callSite = _callSiteOf(range);
      final name = _frameNameOf(range);
      if (name != null) {
        // Hidden frames are omitted, but an inlined original function still
        // advances to its call site.
        if (!range.isHidden) {
          frames.add(_describeFrame(name, location, inlined: callSite != null));
        }
        // A range without a call site is the enclosing generated function,
        // not an inlined original function.
        if (callSite == null) return frames;
        hasInlined = true;
        locationSourceIndex = callSite.sourceIndex;
        location = callSite.position;
        continue;
      }
      if (callSite == null) {
        // A hidden generated function is omitted even when its defining
        // original scope is absent or not a stack frame. An original
        // generated function stops the walk at the generated function
        // boundary.
        if (range.stackFrameType == .hidden) return frames;
        if (range.stackFrameType == .original) break;
      }
    }
    // No generated function range matched, or an inlined original function had
    // no enclosing generated function range.
    if (!hasInlined && location == null) return frames;
    final name = _enclosingFunctionName(location, locationSourceIndex);
    frames.add(_describeFrame(name, location, inlined: false));
    return frames;
  }

  // Non-empty segments in generated order; reading start avoids full decoding.
  // Stops at the first segment whose start fails to parse so lookups in
  // earlier valid segments still succeed.
  List<RangeSegment> _ensureSegmentStarts() {
    final orderError = _rangeSegmentsOrderError;
    if (orderError != null) throw orderError;
    final existing = _segmentsWithRanges;
    if (existing != null) return existing;

    final nonEmpty = <RangeSegment>[];
    GeneratedPosition? previousStart;
    for (final segment in _rangeSegments) {
      final GeneratedPosition? start;
      try {
        start = segment.start;
      } catch (_) {
        _firstInvalidRangeSegment = segment;
        break;
      }
      if (start == null) continue;
      if (previousStart != null &&
          isBefore(
            start.line,
            start.column,
            previousStart.line,
            previousStart.column,
          )) {
        _throwSegmentOrderError('Out-of-order range segment at $start');
      }
      previousStart = start;
      nonEmpty.add(segment);
    }
    return _segmentsWithRanges = nonEmpty;
  }

  // The innermost range that contains generated `line` and `column`, or `null`
  // if there is none.
  //
  // Segments are in generated order, so only the last segment that starts at
  // or before the position can contain it, and only that one is decoded.
  GeneratedRange? _rangeAt(int line, int column) {
    final segments = _ensureSegmentStarts();
    final firstAfter = binarySearchFirstWhere(0, segments.length, (i) {
      final start = segments[i].start!;
      return isBefore(line, column, start.line, start.column);
    });
    if (firstAfter == 0) {
      if (segments.isEmpty && _firstInvalidRangeSegment != null) {
        _firstInvalidRangeSegment!.ensureFullyDecoded();
      }
      return null;
    }
    final index = firstAfter - 1;
    final segment = segments[index];
    final roots = segment.roots;
    final lastRoot = roots.last;
    if (index > 0 && segments[index - 1].start == segment.start) {
      _checkSegmentRangeOrder(segments[index - 1].roots.last, roots.first);
    }
    if (index + 1 < segments.length) {
      final nextStart = segments[index + 1].start!;
      if (isBefore(
        nextStart.line,
        nextStart.column,
        lastRoot.endLine,
        lastRoot.endColumn,
      )) {
        _throwSegmentOrderError('Overlapping range segments at $nextStart');
      }
    } else if (_firstInvalidRangeSegment != null &&
        !isBefore(line, column, lastRoot.endLine, lastRoot.endColumn)) {
      _firstInvalidRangeSegment!.ensureFullyDecoded();
    }
    return segment.innermostAt(line, column);
  }

  void _checkSegmentRangeOrder(
    GeneratedRange previousLast,
    GeneratedRange nextFirst,
  ) {
    if (isBefore(
      nextFirst.startLine,
      nextFirst.startColumn,
      previousLast.endLine,
      previousLast.endColumn,
    )) {
      _throwSegmentOrderError(
        'Out-of-order or overlapping range segment at '
        '${nextFirst.startLine}:${nextFirst.startColumn}',
      );
    }
  }

  Never _throwSegmentOrderError(String message) {
    final error = FormatException(message);
    _rangeSegmentsOrderError = error;
    throw error;
  }

  void _validateRange(GeneratedRange range) {
    if (range.hasDefinition) {
      _scopeAt(range.definitionSourceIndex, range.definitionScopeIndex);
    }
    _callSiteOf(range);
    for (final child in range.children) {
      _validateRange(child);
    }
  }

  OriginalScope _scopeAt(SourceIndex sourceIndex, ScopeIndex scopeIndex) {
    final scopes = _scopesFor(sourceIndex);
    if (scopeIndex.isNone || scopeIndex.index >= scopes.length) {
      throw FormatException(
        'Scope index ${scopeIndex.index} out of range for source '
        '${sourceIndex.index} with ${scopes.length} scopes',
      );
    }
    return scopes[scopeIndex];
  }

  String? _frameNameOf(GeneratedRange range) {
    if (!range.hasDefinition) return null;
    final scope = _scopeAt(
      range.definitionSourceIndex,
      range.definitionScopeIndex,
    );
    if (!scope.isStackFrame) return null;
    return scope.name ?? '<unknown>';
  }

  // Resolves `range`'s call site and source index, or `null` if absent.
  //
  // Without a source index, the position is relative to the defining original
  // function scope of the innermost enclosing range.
  _ResolvedCallSite? _callSiteOf(GeneratedRange range) {
    final raw = range.callSite;
    if (raw == null) return null;
    if (raw.sourceIndex.isValid) {
      assert(raw.line != -1 && raw.column != -1);
      return _ResolvedCallSite(
        raw.sourceIndex,
        OriginalPosition(sources[raw.sourceIndex.index], raw.line, raw.column),
      );
    }
    for (var parent = range.parent; parent != null; parent = parent.parent) {
      if (!parent.hasDefinition) continue;
      final sourceIndex = parent.definitionSourceIndex;
      final scope = _scopeAt(sourceIndex, parent.definitionScopeIndex);
      if (!scope.isStackFrame) continue;

      // One-VLQ call sites offset column from scope start; two-VLQ call sites
      // use an absolute column.
      final int line;
      final int column;
      if (raw.line == -1) {
        line = scope.startLine;
        column = scope.startColumn + raw.column;
      } else {
        line = scope.startLine + raw.line;
        column = raw.column;
      }
      if (line > RangesDecoder.maxPosition ||
          column > RangesDecoder.maxPosition) {
        throw FormatException('Call site position out of range: $line:$column');
      }
      return _ResolvedCallSite(
        sourceIndex,
        OriginalPosition(sources[sourceIndex.index], line, column),
      );
    }
    throw FormatException(
      'Relative call site has no enclosing stack-frame range',
    );
  }

  // Frame name from the innermost enclosing original function scope, falling
  // back to the mapping name only when no original function scope contains the
  // location. Call-site positions have a null name, so a leaf mapping name
  // does not leak onto an outer caller.
  String _enclosingFunctionName(
    OriginalPosition? location,
    SourceIndex sourceIndex,
  ) {
    if (location != null && sourceIndex.isValid) {
      final scope = _scopesFor(sourceIndex).innermostAt(
        location.line,
        location.column,
        (scope) => scope.isStackFrame,
      );
      if (scope != null) return scope.name ?? '<unknown>';
    }
    return location?.name ?? '<unknown>';
  }

  DecodedScopes _scopesFor(SourceIndex sourceIndex) {
    final existing = _decodedScopes[sourceIndex.index];
    if (existing != null) return existing;
    return _decodeScopesFor(sourceIndex);
  }

  DecodedScopes _decodeScopesFor(SourceIndex sourceIndex) {
    final error = _scopeErrors?[sourceIndex];
    if (error != null) throw error;
    final index = sourceIndex.index;
    final encoded = _encodedScopes[index];
    _encodedScopes[index] = null;
    if (encoded == null) {
      return _decodedScopes[index] = DecodedScopes.empty;
    }
    try {
      return _decodedScopes[index] = ScopesDecoder.decode(encoded, names);
    } catch (e) {
      (_scopeErrors ??= {})[sourceIndex] = e;
      rethrow;
    }
  }

  String? _nameOrNull(NameIndex nameIndex) {
    if (nameIndex.isNone) return null;
    return names[nameIndex.index];
  }

  List<Map<String, Object?>> _mappingsToDebugJson() {
    final mappings = _decodedMappings;
    if (mappings.isEmpty) return [];
    return [
      for (int line = 0; line < mappings.lineCount; line++)
        for (
          int i = mappings.lineStart(line);
          i < mappings.lineStart(line + 1);
          i++
        )
          _mappingToDebugJson(mappings, line, MappingIndex(i)),
    ];
  }

  Map<String, Object?> _mappingToDebugJson(
    SourceMapMappings mappings,
    int line,
    MappingIndex mapping,
  ) {
    final sourceIndex = mappings.sourceIndex(mapping);
    return {
      'generated': {'line': line, 'column': mappings.generatedColumn(mapping)},
      'original': sourceIndex.isNone
          ? null
          : {
              'source': sourceIndex.index,
              'line': mappings.sourceLine(mapping),
              'column': mappings.sourceColumn(mapping),
            },
      'name': _nameOrNull(mappings.nameIndex(mapping)),
    };
  }

  List<Map<String, Object?>> _rangesToDebugJson() {
    final orderError = _rangeSegmentsOrderError;
    if (orderError != null) throw orderError;
    final result = <Map<String, Object?>>[];
    GeneratedRange? previousLastRoot;
    for (final segment in _rangeSegments) {
      final roots = segment.roots;
      if (roots.isEmpty) continue;
      if (previousLastRoot != null) {
        _checkSegmentRangeOrder(previousLastRoot, roots.first);
      }
      for (final root in roots) {
        result.add(_rangeToDebugJson(root));
      }
      previousLastRoot = roots.last;
    }
    return result;
  }

  Map<String, Object?> _scopeToDebugJson(OriginalScope scope) {
    return {
      'start': {'line': scope.startLine, 'column': scope.startColumn},
      'end': {'line': scope.endLine, 'column': scope.endColumn},
      'name': scope.name,
      'kind': scope.kind,
      'isStackFrame': scope.isStackFrame,
      'variables': scope.variables,
      'children': [
        for (final child in scope.children) _scopeToDebugJson(child),
      ],
    };
  }

  Map<String, Object?> _rangeToDebugJson(GeneratedRange range) {
    if (range.hasDefinition) {
      _scopeAt(range.definitionSourceIndex, range.definitionScopeIndex);
    }
    return {
      'start': {'line': range.startLine, 'column': range.startColumn},
      'end': {'line': range.endLine, 'column': range.endColumn},
      'definition': !range.hasDefinition
          ? null
          : {
              'source': range.definitionSourceIndex.index,
              'scope': range.definitionScopeIndex.index,
            },
      'stackFrameType': range.stackFrameType.name,
      'callSite': _callSiteToDebugJson(range),
      'bindings': _bindingsToDebugJson(range.bindings),
      'children': [
        for (final child in range.children) _rangeToDebugJson(child),
      ],
    };
  }

  Map<String, Object?>? _callSiteToDebugJson(GeneratedRange range) {
    final callSite = _callSiteOf(range);
    if (callSite == null) return null;
    final position = callSite.position;
    return {
      'sourceIndex': callSite.sourceIndex.index,
      'line': position.line,
      'column': position.column,
    };
  }

  List<List<Map<String, Object?>>> _bindingsToDebugJson(
    List<List<BindingRecord>> list,
  ) {
    if (list.isEmpty) return [];
    return [
      for (final bindings in list)
        [
          for (final binding in bindings)
            {
              'binding': binding.binding,
              'from': {'line': binding.fromLine, 'column': binding.fromColumn},
            },
        ],
    ];
  }

  static List<Source> _buildSources(SourceMapV3 map, String? baseUrl) {
    final ignored = map.ignoreList.toSet();
    final root = map.sourceRoot ?? '';
    final hasBaseUrl = baseUrl != null && baseUrl.isNotEmpty;
    final baseUri = hasBaseUrl ? Uri.tryParse(baseUrl) : null;
    final sourcesField = map.sources;
    final sourcesContentField = map.sourcesContent;
    return List<Source>.unmodifiable(
      Iterable.generate(sourcesField.length, (i) {
        final rawUrl = sourcesField[i];
        final content = i < sourcesContentField.length
            ? sourcesContentField[i]
            : null;
        return Source(
          uri: _resolveSourceUri(rawUrl, root, baseUri, hasBaseUrl),
          rawUrl: rawUrl,
          content: content,
          ignored: ignored.contains(i),
        );
      }),
    );
  }

  static Uri? _resolveSourceUri(
    String? rawUrl,
    String root,
    Uri? baseUri,
    bool hasBaseUrl,
  ) {
    if (rawUrl == null) return null;
    final path = root.isEmpty || root.endsWith('/')
        ? '$root$rawUrl'
        : '$root/$rawUrl';
    final parsed = Uri.tryParse(path);
    if (parsed == null) return null;
    if (!hasBaseUrl || parsed.hasScheme) return parsed;
    return baseUri?.resolveUri(parsed);
  }
}

/// Result of a forward lookup in a [SourceMap].
final class LookupResult {
  final SourceMap _sourceMap;
  final int _generatedLine;
  final int _generatedColumn;
  final MappingIndex _mapping;

  LookupResult._(
    this._sourceMap,
    this._generatedLine,
    this._generatedColumn,
    this._mapping,
  );

  /// The original source position, or `null` if there is no position
  /// information.
  OriginalPosition? get position =>
      _mapping.isNone ? null : _sourceMap._positionOf(_mapping);

  /// Descriptions of the original stack frames, innermost first: one for each
  /// inlined original function with an inlined marker after its name, and then
  /// one for the generated function that the code is in.
  ///
  /// Each description is a function name and an original location, as
  /// `uri:line:column` with a 1-based line and column. This is a provisional
  /// format for tests and tools.
  List<String> get frames => _sourceMap._framesOf(
    _mapping,
    _sourceMap._rangeAt(_generatedLine, _generatedColumn),
  );
}

final class const _ResolvedCallSite(
  final SourceIndex sourceIndex,
  final OriginalPosition position,
);

/// A 0-based position in an original [Source].
final class OriginalPosition {
  final Source source;

  /// The 0-based line.
  final int line;

  /// The 0-based column.
  final int column;

  /// The original name associated with this position, if any.
  final String? name;

  const OriginalPosition(this.source, this.line, this.column, [this.name]);

  @override
  String toString() {
    final label = source.uri ?? '<unknown>';
    return '$label:$line:$column${name == null ? '' : ' $name'}';
  }
}

/// An original source file referenced by a [SourceMap].
final class Source {
  /// The resolved URI of the source file, or `null` if absent or invalid.
  final Uri? uri;

  /// The raw entry from the JSON `sources` list, or `null`.
  final String? rawUrl;

  /// The embedded content of the source file, or `null` if not provided.
  final String? content;

  /// Whether this source file is listed in `ignoreList`.
  final bool ignored;

  const Source({this.uri, this.rawUrl, this.content, this.ignored = false});

  @override
  String toString() {
    final label = uri ?? rawUrl ?? '<unknown>';
    return ignored ? 'Source($label, ignored)' : 'Source($label)';
  }
}

/// Formats a stack frame description with [name], an inlined marker when
/// [inlined] is `true`, and [location] as `uri:line:column` with 1-based
/// line and column.
String _describeFrame(
  String name,
  OriginalPosition? location, {
  required bool inlined,
}) {
  final buffer = StringBuffer(name);
  if (inlined) buffer.write(' (inlined)');
  if (location == null) {
    buffer.write(' <unknown location>');
  } else {
    final uri = location.source.uri ?? '<unknown source>';
    buffer.write(' $uri:${location.line + 1}:${location.column + 1}');
  }
  return buffer.toString();
}
