// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:kernel/ast.dart';
import 'package:vm/dominators.dart' as dom;

import 'dependencies.dart';
import 'id_table.dart';

/// Computes a dominator tree of deferred imports
///
/// If a deferred import A dominates deferred import B it means that A is
/// guaranteed to be loaded before B.
Dominators computeDominators(
  IdTable idTable,
  IdList<ReferenceId> roots,
  IdMap<ReferenceId, DirectReferenceDependencies> directReferenceDependencies,
  IdMap<ConstantId, DirectConstantDependencies> directConstantDependencies,
) {
  final prefixCount = idTable.prefixCount;
  final referenceCount = idTable.referenceCount;
  final constantCount = idTable.constantCount;

  // Step 1) Create graph vertices for prefixes, references, and constants.
  final prefixVertices = IdMap<PrefixId, Vertex>.generate(
    prefixCount,
    (prefixId) => Vertex(prefixId: prefixId),
  );
  final referenceVertices = IdMap<ReferenceId, Vertex>.generate(
    referenceCount,
    (_) => Vertex(),
  );
  final constantVertices = IdMap<ConstantId, Vertex>.generate(
    constantCount,
    (_) => Vertex(),
  );
  final hasDeferredImport = IdSet<PrefixId>(prefixCount);
  hasDeferredImport.add(PrefixId.root);
  final seenPrefixes = <PrefixId>{};

  @pragma('vm:prefer-inline')
  void addEdges<K extends DenseId>(
    List<Vertex> target,
    IdList<K> ids,
    IdMap<K, Vertex> vertices,
  ) {
    for (int i = 0; i < ids.length; ++i) {
      target.add(vertices[ids[i]]);
    }
  }

  @pragma('vm:prefer-inline')
  void addDeferredEdges<K extends DenseId>(
    List<Vertex> fromSuccessors,
    DeferredEdgeList<K> edges,
    IdMap<K, Vertex> targetVertices,
  ) {
    for (int i = 0; i < edges.length; ++i) {
      final (targetId, prefixId) = edges[i];
      hasDeferredImport.add(prefixId);
      final importV = prefixVertices[prefixId];
      if (seenPrefixes.add(prefixId)) {
        fromSuccessors.add(importV);
      }
      importV.successors.add(targetVertices[targetId]);
    }
  }

  // Step 2) Create edges of the graph
  final root = prefixVertices[PrefixId.root];
  addEdges(root.successors, roots, referenceVertices);
  for (int i = 0; i < referenceCount; ++i) {
    final referenceId = ReferenceId(i);
    final deps = directReferenceDependencies[referenceId];
    if (deps.isEmpty) continue;

    final fromSuccessors = referenceVertices[referenceId].successors;

    addEdges(fromSuccessors, deps.references, referenceVertices);
    addEdges(fromSuccessors, deps.constants, constantVertices);
    if (deps.deferredReferences.isNotEmpty ||
        deps.deferredConstants.isNotEmpty) {
      seenPrefixes.clear();
      addDeferredEdges(
        fromSuccessors,
        deps.deferredReferences,
        referenceVertices,
      );
      addDeferredEdges(
        fromSuccessors,
        deps.deferredConstants,
        constantVertices,
      );
    }
  }
  for (int i = 0; i < constantCount; ++i) {
    final constantId = ConstantId(i);
    final deps = directConstantDependencies[constantId];
    if (deps.isEmpty) continue;

    final fromSuccessors = constantVertices[constantId].successors;
    if (deps.reference case final reference?) {
      fromSuccessors.add(referenceVertices[reference]);
    }
    addEdges(fromSuccessors, deps.constants, constantVertices);
  }

  // Step 3) Cleanup duplicate outgoing edges of non-root prefix vertices:
  //   - Root: only receives unique `roots`.
  //   - References: direct edges are deduplicated, and `seenPrefixes`
  //     prevents adding the same prefix twice.
  //   - Constants: at most one `reference` plus deduplicated `constants`.
  //   - Non-root prefixes: multiple references can share a deferred target
  //     under the same prefix, so deduplicate their `successors`.
  assert(PrefixId.root.index == 0);
  for (int p = 1; p < prefixCount; ++p) {
    final prefixId = PrefixId(p);
    if (!hasDeferredImport.contains(prefixId)) continue;
    final v = prefixVertices[prefixId];
    final allChildren = v.successors.toSet();
    v.successors.clear();
    v.successors.addAll(allChildren);
  }

  // Step 4) Compute dominance relationship in the graph.
  dom.computeDominators(root);

  // Step 5) Create [Dominators] object mapping prefixes to their dominator.
  final doms = <LibraryDependency, DominatorNode<LibraryDependency>>{};

  PrefixId? dominatorOf(PrefixId import) {
    Vertex? dom = prefixVertices[import].dominator;
    while (dom != null && dom.prefixId == null) {
      dom = dom.dominator;
    }
    if (dom != null) return dom.prefixId;
    assert(import == PrefixId.root);
    return null;
  }

  DominatorNode<LibraryDependency> dominatorNodeOf(PrefixId prefixId) {
    final prefix = idTable.prefix(prefixId);
    final existing = doms[prefix];
    if (existing != null) return existing;

    final dom = dominatorOf(prefixId);
    return doms[prefix] = DominatorNode<LibraryDependency>(
      prefix,
      dom != null ? dominatorNodeOf(dom) : null,
    );
  }

  for (int p = 0; p < prefixCount; ++p) {
    final prefixId = PrefixId(p);
    if (hasDeferredImport.contains(prefixId)) dominatorNodeOf(prefixId);
  }
  return Dominators(doms[idTable.prefix(PrefixId.root)]!, doms);
}

SelectorDominators computeSelectorDominators(
  IdTable idTable,
  Dominators dominators,
  ProgramPrefixUsages prefixDominatorUsages,
) {
  final selectorIdDominator =
      IdMap<SelectorId, DominatorNode<LibraryDependency>?>.filled(
        idTable.selectorCount,
        null,
      );
  final selectorNameDominator =
      IdMap<NameId, DominatorNode<LibraryDependency>?>.filled(
        idTable.nameCount,
        null,
      );
  dominators.root.visitDFS((_) {}, (node) {
    final usages = prefixDominatorUsages[idTable.prefixId(node.prefix)]!;

    @pragma('vm:prefer-inline')
    void updateDominators<K extends DenseId>(
      IdList<K> ids,
      IdMap<K, DominatorNode<LibraryDependency>?> dominators,
    ) {
      for (int i = 0; i < ids.length; ++i) {
        final id = ids[i];
        final existing = dominators[id];
        dominators[id] = existing == null
            ? node
            : existing.commonDominator(node);
      }
    }

    updateDominators(usages.selectorIds, selectorIdDominator);
    updateDominators(usages.selectorNames, selectorNameDominator);
  });
  return SelectorDominators(selectorIdDominator, selectorNameDominator);
}

/// Dominators of selectors.
///
/// This tells us which node in the dominator tree dominates all uses of a
/// selector.
class SelectorDominators {
  final IdMap<SelectorId, DominatorNode<LibraryDependency>?> selectorIds;
  final IdMap<NameId, DominatorNode<LibraryDependency>?> selectorNames;
  SelectorDominators(this.selectorIds, this.selectorNames);

  void dump(IdTable idTable) {
    print('Selector dominators:');
    selectorIds.forEach((id, dom) {
      if (dom != null) print('  ${id.index} -> $dom');
    });
    selectorNames.forEach((id, dom) {
      if (dom != null) print('  ${idTable.name(id)} -> $dom');
    });
  }
}

ClassDominators computeClassDominators(
  IdTable idTable,
  Dominators dominators,
  ProgramPrefixUsages prefixDominatorUsages,
) {
  final classDominators =
      IdMap<ReferenceId, DominatorNode<LibraryDependency>?>.filled(
        idTable.referenceCount,
        null,
      );
  dominators.root.visitDFS((_) {}, (node) {
    final usages = prefixDominatorUsages[idTable.prefixId(node.prefix)]!;
    final references = usages.references;
    for (int i = 0; i < references.length; ++i) {
      final reference = references[i];
      if (!idTable.isClassReference(reference)) continue;
      final existing = classDominators[reference];
      classDominators[reference] = existing == null
          ? node
          : existing.commonDominator(node);
    }
  });
  return ClassDominators(classDominators);
}

/// Dominators of classes.
///
/// This tells us which node in the dominator tree dominates all uses of a
/// class (a constructor invocation or constant will be a class use).
class ClassDominators {
  final IdMap<ReferenceId, DominatorNode<LibraryDependency>?> classDominators;
  ClassDominators(this.classDominators);

  void dump(IdTable idTable) {
    print('Class dominators:');
    classDominators.forEach((id, dom) {
      if (dom != null) print('  ${idTable.reference(id)} -> $dom');
    });
  }
}

/// Computes transitive usages of library prefixes minus that of their
/// dominators.
///
/// So if we have
///
///        Root
///        / \
///       D1  D2
///       /
///     D3
///
/// This walks down the tree in DFS order.
///
///   * transitive accesses via root prefix (i.e. program roots)
///   * transitive accesses via D1 prefix - excluding `Root` usages
///   * transitive accesses via D2 prefix - excluding `Root` usages
///   * transitive accesses via D3 prefix - excluding `D1` & `Root` usages
///
/// (the transitive accesses do not include deferred accesses)
ProgramPrefixUsages computeTransitiveDominatorUsages(
  IdTable idTable,
  Dominators dominators,
  ProgramPrefixUsages programRoots,
  IdMap<ReferenceId, DirectReferenceDependencies> directReferenceDependencies,
  IdMap<ConstantId, DirectConstantDependencies> directConstantDependencies,
) {
  final buffer = _ScopedPrefixUsagesBuffer(idTable);
  final transitiveUsages = IdMap<PrefixId, PrefixUsages?>.filled(
    idTable.prefixCount,
    null,
  );
  dominators.root.visitDFS(
    (node) {
      final prefixId = idTable.prefixId(node.prefix);
      transitiveUsages[prefixId] = _scanTransitiveDepsExcludingParents(
        buffer,
        programRoots[prefixId]!,
        directReferenceDependencies,
        directConstantDependencies,
      );
    },
    (node) {
      // The usages of [node] were excluded from the usages of its children.
      // That ends once we leave its subtree.
      buffer.release(transitiveUsages[idTable.prefixId(node.prefix)]!);
    },
  );
  return transitiveUsages;
}

PrefixUsages _scanTransitiveDepsExcludingParents(
  _ScopedPrefixUsagesBuffer buffer,
  PrefixUsages roots,
  IdMap<ReferenceId, DirectReferenceDependencies> directReferenceDependencies,
  IdMap<ConstantId, DirectConstantDependencies> directConstantDependencies,
) {
  buffer.references.addAll(roots.references);
  buffer.constants.addAll(roots.constants);
  buffer.selectorIds.addAll(roots.selectorIds);
  buffer.selectorNames.addAll(roots.selectorNames);

  int referenceIndex = 0;
  int constantIndex = 0;
  while (referenceIndex < buffer.references.length ||
      constantIndex < buffer.constants.length) {
    while (referenceIndex < buffer.references.length) {
      final deps =
          directReferenceDependencies[buffer.references[referenceIndex++]];
      buffer.references.addAll(deps.references);
      buffer.selectorIds.addAll(deps.selectorIds);
      buffer.selectorNames.addAll(deps.dynamicSelectors);
      buffer.constants.addAll(deps.constants);
    }
    while (constantIndex < buffer.constants.length) {
      final deps =
          directConstantDependencies[buffer.constants[constantIndex++]];
      buffer.constants.addAll(deps.constants);
      if (deps.reference case final id?) {
        buffer.references.add(id);
      }
    }
  }

  return buffer.takePrefixUsages();
}

/// Reusable [PrefixUsages] buffer that excludes active DFS ancestors.
///
/// See [_ScopedIdBuffer] for how the exclusion works.
class _ScopedPrefixUsagesBuffer {
  final _ScopedIdBuffer<ReferenceId> references;
  final _ScopedIdBuffer<ConstantId> constants;
  final _ScopedIdBuffer<SelectorId> selectorIds;
  final _ScopedIdBuffer<NameId> selectorNames;

  _ScopedPrefixUsagesBuffer(IdTable idTable)
    : references = _ScopedIdBuffer(idTable.referenceCount),
      constants = _ScopedIdBuffer(idTable.constantCount),
      selectorIds = _ScopedIdBuffer(idTable.selectorCount),
      selectorNames = _ScopedIdBuffer(idTable.nameCount);

  PrefixUsages takePrefixUsages() => PrefixUsages(
    references.takeIdList(),
    constants.takeIdList(),
    selectorIds.takeIdList(),
    selectorNames.takeIdList(),
  );

  void release(PrefixUsages usages) {
    references.release(usages.references);
    constants.release(usages.constants);
    selectorIds.release(usages.selectorIds);
    selectorNames.release(usages.selectorNames);
  }
}

/// Deduplicated buffer of IDs collected for a single dominator node, skipping
/// IDs already owned by active ancestor nodes in the DFS.
///
/// [_owned] holds the IDs of the active ancestors plus the IDs collected so far
/// for the current node. The IDs of a node stay in there after [takeIdList], as
/// the node is an ancestor of the nodes visited next, until they are
/// [release]d when the DFS leaves the node.
class _ScopedIdBuffer<K extends DenseId> {
  final IdSet<K> _owned;
  final _items = IdBuffer<K>();

  _ScopedIdBuffer(int capacity) : _owned = IdSet<K>(capacity);

  @pragma('vm:prefer-inline')
  int get length => _items.length;

  @pragma('vm:prefer-inline')
  K operator [](int index) => _items[index];

  @pragma('vm:prefer-inline')
  void add(K id) {
    if (_owned.add(id)) {
      _items.add(id);
    }
  }

  @pragma('vm:prefer-inline')
  void addAll(IdList<K> ids) {
    for (int i = 0; i < ids.length; ++i) {
      add(ids[i]);
    }
  }

  /// Returns the IDs collected for the current node and starts the next node.
  IdList<K> takeIdList() {
    final ids = _items.toIdList();
    _items.clear();
    return ids;
  }

  void release(IdList<K> ids) => _owned.removeAll(ids);
}

class Vertex extends dom.Vertex<Vertex> {
  final PrefixId? prefixId;
  Vertex({this.prefixId});
}

class Dominators {
  late final DominatorNode<LibraryDependency> root;
  final Map<LibraryDependency, DominatorNode<LibraryDependency>> _nodes;

  Dominators(this.root, this._nodes);

  late final List<DominatorNode<LibraryDependency>> allNodes = _nodes.values
      .toList();

  DominatorNode<LibraryDependency>? nodeFor(LibraryDependency import) =>
      _nodes[import];
}

class DominatorNode<T> {
  final T prefix;
  final DominatorNode<T>? dominator;
  final List<DominatorNode<T>> children = [];
  final int depth;

  DominatorNode(this.prefix, this.dominator)
    : depth = dominator == null ? 0 : 1 + dominator.depth {
    dominator?.children.add(this);
  }

  void visitDFS(
    void Function(DominatorNode<T>) pre, [
    void Function(DominatorNode<T>)? post,
  ]) {
    pre(this);
    for (final child in children) {
      child.visitDFS(pre, post);
    }
    if (post != null) post(this);
  }

  bool strictlyDominates(DominatorNode<T> other) {
    if (this == other) return false;
    if (depth >= other.depth) return false;

    var dom = other.dominator;
    while (dom != null) {
      if (dom == this) return true;
      if (dom.depth == depth) return false;
      dom = dom.dominator;
    }
    return false;
  }

  bool dominates(DominatorNode<T> other) {
    return this == other || strictlyDominates(other);
  }

  DominatorNode<T> commonDominator(DominatorNode<T> right) {
    var left = this;
    if (left == right) return this;

    final leftDepth = left.depth;
    final rightDepth = right.depth;

    if (leftDepth > rightDepth) {
      for (int i = 0; i < (leftDepth - rightDepth); ++i) {
        left = left.dominator!;
      }
    } else if (rightDepth > leftDepth) {
      for (int i = 0; i < (rightDepth - leftDepth); ++i) {
        right = right.dominator!;
      }
    }

    while (left != right) {
      left = left.dominator!;
      right = right.dominator!;
    }
    return left;
  }

  void dump([int indent = 0]) {
    print('${' ' * indent} $prefix');
    for (final child in children) {
      child.dump(indent + 2);
    }
  }
}
