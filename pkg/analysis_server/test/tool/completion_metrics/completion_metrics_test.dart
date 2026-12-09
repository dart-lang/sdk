// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:_fe_analyzer_shared/src/scanner/token.dart';
import 'package:analysis_server/src/services/completion/dart/precise_relevance.dart';
import 'package:test/test.dart';

import '../../../tool/code_completion/completion_metrics.dart';
import '../../../tool/code_completion/metrics_util.dart';
import '../../../tool/code_completion/visitors.dart';

void main() {
  var token = StringToken(.IDENTIFIER, 'greet', 10);

  var completion = ExpectedCompletion(
    '/test.dart',
    token,
    2,
    5,
    .INVOCATION,
    .METHOD,
  );

  var suggestion = SuggestionData(
    'Greeter',
    [1.0, 0.5],
    .IDENTIFIER,
    PreciseRelevance(524.6114),
  );

  var result = CompletionResult(
    Place(3, 5),
    null,
    suggestion,
    [suggestion],
    {PreciseRelevance(600.25): 2},
    completion,
    'PropertyAccess_propertyName',
    25,
    .parameterElement,
  );

  group('CompletionMetrics JSON', () {
    test('ExpectedCompletion round-trips', () {
      var actual = ExpectedCompletion.fromJson(roundTrip(completion));
      expect(actual.filePath, completion.filePath);
      expect(actual.offset, completion.offset);
      expect(actual.completion, completion.completion);
      expect(actual.lineNumber, completion.lineNumber);
      expect(actual.columnNumber, completion.columnNumber);
      expect(actual.kind, completion.kind);
      expect(actual.elementKind, completion.elementKind);
    });

    test('SuggestionData round-trips', () {
      var actual = SuggestionData.fromJson(roundTrip(suggestion));
      expect(actual.completion, suggestion.completion);
      expect(actual.features, suggestion.features);
      expect(actual.kind, suggestion.kind);
      expect(actual.relevanceScore, suggestion.relevanceScore);
    });

    test('CompletionResult round-trips', () {
      var actual = CompletionResult.fromJson(roundTrip(result));
      expect(actual.place, result.place);
      expect(actual.request, isNull);
      expect(
        actual.actualSuggestion.completion,
        result.actualSuggestion.completion,
      );
      expect(
        actual.topSuggestions!.single.completion,
        result.topSuggestions!.single.completion,
      );
      expect(actual.precedingRelevanceCounts, result.precedingRelevanceCounts);
      expect(
        actual.expectedCompletion.completion,
        result.expectedCompletion.completion,
      );
      expect(actual.completionLocation, result.completionLocation);
      expect(actual.elapsedMS, result.elapsedMS);
      expect(actual.group, result.group);
    });

    test('CompletionMetrics round-trips', () {
      var metrics = CompletionMetrics('shipping')
        ..completionCounter.count('successful')
        ..meanCompletionMS.addValue(25)
        ..percentileCompletionMS.addValue(25)
        ..distributionCompletionMS.addValue(25)
        ..mrrComputer.addRank(3)
        ..successfulMrrComputer.addRank(3)
        ..groupMrrComputers[.instanceMember] = (MeanReciprocalRankComputer(
          'instance member',
        )..addRank(3))
        ..locationMrrComputers['PropertyAccess_propertyName'] =
            (MeanReciprocalRankComputer('PropertyAccess_propertyName')
              ..addRank(3))
        ..charsBeforeTop.addValue(2)
        ..charsBeforeTopFive.addValue(0)
        ..insertionLengthTheoretical.addValue(3)
        ..missingCompletionLocations.add('Block/SimpleIdentifier')
        ..missingCompletionLocationTables.add(.blockStatement)
        ..missingCompletionLocationTableEntries[.blockStatement] = {.CLASS}
        ..slowestResults.add(result)
        ..worstResults[result.group] = [result];

      var actual = CompletionMetrics.fromJson(roundTrip(metrics));
      expect(actual.name, metrics.name);
      expect(
        actual.completionCounter.getCountOf('successful'),
        metrics.completionCounter.getCountOf('successful'),
      );
      expect(actual.meanCompletionMS.mean, metrics.meanCompletionMS.mean);
      expect(
        actual.percentileCompletionMS.valueCount,
        metrics.percentileCompletionMS.valueCount,
      );
      expect(
        actual.distributionCompletionMS.displayString(),
        metrics.distributionCompletionMS.displayString(),
      );
      expect(actual.mrrComputer.count, metrics.mrrComputer.count);
      expect(
        actual.successfulMrrComputer.count,
        metrics.successfulMrrComputer.count,
      );
      expect(actual.groupMrrComputers.keys, metrics.groupMrrComputers.keys);
      expect(
        actual.locationMrrComputers.keys,
        metrics.locationMrrComputers.keys,
      );
      expect(actual.charsBeforeTop.mean, metrics.charsBeforeTop.mean);
      expect(actual.charsBeforeTopFive.mean, metrics.charsBeforeTopFive.mean);
      expect(
        actual.insertionLengthTheoretical.mean,
        metrics.insertionLengthTheoretical.mean,
      );
      expect(
        actual.missingCompletionLocations,
        metrics.missingCompletionLocations,
      );
      expect(
        actual.missingCompletionLocationTables,
        metrics.missingCompletionLocationTables,
      );
      expect(
        actual.missingCompletionLocationTableEntries,
        metrics.missingCompletionLocationTableEntries,
      );
      expect(actual.slowestResults.single.elapsedMS, result.elapsedMS);
      expect(
        actual.worstResults[result.group]!.single.expectedCompletion.completion,
        result.expectedCompletion.completion,
      );
    });
  });
}

/// Round trips [obj] to JSON and back to a Map.
Map<String, Object?> roundTrip(Object? obj) {
  return json.decode(json.encode(obj)) as Map<String, Object?>;
}
