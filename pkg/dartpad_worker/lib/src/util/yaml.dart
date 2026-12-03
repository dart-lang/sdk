// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:yaml/yaml.dart';

/// Converts a decoded `package:yaml` [node] into JSON-encodable Dart values.
///
/// Throws [FormatException] if [node] contains constructs that cannot be
/// represented cleanly in JSON:
///  * non-finite [double] values (`NaN`, `Infinity`),
///  * non-[String] map keys, or
///  * cyclic references (shared non-cyclic aliases are expanded).
Object? yamlToJson(Object? node) => _yamlToJson(node, Set<Object>.identity());

Object? _yamlToJson(Object? node, Set<Object> visiting) {
  switch (node) {
    case null || bool() || String():
      return node;
    case num():
      if (!node.isFinite) {
        throw const FormatException(
          'Non-finite numbers cannot be converted to JSON.',
        );
      }
      return node;
    case YamlScalar(:final value):
      return _yamlToJson(value, visiting);
    case Map():
      if (!visiting.add(node)) {
        throw const FormatException(
          'Cyclic YAML structures cannot be converted to JSON.',
        );
      }
      try {
        final result = <String, Object?>{};
        for (final MapEntry(:key, :value) in node.entries) {
          if (key is! String) {
            throw FormatException(
              'YAML map keys must be strings, found ${key.runtimeType}.',
            );
          }
          result[key] = _yamlToJson(value, visiting);
        }
        return result;
      } finally {
        visiting.remove(node);
      }
    case Iterable():
      if (!visiting.add(node)) {
        throw const FormatException(
          'Cyclic YAML structures cannot be converted to JSON.',
        );
      }
      try {
        return <Object?>[for (final item in node) _yamlToJson(item, visiting)];
      } finally {
        visiting.remove(node);
      }
    default:
      throw AssertionError('Unexpected YAML value type: ${node.runtimeType}');
  }
}
