// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:yaml/yaml.dart';

typedef Ignore = bool Function(YamlNode);

/// Interface for descriptor objects that can validate and evaluate a value of
/// type [T] from a [YamlNode].
abstract class const Value<T>() {
  /// Validates the [YamlNode] in [path] and returns its value.
  ///
  /// If the [YamlNode] is invalid a [ValidationError] is thrown.
  ///
  /// The [context] is passed from the root of the evaluation and can be used
  /// to pass contextual information to use in the evaluation.
  T evaluate(Path path, {Ignore? ignore, Object? context});

  /// Returns a textual representation of the value type accepted by the [Value]
  /// object. This is used for showing the expected value type for debugging
  /// through [toString].
  String get valueText;

  @override
  String toString() => '$runtimeType:${valueText}';
}

/// Descriptor for a scalar value, either a bool, number, string or `null`.
class const ScalarValue() extends Value<Object?> {
  @override
  Object? evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is! YamlScalar) {
      throw path.createValueError("must be a scalar value");
    }
    return node.value;
  }

  @override
  String get valueText => 'bool|num|String|Null';
}

/// Descriptor for a boolean value.
class const BoolValue() extends Value<bool> {
  @override
  bool evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is! YamlScalar || node.value is! bool) {
      throw path.createValueError('must be a bool');
    }
    return node.value;
  }

  @override
  String get valueText => 'bool';
}

/// Descriptor for a number value, both floating point and integer.
class const NumValue() extends Value<num> {
  @override
  num evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is! YamlScalar || node.value is! num) {
      throw path.createValueError('must be a number');
    }
    return node.value;
  }

  @override
  String get valueText => 'num';
}

/// Descriptor for an integer value.
class const IntValue() extends Value<int> {
  @override
  int evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is! YamlScalar || node.value is! int) {
      throw path.createValueError('must be an integer');
    }
    return node.value;
  }

  @override
  String get valueText => 'int';
}

/// Descriptor for a string value.
class const StringValue() extends Value<String> {
  @override
  String evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is! YamlScalar || node.value is! String) {
      throw path.createValueError("must be a string");
    }
    return node.value;
  }

  @override
  String get valueText => 'String';
}

/// Descriptor for an enum-like string value with a fixed set of valid non-null
/// values.
///
/// When evaluated, these are converted to their corresponding values as defined
/// by the [values] property.
class const EnumValue<E extends Object>(
  /// Mapping from the valid string values to their corresponding evaluated
  /// value.
  final Map<String, E> values,
) extends Value<E> {
  @override
  E evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is! YamlScalar || node.value is! String) {
      throw path.createValueError("must be a string");
    }
    E? value = values[node.value];
    if (value == null) {
      StringBuffer sb = new StringBuffer();
      sb.write("must be one of ");
      int index = 0;
      for (String value in values.keys) {
        if (index > 0) {
          if (index == values.length - 1) {
            sb.write(' or ');
          } else {
            sb.write(', ');
          }
        }
        sb.write("'$value'");
        index++;
      }
      throw path.createValueError(sb.toString());
    }
    return value;
  }

  @override
  String get valueText => '$values';
}

/// A descriptor for a list of values, each of which are described though the
/// [element] object.
class const ListValue<E>(
  /// Descriptor for the list elements.
  final Value<E> element, {
  final ContextText? contextText,
}) extends Value<List<E>> {
  @override
  List<E> evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is! YamlList) {
      throw path.createValueError("must be a list");
    }
    List<E> list = [];
    for (int index = 0; index < node.length; index++) {
      Path elementPath = path.listElement(index, node.nodes[index]);
      if (contextText != null) {
        elementPath.contextText = contextText!;
      }
      list.add(element.evaluate(elementPath, ignore: ignore, context: context));
    }
    return list;
  }

  @override
  String get valueText => 'List<${element.valueText}>';
}

/// Descriptor for a list of values for which a singleton list can be written
/// directly as a string.
///
/// The elements of the list are described by the [element] object.
class const ElementOrListValue<E>(
  /// Descriptor for the list elements.
  final Value<E> element,
) extends Value<List<E>> {
  @override
  List<E> evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is YamlList) {
      List<E> list = [];
      for (int index = 0; index < node.length; index++) {
        list.add(
          element.evaluate(
            path.listElement(index, node.nodes[index]),
            ignore: ignore,
            context: context,
          ),
        );
      }
      return list;
    } else {
      return [element.evaluate(path, ignore: ignore, context: context)];
    }
  }

  @override
  String get valueText => '${element.valueText}|List<${element.valueText}>';
}

/// Base class for implementing support for map values.
abstract base class const MapValueBase<K, T>() extends Value<T> {
  /// Descriptor for the keys in the map.
  Value<K> get key;

  @override
  T evaluate(Path path, {Ignore? ignore, Object? context}) {
    YamlNode node = path.node;
    if (node is! YamlMap) {
      throw path.createValueError("must be a map");
    }
    List<MapEntryPath> entries = [];
    for (MapEntry<dynamic, YamlNode> entry in node.nodes.entries) {
      YamlNode key = entry.key;
      if (ignore == null || !ignore(key)) {
        entries.add(path.mapEntry(key, entry.value));
      }
    }
    T result = evaluateEntries(
      path,
      new Entries(
        base: this,
        path: path,
        entryPaths: entries,
        ignore: ignore,
        context: context,
      ),
      context,
    );
    if (entries.isNotEmpty) {
      throw entries.first.createUnsupportedEntryError();
    }
    return result;
  }

  /// Abstract method used by subclasses to evaluate the entries of a map value.
  T evaluateEntries(Path path, Entries<K, T> entries, Object? context);

  /// Evaluates the value of a single required entry in [entries] with the given
  /// [key] using the [value] as the descriptor for the value.
  ///
  /// When the entry has been evaluated, it is removed from [entries].
  ///
  /// If no such entry exists, a [ValidationError] is thrown.
  V evaluateRequiredEntry<V>({
    required Path path,
    required Entries<K, T> entries,
    required Ignore? ignore,
    required Object? context,
    required K key,
    required Value<V> value,
    ContextText? contextText,
  }) {
    for (int index = 0; index < entries.entryPaths.length; index++) {
      MapEntryPath entry = entries.entryPaths[index];
      K keyResult = this.key.evaluate(
        entry.key,
        ignore: ignore,
        context: context,
      );
      if (key == keyResult) {
        if (contextText != null) {
          entry.contextText = contextText;
        }
        entries.entryPaths.removeAt(index);
        return value.evaluate(entry, ignore: ignore, context: context);
      }
    }
    throw path.createMissingRequiredEntryError(_keyText(key));
  }

  /// Evaluates the value of a single optional entry in [entries] with the given
  /// [key] using the [value] as the descriptor for the value.
  ///
  /// If the entry is found, it is removed from [entries] after it has been
  /// evaluated.
  ///
  /// If no entry is found, [defaultValue] is returned.
  V evaluateOptionalEntry<V>({
    required Path path,
    required Entries<K, T> entries,
    required Ignore? ignore,
    required Object? context,
    required K key,
    required Value<V> value,
    required V defaultValue,
    ContextText? contextText,
  }) {
    for (int index = 0; index < entries.entryPaths.length; index++) {
      MapEntryPath entry = entries.entryPaths[index];
      K keyResult = this.key.evaluate(
        entry.key,
        ignore: ignore,
        context: context,
      );
      if (keyResult == key) {
        if (contextText != null) {
          entry.contextText = contextText;
        }
        entries.entryPaths.removeAt(index);
        return value.evaluate(entry, ignore: ignore, context: context);
      }
    }
    return defaultValue;
  }

  /// Evaluates all remaining [entries] using [value] is the value descriptor.
  ///
  /// The evaluated entries are returned as a map.
  Map<K, V> evaluateMapEntries<V>({
    required Path path,
    required Entries<K, T> entries,
    required Value<V> value,
    required Ignore? ignore,
    required Object? context,
    ContextText Function(K)? contextTextFunction,
  }) {
    Map<K, V> map = {};
    for (int index = 0; index < entries.entryPaths.length; index++) {
      MapEntryPath entry = entries.entryPaths[index];
      K key = this.key.evaluate(entry.key, ignore: ignore, context: context);
      if (contextTextFunction != null) {
        entry.contextText = contextTextFunction(key);
      }
      map[key] = value.evaluate(entry, ignore: ignore, context: context);
    }
    entries.entryPaths.clear();
    return map;
  }

  @override
  String get valueText => '$T';
}

/// Helper object used for evaluating the entries in a map value.
///
/// During evaluation the entries are kept in [entryPaths] and are removed when
/// matched. This allows for detection of unsupported entries as well as support
/// for maps with both known required/optional entries and general entries.
class Entries<K, T>({
  required final MapValueBase<K, T> _base,
  required final Path path,
  required final List<MapEntryPath> entryPaths,
  required final Ignore? ignore,
  required final Object? context,
}) {
  /// Evaluates the required entry the given [key] and descriptor [value].
  V required<V>({
    required K key,
    required Value<V> value,

    ContextText? contextText,
  }) => _base.evaluateRequiredEntry(
    path: path,
    key: key,
    value: value,
    entries: this,
    ignore: ignore,
    context: context,
    contextText: contextText,
  );

  /// Evaluates the optional entry the given [key] and descriptor [value] using
  /// [defaultValue] as the fallback result.
  V optional<V>({
    required K key,
    required Value<V> value,
    required V defaultValue,
    ContextText? contextText,
  }) => _base.evaluateOptionalEntry(
    path: path,
    entries: this,
    ignore: ignore,
    context: context,
    key: key,
    value: value,
    defaultValue: defaultValue,
    contextText: contextText,
  );

  /// Evaluates all remaining values using [values] as descriptor.
  Map<K, V> map<V>(
    Value<V> values, {
    ContextText Function(K)? contextTextFunction,
  }) => _base.evaluateMapEntries(
    path: path,
    entries: this,
    ignore: ignore,
    context: context,
    value: values,
    contextTextFunction: contextTextFunction,
  );
}

/// Base class for simple map values.
sealed class MapValue<K, V> implements Value<Map<K, V>> {
  /// Creates a [MapValue] where there is no restriction on keys with the given
  /// [key] descriptor and where all values are defined by the same [values]
  /// descriptor.
  ///
  /// This is the typical encoding of a general map from strings to values.
  const factory uniform(
    Value<K> key,
    Value<V> values, {
    ContextText Function(K)? contextTextFunction,
  }) = UniformMapValue;

  /// Creates a [MapValue] where each entry is described in [values] by its own
  /// key and value. The [key] descriptor must allow for all valid keys in
  /// [values].
  ///
  /// This is the typical encoding of a map for strings to values where only
  /// a fixed set of keys are supported, possible with distinct meanings.
  const factory select(Value<K> key, List<SelectEntry<K, V>> values) =
      SelectMapValue;
}

/// Descriptor for a map where there is no restriction on keys with the given
/// [key] descriptor and where all values are defined by the same [values]
/// descriptor.
///
/// This is the typical encoding of a general map from strings to values.
final class const UniformMapValue<K, V>(
  @override final Value<K> key,
  final Value<V> values, {
  final ContextText Function(K)? contextTextFunction,
}) extends MapValueBase<K, Map<K, V>> implements MapValue<K, V> {
  @override
  Map<K, V> evaluateEntries(
    Path path,
    Entries<K, Map<K, V>> entries,
    Object? context,
  ) {
    return evaluateMapEntries(
      path: path,
      entries: entries,
      value: values,
      ignore: entries.ignore,
      context: context,
      contextTextFunction: contextTextFunction,
    );
  }

  @override
  String get valueText => 'Map<${key.valueText},${values.valueText}>';
}

/// Descriptor for a map where each entry is described in [values] by its own
/// key and value. The [key] descriptor must allow for all valid keys in
/// [values].
///
/// This is the typical encoding of a map for strings to values where only
/// a fixed set of keys are supported, possible with distinct meanings.
final class const SelectMapValue<K, V>(
  @override final Value<K> key,
  final List<SelectEntry<K, V>> values,
) extends MapValueBase<K, Map<K, V>> implements MapValue<K, V> {
  @override
  Map<K, V> evaluateEntries(
    Path path,
    Entries<K, Map<K, V>> entries,
    Object? context,
  ) {
    Map<K, V> map = {};
    Set<SelectEntry<K, V>> seenEntries = {};
    List<int> validEntries = [];
    outer:
    for (int index = 0; index < entries.entryPaths.length; index++) {
      MapEntryPath entry = entries.entryPaths[index];
      K key = this.key.evaluate(
        entry.key,
        ignore: entries.ignore,
        context: context,
      );
      for (SelectEntry<K, V> value in values) {
        if (value.accept(key)) {
          map[key] = value.evaluate(entry, entries.ignore, context);
          seenEntries.add(value);
          validEntries.add(index);
          continue outer;
        }
      }
    }
    for (int index in validEntries.reversed) {
      entries.entryPaths.removeAt(index);
    }
    for (SelectEntry<K, V> value in values) {
      if (!seenEntries.contains(value)) {
        switch (value) {
          case RequiredEntry():
            throw path.createMissingRequiredEntryError(value.name);
          case OptionalEntry(:V? defaultValue):
            if (defaultValue != null) {
              map[value._key] = defaultValue;
            }
        }
      }
    }
    return map;
  }

  @override
  String get valueText => 'Map<${key.valueText},$V>';
}

/// Base class for map entry values.
sealed class const MapEntryValue<K, V>(
  /// Descriptor for the value supported by this entry.
  final Value<V> _value,
) {
  bool accept(K key);

  V evaluate(MapEntryPath path, Ignore? ignore, Object? context) =>
      _value.evaluate(path, ignore: ignore, context: context);

  String toText() => _value.valueText;
}

/// Descriptor for map entries with no restriction on the key.
class const MapEntries<K, V>(super.value) extends MapEntryValue<K, V> {
  @override
  bool accept(K key) => true;
}

/// Descriptor for map entries for a specific [_key].
sealed class const SelectEntry<K, V>({
  required final K _key,
  required Value<V> value,
}) extends MapEntryValue<K, V> {
  this : super(value);

  String get name => _keyText(_key);

  bool get isRequired;

  @override
  bool accept(K key) => key == _key;
}

/// Descriptor for a required map entry.
class const RequiredEntry<K, V>({required super.key, required super.value})
    extends SelectEntry<K, V> {
  @override
  bool get isRequired => true;
}

/// Descriptor for an optional map entry.
class const OptionalEntry<K, V>({
  required super.key,
  required super.value,
  final V? defaultValue,
}) extends SelectEntry<K, V> {
  @override
  bool get isRequired => false;
}

/// Helper class the allows for conversion of a value from type [X] to type [Y]
/// during evaluation.
///
/// This can for instance be used to convert a list of strings to a list of URIs
/// by encoding the value descriptor as
///
///     Value<List<Uri>> uris = ListValue(Converter(StringValue(), Uri.parse));
///
class const Converter<X, Y>(
  final Value<X> value,
  final Y Function(X) conversion,
) extends Value<Y> {
  @override
  Y evaluate(Path path, {Ignore? ignore, Object? context}) {
    return conversion(value.evaluate(path, ignore: ignore, context: context));
  }

  @override
  String get valueText => '$X->$Y';
}

class const Comment([final String prefix = 'comment:']) {
  bool call(YamlNode node) {
    Object? value = node.value;
    return value is String && value.startsWith(prefix);
  }
}

/// A [Path] describes a YAML node together with the path to it from the root of
/// the YAML document.
///
/// This is used for error reporting as well as given access to parent values
/// during evaluation. For instance if we have map like
///
///     foo:
///       id: 1
///       description: "A foo value"
///     bar:
///       id: 2
///       description: "A bar value"
///
/// where each entry defines is own object with the 'name' property as the entry
/// key and the additional properties 'id' and 'description' as values within
/// a submap, then a natural decoding could be
///
///     {
///       'foo': Obj('foo', 1, "A foo value"),
///       'bar': Obj('bar', 1, "A foo value"),
///     }
///
/// where the object name is part of the created object. For this to be possible
/// the parent node (the 'name' property) must be accessible when evaluating the
/// map holding the additional properties. This is achieved by providing the
/// YAML node through the path, rather than as a sole value.
sealed class Path() {
  /// [ContextText] object that defines how the position and context of a
  /// validation error is presented. This can be set during evaluation such that
  /// error relate to the interpretation rather than the pure syntax of the
  /// YAML source.
  abstract ContextText contextText;

  Path? get _parent;

  /// The YAML node at end of this path.
  YamlNode get node;

  String get _positionText => contextText.position;

  String get _inContextText => contextText.context;

  String get _contextText => _parent?._inContextText ?? '';

  /// Creates a [MapEntryPath] for [value] using a [MapKeyPath] of [key] as the
  /// parent and this as the grandparent.
  MapEntryPath mapEntry(YamlNode key, YamlNode value) =>
      new MapEntryPath(new MapKeyPath(this, key), value);

  /// Creates a [ListElementPath] for the [index]th [node] with this as the
  /// parent.
  ListElementPath listElement(int index, YamlNode node) =>
      new ListElementPath(this, index, node);

  /// Creates a [ValidationError] pointing to [node] with the message [text]
  /// using this path and the parent path for context.
  ValidationError createValueError(String text) {
    return new ValidationError(node, '${_positionText}$text${_contextText}.');
  }

  /// Creates a [ValidationError] pointing to [node] for a missing required
  /// entry of the given [name].
  ValidationError createMissingRequiredEntryError(String name) {
    return new ValidationError(
      node,
      "Missing required entry ${name}"
      "${_inContextText}.",
    );
  }
}

/// Helper class that allows for custom context in validation error messages.
class const ContextText(
  /// Text used for the position text for an error on a YAML node.
  ///
  /// This should be of the form 'The YAML node ' with an initial uppercase
  /// letter and a trailing space. It is used in the beginning of error
  /// messages, for example "The map entry 'foo' " in
  ///
  ///     "The map entry 'foo' must be a string in root node."
  ///
  final String position,

  /// Text used for the context text for an error in the context of a YAML
  /// node.
  ///
  /// This should be of the form ' in the YAML node' with an initial space. It
  /// is used in the end of error messages, for example " in the root value" in
  ///
  ///     "Missing required entry 'foo' in the root value."
  ///
  final String context,
);

/// The path for the root [node].
class RootPath(@override final YamlNode node) extends Path {
  @override
  ContextText contextText = const RootContextText();

  @override
  Path? get _parent => null;
}

/// Default [ContextText] for [RootPath].
class const RootContextText() implements ContextText {
  @override
  String get position => 'The root value ';

  @override
  String get context => ' in the root value';
}

/// Path for a key [node] in map value.
class MapKeyPath(@override final Path _parent, @override final YamlNode node)
    extends Path {
  @override
  late ContextText contextText = new MapEntryContextText(name);

  String get name => _keyText(node.value);
}

/// Default [ContextText] for [MapKeyPath].
class const MapEntryContextText(final String name) implements ContextText {
  @override
  String get context => ' in map entry $name';

  @override
  String get position => 'Map entry $name ';
}

/// Path for a value [node] in a map entry.
class MapEntryPath(final MapKeyPath key, @override final YamlNode node)
    extends Path {
  @override
  ContextText get contextText => key.contextText;

  @override
  void set contextText(ContextText value) {
    key.contextText = value;
  }

  @override
  Path get _parent => key;

  String get name => key.name;

  @override
  String get _contextText => key._contextText;

  @override
  ValidationError createMissingRequiredEntryError(String name) {
    return new ValidationError(
      key.node,
      "Missing required entry ${name}${_inContextText}.",
    );
  }

  ValidationError createUnsupportedEntryError() {
    return new ValidationError(
      key.node,
      "Unsupported entry ${name}${_contextText}.",
    );
  }
}

/// Path for a list element [node].
class ListElementPath(
  @override final Path _parent,
  final int index,
  @override final YamlNode node,
) extends Path {
  @override
  late ContextText contextText = new ListElementContextText(index);
}

/// Default [ContextText] for [ListElementPath].
class const ListElementContextText(final int index) implements ContextText {
  @override
  String get position => 'List element #$index ';

  @override
  String get context => ' in list element #$index';
}

/// Converts a map key value into its corresponding text for use in error
/// messages.
String _keyText(Object? value) => switch (value) {
  String s => "'$s'",
  _ => '$value',
};

/// Error thrown in [Value.evaluate].
class ValidationError(final YamlNode node, final String message) {
  @override
  String toString() => message;

  /// Creates a multiline text of this error using the [fileName] and source
  /// position information in [node] together with the line text (and the
  /// preceding line, if possible) pointing to the error location.
  String toErrorText({required String fileName, required String sourceText}) {
    StringBuffer sb = new StringBuffer();
    int line = node.span.start.line;
    int column = node.span.start.column;
    sb.write('$fileName:${line + 1}:${column + 1}: ${message}');
    List<String> lines = sourceText.split('\n');
    if (line < lines.length) {
      sb.writeln();
      if (line > 0) {
        sb.writeln(lines[line - 1]);
      }
      sb.writeln(lines[line]);
      sb.write('${' ' * column}^');
    }
    return sb.toString();
  }
}
