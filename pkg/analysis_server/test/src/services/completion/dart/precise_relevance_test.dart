// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/completion/dart/precise_relevance.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreciseRelevanceTest);
  });
}

@reflectiveTest
class PreciseRelevanceTest {
  void test_compareTo() {
    var low = const PreciseRelevance(500.0);
    var midLow = const PreciseRelevance(500.001);
    var midHigh = const PreciseRelevance(500.002);
    var high = const PreciseRelevance(501.0);

    expect(low.compareTo(low), 0);
    expect(midLow.compareTo(midHigh), lessThan(0));
    expect(midHigh.compareTo(midLow), greaterThan(0));
    expect(low.compareTo(high), lessThan(0));
    expect(high.compareTo(low), greaterThan(0));
  }

  void test_constants() {
    expect(PreciseRelevance.unset.truncate(), -1);
    expect(PreciseRelevance.zero.truncate(), 0);
    expect(PreciseRelevance.exactCaseInsensitiveMatch.truncate(), 999);
    expect(PreciseRelevance.maximum.truncate(), 1000);
    expect(
      PreciseRelevance.exactCaseInsensitiveMatch.compareTo(
        PreciseRelevance.maximum,
      ),
      lessThan(0),
    );
  }

  void test_fromInt() {
    expect(PreciseRelevance.fromInt(0), PreciseRelevance.zero);
    expect(PreciseRelevance.fromInt(500), const PreciseRelevance(500.0));
    expect(PreciseRelevance.fromInt(1000), PreciseRelevance.maximum);
  }

  void test_fromScore() {
    expect(PreciseRelevance.fromScore(0.0), PreciseRelevance.zero);
    expect(PreciseRelevance.fromScore(0.5), const PreciseRelevance(500.0));
    expect(PreciseRelevance.fromScore(0.12345), const PreciseRelevance(123.45));
    expect(PreciseRelevance.fromScore(1.0), PreciseRelevance.maximum);

    expect(
      () => PreciseRelevance.fromScore(-0.01),
      throwsA(isA<AssertionError>()),
    );
    expect(
      () => PreciseRelevance.fromScore(1.01),
      throwsA(isA<AssertionError>()),
    );
  }

  void test_parse_and_toString() {
    var value = const PreciseRelevance(524.6114);
    var parsed = PreciseRelevance.parse(value.toString());
    expect(parsed, value);
    expect(parsed.compareTo(value), 0);
  }

  void test_scaleAndRound() {
    expect(PreciseRelevance.zero.scaleAndRound(1000), 0);
    expect(const PreciseRelevance(524.6114).scaleAndRound(1000), 524611);
    expect(const PreciseRelevance(524.6116).scaleAndRound(1000), 524612);
    expect(PreciseRelevance.maximum.scaleAndRound(1000), 1000000);
  }

  void test_truncate() {
    expect(const PreciseRelevance(524.999).truncate(), 524);
    expect(const PreciseRelevance(0.9).truncate(), 0);
    expect(PreciseRelevance.maximum.truncate(), 1000);
  }
}
