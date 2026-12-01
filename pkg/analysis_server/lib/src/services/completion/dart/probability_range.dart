// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// A range of probabilities that a given event has occurred.
class ProbabilityRange {
  /// The lower bound of the range.
  final double lower;

  /// The upper bound of the range.
  final double upper;

  /// Initialize a newly created probability range to have the given [lower] and
  /// [upper] bounds.
  const new({required this.lower, required this.upper});

  @override
  int get hashCode => Object.hash(lower, upper);

  /// The middle of the range.
  double get middle => (upper + lower) / 2;

  @override
  bool operator ==(Object other) =>
      other is ProbabilityRange && other.lower == lower && other.upper == upper;

  /// Given the [probability] of an occurrence of an event that is conditional
  /// on the event represented by this range, return the probability of the
  /// event independent of the event based on this range.
  double conditionalProbability(double probability) {
    return middle + ((upper - lower) * probability / 2);
  }

  @override
  String toString() => 'ProbabilityRange(lower: $lower, upper: $upper)';
}
