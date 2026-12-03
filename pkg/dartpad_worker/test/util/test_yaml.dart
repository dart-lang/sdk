// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:dartpad_worker/src/util/yaml.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../checks_ext.dart';

const _testCases = <({String name, String yaml, String? json})>[
  (name: 'simple map', yaml: 'foo: bar\n', json: '{"foo": "bar"}'),
  (
    name: 'scalars and nested structures',
    yaml: '''
name: myapp
count: 42
ratio: 3.5
enabled: true
empty: null
tags:
  - alpha
  - beta
nested:
  flutter:
    uses-material-design: true
''',
    json: '''
{
  "name": "myapp",
  "count": 42,
  "ratio": 3.5,
  "enabled": true,
  "empty": null,
  "tags": ["alpha", "beta"],
  "nested": {"flutter": {"uses-material-design": true}}
}
''',
  ),
  (
    name: 'shared non-cyclic aliases',
    yaml: '''
shared: &s
  a: 1
first: *s
second: *s
''',
    json: '{"shared": {"a": 1}, "first": {"a": 1}, "second": {"a": 1}}',
  ),
  (name: 'NaN double fails', yaml: 'nan: .nan\n', json: null),
  (name: 'positive infinity fails', yaml: 'inf: .inf\n', json: null),
  (name: 'negative infinity fails', yaml: 'inf: -.inf\n', json: null),
  (name: 'integer map key fails', yaml: '1: one\n', json: null),
  (name: 'boolean map key fails', yaml: 'true: yes_val\n', json: null),
  (name: 'null map key fails', yaml: 'null: null_val\n', json: null),
];

void main() {
  group('yamlToJson', () {
    for (final tc in _testCases) {
      test(tc.name, () {
        final decoded = loadYaml(tc.yaml);
        if (tc.json case final expectedJson?) {
          final result = yamlToJson(decoded);
          final expected = jsonDecode(expectedJson);
          if (expected is Map) {
            check(result).isA<Map<String, Object?>>().deepEquals(expected);
          } else if (expected is List) {
            check(result).isA<List<Object?>>().deepEquals(expected);
          } else {
            check(result).equals(expected);
          }
          check(() => jsonEncode(result)).returnsNormally();
        } else {
          check(() => yamlToJson(decoded)).throws<FormatException>();
        }
      });
    }

    test('rejects cyclic maps and lists', () {
      final cyclicMap = <Object?, Object?>{};
      cyclicMap['self'] = cyclicMap;
      check(() => yamlToJson(cyclicMap)).throws<FormatException>();

      final cyclicList = <Object?>[];
      cyclicList.add(cyclicList);
      check(() => yamlToJson(cyclicList)).throws<FormatException>();
    });

    test('unwraps YamlScalar and rejects unexpected Dart objects', () {
      check(yamlToJson(YamlScalar.wrap(7))).equals(7);
      check(
        () => yamlToJson(YamlScalar.wrap(double.nan)),
      ).throws<FormatException>();
      check(
        () => yamlToJson(Uri.parse('https://dart.dev')),
      ).throws<AssertionError>();
    });
  });
}
