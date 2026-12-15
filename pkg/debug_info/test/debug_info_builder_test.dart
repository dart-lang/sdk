// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:typed_data';

import 'package:debug_info/debug_info.dart';
import 'package:debug_info/src/context_records.dart';
import 'package:debug_info/src/function.dart';
import 'package:debug_info/src/program.dart';
import 'package:expect/expect.dart';

void main() {
  testSourceInfo();
  testBytesWriterPostBuildAssert();
  testProgramSharedTables();
  testScopeDeduplication();
  testScopeSetPositions();
  testPositionsAndAtSource();
  testScopesAndInlining();
  testHasPosition();
  testUnmappedIsLeaf();
  testFunctionBuilderAndOffsetMapper();
  testAssociation();
}

/// The `sourceInfoForUri` callback provides the content and ignored flag once
/// per canonical source URI.
void testSourceInfo() {
  final requested = <Uri>[];
  final program = DebugInfoProgram(
    sourceInfoForUri: (Uri fileUri) {
      requested.add(fileUri);
      return switch (fileUri.path) {
        'lib.dart' => (content: 'void main() {}', ignored: false),
        _ => (content: null, ignored: true),
      };
    },
  );
  final lib = program.sourceFor(Uri.parse('lib.dart'));
  final gen = program.sourceFor(Uri.parse('gen.dart'));
  Expect.identical(lib, program.sourceFor(Uri.parse('lib.dart')));
  Expect.equals('lib.dart', lib.fileUri.toString());
  Expect.equals('gen.dart', gen.fileUri.toString());

  Expect.equals('void main() {}', lib.content);
  Expect.isFalse(lib.ignored);
  Expect.isNull(gen.content);
  Expect.isTrue(gen.ignored);
  Expect.listEquals([Uri.parse('lib.dart'), Uri.parse('gen.dart')], requested);

  // Without a callback, sources have no content and are not ignored.
  final plain = DebugInfoProgram().sourceFor(Uri.parse('lib.dart'));
  Expect.isNull(plain.content);
  Expect.isFalse(plain.ignored);
}

void testBytesWriterPostBuildAssert() {
  final writer = BytesWriter()..addByte(1);
  Expect.listEquals([1], writer.build());
  Expect.throwsAssertionError(() => writer.addByte(2));
  Expect.throwsAssertionError(() => writer.nextOffset);
}

/// The functions of a program share its name, source, and scope tables, so a
/// name, source, or equal scope has the same index across functions.
void testProgramSharedTables() {
  final program = DebugInfoProgram();

  (int sourceIndex, int nameIndex, List<String> chain) recordInNewFunction(
    String path,
    String scopeName,
    String mappingName,
  ) {
    final source = program.sourceFor(Uri.parse(path));
    final scope =
        (program.scopeBuilder(source)
              ..setName(scopeName)
              ..setPositions(1, 0, 9, 0))
            .build();
    final builder = DebugInfoFunctionBuilder(program);
    final handle = builder.rootContext
        .inScope(scope)
        .atPosition(2, 3, mappingName)
        .handle();
    final fn = builder.build()!;
    final resolver = DebugInfoPositionResolver(program, fn.records);
    _expectPosition(resolver, handle, source, 2, 3, mappingName);
    return (
      resolver.source!.index,
      program.names.intern(resolver.name!),
      _RecordingVisitor(program, fn.records).decode(handle),
    );
  }

  final r0 = recordInNewFunction('a.dart', 'f', 'n0');
  final r1 = recordInNewFunction('b.dart', 'g', 'n1');
  final r2 = recordInNewFunction('a.dart', 'f', 'n0');

  Expect.equals(0, r0.$1);
  Expect.equals(1, r1.$1);
  Expect.equals(0, r2.$1);
  Expect.equals(0, r0.$2);
  Expect.equals(1, r1.$2);
  Expect.equals(0, r2.$2);
  Expect.listEquals(['n0', 'n1'], program.names.names);
  Expect.listEquals(['mapping:null:2:3:n0', 'inScope:0'], r0.$3);
  Expect.listEquals(['mapping:null:2:3:n1', 'inScope:1'], r1.$3);
  Expect.listEquals(['mapping:null:2:3:n0', 'inScope:0'], r2.$3);
}

/// Building a scope equal to an existing scope returns the existing scope, as
/// happens for the copies of a mixin member.
void testScopeDeduplication() {
  final program = DebugInfoProgram();
  final source1 = program.sourceFor(Uri.parse('file1.dart'));
  final source2 = program.sourceFor(Uri.parse('file2.dart'));

  Scope function(OriginalSource source, String name, [int line = 10]) =>
      (program.scopeBuilder(source)
            ..setName(name)
            ..setKind('function')
            ..setIsStackFrame(true)
            ..setPositions(line, 2, line + 5, 2))
          .build();
  Scope block(Scope parent) =>
      (program.childScopeBuilder(parent)
            ..setKind('block')
            ..setPositions(11, 20, 15, 2))
          .build();

  final f1 = function(source1, 'f');
  Expect.equals(f1, function(source1, 'f'));
  Expect.equals(block(f1), block(f1));

  // A different source, name, range, kind, or parent is a different scope.
  Expect.notEquals(f1, function(source2, 'f'));
  Expect.notEquals(f1, function(source1, 'g'));
  Expect.notEquals(f1, function(source1, 'f', 20));
  Expect.notEquals(
    f1,
    (program.scopeBuilder(source1)
          ..setName('f')
          ..setKind('block')
          ..setIsStackFrame(true)
          ..setPositions(10, 2, 15, 2))
        .build(),
  );
  Expect.notEquals(block(f1), block(function(source1, 'g')));

  // Zero-width scopes at the same position are told apart by name, like the
  // getter and setter of a late field.
  Scope point(String name) =>
      (program.scopeBuilder(source1)
            ..setName(name)
            ..setIsStackFrame(true)
            ..setPositions(30, 4, 30, 4))
          .build();
  Expect.equals(point('x'), point('x'));
  Expect.notEquals(point('x'), point('x='));
}

void testScopeSetPositions() {
  final program = DebugInfoProgram();
  final source = program.sourceFor(Uri.parse('file1.dart'));

  Scope makeRoot(int startLine, int startColumn, int endLine, int endColumn) {
    final sb = program.scopeBuilder(source);
    sb.setPositions(startLine, startColumn, endLine, endColumn);
    return sb.build();
  }

  Scope makeChild(
    Scope parent,
    int startLine,
    int startColumn,
    int endLine,
    int endColumn,
  ) {
    final sb = program.childScopeBuilder(parent);
    sb.setPositions(startLine, startColumn, endLine, endColumn);
    return sb.build();
  }

  // Calling build before setPositions throws StateError.
  Expect.throwsStateError(() => program.scopeBuilder(source).build());

  // Calling setPositions more than once throws StateError.
  Expect.throwsStateError(() {
    final sb = program.scopeBuilder(source);
    sb.setPositions(1, 0, 2, 0);
    sb.setPositions(1, 0, 2, 0);
  });

  // Negative coordinates throw ArgumentError.
  Expect.throwsArgumentError(() => makeRoot(-1, 0, 10, 0));
  Expect.throwsArgumentError(() => makeRoot(0, -1, 10, 0));
  Expect.throwsArgumentError(() => makeRoot(0, 0, -1, 0));
  Expect.throwsArgumentError(() => makeRoot(0, 0, 10, -1));

  // Boundary at 0:0 to 0:0 is valid.
  Expect.isTrue(makeRoot(0, 0, 0, 0).isValid);

  // Unordered start and end positions throw ArgumentError.
  Expect.throwsArgumentError(() => makeRoot(11, 0, 10, 20));
  Expect.throwsArgumentError(() => makeRoot(10, 6, 10, 5));

  // Valid start and end orderings: same position, same line, and multi-line
  // where startColumn > endColumn.
  Expect.isTrue(makeRoot(10, 5, 10, 5).isValid);
  Expect.isTrue(makeRoot(10, 5, 10, 6).isValid);
  Expect.isTrue(makeRoot(10, 20, 11, 5).isValid);

  // Child scope nesting within parent from 10:10 to 20:20.
  final parent = makeRoot(10, 10, 20, 20);

  // Child start before parent start throws ArgumentError.
  Expect.throwsArgumentError(() => makeChild(parent, 9, 15, 15, 0));
  Expect.throwsArgumentError(() => makeChild(parent, 10, 9, 15, 0));

  // Child end after parent end throws ArgumentError.
  Expect.throwsArgumentError(() => makeChild(parent, 15, 0, 21, 5));
  Expect.throwsArgumentError(() => makeChild(parent, 15, 0, 20, 21));

  // Child unordered even when both endpoints lie inside parent throws
  // ArgumentError.
  Expect.throwsArgumentError(() => makeChild(parent, 16, 0, 15, 0));
  Expect.throwsArgumentError(() => makeChild(parent, 15, 10, 15, 9));

  // Valid child boundaries within parent from 10:10 to 20:20.
  Expect.isTrue(makeChild(parent, 10, 10, 20, 20).isValid);
  Expect.isTrue(makeChild(parent, 10, 10, 10, 10).isValid);
  Expect.isTrue(makeChild(parent, 20, 20, 20, 20).isValid);
  Expect.isTrue(makeChild(parent, 10, 11, 20, 20).isValid);
  Expect.isTrue(makeChild(parent, 11, 0, 20, 20).isValid);
  Expect.isTrue(makeChild(parent, 10, 10, 20, 19).isValid);
  Expect.isTrue(makeChild(parent, 10, 10, 19, 50).isValid);
}

void testPositionsAndAtSource() {
  final program = DebugInfoProgram();
  final foreignSource = DebugInfoProgram().sourceFor(Uri.parse('other.dart'));
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;
  final source1 = program.sourceFor(Uri.parse('file1.dart'));
  final source2 = program.sourceFor(Uri.parse('file2.dart'));
  final scope1 =
      (program.scopeBuilder(source1)
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 30, 0))
          .build();

  // Root-level source and position transitions.
  final s1 = root.atSource(source1);
  final s2 = s1.atSource(source2);
  final named = s2.atPosition(1040, 50, 'foo');
  final unnamed = named.atPosition(1040, 50);
  final backToRoot = unnamed.unmapped();
  final noSourcePos = backToRoot.atPosition(1050, 51);
  Expect.identical(root, backToRoot);

  // Same source on a scope or mapping returns the existing context unchanged
  // and omits explicit source from the serialized mapping record.
  final inScope1 = root.inScope(scope1);
  Expect.identical(inScope1, inScope1.atSource(source1));
  final pos1 = inScope1.atPosition(12, 4);
  Expect.identical(pos1, pos1.atSource(source1));

  // Switching to a different source clears any active position; switching back
  // to the enclosing scope's source returns the scope context.
  final switched = pos1.atSource(source2);
  Expect.isFalse(switched.hasPosition);
  final pos2 = switched.atPosition(20, 3);
  Expect.identical(pos2, pos2.atSource(source2));
  Expect.identical(inScope1, pos2.atSource(source1));

  // Sources from another program fail the ownership assert on all paths.
  Expect.throwsAssertionError(() => root.atSource(foreignSource));
  Expect.throwsAssertionError(() => pos1.atSource(foreignSource));
  Expect.throwsAssertionError(() => pos2.atSource(foreignSource));

  // Negative line or column coordinates fail the coordinate assert on both
  // DebugInfoContext and _DebugContextWithMapping.
  Expect.throwsAssertionError(() => root.atPosition(-1, 0));
  Expect.throwsAssertionError(() => root.atPosition(0, -1));
  Expect.throwsAssertionError(() => pos1.atPosition(-1, 0));
  Expect.throwsAssertionError(() => pos1.atPosition(0, -1));

  final hS1 = s1.handle();
  final hNamed = named.handle();
  final hUnnamed = unnamed.handle();
  final hRoot = backToRoot.handle();
  final hNoSource = noSourcePos.handle();
  final hPos1 = pos1.handle();
  final hSwitched = switched.handle();
  final hPos2 = pos2.handle();
  Expect.equals(DebugInfo.none, hRoot);

  final fn = builder.build()!;
  final visitor = _RecordingVisitor(program, fn.records);
  Expect.listEquals([
    'mapping:null:12:4:null',
    'inScope:0',
  ], visitor.decode(hPos1));
  Expect.listEquals([
    'mapping:1:-1:-1:null',
    'inScope:0',
  ], visitor.decode(hSwitched));
  Expect.listEquals([
    'mapping:1:20:3:null',
    'inScope:0',
  ], visitor.decode(hPos2));

  final resolver = DebugInfoPositionResolver(program, fn.records);
  _expectUnmapped(resolver, hS1);
  _expectUnmapped(resolver, hRoot);
  _expectUnmapped(resolver, hSwitched);
  _expectPosition(resolver, hNamed, source2, 1040, 50, 'foo');
  _expectPosition(resolver, hUnnamed, source2, 1040, 50);
  _expectPosition(resolver, hPos1, source1, 12, 4);
  _expectPosition(resolver, hPos2, source2, 20, 3);
  Expect.throwsStateError(() => resolver.resolve(hNoSource));
}

void testScopesAndInlining() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final source1 = program.sourceFor(Uri.parse('file1.dart'));
  final source2 = program.sourceFor(Uri.parse('file2.dart'));

  final scope1 =
      (program.scopeBuilder(source1)
            ..setName('main')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 20, 67))
          .build();
  final nested =
      (program.childScopeBuilder(scope1)
            ..setName('inner')
            ..setKind('Block')
            ..setPositions(12, 0, 15, 0))
          .build();
  final scope2 =
      (program.scopeBuilder(source2)
            ..setName('callMe')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(105, 4, 105, 73))
          .build();

  final inMain = builder.rootContext.inScope(scope1);
  final hScope = inMain.handle();
  final hNested = inMain.inScope(nested).atPosition(12, 4).handle();
  final callSite = inMain.atPosition(13, 8);
  final hCallSite = callSite.handle();
  final hInlined = callSite.startInlining(scope2).atPosition(105, 20).handle();

  final fn = builder.build()!;
  final visitor = _RecordingVisitor(program, fn.records);
  Expect.listEquals(['inScope:0'], visitor.decode(hScope));
  Expect.listEquals([
    'mapping:null:12:4:null',
    'inScope:1',
    'inScope:0',
  ], visitor.decode(hNested));
  Expect.listEquals([
    'mapping:null:105:20:null',
    'inlinedScope:2',
    'mapping:null:13:8:null',
    'inScope:0',
  ], visitor.decode(hInlined));

  final resolver = DebugInfoPositionResolver(program, fn.records);
  _expectUnmapped(resolver, hScope);
  _expectPosition(resolver, hNested, source1, 12, 4);
  _expectPosition(resolver, hCallSite, source1, 13, 8);
  _expectPosition(resolver, hInlined, source2, 105, 20);
}

void testHasPosition() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final root = builder.rootContext;
  final source1 = program.sourceFor(Uri.parse('file1.dart'));
  final source2 = program.sourceFor(Uri.parse('file2.dart'));
  final scope =
      (program.scopeBuilder(source1)
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 20, 0))
          .build();

  void expectNoPosition(DebugInfoContext context) {
    Expect.isFalse(context.hasPosition);
    Expect.throwsStateError(() => context.startInlining(scope));
  }

  final positioned = root.atSource(source1).atPosition(12, 4);
  final inScope = positioned.inScope(scope);
  final inScopePositioned = inScope.atPosition(15, 2);

  Expect.isTrue(positioned.hasPosition);
  Expect.isTrue(positioned.atPosition(13, 8, 'name').hasPosition);
  Expect.isTrue(positioned.atSource(source1).hasPosition);
  Expect.isTrue(inScopePositioned.hasPosition);
  // Inside a scope, unmapped retains the scope's source for a new position.
  Expect.isTrue(inScopePositioned.unmapped().atPosition(16, 0).hasPosition);

  expectNoPosition(root);
  expectNoPosition(root.atSource(source1));
  expectNoPosition(root.atPosition(1, 2));
  expectNoPosition(positioned.atSource(source2));
  expectNoPosition(positioned.unmapped());
  // Unmapping back to rootContext also pops the source.
  expectNoPosition(positioned.unmapped().atPosition(14, 0));
  expectNoPosition(inScope);
  expectNoPosition(inScopePositioned.startInlining(scope));
}

/// Derives every kind of context from an unmapped context. With asserts
/// enabled, deriving a context whose parent is unmapped throws.
void testUnmappedIsLeaf() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);
  final rootContext = builder.rootContext;
  final source = program.sourceFor(Uri.parse('file1.dart'));
  final outer =
      (program.scopeBuilder(source)
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 30, 0))
          .build();
  final inner =
      (program.childScopeBuilder(outer)
            ..setIsStackFrame(false)
            ..setPositions(12, 0, 20, 0))
          .build();

  final unmapped = rootContext
      .inScope(outer)
      .atSource(source)
      .atPosition(11, 2)
      .unmapped();
  Expect.isFalse(unmapped.hasPosition);
  Expect.identical(unmapped, unmapped.unmapped());

  final positioned = unmapped.atPosition(13, 4);
  Expect.isTrue(positioned.hasPosition);
  Expect.isFalse(positioned.unmapped().hasPosition);
  Expect.isTrue(unmapped.atSource(source).atPosition(14, 0).hasPosition);
  Expect.isFalse(unmapped.inScope(inner).hasPosition);
  Expect.throwsStateError(() => unmapped.startInlining(inner));

  for (final context in [
    unmapped,
    positioned,
    unmapped.atSource(source),
    unmapped.inScope(inner).atPosition(15, 0),
  ]) {
    context.handle();
  }
}

void testFunctionBuilderAndOffsetMapper() {
  final program = DebugInfoProgram();
  final source = program.sourceFor(Uri.parse('fn.dart'));

  // Empty builders and builders with only rootContext produce null.
  Expect.isNull(DebugInfoFunctionBuilder(program).build());
  final onlyRoot = DebugInfoFunctionBuilder(program);
  onlyRoot.setContext(0, onlyRoot.rootContext);
  Expect.isNull(onlyRoot.build());
  final clearedPending = DebugInfoFunctionBuilder(program);
  clearedPending.setContext(
    0,
    clearedPending.rootContext.atSource(source).atPosition(1, 0),
  );
  clearedPending.setContext(0, clearedPending.rootContext);
  Expect.isNull(clearedPending.build());

  final builder = DebugInfoFunctionBuilder(program);
  final atSource = builder.rootContext.atSource(source);
  builder.setContext(0, atSource.atPosition(1, 0, 'discarded'));
  builder.setContext(0, atSource.atPosition(2, 4, 'kept'));
  builder.setContext(4, atSource.atPosition(5, 8));
  builder.setContext(8, atSource.atPosition(9, 0));

  final fn = builder.build(endOffset: 8)!;
  final shifted = fn.remapOffsets(
    (offset) => offset >= 4 ? offset + 3 : offset,
  );
  Expect.listEquals([
    (0, 2, 'kept'),
    (7, 5, null),
  ], _decodeEntries(program, shifted.records, shifted.handles));

  // Decreasing oldOffset or newOffset fails the monotonicity assert.
  final mapper1 = fn.startOffsetMapping();
  mapper1.mapOffset(4, 10);
  Expect.throwsAssertionError(() => mapper1.mapOffset(3, 12));
  Expect.throwsAssertionError(() => mapper1.mapOffset(5, 9));

  // Overwriting the sole mapped entry with endOffset produces null.
  final mapper2 = fn.startOffsetMapping();
  mapper2.mapOffset(0, 10);
  Expect.isNull(mapper2.finish(endOffset: 10));

  // Normal mapping with endOffset appends an unmapped end marker and shares
  // records without retaining the old handle stream.
  final mapper3 = fn.startOffsetMapping();
  mapper3.mapOffset(0, 10);
  mapper3.mapOffset(4, 20);
  final mapped = mapper3.finish(endOffset: 30)!;
  Expect.identical(fn.records, mapped.function.records);
  Expect.identical(mapped.mappedHandles, mapped.function.handles);
  Expect.listEquals([
    (10, 2, 'kept'),
    (20, 5, null),
    (30, -1, null),
  ], _decodeEntries(program, mapped.function.records, mapped.mappedHandles));
}

void testAssociation() {
  final program = DebugInfoProgram();
  final builder = DebugInfoFunctionBuilder(program);

  final rootContext = builder.rootContext;
  final source1 = program.sourceFor(Uri.parse('file1.dart'));

  final scope1 =
      (program.scopeBuilder(source1)
            ..setName('main')
            ..setKind('Function')
            ..setIsStackFrame(true)
            ..setPositions(10, 0, 30, 0))
          .build();

  final scopeContext = rootContext.inScope(scope1);
  // Offsets 0 through 2 are unmapped.
  builder.setContext(3, scopeContext.atPosition(12, 4));
  // Offsets 3 through 7 are at 12:4.
  builder.setContext(8, scopeContext.atPosition(20, 4));
  // Overwrite offset 8 with unmapped.
  builder.setContext(8, scopeContext.unmapped());
  // Offsets 8 through 12 are unmapped.
  builder.setContext(13, scopeContext.atPosition(22, 8, 'hello'));
  // Offsets 13 through 19 are at 22:8.
  builder.setContext(20, scopeContext.atPosition(25, 0));
  // Offsets 20 through 29 are at 25:0.
  builder.setContext(30, rootContext);

  final fn = builder.build()!.remapOffsets((offset) => offset * 3);
  final moduleBuilder = DebugInfoModuleBuilder(program);
  for (int base in [1024, 4096, 1024 * 1024]) {
    moduleBuilder.addFunction(base, fn);
  }

  final associated = moduleBuilder.build();
  final map = associated.toSourceMapJson();
  final sink = StringBuffer();
  associated.emitSourceMapJson(sink);
  Expect.equals(jsonEncode(map), sink.toString());
  Expect.equals(3, map['version']);
  Expect.listEquals(['file1.dart'], map['sources'] as List);
  Expect.listEquals(['hello', 'main', 'Function'], map['names'] as List);
  Expect.equals(
    'ygCAYI,e,eAUIA,qBAGR,8B,+6FAbI,e,eAUIA,qBAGR,8B,+63/BAbI,e,eAUIA,qBAGR,8B',
    map['mappings'],
  );
  Expect.listEquals(['BHKACE,CUA'], map['scopes'] as List);
  Expect.listEquals([
    'EGpgBAA,FxC,EGv9CAA,FxC,EGv97fAA,FxC',
  ], map['ranges'] as List);
}

void _expectPosition(
  DebugInfoPositionResolver resolver,
  DebugInfo handle,
  OriginalSource source,
  int line,
  int column, [
  String? name,
]) {
  resolver.resolve(handle);
  Expect.identical(source, resolver.source);
  Expect.equals(line, resolver.line);
  Expect.equals(column, resolver.column);
  Expect.equals(name, resolver.name);
}

void _expectUnmapped(DebugInfoPositionResolver resolver, DebugInfo handle) {
  resolver.resolve(handle);
  Expect.isNull(resolver.source);
}

List<(int offset, int line, String? name)> _decodeEntries(
  DebugInfoProgram program,
  Uint8List records,
  Uint8List handles,
) {
  final reader = DebugInfoHandleReader(handles);
  final resolver = DebugInfoPositionResolver(program, records);
  final result = <(int, int, String?)>[];
  while (reader.moveNext()) {
    resolver.resolve(reader.handle);
    result.add((
      reader.offset,
      resolver.source == null ? -1 : resolver.line,
      resolver.name,
    ));
  }
  return result;
}

/// Records the decoded context chain visited from a handle toward the root.
final class _RecordingVisitor extends DebugInfoRecordVisitor {
  final List<String> events = [];

  _RecordingVisitor(super.program, super.bytes);

  List<String> decode(DebugInfo handle) {
    events.clear();
    visit(handle);
    return List.of(events);
  }

  @override
  void visitNone() {
    events.add('none');
  }

  @override
  void visitUnmapped(DebugInfo parent) {
    events.add('unmapped');
    visitParent(parent);
  }

  @override
  void visitMapping(
    DebugInfo parent,
    OriginalSource? source,
    int line,
    int column,
    String? name,
  ) {
    events.add('mapping:${source?.index}:$line:$column:$name');
    visitParent(parent);
  }

  @override
  void visitInScope(DebugInfo parent, Scope scope) {
    events.add('inScope:${scopeFor(scope).index}');
    visitParent(parent);
  }

  @override
  void visitInlinedScope(DebugInfo parent, Scope scope) {
    events.add('inlinedScope:${scopeFor(scope).index}');
    visitParent(parent);
  }
}
