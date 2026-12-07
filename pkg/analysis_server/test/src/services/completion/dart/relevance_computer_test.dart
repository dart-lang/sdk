// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/protocol_server.dart' as protocol;
import 'package:analysis_server/src/services/completion/dart/candidate_suggestion.dart';
import 'package:analysis_server/src/services/completion/dart/completion_location.dart';
import 'package:analysis_server/src/services/completion/dart/completion_manager.dart';
import 'package:analysis_server/src/services/completion/dart/precise_relevance.dart';
import 'package:analysis_server/src/services/completion/dart/probability_range.dart';
import 'package:analysis_server/src/services/completion/dart/relevance_computer.dart';
import 'package:analysis_server/src/services/completion/dart/relevance_tables.g.dart';
import 'package:analysis_server/src/services/completion/dart/suggestion_builder.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_testing/src/single_unit.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../../find_element.dart';
import '../../../../find_node.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RelevanceComputerTest);
  });
}

@reflectiveTest
class RelevanceComputerTest extends SingleUnitTest
    with FindElementMixin, FindNodeMixin {
  String? _testFilePath;

  @override
  String get testFilePath => _testFilePath ?? super.testFilePath;

  KeywordSuggestion get _awaitSuggestion => KeywordSuggestion.fromKeyword(
    keyword: Keyword.AWAIT,
    annotatedText: null,
    matcherScore: 0.0,
  );

  ClassSuggestion get _classSuggestion => ClassSuggestion(
    importData: null,
    element: findElement.class_('C'),
    matcherScore: 0.0,
  );

  EnumSuggestion get _enumSuggestion => EnumSuggestion(
    importData: null,
    element: findElement.enum_('E'),
    matcherScore: 0.0,
  );

  MixinSuggestion get _mixinSuggestion => MixinSuggestion(
    importData: null,
    element: findElement.mixin('M'),
    matcherScore: 0.0,
  );

  KeywordSuggestion get _returnSuggestion => KeywordSuggestion.fromKeyword(
    keyword: Keyword.RETURN,
    annotatedText: null,
    matcherScore: 0.0,
  );

  @override
  void setUp() {
    super.setUp();
    // Use basic relevance tables so we can test both included and missing
    // locations/element kinds.
    elementKindRelevance = {
      .blockStatement: {
        protocol.ElementKind.ENUM: const ProbabilityRange(
          lower: 0.1,
          upper: 0.5,
        ),
        protocol.ElementKind.MIXIN: const ProbabilityRange(
          lower: 0.0,
          upper: 0.0,
        ),
      },
    };
    // The test file relevance is inverted so we can test the difference.
    testElementKindRelevance = {
      .blockStatement: {
        protocol.ElementKind.ENUM: const ProbabilityRange(
          lower: 0.0,
          upper: 0.0,
        ),
        protocol.ElementKind.MIXIN: const ProbabilityRange(
          lower: 0.1,
          upper: 0.5,
        ),
      },
    };
    keywordRelevance = {
      .blockStatement: {
        'return': const ProbabilityRange(lower: 0.1, upper: 0.5),
        'await': const ProbabilityRange(lower: 0.0, upper: 0.1),
      },
    };
    testKeywordRelevance = {
      .blockStatement: {
        'return': const ProbabilityRange(lower: 0.0, upper: 0.1),
        'await': const ProbabilityRange(lower: 0.1, upper: 0.5),
      },
    };
  }

  @override
  Future<void> tearDown() async {
    elementKindRelevance = defaultElementKindRelevance;
    testElementKindRelevance = defaultTestElementKindRelevance;
    keywordRelevance = defaultKeywordRelevance;
    testKeywordRelevance = defaultTestKeywordRelevance;
    await super.tearDown();
  }

  Future<void> test_completionLocation_missing() async {
    await resolveTestCode('''
class C {}
void f() {
  ^
}
''');
    var (computer, listener) = _createComputer(completionLocation: null);
    computer.computeRelevance(_classSuggestion);

    var block = findNode.singleBlock;
    expect(listener.missingLocations, [(block, block.rightBracket)]);
    expect(listener.missingTables, isEmpty);
    expect(listener.missingEntries, isEmpty);
  }

  Future<void> test_completionLocation_present() async {
    await resolveTestCode('''
enum E { a }
void f() {
  ^
}
''');
    var (computer, listener) = _createComputer(
      completionLocation: .blockStatement,
    );
    var relevance = computer.computeRelevance(_enumSuggestion);

    expect(listener.missingLocations, isEmpty);
    expect(listener.missingTables, isEmpty);
    expect(listener.missingEntries, isEmpty);

    // Only compare relative relevances, not exact values, which change whenever
    // the feature weights or relevance tables are tuned.
    var (noLocationComputer, _) = _createComputer(completionLocation: null);
    var noLocationRelevance = noLocationComputer.computeRelevance(
      _enumSuggestion,
    );
    expect(relevance, greaterThan(noLocationRelevance));
  }

  Future<void> test_elementKind_entry_missing() async {
    await resolveTestCode('''
class C {}
extension E on int {}
extension type ET(int i) {}
void f() {
  ^
}
''');
    var (computer, listener) = _createComputer(
      completionLocation: .blockStatement,
    );
    computer.computeRelevance(_classSuggestion);
    computer.computeRelevance(
      ExtensionSuggestion(
        importData: null,
        element: findElement.extension_('E'),
        matcherScore: 0.0,
      ),
    );
    computer.computeRelevance(
      ExtensionTypeSuggestion(
        importData: null,
        element: findElement.extensionType('ET'),
        matcherScore: 0.0,
      ),
    );

    expect(listener.missingLocations, isEmpty);
    expect(listener.missingTables, isEmpty);
    expect(listener.missingEntries, [
      (CompletionLocation.blockStatement, protocol.ElementKind.CLASS),
      (CompletionLocation.blockStatement, protocol.ElementKind.EXTENSION),
      (CompletionLocation.blockStatement, protocol.ElementKind.EXTENSION_TYPE),
    ]);
  }

  /// Check that entries both with zero and non-zero ranges are not reported
  /// as missing.
  Future<void> test_elementKind_entry_present() async {
    await resolveTestCode('''
enum E { a }
mixin M {}
void f() {
  ^
}
''');
    var (computer, listener) = _createComputer(
      completionLocation: .blockStatement,
    );
    var enumRelevance = computer.computeRelevance(_enumSuggestion);
    var mixinRelevance = computer.computeRelevance(_mixinSuggestion);

    expect(listener.missingLocations, isEmpty);
    expect(listener.missingTables, isEmpty);
    expect(listener.missingEntries, isEmpty);

    // Only compare relative relevances, not exact values, which change whenever
    // the feature weights or relevance tables are tuned.
    expect(enumRelevance, greaterThan(mixinRelevance));
  }

  Future<void> test_elementKind_table_missing() async {
    await resolveTestCode('''
class C {}
void f() {
  ^
}
''');
    var (computer, listener) = _createComputer(
      completionLocation: .annotationName,
    );
    computer.computeRelevance(_classSuggestion);

    expect(listener.missingLocations, isEmpty);
    expect(listener.missingTables, [CompletionLocation.annotationName]);
    expect(listener.missingEntries, isEmpty);
  }

  Future<void> test_elementKind_table_present() async {
    await resolveTestCode('''
enum E { a }
void f() {
  ^
}
''');
    var (computer, listener) = _createComputer(
      completionLocation: .blockStatement,
    );
    var relevance = computer.computeRelevance(_enumSuggestion);

    expect(listener.missingLocations, isEmpty);
    expect(listener.missingTables, isEmpty);
    expect(listener.missingEntries, isEmpty);

    // Only compare relative relevances, not exact values, which change whenever
    // the feature weights or relevance tables are tuned.
    var (missingTableComputer, _) = _createComputer(
      completionLocation: .annotationName,
    );
    var missingTableRelevance = missingTableComputer.computeRelevance(
      _enumSuggestion,
    );
    expect(relevance, greaterThan(missingTableRelevance));
  }

  /// Verify that fields declared at different inheritance distances get
  /// distinct, correctly ordered relevances even when those relevances differ
  /// by much less than 1.0.
  ///
  /// Inheritance distance only nudges the element kind feature within its
  /// [ProbabilityRange]. That feature is then averaged with the others and
  /// scaled by 1000, so a narrow range produces relevances that are fractions
  /// of a point apart. Truncating to `int` (as the legacy protocol does and we
  /// used to everywhere) collapses them into a tie, so this test checks the
  /// [PreciseRelevance] values directly.
  Future<void> test_inheritanceDistance_preservesPrecision() async {
    elementKindRelevance = {
      .blockStatement: {
        protocol.ElementKind.FIELD: const ProbabilityRange(
          // Use a small range so the effect of the inheritance distance effect
          // is less than 1.
          lower: 0.5,
          upper: 0.51,
        ),
      },
    };
    await resolveTestCode('''
class C {
  int c = 0;
}

class B extends C {
  int b = 0;
}

class A extends B {
  int a = 0;

  void m() {
    ^
  }
}
''');
    var (computer, _) = _createComputer(completionLocation: .blockStatement);
    var classA = findElement.class_('A');

    /// Helper to get the relevance of a field by name.
    PreciseRelevance relevanceOf(String fieldName) => computer.computeRelevance(
      FieldSuggestion.withDeclarationInfo(
        element: findElement.field(fieldName),
        referencingInterface: classA,
        matcherScore: 0.0,
        replacementRange: SourceRange.EMPTY,
      ),
    );

    var aRelevance = relevanceOf('a');
    var bRelevance = relevanceOf('b');
    var cRelevance = relevanceOf('c');

    // The truncated relevances would be the same.
    expect(aRelevance.truncate(), bRelevance.truncate());
    expect(aRelevance.truncate(), cRelevance.truncate());

    // But untruncated relevances give the expected order.
    expect(aRelevance, greaterThan(bRelevance));
    expect(bRelevance, greaterThan(cRelevance));
  }

  Future<void> test_localFunction_distance() async {
    elementKindRelevance = {
      .blockStatement: {
        protocol.ElementKind.FUNCTION: const ProbabilityRange(
          lower: 0.1,
          upper: 0.2,
        ),
      },
    };
    await resolveTestCode('''
void topLevel() {}

void outer() {
  void first() {}
  void second() {}
  ^
}
''');
    var (computer, _) = _createComputer(completionLocation: .blockStatement);

    var closerRelevance = computer.computeRelevance(
      LocalFunctionSuggestion(
        kind: protocol.CompletionSuggestionKind.INVOCATION,
        element: findElement.localFunction('second'),
        distance: 0,
        matcherScore: 0.0,
      ),
    );
    var fartherRelevance = computer.computeRelevance(
      LocalFunctionSuggestion(
        kind: protocol.CompletionSuggestionKind.INVOCATION,
        element: findElement.localFunction('first'),
        distance: 1,
        matcherScore: 0.0,
      ),
    );
    var topLevelRelevance = computer.computeRelevance(
      TopLevelFunctionSuggestion(
        kind: protocol.CompletionSuggestionKind.INVOCATION,
        importData: null,
        element: findElement.topFunction('topLevel'),
        matcherScore: 0.0,
      ),
    );

    expect(closerRelevance, greaterThan(fartherRelevance));
    expect(fartherRelevance, greaterThan(topLevelRelevance));
  }

  Future<void> test_relevanceTables_nonTestFile() async {
    await resolveTestCode('''
enum E { a }
mixin M {}
void f() {
  ^
}
''');
    var (computer, _) = _createComputer(completionLocation: .blockStatement);
    var enumRelevance = computer.computeRelevance(_enumSuggestion);
    var mixinRelevance = computer.computeRelevance(_mixinSuggestion);
    var returnRelevance = computer.computeRelevance(_returnSuggestion);
    var awaitRelevance = computer.computeRelevance(_awaitSuggestion);

    // In the non-test file, enum>mixin and return>await.
    expect(enumRelevance, greaterThan(mixinRelevance));
    expect(returnRelevance, greaterThan(awaitRelevance));
  }

  Future<void> test_relevanceTables_testFile_testDirectory() async {
    _testFilePath = '$testPackageTestPath/helpers.dart';

    await resolveTestCode('''
enum E { a }
mixin M {}
void f() {
  ^
}
''');
    var (computer, _) = _createComputer(completionLocation: .blockStatement);
    var enumRelevance = computer.computeRelevance(_enumSuggestion);
    var mixinRelevance = computer.computeRelevance(_mixinSuggestion);
    var returnRelevance = computer.computeRelevance(_returnSuggestion);
    var awaitRelevance = computer.computeRelevance(_awaitSuggestion);

    // In the test file, mixin>enum and await>return.
    expect(mixinRelevance, greaterThan(enumRelevance));
    expect(awaitRelevance, greaterThan(returnRelevance));
  }

  Future<void> test_relevanceTables_testFile_testSuffix() async {
    _testFilePath = '$testPackageLibPath/a_test.dart';

    await resolveTestCode('''
enum E { a }
mixin M {}
void f() {
  ^
}
''');
    var (computer, _) = _createComputer(completionLocation: .blockStatement);
    var enumRelevance = computer.computeRelevance(_enumSuggestion);
    var mixinRelevance = computer.computeRelevance(_mixinSuggestion);
    var returnRelevance = computer.computeRelevance(_returnSuggestion);
    var awaitRelevance = computer.computeRelevance(_awaitSuggestion);

    // In the test file, mixin>enum and await>return.
    expect(mixinRelevance, greaterThan(enumRelevance));
    expect(awaitRelevance, greaterThan(returnRelevance));
  }

  (RelevanceComputer, _RecordingSuggestionListener) _createComputer({
    required CompletionLocation? completionLocation,
  }) {
    var request = DartCompletionRequest.forResolvedUnit(
      resolvedUnit: testAnalysisResult,
      offset: parsedTestCode.position.offset,
    );
    var listener = _RecordingSuggestionListener();
    var computer = RelevanceComputer(request, listener, targetPrefix: '')
      ..completionLocation = completionLocation;
    return (computer, listener);
  }
}

class _RecordingSuggestionListener implements SuggestionListener {
  final List<(AstNode, SyntacticEntity)> missingLocations = [];
  final List<CompletionLocation> missingTables = [];
  final List<(CompletionLocation, protocol.ElementKind)> missingEntries = [];

  @override
  void builtCandidate(CandidateSuggestion candidate) {}

  @override
  void builtSuggestion(CompletionSuggestionBuilder suggestionBuilder) {}

  @override
  void computedFeatures({
    double contextType = 0.0,
    double elementKind = 0.0,
    double hasDeprecated = 0.0,
    double isConstant = 0.0,
    double isNoSuchMethod = 0.0,
    double isNotImported = 0.0,
    double keyword = 0.0,
    double startsWithDollar = 0.0,
    double superMatches = 0.0,
    double inheritanceDistance = 0.0,
    double localVariableDistance = 0.0,
  }) {}

  @override
  void missingCompletionLocationAt(
    AstNode containingNode,
    SyntacticEntity entity,
  ) {
    missingLocations.add((containingNode, entity));
  }

  @override
  void missingElementKindEntryFor(
    CompletionLocation completionLocation,
    protocol.ElementKind elementKind,
  ) {
    missingEntries.add((completionLocation, elementKind));
  }

  @override
  void missingElementKindTableFor(CompletionLocation completionLocation) {
    missingTables.add(completionLocation);
  }
}
