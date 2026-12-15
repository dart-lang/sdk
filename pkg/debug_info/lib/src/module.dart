// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'function.dart';
import 'module_analysis.dart';
import 'program.dart';
import 'source_maps/source_map_emitter.dart' show buildSourceMapJson;

/// Collects finalized [DebugInfoFunction]s of a single generated module and
/// associates them with file offsets to produce an [AssociatedDebugInfoModule].
final class DebugInfoModuleBuilder {
  final DebugInfoProgram _program;
  final List<AssociatedFunction> _functions = [];
  int _lastBaseOffset = -1;
  bool _built = false;

  DebugInfoModuleBuilder(this._program);

  /// Adds [function] at [baseOffset] using the offsets stored inside
  /// [function].
  ///
  /// [baseOffset] and the resulting `baseOffset + entryOffset` ranges must be
  /// strictly increasing across calls. Functions with no handles are skipped.
  void addFunction(int baseOffset, DebugInfoFunction function) {
    assert(!_built, 'DebugInfoModuleBuilder used after build');
    assert(baseOffset >= 0 && baseOffset > _lastBaseOffset);
    final handles = function.handles;
    if (handles.isEmpty) return;
    _lastBaseOffset = baseOffset;
    _functions.add(AssociatedFunction(baseOffset, function, handles));
  }

  /// Adds [function] at [baseOffset] using its remapped byte offsets.
  ///
  /// [baseOffset] and the resulting `baseOffset + entryOffset` ranges must be
  /// strictly increasing across calls. Functions with no handles are skipped.
  void addMappedFunction(int baseOffset, MappedDebugInfoFunction function) {
    assert(!_built, 'DebugInfoModuleBuilder used after build');
    assert(baseOffset >= 0 && baseOffset > _lastBaseOffset);
    final handles = function.mappedHandles;
    if (handles.isEmpty) return;
    _lastBaseOffset = baseOffset;
    _functions.add(AssociatedFunction(baseOffset, function.function, handles));
  }

  /// Finishes building the module and returns an immutable
  /// [AssociatedDebugInfoModule]. No functions may be added afterwards.
  AssociatedDebugInfoModule build() {
    assert(!_built, 'DebugInfoModuleBuilder built more than once');
    _built = true;
    return AssociatedDebugInfoModule._(_program, _functions);
  }
}

/// The debug information of a module whose functions are associated with
/// generated code offsets.
final class AssociatedDebugInfoModule._(
  final DebugInfoProgram _program,
  final List<AssociatedFunction> _functions,
) {
  /// Renders the debug information of the module as a single-line Source Map
  /// v3 JSON object where generated columns are byte offsets on line 0.
  ///
  /// Without [includeScopes], omits the `scopes` and `ranges` fields.
  Map<String, Object?> toSourceMapJson({bool includeScopes = true}) =>
      buildSourceMapJson(_program, _functions, includeScopes: includeScopes);

  /// Writes [toSourceMapJson] as Source Map v3 JSON into [sink].
  void emitSourceMapJson(StringSink sink, {bool includeScopes = true}) {
    sink.write(jsonEncode(toSourceMapJson(includeScopes: includeScopes)));
  }
}
