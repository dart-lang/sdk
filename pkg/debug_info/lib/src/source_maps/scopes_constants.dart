// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Item tags for the ECMA-426 `scopes` and `ranges` fields.
///
/// A tag is the unsigned VLQ value at the start of an item. Every tag is below
/// 32, so it is written as one Base64 digit, `B` for 1.
abstract final class ScopesTag {
  static const int originalScopeStart = 1; // B
  static const int originalScopeEnd = 2; // C
  static const int originalScopeVariables = 3; // D
  static const int generatedRangeStart = 4; // E
  static const int generatedRangeEnd = 5; // F
  static const int generatedRangeBindings = 6; // G
  static const int generatedSubRangeBinding = 7; // H
  static const int generatedRangeCallSite = 8; // I
  static const int generatedRangeRelativeCallSite = 9; // J

  /// Vendor extension tag; decoders skip its payload with unknown items.
  static const int vendorExtension = 21; // V
}

/// Bit masks for `ScopeFlags` in `OriginalScopeStart`.
abstract final class ScopeFlag {
  static const int hasName = 0x1;
  static const int hasKind = 0x2;

  /// When set, the original scope represents a function or other stack frame.
  static const int isStackFrame = 0x4;

  /// When set, the relative line offset, or the relative column offset if the
  /// line offset is 0, is subtracted from the position accumulator.
  static const int hasNegativeOffset = 0x8;
}

/// Bit masks for `RangeFlags` in `GeneratedRangeStart`.
abstract final class RangeFlag {
  /// When set, a line offset VLQ precedes the column offset; otherwise the line
  /// offset is 0.
  static const int hasLine = 0x1;

  /// When set, source and scope index VLQs identify the defining original
  /// scope.
  static const int hasDefinition = 0x2;

  /// When set, the range corresponds to a generated stack frame.
  static const int isStackFrame = 0x4;

  /// When set with [isStackFrame], the frame for this range is omitted from
  /// stack traces.
  static const int isHidden = 0x8;
}
