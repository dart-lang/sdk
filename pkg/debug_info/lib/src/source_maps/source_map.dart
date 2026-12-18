// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'indices.dart';
import 'mappings.dart';
import 'scopes.dart';

/// A 0-based position in generated output.
typedef GeneratedPosition = (int line, int column);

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
  /// Scopes decode on first use, deferring format errors. Pass `eager: true`
  /// to decode them upfront.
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
      _decodedScopes = List<DecodedScopes?>.filled(map.sources.length, null) {
    if (eager) {
      for (int i = 0; i < sources.length; i++) {
        _decodeScopesFor(SourceIndex(i));
      }
    }
  }

  /// Parses a Source Map v3 JSON string, resolving relative source paths
  /// against [baseUrl] when provided.
  ///
  /// Scopes decode on first use, deferring format errors. Pass `eager: true`
  /// to decode them upfront.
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
  /// Scopes decode on first use, deferring format errors. Pass `eager: true`
  /// to decode them upfront.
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
  /// decoded order takes precedence.
  LookupResult lookupPosition(int generatedLine, int generatedColumn) =>
      LookupResult._(
        this,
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
      'ranges': const <Object?>[],
    };
  }

  OriginalPosition? _positionOf(int mapping) {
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

  List<String> _framesOf(int mapping) {
    final sourceIndex = _decodedMappings.sourceIndex(mapping);
    if (sourceIndex.isNone) return const [];
    final location = _positionOf(mapping)!;
    final name = _enclosingFunctionName(location, sourceIndex);
    return [_describeFrame(name, location, inlined: false)];
  }

  // Frame name from the innermost enclosing stack-frame scope, falling back to
  // the mapping name only when no stack-frame scope contains the location.
  String _enclosingFunctionName(
    OriginalPosition location,
    SourceIndex sourceIndex,
  ) {
    final scope = _scopesFor(sourceIndex).innermostAt(
      location.line,
      location.column,
      (scope) => scope.isStackFrame,
    );
    return (scope != null ? scope.name : location.name) ?? '<unknown>';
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

  String? _nameOrNull(int nameIndex) {
    if (nameIndex < 0) return null;
    return names[nameIndex];
  }

  List<Map<String, Object?>> _mappingsToDebugJson() {
    final mappings = _decodedMappings;
    if (mappings.isEmpty) return [];
    return [
      for (int line = 0; line < mappings.lineCount; line++)
        for (
          int mapping = mappings.lineStart(line);
          mapping < mappings.lineStart(line + 1);
          mapping++
        )
          {
            'generated': {
              'line': line,
              'column': mappings.generatedColumn(mapping),
            },
            'original': mappings.sourceIndex(mapping).isNone
                ? null
                : {
                    'source': mappings.sourceIndex(mapping).index,
                    'line': mappings.sourceLine(mapping),
                    'column': mappings.sourceColumn(mapping),
                  },
            'name': _nameOrNull(mappings.nameIndex(mapping)),
          },
    ];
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
  final int _mapping;

  LookupResult._(this._sourceMap, this._mapping);

  /// The original source position, or `null` if there is no position
  /// information.
  OriginalPosition? get position =>
      _mapping < 0 ? null : _sourceMap._positionOf(_mapping);

  /// Descriptions of the original stack frames, innermost first.
  ///
  /// Each description is a function name and an original location, as
  /// `uri:line:column` with a 1-based line and column. This is a provisional
  /// format for tests and tools.
  List<String> get frames =>
      _mapping < 0 ? const [] : _sourceMap._framesOf(_mapping);
}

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
