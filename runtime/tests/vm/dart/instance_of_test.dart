// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests is-checks. Each check runs on many receivers of different classes and
// with different type arguments, so that checks which cache their results are
// also tested with receivers other than the ones they cached.

import 'dart:async';

import 'package:expect/expect.dart';

abstract interface class I {}

mixin M {}

class A {}

class B extends A {}

class C extends B with M implements I {}

class D implements A {}

class G<T> {
  // Checks against types with class type parameters.
  bool isGT(Object? o) => o is G<T>;
  bool isListT(Object? o) => o is List<T>;
  bool isTFunction(Object? o) => o is T Function();
}

class H extends G<int> {}

enum E { e }

bool isObject(Object? o) => o is Object;
bool isNullableA(Object? o) => o is A?;
bool isA(Object? o) => o is A;
bool isB(Object? o) => o is B;
bool isC(Object? o) => o is C;
bool isI(Object? o) => o is I;
bool isM(Object? o) => o is M;
bool isG(Object? o) => o is G;
bool isGDynamic(Object? o) => o is G<dynamic>;
bool isGInt(Object? o) => o is G<int>;
bool isGNum(Object? o) => o is G<num>;
bool isGString(Object? o) => o is G<String>;
bool isFunction(Object? o) => o is Function;
bool isIntToInt(Object? o) => o is int Function(int);
bool isNeverToObject(Object? o) => o is Object? Function(Never);
bool isRecord(Object? o) => o is Record;
bool isIntIntRecord(Object? o) => o is (int, int);
bool isNamedRecord(Object? o) => o is ({int a});
bool isInt(Object? o) => o is int;
bool isNum(Object? o) => o is num;
bool isDouble(Object? o) => o is double;
bool isBool(Object? o) => o is bool;
bool isString(Object? o) => o is String;
bool isList(Object? o) => o is List;
bool isListInt(Object? o) => o is List<int>;
bool isIterableNum(Object? o) => o is Iterable<num>;
bool isFutureOrInt(Object? o) => o is FutureOr<int>;
bool isEnum(Object? o) => o is Enum;
bool isNull(Object? o) => o is Null;
bool isNullableInt(Object? o) => o is int?;
bool isNullableFunction(Object? o) => o is Function?;

// Checks against types with function type parameters.
bool isGOf<T>(Object? o) => o is G<T>;
bool isListOf<T>(Object? o) => o is List<T>;

// A single check that sees more than SubtypeTestCache::kMaxLinearCacheEntries
// different keys, so its cache becomes hash-based.
bool isGIterable(Object? o) => o is G<Iterable<Object>>;

// Adds G<int>, G<List<int>>, G<List<List<int>>> and so on, each with
// different type arguments.
void addNestedGs<T>(List<Object> gs, int count) {
  gs.add(G<T>());
  if (count > 1) addNestedGs<List<T>>(gs, count - 1);
}

// Catch clauses with a type are also implemented with is-checks.
bool catchesA(Object? o) {
  if (o == null) return false;
  try {
    throw o;
  } on A {
    return true;
  } catch (_) {
    return false;
  }
}

bool catchesGInt(Object? o) {
  if (o == null) return false;
  try {
    throw o;
  } on G<int> {
    return true;
  } catch (_) {
    return false;
  }
}

int topLevel(int x) => x;

String stringFunction() => '';

void main() {
  final receivers = <String, Object?>{
    'null': null,
    'Object()': Object(),
    'A()': A(),
    'B()': B(),
    'C()': C(),
    'D()': D(),
    'G<String>()': G<String>(),
    'G<int>()': G<int>(),
    'H()': H(),
    'E.e': E.e,
    'topLevel': topLevel,
    'stringFunction': stringFunction,
    'closure': (int x) => x,
    '(1, 2)': (1, 2),
    '(1, "")': (1, ''),
    '(a: 1)': (a: 1),
    'smi': 1,
    'mint': 1 << 62,
    'double': 1.5,
    'true': true,
    'one-byte string': 'string',
    'two-byte string': '\u{1F600}',
    '<int>[]': <int>[],
    '<num>[]': <num>[],
    'const <String>[]': const <String>[],
    'Future<int>': Future<int>.value(1),
  };

  final allButNull = receivers.keys.where((k) => k != 'null').toSet();
  final ints = {'smi', 'mint'};
  final gInts = {'G<int>()', 'H()'};
  final gs = {'G<String>()', ...gInts};
  final functions = {'topLevel', 'stringFunction', 'closure'};
  final intLists = {'<int>[]'};
  final lists = {...intLists, '<num>[]', 'const <String>[]'};

  // For each check, the receivers it is true for.
  final checks = <String, (bool Function(Object?), Set<String>)>{
    'Object': (isObject, allButNull),
    'A?': (isNullableA, {'null', 'A()', 'B()', 'C()', 'D()'}),
    'A': (isA, {'A()', 'B()', 'C()', 'D()'}),
    'B': (isB, {'B()', 'C()'}),
    'C': (isC, {'C()'}),
    'I': (isI, {'C()'}),
    'M': (isM, {'C()'}),
    'G': (isG, gs),
    'G<dynamic>': (isGDynamic, gs),
    'G<int>': (isGInt, gInts),
    'G<num>': (isGNum, gInts),
    'G<String>': (isGString, {'G<String>()'}),
    'Function': (isFunction, functions),
    'int Function(int)': (isIntToInt, {'topLevel', 'closure'}),
    'Object? Function(Never)': (isNeverToObject, {'topLevel', 'closure'}),
    'Function?': (isNullableFunction, {'null', ...functions}),
    'Record': (isRecord, {'(1, 2)', '(1, "")', '(a: 1)'}),
    '(int, int)': (isIntIntRecord, {'(1, 2)'}),
    '({int a})': (isNamedRecord, {'(a: 1)'}),
    'int': (isInt, ints),
    'int?': (isNullableInt, {'null', ...ints}),
    'num': (isNum, {...ints, 'double'}),
    'double': (isDouble, {'double'}),
    'bool': (isBool, {'true'}),
    'String': (isString, {'one-byte string', 'two-byte string'}),
    'List': (isList, lists),
    'List<int>': (isListInt, intLists),
    'Iterable<num>': (isIterableNum, {...intLists, '<num>[]'}),
    'FutureOr<int>': (isFutureOrInt, {...ints, 'Future<int>'}),
    'Enum': (isEnum, {'E.e'}),
    'Null': (isNull, {'null'}),
    'G<T> with T = int': (G<int>().isGT, gInts),
    'G<T> with T = String': (G<String>().isGT, {'G<String>()'}),
    // The instantiator type arguments of raw and dynamic instances are null.
    'G<T> with T = dynamic': (G<dynamic>().isGT, gs),
    'G<T> for raw G()': (G().isGT, gs),
    'List<T> with T = num': (G<num>().isListT, {...intLists, '<num>[]'}),
    'T Function() with T = String': (
      G<String>().isTFunction,
      {'stringFunction'},
    ),
    'T Function() with T = Object': (
      G<Object>().isTFunction,
      {'stringFunction'},
    ),
    'G<T> with function T = int': (isGOf<int>, gInts),
    'G<T> with function T = Object': (isGOf<Object>, gs),
    'G<T> with function T = dynamic': (isGOf<dynamic>, gs),
    'List<T> with function T = int': (isListOf<int>, intLists),
    'List<T> with function T = String': (
      isListOf<String>,
      {'const <String>[]'},
    ),
    'on A': (catchesA, {'A()', 'B()', 'C()', 'D()'}),
    'on G<int>': (catchesGInt, gInts),
  };

  // Repeat the checks, so that later rounds use the cached results.
  for (int round = 0; round < 3; round++) {
    for (final MapEntry(key: name, value: (check, expected))
        in checks.entries) {
      for (final MapEntry(key: receiverName, value: receiver)
          in receivers.entries) {
        Expect.equals(
          expected.contains(receiverName),
          check(receiver),
          'round $round: $receiverName is $name',
        );
      }
    }
  }

  final nestedGs = <Object>[];
  addNestedGs<int>(nestedGs, 40);
  for (int round = 0; round < 3; round++) {
    for (int i = 0; i < nestedGs.length; i++) {
      // Only G<int>, the first, has no Iterable type argument.
      Expect.equals(
        i > 0,
        isGIterable(nestedGs[i]),
        'round $round: ${nestedGs[i].runtimeType} is G<Iterable<Object>>',
      );
    }
  }
}
