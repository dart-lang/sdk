// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:debug_info/debug_info.dart';
import 'package:expect/expect.dart';
import 'package:source_maps/parser.dart';

void main() {
  testMappingsOnly();
  testWithoutScopes();
  testEmitSourceMapJson();
  testSourceMetadataAndTreeShaking();
  testSingleAndSiblingScopes();
  testNestedScopesAndLca();
  testInlinedCallSites();
  testNestedInliningAndBlocks();
  testScopeOverlapValidation();
  testZeroWidthScopeBeforeRange(pointFirst: true);
  testZeroWidthScopeBeforeRange(pointFirst: false);
  testProgramNames();
  testProgramSources();
  testProgramScopes();
  testMultiFunctionAndContiguousScopes();
}

/// Builds a single-function module from [_builder] when associating is done.
class _BuildWhenDone {
  final DebugInfoProgram _program;
  final DebugInfoFunctionBuilder _builder;

  _BuildWhenDone(this._program, this._builder);

  void associate(int fileOffset, DebugInfoContext? context) {
    _builder.setContext(fileOffset, context ?? _builder.rootContext);
  }

  AssociatedDebugInfoModule done() {
    final moduleBuilder = DebugInfoModuleBuilder(_program);
    final fn = _builder.build();
    if (fn != null) moduleBuilder.addFunction(0, fn);
    return moduleBuilder.build();
  }
}

/// A zero-width scope at the start of an unrelated scope precedes it as a
/// sibling, like the setter of a late field at the identifier and the getter
/// covering the declaration.
void testZeroWidthScopeBeforeRange({required bool pointFirst}) {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;
  final source = program.sourceFor(Uri.parse('late.dart'));

  Scope build(String name, int endColumn) =>
      (program.scopeBuilder(source)
            ..setName(name)
            ..setIsStackFrame(true)
            ..setPositions(10, 2, 10, endColumn))
          .build();
  final Scope getter;
  final Scope setter;
  if (pointFirst) {
    setter = build('x=', 2);
    getter = build('x', 20);
  } else {
    getter = build('x', 20);
    setter = build('x=', 2);
  }

  final module = _BuildWhenDone(program, builder);
  module.associate(0, root.inScope(getter).atPosition(10, 2));
  module.associate(10, null);
  module.associate(20, root.inScope(setter).atPosition(10, 2));
  module.associate(30, null);
  final associated = module.done();

  final map = associated.toSourceMapJson();
  Expect.listEquals(['x', 'x='], map['names'] as List);
  // Scopes:
  //   setter start: B, flags=5 -> F, line=10 -> K, col=2 -> C, name=+1 -> C
  //   setter end:   C, lineDelta=0 -> A, colDelta=0 -> A
  //   getter start: B, flags=5 -> F, lineDelta=0 -> A, colDelta=0 -> A,
  //                 name=-1 -> D
  //   getter end:   C, lineDelta=0 -> A, colDelta=18 -> S
  Expect.listEquals(['BFKCC,CAA,BFAAD,CAS'], map['scopes'] as List);
}

/// Without scopes, the source map has the same mappings, and no scopes, ranges
/// or names that only scopes use.
void testWithoutScopes() {
  Map<String, Object?> emit({required bool includeScopes}) {
    final program = DebugInfoProgram();
    final builder = DebugInfoFunctionBuilder(program);
    final root = builder.rootContext;
    final source = program.sourceFor(Uri.parse('a.dart'));
    final scope =
        (program.scopeBuilder(source)
              ..setName('f')
              ..setIsStackFrame(true)
              ..setPositions(1, 0, 3, 1))
            .build();
    final module = _BuildWhenDone(program, builder);
    // The position has no source of its own, so it has that of the scope.
    module.associate(0, root.inScope(scope).atPosition(2, 2, 'g'));
    module.associate(10, null);
    final associated = module.done();
    return associated.toSourceMapJson(includeScopes: includeScopes);
  }

  final withScopes = emit(includeScopes: true);
  final withoutScopes = emit(includeScopes: false);
  Expect.isTrue(withScopes.containsKey('scopes'));
  Expect.isTrue(withScopes.containsKey('ranges'));
  Expect.isFalse(withoutScopes.containsKey('scopes'));
  Expect.isFalse(withoutScopes.containsKey('ranges'));
  Expect.listEquals(['a.dart'], withoutScopes['sources'] as List);
  Expect.equals(withScopes['mappings'], withoutScopes['mappings']);
  Expect.listEquals(['g', 'f'], withScopes['names'] as List);
  Expect.listEquals(['g'], withoutScopes['names'] as List);
}

/// `emitSourceMapJson` writes the JSON encoding of `toSourceMapJson` to the
/// provided [StringSink].
void testEmitSourceMapJson() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;
  final source = program.sourceFor(Uri.parse('a.dart'));
  final scope =
      (program.scopeBuilder(source)
            ..setName('f')
            ..setIsStackFrame(true)
            ..setPositions(1, 0, 3, 1))
          .build();
  final module = _BuildWhenDone(program, builder);
  module.associate(0, root.inScope(scope).atPosition(2, 2, 'g'));
  module.associate(10, null);
  final associated = module.done();

  for (final includeScopes in [true, false]) {
    final sink = StringBuffer();
    associated.emitSourceMapJson(sink, includeScopes: includeScopes);
    Expect.equals(
      jsonEncode(associated.toSourceMapJson(includeScopes: includeScopes)),
      sink.toString(),
    );
  }
}

void testMappingsOnly() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;

  final source1 = program.sourceFor(Uri.parse('a.dart'));
  final source2 = program.sourceFor(Uri.parse('b.dart'));
  // Unused source should be omitted from the emitted source map.
  program.sourceFor(Uri.parse('unused.dart'));

  final c1 = root.atSource(source1);
  final c2 = root.atSource(source2);

  final module = _BuildWhenDone(program, builder);
  // Leading none and unmapped entries before any mapped position produce no
  // redundant unmapped segments.
  module.associate(0, null);
  module.associate(4, root.unmapped());

  // Mapped position in a.dart at 10:2.
  final pos1 = c1.atPosition(10, 2);
  module.associate(10, pos1);
  // Consecutive identical mapping at offset 14 is deduplicated.
  module.associate(14, pos1);

  // Named position in b.dart at 20:4 with name 'fn'.
  module.associate(20, c2.atPosition(20, 4, 'fn'));
  // Position in b.dart at 20:8 without name: does not inherit 'fn'.
  module.associate(25, c2.atPosition(20, 8));

  // Transition to unmapped, followed by redundant none that is deduplicated.
  module.associate(30, root.unmapped());
  module.associate(35, null);

  final associated = module.done();

  final map = associated.toSourceMapJson();
  Expect.equals(3, map['version']);
  Expect.listEquals(['a.dart', 'b.dart'], map['sources'] as List);
  Expect.listEquals(['fn'], map['names'] as List);
  Expect.isFalse(map.containsKey('sourcesContent'));
  Expect.isFalse(map.containsKey('ignoreList'));
  Expect.isFalse(map.containsKey('scopes'));
  Expect.isFalse(map.containsKey('ranges'));

  // Verify decoded mappings via package:source_maps.
  final parsed = SingleMapping.fromJson(map.cast<String, dynamic>());
  final entries = parsed.lines.single.entries;
  Expect.equals(4, entries.length);

  Expect.equals(10, entries[0].column);
  Expect.equals(0, entries[0].sourceUrlId);
  Expect.equals(10, entries[0].sourceLine);
  Expect.equals(2, entries[0].sourceColumn);
  Expect.isNull(entries[0].sourceNameId);

  Expect.equals(20, entries[1].column);
  Expect.equals(1, entries[1].sourceUrlId);
  Expect.equals(20, entries[1].sourceLine);
  Expect.equals(4, entries[1].sourceColumn);
  Expect.equals(0, entries[1].sourceNameId);

  Expect.equals(25, entries[2].column);
  Expect.equals(1, entries[2].sourceUrlId);
  Expect.equals(20, entries[2].sourceLine);
  Expect.equals(8, entries[2].sourceColumn);
  Expect.isNull(entries[2].sourceNameId);

  Expect.equals(30, entries[3].column);
  Expect.isNull(entries[3].sourceUrlId);
}

/// The `sourcesContent` and `ignoreList` fields describe the live sources, so a
/// source that no handle refers to does not shift the indices of the others.
void testSourceMetadataAndTreeShaking() {
  final program = DebugInfoProgram(
    sourceInfoForUri: (Uri fileUri) => switch (fileUri.path) {
      'lib.dart' => (content: 'void main() {}', ignored: false),
      'dead.dart' => (content: 'void dead() {}', ignored: true),
      _ => (content: null, ignored: true),
    },
  );
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;

  final source1 = program.sourceFor(Uri.parse('lib.dart'));
  program.sourceFor(Uri.parse('dead.dart'));
  final source2 = program.sourceFor(Uri.parse('gen.dart'));

  final module = _BuildWhenDone(program, builder);
  module.associate(0, root.atSource(source1).atPosition(0, 0));
  module.associate(10, root.atSource(source2).atPosition(1, 0));
  final associated = module.done();

  final map = associated.toSourceMapJson();
  Expect.listEquals(['lib.dart', 'gen.dart'], map['sources'] as List);
  Expect.listEquals(['void main() {}', null], map['sourcesContent'] as List);
  Expect.listEquals([1], map['ignoreList'] as List);
}

void testSingleAndSiblingScopes() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;
  final source = program.sourceFor(Uri.parse('file1.dart'));

  // Create scopes out of textual order to verify that emit sorts them.
  final scopeBar =
      (program.scopeBuilder(source)
            ..setName('bar')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(30, 0, 40, 0))
          .build();

  final scopeFoo =
      (program.scopeBuilder(source)
            ..setName('foo')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 20, 0))
          .build();

  // Unused scope should be tree-shaken.
  (program.scopeBuilder(source)
        ..setName('unused')
        ..setKind('Function')
        ..setIsStackFrame(true)
        ..setPositions(50, 0, 60, 0))
      .build();

  final module = _BuildWhenDone(program, builder);
  module.associate(100, root.inScope(scopeFoo).atPosition(12, 4));
  module.associate(120, null);
  module.associate(200, root.inScope(scopeBar).atPosition(32, 4));
  module.associate(230, null);
  final associated = module.done();

  final map = associated.toSourceMapJson();
  Expect.listEquals(['foo', 'Function', 'bar'], map['names'] as List);

  // Scope 0 is foo at 10:0..20:0:
  //   Start: B, flags=7 -> H, line=10 -> K, col=0 -> A, name=0 -> A, kind=1 -> C
  //   End:   C, lineDelta=10 -> K, col=0 -> A
  // Scope 1 is bar at 30:0..40:0:
  //   Start: B, flags=7 -> H, lineDelta=10 -> K, col=0 -> A, nameDelta=+2 -> E, kindDelta=0 -> A
  //   End:   C, lineDelta=10 -> K, col=0 -> A
  Expect.listEquals(['BHKAAC,CKA,BHKAEA,CKA'], map['scopes'] as List);

  // Ranges:
  //   100..120 in scope 0: E, flags=6 -> G, col=100 -> kD, src=0 -> A, scope=0 -> A; F, colDelta=20 -> U
  //   200..230 in scope 1: E, flags=6 -> G, colDelta=80 -> wC, srcDelta=0 -> A, scopeDelta=+1 -> C; F, colDelta=30 -> e
  Expect.listEquals(['EGkDAA,FU,EGwCAC,Fe'], map['ranges'] as List);
}

void testNestedScopesAndLca() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;
  final source = program.sourceFor(Uri.parse('nested.dart'));

  final outerScope =
      (program.scopeBuilder(source)
            ..setName('outer')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 50, 0))
          .build();

  final blockScope =
      (program.childScopeBuilder(outerScope)
            ..setKind('Block')
            ..setIsStackFrame(false)
            ..setPositions(15, 2, 30, 4))
          .build();

  final outerCtx = root.inScope(outerScope);
  final blockCtx = outerCtx.inScope(blockScope);

  final module = _BuildWhenDone(program, builder);
  // Enter outerScope at 10.
  module.associate(10, outerCtx.atPosition(12, 2));
  // Enter blockScope at 20; outerScope remains open via LCA.
  module.associate(20, blockCtx.atPosition(16, 4));
  // Unmapped region inside blockScope at 25; both scopes remain open.
  module.associate(25, blockCtx.unmapped());
  // Mapped again inside blockScope at 30; both scopes remain open.
  module.associate(30, blockCtx.atPosition(18, 4));
  // Return to outerScope at 40; only blockScope closes.
  module.associate(40, outerCtx.atPosition(35, 2));
  // End of function at 50; outerScope closes.
  module.associate(50, null);
  final associated = module.done();

  final map = associated.toSourceMapJson();
  Expect.listEquals(['outer', 'Function', 'Block'], map['names'] as List);

  // Scopes tree for nested.dart:
  //   outerStart: B, flags=7 -> H, line=10 -> K, col=0 -> A, name=0 -> A, kind=1 -> C
  //   blockStart: B, flags=2 -> C, lineDelta=5 -> F, col=2 -> C, kindDelta=+1 -> C
  //   blockEnd:   C, lineDelta=15 -> P, col=4 -> E
  //   outerEnd:   C, lineDelta=20 -> U, col=0 -> A
  Expect.listEquals(['BHKAAC,BCFCC,CPE,CUA'], map['scopes'] as List);

  // Ranges tree:
  //   outerStart at 10: E, flags=6 -> G, col=10 -> K, src=0 -> A, scope=0 -> A
  //   blockStart at 20: E, flags=2 -> C, colDelta=10 -> K, srcDelta=0 -> A, scopeDelta=+1 -> C
  //   blockEnd at 40:   F, colDelta=20 -> U
  //   outerEnd at 50:   F, colDelta=10 -> K
  Expect.listEquals(['EGKAA,ECKAC,FU,FK'], map['ranges'] as List);
}

void testInlinedCallSites() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;
  final source1 = program.sourceFor(Uri.parse('caller.dart'));
  final source2 = program.sourceFor(Uri.parse('callee.dart'));

  final callerScope =
      (program.scopeBuilder(source1)
            ..setName('main')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(10, 4, 30, 0))
          .build();

  final calleeScope =
      (program.scopeBuilder(source2)
            ..setName('inlined')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(100, 0, 110, 0))
          .build();

  final mainCtx = root.inScope(callerScope);

  // Call site 1: on the same start line as callerScope at 10:12. Encoded with
  // absolute `,I` at source 0, line 10, column 12 -> `,IAKM`.
  final inlineSameLineCtx = mainCtx
      .atPosition(10, 12)
      .startInlining(calleeScope);

  // Call site 2: on a later line inside callerScope at 15:8. Encoded with
  // absolute `,I` at source 0, line 15, column 8 -> `,IAPI`.
  final inlineLaterLineCtx = mainCtx
      .atPosition(15, 8)
      .startInlining(calleeScope);

  // Call site 3: outside any enclosing scope, so it encodes with absolute `,I`
  // at source 0, line 5, column 2 -> `,IAFC`.
  final inlineAbsoluteCtx = root
      .atSource(source1)
      .atPosition(5, 2)
      .startInlining(calleeScope);

  final module = _BuildWhenDone(program, builder);
  module.associate(10, mainCtx.atPosition(10, 4));
  module.associate(20, inlineSameLineCtx.atPosition(102, 2));
  module.associate(30, mainCtx.atPosition(14, 2));
  module.associate(40, inlineLaterLineCtx.atPosition(104, 2));
  module.associate(50, null);
  module.associate(60, inlineAbsoluteCtx.atPosition(106, 4));
  module.associate(70, null);
  final associated = module.done();

  final map = associated.toSourceMapJson();
  Expect.listEquals(['caller.dart', 'callee.dart'], map['sources'] as List);

  // Ranges:
  //   10: enter callerScope: E, flags=6 -> G, col=10 -> K, src=0 -> A, scope=0 -> A
  //   20: enter inlined calleeScope at 10:12:
  //       E, flags=2 -> C, colDelta=10 -> K, srcDelta=+1 -> C, scope=0 -> A
  //       callSite: I, src=0 -> A, line=10 -> K, col=12 -> M
  //   30: exit inlined calleeScope: F, colDelta=10 -> K
  //   40: enter inlined calleeScope at 15:8:
  //       E, flags=2 -> C, colDelta=10 -> K, srcDelta=0 -> A, scopeDelta=0 -> A
  //       callSite: I, src=0 -> A, line=15 -> P, col=8 -> I
  //   50: exit inlined calleeScope and callerScope: F, colDelta=10 -> K, F, colDelta=0 -> A
  //   60: enter inlined calleeScope from top-level call site 5:2:
  //       E, flags=2 -> C, colDelta=10 -> K, srcDelta=0 -> A, scopeDelta=0 -> A
  //       callSite: I, src=0 -> A, line=5 -> F, col=2 -> C
  //   70: exit inlined calleeScope: F, colDelta=10 -> K
  Expect.listEquals([
    'EGKAA,ECKCA,IAKM,FK,ECKAA,IAPI,FK,FA,ECKAA,IAFC,FK',
  ], map['ranges'] as List);
}

void testNestedInliningAndBlocks() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;
  final source1 = program.sourceFor(Uri.parse('caller.dart'));
  final source2 = program.sourceFor(Uri.parse('mid.dart'));
  final source3 = program.sourceFor(Uri.parse('leaf.dart'));

  final callerFunc =
      (program.scopeBuilder(source1)
            ..setName('main')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 40, 0))
          .build();
  final callerBlock =
      (program.childScopeBuilder(callerFunc)
            ..setKind('Block')
            ..setIsStackFrame(false)
            ..setPositions(15, 2, 30, 4))
          .build();

  final midFunc =
      (program.scopeBuilder(source2)
            ..setName('mid')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(100, 0, 130, 0))
          .build();
  final midBlock =
      (program.childScopeBuilder(midFunc)
            ..setKind('Block')
            ..setIsStackFrame(false)
            ..setPositions(105, 2, 120, 4))
          .build();

  final leafFunc =
      (program.scopeBuilder(source3)
            ..setName('leaf')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(200, 0, 210, 0))
          .build();
  final leafBlock =
      (program.childScopeBuilder(leafFunc)
            ..setKind('Block')
            ..setIsStackFrame(false)
            ..setPositions(202, 2, 208, 4))
          .build();

  // Entering callerBlock requires a subsequent atPosition to be mapped.
  final callerBlockCtx = root
      .inScope(callerFunc)
      .atPosition(12, 0)
      .inScope(callerBlock)
      .atPosition(15, 2);

  // Start inlining midFunc from callerBlockCtx at 15:2.
  final midCtx = callerBlockCtx.startInlining(midFunc);

  // Enter midBlock inside inlined midFunc before setting a position in mid.dart.
  final midBlockUnmappedCtx = midCtx.inScope(midBlock);

  // Set position 110:6 in midBlock, inline leafFunc, enter leafBlock, and set
  // position 204:4 inside leafBlock.
  final leafBlockCtx = midBlockUnmappedCtx
      .atPosition(110, 6)
      .startInlining(leafFunc)
      .inScope(leafBlock)
      .atPosition(204, 4);

  final module = _BuildWhenDone(program, builder);
  module.associate(10, callerBlockCtx);
  module.associate(20, midBlockUnmappedCtx);
  module.associate(30, leafBlockCtx);
  module.associate(40, midBlockUnmappedCtx.atPosition(112, 4));
  module.associate(50, null);
  final associated = module.done();

  final map = associated.toSourceMapJson();
  Expect.listEquals([
    'caller.dart',
    'mid.dart',
    'leaf.dart',
  ], map['sources'] as List);

  // Verify decoded mappings:
  //   10: caller.dart at 15:2
  //   20: unmapped
  //   30: leaf.dart at 204:4
  //   40: mid.dart at 112:4
  //   50: unmapped
  final parsed = SingleMapping.fromJson(map.cast<String, dynamic>());
  final entries = parsed.lines.single.entries;
  Expect.equals(5, entries.length);

  Expect.equals(10, entries[0].column);
  Expect.equals(0, entries[0].sourceUrlId);
  Expect.equals(15, entries[0].sourceLine);
  Expect.equals(2, entries[0].sourceColumn);

  Expect.equals(20, entries[1].column);
  Expect.isNull(entries[1].sourceUrlId);

  Expect.equals(30, entries[2].column);
  Expect.equals(2, entries[2].sourceUrlId);
  Expect.equals(204, entries[2].sourceLine);
  Expect.equals(4, entries[2].sourceColumn);

  Expect.equals(40, entries[3].column);
  Expect.equals(1, entries[3].sourceUrlId);
  Expect.equals(112, entries[3].sourceLine);
  Expect.equals(4, entries[3].sourceColumn);

  Expect.equals(50, entries[4].column);
  Expect.isNull(entries[4].sourceUrlId);

  // Ranges:
  //   10: enter callerFunc and callerBlock
  //   20: enter midFunc inlined at caller.dart 15:2 -> `,IAPC`, and midBlock
  //   30: enter leafFunc inlined at mid.dart 110:6 -> `,IBuDG`, and leafBlock
  //   40: exit leafBlock and leafFunc
  //   50: exit midBlock, midFunc, callerBlock, callerFunc
  Expect.listEquals([
    'EGKAA,ECAAC,ECKCA,IAPC,ECAAC,ECKCA,IBuDG,ECAAC,FK,FA,FK,FA,FA,FA',
  ], map['ranges'] as List);

  // Starting inlining after inScope without a subsequent atPosition throws
  // StateError immediately because the call site in the inner scope is
  // unmapped.
  {
    final p2 = DebugInfoProgram();
    final b2 = DebugInfoFunctionBuilder(p2);
    final r2 = b2.rootContext;
    final s1 = p2.sourceFor(Uri.parse('caller.dart'));
    final s2 = p2.sourceFor(Uri.parse('callee.dart'));
    final outer = (p2.scopeBuilder(s1)..setPositions(10, 0, 40, 0)).build();
    final block = (p2.childScopeBuilder(
      outer,
    )..setPositions(15, 2, 30, 4)).build();
    final callee = (p2.scopeBuilder(s2)..setPositions(100, 0, 110, 0)).build();

    Expect.throwsStateError(
      () => r2
          .inScope(outer)
          .atPosition(15, 2)
          .inScope(block)
          .startInlining(callee),
    );
  }
}

void testScopeOverlapValidation() {
  // Partially overlapping root scopes throw StateError during emit.
  {
    final program = DebugInfoProgram();
    final builder = DebugInfoFunctionBuilder(program);
    final root = builder.rootContext;
    final source = program.sourceFor(Uri.parse('overlap.dart'));

    final s1 = (program.scopeBuilder(
      source,
    )..setPositions(10, 0, 20, 0)).build();
    final s2 = (program.scopeBuilder(
      source,
    )..setPositions(15, 0, 25, 0)).build();

    final module = _BuildWhenDone(program, builder);
    module.associate(0, root.inScope(s1).atPosition(12, 0));
    module.associate(10, root.inScope(s2).atPosition(18, 0));
    final associated = module.done();

    Expect.throwsStateError(() => associated.toSourceMapJson());
  }

  // A root scope in the range of another root scope throws StateError during
  // emit, since it is not nested in its parent.
  {
    final program = DebugInfoProgram();
    final builder = DebugInfoFunctionBuilder(program);
    final root = builder.rootContext;
    final source = program.sourceFor(Uri.parse('inside.dart'));

    final s1 = (program.scopeBuilder(
      source,
    )..setPositions(10, 0, 20, 0)).build();
    final s2 = (program.scopeBuilder(
      source,
    )..setPositions(12, 0, 14, 0)).build();

    final module = _BuildWhenDone(program, builder);
    module.associate(0, root.inScope(s1).atPosition(11, 0));
    module.associate(10, root.inScope(s2).atPosition(13, 0));
    final associated = module.done();

    Expect.throwsStateError(() => associated.toSourceMapJson());
  }

  // Non-nested root scopes with identical bounds but different names throw
  // StateError.
  {
    final program = DebugInfoProgram();
    final builder = DebugInfoFunctionBuilder(program);
    final root = builder.rootContext;
    final source = program.sourceFor(Uri.parse('duplicate.dart'));

    final s1 =
        (program.scopeBuilder(source)
              ..setName('a')
              ..setPositions(10, 0, 20, 0))
            .build();
    final s2 =
        (program.scopeBuilder(source)
              ..setName('b')
              ..setPositions(10, 0, 20, 0))
            .build();

    final module = _BuildWhenDone(program, builder);
    module.associate(0, root.inScope(s1).atPosition(12, 0));
    module.associate(10, root.inScope(s2).atPosition(12, 0));
    final associated = module.done();

    Expect.throwsStateError(() => associated.toSourceMapJson());
  }

  // Equal scopes built twice, like the copies of a mixin member, are one
  // scope. Separate contexts in it continue one range.
  {
    final program = DebugInfoProgram();
    final builder = DebugInfoFunctionBuilder(program);
    final root = builder.rootContext;
    final source = program.sourceFor(Uri.parse('copies.dart'));

    final s1 = (program.scopeBuilder(
      source,
    )..setPositions(10, 0, 20, 0)).build();
    final s2 = (program.scopeBuilder(
      source,
    )..setPositions(10, 0, 20, 0)).build();
    Expect.equals(s1, s2);

    final module = _BuildWhenDone(program, builder);
    module.associate(0, root.inScope(s1).atPosition(12, 0));
    module.associate(10, root.inScope(s2).atPosition(13, 0));
    module.associate(20, null);
    final associated = module.done();

    final map = associated.toSourceMapJson();
    // One scope, B, flags=0 -> A, line=10 -> K, col=0 -> A; C, lineDelta=10
    // -> K, col=0 -> A. One range from 0 to 20, E, flags=2 -> C, col=0 -> A,
    // src=0 -> A, scope=0 -> A; F, colDelta=20 -> U.
    Expect.listEquals(['BAKA,CKA'], map['scopes'] as List);
    Expect.listEquals(['ECAAA,FU'], map['ranges'] as List);
  }
}

/// The map of a module numbers only the names that the module uses, in the
/// order of their first use, so that the map does not depend on the other
/// modules of the program.
void testProgramNames() {
  /// Emits a module of [program] with a mapping named `a` in a scope named
  /// `fa`.
  Map<String, Object?> emitA(DebugInfoProgram program) {
    final builder = DebugInfoFunctionBuilder(program);
    final root = builder.rootContext;
    final source = program.sourceFor(Uri.parse('a.dart'));
    final scope =
        (program.scopeBuilder(source)
              ..setName('fa')
              ..setPositions(1, 0, 9, 0))
            .build();
    builder
      ..setContext(0, root.inScope(scope).atPosition(2, 0, 'a'))
      ..setContext(10, root);
    final moduleBuilder = DebugInfoModuleBuilder(program)
      ..addFunction(0, builder.build()!);
    return moduleBuilder.build().toSourceMapJson();
  }

  final program = DebugInfoProgram();
  final mapA = emitA(program);
  Expect.listEquals(['a', 'fa'], mapA['names'] as List);

  // B uses `b` and then `a`, which A added to the program before B added `b`.
  // B does not use `dead`.
  final builderB = DebugInfoFunctionBuilder(program);
  final rootB = builderB.rootContext;
  final atB = rootB.atSource(program.sourceFor(Uri.parse('b.dart')));
  atB.atPosition(1, 0, 'dead').handle();
  final usesA = atB.atPosition(2, 0, 'a');
  final usesB = atB.atPosition(3, 0, 'b');
  usesA.handle();
  usesB.handle();
  builderB
    ..setContext(0, usesB)
    ..setContext(10, usesA);
  final moduleB = DebugInfoModuleBuilder(program)
    ..addFunction(0, builderB.build()!);
  final mapB = moduleB.build().toSourceMapJson();
  Expect.listEquals(['b', 'a'], mapB['names'] as List);
  final parsedB = SingleMapping.fromJson(mapB.cast<String, dynamic>());
  final entries = parsedB.lines.single.entries;
  Expect.equals('b', parsedB.names[entries[0].sourceNameId!]);
  Expect.equals('a', parsedB.names[entries[1].sourceNameId!]);

  // The names that another module added to the program first do not change
  // the map of A.
  final other = DebugInfoProgram();
  final rootZ = DebugInfoFunctionBuilder(other).rootContext;
  final atZ = rootZ.atSource(other.sourceFor(Uri.parse('z.dart')));
  for (final name in ['z', 'fa', 'a']) {
    atZ.atPosition(1, 0, name).handle();
  }
  Expect.equals(jsonEncode(mapA), jsonEncode(emitA(other)));
}

/// The map of a module lists only the sources that the module uses, in the
/// order of their first use, and only the scopes of the module, so that the
/// map does not depend on the other modules of the program.
void testProgramSources() {
  final requested = <String>[];
  DebugInfoProgram newProgram() => DebugInfoProgram(
    sourceInfoForUri: (Uri fileUri) {
      requested.add(fileUri.path);
      final content = fileUri.path == 'shared.dart' ? 'shared' : null;
      return (content: content, ignored: false);
    },
  );

  /// Emits a module of [program] that uses the source [path], and then the
  /// scope [scopeName] on line [line] of `shared.dart`.
  Map<String, Object?> emit(
    DebugInfoProgram program,
    String path,
    String scopeName,
    int line,
  ) {
    final builder = DebugInfoFunctionBuilder(program);
    final root = builder.rootContext;
    final source = program.sourceFor(Uri.parse(path));
    final shared = program.sourceFor(Uri.parse('shared.dart'));
    final scope =
        (program.scopeBuilder(shared)
              ..setName(scopeName)
              ..setPositions(line, 0, line + 5, 0))
            .build();
    builder
      ..setContext(0, root.atSource(source).atPosition(1, 0))
      ..setContext(10, root.inScope(scope).atPosition(line + 1, 0))
      ..setContext(20, root);
    final moduleBuilder = DebugInfoModuleBuilder(program)
      ..addFunction(0, builder.build()!);
    return moduleBuilder.build().toSourceMapJson();
  }

  final program = newProgram();
  final mapA = emit(program, 'a.dart', 'fa', 10);
  final mapB = emit(program, 'b.dart', 'fb', 20);
  Expect.listEquals(['a.dart', 'shared.dart'], mapA['sources'] as List);
  Expect.listEquals(['b.dart', 'shared.dart'], mapB['sources'] as List);
  Expect.listEquals([null, 'shared'], mapB['sourcesContent'] as List);
  Expect.listEquals(['a.dart', 'shared.dart', 'b.dart'], requested);

  // The shared source has only the scope of B in the map of B:
  // B, flags=1 -> B, line=20 -> U, col=0 -> A, name=0 -> A;
  // C, lineDelta=5 -> F, col=0 -> A.
  Expect.listEquals(['fb'], mapB['names'] as List);
  Expect.listEquals([null, 'BBUAA,CFA'], mapB['scopes'] as List);

  // The map of B is the same without A.
  Expect.equals(
    jsonEncode(mapB),
    jsonEncode(emit(newProgram(), 'b.dart', 'fb', 20)),
  );
}

/// A map encodes the scopes that its module uses, with indices of its own,
/// although the modules of a program share their scopes. Emitting a module
/// again gives the same map.
void testProgramScopes() {
  Scope function(DebugInfoProgram program, String name, int line) =>
      (program.scopeBuilder(program.sourceFor(Uri.parse('shared.dart')))
            ..setName(name)
            ..setPositions(line, 0, line + 5, 0))
          .build();

  final program = DebugInfoProgram();

  // Module A builds `f` and `g`, and uses only `g`.
  final builderA = DebugInfoFunctionBuilder(program);
  final rootA = builderA.rootContext;
  function(program, 'f', 10);
  builderA
    ..setContext(0, rootA.inScope(function(program, 'g', 20)).atPosition(21, 0))
    ..setContext(10, rootA);
  final associatedA = (DebugInfoModuleBuilder(
    program,
  )..addFunction(0, builderA.build()!)).build();
  final mapA = associatedA.toSourceMapJson();

  /// A module of [program] that builds `f` and uses it.
  AssociatedDebugInfoModule buildB(DebugInfoProgram program) {
    final builder = DebugInfoFunctionBuilder(program);
    final root = builder.rootContext;
    builder
      ..setContext(
        0,
        root.inScope(function(program, 'f', 10)).atPosition(11, 0),
      )
      ..setContext(10, root);
    return (DebugInfoModuleBuilder(
      program,
    )..addFunction(0, builder.build()!)).build();
  }

  // Module B builds `f` again, which gives the scope that A built.
  final mapB = buildB(program).toSourceMapJson();

  // Each map has only the scope that its module uses, as scope 0:
  // B, flags=1 -> B, line -> U or K, col=0 -> A, name=0 -> A;
  // C, lineDelta=5 -> F, col=0 -> A. Its range is
  // E, flags=2 -> C, col=0 -> A, src=0 -> A, scope=0 -> A; F, colDelta=10 -> K.
  Expect.listEquals(['g'], mapA['names'] as List);
  Expect.listEquals(['BBUAA,CFA'], mapA['scopes'] as List);
  Expect.listEquals(['ECAAA,FK'], mapA['ranges'] as List);
  Expect.listEquals(['f'], mapB['names'] as List);
  Expect.listEquals(['BBKAA,CFA'], mapB['scopes'] as List);
  Expect.listEquals(['ECAAA,FK'], mapB['ranges'] as List);

  // The map of B is the same without A.
  Expect.equals(
    jsonEncode(mapB),
    jsonEncode(buildB(DebugInfoProgram()).toSourceMapJson()),
  );

  // Emitting a module again gives the same map.
  Expect.equals(jsonEncode(mapA), jsonEncode(associatedA.toSourceMapJson()));
}

/// Multiple functions with function-local handles emit contiguous ranges
/// without handle-index collisions across function boundaries.
void testMultiFunctionAndContiguousScopes() {
  final program = DebugInfoProgram();
  final source = program.sourceFor(Uri.parse('multi.dart'));

  final scopeA =
      (program.scopeBuilder(source)
            ..setName('a')
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 20, 0))
          .build();
  final scopeB =
      (program.scopeBuilder(source)
            ..setName('b')
            ..setIsStackFrame(true)
            ..setPositions(30, 0, 40, 0))
          .build();

  final b1 = DebugInfoFunctionBuilder(program);
  b1.setContext(0, b1.rootContext.inScope(scopeA).atPosition(12, 0));

  final b2 = DebugInfoFunctionBuilder(program);
  b2.setContext(0, b2.rootContext.inScope(scopeA).atPosition(14, 0));

  final b3 = DebugInfoFunctionBuilder(program);
  b3
    ..setContext(0, b3.rootContext.inScope(scopeB).atPosition(32, 0))
    ..setContext(10, b3.rootContext);

  final map =
      (DebugInfoModuleBuilder(program)
            ..addFunction(0, b1.build()!)
            ..addFunction(10, b2.build()!)
            ..addFunction(20, b3.build()!))
          .build()
          .toSourceMapJson();
  Expect.listEquals(['a', 'b'], map['names'] as List);
  // ScopeA range 0..20, then scopeB range 20..30:
  // E, flags=6 -> G, col=0 -> A, src=0 -> A, scope=0 -> A; F, colDelta=20 -> U;
  // E, flags=6 -> G, colDelta=0 -> A, src=0 -> A, scopeDelta=+1 -> C;
  // F, colDelta=10 -> K.
  Expect.listEquals(['EGAAA,FU,EGAAC,FK'], map['ranges'] as List);
}
