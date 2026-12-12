// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data';

import 'context_records.dart';
import 'handle_stream.dart';
import 'program.dart';

/// A collector of debugging information for a single function or code unit.
///
/// The builder exists only while compiling one function. It owns the ephemeral
/// [DebugInfoContext] tree, encoded context records, and offset-to-handle
/// stream. Calling [build] finalizes the collected records and handle stream
/// into an immutable [DebugInfoFunction].
final class DebugInfoFunctionBuilder {
  final DebugInfoRecordWriter _records;
  final DebugInfoHandleWriter _handles = DebugInfoHandleWriter();
  bool _built = false;

  int _pendingOffset = -1;
  DebugInfoContext? _pendingContext;

  DebugInfoFunctionBuilder(DebugInfoProgram program)
    : _records = DebugInfoRecordWriter(program);

  /// The root context for this function.
  DebugInfoContext get rootContext {
    assert(!_built, 'DebugInfoFunctionBuilder used after build');
    return _records.rootContext;
  }

  /// Records [context] for code starting at [offset].
  ///
  /// [offset] must be non-decreasing across calls. Multiple calls at the same
  /// [offset] overwrite the pending entry, deferring context serialization
  /// until [offset] advances or [build] is called.
  void setContext(int offset, DebugInfoContext context) {
    assert(!_built, 'DebugInfoFunctionBuilder used after build');
    assert(
      _records.ownsContext(context),
      'DebugInfoContext does not belong to this DebugInfoFunctionBuilder',
    );
    assert(offset >= 0);
    if (_pendingContext != null) {
      if (offset == _pendingOffset) {
        _pendingContext = context;
        return;
      }
      assert(offset > _pendingOffset);
      _flushPending();
    }
    _pendingOffset = offset;
    _pendingContext = context;
  }

  void _flushPending() {
    final context = _pendingContext;
    if (context == null) return;
    _pendingContext = null;
    _handles.setInfo(_pendingOffset, context.handle());
  }

  /// Finalizes the collected context records and handle stream into an
  /// immutable [DebugInfoFunction], or returns `null` if nothing was recorded.
  ///
  /// When [endOffset] is provided, a pending entry at an offset greater than or
  /// equal to [endOffset] is discarded. The builder must not be used
  /// afterwards.
  DebugInfoFunction? build({int? endOffset}) {
    assert(!_built, 'DebugInfoFunctionBuilder built more than once');
    if (_pendingContext != null &&
        (endOffset == null || _pendingOffset < endOffset)) {
      _flushPending();
    } else {
      _pendingContext = null;
    }
    _built = true;
    final handles = _handles.build();
    final records = _records.build();
    if (records.isEmpty && handles.isEmpty) return null;
    return DebugInfoFunction._(records, handles);
  }
}

/// Immutable debugging information for a single function or code unit,
/// containing both its encoded context records and its offset-to-handle stream.
///
/// Self-contained relative to the owning [DebugInfoProgram]: contains no module
/// references, so functions can be compiled before module assignment, moved
/// between modules, printed, serialized, or inlined independently.
final class DebugInfoFunction._(
  final Uint8List _records,
  final Uint8List _handles,
) {
  /// Returns a new [DebugInfoFunction] keeping the same context records with
  /// offsets remapped by a monotonically non-decreasing [remap] function.
  DebugInfoFunction remapOffsets(int Function(int oldOffset) remap) {
    if (_handles.isEmpty) return this;
    final reader = DebugInfoHandleReader(_handles);
    final writer = DebugInfoHandleWriter();
    while (reader.moveNext()) {
      writer.setInfo(remap(reader.offset), reader.handle);
    }
    return DebugInfoFunction._(_records, writer.build());
  }

  /// Starts mapping this function's offsets, such as instruction indices, to
  /// function-relative byte offsets during binary serialization without copying
  /// context records.
  DebugInfoOffsetMapper startOffsetMapping() =>
      DebugInfoOffsetMapper._(this, _handles);
}

/// Package-internal accessors for [DebugInfoFunction].
extension DebugInfoFunctionInternal on DebugInfoFunction {
  Uint8List get records => _records;
  Uint8List get handles => _handles;
}

/// Maps a [DebugInfoFunction]'s offsets to function-relative byte offsets
/// during binary serialization without copying context records.
final class DebugInfoOffsetMapper {
  final DebugInfoFunction _function;
  final DebugInfoHandleReader _reader;
  final DebugInfoHandleWriter _writer = DebugInfoHandleWriter();
  int _lastOldOffset = -1;
  int _lastNewOffset = -1;
  bool _finished = false;

  DebugInfoOffsetMapper._(this._function, Uint8List handles)
    : _reader = DebugInfoHandleReader(handles);

  /// Advances to the last handle with `offset <= oldOffset` and records it at
  /// [newOffset]. Both [oldOffset] and [newOffset] must be non-decreasing.
  void mapOffset(int oldOffset, int newOffset) {
    assert(!_finished, 'DebugInfoOffsetMapper used after finish');
    assert(oldOffset >= 0 && oldOffset >= _lastOldOffset);
    assert(newOffset >= 0 && newOffset >= _lastNewOffset);
    _lastOldOffset = oldOffset;
    _lastNewOffset = newOffset;
    if (_reader.moveUntil(oldOffset)) {
      _writer.setInfo(newOffset, _reader.handle);
    }
  }

  /// Marks the end of the function unmapped at [endOffset] when provided,
  /// overwriting any entry already at [endOffset], and returns a
  /// [MappedDebugInfoFunction] sharing the original context records, or `null`
  /// if no handles were mapped.
  MappedDebugInfoFunction? finish({int? endOffset}) {
    assert(!_finished, 'DebugInfoOffsetMapper finished more than once');
    assert(
      endOffset == null || (endOffset >= 0 && endOffset >= _lastNewOffset),
    );
    _finished = true;
    if (_writer.isEmpty) return null;
    if (endOffset != null) {
      _writer.clearInfo(endOffset);
    }
    final mappedHandles = _writer.build();
    if (mappedHandles.isEmpty) return null;
    return MappedDebugInfoFunction._(
      DebugInfoFunction._(_function._records, mappedHandles),
    );
  }
}

/// A [DebugInfoFunction] whose offsets have been mapped to function-relative
/// byte offsets, sharing the original context records without copying or
/// retaining the pre-mapping handle stream.
final class MappedDebugInfoFunction._(final DebugInfoFunction _function);

/// Package-internal accessors for [MappedDebugInfoFunction].
extension MappedDebugInfoFunctionInternal on MappedDebugInfoFunction {
  DebugInfoFunction get function => _function;
  Uint8List get mappedHandles => _function._handles;
}
