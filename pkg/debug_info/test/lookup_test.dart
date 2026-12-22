// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:debug_info/debug_info.dart';
import 'package:debug_info/src/source_maps/indices.dart';
import 'package:debug_info/src/source_maps/ranges.dart';
import 'package:debug_info/src/source_maps/scopes.dart';
import 'package:debug_info/src/source_maps/scopes_constants.dart';
import 'package:debug_info/src/source_maps/utils.dart';
import 'package:debug_info/src/source_maps/vlq.dart';
import 'package:expect/expect.dart';

void main() {
  testLazyDecoding();
  testForwardLookup();
  testWasmOffsets();
  testSourceUri();
  testOriginalPositionToString();
  testFrames();
  testHiddenFrames();
  testFramesWithoutRanges();
  testSourceFrameEdgeCases();
  testSourceFrameValueSemanticsAndToString();
  testReverseLookup();
  testExtensions();
  testOptionalNullKeys();
  testNonObjectJsonError();
  testSafeToString();
  testComparePositions();
  testVlqValidationAndDiagnostics();
  testMappingsRangeValidation();
  testOverlappingScopesDecoding();
  testOverlappingScopeFrames();
  testScopeFrameBoundariesAndAnonymous();
  testInvalidOverlappingScopes();
  testScopeValidation();
  testDecodedScopesUnmodifiable();
  testDecodedRangesUnmodifiable();
  testRangeLookupEdgeCases();
  testRangeValidation();
  testReservedStackFrameType();
}

/// Format errors in scopes and ranges surface on decode, not on lazy parse.
void testLazyDecoding() {
  final aJs = Uri.parse('a.js');
  final fFrame = [SourceFrame(name: 'f', uri: aJs, line: 0, column: 0)];
  final sourceMap = SourceMap.parseJson(malformedScopesAndRanges());
  final result = sourceMap.lookupPosition(0, 0);
  Expect.equals('0:0', describe(result.position));
  // The frames decode only the scopes and the segment that they need.
  Expect.listEquals(fFrame, result.frames!);
  Expect.listEquals([
    const GeneratedPosition(0, 0),
  ], sourceMap.generatedPositionsFor(sourceMap.sources.first, 0));
  Expect.throws<FormatException>(() => sourceMap.lookupPosition(0, 20).frames);
  // Repeated access rethrows the cached FormatException without re-decoding.
  final firstError = Expect.throws<FormatException>(sourceMap.toDebugJson);
  final secondError = Expect.throws<FormatException>(sourceMap.toDebugJson);
  Expect.identical(firstError, secondError);
  Expect.throws<FormatException>(
    () => SourceMap.parseJson(malformedScopesAndRanges(), eager: true),
  );

  // Valid scopes with a malformed second range segment fail under both lazy
  // access and eager parsing, caching the segment decode error.
  final rangesOnly = {
    ...malformedScopesAndRanges(),
    'scopes': ['BFAAA,CKA'],
  };
  final lazyRanges = SourceMap.parseJson(rangesOnly);
  Expect.listEquals(fFrame, lazyRanges.lookupPosition(0, 0).frames!);
  final badRangeResult = lazyRanges.lookupPosition(0, 20);
  Expect.equals('0:0', describe(badRangeResult.position));
  final firstRangeFrameError = Expect.throws<FormatException>(
    () => badRangeResult.frames,
  );
  final secondRangeFrameError = Expect.throws<FormatException>(
    () => badRangeResult.frames,
  );
  final rangeJsonError = Expect.throws<FormatException>(lazyRanges.toDebugJson);
  Expect.identical(firstRangeFrameError, secondRangeFrameError);
  Expect.identical(firstRangeFrameError, rangeJsonError);
  Expect.throws<FormatException>(
    () => SourceMap.parseJson(rangesOnly, eager: true),
  );

  // A truncated GeneratedRangeStart or leading non-VLQ error in a later
  // segment does not break lookups in earlier valid segments, and caches its
  // FormatException once reached.
  for (final badSecondSegment in ['E', ',ECAAA,FK']) {
    final map = {
      'version': 3,
      'sources': ['a.js'],
      'names': ['f'],
      'mappings': 'AAAA',
      'scopes': ['BFAAA,CKA'],
      'ranges': ['ECAAA,FK', badSecondSegment],
    };
    final lazy = SourceMap.parseJson(map);
    Expect.listEquals(fFrame, lazy.lookupPosition(0, 0).frames!);
    final frameError = Expect.throws<FormatException>(
      () => lazy.lookupPosition(0, 10).frames,
    );
    final repeatFrameError = Expect.throws<FormatException>(
      () => lazy.lookupPosition(0, 20).frames,
    );
    final debugJsonError = Expect.throws<FormatException>(lazy.toDebugJson);
    Expect.identical(frameError, repeatFrameError);
    Expect.identical(frameError, debugJsonError);
    Expect.throws<FormatException>(() => SourceMap.parseJson(map, eager: true));
  }

  // A malformed first range segment throws a cached FormatException on any
  // range lookup instead of being silently dropped.
  for (final badFirstSegment in ['E', ',ECAAA,FK']) {
    final map = {
      'version': 3,
      'sources': ['a.js'],
      'names': ['f'],
      'mappings': 'AAAA',
      'scopes': ['BFAAA,CKA'],
      'ranges': [badFirstSegment],
    };
    final lazy = SourceMap.parseJson(map);
    final frameError = Expect.throws<FormatException>(
      () => lazy.lookupPosition(0, 0).frames,
    );
    final repeatError = Expect.throws<FormatException>(lazy.toDebugJson);
    Expect.identical(frameError, repeatError);
    Expect.throws<FormatException>(() => SourceMap.parseJson(map, eager: true));
  }
}

void testForwardLookup() {
  final sourceMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.js'],
    'names': ['foo', 'bar'],
    'mappings': encodeMappings([
      // Line 0 has two entries at column 5, and an unmapped entry at column 9.
      [
        [2, 0, 0, 0, 0],
        [5, 0, 0, 4],
        [5, 0, 1, 0],
        [9],
        [12, 0, 0, 20],
      ],
      // Line 1 has no entries.
      [],
      [
        [3, 0, 2, 0],
        [7, 0, 2, 8, 1],
      ],
    ]),
  });
  String? at(int line, int column) =>
      describe(sourceMap.lookupPosition(line, column).position);

  Expect.equals('0:0 foo', at(0, 2));
  Expect.equals('0:0 foo', at(0, 4));
  Expect.equals('2:0', at(2, 3));
  Expect.equals('2:8 bar', at(2, 7));

  // When two entries share a generated position, the last one takes precedence.
  Expect.equals('1:0', at(0, 5));
  Expect.equals('1:0', at(0, 6));

  // An unmapped entry has no position or frames.
  Expect.isNull(sourceMap.lookupPosition(0, 10).position);
  Expect.isNull(sourceMap.lookupPosition(0, 10).frames);
  Expect.equals('0:20', at(0, 12));
  Expect.equals('0:20', at(0, 100));

  // A line without entries, and a column before the first entry of its line,
  // fall back to the last entry of an earlier line.
  Expect.equals('0:20', at(1, 0));
  Expect.equals('0:20', at(2, 2));
  Expect.equals('2:8 bar', at(5, 0));

  // There is nothing before the first entry.
  Expect.isNull(sourceMap.lookupPosition(0, 1).position);
  Expect.isNull(sourceMap.lookupPosition(0, 1).frames);
}

void testWasmOffsets() {
  final sourceMap = SourceMap.parseJson(wasmMap());
  String? at(int offset) => describe(sourceMap.lookupOffset(offset).position);

  Expect.isNull(at(99));
  Expect.equals('10:2 main', at(100));
  Expect.equals('10:2 main', at(119));
  Expect.equals('11:4', at(120));
  Expect.equals('11:4', at(5000));
  Expect.equals(
    'a.dart',
    sourceMap.lookupOffset(100).position!.source.uri.toString(),
  );
}

void testSourceUri() {
  Uri? uriOf(String? source, {String? sourceRoot, String? baseUrl}) {
    final sourceMap = SourceMap.parseJson({
      'version': 3,
      'sources': [source],
      'sourceRoot': ?sourceRoot,
      'mappings': '',
    }, baseUrl: baseUrl);
    return sourceMap.sources.single.uri;
  }

  Expect.equals(Uri.parse('a.dart'), uriOf('a.dart'));
  Expect.equals(Uri.parse('lib/a.dart'), uriOf('a.dart', sourceRoot: 'lib'));
  Expect.equals(Uri.parse('lib/a.dart'), uriOf('a.dart', sourceRoot: 'lib/'));
  Expect.equals(
    Uri.parse('file:///out/a.dart'),
    uriOf('a.dart', baseUrl: 'file:///out/main.wasm.map'),
  );
  Expect.equals(
    Uri.parse('org-dartlang-sdk:///lib/core/print.dart'),
    uriOf(
      'org-dartlang-sdk:///lib/core/print.dart',
      baseUrl: 'file:///out/main.wasm.map',
    ),
  );
  Expect.isNull(uriOf(null));

  // Malformed source URLs and base URLs yield null rather than throwing at
  // lookup time.
  Expect.isNull(uriOf('http://[::1'));
  Expect.isNull(uriOf('a.dart', baseUrl: 'http://[::1'));
  Expect.equals(
    Uri.parse('org-dartlang-sdk:///lib/core/print.dart'),
    uriOf('org-dartlang-sdk:///lib/core/print.dart', baseUrl: 'http://[::1'),
  );
}

void testOriginalPositionToString() {
  final sourceMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart', null],
    'names': ['main'],
    'mappings': encodeMappings([
      [
        [0, 0, 10, 2, 0],
        [4, 0, 11, 4],
        [8, 1, 3, 1],
      ],
    ]),
  });

  Expect.equals('a.dart:10:2 main', '${sourceMap.lookupOffset(0).position}');
  Expect.equals('a.dart:11:4', '${sourceMap.lookupOffset(4).position}');
  Expect.equals('<unknown>:3:1', '${sourceMap.lookupOffset(8).position}');
}

void testFrames() {
  final aDart = Uri.parse('a.dart');
  final sourceMap = SourceMap.parseJson(framesMap());
  List<SourceFrame>? framesAt(int offset) =>
      sourceMap.lookupOffset(offset).frames;

  Expect.listEquals([
    SourceFrame(name: 'leaf', uri: aDart, line: 51, column: 4, inlined: true),
    SourceFrame(name: 'helper', uri: aDart, line: 35, column: 4, inlined: true),
    SourceFrame(name: 'main', uri: aDart, line: 5, column: 2),
  ], framesAt(135)!);
  Expect.listEquals([
    SourceFrame(name: 'helper', uri: aDart, line: 32, column: 0, inlined: true),
    SourceFrame(name: 'main', uri: aDart, line: 5, column: 2),
  ], framesAt(155)!);
  Expect.listEquals([
    SourceFrame(name: 'main', uri: aDart, line: 1, column: 0),
  ], framesAt(100)!);
  Expect.listEquals([
    SourceFrame(name: 'main', uri: aDart, line: 6, column: 0),
  ], framesAt(170)!);
  Expect.isNull(framesAt(50));

  // Range lookup uses the queried offset, not the snapped mapping's offset:
  // offset 122 is inside `helper` even though the active mapping is at 100,
  // and offset 145 is past `leaf` even though the active mapping is at 135.
  Expect.listEquals([
    SourceFrame(name: 'helper', uri: aDart, line: 1, column: 0, inlined: true),
    SourceFrame(name: 'main', uri: aDart, line: 5, column: 2),
  ], framesAt(122)!);
  Expect.listEquals([
    SourceFrame(name: 'helper', uri: aDart, line: 51, column: 4, inlined: true),
    SourceFrame(name: 'main', uri: aDart, line: 5, column: 2),
  ], framesAt(145)!);

  // Without a range for the caller, the caller is named after the function
  // scope that contains the call site.
  Expect.listEquals([
    SourceFrame(name: 'helper', uri: aDart, line: 33, column: 1, inlined: true),
    SourceFrame(name: 'main', uri: aDart, line: 10, column: 6),
  ], framesAt(305)!);
  // Past the end of the inlined range at 310, the range no longer applies even
  // though the mapping at 305 is still active.
  Expect.listEquals([
    SourceFrame(name: 'helper', uri: aDart, line: 33, column: 1),
  ], framesAt(315)!);
}

/// A hidden range has no frame, but its call site still locates its caller.
void testHiddenFrames() {
  final aDart = Uri.parse('a.dart');
  final sourceMap = SourceMap.parseJson(framesMap(hideHelper: true));
  Expect.listEquals([
    SourceFrame(name: 'leaf', uri: aDart, line: 51, column: 4, inlined: true),
    SourceFrame(name: 'main', uri: aDart, line: 5, column: 2),
  ], sourceMap.lookupOffset(135).frames!);

  // A hidden inlined range with no enclosing function range does not leak the
  // inlined mapping's name onto the caller frame.
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const function = ScopeFlag.hasName | ScopeFlag.isStackFrame;
  const rangeStart = ScopesTag.generatedRangeStart;
  const rangeEnd = ScopesTag.generatedRangeEnd;
  const callSite = ScopesTag.generatedRangeCallSite;
  final hiddenInlined = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['helper'],
    'mappings': encodeMappings([
      [
        [100, 0, 30, 0, 0],
      ],
    ]),
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(30), u(0), s(0)],
        [u(scopeEnd), u(5), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        [
          u(rangeStart),
          u(
            RangeFlag.hasDefinition |
                RangeFlag.isStackFrame |
                RangeFlag.isHidden,
          ),
          u(100),
          s(0),
          s(0),
        ],
        [u(callSite), u(0), u(5), u(2)],
        [u(rangeEnd), u(10)],
      ]),
    ],
  });
  Expect.listEquals([
    SourceFrame(uri: aDart, line: 5, column: 2),
  ], hiddenInlined.lookupOffset(105).frames!);

  // A hidden generated function with a non-stack-frame defining original scope
  // such as an outlined block, or with no defining scope, hides its frame
  // rather than walking into an enclosing generated function or falling back
  // to the enclosing original function scope.
  const blockScope = ScopeFlag.hasKind;
  const originalGenerated = RangeFlag.hasDefinition | RangeFlag.isStackFrame;
  const hiddenGenerated = RangeFlag.isStackFrame | RangeFlag.isHidden;
  final outlinedAndNested = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['compute', 'block', 'helper', 'other'],
    'mappings': encodeMappings([
      [
        [10, 0, 5, 0],
        [25, 0, 22, 0],
        [45, 0, 5, 0],
        [65, 0, 32, 0],
        [85, 0, 32, 0],
      ],
    ]),
    'scopes': [
      encodeItems([
        // Scope 0: original function `compute` at lines 0..10.
        [u(scopeStart), u(function), u(0), u(0), s(0)],
        // Scope 1: non-stack-frame `block` at lines 4..9.
        [u(scopeStart), u(blockScope), u(4), u(0), s(1)],
        [u(scopeEnd), u(5), u(0)],
        [u(scopeEnd), u(1), u(0)],
        // Scope 2: original function `helper` at lines 20..25.
        [u(scopeStart), u(function), u(10), u(0), s(2)],
        [u(scopeEnd), u(5), u(0)],
        // Scope 3: original function `other` at lines 30..40.
        [u(scopeStart), u(function), u(5), u(0), s(1)],
        [u(scopeEnd), u(10), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        // Enclosing generated function `compute` at 0..100.
        [u(rangeStart), u(originalGenerated), u(0), s(0), s(0)],
        // Hidden generated function defined by non-stack-frame `block` at 10..35.
        [
          u(rangeStart),
          u(RangeFlag.hasDefinition | hiddenGenerated),
          u(10),
          s(0),
          s(1),
        ],
        // Inlined original function `helper` inside the hidden block at 20..30.
        [u(rangeStart), u(RangeFlag.hasDefinition), u(10), s(0), s(1)],
        [u(callSite), u(0), u(6), u(2)],
        [u(rangeEnd), u(10)],
        [u(rangeEnd), u(5)],
        // Hidden generated function with no definition at 40..50.
        [u(rangeStart), u(hiddenGenerated), u(5)],
        [u(rangeEnd), u(10)],
        // Nested original generated function with no definition at 60..70.
        [u(rangeStart), u(RangeFlag.isStackFrame), u(10)],
        [u(rangeEnd), u(10)],
        // Nested original generated function defined by `block` at 80..90.
        [u(rangeStart), u(originalGenerated), u(10), s(0), s(-1)],
        [u(rangeEnd), u(10)],
        [u(rangeEnd), u(10)],
      ]),
    ],
  }, eager: true);

  // Hidden outlined block omits its own frame instead of attributing to
  // `compute`, while keeping frames inlined inside it.
  Expect.listEquals(
    const <SourceFrame>[],
    outlinedAndNested.lookupOffset(10).frames!,
  );
  Expect.listEquals([
    SourceFrame(name: 'helper', uri: aDart, line: 22, column: 0, inlined: true),
  ], outlinedAndNested.lookupOffset(25).frames!);
  // Hidden function with null definition returns an empty list.
  Expect.listEquals(
    const <SourceFrame>[],
    outlinedAndNested.lookupOffset(45).frames!,
  );
  // Nested original generated functions without a stack-frame definition stop
  // at their generated frame boundary instead of walking up to `compute`.
  Expect.listEquals([
    SourceFrame(name: 'other', uri: aDart, line: 32, column: 0),
  ], outlinedAndNested.lookupOffset(65).frames!);
  Expect.listEquals([
    SourceFrame(name: 'other', uri: aDart, line: 32, column: 0),
  ], outlinedAndNested.lookupOffset(85).frames!);
}

/// Without ranges or scopes, a frame is named after the mapping.
void testFramesWithoutRanges() {
  final aDart = Uri.parse('a.dart');
  final sourceMap = SourceMap.parseJson(wasmMap());
  Expect.listEquals([
    SourceFrame(name: 'main', uri: aDart, line: 10, column: 2),
  ], sourceMap.lookupOffset(100).frames!);
  Expect.listEquals([
    SourceFrame(uri: aDart, line: 11, column: 4),
  ], sourceMap.lookupOffset(120).frames!);
}

void testSourceFrameEdgeCases() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const function = ScopeFlag.hasName | ScopeFlag.isStackFrame;
  const anonymousFunction = ScopeFlag.isStackFrame;
  const rangeStart = ScopesTag.generatedRangeStart;
  const rangeEnd = ScopesTag.generatedRangeEnd;
  const callSite = ScopesTag.generatedRangeCallSite;
  const defined = RangeFlag.hasDefinition;
  const generatedFunction = defined | RangeFlag.isStackFrame;
  final aDart = Uri.parse('a.dart');
  final sdkDart = Uri.parse('sdk.dart');

  // Non-stack-frame range without a mapping returns null.
  final nonStackFrameRange = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': <String>[],
    'mappings': '',
    'scopes': [
      encodeItems([
        [u(scopeStart), u(0), u(0), u(0)],
        [u(scopeEnd), u(5), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        [u(rangeStart), u(defined), u(0), s(0), s(0)],
        [u(rangeEnd), u(10)],
      ]),
    ],
  }, eager: true);
  Expect.isNull(nonStackFrameRange.lookupOffset(5).frames);

  // Anonymous defining stack-frame range keeps name null even when a mapping
  // has a token name, and resolves definingSource.uri when unmapped.
  final anonymousRange = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['localVar'],
    'mappings': encodeMappings([
      [
        [10, 0, 4, 2, 0],
      ],
    ]),
    'scopes': [
      encodeItems([
        [u(scopeStart), u(anonymousFunction), u(0), u(0)],
        [u(scopeEnd), u(10), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        [u(rangeStart), u(generatedFunction), u(0), s(0), s(0)],
        [u(rangeEnd), u(20)],
      ]),
    ],
  }, eager: true);
  Expect.listEquals([
    SourceFrame(uri: aDart),
  ], anonymousRange.lookupOffset(5).frames!);
  Expect.listEquals([
    SourceFrame(uri: aDart, line: 4, column: 2),
  ], anonymousRange.lookupOffset(15).frames!);

  // Visible stack-frame range without a defining stack-frame scope stops at
  // the function boundary and returns null when unmapped.
  final boundaryWithoutMapping = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['outer'],
    'mappings': '',
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(0), u(0), s(0)],
        [u(scopeEnd), u(10), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        [u(rangeStart), u(generatedFunction), u(0), s(0), s(0)],
        [u(rangeStart), u(RangeFlag.isStackFrame), u(10)],
        [u(rangeEnd), u(10)],
        [u(rangeEnd), u(10)],
      ]),
    ],
  }, eager: true);
  Expect.isNull(boundaryWithoutMapping.lookupOffset(15).frames);

  // Hidden stackFrameType with a defining stack-frame scope returns an empty
  // list rather than null, even when unmapped.
  final hiddenDefined = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['hiddenFn'],
    'mappings': '',
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(0), u(0), s(0)],
        [u(scopeEnd), u(10), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        [
          u(rangeStart),
          u(defined | RangeFlag.isStackFrame | RangeFlag.isHidden),
          u(0),
          s(0),
          s(0),
        ],
        [u(rangeEnd), u(10)],
      ]),
    ],
  }, eager: true);
  Expect.listEquals(
    const <SourceFrame>[],
    hiddenDefined.lookupOffset(5).frames!,
  );

  // Reserved stackFrameType is treated like none, so with a defining
  // stack-frame scope it stays visible rather than hidden.
  final reservedDefined = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['fn'],
    'mappings': '',
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(0), u(0), s(0)],
        [u(scopeEnd), u(10), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        [u(rangeStart), u(defined | RangeFlag.isHidden), u(0), s(0), s(0)],
        [u(rangeEnd), u(10)],
      ]),
    ],
  }, eager: true);
  Expect.listEquals([
    SourceFrame(name: 'fn', uri: aDart),
  ], reservedDefined.lookupOffset(5).frames!);

  // Inlined stack-frame ranges without a mapping use the defining source for
  // uri and ignored when visible, and still step to callSite when hidden.
  // Also verifies ignored propagation with and without a mapping.
  final inlinedAndIgnored = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart', 'sdk.dart'],
    'ignoreList': [1],
    'names': ['outer', 'sdkInlined', 'sdkHidden', 'sdkOuter'],
    'mappings': encodeMappings([
      [
        [50, 1, 20, 4],
      ],
    ]),
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(0), u(0), s(0)],
        [u(scopeEnd), u(10), u(0)],
      ]),
      encodeItems([
        [u(scopeStart), u(function), u(0), u(0), s(1)],
        [u(scopeEnd), u(5), u(0)],
        [u(scopeStart), u(function), u(5), u(0), s(1)],
        [u(scopeEnd), u(5), u(0)],
        [u(scopeStart), u(function), u(5), u(0), s(1)],
        [u(scopeEnd), u(10), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        // Enclosing outer in a.dart from 0 to 40.
        [u(rangeStart), u(generatedFunction), u(0), s(0), s(0)],
        // Visible inlined sdkInlined in ignored sdk.dart from 5 to 15.
        [u(rangeStart), u(defined), u(5), s(1), s(0)],
        [u(callSite), u(0), u(3), u(2)],
        [u(rangeEnd), u(10)],
        // Hidden inlined sdkHidden in ignored sdk.dart from 20 to 30.
        [
          u(rangeStart),
          u(defined | RangeFlag.isStackFrame | RangeFlag.isHidden),
          u(5),
          s(0),
          s(1),
        ],
        [u(callSite), u(0), u(7), u(4)],
        [u(rangeEnd), u(10)],
        [u(rangeEnd), u(10)],
        // Enclosing sdkOuter in ignored sdk.dart from 40 to 60.
        [u(rangeStart), u(generatedFunction), u(0), s(0), s(1)],
        [u(rangeEnd), u(20)],
      ]),
    ],
  }, eager: true);
  // Visible inlined range with no mapping uses defining source sdk.dart.
  Expect.listEquals([
    SourceFrame(name: 'sdkInlined', uri: sdkDart, inlined: true, ignored: true),
    SourceFrame(name: 'outer', uri: aDart, line: 3, column: 2),
  ], inlinedAndIgnored.lookupOffset(10).frames!);
  // Hidden inlined range with no mapping still uses its callSite for outer.
  Expect.listEquals([
    SourceFrame(name: 'outer', uri: aDart, line: 7, column: 4),
  ], inlinedAndIgnored.lookupOffset(25).frames!);
  // Ignored enclosing function with no mapping.
  Expect.listEquals([
    SourceFrame(name: 'sdkOuter', uri: sdkDart, ignored: true),
  ], inlinedAndIgnored.lookupOffset(45).frames!);
  // Ignored enclosing function with mapping.
  Expect.listEquals([
    SourceFrame(
      name: 'sdkOuter',
      uri: sdkDart,
      line: 20,
      column: 4,
      ignored: true,
    ),
  ], inlinedAndIgnored.lookupOffset(55).frames!);

  // Null and malformed source URIs flow through LookupResult.frames as uri null
  // both with and without a mapping.
  for (final rawSource in [null, 'http://[::1']) {
    final nullUriMap = SourceMap.parseJson({
      'version': 3,
      'sources': [rawSource],
      'names': ['f'],
      'mappings': encodeMappings([
        [
          [10, 0, 3, 1],
        ],
      ]),
      'scopes': [
        encodeItems([
          [u(scopeStart), u(function), u(0), u(0), s(0)],
          [u(scopeEnd), u(10), u(0)],
        ]),
      ],
      'ranges': [
        encodeItems([
          [u(rangeStart), u(generatedFunction), u(0), s(0), s(0)],
          [u(rangeEnd), u(20)],
        ]),
      ],
    }, eager: true);
    Expect.listEquals([
      const SourceFrame(name: 'f'),
    ], nullUriMap.lookupOffset(5).frames!);
    Expect.listEquals([
      const SourceFrame(name: 'f', line: 3, column: 1),
    ], nullUriMap.lookupOffset(15).frames!);
  }
}

void testSourceFrameValueSemanticsAndToString() {
  final aDart = Uri.parse('a.dart');
  final bDart = Uri.parse('b.dart');

  // Cross-SourceMap value equality holds across distinct Source instances.
  final map1 = SourceMap.parseJson(framesMap());
  final map2 = SourceMap.parseJson(framesMap());
  Expect.isFalse(identical(map1.sources.single, map2.sources.single));
  final frames1 = map1.lookupOffset(135).frames!;
  final frames2 = map2.lookupOffset(135).frames!;
  Expect.listEquals(frames1, frames2);
  for (int i = 0; i < frames1.length; i++) {
    Expect.equals(frames1[i].hashCode, frames2[i].hashCode);
  }

  // Token-level OriginalPosition.name does not affect SourceFrame equality.
  final withTokenName = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['f', 'localVar'],
    'mappings': encodeMappings([
      [
        [10, 0, 1, 2, 1],
        [20, 0, 1, 2],
      ],
    ]),
    'scopes': ['BFAAA,CKA'],
  });
  Expect.equals('localVar', withTokenName.lookupOffset(10).position!.name);
  Expect.isNull(withTokenName.lookupOffset(20).position!.name);
  Expect.listEquals(
    withTokenName.lookupOffset(10).frames!,
    withTokenName.lookupOffset(20).frames!,
  );

  // Per-field inequality across all 6 fields plus non-SourceFrame.
  final base = SourceFrame(
    name: 'f',
    uri: aDart,
    line: 1,
    column: 2,
    inlined: false,
    ignored: false,
  );
  Expect.equals(
    base,
    SourceFrame(name: 'f', uri: Uri.parse('a.dart'), line: 1, column: 2),
  );
  Expect.equals(
    base.hashCode,
    SourceFrame(
      name: 'f',
      uri: Uri.parse('a.dart'),
      line: 1,
      column: 2,
    ).hashCode,
  );
  Expect.notEquals(
    base,
    SourceFrame(name: 'g', uri: aDart, line: 1, column: 2),
  );
  Expect.notEquals(base, SourceFrame(uri: aDart, line: 1, column: 2));
  Expect.notEquals(
    base,
    SourceFrame(name: 'f', uri: bDart, line: 1, column: 2),
  );
  Expect.notEquals(base, const SourceFrame(name: 'f', line: 1, column: 2));
  Expect.notEquals(
    base,
    SourceFrame(name: 'f', uri: aDart, line: 2, column: 2),
  );
  Expect.notEquals(
    base,
    SourceFrame(name: 'f', uri: aDart, line: 1, column: 3),
  );
  Expect.notEquals(base, SourceFrame(name: 'f', uri: aDart));
  Expect.notEquals(
    base,
    SourceFrame(name: 'f', uri: aDart, line: 1, column: 2, inlined: true),
  );
  Expect.notEquals(
    base,
    SourceFrame(name: 'f', uri: aDart, line: 1, column: 2, ignored: true),
  );
  Expect.notEquals(base, 'f a.dart:1:2');

  // Constructor invariant assertions for half-null and negative coordinates.
  Expect.throwsAssertionError(() => SourceFrame(line: 0));
  Expect.throwsAssertionError(() => SourceFrame(column: 0));
  Expect.throwsAssertionError(() => SourceFrame(line: -1, column: 0));
  Expect.throwsAssertionError(() => SourceFrame(line: 0, column: -1));

  // LookupResult.frames is cached per LookupResult instance.
  final cachedResult = map1.lookupOffset(135);
  Expect.identical(cachedResult.frames, cachedResult.frames);

  // Returned frame lists are unmodifiable for both non-empty and empty hidden
  // results.
  Expect.throws<UnsupportedError>(() => frames1.add(const SourceFrame()));
  Expect.throws<UnsupportedError>(() => frames1[0] = const SourceFrame());
  final hiddenMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': <String>[],
    'mappings': '',
    'ranges': [
      encodeItems([
        [
          u(ScopesTag.generatedRangeStart),
          u(RangeFlag.isStackFrame | RangeFlag.isHidden),
          u(0),
        ],
        [u(ScopesTag.generatedRangeEnd), u(10)],
      ]),
    ],
  });
  final hiddenFrames = hiddenMap.lookupOffset(5).frames!;
  Expect.isTrue(hiddenFrames.isEmpty);
  Expect.throws<UnsupportedError>(() => hiddenFrames.add(const SourceFrame()));

  // SourceFrame.toString formats 0-based coordinates and surfaces markers.
  Expect.equals(
    'leaf a.dart:51:4',
    SourceFrame(name: 'leaf', uri: aDart, line: 51, column: 4).toString(),
  );
  Expect.equals(
    '<unknown> a.dart:12:4',
    SourceFrame(uri: aDart, line: 12, column: 4).toString(),
  );
  Expect.equals(
    'leaf (inlined) a.dart:51:4',
    SourceFrame(
      name: 'leaf',
      uri: aDart,
      line: 51,
      column: 4,
      inlined: true,
    ).toString(),
  );
  Expect.equals(
    'leaf (ignored) a.dart:51:4',
    SourceFrame(
      name: 'leaf',
      uri: aDart,
      line: 51,
      column: 4,
      ignored: true,
    ).toString(),
  );
  Expect.equals(
    'leaf (inlined) (ignored) a.dart:51:4',
    SourceFrame(
      name: 'leaf',
      uri: aDart,
      line: 51,
      column: 4,
      inlined: true,
      ignored: true,
    ).toString(),
  );
  Expect.equals(
    'outer a.dart',
    SourceFrame(name: 'outer', uri: aDart).toString(),
  );
  Expect.equals(
    'outer <unknown location>',
    const SourceFrame(name: 'outer').toString(),
  );
  Expect.equals(
    'f <unknown source>:3:1',
    const SourceFrame(name: 'f', line: 3, column: 1).toString(),
  );
}

void testReverseLookup() {
  const int sourceA = 0;
  const int sourceB = 1;

  const int targetLine = 10;
  const int otherLine = 11;
  const int unmappedLine = 12;
  const int targetColumn = 2;
  const int otherColumn = 5;
  const int unmappedColumn = 3;

  const int firstGeneratedLine = 0;
  const int secondGeneratedLine = 1;
  const int firstMatchColumn = 0;
  const int duplicateMatchColumn = 4;
  const int sameLineOtherColumn = 8;
  const int otherLineMatchColumn = 12;
  const int secondLineMatchColumn = 0;
  const int sourceBMatchColumn = 3;
  const int unmappedGeneratedColumn = 6;

  final sourceMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.js', 'b.js'],
    'mappings': encodeMappings([
      // Two entries at duplicateMatchColumn map to the same position.
      [
        [firstMatchColumn, sourceA, targetLine, targetColumn],
        [duplicateMatchColumn, sourceA, targetLine, targetColumn],
        [duplicateMatchColumn, sourceA, targetLine, targetColumn],
        [sameLineOtherColumn, sourceA, targetLine, otherColumn],
        [otherLineMatchColumn, sourceA, otherLine, 0],
      ],
      [
        [secondLineMatchColumn, sourceA, targetLine, targetColumn],
        [sourceBMatchColumn, sourceB, targetLine, targetColumn],
        [unmappedGeneratedColumn],
      ],
    ]),
  });
  final [a, b] = sourceMap.sources;

  // Line-only lookup returns every distinct generated position for that line
  // in generated order, deduplicating repeated positions.
  Expect.listEquals([
    const GeneratedPosition(firstGeneratedLine, firstMatchColumn),
    const GeneratedPosition(firstGeneratedLine, duplicateMatchColumn),
    const GeneratedPosition(firstGeneratedLine, sameLineOtherColumn),
    const GeneratedPosition(secondGeneratedLine, secondLineMatchColumn),
  ], sourceMap.generatedPositionsFor(a, targetLine));

  // Line-and-column lookup filters to targetColumn.
  Expect.listEquals([
    const GeneratedPosition(firstGeneratedLine, firstMatchColumn),
    const GeneratedPosition(firstGeneratedLine, duplicateMatchColumn),
    const GeneratedPosition(secondGeneratedLine, secondLineMatchColumn),
  ], sourceMap.generatedPositionsFor(a, targetLine, targetColumn));

  // Other lines and sources resolve independently.
  Expect.listEquals([
    const GeneratedPosition(firstGeneratedLine, otherLineMatchColumn),
  ], sourceMap.generatedPositionsFor(a, otherLine));
  Expect.listEquals([
    const GeneratedPosition(secondGeneratedLine, sourceBMatchColumn),
  ], sourceMap.generatedPositionsFor(b, targetLine));

  // There is no fallback to another line or column.
  Expect.listEquals(
    [],
    sourceMap.generatedPositionsFor(a, targetLine, unmappedColumn),
  );
  Expect.listEquals([], sourceMap.generatedPositionsFor(a, unmappedLine));

  // A Wasm source map gives byte offsets on line 0.
  final wasm = SourceMap.parseJson(wasmMap());
  Expect.listEquals([
    const GeneratedPosition(0, 100),
  ], wasm.generatedPositionsFor(wasm.sources.single, 10));

  // GeneratedPosition value equality, hashCode, and toString.
  final posA = GeneratedPosition(1, 2);
  final posB = GeneratedPosition(1, 2);
  final posC = GeneratedPosition(1, 3);
  Expect.equals(posA, posB);
  Expect.equals(posA.hashCode, posB.hashCode);
  Expect.notEquals(posA, posC);
  Expect.equals('1:2', '$posA');

  // A source map rejects sources belonging to another source map.
  Expect.throws<ArgumentError>(
    () => sourceMap.generatedPositionsFor(wasm.sources.single, targetLine),
  );
}

void testExtensions() {
  final withoutExtensions = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'mappings': '',
  });
  Expect.isTrue(withoutExtensions.extensions.isEmpty);
  Expect.throws<UnsupportedError>(
    () => withoutExtensions.extensions['x_extra'] = 1,
  );

  final dart2jsData = {
    'minified_names': {'global': 'Class0,0', 'instance': ''},
  };
  final json = <String, Object?>{
    'version': 3,
    'file': 'app.js',
    'sourceRoot': 'src/',
    'sources': ['a.dart'],
    'sourcesContent': ['void main() {}'],
    'names': ['String'],
    'ignoreList': [0],
    'mappings': 'AAAA',
    'x_org_dartlang_dart2js': dart2jsData,
    'debugId': '1234',
    'x_null': null,
  };
  final withExtensions = SourceMap.parseJson(json);

  // Mutating the input JSON map does not affect stored extensions.
  json['x_added_later'] = true;

  // Non-extension keys like debugId are not included in extensions.
  Expect.deepEquals({
    'x_org_dartlang_dart2js': dart2jsData,
    'x_null': null,
  }, withExtensions.extensions);
  Expect.isTrue(withExtensions.extensions.containsKey('x_null'));
  Expect.throws<UnsupportedError>(
    () => withExtensions.extensions['x_extra'] = 1,
  );
}

void testOptionalNullKeys() {
  final sourceMap = SourceMap.parseJson({
    'version': 3,
    'file': null,
    'sourceRoot': null,
    'sources': ['a.dart'],
    'sourcesContent': null,
    'names': null,
    'ignoreList': null,
    'scopes': null,
    'ranges': null,
    'mappings': 'AAAA',
  });
  Expect.isNull(sourceMap.generatedFileName);
  Expect.isNull(sourceMap.sourceRoot);
  Expect.listEquals([], sourceMap.names);
  Expect.equals(1, sourceMap.sources.length);
  Expect.isNull(sourceMap.sources.single.content);
  Expect.isFalse(sourceMap.sources.single.ignored);
  Expect.equals('0:0', describe(sourceMap.lookupOffset(0).position));
}

void testNonObjectJsonError() {
  final largeArray = '[${List.filled(1000, '0').join(',')}]';
  Expect.throws<FormatException>(
    () => SourceMap.parseJsonString(largeArray),
    (e) =>
        e.message.contains('Expected a JSON object') && e.message.length < 100,
  );
}

void testSafeToString() {
  // Non-string values delegate to Error.safeToString.
  Expect.equals('null', safeToString(null));
  Expect.equals('42', safeToString(42));
  Expect.equals('true', safeToString(true));
  Expect.equals(Error.safeToString([1, 2]), safeToString([1, 2]));

  // Strings up to width are not trimmed.
  final exactWidth = 'a' * 80;
  Expect.equals('"$exactWidth"', safeToString(exactWidth));

  // Strings longer than width take a sample centered on errorIndex.
  final hundred = List.generate(10, (i) => '$i' * 10).join();
  Expect.equals(100, hundred.length);

  final head = hundred.substring(0, 40);
  final middle = hundred.substring(30, 70);
  final tail = hundred.substring(60, 100);

  Expect.equals('"$head"(60)...', safeToString(hundred));
  Expect.equals('"$head"(60)...', safeToString(hundred, errorIndex: -5));
  Expect.equals('"$head"(60)...', safeToString(hundred, errorIndex: 10));
  Expect.equals('"$head"(60)...', safeToString(hundred, errorIndex: 20));
  Expect.equals(
    '...(30)"$middle"(30)...',
    safeToString(hundred, errorIndex: 50),
  );
  Expect.equals('...(60)"$tail"', safeToString(hundred, errorIndex: 80));
  Expect.equals('...(60)"$tail"', safeToString(hundred, errorIndex: 95));
  Expect.equals('...(60)"$tail"', safeToString(hundred, errorIndex: 100));
  Expect.equals('...(60)"$tail"', safeToString(hundred, errorIndex: 120));

  // Custom width and sample parameters, including sample >= length.
  Expect.equals(
    '...(3)"3456"(3)...',
    safeToString('0123456789', width: 8, sample: 4, errorIndex: 5),
  );
  Expect.equals(
    '"0123456789"',
    safeToString('0123456789', width: 8, sample: 12),
  );

  // Control characters and quotes inside the sample are escaped.
  final withEscapes = 'a\n"b${'x' * 100}';
  Expect.equals('"a\\n\\"b${'x' * 36}"(64)...', safeToString(withEscapes));

  // SourceMap JSON validation errors bound long string values.
  final huge = 'z' * 1000;
  Expect.throws<FormatException>(
    () => SourceMap.parseJson({
      'version': 3,
      'sources': ['a.dart'],
      'ignoreList': [huge],
      'mappings': '',
    }),
    (e) => e.message.contains('(960)...') && e.message.length < 150,
  );
}

void testComparePositions() {
  Expect.isTrue(comparePositions(0, 0, 0, 1) < 0);
  Expect.isTrue(comparePositions(0, 1, 0, 0) > 0);
  Expect.equals(0, comparePositions(3, 4, 3, 4));
  Expect.isTrue(comparePositions(-2, 0, 0x7FFFFFFF, 0) < 0);
  Expect.isTrue(comparePositions(0x7FFFFFFF, 0, -2, 0) > 0);
  if (!_jsNumbers) {
    final maxInt64 = int.parse('7fffffffffffffff', radix: 16);
    Expect.isTrue(comparePositions(-2, 0, maxInt64, 0) < 0);
    Expect.isTrue(comparePositions(maxInt64, 0, -2, 0) > 0);
    Expect.isTrue(comparePositions(0, -2, 0, maxInt64) < 0);
  }
}

void testVlqValidationAndDiagnostics() {
  // Valid 7-digit boundaries stay within 32-bit unsigned VLQ limits.
  final zeroScanner = VlqScanner('ggggggA');
  Expect.equals(0, zeroScanner.expectVlqs());
  Expect.equals(Token.end, zeroScanner.current);

  final maxPosScanner = VlqScanner('+/////D');
  Expect.equals(0x7FFFFFFF, maxPosScanner.expectVlqs());
  Expect.equals(Token.end, maxPosScanner.current);

  final maxNegScanner = VlqScanner('//////D');
  Expect.equals(-0x7FFFFFFF, maxNegScanner.expectVlqs());
  Expect.equals(Token.end, maxNegScanner.current);

  // Values reaching 2^32 or continuing past 7 digits produce Token.error.
  for (final bad in [
    'ggggggE',
    'ggggggI',
    '////////////f',
    'ggggggggggggggggggggA',
    'hhhhhhhhhhhhhhhhhhhB',
  ]) {
    Expect.equals(Token.error, VlqScanner(bad).current, bad);
    Expect.throws<FormatException>(
      () => SourceMap.parseJson({
        'version': 3,
        'sources': ['a.dart'],
        'mappings': 'AAAA;$bad;AAAA',
      }),
      null,
      bad,
    );
  }

  void expectMappingsError(String mappings, String expectedMessage) {
    Expect.throws<FormatException>(
      () => SourceMap.parseJson({
        'version': 3,
        'sources': ['a.dart'],
        'names': ['n'],
        'mappings': mappings,
      }),
      (e) => e.message == expectedMessage,
    );
  }

  expectMappingsError(',AAAA', 'Unexpected comma "," at 0');
  expectMappingsError('@', 'Unexpected character "@" at 0');
  expectMappingsError('AAAA@', 'Unexpected character "@" at 4');
  expectMappingsError('g', 'Unexpected malformed VLQ at 1');
  expectMappingsError('AAAA,g', 'Unexpected malformed VLQ at 6');
  expectMappingsError('AAAAAA', 'Unexpected vlq at 5');
  expectMappingsError('AAAAAgA', 'Unexpected vlq at 5');
  expectMappingsError('AAA', 'Unexpected end of input at 3');
}

void testMappingsRangeValidation() {
  Expect.throws<FormatException>(
    () => SourceMap.parseJson({'version': 3, 'mappings': ''}),
  );

  void expectBadMappings(
    String mappings, {
    List<String?> sources = const ['a.dart'],
    List<String> names = const ['n'],
  }) {
    Expect.throws<FormatException>(
      () => SourceMap.parseJson({
        'version': 3,
        'sources': sources,
        'names': names,
        'mappings': mappings,
      }),
      null,
      mappings,
    );
  }

  // Negative generated column and 32-bit overflow.
  expectBadMappings('D');
  expectBadMappings('+/////D,C');

  // Out-of-range and negative source indices.
  expectBadMappings('AAAA', sources: const []);
  expectBadMappings('ACAA', sources: const ['a.dart']);
  expectBadMappings('AAAA,CDAA');

  // Negative original line and column.
  expectBadMappings('AAAA,AADA');
  expectBadMappings('AAAA,AAAD');

  // Out-of-range and negative name indices.
  expectBadMappings('AAAAA', names: const []);
  expectBadMappings('AAAAA,AAAAD');
}

void testOverlappingScopesDecoding() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const scopeVars = ScopesTag.originalScopeVariables;
  const named = ScopeFlag.hasName;
  const function = ScopeFlag.hasName | ScopeFlag.isStackFrame;
  const neg = ScopeFlag.hasNegativeOffset;

  // Identical same-line spans for synthesized getter `x` and setter `x=`,
  // jumping backwards on the same line via `hasNegativeOffset`.
  final accessorsMap = {
    'version': 3,
    'sources': ['a.dart'],
    'names': ['C', 'x', 'this', 'x=', 'value'],
    'mappings': '',
    'scopes': [
      encodeItems([
        [u(scopeStart), u(named), u(0), u(0), s(0)],
        [u(scopeStart), u(function), u(2), u(2), s(1)],
        [u(scopeVars), s(2)],
        [u(scopeEnd), u(0), u(18)],
        [u(scopeStart), u(function | neg), u(0), u(18), s(2)],
        [u(scopeVars), s(0), s(2)],
        [u(scopeEnd), u(0), u(18)],
        [u(scopeEnd), u(3), u(1)],
      ]),
    ],
  };
  final expectedAccessors = [
    {
      'start': {'line': 0, 'column': 0},
      'end': {'line': 5, 'column': 1},
      'name': 'C',
      'kind': null,
      'isStackFrame': false,
      'variables': <String>[],
      'children': [
        {
          'start': {'line': 2, 'column': 2},
          'end': {'line': 2, 'column': 20},
          'name': 'x',
          'kind': null,
          'isStackFrame': true,
          'variables': ['this'],
          'children': <Object?>[],
        },
        {
          'start': {'line': 2, 'column': 2},
          'end': {'line': 2, 'column': 20},
          'name': 'x=',
          'kind': null,
          'isStackFrame': true,
          'variables': ['this', 'value'],
          'children': <Object?>[],
        },
      ],
    },
  ];
  for (final eager in [false, true]) {
    final sourceMap = SourceMap.parseJson(accessorsMap, eager: eager);
    final sources = sourceMap.toDebugJson()['sources'] as List<Object?>;
    final source = sources.single as Map<String, Object?>;
    Expect.deepEquals(expectedAccessors, source['rootScopes']);
  }

  // Multi-line backwards jump with a non-zero absolute column, modeling a
  // primary constructor `Pos` spanning past its sibling `atOrigin`.
  final constructorMap = {
    'version': 3,
    'sources': ['pos.dart'],
    'names': ['Pos', 'atOrigin'],
    'mappings': '',
    'scopes': [
      encodeItems([
        [u(scopeStart), u(0), u(1), u(0)],
        [u(scopeStart), u(function), u(0), u(6), s(0)],
        [u(scopeStart), u(0), u(4), u(7)],
        [u(scopeEnd), u(4), u(3)],
        [u(scopeEnd), u(0), u(0)],
        [u(scopeStart), u(function | neg), u(6), u(2), s(1)],
        [u(scopeEnd), u(0), u(36)],
        [u(scopeEnd), u(7), u(1)],
      ]),
    ],
  };
  final constructorSources =
      SourceMap.parseJson(constructorMap, eager: true).toDebugJson()['sources']
          as List<Object?>;
  final constructorRoots =
      (constructorSources.single as Map<String, Object?>)['rootScopes']
          as List<Object?>;
  Expect.deepEquals([
    {
      'start': {'line': 1, 'column': 0},
      'end': {'line': 10, 'column': 1},
      'name': null,
      'kind': null,
      'isStackFrame': false,
      'variables': <String>[],
      'children': [
        {
          'start': {'line': 1, 'column': 6},
          'end': {'line': 9, 'column': 3},
          'name': 'Pos',
          'kind': null,
          'isStackFrame': true,
          'variables': <String>[],
          'children': [
            {
              'start': {'line': 5, 'column': 7},
              'end': {'line': 9, 'column': 3},
              'name': null,
              'kind': null,
              'isStackFrame': false,
              'variables': <String>[],
              'children': <Object?>[],
            },
          ],
        },
        {
          'start': {'line': 3, 'column': 2},
          'end': {'line': 3, 'column': 38},
          'name': 'atOrigin',
          'kind': null,
          'isStackFrame': true,
          'variables': <String>[],
          'children': <Object?>[],
        },
      ],
    },
  ], constructorRoots);

  // A sibling starting before an earlier sibling, plus `hasNegativeOffset`
  // with a zero offset, and overlapping root scopes.
  final outOfOrderMap = {
    'version': 3,
    'sources': ['a.dart', 'b.dart'],
    'names': ['atOrigin', 'Pos', 'a', 'b'],
    'mappings': '',
    'scopes': [
      encodeItems([
        [u(scopeStart), u(0), u(1), u(0)],
        [u(scopeStart), u(function), u(2), u(2), s(0)],
        [u(scopeEnd), u(0), u(36)],
        [u(scopeStart), u(function | neg), u(2), u(6), s(1)],
        [u(scopeStart), u(neg), u(0), u(0)],
        [u(scopeEnd), u(0), u(0)],
        [u(scopeEnd), u(8), u(3)],
        [u(scopeEnd), u(1), u(1)],
      ]),
      encodeItems([
        [u(scopeStart), u(function), u(5), u(4), s(2)],
        [u(scopeEnd), u(5), u(0)],
        [u(scopeStart), u(function | neg), u(8), u(3), s(1)],
        [u(scopeEnd), u(6), u(5)],
      ]),
    ],
  };
  final outOfOrderSources =
      SourceMap.parseJson(outOfOrderMap, eager: true).toDebugJson()['sources']
          as List<Object?>;
  final sourceA = outOfOrderSources[0] as Map<String, Object?>;
  final parentChildren =
      ((sourceA['rootScopes'] as List<Object?>).single
              as Map<String, Object?>)['children']
          as List<Object?>;
  final posScope = parentChildren[1] as Map<String, Object?>;
  Expect.deepEquals({'line': 1, 'column': 6}, posScope['start']);
  Expect.deepEquals({'line': 9, 'column': 3}, posScope['end']);
  final emptyChild =
      (posScope['children'] as List<Object?>).single as Map<String, Object?>;
  Expect.deepEquals({'line': 1, 'column': 6}, emptyChild['start']);
  Expect.deepEquals({'line': 1, 'column': 6}, emptyChild['end']);

  final sourceB = outOfOrderSources[1] as Map<String, Object?>;
  final rootsB = sourceB['rootScopes'] as List<Object?>;
  Expect.equals(2, rootsB.length);
  Expect.deepEquals({
    'line': 5,
    'column': 4,
  }, (rootsB[0] as Map<String, Object?>)['start']);
  Expect.deepEquals({
    'line': 2,
    'column': 3,
  }, (rootsB[1] as Map<String, Object?>)['start']);
  Expect.deepEquals({
    'line': 8,
    'column': 5,
  }, (rootsB[1] as Map<String, Object?>)['end']);
}

void testOverlappingScopeFrames() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const rangeStart = ScopesTag.generatedRangeStart;
  const rangeEnd = ScopesTag.generatedRangeEnd;
  const named = ScopeFlag.hasName;
  const function = ScopeFlag.hasName | ScopeFlag.isStackFrame;
  const neg = ScopeFlag.hasNegativeOffset;
  const generatedFunction = RangeFlag.hasDefinition | RangeFlag.isStackFrame;

  // With generated ranges, identical-span siblings `x` and `x=` resolve by
  // their range definitions.
  final accessorsScopes = encodeItems([
    [u(scopeStart), u(named), u(0), u(0), s(0)],
    [u(scopeStart), u(function), u(2), u(2), s(1)],
    [u(scopeEnd), u(0), u(18)],
    [u(scopeStart), u(function | neg), u(0), u(18), s(1)],
    [u(scopeEnd), u(0), u(18)],
    [u(scopeEnd), u(3), u(1)],
  ]);
  final accessorsWithRanges = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['C', 'x', 'x='],
    'mappings': encodeMappings([
      [
        [100, 0, 2, 5],
        [200, 0, 2, 5],
      ],
    ]),
    'scopes': [accessorsScopes],
    'ranges': [
      encodeItems([
        [u(rangeStart), u(generatedFunction), u(100), s(0), s(1)],
        [u(rangeEnd), u(50)],
        [u(rangeStart), u(generatedFunction), u(50), s(0), s(1)],
        [u(rangeEnd), u(50)],
      ]),
    ],
  });
  final aDart = Uri.parse('a.dart');
  final posDart = Uri.parse('pos.dart');
  Expect.listEquals([
    SourceFrame(name: 'x', uri: aDart, line: 2, column: 5),
  ], accessorsWithRanges.lookupOffset(100).frames!);
  Expect.listEquals([
    SourceFrame(name: 'x=', uri: aDart, line: 2, column: 5),
  ], accessorsWithRanges.lookupOffset(200).frames!);

  // Without generated ranges, an exact tie on span and depth picks the first
  // sibling in pre-order.
  final accessorsWithoutRanges = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['C', 'x', 'x='],
    'mappings': encodeMappings([
      [
        [100, 0, 2, 5],
      ],
    ]),
    'scopes': [accessorsScopes],
  });
  Expect.listEquals([
    SourceFrame(name: 'x', uri: aDart, line: 2, column: 5),
  ], accessorsWithoutRanges.lookupOffset(100).frames!);

  // Without generated ranges, the narrower sibling `atOrigin` beats `Pos` in
  // both sibling orders, while positions outside `atOrigin` resolve to `Pos`.
  final posThenAtOrigin = encodeItems([
    [u(scopeStart), u(0), u(1), u(0)],
    [u(scopeStart), u(function), u(0), u(6), s(0)],
    [u(scopeStart), u(0), u(4), u(7)],
    [u(scopeEnd), u(4), u(3)],
    [u(scopeEnd), u(0), u(0)],
    [u(scopeStart), u(function | neg), u(6), u(2), s(1)],
    [u(scopeEnd), u(0), u(36)],
    [u(scopeEnd), u(7), u(1)],
  ]);
  final atOriginThenPos = encodeItems([
    [u(scopeStart), u(0), u(1), u(0)],
    [u(scopeStart), u(function), u(2), u(2), s(1)],
    [u(scopeEnd), u(0), u(36)],
    [u(scopeStart), u(function | neg), u(2), u(6), s(-1)],
    [u(scopeStart), u(0), u(4), u(7)],
    [u(scopeEnd), u(4), u(3)],
    [u(scopeEnd), u(0), u(0)],
    [u(scopeEnd), u(1), u(1)],
  ]);
  for (final scopes in [posThenAtOrigin, atOriginThenPos]) {
    final sourceMap = SourceMap.parseJson({
      'version': 3,
      'sources': ['pos.dart'],
      'names': ['Pos', 'atOrigin'],
      'mappings': encodeMappings([
        [
          [10, 0, 1, 10],
          [20, 0, 3, 20],
          [30, 0, 6, 10],
        ],
      ]),
      'scopes': [scopes],
    });
    Expect.listEquals([
      SourceFrame(name: 'Pos', uri: posDart, line: 1, column: 10),
    ], sourceMap.lookupOffset(10).frames!);
    Expect.listEquals([
      SourceFrame(name: 'atOrigin', uri: posDart, line: 3, column: 20),
    ], sourceMap.lookupOffset(20).frames!);
    Expect.listEquals([
      SourceFrame(name: 'Pos', uri: posDart, line: 6, column: 10),
    ], sourceMap.lookupOffset(30).frames!);
  }

  // A deeper child inside an earlier sibling beats a wider later sibling, and
  // a same-span child beats a same-span sibling in both orders.
  final deeperChildSourceMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['outer', 'inner', 'other'],
    'mappings': encodeMappings([
      [
        [10, 0, 5, 0],
      ],
    ]),
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(1), u(0), s(0)],
        [u(scopeStart), u(function), u(3), u(0), s(1)],
        [u(scopeEnd), u(2), u(0)],
        [u(scopeEnd), u(4), u(0)],
        [u(scopeStart), u(function | neg), u(9), u(0), s(1)],
        [u(scopeEnd), u(9), u(0)],
      ]),
    ],
  });
  Expect.listEquals([
    SourceFrame(name: 'inner', uri: aDart, line: 5, column: 0),
  ], deeperChildSourceMap.lookupOffset(10).frames!);

  final sameSpanChildFirst = encodeItems([
    [u(scopeStart), u(function), u(1), u(0), s(0)],
    [u(scopeStart), u(function), u(0), u(0), s(1)],
    [u(scopeEnd), u(9), u(0)],
    [u(scopeEnd), u(0), u(0)],
    [u(scopeStart), u(function | neg), u(9), u(0), s(1)],
    [u(scopeEnd), u(9), u(0)],
  ]);
  final sameSpanSiblingFirst = encodeItems([
    [u(scopeStart), u(function), u(1), u(0), s(2)],
    [u(scopeEnd), u(9), u(0)],
    [u(scopeStart), u(function | neg), u(9), u(0), s(-2)],
    [u(scopeStart), u(function), u(0), u(0), s(1)],
    [u(scopeEnd), u(9), u(0)],
    [u(scopeEnd), u(0), u(0)],
  ]);
  for (final scopes in [sameSpanChildFirst, sameSpanSiblingFirst]) {
    final sourceMap = SourceMap.parseJson({
      'version': 3,
      'sources': ['a.dart'],
      'names': ['a', 'aInner', 'b'],
      'mappings': encodeMappings([
        [
          [10, 0, 5, 0],
        ],
      ]),
      'scopes': [scopes],
    });
    Expect.listEquals([
      SourceFrame(name: 'aInner', uri: aDart, line: 5, column: 0),
    ], sourceMap.lookupOffset(10).frames!);
  }

  // Partial overlap prefers the later start, out-of-order root scopes are
  // found, and a narrower non-stack-frame sibling does not shadow a stack
  // frame.
  final rootsSourceMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['first', 'second', 'block'],
    'mappings': encodeMappings([
      [
        [10, 0, 2, 0],
        [20, 0, 7, 0],
        [30, 0, 12, 0],
      ],
    ]),
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(5), u(0), s(0)],
        [u(scopeEnd), u(10), u(0)],
        [u(scopeStart), u(function | neg), u(14), u(0), s(1)],
        [u(scopeEnd), u(9), u(0)],
        [u(scopeStart), u(named | neg), u(4), u(0), s(1)],
        [u(scopeEnd), u(2), u(0)],
      ]),
    ],
  });
  Expect.listEquals([
    SourceFrame(name: 'second', uri: aDart, line: 2, column: 0),
  ], rootsSourceMap.lookupOffset(10).frames!);
  Expect.listEquals([
    SourceFrame(name: 'first', uri: aDart, line: 7, column: 0),
  ], rootsSourceMap.lookupOffset(20).frames!);
  Expect.listEquals([
    SourceFrame(name: 'first', uri: aDart, line: 12, column: 0),
  ], rootsSourceMap.lookupOffset(30).frames!);
}

void testScopeFrameBoundariesAndAnonymous() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const function = ScopeFlag.hasName | ScopeFlag.isStackFrame;
  const anonymousFunction = ScopeFlag.isStackFrame;
  final aDart = Uri.parse('a.dart');

  final sourceMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['first', 'empty', 'second', 'outer', 'localVar', 'outsideName'],
    'mappings': encodeMappings([
      [
        // Exact start of `first` at 0:2.
        [10, 0, 0, 2, 4],
        // Exact end of `first` and exact start of `empty` and `second` at 0:10.
        [20, 0, 0, 10, 4],
        // Exact end of `second` at 2:5, outside all scopes, with mapping name.
        [30, 0, 2, 5, 5],
        // Outside all scopes without a mapping name.
        [40, 0, 3, 0],
        // Inside anonymous stack-frame scope inside `outer`, with mapping name.
        [50, 0, 12, 4, 4],
        // Inside the same anonymous scope without a mapping name.
        [60, 0, 12, 8],
        // Inside `outer`, outside the anonymous child.
        [70, 0, 15, 0, 4],
      ],
    ]),
    'scopes': [
      encodeItems([
        // `first`: 0:2..0:10.
        [u(scopeStart), u(function), u(0), u(2), s(0)],
        [u(scopeEnd), u(0), u(8)],
        // `empty`: zero-length stack-frame scope 0:10..0:10.
        [u(scopeStart), u(function), u(0), u(0), s(1)],
        [u(scopeEnd), u(0), u(0)],
        // `second`: 0:10..2:5.
        [u(scopeStart), u(function), u(0), u(0), s(1)],
        [u(scopeEnd), u(2), u(5)],
        // `outer`: 10:0..20:0 containing anonymous stack-frame scope 12:0..14:0.
        [u(scopeStart), u(function), u(8), u(0), s(1)],
        [u(scopeStart), u(anonymousFunction), u(2), u(0)],
        [u(scopeEnd), u(2), u(0)],
        [u(scopeEnd), u(6), u(0)],
      ]),
    ],
  });

  // Start-inclusive and end-exclusive boundaries; zero-length `empty` is
  // excluded at 0:10 so `second` wins.
  Expect.listEquals([
    SourceFrame(name: 'first', uri: aDart, line: 0, column: 2),
  ], sourceMap.lookupOffset(10).frames!);
  Expect.listEquals([
    SourceFrame(name: 'second', uri: aDart, line: 0, column: 10),
  ], sourceMap.lookupOffset(20).frames!);

  // Outside all stack-frame scopes falls back to mapping name or null.
  Expect.listEquals([
    SourceFrame(name: 'outsideName', uri: aDart, line: 2, column: 5),
  ], sourceMap.lookupOffset(30).frames!);
  Expect.listEquals([
    SourceFrame(uri: aDart, line: 3, column: 0),
  ], sourceMap.lookupOffset(40).frames!);

  // Anonymous stack-frame scope yields null name rather than leaking the
  // mapping identifier name or enclosing function name.
  Expect.listEquals([
    SourceFrame(uri: aDart, line: 12, column: 4),
  ], sourceMap.lookupOffset(50).frames!);
  Expect.listEquals([
    SourceFrame(uri: aDart, line: 12, column: 8),
  ], sourceMap.lookupOffset(60).frames!);
  Expect.listEquals([
    SourceFrame(name: 'outer', uri: aDart, line: 15, column: 0),
  ], sourceMap.lookupOffset(70).frames!);
}

void testInvalidOverlappingScopes() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const neg = ScopeFlag.hasNegativeOffset;

  void expectInvalid(String scopes) {
    Map<String, Object?> map() => {
      'version': 3,
      'sources': ['a.dart'],
      'mappings': '',
      'scopes': [scopes],
    };
    final lazy = SourceMap.parseJson(map());
    Expect.throws<FormatException>(lazy.toDebugJson);
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(map(), eager: true),
    );
  }

  // Negative accumulated line.
  expectInvalid(
    encodeItems([
      [u(scopeStart), u(neg), u(1), u(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
  );

  // Negative accumulated column on the same line.
  expectInvalid(
    encodeItems([
      [u(scopeStart), u(0), u(2), u(5)],
      [u(scopeEnd), u(0), u(3)],
      [u(scopeStart), u(neg), u(0), u(9)],
      [u(scopeEnd), u(0), u(1)],
    ]),
  );

  // Child starts before parent on the same line.
  expectInvalid(
    encodeItems([
      [u(scopeStart), u(0), u(2), u(5)],
      [u(scopeStart), u(neg), u(0), u(1)],
      [u(scopeEnd), u(0), u(5)],
      [u(scopeEnd), u(0), u(1)],
    ]),
  );

  // Child starts before parent on an earlier line.
  expectInvalid(
    encodeItems([
      [u(scopeStart), u(0), u(5), u(0)],
      [u(scopeStart), u(neg), u(1), u(10)],
      [u(scopeEnd), u(2), u(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
  );

  // Parent ends before an earlier child ends, even though it ends after its
  // last child.
  expectInvalid(
    encodeItems([
      [u(scopeStart), u(0), u(1), u(0)],
      [u(scopeStart), u(0), u(0), u(0)],
      [u(scopeEnd), u(19), u(0)],
      [u(scopeStart), u(neg), u(18), u(0)],
      [u(scopeEnd), u(3), u(0)],
      [u(scopeEnd), u(5), u(0)],
    ]),
  );
}

void testScopeValidation() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const scopeVars = ScopesTag.originalScopeVariables;

  void expectInvalidScope(String encoded, {List<String> names = const []}) {
    final json = {
      'version': 3,
      'sources': ['a.dart'],
      'names': names,
      'mappings': '',
      'scopes': [encoded],
    };
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(json, eager: true),
    );
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(json).toDebugJson(),
    );
  }

  // Out-of-bounds and negative scope name, kind, and variable indexes throw
  // FormatException.
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(ScopeFlag.hasName), u(0), u(0), s(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(ScopeFlag.hasKind), u(0), u(0), s(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0)],
      [u(scopeVars), s(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(ScopeFlag.hasName), u(0), u(0), s(-1)],
      [u(scopeEnd), u(1), u(0)],
    ]),
    names: const ['x'],
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(ScopeFlag.hasKind), u(0), u(0), s(-1)],
      [u(scopeEnd), u(1), u(0)],
    ]),
    names: const ['x'],
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0)],
      [u(scopeVars), s(-1)],
      [u(scopeEnd), u(1), u(0)],
    ]),
    names: const ['x'],
  );

  // Duplicate or misplaced OriginalScopeVariables throw FormatException.
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0)],
      [u(scopeVars)],
      [u(scopeVars)],
      [u(scopeEnd), u(1), u(0)],
    ]),
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0)],
      [u(scopeStart), u(0), u(0), u(0)],
      [u(scopeEnd), u(0), u(0)],
      [u(scopeVars), s(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
    names: const ['x'],
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0)],
      [u(ScopesTag.vendorExtension)],
      [u(scopeVars), s(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
    names: const ['x'],
  );

  // Leading, repeated, trailing, and lone commas throw FormatException.
  expectInvalidScope(',BAAA,CAA');
  expectInvalidScope('BAAA,,CAA');
  expectInvalidScope('BAAA,CAA,');
  expectInvalidScope('V,');
  expectInvalidScope('BAAA,');
  expectInvalidScope(',');

  // Position coordinates exceeding 0x7FFFFFFF throw FormatException.
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0x80000000), u(0)],
      [u(scopeEnd), u(0), u(0)],
    ]),
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0x80000000)],
      [u(scopeEnd), u(0), u(0)],
    ]),
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0x7FFFFFFF), u(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
  );
  expectInvalidScope(
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0x7FFFFFFF)],
      [u(scopeEnd), u(0), u(1)],
    ]),
  );

  // Nesting up to 512 succeeds; 513 throws FormatException.
  String nestedScopes(int depth) => [
    ...List.filled(depth - 1, 'BAAA'),
    'BFAAA',
    'CBA',
    ...List.filled(depth - 1, 'CAA'),
  ].join(',');

  final maxDepthMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['f'],
    'mappings': 'AAAA',
    'scopes': [nestedScopes(512)],
  }, eager: true);
  Expect.listEquals([
    SourceFrame(name: 'f', uri: Uri.parse('a.dart'), line: 0, column: 0),
  ], maxDepthMap.lookupOffset(0).frames!);
  Expect.isTrue(jsonEncode(maxDepthMap.toDebugJson()).isNotEmpty);

  expectInvalidScope(nestedScopes(513));
}

void testDecodedScopesUnmodifiable() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const scopeVars = ScopesTag.originalScopeVariables;

  const emptyScopes = DecodedScopes.empty;
  Expect.equals(0, emptyScopes.length);
  Expect.isTrue(emptyScopes.roots.isEmpty);

  final decoded = ScopesDecoder.decode(
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0)],
      [u(scopeVars), s(0)],
      [u(scopeStart), u(0), u(1), u(0)],
      [u(scopeEnd), u(1), u(0)],
      [u(scopeEnd), u(1), u(0)],
    ]),
    const ['x'],
  );
  final root = decoded.roots.single;
  final child = root.children.single;
  Expect.equals(2, decoded.length);
  Expect.identical(root, decoded[const ScopeIndex(0)]);
  Expect.identical(child, decoded[const ScopeIndex(1)]);
  Expect.isTrue(child.variables.isEmpty);
  Expect.throws<UnsupportedError>(() => decoded.roots[0] = root);
  Expect.throws<UnsupportedError>(() => root.children[0] = root);
  Expect.throws<UnsupportedError>(() => root.variables[0] = 'y');
  Expect.throws<UnsupportedError>(() => child.variables.add('z'));
}

void testDecodedRangesUnmodifiable() {
  const rangeStart = ScopesTag.generatedRangeStart;
  const rangeEnd = ScopesTag.generatedRangeEnd;
  const rangeBindings = ScopesTag.generatedRangeBindings;
  const subRangeBinding = ScopesTag.generatedSubRangeBinding;

  final segment = RangeSegment(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(rangeBindings), u(1)],
      [u(subRangeBinding), u(2), u(0), u(1), u(1)],
      [u(rangeStart), u(0), u(2)],
      [u(rangeEnd), u(3)],
      [u(rangeEnd), u(5)],
    ]),
    const ['r0'],
    sourceCount: 1,
  );
  final root = segment.roots.single;
  final child = root.children.single;
  Expect.equals(const GeneratedPosition(0, 0), segment.start);
  Expect.equals(3, root.bindings.length);
  Expect.isTrue(root.bindings[1].isEmpty);
  Expect.isTrue(child.bindings.isEmpty);
  Expect.throws<UnsupportedError>(() => segment.roots[0] = root);
  Expect.throws<UnsupportedError>(() => root.children[0] = root);
  Expect.throws<UnsupportedError>(() => root.bindings[0] = const []);
  Expect.throws<UnsupportedError>(
    () => root.bindings[0][0] = const BindingRecord(0, 0, null),
  );
  Expect.throws<UnsupportedError>(
    () => root.bindings[1].add(const BindingRecord(0, 0, null)),
  );
  Expect.throws<UnsupportedError>(() => child.bindings.add(const []));
}

void testRangeLookupEdgeCases() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const function = ScopeFlag.hasName | ScopeFlag.isStackFrame;
  const rangeStart = ScopesTag.generatedRangeStart;
  const rangeEnd = ScopesTag.generatedRangeEnd;
  const callSite = ScopesTag.generatedRangeCallSite;
  const defined = RangeFlag.hasDefinition;
  const generatedFunction = defined | RangeFlag.isStackFrame;

  final map = {
    'version': 3,
    'sources': ['a.dart'],
    'names': ['outer', 'empty', 'sibling', 'inner', 'seg2'],
    'mappings': encodeMappings([
      [
        [10, 0, 22, 0],
        [20, 0, 5, 0],
        [30, 0, 32, 0],
        [75, 0, 6, 0],
        [110, 0, 42, 0],
      ],
    ]),
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(0), u(0), s(0)],
        [u(scopeEnd), u(10), u(0)],
        [u(scopeStart), u(function), u(0), u(0), s(1)],
        [u(scopeEnd), u(10), u(0)],
        [u(scopeStart), u(function), u(0), u(0), s(1)],
        [u(scopeEnd), u(10), u(0)],
        [u(scopeStart), u(function), u(0), u(0), s(1)],
        [u(scopeEnd), u(10), u(0)],
        [u(scopeStart), u(function), u(0), u(0), s(1)],
        [u(scopeEnd), u(10), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        // Enclosing outer range from 0 to 50.
        [u(rangeStart), u(generatedFunction), u(0), s(0), s(0)],
        // Empty sibling from 10 to 10 before non-empty sibling from 10 to 20.
        [u(rangeStart), u(defined), u(10), s(0), s(1)],
        [u(callSite), u(0), u(1), u(0)],
        [u(rangeEnd), u(0)],
        [u(rangeStart), u(defined), u(0), s(0), s(1)],
        [u(callSite), u(0), u(2), u(0)],
        [u(rangeEnd), u(10)],
        // Empty sibling from 20 to 20 after non-empty sibling.
        [u(rangeStart), u(defined), u(0), s(0), s(-1)],
        [u(callSite), u(0), u(3), u(0)],
        [u(rangeEnd), u(0)],
        // Nested ranges sharing the exact span from 30 to 40.
        [u(rangeStart), u(defined), u(10), s(0), s(1)],
        [u(callSite), u(0), u(4), u(0)],
        [u(rangeStart), u(defined), u(0), s(0), s(1)],
        [u(callSite), u(0), u(21), u(0)],
        [u(rangeEnd), u(10)],
        [u(rangeEnd), u(0)],
        [u(rangeEnd), u(10)],
      ]),
      encodeItems([
        // Second segment starting after a gap, from 100 to 120.
        [u(rangeStart), u(generatedFunction), u(100), s(0), s(4)],
        [u(rangeEnd), u(20)],
      ]),
    ],
  };

  final aDart = Uri.parse('a.dart');
  for (final eager in [false, true]) {
    final sourceMap = SourceMap.parseJson(map, eager: eager);
    List<SourceFrame>? framesAt(int offset) =>
        sourceMap.lookupOffset(offset).frames;

    Expect.listEquals([
      SourceFrame(
        name: 'sibling',
        uri: aDart,
        line: 22,
        column: 0,
        inlined: true,
      ),
      SourceFrame(name: 'outer', uri: aDart, line: 2, column: 0),
    ], framesAt(10)!);
    Expect.listEquals([
      SourceFrame(name: 'outer', uri: aDart, line: 5, column: 0),
    ], framesAt(20)!);
    Expect.listEquals([
      SourceFrame(
        name: 'inner',
        uri: aDart,
        line: 32,
        column: 0,
        inlined: true,
      ),
      SourceFrame(
        name: 'sibling',
        uri: aDart,
        line: 21,
        column: 0,
        inlined: true,
      ),
      SourceFrame(name: 'outer', uri: aDart, line: 4, column: 0),
    ], framesAt(30)!);
    Expect.listEquals([
      SourceFrame(name: 'outer', uri: aDart, line: 6, column: 0),
    ], framesAt(75)!);
    Expect.listEquals([
      SourceFrame(name: 'seg2', uri: aDart, line: 42, column: 0),
    ], framesAt(110)!);

    // A range with no mapping at or before the offset still resolves frames.
    final result = sourceMap.lookupOffset(5);
    Expect.isNull(result.position);
    Expect.listEquals([SourceFrame(name: 'outer', uri: aDart)], result.frames!);
  }
}

void testRangeValidation() {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const function = ScopeFlag.hasName | ScopeFlag.isStackFrame;
  const rangeStart = ScopesTag.generatedRangeStart;
  const rangeEnd = ScopesTag.generatedRangeEnd;
  const rangeBindings = ScopesTag.generatedRangeBindings;
  const subRangeBinding = ScopesTag.generatedSubRangeBinding;
  const callSite = ScopesTag.generatedRangeCallSite;

  void expectInvalidRange(
    String encoded, {
    List<String> sources = const ['a.dart'],
    List<String> names = const [],
    List<String?>? scopes,
  }) {
    final json = {
      'version': 3,
      'sources': sources,
      'names': names,
      'mappings': '',
      'scopes': ?scopes,
      'ranges': [encoded],
    };
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(json, eager: true),
    );
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(json).toDebugJson(),
    );
  }

  // Out-of-bounds binding expression indexes throw FormatException.
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(rangeBindings), u(1)],
      [u(rangeEnd), u(10)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(subRangeBinding), u(0), u(0), u(1), u(1)],
      [u(rangeEnd), u(10)],
    ]),
  );

  // Negative and out-of-bounds definition source indexes throw FormatException.
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(RangeFlag.hasDefinition), u(0), s(-1), u(0)],
      [u(rangeEnd), u(10)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(RangeFlag.hasDefinition), u(0), s(1), u(0)],
      [u(rangeEnd), u(10)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(RangeFlag.hasDefinition), u(0), s(0), s(0)],
      [u(rangeEnd), u(10)],
    ]),
    sources: const [],
  );

  // Negative definition scope index throws FormatException.
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(RangeFlag.hasDefinition), u(0), s(0), s(-1)],
      [u(rangeEnd), u(10)],
    ]),
  );

  // Out-of-bounds definition scope index throws FormatException instead of
  // RangeError when scopes are omitted, null, or shorter than the index.
  for (final scopes in <List<String?>?>[
    null,
    [null],
    [
      encodeItems([
        [u(scopeStart), u(function), u(0), u(0), s(0)],
        [u(scopeEnd), u(5), u(0)],
      ]),
    ],
  ]) {
    final outOfBoundsScopeIndex = scopes != null && scopes.single != null
        ? 1
        : 0;
    final json = {
      'version': 3,
      'sources': ['a.dart'],
      'names': ['f'],
      'mappings': 'AAAA',
      'scopes': ?scopes,
      'ranges': [
        encodeItems([
          [
            u(rangeStart),
            u(RangeFlag.hasDefinition | RangeFlag.isStackFrame),
            u(0),
            s(0),
            s(outOfBoundsScopeIndex),
          ],
          [u(rangeEnd), u(10)],
        ]),
      ],
    };
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(json, eager: true),
    );
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(json).toDebugJson(),
    );
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(json).lookupOffset(0).frames,
    );
  }

  // Out-of-bounds absolute call-site source indexes throw FormatException.
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(callSite), u(1), u(0), u(0)],
      [u(rangeEnd), u(10)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(callSite), u(0), u(0), u(0)],
      [u(rangeEnd), u(10)],
    ]),
    sources: const [],
  );

  // Relative call sites without an enclosing stack-frame range throw
  // FormatException under lazy lookup, toDebugJson, and eager parsing.
  final nonStackFrameScopes = [
    encodeItems([
      [u(scopeStart), u(0), u(0), u(0)],
      [u(scopeEnd), u(10), u(0)],
    ]),
  ];
  for (final callSiteItem in [
    [u(callSite), u(2)],
    [u(callSite), u(1), u(2)],
  ]) {
    for (final encoded in [
      encodeItems([
        [u(rangeStart), u(0), u(0)],
        callSiteItem,
        [u(rangeEnd), u(10)],
      ]),
      encodeItems([
        [u(rangeStart), u(RangeFlag.hasDefinition), u(0), s(0), s(0)],
        [u(rangeStart), u(0), u(0)],
        [u(rangeStart), u(0), u(0)],
        callSiteItem,
        [u(rangeEnd), u(5)],
        [u(rangeEnd), u(2)],
        [u(rangeEnd), u(3)],
      ]),
    ]) {
      final json = {
        'version': 3,
        'sources': ['a.dart'],
        'names': <String>[],
        'mappings': 'AAAA',
        'scopes': nonStackFrameScopes,
        'ranges': [encoded],
      };
      Expect.throws<FormatException>(
        () => SourceMap.parseJson(json, eager: true),
      );
      Expect.throws<FormatException>(
        () => SourceMap.parseJson(json).toDebugJson(),
      );
      Expect.throws<FormatException>(
        () => SourceMap.parseJson(json).lookupOffset(0).frames,
      );
    }
  }

  // Position coordinates exceeding 0x7FFFFFFF throw FormatException in range
  // starts, range ends, sub-range bindings, call sites, and firstStart.
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(RangeFlag.hasLine), u(0x80000000), u(0)],
      [u(rangeEnd), u(0)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0x80000000)],
      [u(rangeEnd), u(0)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(RangeFlag.hasLine), u(0x7FFFFFFF), u(0)],
      [u(rangeEnd), u(1), u(0)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0x7FFFFFFF)],
      [u(rangeEnd), u(1)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(RangeFlag.hasLine), u(0x7FFFFFFF), u(0)],
      [u(subRangeBinding), u(0), u(1), u(0), u(0)],
      [u(rangeEnd), u(0)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0x7FFFFFFF)],
      [u(subRangeBinding), u(0), u(0), u(1), u(0)],
      [u(rangeEnd), u(0)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(callSite), u(0), u(0x80000000), u(0)],
      [u(rangeEnd), u(1)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(callSite), u(0), u(0), u(0x80000000)],
      [u(rangeEnd), u(1)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(callSite), u(0x80000000), u(0)],
      [u(rangeEnd), u(1)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(callSite), u(0), u(0x80000000)],
      [u(rangeEnd), u(1)],
    ]),
  );
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(callSite), u(0x80000000)],
      [u(rangeEnd), u(1)],
    ]),
  );
  // Resolved relative call-site overflow beyond 0x7FFFFFFF throws.
  final maxPosScope = [
    encodeItems([
      [u(scopeStart), u(function), u(0x7FFFFFFF), u(0x7FFFFFFF), s(0)],
      [u(scopeEnd), u(0), u(0)],
    ]),
  ];
  for (final relCallSite in [
    [u(callSite), u(1)],
    [u(callSite), u(1), u(0)],
  ]) {
    expectInvalidRange(
      encodeItems([
        [
          u(rangeStart),
          u(RangeFlag.hasDefinition | RangeFlag.isStackFrame),
          u(0),
          s(0),
          s(0),
        ],
        [u(rangeStart), u(0), u(0)],
        relCallSite,
        [u(rangeEnd), u(1)],
        [u(rangeEnd), u(1)],
      ]),
      names: const ['f'],
      scopes: maxPosScope,
    );
  }
  // `firstStart` enforces the 0x7FFFFFFF position cap directly.
  Expect.throws<FormatException>(
    () => RangesDecoder.firstStart(
      encodeItems([
        [u(rangeStart), u(0), u(0x80000000)],
      ]),
    ),
  );

  // Nesting up to 512 succeeds; 513 throws FormatException.
  String nestedRanges(int depth) => [
    ...List.filled(depth - 1, 'EAA'),
    'EGAAA',
    'FB',
    ...List.filled(depth - 1, 'FA'),
  ].join(',');

  final aDart = Uri.parse('a.dart');
  final maxDepthMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['f'],
    'mappings': 'AAAA',
    'scopes': ['BFAAA,CBA'],
    'ranges': [nestedRanges(512)],
  }, eager: true);
  Expect.listEquals([
    SourceFrame(name: 'f', uri: aDart, line: 0, column: 0),
  ], maxDepthMap.lookupOffset(0).frames!);
  Expect.isTrue(jsonEncode(maxDepthMap.toDebugJson()).isNotEmpty);

  expectInvalidRange(
    nestedRanges(513),
    names: const ['f'],
    scopes: ['BFAAA,CBA'],
  );

  // Sub-range binding variable indexes beyond 0xFFFF throw FormatException,
  // while lenient sparse indexes within the bound succeed without a preceding
  // GeneratedRangeBindings item.
  expectInvalidRange('EAA,H////DAAA,FA');
  expectInvalidRange(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(subRangeBinding), u(0x10000), u(0), u(0), u(0)],
      [u(rangeEnd), u(1)],
    ]),
  );
  final lenientBindings = RangesDecoder.decode(
    encodeItems([
      [u(rangeStart), u(0), u(0)],
      [u(subRangeBinding), u(500), u(0), u(1), u(1)],
      [u(rangeEnd), u(10)],
    ]),
    const ['r0'],
    sourceCount: 1,
  ).single;
  Expect.equals(501, lenientBindings.bindings.length);
  Expect.isTrue(lenientBindings.bindings[0].isEmpty);
  Expect.equals('r0', lenientBindings.bindings[500].single.binding);

  // Leading non-VLQ tokens and stray top-level tags throw FormatException.
  for (final bad in [',ECAAA,FK', 'FA', 'GA', 'HAAAA', 'IAAA', 'V,FA']) {
    expectInvalidRange(bad, names: const ['f'], scopes: ['BFAAA,CKA']);
    Expect.throws<FormatException>(
      () => SourceMap.parseJson({
        'version': 3,
        'sources': ['a.dart'],
        'names': ['f'],
        'mappings': 'AAAA',
        'scopes': ['BFAAA,CKA'],
        'ranges': [bad],
      }).lookupOffset(0).frames,
    );
  }

  // Out-of-order and overlapping range segments throw FormatException.
  for (final badSegments in [
    // Out-of-order starts: 0:20..0:30 followed by 0:0..0:10.
    ['ECUAA,FK', 'ECAAA,FK'],
    // Overlapping segments: 0:0..0:20 followed by 0:10..0:30.
    ['ECAAA,FU', 'ECKAA,FU'],
    // Equal-start overlap: non-empty 0:0..0:10 followed by 0:0..0:20.
    ['ECAAA,FK', 'ECAAA,FU'],
  ]) {
    final json = {
      'version': 3,
      'sources': ['a.dart'],
      'names': ['f'],
      'mappings': 'AAAA',
      'scopes': ['BFAAA,CKA'],
      'ranges': badSegments,
    };
    Expect.throws<FormatException>(
      () => SourceMap.parseJson(json, eager: true),
    );
    final lazyForJson = SourceMap.parseJson(json);
    final firstJsonError = Expect.throws<FormatException>(
      lazyForJson.toDebugJson,
    );
    final secondJsonError = Expect.throws<FormatException>(
      lazyForJson.toDebugJson,
    );
    Expect.identical(firstJsonError, secondJsonError);

    final lazyForLookup = SourceMap.parseJson(json);
    final firstLookupError = Expect.throws<FormatException>(
      () => lazyForLookup.lookupOffset(0).frames,
    );
    final secondLookupError = Expect.throws<FormatException>(
      () => lazyForLookup.lookupOffset(0).frames,
    );
    Expect.identical(firstLookupError, secondLookupError);
  }

  // Equal-start non-overlapping segments are valid when the earlier segment
  // ends at the shared start position.
  final emptyThenReal = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': ['f'],
    'mappings': 'AAAA',
    'scopes': ['BFAAA,CKA'],
    'ranges': ['ECAAA,FA', 'ECAAA,FK'],
  }, eager: true);
  Expect.listEquals([
    SourceFrame(name: 'f', uri: aDart, line: 0, column: 0),
  ], emptyThenReal.lookupOffset(0).frames!);
}

void testReservedStackFrameType() {
  const rangeStart = ScopesTag.generatedRangeStart;
  const rangeEnd = ScopesTag.generatedRangeEnd;
  final sourceMap = SourceMap.parseJson({
    'version': 3,
    'sources': ['a.dart'],
    'names': <String>[],
    'mappings': '',
    'ranges': [
      encodeItems([
        [u(rangeStart), u(RangeFlag.isHidden), u(0)],
        [u(rangeEnd), u(10)],
      ]),
    ],
  }, eager: true);
  final ranges = sourceMap.toDebugJson()['ranges'] as List<Object?>;
  final range = ranges.single as Map<String, Object?>;
  Expect.equals('reserved', range['stackFrameType']);
  Expect.isNull(sourceMap.lookupOffset(5).frames);
}

/// A source map whose scopes for `b.js` and whose second segment of ranges are
/// malformed.
Map<String, Object?> malformedScopesAndRanges() => {
  'version': 3,
  'sources': ['a.js', 'b.js'],
  'names': ['f'],
  'mappings': 'AAAA',
  // `BFAAA,CKA` is a valid function scope `f` at 0:0..10:0; `B` is truncated.
  'scopes': ['BFAAA,CKA', 'B'],
  // `ECAAA,FK` is a valid range at 0:0..0:10; `ECUAA,FK,FK` starts at column 20
  // and ends one range more than it starts.
  'ranges': ['ECAAA,FK', 'ECUAA,FK,FK'],
};

/// A Wasm source map has one line, and its columns are byte offsets.
Map<String, Object?> wasmMap() => {
  'version': 3,
  'sources': ['a.dart'],
  'names': ['main'],
  'mappings': encodeMappings([
    [
      [100, 0, 10, 2, 0],
      [120, 0, 11, 4],
    ],
  ]),
};

/// A Wasm source map with functions `main`, `helper` and `leaf` in `a.dart`
/// at lines 0, 30 and 50, and these ranges of byte offsets:
///
/// - 100 to 200 is `main`.
///   - 120 to 160 is `helper` inlined at 5:2, hidden if [hideHelper].
///     - 130 to 140 is `leaf` inlined at 35:4.
/// - 300 to 310 is `helper` inlined at 10:6, without a range for `main`.
Map<String, Object?> framesMap({bool hideHelper = false}) {
  const scopeStart = ScopesTag.originalScopeStart;
  const scopeEnd = ScopesTag.originalScopeEnd;
  const function = ScopeFlag.hasName | ScopeFlag.isStackFrame;
  const rangeStart = ScopesTag.generatedRangeStart;
  const rangeEnd = ScopesTag.generatedRangeEnd;
  const callSite = ScopesTag.generatedRangeCallSite;
  const defined = RangeFlag.hasDefinition;
  const generatedFunction = defined | RangeFlag.isStackFrame;
  final helper = hideHelper ? generatedFunction | RangeFlag.isHidden : defined;
  return {
    'version': 3,
    'sources': ['a.dart'],
    'names': ['main', 'helper', 'leaf'],
    'mappings': encodeMappings([
      [
        [100, 0, 1, 0, 0],
        [125, 0, 31, 2],
        [135, 0, 51, 4],
        [150, 0, 32, 0],
        [170, 0, 6, 0],
        [305, 0, 33, 1],
      ],
    ]),
    'scopes': [
      encodeItems([
        [u(scopeStart), u(function), u(0), u(0), s(0)],
        [u(scopeEnd), u(20), u(0)],
        [u(scopeStart), u(function), u(10), u(0), s(1)],
        [u(scopeEnd), u(10), u(0)],
        [u(scopeStart), u(function), u(10), u(0), s(1)],
        [u(scopeEnd), u(10), u(0)],
      ]),
    ],
    'ranges': [
      encodeItems([
        [u(rangeStart), u(generatedFunction), u(100), s(0), s(0)],
        [u(rangeStart), u(helper), u(20), s(0), s(1)],
        [u(callSite), u(0), u(5), u(2)],
        [u(rangeStart), u(defined), u(10), s(0), s(1)],
        [u(callSite), u(0), u(35), u(4)],
        [u(rangeEnd), u(10)],
        [u(rangeEnd), u(20)],
        [u(rangeEnd), u(40)],
        [u(rangeStart), u(defined), u(100), s(0), s(-1)],
        [u(callSite), u(0), u(10), u(6)],
        [u(rangeEnd), u(10)],
      ]),
    ],
  };
}

/// [position] as `line:column`, followed by its name if it has one.
String? describe(OriginalPosition? position) {
  if (position == null) return null;
  final name = position.name;
  return '${position.line}:${position.column}${name == null ? '' : ' $name'}';
}

typedef MappingSegment = List<int>;
typedef MappingLine = List<MappingSegment>;

/// Encodes generated lines of mapping entries as `mappings`. An entry is a
/// generated column, optionally followed by a source index, line and column,
/// and then optionally a name index.
String encodeMappings(List<MappingLine> lines) {
  final buffer = StringBuffer();
  // The source index, line, column and name index of the previous entry.
  final previous = [0, 0, 0, 0];
  for (int line = 0; line < lines.length; line++) {
    if (line > 0) buffer.write(';');
    int previousColumn = 0;
    for (int i = 0; i < lines[line].length; i++) {
      if (i > 0) buffer.write(',');
      final entry = lines[line][i];
      encodeSignedVlq(buffer, entry[0] - previousColumn);
      previousColumn = entry[0];
      for (int field = 1; field < entry.length; field++) {
        encodeSignedVlq(buffer, entry[field] - previous[field - 1]);
        previous[field - 1] = entry[field];
      }
    }
  }
  return buffer.toString();
}

/// [items] of encoded values as an entry of `scopes` or `ranges`.
String encodeItems(List<List<String>> items) =>
    items.map((item) => item.join()).join(',');

/// [value] as an unsigned VLQ.
String u(int value) {
  final buffer = StringBuffer();
  encodeUnsignedVlq(buffer, value);
  return buffer.toString();
}

/// [value] as a signed VLQ.
String s(int value) {
  final buffer = StringBuffer();
  encodeSignedVlq(buffer, value);
  return buffer.toString();
}

const bool _jsNumbers = 0x20_0000_0000_0000 == 0x20_0000_0000_0000 + 1;
