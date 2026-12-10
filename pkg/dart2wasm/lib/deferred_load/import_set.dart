// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:compiler/src/deferred_load/program_split_constraints/builder.dart';
import 'package:kernel/kernel.dart';

import 'id_table.dart';

/// An [ImportSetTransition] is similar to a [SetTransition]
/// except its source and transitions are represented as a single [ImportSet].
class ImportSetTransition {
  /// The [ImportSet] which, if contained in another [ImportSet] means
  /// [transitions] should be applied.
  final ImportSet source;

  /// The [ImportSet] which should be applied if [source] is present in an
  /// [ImportSet].
  final ImportSet transitions;

  ImportSetTransition(this.source, this.transitions);
}

/// A compact lattice representation of import sets and subsets.
///
/// We use a graph of nodes to represent elements of the lattice, but only
/// create new nodes on-demand as they are needed by the deferred loading
/// algorithm.
///
/// The constructions of nodes is carefully done by storing imports in canonical
/// [PrefixId] order. This ensures that we have a unique and canonical
/// representation for each subset.
class ImportSetLattice {
  final IdTable idTable;

  /// Dense map from [PrefixId] to its initial [ImportSet].
  final IdMap<PrefixId, ImportSet?> initialSets;

  /// A list of [ImportSetTransition]s which should be applied to
  /// [ImportSet]s either during [union] or just before finalization.
  final List<ImportSetTransition> importSetTransitions = [];

  /// The canonical instance representing the empty import set.
  final ImportSet emptySet;

  /// The [ImportSet] representing the root output unit.
  late ImportSet _rootSet;
  ImportSet get rootSet {
    assert(_rootSet.part != null);
    return _rootSet;
  }

  ImportSetLattice(this.idTable)
    : initialSets = IdMap<PrefixId, ImportSet?>.filled(
        idTable.prefixCount,
        null,
      ),
      emptySet = _EmptyImportSet(idTable);

  /// Get the smallest [ImportSet] that contains [import]. When
  /// unconstrained, this [ImportSet] is a singleton [ImportSet] containing
  /// only the supplied [PrefixId]. However, when constrained the returned
  /// [ImportSet] may contain multiple [PrefixId]s.
  ImportSet initialSetOf(PrefixId import) =>
      initialSets[import] ??= _singleton(import);

  /// A private method to generate a true singleton [ImportSet] for a given
  /// [PrefixId].
  ImportSet _singleton(PrefixId import) => emptySet._add(import);

  /// A helper method to convert a [Set<LibraryDependency>] to an [ImportSet].
  ImportSet setOfImportsToImportSet(Set<LibraryDependency> setOfImports) {
    final imports = IdList<PrefixId>.sized(setOfImports.length);
    int i = 0;
    for (final import in setOfImports) {
      imports[i++] = idTable.prefixId(import);
    }
    imports.sort();
    var result = emptySet;
    for (int j = 0; j < imports.length; ++j) {
      result = result._add(imports[j]);
    }
    return result;
  }

  /// Builds the [rootSet] which contains transitions for all other deferred
  /// imports as well as [rootImport].
  void buildRootSet(PrefixId rootImport, Part rootPart) {
    _rootSet = setOfImportsToImportSet(rootPart.imports);
    _rootSet.part = rootPart;
    initialSets[rootImport] = _rootSet;
  }

  /// Initializes the [initialSet] map.
  void buildInitialSets(
    Map<LibraryDependency, Set<LibraryDependency>> initialTransitions,
  ) {
    initialTransitions.forEach((import, setOfImports) {
      initialSets[idTable.prefixId(import)] = setOfImportsToImportSet(
        setOfImports,
      );
    });
  }

  /// Builds a list of [ImportSetTransition]s which should be applied
  /// before finalizing [ImportSet]s.
  void buildSetTransitions(
    List<SetTransition<LibraryDependency>> setTransitions,
  ) {
    for (var setTransition in setTransitions) {
      importSetTransitions.add(
        ImportSetTransition(
          setOfImportsToImportSet(setTransition.source),
          setOfImportsToImportSet(setTransition.transitions),
        ),
      );
    }
  }

  /// Get the import set that includes the union of [a] and [b].
  ImportSet union(ImportSet a, ImportSet b) {
    if (a is _EmptyImportSet) return b;
    if (b is _EmptyImportSet) return a;

    // Create the union by merging the imports in canonical order. The sets are
    // basically lists linked by the `_previous` field in reverse order. We do a
    // merge-like scan 'backwards' removing the biggest element until we hit an
    // empty set or a common prefix, and the add the 'merge-sorted' elements
    // back onto the prefix.
    ImportSet result;
    // 'removed' imports in decreasing canonical order.
    List<PrefixId> imports = [];

    while (true) {
      if (a is! _NonEmptyImportSet) {
        result = b;
        break;
      }
      if (b is! _NonEmptyImportSet || identical(a, b)) {
        result = a;
        break;
      }
      if (a._import.index > b._import.index) {
        imports.add(a._import);
        a = a._previous;
      } else if (b._import.index > a._import.index) {
        imports.add(b._import);
        b = b._previous;
      } else {
        assert(a._import == b._import);
        imports.add(a._import);
        a = a._previous;
        b = b._previous;
      }
    }

    // Add merged elements back in reverse order. It is tempting to pop them off
    // with `removeLast()` but that causes measurable shrinking reallocations.
    for (int i = imports.length - 1; i >= 0; i--) {
      result = result._add(imports[i]);
    }
    return result;
  }

  /// Computes a map of transitions, such that the key of every entry in the map
  /// should be replaced with the value.
  Map<ImportSet, ImportSet> computeFinalTransitions(Set<ImportSet> imports) {
    var finalTransitions = <ImportSet, ImportSet>{};
    var allCandidateTransitions = <ImportSet, Set<ImportSetTransition>>{};
    bool process(ImportSet originalImportSet) {
      // If we've already got [finalTransitions] for this [originalImportSet],
      // i.e. if we've processed it before, we use the processed [ImportSet] for
      // the next iteration.
      var importSet = finalTransitions[originalImportSet] ?? originalImportSet;
      var appliedTransitions = <ImportSetTransition>[];

      // Try and apply any [ImportSetTransition]s that have not yet been
      // applied to this [ImportSet].
      var candidateTransitions = allCandidateTransitions[originalImportSet]!;
      for (var transition in candidateTransitions) {
        if (originalImportSet.containsAll(transition.source)) {
          importSet = union(importSet, transition.transitions);
          appliedTransitions.add(transition);
        }
      }

      // Update [finalTransitions] and remove any applied transitions from
      // [candidateTransitions] so that they will not be applied again.
      finalTransitions[originalImportSet] = importSet;
      candidateTransitions.removeAll(appliedTransitions);
      return appliedTransitions.isNotEmpty;
    }

    for (var import in imports) {
      allCandidateTransitions[import] = importSetTransitions.toSet();
    }

    // Determine any final transitions.
    // Note: We have to keep running this algorithm until we reach a fixed
    // point.
    var hasChanges = true;
    do {
      hasChanges = false;
      for (var import in imports) {
        hasChanges |= process(import);
      }
    } while (hasChanges);
    return finalTransitions;
  }
}

/// A canonical set of deferred imports.
abstract class ImportSet {
  final IdTable _idTable;

  /// Links to other import sets in the lattice by adding one import.
  final Map<PrefixId, _NonEmptyImportSet> _transitions = {};

  /// The output unit corresponding to this set of imports, if any.
  Part? part;

  ImportSet._(this._idTable);

  int get length;

  /// Returns an iterable over the imports in this set in canonical order.
  Iterable<PrefixId> _collectImports() {
    List<PrefixId> result = [];
    ImportSet current = this;
    while (current is _NonEmptyImportSet) {
      result.add(current._import);
      current = current._previous;
    }
    assert(result.length == length);
    return result.reversed;
  }

  /// Returns true if this [ImportSet] contains all of [other].
  bool containsAll(ImportSet other) {
    var current = this;
    while (true) {
      if (other is! _NonEmptyImportSet) return true;
      if (current is! _NonEmptyImportSet) return false;

      if (current._import.index > other._import.index) {
        current = current._previous;
      } else if (other._import.index > current._import.index) {
        return false;
      } else {
        assert(current._import.index == other._import.index);
        current = current._previous;
        other = other._previous;
      }
    }
  }

  /// Create an import set that adds [import] to all the imports on this set.
  /// This assumes that import's canonical order comes after all imports in
  /// this current set. This should only be called from [ImportSetLattice],
  /// since it is where we preserve this invariant.
  ImportSet _add(PrefixId import) {
    var self = this;
    assert(self is! _NonEmptyImportSet || import.index > self._import.index);
    return _transitions[import] ??= _NonEmptyImportSet(
      import,
      this,
      length + 1,
    );
  }

  @override
  String toString() {
    StringBuffer sb = StringBuffer();
    sb.write('ImportSet(size: $length, ');
    for (var import in _collectImports()) {
      sb.write('${_idTable.prefix(import).name} ');
    }
    sb.write(')');
    return '$sb';
  }

  /// Converts an [ImportSet] to a [Set<LibraryDependency>].
  /// Note: Not for performance sensitive code.
  Set<LibraryDependency> toSet() =>
      _collectImports().map(_idTable.prefix).toSet();
}

class _NonEmptyImportSet extends ImportSet {
  /// Last element added to set.
  ///
  /// This set comprises [_import] appended onto [_previous]. *Note*: [_import]
  /// is the last element in the set in the canonical order imposed by
  /// [ImportSetLattice].
  final PrefixId _import;

  /// The set containing all previous elements.
  final ImportSet _previous;

  @override
  final int length;

  _NonEmptyImportSet(this._import, this._previous, this.length)
    : super._(_previous._idTable);
}

class _EmptyImportSet extends ImportSet {
  _EmptyImportSet(super.idTable) : super._();

  @override
  int get length => 0;
}

class Part {
  /// Whether this [Part] contains the roots.
  final bool isRoot;

  /// The deferred imports that use the elements in this output unit.
  final Set<LibraryDependency> imports;

  Part(this.isRoot, this.imports);
}
