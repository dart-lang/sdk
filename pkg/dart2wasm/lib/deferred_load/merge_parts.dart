// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:kernel/ast.dart';

import 'dominators.dart';
import 'partition.dart';

/// Greedily merges small deferred [Part]s in [partition] into co-used parts
/// while bounding the extra code added to any deferred import.
///
/// Only non-root parts smaller than [minPartSize] (in estimated bytes) are
/// considered for merging, and two parts are merged only if they share at least
/// one deferred import (or one is loaded by a dominator of an import loading
/// the other) and merging them keeps every affected import's cumulative added
/// size within [maxLoadBloatPercent]% of its original size.
Partitioning mergeParts(
  Partitioning partition, {
  required int minPartSize,
  required int maxLoadBloatPercent,
}) {
  if (minPartSize <= 0 || maxLoadBloatPercent <= 0) return partition;

  final sizes = _estimatePartSizes(partition);

  final partToCluster = <Part, _Cluster>{};
  for (final part in partition.parts) {
    if (part.isRoot) continue;
    partToCluster[part] = _Cluster(
      partToCluster.length,
      sizes[part] ?? 0,
      part,
    );
  }

  // Use dominator-pruned load lists (`deferredImportToParts`) so each import's
  // budget reflects only its own incremental download, and merges only charge
  // imports that actually load a part.
  final loadToClusters = <LibraryDependency, Set<_Cluster>>{};
  final remainingBudget = <LibraryDependency, int>{};
  partition.deferredImportToParts.forEach((imp, parts) {
    if (parts.isEmpty) return;
    int totalSize = 0;
    final impClusters = <_Cluster>{};
    for (final part in parts) {
      final cluster = partToCluster[part]!;
      cluster.loads.add(imp);
      impClusters.add(cluster);
      totalSize += cluster.size;
    }
    loadToClusters[imp] = impClusters;
    remainingBudget[imp] = (totalSize * maxLoadBloatPercent) ~/ 100;
  });
  if (remainingBudget.isEmpty) return partition;

  final clusters = partToCluster.values.toList();
  bool merged = false;
  while (true) {
    _Cluster? smallest;
    for (final c in clusters) {
      if (!c.active || c.blocked || c.size >= minPartSize) continue;
      if (smallest == null || c.size < smallest.size) {
        smallest = c;
      }
    }
    if (smallest == null) break;

    final partner = _findBestPartner(
      smallest,
      loadToClusters,
      remainingBudget,
      partition.dominators,
    );
    if (partner == null) {
      smallest.blocked = true;
      continue;
    }

    _mergeCluster(smallest, partner, loadToClusters, remainingBudget);
    merged = true;
  }

  if (!merged) return partition;
  return _rebuildPartitioning(partition, clusters);
}

_Cluster? _findBestPartner(
  _Cluster smallest,
  Map<LibraryDependency, Set<_Cluster>> loadToClusters,
  Map<LibraryDependency, int> remainingBudget,
  Dominators dominators,
) {
  final aLoads = smallest.loads;

  // Consider active clusters that share a load with [smallest] or are loaded
  // by a non-root dominator of one of [smallest]'s loads (so they are already
  // loaded before [smallest]).
  final candidates = <_Cluster>{};
  final visitedLoads = <LibraryDependency>{};
  for (final load in aLoads) {
    var node = dominators.nodeFor(load);
    while (node != null && node != dominators.root) {
      if (!visitedLoads.add(node.prefix)) break;
      final clustersForLoad = loadToClusters[node.prefix];
      if (clustersForLoad != null) {
        for (final candidate in clustersForLoad) {
          if (!identical(candidate, smallest)) {
            candidates.add(candidate);
          }
        }
      }
      node = node.dominator;
    }
  }

  _Cluster? bestPartner;
  int bestCost = -1;
  for (final candidate in candidates) {
    final cost = _mergeCostIfWithinBudget(
      smallest,
      candidate,
      remainingBudget,
      bestCost,
    );
    if (cost == null) continue;

    if (bestPartner != null && cost == bestCost) {
      if (candidate.size > bestPartner.size) continue;
      if (candidate.size == bestPartner.size &&
          candidate.id >= bestPartner.id) {
        continue;
      }
    }

    bestPartner = candidate;
    bestCost = cost;
  }
  return bestPartner;
}

void _mergeCluster(
  _Cluster source,
  _Cluster target,
  Map<LibraryDependency, Set<_Cluster>> loadToClusters,
  Map<LibraryDependency, int> remainingBudget,
) {
  final aLoads = source.loads;
  final aSize = source.size;
  final bLoads = target.loads;
  final bSize = target.size;

  final dominatedInTarget = <LibraryDependency>[];
  for (final load in bLoads) {
    if (aLoads.contains(load)) continue;
    if (source.imports.contains(load)) {
      dominatedInTarget.add(load);
    } else if (aSize > 0) {
      remainingBudget[load] = remainingBudget[load]! - aSize;
    }
  }
  for (final load in dominatedInTarget) {
    bLoads.remove(load);
    loadToClusters[load]!.remove(target);
  }

  for (final load in aLoads) {
    loadToClusters[load]!.remove(source);
    if (target.imports.contains(load)) continue;
    if (bSize > 0) {
      remainingBudget[load] = remainingBudget[load]! - bSize;
    }
    bLoads.add(load);
    loadToClusters[load]!.add(target);
  }
  target.size += aSize;
  target.parts.addAll(source.parts);
  target.imports.addAll(source.imports);
  target.blocked = false;
  source.active = false;
}

Partitioning _rebuildPartitioning(
  Partitioning partition,
  List<_Cluster> clusters,
) {
  final newParts = <Part>[partition.root];
  final oldToNew = <Part, Part>{partition.root: partition.root};
  for (final c in clusters) {
    if (!c.active) continue;
    final newPart = c.parts.length == 1
        ? c.parts.single
        : Part(false, c.imports);
    newParts.add(newPart);
    for (final oldPart in c.parts) {
      oldToNew[oldPart] = newPart;
    }
  }

  Map<K, Part> remap<K>(Map<K, Part> map) => {
    for (final entry in map.entries)
      entry.key: oldToNew[entry.value] ?? entry.value,
  };

  return Partitioning(
    partition.root,
    newParts,
    remap(partition.referenceToPart),
    remap(partition.constantToPart),
    computeDeferredImportToParts(newParts, partition.dominators),
    remap(partition.deferredImportPart),
    partition.dominators,
  );
}

/// Estimates payload size (in approximate Wasm bytes) for each non-root [Part]
/// in [partition] from its Kernel AST references and constants.
Map<Part, int> _estimatePartSizes(Partitioning partition) {
  final sizes = <Part, int>{};
  final estimator = _AstSizeEstimator();

  partition.referenceToPart.forEach((reference, part) {
    if (part.isRoot) return;
    sizes[part] = (sizes[part] ?? 0) + estimator.estimateReference(reference);
  });

  partition.constantToPart.forEach((constant, part) {
    if (part.isRoot) return;
    sizes[part] = (sizes[part] ?? 0) + estimator.estimateConstant(constant);
  });

  return sizes;
}

class _Cluster {
  final int id;
  int size;
  // Unlike the incremental loads, the original import sets also include all
  // imports dominated by a load. Their union preserves this after merging.
  final Set<LibraryDependency> imports;
  final Set<LibraryDependency> loads = {};
  final List<Part> parts;
  bool active = true;
  bool blocked = false;

  _Cluster(this.id, this.size, Part part)
    : imports = {...part.imports},
      parts = [part];
}

class _AstSizeEstimator extends RecursiveVisitor {
  static const int _bytesPerAstNode = 6;
  static const int _procedureBaseBytes = 16;
  static const int _constructorBaseBytes = 16;
  static const int _fieldBaseBytes = 8;
  static const int _defaultReferenceBytes = 16;
  static const int _compoundConstantBaseBytes = 16;
  static const int _constantEntryBytes = 8;
  static const int _mapConstantEntryBytes = 16;
  static const int _primitiveConstantBytes = 8;

  int _nodes = 0;

  int estimateReference(Reference reference) => switch (reference.node) {
    Procedure(:final function) =>
      _procedureBaseBytes + _countTree(function.body) * _bytesPerAstNode,
    Constructor(:final function, :final initializers) =>
      _constructorBaseBytes +
          (_countTree(function.body) +
                  initializers.fold<int>(
                    0,
                    (sum, init) => sum + _countTree(init),
                  )) *
              _bytesPerAstNode,
    Field(:final initializer, :final fieldReference, :final getterReference)
        when reference == fieldReference || reference == getterReference =>
      _fieldBaseBytes + _countTree(initializer) * _bytesPerAstNode,
    Field() => _fieldBaseBytes,
    _ => _defaultReferenceBytes,
  };

  // Nested constants are already separate entries in `constantToPart` (except
  // per-module primitives and short strings), so only estimate the shallow
  // container cost here to avoid double-counting or charging constants that
  // live in other parts.
  int estimateConstant(Constant constant) => switch (constant) {
    StringConstant(:final value) => _compoundConstantBaseBytes + value.length,
    ListConstant(:final entries) || SetConstant(:final entries) =>
      _compoundConstantBaseBytes + _constantEntryBytes * entries.length,
    MapConstant(:final entries) =>
      _compoundConstantBaseBytes + _mapConstantEntryBytes * entries.length,
    InstanceConstant(:final fieldValues) =>
      _compoundConstantBaseBytes + _constantEntryBytes * fieldValues.length,
    RecordConstant(:final positional, :final named) =>
      _compoundConstantBaseBytes +
          _constantEntryBytes * (positional.length + named.length),
    _ => _primitiveConstantBytes,
  };

  int _countTree(TreeNode? node) {
    if (node == null) return 0;
    _nodes = 0;
    node.accept(this);
    return _nodes;
  }

  @override
  void defaultTreeNode(TreeNode node) {
    _nodes++;
    super.defaultTreeNode(node);
  }

  @override
  void defaultDartType(DartType node) {}
}

/// Returns the total added bytes for merging [a] and [b], or `null` if the
/// merge exceeds a load's budget or costs more than the best candidate so far.
int? _mergeCostIfWithinBudget(
  _Cluster a,
  _Cluster b,
  Map<LibraryDependency, int> remainingBudget,
  int bestCost,
) {
  final aLoads = a.loads;
  final aSize = a.size;
  final bLoads = b.loads;
  final bSize = b.size;

  // Even with maximal overlap, each load beyond the other cluster's import
  // count has to pay for that cluster. Keep ties for the size and id checks.
  if (bestCost >= 0 &&
      ((aLoads.length - b.imports.length) * bSize > bestCost ||
          (bLoads.length - a.imports.length) * aSize > bestCost)) {
    return null;
  }

  int cost = 0;
  for (final load in aLoads) {
    if (b.imports.contains(load)) continue;
    if (bSize > remainingBudget[load]!) return null;
    cost += bSize;
    if (bestCost >= 0 && cost > bestCost) return null;
  }
  for (final load in bLoads) {
    if (a.imports.contains(load)) continue;
    if (aSize > remainingBudget[load]!) return null;
    cost += aSize;
    if (bestCost >= 0 && cost > bestCost) return null;
  }
  return cost;
}
