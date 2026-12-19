// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// A 0-based index into a source map's `sources` list, or [none] when absent.
extension type const SourceIndex(int index) {
  static const SourceIndex none = SourceIndex(-1);

  bool get isNone => index < 0;
  bool get isValid => index >= 0;
}

/// A 0-based index into a source's decoded original scopes, or [none] when
/// absent.
extension type const ScopeIndex(int index) {
  static const ScopeIndex none = ScopeIndex(-1);

  bool get isNone => index < 0;
  bool get isValid => index >= 0;
}

/// A 0-based index into a source map's `names` list, or [none] when absent.
extension type const NameIndex(int index) {
  static const NameIndex none = NameIndex(-1);

  bool get isNone => index < 0;
  bool get isValid => index >= 0;
}

/// A 0-based variable index within a generated range's bindings.
extension type const VariableIndex(int index) {}

/// A 0-based index into decoded mappings, or [none] when absent.
extension type const MappingIndex(int index) {
  static const MappingIndex none = MappingIndex(-1);

  bool get isNone => index < 0;
  bool get isValid => index >= 0;
}
