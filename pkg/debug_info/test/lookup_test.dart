// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:debug_info/debug_info.dart';
import 'package:debug_info/src/source_maps/utils.dart';
import 'package:debug_info/src/source_maps/vlq.dart';
import 'package:expect/expect.dart';

void main() {
  testForwardLookup();
  testWasmOffsets();
  testSourceUri();
  testOriginalPositionToString();
  testFramesWithoutRanges();
  testReverseLookup();
  testExtensions();
  testOptionalNullKeys();
  testNonObjectJsonError();
  testSafeToString();
  testVlqValidationAndDiagnostics();
  testMappingsRangeValidation();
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

  // An unmapped entry has no position.
  Expect.isNull(sourceMap.lookupPosition(0, 10).position);
  Expect.equals('0:20', at(0, 12));
  Expect.equals('0:20', at(0, 100));

  // A line without entries, and a column before the first entry of its line,
  // fall back to the last entry of an earlier line.
  Expect.equals('0:20', at(1, 0));
  Expect.equals('0:20', at(2, 2));
  Expect.equals('2:8 bar', at(5, 0));

  // There is nothing before the first entry.
  Expect.isNull(sourceMap.lookupPosition(0, 1).position);
  Expect.listEquals([], sourceMap.lookupPosition(0, 1).frames);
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

/// Without ranges or scopes, a frame is named after the mapping.
void testFramesWithoutRanges() {
  final sourceMap = SourceMap.parseJson(wasmMap());
  Expect.listEquals(['main a.dart:11:3'], sourceMap.lookupOffset(100).frames);
  Expect.listEquals([
    '<unknown> a.dart:12:5',
  ], sourceMap.lookupOffset(120).frames);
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
    (firstGeneratedLine, firstMatchColumn),
    (firstGeneratedLine, duplicateMatchColumn),
    (firstGeneratedLine, sameLineOtherColumn),
    (secondGeneratedLine, secondLineMatchColumn),
  ], sourceMap.generatedPositionsFor(a, targetLine));

  // Line-and-column lookup filters to targetColumn.
  Expect.listEquals([
    (firstGeneratedLine, firstMatchColumn),
    (firstGeneratedLine, duplicateMatchColumn),
    (secondGeneratedLine, secondLineMatchColumn),
  ], sourceMap.generatedPositionsFor(a, targetLine, targetColumn));

  // Other lines and sources resolve independently.
  Expect.listEquals([
    (firstGeneratedLine, otherLineMatchColumn),
  ], sourceMap.generatedPositionsFor(a, otherLine));
  Expect.listEquals([
    (secondGeneratedLine, sourceBMatchColumn),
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
    (0, 100),
  ], wasm.generatedPositionsFor(wasm.sources.single, 10));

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

/// [position] as `line:column`, followed by its name if it has one.
String? describe(OriginalPosition? position) {
  if (position == null) return null;
  final name = position.name;
  return '${position.line}:${position.column}${name == null ? '' : ' $name'}';
}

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
