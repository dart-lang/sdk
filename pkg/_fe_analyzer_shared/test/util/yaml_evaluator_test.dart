// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:_fe_analyzer_shared/src/util/yaml_evaluator.dart';

void main() {
  group('bool', () {
    test('bool', () {
      checkValue(
        '''
true
''',
        BoolValue(),
        true,
      );
    });
    test('string', () {
      checkError(
        '''
"true"
''',
        BoolValue(),
        '''
test-file:1:1: The root value must be a bool.
"true"
^''',
      );
    });
  });

  group('num', () {
    test('int', () {
      checkValue(
        '''
0
''',
        NumValue(),
        0,
      );
    });
    test('double', () {
      checkValue(
        '''
0.5
''',
        NumValue(),
        0.5,
      );
    });
    test('string', () {
      checkError(
        '''
"true"
''',
        NumValue(),
        '''
test-file:1:1: The root value must be a number.
"true"
^''',
      );
    });
  });

  group('string', () {
    test('string', () {
      checkValue(
        '''
"foo"
''',
        StringValue(),
        "foo",
      );
    });
    test('bool', () {
      checkError(
        '''
true
''',
        StringValue(),
        '''
test-file:1:1: The root value must be a string.
true
^''',
      );
    });
  });

  group('scalar', () {
    test('bool', () {
      checkValue(
        '''
true
''',
        ScalarValue(),
        true,
      );
    });
    test('int', () {
      checkValue(
        '''
0
''',
        ScalarValue(),
        0,
      );
    });
    test('double', () {
      checkValue(
        '''
0.5
''',
        ScalarValue(),
        0.5,
      );
    });
    test('string', () {
      checkValue(
        '''
"foo"
''',
        ScalarValue(),
        "foo",
      );
    });
    test('identifier', () {
      checkValue(
        '''
foo
''',
        ScalarValue(),
        "foo",
      );
    });
    test('null', () {
      checkValue(
        '''
null
''',
        ScalarValue(),
        null,
      );
    });
    test('list', () {
      checkError(
        '''
["true"]
''',
        ScalarValue(),
        '''
test-file:1:1: The root value must be a scalar value.
["true"]
^''',
      );
    });
    test('map', () {
      checkError(
        '''
{}
''',
        ScalarValue(),
        '''
test-file:1:1: The root value must be a scalar value.
{}
^''',
      );
    });
  });

  group('list', () {
    test('list of strings', () {
      checkValue(
        '''
- "foo"
- "bar"
''',
        ListValue(StringValue()),
        ["foo", "bar"],
      );
    });
    test('bool', () {
      checkError(
        '''
true
''',
        ListValue(StringValue()),
        '''
test-file:1:1: The root value must be a list.
true
^''',
      );
    });
    test('list of string and bool', () {
      checkError(
        '''
- "foo"
- true
''',
        ListValue(StringValue()),
        '''
test-file:2:3: List element #1 must be a string in the root value.
- "foo"
- true
  ^''',
      );
    });
  });

  group('map', () {
    test('map of string to bool', () {
      checkValue(
        '''
foo:
  true
bar:
  false
''',
        MapValue.uniform(StringValue(), BoolValue()),
        {"foo": true, "bar": false},
      );
    });
    test('bool', () {
      checkError(
        '''
true
''',
        MapValue.uniform(StringValue(), BoolValue()),
        '''
test-file:1:1: The root value must be a map.
true
^''',
      );
    });
    test('uniform map of string to bool or string', () {
      checkError(
        '''
foo:
  true
bar:
  "false"
''',
        MapValue.uniform(StringValue(), BoolValue()),
        '''
test-file:4:3: Map entry 'bar' must be a bool in the root value.
bar:
  "false"
  ^''',
      );
    });

    test('map of list to bool', () {
      var value = decode(
        '''
[foo]:
  true
[bar]:
  false
''',
        MapValue.uniform(ListValue(StringValue()), BoolValue()),
        null,
      );
      expect(value, isA<Map>());
      var map = value as Map;
      expect(2, map.length);
      var keys = map.keys.toList();
      var values = map.values.toList();
      expect(keys[0], ["foo"]);
      expect(values[0], true);
      expect(keys[1], ["bar"]);
      expect(values[1], false);
    });

    test('select map of string or int to bool', () {
      checkValue(
        '''
foo:
  true
0:
  false
''',
        MapValue.select(ScalarValue(), [
          RequiredEntry<Object?, bool>(key: 'foo', value: BoolValue()),
          OptionalEntry<Object?, bool>(key: 0, value: BoolValue()),
        ]),
        {"foo": true, 0: false},
      );
    });
    test('select map of any to any (valid)', () {
      checkValue(
        '''
foo:
  "bar"
0:
  1
''',
        MapValue.select(ScalarValue(), <SelectEntry<Object?, Object?>>[
          RequiredEntry(key: 'foo', value: StringValue()),
          OptionalEntry(key: 0, value: NumValue()),
        ]),
        {"foo": "bar", 0: 1},
      );
    });
    test('select map of any to any (invalid)', () {
      checkError(
        '''
foo:
  1
0:
  1
''',
        MapValue.select(ScalarValue(), <SelectEntry<Object?, Object?>>[
          RequiredEntry(key: 'foo', value: StringValue()),
          OptionalEntry(key: 0, value: NumValue()),
        ]),
        """
test-file:2:3: Map entry 'foo' must be a string in the root value.
foo:
  1
  ^""",
      );
    });
    test('select map, unsupported entry', () {
      checkError(
        '''
foo:
  "bar"
0:
  1
true:
  false
''',
        MapValue.select(ScalarValue(), <SelectEntry<Object?, Object?>>[
          RequiredEntry(key: 'foo', value: StringValue()),
          OptionalEntry(key: 0, value: NumValue()),
        ]),
        """
test-file:5:1: Unsupported entry true in the root value.
  1
true:
^""",
      );
    });
    test('select map, invalid value', () {
      checkError(
        '''
foo:
  "bar"
0:
  "1"
''',
        MapValue.select(ScalarValue(), <SelectEntry<Object?, Object?>>[
          RequiredEntry(key: 'foo', value: StringValue()),
          OptionalEntry(key: 0, value: NumValue()),
        ]),
        """
test-file:4:3: Map entry 0 must be a number in the root value.
0:
  "1"
  ^""",
      );
    });
    test('select map, missing optional', () {
      checkValue(
        '''
foo:
  true
''',
        MapValue.select(StringValue(), [
          RequiredEntry(key: 'foo', value: BoolValue()),
          OptionalEntry(key: 'bar', value: BoolValue()),
        ]),
        {"foo": true},
      );
    });
    test('select map, missing required', () {
      checkError(
        '''
bar:
  true
''',
        MapValue.select(StringValue(), [
          RequiredEntry(key: 'foo', value: BoolValue()),
          OptionalEntry(key: 'bar', value: BoolValue()),
        ]),
        '''
test-file:1:1: Missing required entry 'foo' in the root value.
bar:
^''',
      );
    });
    test('select map, unsupported entry', () {
      checkError(
        '''
foo:
  true
bar:
  false
baz:
  false
''',
        MapValue.select(StringValue(), [
          RequiredEntry(key: 'foo', value: BoolValue()),
          OptionalEntry(key: 'bar', value: BoolValue()),
        ]),
        '''
test-file:5:1: Unsupported entry 'baz' in the root value.
  false
baz:
^''',
      );
    });
  });

  group('element-or-list', () {
    test('list of string', () {
      checkValue(
        '''
- "foo"
- "bar"
''',
        ElementOrListValue(StringValue()),
        ["foo", "bar"],
      );
    });

    test('string', () {
      checkValue(
        '''
"foo"
''',
        ElementOrListValue(StringValue()),
        ["foo"],
      );
    });

    test('map', () {
      checkValue(
        '''
{}
''',
        ElementOrListValue(MapValue.uniform(StringValue(), StringValue())),
        [{}],
      );
    });

    test('invalid element, scalar', () {
      checkError(
        '''
true
''',
        ElementOrListValue(StringValue()),
        '''
test-file:1:1: The root value must be a string.
true
^''',
      );
    });

    test('invalid element, not scalar', () {
      checkError(
        '''
{}
''',
        ElementOrListValue(IntValue()),
        '''
test-file:1:1: The root value must be an integer.
{}
^''',
      );
    });

    test('list with invalid element', () {
      checkError(
        '''
- "foo"
- true
''',
        ElementOrListValue(StringValue()),
        '''
test-file:2:3: List element #1 must be a string in the root value.
- "foo"
- true
  ^''',
      );
    });
  });

  group('enum', () {
    test('name 1', () {
      checkValue(
        '''
a
''',
        EnumValue({'a': 0, 'b': 3}),
        0,
      );
    });
    test('name 2', () {
      checkValue(
        '''
"b"
''',
        EnumValue({'a': 0, 'b': 3}),
        3,
      );
    });
    test('unknown name of 2', () {
      checkError(
        '''
c
''',
        EnumValue({'a': 0, 'b': 3}),
        '''
test-file:1:1: The root value must be one of 'a' or 'b'.
c
^''',
      );
    });
    test('unknown name of 3', () {
      checkError(
        '''
d
''',
        EnumValue({'a': 0, 'b': 3, 'c': 6}),
        '''
test-file:1:1: The root value must be one of 'a', 'b' or 'c'.
d
^''',
      );
    });
    test('bool', () {
      checkError(
        '''
true
''',
        EnumValue({'a': 0, 'b': 3}),
        '''
test-file:1:1: The root value must be a string.
true
^''',
      );
    });
  });

  group('nested error', () {
    test('map in map, invalid value type', () {
      checkError(
        '''
foo:
  bar:
    true
''',
        MapValue.uniform(
          StringValue(),
          MapValue.uniform(StringValue(), StringValue()),
        ),
        '''
test-file:3:5: Map entry 'bar' must be a string in map entry 'foo'.
  bar:
    true
    ^''',
      );
    });
    test('map in list, invalid value type', () {
      checkError(
        '''
foo:
  - bar:
      true
''',
        MapValue.uniform(
          StringValue(),
          ListValue(MapValue.uniform(StringValue(), StringValue())),
        ),
        '''
test-file:3:7: Map entry 'bar' must be a string in list element #0.
  - bar:
      true
      ^''',
      );
    });
    test('map in map, missing required entry', () {
      checkError(
        '''
boz:
  bar:
    true
''',
        MapValue.uniform(
          StringValue(),
          MapValue.select(StringValue(), [
            RequiredEntry(key: 'foo', value: BoolValue()),
            OptionalEntry(key: 'bar', value: BoolValue()),
          ]),
        ),
        '''
test-file:1:1: Missing required entry 'foo' in map entry 'boz'.
boz:
^''',
      );
    });
  });

  group('conversion', () {
    test('string to int', () {
      checkValue(
        '''
- "fo"
- "bar"
''',
        ListValue(Converter(StringValue(), (a) => a.length)),
        [2, 3],
      );
    });
    test('string to int, invalid parent', () {
      checkError(
        '''
true
''',
        ListValue(Converter(StringValue(), (a) => a.length)),
        '''
test-file:1:1: The root value must be a list.
true
^''',
      );
    });
    test('string to int, invalid element', () {
      checkError(
        '''
- "foo"
- true
''',
        ListValue(Converter(StringValue(), (a) => a.length)),
        '''
test-file:2:3: List element #1 must be a string in the root value.
- "foo"
- true
  ^''',
      );
    });
  });

  group('custom', () {
    test('map of custom objects', () {
      checkValue(
        '''
foo:
  value: 0
  optional: false
bar:
  value: 1
  optional: true
baz:
  value: 2
''',
        MapValue<String, Custom>.uniform(StringValue(), CustomDescriptor()),
        {
          'foo': Custom('foo', value: 0, optional: false, context: 5),
          'bar': Custom('bar', value: 1, optional: true, context: 5),
          'baz': Custom('baz', value: 2, optional: false, context: 5),
        },
        context: 5,
      );
    });
    test('map of custom objects, missing required entry', () {
      checkError(
        '''
foo:
  value: 0
  optional: false
bar:
  optional: true
baz:
  value: 2
''',
        MapValue<String, Custom>.uniform(StringValue(), CustomDescriptor()),
        """
test-file:4:1: Missing required entry 'value' in map entry 'bar'.
  optional: false
bar:
^""",
        context: 5,
      );
    });
  });

  group('ignored', () {
    test('comment in uniform map from int to string', () {
      checkComments(
        '''
{
  "comment:0": "comment 1",
  "comment:1": "comment 2",
  0: "foo",
  1: "bar",
}
''',
        MapValue.uniform(IntValue(), StringValue()),
        {0: 'foo', 1: 'bar'},
        '''
test-file:2:3: Map entry 'comment:0' must be an integer in the root value.
{
  "comment:0": "comment 1",
  ^''',
      );
    });

    test('comment in select map', () {
      checkComments(
        '''
{
  "comment:0": "comment 1",
  "comment:1": "comment 2",
  "foo": 0,
  "bar": true,
}
''',
        MapValue<String, Object>.select(StringValue(), [
          RequiredEntry(key: 'foo', value: IntValue()),
          OptionalEntry(key: 'bar', value: BoolValue()),
        ]),
        {'foo': 0, 'bar': true},
        '''
test-file:2:3: Unsupported entry 'comment:0' in the root value.
{
  "comment:0": "comment 1",
  ^''',
      );
    });

    test('nested comments', () {
      checkComments(
        '''
{
  foo: {
    bar: {
      "comment:0": "comment 1",
      "baz": "boz"
    }
  }
}
''',
        MapValue.uniform(
          StringValue(),
          MapValue.uniform(
            StringValue(),
            MapValue.uniform(StringValue(), StringValue()),
          ),
        ),
        {
          'foo': {
            'bar': {'baz': 'boz'},
          },
        },
        {
          'foo': {
            'bar': {'comment:0': 'comment 1', 'baz': 'boz'},
          },
        },
      );
    });
  });
}

V decode<V>(
  String text,
  Value<V> descriptor,
  Object? context, {
  bool ignoreComments = false,
}) {
  YamlNode node = loadYamlNode(text);
  return descriptor.evaluate(
    new RootPath(node),
    ignore: ignoreComments ? const Comment().call : null,
    context: context,
  );
}

void checkValue<V>(
  String text,
  Value<V> descriptor,
  V expectedValue, {
  Object? context,
  bool ignoreComments = false,
}) {
  V actualValue = decode(
    text,
    descriptor,
    context,
    ignoreComments: ignoreComments,
  );
  expect(expectedValue, equals(actualValue));
}

void checkError<V>(
  String text,
  Value<V> descriptor,
  String expectedText, {
  Object? context,
  bool ignoreComments = false,
}) {
  expect(
    () => decode(text, descriptor, context, ignoreComments: ignoreComments),
    throwsA(
      isA<ValidationError>().having(
        (exception) {
          String actualText = exception.toErrorText(
            fileName: 'test-file',
            sourceText: text,
          );
          if (expectedText != actualText) {
            print('==== yaml =====');
            print(text);
            print('==== error ====');
            print(actualText);
          }
          return actualText;
        },
        'Error message',
        expectedText,
      ),
    ),
  );
}

void checkComments<V>(
  String text,
  Value<V> descriptor,
  V expectedValue,
  Object? withComments,
) {
  checkValue(text, descriptor, expectedValue, ignoreComments: true);
  if (withComments is String) {
    checkError(text, descriptor, withComments);
  } else {
    checkValue(text, descriptor, withComments, ignoreComments: false);
  }
}

class Custom(
  final String name, {
  required final int value,
  final bool optional = true,
  required final int context,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Custom &&
          value == other.value &&
          optional == other.optional &&
          context == other.context;

  @override
  int get hashCode => Object.hash(value, optional, context);

  @override
  String toString() {
    return 'Custom($name,value:$value,optional:$optional,context:$context)';
  }
}

final class const CustomDescriptor() extends MapValueBase<String, Custom> {
  @override
  Value<String> get key => const StringValue();

  @override
  Custom evaluateEntries(
    covariant MapEntryPath path,
    Entries<String, Custom> entries,
    covariant int context,
  ) {
    return new Custom(
      path.key.node.value,
      value: entries.required(key: 'value', value: IntValue()),
      optional: entries.optional(
        key: 'optional',
        value: BoolValue(),
        defaultValue: false,
      ),
      context: context,
    );
  }
}
