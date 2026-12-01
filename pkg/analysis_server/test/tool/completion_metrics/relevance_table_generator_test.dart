// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/protocol_server.dart' show ElementKind;
import 'package:analysis_server/src/services/completion/dart/probability_range.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../tool/code_completion/relevance_table_generator.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(GeneratedRelevanceTablesTest);
  });
}

@reflectiveTest
class GeneratedRelevanceTablesTest {
  void test_fallback_doesNotMixDatasets() {
    var data = RelevanceData()
      ..recordElementKind('elementsOnly', .CLASS)
      ..recordKeyword('keywordsOnly', .RETURN);
    var testData = RelevanceData()
      ..recordElementKind('elementsOnly', .FIELD)
      ..recordKeyword('elementsOnly', .FACTORY)
      ..recordElementKind('keywordsOnly', .FIELD)
      ..recordKeyword('keywordsOnly', .FACTORY);

    var tables = GeneratedRelevanceTables.compute(
      data: data,
      testData: testData,
    );

    var fullRange = ProbabilityRange(lower: 0.0, upper: 1.0);
    var kindRange = ProbabilityRange(lower: 0.0, upper: 0.5);
    var keywordRange = ProbabilityRange(lower: 0.5, upper: 1.0);

    expect(tables.elementKindRelevance, {
      'elementsOnly': {ElementKind.CLASS: fullRange},
    });
    expect(tables.keywordRelevance, {
      'keywordsOnly': {'return': fullRange},
    });
    expect(tables.testElementKindRelevance, {
      'elementsOnly': {ElementKind.FIELD: kindRange},
      'keywordsOnly': {ElementKind.FIELD: kindRange},
    });
    expect(tables.testKeywordRelevance, {
      'elementsOnly': {'factory': keywordRange},
      'keywordsOnly': {'factory': keywordRange},
    });
  }

  void test_precomputedFallback() {
    var data = RelevanceData()
      ..recordElementKind('both', .CLASS)
      ..recordKeyword('both', .CASE)
      ..recordElementKind('nonTestOnly', .TOP_LEVEL_VARIABLE)
      ..recordKeyword('nonTestOnly', .THROW);
    var testData = RelevanceData()
      ..recordElementKind('both', .FIELD)
      ..recordKeyword('both', .FACTORY)
      ..recordElementKind('testOnly', .METHOD)
      ..recordKeyword('testOnly', .MIXIN);

    var tables = GeneratedRelevanceTables.compute(
      data: data,
      testData: testData,
    );

    var kindRange = ProbabilityRange(lower: 0.0, upper: 0.5);
    var keywordRange = ProbabilityRange(lower: 0.5, upper: 1.0);

    expect(tables.elementKindRelevance, {
      // For the shared key, `CLASS` was in the non-test data.
      'both': {ElementKind.CLASS: kindRange},
      'nonTestOnly': {ElementKind.TOP_LEVEL_VARIABLE: kindRange},
      'testOnly': {ElementKind.METHOD: kindRange},
    });
    expect(tables.keywordRelevance, {
      // For the shared key, `case` was in the non-test data.
      'both': {'case': keywordRange},
      'nonTestOnly': {'throw': keywordRange},
      'testOnly': {'mixin': keywordRange},
    });
    expect(tables.testElementKindRelevance, {
      // For the shared key, `FIELD` was in the test data.
      'both': {ElementKind.FIELD: kindRange},
      'nonTestOnly': {ElementKind.TOP_LEVEL_VARIABLE: kindRange},
      'testOnly': {ElementKind.METHOD: kindRange},
    });
    expect(tables.testKeywordRelevance, {
      // For the shared key, `factory` was in the test data.
      'both': {'factory': keywordRange},
      'nonTestOnly': {'throw': keywordRange},
      'testOnly': {'mixin': keywordRange},
    });
  }
}
