// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/utilities/extensions/numeric.dart';
import 'package:analyzer_plugin/utilities/completion/relevance.dart';

/// A precise (untruncated) completion relevance score in the range
/// `0.0` ([zero]) to `1000.0` ([maximum]), or `-1.0` ([unset]) before relevance
/// has been computed.
///
/// Using an extension type keeps scaled relevance scores (`[0.0 .. 1000.0]`)
/// statically distinct from unscaled feature/probability scores (`[0.0 .. 1.0]`,
/// represented as `double`) and from legacy truncated relevances (`[0 .. 1000]`,
/// represented as `int` and obtained via [truncate]).
extension type const PreciseRelevance(double _value) implements Object {
  /// The relevance score for an exact case-insensitive prefix match (`999.0`),
  /// ordered just below an exact case-sensitive match ([maximum]).
  static const PreciseRelevance exactCaseInsensitiveMatch = PreciseRelevance(
    999.0,
  );

  /// The maximum relevance score a completion can have (`1000.0`).
  static const PreciseRelevance maximum = PreciseRelevance(1000.0);

  /// The sentinel relevance value used before a candidate's relevance has been
  /// computed.
  static const PreciseRelevance unset = PreciseRelevance(-1.0);

  /// The minimum valid relevance score (`0.0`).
  static const PreciseRelevance zero = PreciseRelevance(0.0);

  this : assert(_value == -1.0 || (_value >= 0.0 && _value <= 1000.0));

  /// Creates a [PreciseRelevance] from an integer relevance value (such as a
  /// constant from [Relevance] or a legacy protocol relevance).
  factory fromInt(int relevance) => PreciseRelevance(relevance.toDouble());

  /// Converts a normalized relevance score (assumed to be between `0.0` and
  /// `1.0` inclusive) to a [PreciseRelevance] between `0.0` and [maximum].
  factory fromScore(double score) {
    assert(score.between(0.0, 1.0));
    return PreciseRelevance(score * maximum._value);
  }

  /// Parses a string representation of a relevance score (such as a serialized
  /// JSON map key) into a [PreciseRelevance].
  factory parse(String source) => PreciseRelevance(double.parse(source));

  /// Compares this relevance to [other].
  int compareTo(PreciseRelevance other) => _value.compareTo(other._value);

  /// Scales this relevance by [factor] and rounds to an integer, for use in
  /// string-based sorting (such as LSP `sortText`).
  int scaleAndRound(int factor) => (_value * factor).round();

  /// Truncates this relevance to an `int` in `[0 .. 1000]` for the legacy
  /// protocol.
  int truncate() => _value.truncate();
}
