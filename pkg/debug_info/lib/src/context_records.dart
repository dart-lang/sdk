// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data';

import 'bytes.dart';
import 'handles.dart';
import 'program.dart';

/// Writes encoded [DebugInfoContext] records into a byte stream for a single
/// function or code unit.
final class DebugInfoRecordWriter {
  final DebugInfoProgram _program;
  final BytesWriter _records = BytesWriter();
  late final _DebugContextRoot _rootContext = _DebugContextRoot(this);
  bool _built = false;

  DebugInfoRecordWriter(this._program);

  /// The root context for this function.
  DebugInfoContext get rootContext {
    assert(!_built, 'DebugInfoRecordWriter used after build');
    return _rootContext;
  }

  /// Whether [context] belongs to this writer.
  bool ownsContext(DebugInfoContext context) =>
      identical(context._writer, this);

  /// Finalizes and returns the encoded context records.
  Uint8List build() {
    assert(!_built, 'DebugInfoRecordWriter built more than once');
    _built = true;
    return _records.build();
  }

  DebugInfo _makeInfo(int index) {
    assert(!_built, 'DebugInfoRecordWriter used after build');
    return DebugItemInternalMethods.makeDebugInfoHandle(index);
  }
}

/// A partial collection of debugging information for a function being compiled.
/// The context is immutable, using sub-contexts to represent additional
/// collected information. The [DebugInfoContext]s are meant to be ephemeral,
/// existing only while walking parts of the input.
///
/// Record the positions `{line: 100, column: 8}` and `{line: 101, column: 4}`:
///
/// ```dart
/// final functionBuilder = DebugInfoFunctionBuilder(program);
/// Scope scopeOfMain = ...;
/// final dic1 = functionBuilder.rootContext;
/// final dic2 = dic1.inScope(scopeOfMain);
/// functionBuilder.setContext(0, dic2.atPosition(100, 8));
/// functionBuilder.setContext(1, dic2.atPosition(101, 4));
/// ```
///
/// Record an inlined call site while walking the input:
///
/// ```dart
/// Scope scopeOfCallMe = ...; // scope of function 'callMe'
/// final dic3 = dic2.atPosition(104, 17, 'callMe').startInlining(scopeOfCallMe);
/// functionBuilder.setContext(2, dic3.atPosition(2000, 0));
/// ```
///
/// Offset 2 represents a position in 'callMe' at 2000:0 when inlined at a call
/// from 104:17 in `main`.
sealed class DebugInfoContext {
  final DebugInfoRecordWriter _writer;
  final DebugInfoContext? _parent;

  /// The original source file in effect in this context, or `null` if none has
  /// been set by an enclosing [Scope] or [atSource].
  final OriginalSource? _effectiveSource;
  int _byteOffset = -1;

  /// All opcodes have the 000x0000 bit as a parent flag.
  static const int _opHasParent = 0x10;
  static const int _opUnmapped = 0xC0; // C0 / D0
  static const int _opInScope = 0xC1; // C1 / D1
  static const int _opInlinedScope = 0xC2; // C2 / D2
  static const int _opMapping = 0xE0; // E0-EF / F0-FF

  // Bit-field flags for _opMapping.
  static const int _opMappingHasSource = 1;
  static const int _opMappingHasLine = 2;
  static const int _opMappingHasColumn = 4;
  static const int _opMappingHasName = 8;

  DebugInfoContext._(DebugInfoContext this._parent, this._effectiveSource)
    : _writer = _parent._writer,
      assert(_parent is! _DebugContextUnmapped, 'Unmapped is a leaf context');

  DebugInfoContext._root(this._writer)
    : _parent = null,
      _effectiveSource = null;

  /// Offset into byte stream of the serialized copy of this context.
  int _offset() {
    if (_byteOffset >= 0) return _byteOffset;
    return _byteOffset = _flush();
  }

  /// Writes this record to the byte stream, writing parents as necessary.
  int _flush();

  /// Writes the op-code and parent back-pointer and returns the offset of the
  /// op-code.
  int _writeHeader(int op) {
    assert(op & _opHasParent == 0);
    if (_parent is _DebugContextRoot) {
      final start = _writer._records.nextOffset;
      _writer._records.addByte(op);
      return start;
    } else {
      final parent = _parent!._offset();
      final start = _writer._records.nextOffset;
      _writer._records.addByte(op | _opHasParent);
      _writer._records.writeVarint(start - parent);
      return start;
    }
  }

  /// A function-local handle that represents collected debugging information in
  /// this context, suitable for an instruction offset or generated code
  /// position. Multiple instructions can have the same debugging information.
  ///
  /// Contexts are ephemeral, while handles live inside the built
  /// `DebugInfoFunction`. The first call of [handle] serializes the context
  /// into the owning [DebugInfoRecordWriter], so call it only for a final
  /// context that generated code uses.
  DebugInfo handle() => _writer._makeInfo(_offset());

  /// A context for debugging information inside an original source scope.
  /// The source of the context is the scope's source.
  DebugInfoContext inScope(Scope scope) {
    return _DebugContextInScope(this, scope);
  }

  /// A context for debugging information in [source], overriding the source
  /// inherited from any enclosing [Scope] or prior [atSource].
  ///
  /// Returns `this` unchanged when [source] is already the active source.
  /// Switching to a different source clears any active position from
  /// [atPosition].
  DebugInfoContext atSource(OriginalSource source) {
    if (identical(source, _effectiveSource)) return this;
    assert(_writer._program.ownsSource(source));
    return _DebugContextWithMapping(this, source, -1, -1, null);
  }

  /// A context with an original source file position, with optional name.
  /// `line` and `column` are 0-based.
  DebugInfoContext atPosition(int line, int column, [String? name]) {
    assert(line >= 0 && column >= 0);
    return _DebugContextWithMapping(this, _effectiveSource, line, column, name);
  }

  /// A context with an unknown position, popping any active [atPosition] and
  /// [atSource] state while keeping enclosing scopes and call sites intact.
  DebugInfoContext unmapped() {
    // Pop positional elements.
    DebugInfoContext parent = this;
    while (parent is _DebugContextWithMapping) {
      parent = parent._parent!;
    }
    if (parent is _DebugContextRoot) return parent;
    return _DebugContextUnmapped(parent);
  }

  /// Whether this context has an original source position and an active source,
  /// i.e. the most recent [atPosition] has an enclosing [Scope] or [atSource]
  /// and has not been followed by [unmapped], [inScope], [startInlining], or an
  /// [atSource] call that switches to a different source.
  ///
  /// [startInlining] requires a context with a position.
  bool get hasPosition => false;

  /// A context for inlining by entering the scope of the callee. This is for
  /// inlining while walking the input. There is no 'stopInlining' - use a
  /// previous [DebugInfoContext] instead.
  ///
  /// Throws a [StateError] if the current context has no position; see
  /// [hasPosition].
  DebugInfoContext startInlining(Scope inlineeScope) {
    if (!hasPosition) {
      throw StateError('Cannot start inlining without a call site position');
    }
    return _DebugContextInlinedScope(this, inlineeScope);
  }

  // TODO(sra): Add an API for adopting debug information from an already-built
  // [DebugInfoFunction] when inlining a callee IR into a caller at a call
  // site, including composing variable bindings.
}

class _DebugContextRoot extends DebugInfoContext {
  new(super._writer) : super._root();

  @override
  DebugInfo handle() {
    assert(!_writer._built, 'DebugInfoRecordWriter used after build');
    return DebugInfo.none;
  }

  @override
  int _flush() => throw UnsupportedError('Root context is not serialized');
}

class _DebugContextInScope extends DebugInfoContext {
  final Scope _scope;
  new(DebugInfoContext parent, this._scope)
    : super._(parent, parent._writer._program.scopeFor(_scope).source);

  @override
  int _flush() {
    final start = _writeHeader(DebugInfoContext._opInScope);
    _writer._records.writeVarint(_scope.index);
    return start;
  }
}

class _DebugContextInlinedScope extends DebugInfoContext {
  final Scope _scope;
  new(DebugInfoContext parent, this._scope)
    : super._(parent, parent._writer._program.scopeFor(_scope).source);

  @override
  int _flush() {
    final start = _writeHeader(DebugInfoContext._opInlinedScope);
    _writer._records.writeVarint(_scope.index);
    return start;
  }
}

class _DebugContextWithMapping(
  super._parent,
  super._effectiveSource,
  final int _line, // -1 for missing.
  final int _column, // -1 for missing.
  final String? _name,
) extends DebugInfoContext {
  this : super._();

  @override
  DebugInfoContext atSource(OriginalSource source) {
    if (identical(source, _effectiveSource)) return this;
    if (identical(source, _parent!._effectiveSource)) return _parent;
    assert(_writer._program.ownsSource(source));
    return _DebugContextWithMapping(_parent, source, -1, -1, null);
  }

  @override
  _DebugContextWithMapping atPosition(int line, int column, [String? name]) {
    assert(line >= 0 && column >= 0);
    if (line == _line && _column == column && name == _name) return this;
    return _DebugContextWithMapping(
      _parent!,
      _effectiveSource,
      line,
      column,
      name,
    );
  }

  @override
  bool get hasPosition =>
      _effectiveSource != null && _line >= 0 && _column >= 0;

  @override
  int _flush() {
    const int hasSource = DebugInfoContext._opMappingHasSource;
    const int hasLine = DebugInfoContext._opMappingHasLine;
    const int hasColumn = DebugInfoContext._opMappingHasColumn;
    const int hasName = DebugInfoContext._opMappingHasName;

    int op = DebugInfoContext._opMapping;
    final source = _effectiveSource;
    if (source != null && !identical(source, _parent!._effectiveSource)) {
      op |= hasSource;
    }
    if (_line >= 0) op |= hasLine;
    if (_column >= 0) op |= hasColumn;
    if (_name != null) op |= hasName;

    final start = _writeHeader(op);
    if (op & hasSource != 0) _writer._records.writeVarint(source!.index);
    if (op & hasLine != 0) _writer._records.writeVarint(_line);
    if (op & hasColumn != 0) _writer._records.writeVarint(_column);
    if (op & hasName != 0) {
      _writer._records.writeVarint(_writer._program.names.intern(_name!));
    }

    return start;
  }
}

/// An unmapped context is a leaf. It keeps the scope stack of its parent, so
/// that a few unmapped instructions do not split the ranges of the enclosing
/// scopes. Contexts derived from it are derived from its parent instead, so it
/// is never the parent of another context.
class _DebugContextUnmapped extends DebugInfoContext {
  new(DebugInfoContext parent) : super._(parent, parent._effectiveSource);

  @override
  DebugInfoContext inScope(Scope scope) => _parent!.inScope(scope);

  @override
  DebugInfoContext atSource(OriginalSource source) => _parent!.atSource(source);

  @override
  DebugInfoContext atPosition(int line, int column, [String? name]) =>
      _parent!.atPosition(line, column, name);

  @override
  DebugInfoContext unmapped() => this;

  @override
  int _flush() {
    return _writeHeader(DebugInfoContext._opUnmapped);
  }
}

/// Walks a serialized [DebugInfoContext] chain from a [DebugInfo] handle toward
/// the root context.
///
/// [visit] decodes the record for a handle and calls the `visit` method for its
/// kind of record. By default, each `visit` method continues to the parent
/// record via [visitParent]. Leaf-to-root subclasses override `visit` methods
/// and omit [visitParent] to stop or call it at the end to continue.
/// Root-to-leaf subclasses call [visitParent] before acting on the record.
abstract class DebugInfoRecordVisitor {
  final DebugInfoProgram program;
  Uint8List bytes;

  DebugInfoRecordVisitor(this.program, this.bytes);

  void setRecords(Uint8List records) {
    bytes = records;
  }

  DebugInfo makeInfo(int index) =>
      DebugItemInternalMethods.makeDebugInfoHandle(index);

  Scope makeScopeHandle(int index) =>
      DebugItemInternalMethods.makeScopeHandle(index);

  ScopeRecord scopeFor(Scope scope) => program.scopeFor(scope);

  void visit(DebugInfo info) {
    if (info == DebugInfo.none) {
      visitNone();
      return;
    }

    final start = info.index;
    var (offset, op) = readByte(start);
    DebugInfo parent = DebugInfo.none;
    if (op & DebugInfoContext._opHasParent != 0) {
      final int delta;
      (offset, delta) = readVarint(offset);
      parent = makeInfo(start - delta);
      op &= ~DebugInfoContext._opHasParent;
    }
    switch (op) {
      case DebugInfoContext._opUnmapped:
        visitUnmapped(parent);
      case DebugInfoContext._opInScope:
        final (_, scopeIndex) = readVarint(offset);
        visitInScope(parent, makeScopeHandle(scopeIndex));
      case DebugInfoContext._opInlinedScope:
        final (_, scopeIndex) = readVarint(offset);
        visitInlinedScope(parent, makeScopeHandle(scopeIndex));
      case >= DebugInfoContext._opMapping && < DebugInfoContext._opMapping + 16:
        OriginalSource? source;
        int line = -1;
        int column = -1;
        String? name;
        if (op & DebugInfoContext._opMappingHasSource != 0) {
          final int sourceIndex;
          (offset, sourceIndex) = readVarint(offset);
          source = program.sourceAt(sourceIndex);
        }
        if (op & DebugInfoContext._opMappingHasLine != 0) {
          (offset, line) = readVarint(offset);
        }
        if (op & DebugInfoContext._opMappingHasColumn != 0) {
          (offset, column) = readVarint(offset);
        }
        if (op & DebugInfoContext._opMappingHasName != 0) {
          final int nameIndex;
          (offset, nameIndex) = readVarint(offset);
          name = program.names.names[nameIndex];
        }
        visitMapping(parent, source, line, column, name);
      default:
        throw StateError(
          'Unknown DebugInfoContext op: 0x${op.toRadixString(16)}',
        );
    }
  }

  void visitParent(DebugInfo info) {
    if (info != DebugInfo.none) visit(info);
  }

  void visitNone() {}

  void visitUnmapped(DebugInfo parent) => visitParent(parent);

  void visitMapping(
    DebugInfo parent,
    OriginalSource? source,
    int line,
    int column,
    String? name,
  ) => visitParent(parent);

  void visitInScope(DebugInfo parent, Scope scope) => visitParent(parent);

  void visitInlinedScope(DebugInfo parent, Scope scope) => visitParent(parent);

  (int offset, int value) readByte(int offset) => (offset + 1, bytes[offset]);

  @pragma('dart2js:prefer-inline')
  (int offset, int value) readVarint(int offset) {
    int result = 0;
    int shift = 0;
    while (true) {
      final int byte = bytes[offset++];
      result |= (byte & 0x7F) << shift;
      if ((byte & 0x80) == 0) break;
      shift += 7;
    }
    return (offset, result);
  }
}

/// Resolves the effective original source position for a [DebugInfo] handle by
/// walking its context record chain.
final class DebugInfoPositionResolver extends DebugInfoRecordVisitor {
  OriginalSource? source;
  int line = -1;
  int column = -1;
  String? name;

  DebugInfoPositionResolver(super.program, super.bytes);

  /// Resolves [info] into [source], [line], [column], and [name].
  ///
  /// When [info] is unmapped, [source] is `null`. Throws [StateError] if [info]
  /// records a position without an enclosing source.
  void resolve(DebugInfo info) {
    source = null;
    line = -1;
    column = -1;
    name = null;
    visit(info);
    if (line >= 0 && source == null) {
      throw StateError('Position $line:$column without source');
    }
  }

  @override
  void visitUnmapped(DebugInfo parent) {
    if (line >= 0) visitParent(parent);
  }

  @override
  void visitMapping(
    DebugInfo parent,
    OriginalSource? source,
    int line,
    int column,
    String? name,
  ) {
    if (this.line < 0) {
      if (line < 0 || column < 0) return;
      this.line = line;
      this.column = column;
      this.name = name;
      if (source != null) {
        this.source = source;
        return;
      }
      visitParent(parent);
      return;
    }
    if (source != null) {
      this.source = source;
      return;
    }
    visitParent(parent);
  }

  @override
  void visitInScope(DebugInfo parent, Scope scope) => _visitScope(scope);

  @override
  void visitInlinedScope(DebugInfo parent, Scope scope) => _visitScope(scope);

  void _visitScope(Scope scope) {
    if (line >= 0) {
      source = scopeFor(scope).source;
    }
  }
}
