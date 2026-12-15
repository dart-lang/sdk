// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// A library to facilitate programmatic matching against flow graphs
/// collected during IL tests. See runtime/docs/infra/il_tests.md for more
/// info.
library;

import 'dart:io';

typedef Renamer = String Function(String);

/// Flow graph parsed from --print-flow-graph-as-json output.
class FlowGraph {
  final List<dynamic> _blocks;
  final Map<String, InstructionDescriptor> descriptors;
  final Map<String, dynamic> flags;
  final Renamer rename;
  final List<dynamic>? codegenBlockOrder;

  FlowGraph(
    this._blocks,
    Map<String, dynamic> desc,
    this.flags, {
    required this.rename,
    List<dynamic>? codegenBlockOrder,
  }) : descriptors = {
         for (var e in desc.entries)
           e.key: InstructionDescriptor.fromJson(e.value),
       },
       codegenBlockOrder = codegenBlockOrder
           ?.map((idx) => _blocks[idx as int])
           .toList();

  PrettyPrinter get printer => PrettyPrinter(descriptors);

  /// Returns `true` if name [got] taken from the graph matches [expected]
  /// name taking obfuscation into account.
  ///
  /// Each component of a dotted [expected] name (e.g. `Class.method` or
  /// `new Class.name`) is renamed separately.
  bool namesEqual(String expected, String got) {
    if (expected == got) {
      return true;
    }

    const newPrefix = 'new ';
    if (expected.startsWith(newPrefix)) {
      return got.startsWith(newPrefix) &&
          namesEqual(
            expected.substring(newPrefix.length),
            got.substring(newPrefix.length),
          );
    }

    return expected.split('.').map(rename).join('.') == got;
  }

  List<dynamic> blocks({bool inCodegenBlockOrder = false}) {
    return inCodegenBlockOrder ? codegenBlockOrder! : _blocks;
  }

  static void _collectInstructions(dynamic data, List<String> into) {
    if (data is Map) {
      for (var entry in data.entries) {
        if (entry.key == "o" && entry.value is String) {
          into.add(entry.value);
        } else {
          _collectInstructions(entry.value, into);
        }
      }
    } else if (data is List) {
      for (var entry in data) {
        _collectInstructions(entry, into);
      }
    } else {
      if (data is int || data is String) {
        // ok
      } else {
        print("Notice: Unhandled data: ${data.runtimeType}: $data");
      }
    }
  }

  /// Match the sequence of blocks in this flow graph against the given
  /// sequence of matchers: `expected[i]` is expected to match `blocks[i]`,
  /// but there can be more blocks in the graph than matchers (the suffix is
  /// ignored).
  ///
  /// If [env] is provided it will be used as matching environment, otherwise
  /// a fresh instance of [Env] will be created and used.
  ///
  /// This function returns the populated matching environment.
  Env match(
    List<Matcher> expected, {
    Env? env,
    bool inCodegenBlockOrder = false,
  }) {
    env ??= Env(rename: rename, descriptors: descriptors);

    final got = blocks(inCodegenBlockOrder: inCodegenBlockOrder);
    for (var i = 0; i < expected.length; i++) {
      final result = expected[i].match(env, got[i]);
      if (result.isFail) {
        print('Failed to match: ${result.message}');
        dump(inCodegenBlockOrder: inCodegenBlockOrder);
        throw 'Failed to match';
      }
    }

    if (env.unboundNames.isNotEmpty) {
      throw 'Some names left unbound: ${env.unboundNames}';
    }

    return env;
  }

  Map<String, dynamic>? attributesFor(Map<String, dynamic> instr) {
    final attrs = descriptors[instr['o']]?.attributeIndex;
    if (attrs == null) return null;
    return {for (final e in attrs.entries) e.key: instr['d'][e.value]};
  }

  void dump({bool inCodegenBlockOrder = false}) {
    final printer = PrettyPrinter(descriptors);

    final buffer = StringBuffer();
    for (var block in blocks(inCodegenBlockOrder: inCodegenBlockOrder)) {
      printer._formatBlock(buffer, block);
    }
    print(buffer);
  }
}

/// Whether [graph] contains an instruction with one of the given [names].
/// Useful for asserting that an optimization did or did not fire.
bool containsInstruction(FlowGraph graph, Set<String> names) {
  final found = <String>[];
  FlowGraph._collectInstructions(graph.blocks(), found);
  return found.any(names.contains);
}

/// Whether [graph] still performs an array bounds check.
bool hasBoundsCheck(FlowGraph graph) =>
    containsInstruction(graph, const {'GenericCheckBound', 'CheckArrayBound'});

class InstructionDescriptor {
  final List<String> attributes;
  final Map<String, int> attributeIndex;

  InstructionDescriptor.fromJson(List attrs) : this._(attrs.cast<String>());

  InstructionDescriptor._(List<String> attrs)
    : attributes = attrs,
      attributeIndex = {for (var i = 0; i < attrs.length; i++) attrs[i]: i};
}

/// Matching environment.
///
/// This is fundamentally just a name to id mapping which allows to track
/// correspondence between names given to some matchers and blocks/instructions
/// which matched those matchers.
///
/// This object is also used to carry around auxiliary information which might
/// be needed for matching, e.g. [Renamer].
class Env {
  final Map<String, InstructionDescriptor> descriptors;
  final Renamer rename;
  final Map<String, int> nameToId = {};
  final Set<String> unboundNames = {};

  Env({required this.rename, required this.descriptors});

  void bind(String name, Map<String, dynamic> instrOrBlock) {
    final id = instrOrBlock['v'] ?? instrOrBlock['b'];

    if (id == null) {
      throw 'Instruction is not a definition or a block: ${instrOrBlock['o']}';
    }

    if (nameToId.containsKey(name)) {
      if (nameToId[name] != id) {
        throw 'Binding mismatch for $name: got ${nameToId[name]} and $id';
      }
      unboundNames.remove(name);
      return;
    }

    nameToId[name] = id;
  }
}

class PrettyPrinter {
  final Map<String, InstructionDescriptor> descriptors;

  PrettyPrinter(this.descriptors);

  void _formatAttributes(
    StringBuffer buffer,
    Map<String, int> attributeIndex,
    List attributes,
  ) {
    bool addSeparator = false;
    for (final e in attributeIndex.entries) {
      final value = attributes[e.value];
      // Skip printing attributes with value false.
      if (value is bool && !value) continue;
      if (addSeparator) {
        buffer..write(', ');
      }
      buffer.write(e.key);
      if (value is! bool) {
        buffer
          ..write(': ')
          ..write(value);
      }
      addSeparator = true;
    }
  }

  void _formatInternal(StringBuffer buffer, Map<String, dynamic> instr) {
    buffer.write(instr['o']);
    final attrs = descriptors[instr['o']]?.attributeIndex;
    if (attrs != null) {
      buffer.write('[');
      _formatAttributes(buffer, attrs, instr['d']);
      buffer.write(']');
    }
    final condition = instr['cc'];
    if (condition != null) {
      buffer.write(' if ');
      _formatInternal(buffer, condition);
      buffer.write(' then');
    } else {
      final inputs = instr['i']?.map((v) => 'v$v') ?? [];
      buffer
        ..write('(')
        ..writeAll(inputs, ', ')
        ..write(')');
    }
    if (instr['s'] != null) {
      buffer
        ..write(' goto ')
        ..write(instr['s']);
    }
  }

  void formatInstruction(StringBuffer buffer, Map<String, dynamic> instr) {
    if (instr['v'] != null) {
      buffer
        ..write('v')
        ..write(instr['v'])
        ..write(' <- ');
    }
    _formatInternal(buffer, instr);
    if (instr['R'] != null) {
      final range = instr['R'] as List;
      buffer
        ..write(' [')
        ..write(range[0])
        ..write(', ')
        ..write(range[1])
        ..write(']');
    }
    if (instr['T'] != null) {
      final ct = instr['T'];
      final attrs = [
        if (ct['c'] != null) ct['c'],
        if (ct['t'] != null) ct['t'],
        if (ct['s'] == true) '+sentinel',
        if (ct['n'] == true) '+null',
      ];
      buffer
        ..write(' T{')
        ..write(attrs.join(', '))
        ..write('}');
    }
  }

  static String instructionToString(Env e, Map<String, dynamic> instr) {
    final printer = PrettyPrinter(e.descriptors);
    final buffer = StringBuffer();
    printer.formatInstruction(buffer, instr);
    return buffer.toString();
  }

  void _formatBlock(StringBuffer buffer, Map<String, dynamic> block) {
    buffer
      ..write(blockName(block))
      ..write('[')
      ..write(block['o'])
      ..write(']');
    final loops = block['ls'] as List<dynamic>?;
    if (loops != null) {
      for (var i = 0; i < loops.length; i++) {
        final isHeader = i == 0 && block['lh'] == true;
        buffer.write(' loop(${loops[i]}${isHeader ? ', h' : ''})');
      }
    }
    final defs = block['d'] ?? [];
    if (defs.isNotEmpty) {
      buffer.writeln(' {');
      for (final instr in defs) {
        buffer.write('  ');
        formatInstruction(buffer, instr);
        buffer.writeln();
      }
      buffer.write('}');
    }
    if (block['o'] == 'TryEntry') {
      if (block['tryBody'] != null) {
        buffer.write(' tryBody: B${block["tryBody"]}');
      }
      if (block['catches'] != null) {
        buffer.write(' catches: B${block["catches"]}');
      }
    }
    buffer.writeln();
    for (final instr in block['is'] ?? []) {
      buffer.write('  ');
      formatInstruction(buffer, instr);
      buffer.writeln();
    }
  }

  static String blockName(Map<String, dynamic> block) => 'B${block['b']}';
}

abstract class Matcher {
  /// Try matching this matcher against the given value. Returns
  /// [MatchStatus.matched] if match succeeded and an instance of
  /// [MatchStatus.fail] otherwise.
  MatchStatus match(Env e, dynamic v);
}

abstract class ElementMatcher extends Matcher {}

class MatchStatus {
  final String? message;

  const MatchStatus._matched() : message = null;
  const MatchStatus.fail(String message) : message = message;

  bool get isMatch => message == null;
  bool get isFail => message != null;

  static const MatchStatus matched = MatchStatus._matched();

  void expectMatched(String s) {
    if (message != null) {
      throw 'Failed to match: $message';
    }
  }

  @override
  String toString() {
    return isMatch ? 'MatchStatus.success()' : 'MatchStatus.fail($message)';
  }
}

/// Matcher which always succeeds.
class _AnyMatcher implements ElementMatcher {
  const _AnyMatcher();

  @override
  MatchStatus match(Env e, v) => MatchStatus.matched;

  @override
  String toString() {
    return '*';
  }
}

/// Matcher which updates matching environment when it succeeds.
class _BoundMatcher<M extends Matcher> implements Matcher {
  final String name;
  final M nested;

  _BoundMatcher(this.name, this.nested);

  @override
  MatchStatus match(Env e, dynamic v) {
    final result = nested.match(e, v);
    if (result.isMatch) {
      e.bind(name, v);
    }
    return result;
  }

  @override
  String toString() {
    return '$name <- $nested';
  }
}

class _BoundElementMatcher extends _BoundMatcher<ElementMatcher>
    implements ElementMatcher {
  _BoundElementMatcher(super.name, super.nested);
}

/// Matcher which matches a specified value [v].
class _EqualsMatcher implements Matcher {
  final dynamic expected;

  _EqualsMatcher(this.expected);

  @override
  MatchStatus match(Env e, got) {
    if (expected == got) {
      return MatchStatus.matched;
    }

    // Some instructions refer to obfuscated names, try to rename
    // the expectation and try again. For strings of form "Instance of C"
    // apply renaming to class name part only.
    if (expected is String && got is String) {
      const instanceOfPrefix = "Instance of ";

      final String renamed;
      if (expected.startsWith(instanceOfPrefix)) {
        final className = expected.substring(instanceOfPrefix.length);
        renamed = instanceOfPrefix + e.rename(className);
      } else {
        renamed = e.rename(expected);
      }

      if (renamed == got) {
        return MatchStatus.matched;
      }
    }

    return MatchStatus.fail('expected $expected got $got');
  }

  @override
  String toString() => '$expected';
}

/// Matcher which matches the value which is equivalent to the binding
/// with the given [name] in the matching environment.
///
/// If this matcher is [binding] then it will populate the binding in the
/// matching environment if the [name] is not bound yet on the first call
/// to [match]. Otherwise if the [name] is not bound when [match] is called
/// an exception will be thrown.
///
/// Binding matchers are used when we might see the use of a value before its
/// definition (e.g. we usually use the name of the block in the `Goto` or
/// `Branch` before we see the block itself).
class _RefMatcher implements Matcher {
  final String name;
  final bool binding;

  _RefMatcher(this.name, {this.binding = false});

  @override
  MatchStatus match(Env e, v) {
    if (e.nameToId.containsKey(name)) {
      return e.nameToId[name] == v
          ? MatchStatus.matched
          : MatchStatus.fail(
              'expected $name to bind to ${e.nameToId[name]} but got $v',
            );
    }

    if (!binding) {
      throw UnimplementedError('Unbound reference to ${name}');
    }

    e.unboundNames.add(name);
    e.nameToId[name] = v;
    return MatchStatus.matched;
  }

  @override
  String toString() {
    return name;
  }
}

/// A wrapper which matches a list of matchers against a list of values.
class _ListMatcher implements Matcher {
  final List<Matcher> expected;

  _ListMatcher(this.expected);

  @override
  MatchStatus match(Env e, dynamic got) {
    if (got is! List) {
      return MatchStatus.fail('expected List, got ${got.runtimeType}');
    }

    if (expected.length > got.length) {
      return MatchStatus.fail(
        'expected at least ${expected.length} elements got ${got.length}',
      );
    }

    for (var i = 0; i < expected.length; i++) {
      final result = expected[i].match(e, got[i]);
      if (result.isFail) {
        return MatchStatus.fail(
          'mismatch at index ${i}, expected ${expected[i]} '
          'got ${got[i]}: ${result.message}',
        );
      }
    }

    if (expected.last is _AnyMatcher || expected.length == got.length) {
      return MatchStatus.matched;
    }

    return MatchStatus.fail(
      'expected exactly ${expected.length} elements got ${got.length}',
    );
  }

  @override
  String toString() => '[${expected.join(',')}]';
}

/// A matcher which matches a block of the specified [kind] and contents.
///
/// Contents are specified as a sequence of matchers ([body]). Matching is
/// done in order: we let the first matcher consume as much as it wants from
/// the sequence of instructions, then we switch to the next matcher and so on.
/// With the exception of `seq(...)` matcher all other matchers consume at
/// most one matching instruction. `seq(...)` matcher consumes matching
/// instructions as long as they do not match the next matcher (if any).
///
/// For example, `[match.seq(match.any), match.Goto()]` will consume
/// instructions until it finds `Goto`.
///
/// If [isLoopHeader] is not `null` then the block is expected to be (or
/// not to be) a loop header.
class _BlockMatcher implements Matcher {
  final String kind;
  final List<ElementMatcher> body;
  final bool? isLoopHeader;

  _BlockMatcher(this.kind, [this.body = const [], this.isLoopHeader]);

  @override
  MatchStatus match(Env e, covariant Map<String, dynamic> block) {
    if (block['o'] != '${kind}Entry') {
      return MatchStatus.fail(
        'Expected block of kind ${kind} got ${block['o']} '
        'when matching B${block['b']}',
      );
    }

    if (isLoopHeader != null && isLoopHeader != (block['lh'] == true)) {
      return MatchStatus.fail(
        'Expected B${block['b']} to ${isLoopHeader! ? '' : 'not '}'
        'be a loop header',
      );
    }

    final gotBody = [...?block['d'], ...?block['is']];

    var matcherIndex = 0;
    for (int i = 0; i < gotBody.length && matcherIndex < body.length; i++) {
      final matcher = body[matcherIndex];

      if (matcher is _SequenceMatcher) {
        if (matcherIndex + 1 < body.length) {
          final nextMatcher = body[matcherIndex + 1];
          if (nextMatcher.match(e, gotBody[i]).isMatch) {
            matcherIndex += 2;
            continue;
          }
        }
      }

      final result = matcher.match(e, gotBody[i]);
      if (result.isMatch) {
        if (matcher is! _SequenceMatcher) {
          matcherIndex++;
        }
      } else {
        return MatchStatus.fail(
          'Unmatched instruction: ${body[matcherIndex]} '
          'in block B${block['b']}: '
          'got ${PrettyPrinter.instructionToString(e, gotBody[i])}',
        );
      }
    }

    // We have no more instructions in the body and the current matcher.
    // Skip trailing seq(...) matchers, as these can consume 0
    // instructions and we want to see if we have a matcher after these
    // which requires exactly 1 instruction.
    while (matcherIndex < body.length &&
        body[matcherIndex] is _SequenceMatcher) {
      matcherIndex++;
    }
    if (matcherIndex < body.length) {
      return MatchStatus.fail(
        'Unmatched instruction: ${body[matcherIndex]} '
        'in block B${block['b']}',
      );
    }
    return MatchStatus.matched;
  }
}

/// Matches instructions whose opcode is not in [ops].
class _NoneOfMatcher implements ElementMatcher {
  final Set<String> ops;

  _NoneOfMatcher(this.ops);

  @override
  MatchStatus match(Env e, covariant Map<String, dynamic> instr) {
    return ops.contains(instr['o'])
        ? MatchStatus.fail('unexpected instruction ${instr['o']}')
        : MatchStatus.matched;
  }

  @override
  String toString() => 'noneOf($ops)';
}

/// Matches a sequence of instructions all matching [nested] matcher.
class _SequenceMatcher implements ElementMatcher {
  final ElementMatcher nested;

  _SequenceMatcher(this.nested);

  @override
  MatchStatus match(Env e, covariant Map<String, dynamic> instr) {
    return nested.match(e, instr);
  }

  @override
  String toString() => 'seq($nested)';
}

class _TryBlockMatcher implements Matcher {
  final String? tryBody;
  final String? catches;
  _TryBlockMatcher(this.tryBody, this.catches);

  @override
  MatchStatus match(Env e, covariant Map<String, dynamic> block) {
    if (block['o'] != 'TryEntry') {
      return MatchStatus.fail(
        'Expected TryEntry block, got ${block['o']} '
        'when matching B${block['b']}',
      );
    }
    if (tryBody != null && "B${block['tryBody']}" != tryBody) {
      return MatchStatus.fail(
        'Expected tryBody block $tryBody , got B${block['tryBody']} '
        'when matching B${block['b']}',
      );
    }
    if (catches != null && "B${block['catches']}" != catches) {
      return MatchStatus.fail(
        'Expected catches block $catches , got B${block['catches']} '
        'when matching B${block['b']}',
      );
    }
    return MatchStatus.matched;
  }
}

/// A matcher for instruction's named attributes.
///
/// Attributes are resolved to their indices through [Env.descriptors].
class _AttributesMatcher implements Matcher {
  final String op;
  final Map<String, Matcher> matchers;

  _ListMatcher? impl;

  _AttributesMatcher(this.op, this.matchers);

  @override
  MatchStatus match(Env e, dynamic v) {
    impl ??= _ListMatcher(
      e.descriptors[op]!.attributes
          .map((name) => matchers[name] ?? const _AnyMatcher())
          .toList(),
    );
    return impl!.match(e, v);
  }

  @override
  String toString() {
    return matchers.toString();
  }
}

/// Matcher which matches an instruction with opcode [op] and properties
/// specified in [matchers] map.
class InstructionMatcher implements ElementMatcher {
  final String op;
  final Map<String, Matcher> matchers;

  InstructionMatcher({
    required String op,
    List<Matcher>? data,
    List<Matcher>? inputs,
  }) : this._(
         op: op,
         matchers: {
           if (data != null) 'd': _ListMatcher(data),
           if (inputs != null) 'i': _ListMatcher(inputs),
         },
       );

  InstructionMatcher._({required this.op, required this.matchers});

  @override
  MatchStatus match(Env e, covariant Map<String, dynamic> instr) {
    if (instr['o'] != op) {
      return MatchStatus.fail('expected instruction ${op} got ${instr['o']}');
    }

    for (var entry in matchers.entries) {
      final result = entry.value.match(e, instr[entry.key]);
      if (result.isFail) {
        return result;
      }
    }

    return MatchStatus.matched;
  }

  @override
  String toString() {
    return '$op($matchers)';
  }
}

class _CompileTypeMatcher implements Matcher {
  final String? concreteClass;
  final String? type;
  final bool canBeSentinel;
  final bool canBeNull;

  _CompileTypeMatcher({
    this.concreteClass,
    this.type,
    required this.canBeSentinel,
    required this.canBeNull,
  });

  static final typenamePattern = RegExp(r'(\w+)(?:<(.*)>)?$');

  static ({String className, List<String> typeArgs}) splitTypeName(
    String typeName,
  ) {
    final m = typenamePattern.firstMatch(typeName);
    if (m == null) {
      throw ArgumentError.value(typeName, 'typeName', 'Failed to parse type');
    }
    return (
      className: m[1]!,
      typeArgs:
          m[2]?.split(',').map((v) => v.trim()).toList(growable: false) ??
          const [],
    );
  }

  static bool compareTypeNames(
    Env e, {
    required String got,
    required String expected,
  }) {
    if (got == expected) {
      return true;
    }

    // We might be running in an obfuscated mode. In this case compare
    // individual components in the type name.
    final gotType = splitTypeName(got);
    final expectedType = splitTypeName(expected);

    if (gotType.className != e.rename(expectedType.className)) {
      return false;
    }

    if (gotType.typeArgs.length != expectedType.typeArgs.length) {
      return false;
    }

    for (var i = 0; i < gotType.typeArgs.length; i++) {
      if (!compareTypeNames(
        e,
        got: gotType.typeArgs[i],
        expected: expectedType.typeArgs[i],
      )) {
        return false;
      }
    }

    return true;
  }

  @override
  MatchStatus match(Env e, covariant Map<String, dynamic> compileType) {
    if (concreteClass != null &&
        !compareTypeNames(
          e,
          got: compileType['c']!,
          expected: concreteClass!,
        )) {
      return MatchStatus.fail(
        'expected concrete class to be $concreteClass but got ${compileType['c']}',
      );
    }

    if (type != null &&
        !compareTypeNames(e, got: compileType['t']!, expected: type!)) {
      return MatchStatus.fail(
        'expected type to be $type but got ${compileType['t']}',
      );
    }

    final gotCanBeSentinel = compileType['s'] == true;
    if (canBeSentinel != gotCanBeSentinel) {
      return MatchStatus.fail(
        'expected canBeSentinel to be $canBeSentinel but got $gotCanBeSentinel',
      );
    }

    final gotCanBeNull = compileType['n'] == true;
    if (canBeNull != gotCanBeNull) {
      return MatchStatus.fail(
        'expected canBeNull to be $canBeNull but got $gotCanBeNull',
      );
    }

    return MatchStatus.matched;
  }

  @override
  String toString() {
    return "CompileType(canBeSentinel: $canBeSentinel, "
        "canBeNull: $canBeNull, "
        "concreteClass: ${concreteClass ?? '?'}, "
        "type: ${type ?? '?'})";
  }
}

const int minInt64 = -0x8000000000000000;
const int maxInt64 = 0x7fffffffffffffff;

class _RangeMatcher implements Matcher {
  final Matcher min;
  final Matcher max;

  _RangeMatcher(this.min, this.max);

  @override
  MatchStatus match(Env e, dynamic v) {
    if (v is! List || v.length != 2) {
      return MatchStatus.fail('expected range [min, max] got $v');
    }
    final minResult = min.match(e, v[0]);
    if (minResult.isFail) {
      return MatchStatus.fail('range min mismatch: ${minResult.message}');
    }
    final maxResult = max.match(e, v[1]);
    if (maxResult.isFail) {
      return MatchStatus.fail('range max mismatch: ${maxResult.message}');
    }
    return MatchStatus.matched;
  }

  @override
  String toString() => 'Range[$min, $max]';
}

/// Sequence of matchers which should be matched one after another without
/// inserting implicit wildcard `seq(any)` matchers in between.
class _TightMatcherSequence {
  final List<ElementMatcher> matchers;
  _TightMatcherSequence(this.matchers);
}

/// This class uses `noSuchMethod` to allow writing code like
///
/// ```
/// match.Op(in0, ..., inN, attr0: a0, ..., attrK: aK)
/// ```
///
/// This will produce an instruction matcher which matches opcode `Op` and
/// expects `in0, ..., inN` to match instructions inputs, while `a0, ...`
/// matchers are expected to match attributes with names `attr0, ...`.
///
/// Block matchers are created with
///
/// ```
/// match.block(kind, [body])
/// match.block(kind, [body], isLoopHeader: true|false)
/// ```
class Matchers {
  _TryBlockMatcher tryBlock({String? tryBody, String? catches}) {
    return _TryBlockMatcher(tryBody, catches);
  }

  ElementMatcher noneOf(Set<String> ops) => _NoneOfMatcher(ops);

  ElementMatcher seq(ElementMatcher nested) => _SequenceMatcher(nested);

  _TightMatcherSequence tight(List<dynamic> nested) =>
      _TightMatcherSequence(nested.cast<ElementMatcher>());

  final _AnyMatcher any = const _AnyMatcher();

  // ignore: non_constant_identifier_names
  InstructionMatcher Goto(String dest) => InstructionMatcher._(
    op: 'Goto',
    matchers: {
      's': _ListMatcher([_blockRef(dest)]),
    },
  );

  // ignore: non_constant_identifier_names
  InstructionMatcher Branch(
    Matcher compare, {
    String? ifTrue,
    String? ifFalse,
  }) => InstructionMatcher._(
    op: 'Branch',
    matchers: {
      'cc': compare,
      's': _ListMatcher([
        ifTrue != null ? _blockRef(ifTrue) : any,
        ifFalse != null ? _blockRef(ifFalse) : any,
      ]),
    },
  );

  // ignore: non_constant_identifier_names
  Matcher CompileType({
    String? concreteClass,
    String? type,
    bool canBeNull = false,
    bool canBeSentinel = false,
  }) => _CompileTypeMatcher(
    concreteClass: concreteClass,
    type: type,
    canBeSentinel: canBeSentinel,
    canBeNull: canBeNull,
  );

  // ignore: non_constant_identifier_names
  Matcher Range({dynamic min, dynamic max}) => _RangeMatcher(
    min != null ? _toAttributeMatcher(min) : any,
    max != null ? _toAttributeMatcher(max) : any,
  );

  @override
  Object? noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #block) {
      final unexpected = invocation.namedArguments.keys.toSet()
        ..remove(#isLoopHeader);
      if (unexpected.isNotEmpty) {
        throw ArgumentError('Unexpected named arguments: $unexpected');
      }
      final args = invocation.positionalArguments;
      final bodyMatchers = <ElementMatcher>[];
      final body = args.length > 1 ? args[1] as List<dynamic> : const [];
      for (var m in body) {
        if (m is _TightMatcherSequence) {
          // Tight subsection inside the block: insert it without interspersing
          // with seq(any) matchers.
          bodyMatchers.addAll(m.matchers);
        } else {
          bodyMatchers.add(seq(any));
          bodyMatchers.add(m);
        }
      }
      return _BlockMatcher(
        args[0] as String,
        bodyMatchers,
        invocation.namedArguments[#isLoopHeader] as bool?,
      );
    }

    const specialAttrs = {#T, #range};

    final data = {
      for (var e in invocation.namedArguments.entries)
        if (!specialAttrs.contains(e.key))
          getName(e.key): Matchers._toAttributeMatcher(e.value),
    };
    final op = getName(invocation.memberName);
    final binding = op == 'Phi'; // Allow Phis to have undeclared arguments.
    final inputs = invocation.positionalArguments
        .map((v) => Matchers._toInputMatcher(v, binding: binding))
        .toList();
    final compileTimeMatcher = invocation.namedArguments.containsKey(#T)
        ? invocation.namedArguments[#T] as _CompileTypeMatcher
        : null;
    final rangeMatcher = invocation.namedArguments.containsKey(#range)
        ? invocation.namedArguments[#range] as _RangeMatcher
        : null;
    return InstructionMatcher._(
      op: op,
      matchers: {
        if (data.isNotEmpty) 'd': _AttributesMatcher(op, data),
        if (inputs.isNotEmpty) 'i': _ListMatcher(inputs),
        if (compileTimeMatcher != null) 'T': compileTimeMatcher,
        if (rangeMatcher != null) 'R': rangeMatcher,
      },
    );
  }

  static Matcher _blockRef(String name) => _RefMatcher(name, binding: true);

  static Matcher _toAttributeMatcher(dynamic v) {
    if (v is Matcher) {
      return v;
    } else {
      return _EqualsMatcher(v);
    }
  }

  static Matcher _toInputMatcher(dynamic v, {bool binding = false}) {
    if (v is Matcher) {
      return v;
    } else if (v is String) {
      return _RefMatcher(v, binding: binding);
    } else {
      throw ArgumentError.value(
        v,
        'v',
        'Expected either a Matcher or a String (binding name)',
      );
    }
  }
}

/// Extension which enables `'name' << matcher` syntax for creating bound
/// matchers.
extension BindingExtension on String {
  Matcher operator <<(Matcher matcher) {
    return matcher is ElementMatcher
        ? _BoundElementMatcher(this, matcher)
        : _BoundMatcher(this, matcher);
  }
}

final dynamic match = Matchers();

/// This file should not depend on dart:mirrors because it is imported into
/// tests, which are compiled in AOT mode. So instead we let compare_il driver
/// set this field.
late String Function(Symbol) getName;

const testRunnerKey = 'test_runner.configuration';

final bool isSimulator = (() {
  if (bool.hasEnvironment(testRunnerKey)) {
    const config = String.fromEnvironment(testRunnerKey);
    return config.contains('-sim');
  }
  final runtimeConfiguration = Platform.environment['DART_CONFIGURATION'];
  if (runtimeConfiguration == null) {
    throw 'Expected DART_CONFIGURATION to be defined';
  }
  return runtimeConfiguration.contains('SIM');
})();

final bool is32BitConfiguration = (() {
  if (bool.hasEnvironment(testRunnerKey)) {
    const config = String.fromEnvironment(testRunnerKey);
    // No IA32 as AOT mode is unsupported there.
    return config.endsWith('arm') ||
        config.endsWith('arm_x64') ||
        config.endsWith('riscv32');
  }
  final runtimeConfiguration = Platform.environment['DART_CONFIGURATION'];
  if (runtimeConfiguration == null) {
    throw 'Expected DART_CONFIGURATION to be defined';
  }
  // No IA32 as AOT mode is unsupported there.
  return runtimeConfiguration.endsWith('ARM') ||
      runtimeConfiguration.endsWith('ARM_X64') ||
      runtimeConfiguration.endsWith('RISCV32');
})();

final String _config = (() {
  if (bool.hasEnvironment(testRunnerKey)) {
    return const String.fromEnvironment(testRunnerKey);
  } else if (Platform.environment['DART_CONFIGURATION']
      case final runtimeConfiguration?) {
    return runtimeConfiguration.toLowerCase();
  } else {
    throw 'Expected either $testRunnerKey or DART_CONFIGURATION to be defined';
  }
})();

final bool isArm64 = _config.endsWith('arm64');
final bool isX64 = _config.endsWith('x64') && !_config.endsWith('arm_x64');
