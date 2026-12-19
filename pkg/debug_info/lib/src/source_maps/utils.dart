// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// A 0-based position in generated output.
final class const GeneratedPosition(final int line, final int column) {
  @override
  bool operator ==(Object other) =>
      other is GeneratedPosition &&
      line == other.line &&
      column == other.column;

  @override
  int get hashCode => Object.hash(line, column);

  @override
  String toString() => '$line:$column';
}

/// Whether [line]:[column] is strictly before [otherLine]:[otherColumn].
bool isBefore(int line, int column, int otherLine, int otherColumn) =>
    line < otherLine || (line == otherLine && column < otherColumn);

/// Compares [line]:[column] against [otherLine]:[otherColumn].
int comparePositions(int line, int column, int otherLine, int otherColumn) {
  final order = line.compareTo(otherLine);
  if (order != 0) return order;
  return column.compareTo(otherColumn);
}

/// The first index from [low] up to [high] for which [test] is true, or [high]
/// if there is none, by binary search. [test] must be false for every index
/// before that one, and true for every index after it.
@pragma('vm:prefer-inline')
int binarySearchFirstWhere(int low, int high, bool Function(int index) test) {
  while (low < high) {
    final middle = low + ((high - low) >> 1);
    if (test(middle)) {
      high = middle;
    } else {
      low = middle + 1;
    }
  }
  return low;
}

/// Safely converts [value] to a bounded string description for error messages.
///
/// Unlike [Error.safeToString], strings longer than [width] code units are
/// shortened to a [sample] code unit window centered on [errorIndex], with
/// elided prefix and suffix counts noted before and after the quoted sample.
String safeToString(
  Object? value, {
  int width = 80,
  int sample = 40,
  int errorIndex = 0,
}) {
  assert(width >= 0);
  assert(sample >= 0);
  if (value is! String) return Error.safeToString(value);
  final length = value.length;
  if (length <= width || length <= sample) {
    return Error.safeToString(value);
  }
  final start = (errorIndex - (sample ~/ 2)).clamp(0, length - sample);
  final end = start + sample;
  final prefix = start > 0 ? '...($start)' : '';
  final suffix = end < length ? '(${length - end})...' : '';
  return '$prefix${Error.safeToString(value.substring(start, end))}$suffix';
}

/// Copies elements of [buffer] from [start] to the end into an unmodifiable
/// list and truncates [buffer] to [start], returning [empty] when there are no
/// elements to copy.
List<T> takeFixedTail<T>(List<T> buffer, int start, List<T> empty) {
  final count = buffer.length - start;
  if (count == 0) return empty;
  final result = List.unmodifiableOf(buffer.getRange(start, buffer.length));
  buffer.length = start;
  return result;
}
