// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../module_analysis.dart';
import '../program.dart';
import 'mappings_encoder.dart';
import 'ranges_encoder.dart';
import 'scopes_encoder.dart';

/// Renders [functions] of [program] as a Source Map v3 JSON object.
///
/// Without [includeScopes], the map contains only mappings and omits the
/// `scopes` and `ranges` fields of the ECMA-426 scopes extension.
Map<String, Object?> buildSourceMapJson(
  DebugInfoProgram program,
  List<AssociatedFunction> functions, {
  required bool includeScopes,
}) {
  final used = collectUsedSourcesAndScopes(
    program,
    functions,
    includeScopes: includeScopes,
  );
  final usedSources = used.usedSources;
  final sourceIndices = {
    for (final (index, source) in usedSources.indexed) source: index,
  };
  final scopeIndices = used.hasScopes
      ? _assignScopeIndices(used.scopeTree, usedSources)
      : null;

  final names = NameTable();
  final mappings = _SourceMapMappingsWalker(program, sourceIndices, names);
  final ranges = scopeIndices != null
      ? _SourceMapRangesWalker(program, sourceIndices, scopeIndices)
      : null;

  int lastFileOffset = -1;
  for (final function in functions) {
    mappings.startFunction(function);
    ranges?.startFunction(function);
    walkFunctionHandles(function, (offset, info) {
      assert(offset > lastFileOffset);
      lastFileOffset = offset;
      mappings.visitAt(offset, info);
      ranges?.visitAt(offset, info);
    });
  }
  ranges?.finish();

  // Intern scope names and kinds in discovery order before encoding per-source
  // scope trees in textual pre-order, preserving discovery order in `names`.
  for (final scope in used.usedScopes) {
    final name = scope.name;
    if (name != null) names.intern(name);
    if (scope.kind != null) names.intern(scope.kind!);
  }

  final hasSourcesContent = usedSources.any((s) => s.content != null);
  final ignoreList = <int>[
    for (int i = 0; i < usedSources.length; i++)
      if (usedSources[i].ignored) i,
  ];

  return <String, Object?>{
    'version': 3,
    'sources': <String?>[
      for (final source in usedSources) source.fileUri?.toString(),
    ],
    if (hasSourcesContent)
      'sourcesContent': <String?>[
        for (final source in usedSources) source.content,
      ],
    'names': names.names,
    'mappings': mappings.encoder.toString(),
    if (ignoreList.isNotEmpty) 'ignoreList': ignoreList,
    if (ranges != null) ...{
      'scopes': <String?>[
        for (final source in usedSources)
          _encodeScopes(used.scopeTree, source, names),
      ],
      'ranges': <String>[
        if (ranges.encoder.isNotEmpty) ranges.encoder.toString(),
      ],
    },
  };
}

/// Numbers each used scope of each source in textual pre-order, matching the
/// order emitted by [_encodeScopes] and expected by generated range
/// definitions.
Map<ScopeRecord, int> _assignScopeIndices(
  ScopeTree scopeTree,
  List<OriginalSource> sources,
) {
  final indices = Map<ScopeRecord, int>.identity();
  for (final source in sources) {
    final roots = scopeTree.roots[source];
    if (roots == null) continue;
    int nextIndex = 0;

    void visit(ScopeRecord scope) {
      indices[scope] = nextIndex++;
      final children = scopeTree.children[scope];
      if (children != null) {
        for (final child in children) {
          visit(child);
        }
      }
    }

    for (final root in roots) {
      visit(root);
    }
  }
  return indices;
}

/// Encodes the used scope tree of [source] as its entry in the `scopes` field,
/// or returns `null` if [source] has no used scopes.
String? _encodeScopes(
  ScopeTree scopeTree,
  OriginalSource source,
  NameTable names,
) {
  final rootScopes = scopeTree.roots[source];
  if (rootScopes == null) return null;
  final encoder = ScopesEncoder();

  void writeScope(ScopeRecord scope) {
    final name = scope.name;
    encoder.startScope(
      startLine: scope.startLine,
      startColumn: scope.startColumn,
      nameIndex: name == null ? -1 : names.intern(name),
      kindIndex: scope.kind == null ? -1 : names.intern(scope.kind!),
      isStackFrame: scope.isStackFrame,
    );
    final children = scopeTree.children[scope];
    if (children != null) {
      for (final child in children) {
        writeScope(child);
      }
    }
    encoder.endScope(endLine: scope.endLine, endColumn: scope.endColumn);
  }

  for (final rootScope in rootScopes) {
    writeScope(rootScope);
  }
  return encoder.toString();
}

class _SourceMapMappingsWalker extends ModulePositionWalker {
  final Map<OriginalSource, int> _sourceIndices;
  final NameTable _names;
  final MappingsEncoder encoder = MappingsEncoder();

  _SourceMapMappingsWalker(super.program, this._sourceIndices, this._names);

  @override
  void onUnmapped(int offset) {
    encoder.addUnmapped(offset);
  }

  @override
  void onMapping(
    int offset,
    OriginalSource source,
    int line,
    int column,
    String? name,
  ) {
    final sourceIndex = _sourceIndices[source]!;
    final nameIndex = name == null ? -1 : _names.intern(name);
    encoder.addMapping(offset, sourceIndex, line, column, nameIndex);
  }
}

class _SourceMapRangesWalker extends ScopeRangeWalker {
  final Map<OriginalSource, int> _sourceIndices;
  final Map<ScopeRecord, int> _scopeIndices;
  final RangesEncoder encoder = RangesEncoder();

  _SourceMapRangesWalker(
    super.program,
    this._sourceIndices,
    this._scopeIndices,
  );

  @override
  void onRangeStart(
    int offset,
    ScopeRecord scope, {
    required bool isInlined,
    OriginalSource? callSiteSource,
    int callSiteLine = -1,
    int callSiteColumn = -1,
  }) {
    encoder.startRange(
      column: offset,
      definitionSourceIndex: _sourceIndices[scope.source]!,
      definitionScopeIndex: _scopeIndices[scope]!,
      // In ECMA-426, `isStackFrame` on a generated range marks a physical
      // stack frame, so inlined logical frames set it false with a call site.
      isStackFrame: !isInlined && scope.isStackFrame,
    );
    if (isInlined) {
      encoder.addCallSite(
        sourceIndex: _sourceIndices[callSiteSource!]!,
        line: callSiteLine,
        column: callSiteColumn,
      );
    }
  }

  @override
  void onRangeEnd(int offset) {
    encoder.endRange(column: offset);
  }
}
