// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data';

import 'package:kernel/ast.dart';

import '../dense_id.dart';

export '../dense_id.dart';

extension type const ReferenceId(int index) implements DenseId {}

extension type const ConstantId(int index) implements DenseId {}

extension type const NameId(int index) implements DenseId {}

/// A TFA table selector ID (see `ProcedureAttributesMetadata`). TFA already
/// numbers selectors densely, so its IDs are used as they are.
extension type const SelectorId(int index) implements DenseId {}

/// `PrefixId.root` (`0`) is reserved for the artificial root import.
extension type const PrefixId(int index) implements DenseId {
  static const root = PrefixId(0);
}

class IdTable {
  final _references = IdInterner<Reference, ReferenceId>();
  final List<bool> _isClassReference = [];
  final _constants = IdInterner<Constant, ConstantId>();
  final _names = IdInterner<Name, NameId>();
  final _prefixes = IdInterner<LibraryDependency, PrefixId>();

  /// The number of TFA selector IDs, including unused ones.
  final int selectorCount;

  IdTable(LibraryDependency rootImport, this.selectorCount) {
    final id = _prefixes.intern(rootImport);
    assert(id == PrefixId.root);
  }

  /// Ends ID creation. The counts below are final from here on, so arrays may
  /// be sized by them.
  void freeze() {
    _references.freeze();
    _constants.freeze();
    _names.freeze();
    _prefixes.freeze();
  }

  int get referenceCount => _references.length;
  int get constantCount => _constants.length;
  int get nameCount => _names.length;
  int get prefixCount => _prefixes.length;

  ReferenceId referenceId(Reference reference) {
    final id = _references.intern(reference);
    if (id.index == _isClassReference.length) {
      _isClassReference.add(reference.node is Class);
    }
    return id;
  }

  IdList<ReferenceId> internReferences(Iterable<Reference> references) {
    final ids = IdList<ReferenceId>.sized(references.length);
    int i = 0;
    for (final reference in references) {
      ids[i++] = referenceId(reference);
    }
    return ids;
  }

  @pragma('vm:prefer-inline')
  Reference reference(ReferenceId id) => _references.value(id);

  @pragma('vm:prefer-inline')
  bool isClassReference(ReferenceId id) => _isClassReference[id.index];

  ConstantId constantId(Constant constant) => _constants.intern(constant);
  @pragma('vm:prefer-inline')
  Constant constant(ConstantId id) => _constants.value(id);

  NameId nameId(Name name) => _names.intern(name);
  NameId? lookupNameId(Name name) => _names.lookup(name);
  @pragma('vm:prefer-inline')
  Name name(NameId id) => _names.value(id);

  PrefixId prefixId(LibraryDependency prefix) => _prefixes.intern(prefix);
  @pragma('vm:prefer-inline')
  LibraryDependency prefix(PrefixId id) => _prefixes.value(id);
}

/// Packed list of `(K, PrefixId)` deferred edges stored as flat
/// `[target0, prefix0, target1, prefix1, ...]` pairs in a [Uint32List].
extension type const DeferredEdgeList<K extends DenseId>._(Uint32List _raw) {
  DeferredEdgeList.empty() : _raw = _noEdges;
  DeferredEdgeList._sized(int edgeCount) : _raw = Uint32List(edgeCount << 1);

  static DeferredEdgeList<K> fromMap<K extends DenseId>(
    Map<K, Set<PrefixId>> map,
  ) {
    if (map.isEmpty) return DeferredEdgeList<K>.empty();
    int total = 0;
    for (final prefixes in map.values) {
      total += prefixes.length;
    }
    final edges = DeferredEdgeList<K>._sized(total);
    int i = 0;
    map.forEach((target, prefixes) {
      for (final prefixId in prefixes) {
        edges._setEdge(i++, target, prefixId);
      }
    });
    return edges;
  }

  Map<K, Set<PrefixId>> toMap() {
    final map = <K, Set<PrefixId>>{};
    for (int i = 0; i < length; ++i) {
      final (target, prefix) = this[i];
      (map[target] ??= {}).add(prefix);
    }
    return map;
  }

  @pragma('vm:prefer-inline')
  int get length => _raw.length >> 1;
  @pragma('vm:prefer-inline')
  bool get isEmpty => _raw.isEmpty;
  @pragma('vm:prefer-inline')
  bool get isNotEmpty => _raw.isNotEmpty;

  @pragma('vm:prefer-inline')
  (K, PrefixId) operator [](int edgeIndex) {
    final offset = edgeIndex << 1;
    return (_raw[offset] as K, PrefixId(_raw[offset + 1]));
  }

  @pragma('vm:prefer-inline')
  void _setEdge(int edgeIndex, K target, PrefixId prefix) {
    assert(target.index >= 0 && prefix.index >= 0);
    final offset = edgeIndex << 1;
    _raw[offset] = target.index;
    _raw[offset + 1] = prefix.index;
  }
}

final Uint32List _noEdges = Uint32List(0);
