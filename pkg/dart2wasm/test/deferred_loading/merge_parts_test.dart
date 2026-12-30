// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dart2wasm/compiler_options.dart';
import 'package:dart2wasm/deferred_load/merge_parts.dart';
import 'package:dart2wasm/deferred_load/partition.dart';
import 'package:dart2wasm/deferred_loading.dart';
import 'package:dart2wasm/modules.dart';
import 'package:dart2wasm/translator.dart' show TranslatorOptions;
import 'package:dart2wasm/util.dart';
import 'package:expect/expect.dart';
import 'package:kernel/ast.dart';
import 'package:kernel/binary/ast_from_binary.dart';
import 'package:kernel/class_hierarchy.dart';
import 'package:kernel/core_types.dart';

import '../util.dart';

final String _sdkRoot = Platform.script.resolve('../../../..').toFilePath();

/// Const string building blocks so test programs can give each deferred part
/// a distinct, predictable estimated size via unique prefixed strings.
const String _sizeDecls = r'''
const _s10 = '0123456789';
const _s100 =
    '$_s10$_s10$_s10$_s10$_s10$_s10$_s10$_s10$_s10$_s10';
const _s1k =
    '$_s100$_s100$_s100$_s100$_s100$_s100$_s100$_s100$_s100$_s100';
const _s10k =
    '$_s1k$_s1k$_s1k$_s1k$_s1k$_s1k$_s1k$_s1k$_s1k$_s1k';
const _s100k =
    '$_s10k$_s10k$_s10k$_s10k$_s10k$_s10k$_s10k$_s10k$_s10k$_s10k';
''';

class _PartitionView {
  final Partitioning partitioning;

  _PartitionView(this.partitioning);

  List<Part> get deferredParts =>
      partitioning.parts.where((p) => !p.isRoot).toList();

  Part partOf(String methodName) {
    for (final entry in partitioning.referenceToPart.entries) {
      final node = entry.key.node;
      if (node is Procedure && node.name.text == methodName) {
        return entry.value;
      }
    }
    throw StateError('Method $methodName not found in partitioning');
  }

  Part partOfConstListWith(String firstElement) {
    for (final entry in partitioning.constantToPart.entries) {
      final constant = entry.key;
      if (constant is ListConstant &&
          constant.entries.isNotEmpty &&
          constant.entries.first is StringConstant &&
          (constant.entries.first as StringConstant).value == firstElement) {
        return entry.value;
      }
    }
    throw StateError('ListConstant("$firstElement") not found in partitioning');
  }

  Set<Part> loadList(String prefix) {
    for (final entry in partitioning.deferredImportToParts.entries) {
      if (entry.key.name == prefix) return entry.value;
    }
    throw StateError('Deferred import $prefix not found in partitioning');
  }

  Set<String> importNames(Part part) =>
      part.imports.map((dep) => dep.name!).toSet();
}

/// Compiles [source] through CFE + TFA and runs [partitionAppplication],
/// returning the raw pre-merge [Partitioning].
Future<Partitioning> _partitionSource(String source) async {
  late Partitioning result;
  await withTempDir((tempDir) async {
    final mainFile = '$tempDir/main.dart';
    final outDill = '$tempDir/out.dill';
    File(mainFile).writeAsStringSync(source);

    final process = await Process.run('/usr/bin/env', [
      'bash',
      '$_sdkRoot/pkg/dart2wasm/tool/compile_benchmark',
      '--enable-asserts',
      '--compiler-asserts',
      '--phases=cfe,tfa',
      '--enable-deferred-loading',
      '--extra-compiler-option=--enable-experimental-wasm-interop',
      '-o',
      outDill,
      mainFile,
    ]);
    if (process.exitCode != 0) {
      Expect.fail(
        'Failed to compile test program:\n'
        'stdout:\n${process.stdout}\n'
        'stderr:\n${process.stderr}',
      );
    }

    final component = createEmptyComponent();
    BinaryBuilderWithMetadata(File(outDill).readAsBytesSync())
        .readComponent(component);
    final coreTypes = CoreTypes(component);
    final loadingMap = DeferredModuleLoadingMap.fromComponent(component);
    component.accept(DeferredLoadingLowering(coreTypes, loadingMap));

    final classHierarchy =
        ClassHierarchy(component, coreTypes) as ClosedWorldClassHierarchy;
    result = partitionAppplication(
      coreTypes,
      component,
      classHierarchy,
      true,
      loadingMap,
      findWasmRoots(coreTypes, component),
      translatorOptions: TranslatorOptions(),
    );
  });
  return result;
}

/// A tiny part used only by `a` merges into a large part shared by `a` and `b`
/// when doing so stays within `b`'s 5% bloat budget. Disabling either knob
/// returns the original partitioning untouched.
Future<void> testMergesSmallCoUsedPartWithinBudget() async {
  final raw = await _partitionSource('''
import '' deferred as a;
import '' deferred as b;

$_sizeDecls

Future<void> main() async {
  print('');
  await a.loadLibrary();
  a.onlyA();
  a.sharedAB();
  await b.loadLibrary();
  b.onlyB();
  b.sharedAB();
}

void onlyA() => print(const ['tiny-only-a']);
void onlyB() => print('B\$_s10k');
void sharedAB() => print('AB\$_s10k');
''');

  final rawView = _PartitionView(raw);
  Expect.equals(3, rawView.deferredParts.length);
  Expect.notEquals(rawView.partOf('onlyA'), rawView.partOf('sharedAB'));

  // Disabled flags return the original partitioning.
  Expect.identical(
    raw,
    mergeParts(raw, minPartSize: 0, maxLoadBloatPercent: 5),
  );
  Expect.identical(
    raw,
    mergeParts(raw, minPartSize: 4096, maxLoadBloatPercent: 0),
  );

  // `onlyA` (~100 B) fits in `b`'s 5% budget (~1000 B of 20 KB) and merges into
  // `sharedAB` ({a, b}). `onlyB` (10 KB) remains separate.
  final merged = mergeParts(raw, minPartSize: 4096, maxLoadBloatPercent: 5);
  final view = _PartitionView(merged);
  Expect.identical(raw.root, merged.root);
  Expect.equals(2, view.deferredParts.length);

  final mergedPart = view.partOf('onlyA');
  Expect.identical(mergedPart, view.partOf('sharedAB'));
  Expect.identical(mergedPart, view.partOfConstListWith('tiny-only-a'));
  Expect.notEquals(mergedPart, view.partOf('onlyB'));
  Expect.setEquals({'a', 'b'}, view.importNames(mergedPart));
  Expect.setEquals({mergedPart}, view.loadList('a'));
  Expect.setEquals({view.partOf('onlyB'), mergedPart}, view.loadList('b'));
}

Future<void> testEqualCostPrefersSmallerPartner() async {
  final raw = await _partitionSource('''
import '' deferred as a;
import '' deferred as b;
import '' deferred as c;

$_sizeDecls

Future<void> main() async {
  await a.loadLibrary();
  a.onlyA();
  a.sharedAB();
  a.sharedAC();
  await b.loadLibrary();
  b.sharedAB();
  await c.loadLibrary();
  c.sharedAC();
}

void onlyA() => print('tiny');
void sharedAB() => print('AB\$_s10k\$_s10k');
void sharedAC() => print('AC\$_s10k');
''');

  // Either partner adds `onlyA` to one load. Visit the smaller partner last
  // so it can only win if the cost cutoff allows ties.
  final rawView = _PartitionView(raw);
  final smaller = rawView.partOf('sharedAC');
  rawView.loadList('a')
    ..remove(smaller)
    ..add(smaller);

  final merged = mergeParts(raw, minPartSize: 4096, maxLoadBloatPercent: 5);
  final view = _PartitionView(merged);
  Expect.identical(view.partOf('onlyA'), view.partOf('sharedAC'));
  Expect.notEquals(view.partOf('onlyA'), view.partOf('sharedAB'));
}

/// Small parts that share no deferred import must never be merged, even with a
/// generous size threshold and bloat budget.
Future<void> testDoesNotMergeDisjointParts() async {
  final raw = await _partitionSource('''
import '' deferred as a;
import '' deferred as b;

Future<void> main() async {
  await a.loadLibrary();
  a.onlyA();
  await b.loadLibrary();
  b.onlyB();
}

void onlyA() => print('a');
void onlyB() => print('b');
''');

  final merged = mergeParts(raw, minPartSize: 4096, maxLoadBloatPercent: 100);
  final view = _PartitionView(merged);
  Expect.equals(2, view.deferredParts.length);
  Expect.notEquals(view.partOf('onlyA'), view.partOf('onlyB'));
}

/// Cumulative bloat across multiple merges is enforced per deferred import.
Future<void> testRespectsCumulativeBloatBudget() async {
  // `b` only loads `sharedAll` (~10 KB), giving it a 5% budget of ~500 B.
  // Three mutually disjoint ~200 B parts (`small1` for {c1}, `small2` for {c2},
  // `small3` for {c3}) can only merge into `sharedAll`, each adding ~200 B to
  // `b`: two fit (~400 B <= ~500 B), while the third (~600 B > ~500 B) stays
  // separate.
  final raw = await _partitionSource('''
import '' deferred as b;
import '' deferred as c1;
import '' deferred as c2;
import '' deferred as c3;

$_sizeDecls

Future<void> main() async {
  print('');
  await b.loadLibrary();
  b.sharedAll();
  await c1.loadLibrary();
  c1.sharedAll();
  c1.small1();
  await c2.loadLibrary();
  c2.sharedAll();
  c2.small2();
  await c3.loadLibrary();
  c3.sharedAll();
  c3.small3();
}

void sharedAll() => print('ALL\$_s10k');
void small1() => print('1\$_s100\$_s10\$_s10\$_s10\$_s10\$_s10');
void small2() => print('2\$_s100\$_s10\$_s10\$_s10\$_s10\$_s10');
void small3() => print('3\$_s100\$_s10\$_s10\$_s10\$_s10\$_s10');
''');

  final rawView = _PartitionView(raw);
  Expect.equals(4, rawView.deferredParts.length);
  final sharedRaw = rawView.partOf('sharedAll');
  Expect.notEquals(sharedRaw, rawView.partOf('small1'));
  Expect.notEquals(sharedRaw, rawView.partOf('small2'));
  Expect.notEquals(sharedRaw, rawView.partOf('small3'));

  final merged = mergeParts(raw, minPartSize: 4096, maxLoadBloatPercent: 5);
  final view = _PartitionView(merged);
  Expect.equals(2, view.deferredParts.length);
  final sharedMerged = view.partOf('sharedAll');
  final mergedIntoShared = [
    view.partOf('small1'),
    view.partOf('small2'),
    view.partOf('small3'),
  ].where((p) => identical(p, sharedMerged)).length;
  Expect.equals(2, mergedIntoShared);
}

/// When a part loaded by a dominated import merges into a part loaded by its
/// dominator, the dominated import is not charged for the dominator's part and
/// dominator pruning removes the merged part from the child's load list.
Future<void> testDominatorPruningAfterMerge() async {
  final raw = await _partitionSource('''
import '' deferred as parent;
import '' deferred as child;
import '' deferred as other;

$_sizeDecls

Future<void> main() async {
  print('');
  await parent.loadLibrary();
  await parent.runParent();
  await other.loadLibrary();
  other.runOther();
}

Future<void> runParent() async {
  parentAndOther();
  await child.loadLibrary();
  child.runChild();
}

void runChild() {
  childOnly1k();
  childAndOtherSmall();
}

void runOther() {
  parentAndOther();
  childAndOtherSmall();
}

void parentAndOther() => print('PO\$_s10k');
void childAndOtherSmall() => print('tiny-co');
void childOnly1k() => print('C1\$_s1k');
''');

  final rawView = _PartitionView(raw);
  Expect.notEquals(
    rawView.partOf('parentAndOther'),
    rawView.partOf('childAndOtherSmall'),
  );

  // `child`'s own budget (~5% of 1 KB = ~50 B) is far smaller than
  // `parentAndOther` (~10 KB), but `parent` dominates `child` so `child` is
  // not charged for `parentAndOther`. Only `parent` pays for
  // `childAndOtherSmall` (~100 B <= ~500 B).
  final merged = mergeParts(raw, minPartSize: 4096, maxLoadBloatPercent: 5);
  final view = _PartitionView(merged);

  final mergedPart = view.partOf('parentAndOther');
  Expect.identical(mergedPart, view.partOf('childAndOtherSmall'));
  Expect.isTrue(view.loadList('parent').contains(mergedPart));
  // Because `parent` dominates `child`, `child`'s load list is pruned of
  // `mergedPart` and only contains `child`'s own remaining part.
  Expect.isFalse(view.loadList('child').contains(mergedPart));
  Expect.isTrue(view.loadList('child').contains(view.partOf('childOnly1k')));
}

/// A tiny part used only by a dominated child import can merge into a
/// dominating parent's part within the parent's budget, pruning the child's
/// load list to empty.
Future<void> testDominatedChildMergesIntoDominatingParent() async {
  final raw = await _partitionSource('''
import '' deferred as parent;
import '' deferred as child;

$_sizeDecls

Future<void> main() async {
  print('');
  await parent.loadLibrary();
  await parent.runParent();
}

Future<void> runParent() async {
  parentBig();
  await child.loadLibrary();
  child.childSmall();
}

void parentBig() => print('PB\$_s10k');
void childSmall() => print('tiny-child');
''');

  final rawView = _PartitionView(raw);
  Expect.equals(2, rawView.deferredParts.length);
  Expect.notEquals(rawView.partOf('parentBig'), rawView.partOf('childSmall'));

  final merged = mergeParts(raw, minPartSize: 4096, maxLoadBloatPercent: 5);
  final view = _PartitionView(merged);
  Expect.equals(1, view.deferredParts.length);

  final mergedPart = view.partOf('parentBig');
  Expect.identical(mergedPart, view.partOf('childSmall'));
  Expect.setEquals({mergedPart}, view.loadList('parent'));
  Expect.isTrue(view.loadList('child').isEmpty);
}

void testOptionValidation() {
  WasmCompilerOptions makeOptions({
    bool enableDeferredLoading = true,
    int? minDeferredModuleSize,
    int? maxDeferredModuleBloatPercent,
  }) {
    final options = WasmCompilerOptions(
      mainUri: Uri.file('main.dart'),
      outputFile: 'out.wasm',
    );
    options.translatorOptions
      ..enableDeferredLoading = enableDeferredLoading
      ..minDeferredModuleSize = minDeferredModuleSize
      ..maxDeferredModuleBloatPercentOverride = maxDeferredModuleBloatPercent;
    return options;
  }

  // Valid configurations.
  makeOptions(enableDeferredLoading: false).validate();
  makeOptions(
    minDeferredModuleSize: 0,
    maxDeferredModuleBloatPercent: 0,
  ).validate();
  makeOptions(
    minDeferredModuleSize: 8192,
    maxDeferredModuleBloatPercent: 5,
  ).validate();

  // Rejected when deferred loading is disabled.
  Expect.throwsArgumentError(
    () => makeOptions(
      enableDeferredLoading: false,
      minDeferredModuleSize: 8192,
    ).validate(),
  );
  Expect.throwsArgumentError(
    () => makeOptions(
      enableDeferredLoading: false,
      maxDeferredModuleBloatPercent: 5,
    ).validate(),
  );

  // Rejected on negative values.
  Expect.throwsArgumentError(
    () => makeOptions(minDeferredModuleSize: -1).validate(),
  );
  Expect.throwsArgumentError(
    () => makeOptions(maxDeferredModuleBloatPercent: -1).validate(),
  );
}

/// A dominated import's bloat budget is computed from its own incremental
/// (dominator-pruned) load size, not including large parts already loaded by
/// its dominator.
Future<void> testDominatedChildUsesOwnDeltaBudget() async {
  final raw = await _partitionSource('''
import '' deferred as parent;
import '' deferred as child;
import '' deferred as other;

$_sizeDecls

Future<void> main() async {
  print('');
  await parent.loadLibrary();
  await parent.runParent();
  await other.loadLibrary();
  other.runOther();
}

Future<void> runParent() async {
  parentAndChildHuge();
  await child.loadLibrary();
  child.runChild();
}

void runChild() {
  parentAndChildHuge();
  childAndOther1k();
}

void runOther() {
  childAndOther1k();
  other500b();
}

void parentAndChildHuge() => print('PC\$_s100k');
void childAndOther1k() => print('CO\$_s1k');
void other500b() => print('O\$_s100\$_s100\$_s100\$_s100\$_s100');
''');

  final rawView = _PartitionView(raw);
  Expect.notEquals(
    rawView.partOf('other500b'),
    rawView.partOf('childAndOther1k'),
  );

  // `child` only incrementally downloads `childAndOther1k` (~1 KB -> 5% budget
  // is ~50 B), because `parent` already loaded `parentAndChildHuge` (100 KB).
  // `other500b` (~500 B) must therefore NOT merge into `childAndOther1k`.
  final merged = mergeParts(raw, minPartSize: 4096, maxLoadBloatPercent: 5);
  final view = _PartitionView(merged);
  Expect.notEquals(view.partOf('other500b'), view.partOf('childAndOther1k'));
}

Future<void> main() async {
  testOptionValidation();
  await testMergesSmallCoUsedPartWithinBudget();
  await testEqualCostPrefersSmallerPartner();
  await testDoesNotMergeDisjointParts();
  await testRespectsCumulativeBloatBudget();
  await testDominatorPruningAfterMerge();
  await testDominatedChildMergesIntoDominatingParent();
  await testDominatedChildUsesOwnDeltaBudget();
}
