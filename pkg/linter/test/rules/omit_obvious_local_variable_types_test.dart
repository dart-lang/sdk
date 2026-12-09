// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(OmitObviousLocalVariableTypesTest);
  });
}

@reflectiveTest
class OmitObviousLocalVariableTypesTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.omit_obvious_local_variable_types;

  test_as() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!int!] i = n as int;
}

num n = 1;
''');
  }

  test_as_dynamic() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!dynamic!] i = n as dynamic;
}

num n = 1;
''');
  }

  test_cascade() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!A!] a = A()..x..x..x;
}

class A {
  final x = 0;
}
''');
  }

  test_cascade_dotShorthand() async {
    await assertNoDiagnostics(r'''
f() {
  A a = .new()..x..x..x;
}

class A {
  final x = 0;
}
''');
  }

  test_dot_shorthand() async {
    await assertNoDiagnostics(r'''
f() {
  int i = .parse('1');
}
''');
  }

  test_dotShorthand_hashCode() async {
    await assertDiagnostics(
      r'''
class A {
  static A get hashCode => A();
}
void f() {
  A x = .hashCode;
  x;
}
''',
      [error(diag.conflictingStaticAndInstance, 25, 8)],
    );
  }

  test_dotShorthand_hashCode_unresolved() async {
    await assertDiagnostics(
      r'''
void f() {
  int x = .hashCode;
  x;
}
''',
      [error(diag.undefinedStaticMemberReadNotFoundDotShorthand, 22, 8)],
    );
  }

  test_dotShorthand_toString() async {
    await assertDiagnostics(
      r'''
class A {
  static A toString() => A();
}
void f() {
  A x = .toString();
  x;
}
''',
      [error(diag.conflictingStaticAndInstance, 21, 8)],
    );
  }

  test_dotShorthand_toString_unresolved() async {
    await assertDiagnostics(
      r'''
void f() {
  String x = .toString();
  x;
}
''',
      [error(diag.undefinedStaticMemberReadNotFoundDotShorthand, 25, 8)],
    );
  }

  test_forEach_inferredList() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  for ([!String!] s in ['a', 'b', 'c']) { }
}
''');
  }

  test_forEach_inferredList_dotShorthands() async {
    await assertNoDiagnostics(r'''
enum E { a, b, c }

f() {
  for (E e in [.a, .b, .c]) { }
}
''');
  }

  test_forEach_listWithNonObviousElement() async {
    await assertNoDiagnostics(r'''
f() {
  var j = "Hello".length;
  for (int i in [j, 1, j + 1]) { }
}
''');
  }

  test_forEach_noDeclaredType() async {
    await assertNoDiagnostics(r'''
f() {
  for (var i in [1, -2, 3]) { }
}
''');
  }

  test_forEach_nonObviousIterable() async {
    await assertNoDiagnostics(r'''
f() {
  for (int i in list) { }
}
var list = [1, -2, 3];
''');
  }

  test_forEach_typedList() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  for ([!int!] i in <int>[1, -2, 3]) { }
}
''');
  }

  test_genericInvocation_paramIsType() async {
    await assertNoDiagnostics(r'''
T bar<T>(T d) => d;

String f() {
  String h = bar('');
  return h;
}
''');
  }

  test_genericInvocation_typeNeededForInference() async {
    await assertNoDiagnostics(r'''
T bar<T>(dynamic d) => d;

String f() {
  String h = bar('');
  return h;
}
''');
  }

  test_genericInvocation_typeParamProvided() async {
    await assertNoDiagnostics(r'''
T bar<T>(dynamic d) => d;

String f() {
  String h = bar<String>('');
  return h;
}
''');
  }

  test_instanceCreation_generic() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!A<int>!] a = A<int>();
}

class A<X> {}
''');
  }

  test_instanceCreation_generic_ok() async {
    await assertNoDiagnostics(r'''
f() {
  A<num> a = A<int>();
}

class A<X> {}
''');
  }

  test_instanceCreation_nonGeneric() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!A!] a = A();
}

class A {}
''');
  }

  test_instanceCreation_nonGeneric_dotShorthand() async {
    await assertNoDiagnostics(r'''
f() {
  A a = .new();
}

class A {}
''');
  }

  test_list() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!List<String>!] a = ['a', 'b', ('c' as dynamic) as String];
}
''');
  }

  test_list_dotShorthand() async {
    await assertNoDiagnostics(r'''
enum E { a, b, c }

f() {
  List<E> a = [.a, .b, .c];
}
''');
  }

  test_list_ok1() async {
    await assertNoDiagnostics(r'''
f() {
  List<Object> a = [1, true, 2];
}

''');
  }

  test_list_ok2() async {
    await assertNoDiagnostics(r'''
f() {
  List<Object> a = [1, foo(2), 3];
}

List<X> foo<X>(X x) => [x];
''');
  }

  test_literal_bool() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!bool!] b = true;
}
''');
  }

  test_literal_double() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!double!] d = 1.5;
}
''');
  }

  // The type is not obvious.
  test_literal_doubleTypedInt() async {
    await assertNoDiagnostics(r'''
f() {
  double d = 1;
}
''');
  }

  test_literal_int() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!int!] i = 1;
}
''');
  }

  // `Null` is not obvious, the inferred type is `dynamic`.
  test_literal_null() async {
    await assertNoDiagnostics(r'''
f() {
  Null nil = null;
}
''');
  }

  test_literal_string() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!String!] s = "A string";
}
''');
  }

  test_literal_symbol() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!Symbol!] s = #print;
}
''');
  }

  test_local_multiple() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!String!] a = 'a', b = 'b';
}
''');
  }

  test_local_multiple_ok() async {
    await assertNoDiagnostics(r'''
f() {
  var a = 'a', b = 'b';
}
''');
  }

  test_map() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!Map<double, String>!] a = {1.5: 'a'};
}
''');
  }

  test_map_ok1() async {
    await assertNoDiagnostics(r'''
f() {
  Map<Object, String> a = {1: 'a', true: 'b'};
}
''');
  }

  test_map_ok2() async {
    await assertNoDiagnostics(r'''
f() {
  Map<int, Object> a = {1: 'a', 2: #b};
}
''');
  }

  test_map_ok3() async {
    await assertNoDiagnostics(r'''
f() {
  Map<int, String> a = {1: 'a', i: 'b'};
}

var i = 2;
''');
  }

  test_map_ok4() async {
    await assertNoDiagnostics(r'''
f() {
  Map<int, String> a = {1: 'a', 2: b};
}

var b = 'b';
''');
  }

  test_parameter() async {
    await assertDiagnosticsFromMarkup(r'''
void f(int parameter) {
  [!int!] i = parameter;
}
''');
  }

  test_parameter_of_literal() async {
    await assertDiagnosticsFromMarkup(r'''
Function f() {
  return (int parameter) {
    [!int!] i = parameter;
  };
}
''');
  }

  /// Types are considered an important part of the pattern so we
  /// intentionally do not lint on declared variable patterns.
  test_pattern_list_destructured() async {
    await assertNoDiagnostics(r'''
f() {
  var [int a] = <int>[1];
}
''');
  }

  test_pattern_map_destructured() async {
    await assertNoDiagnostics(r'''
f() {
  var {'a': int a} = <String, int>{'a': 1};
}
''');
  }

  test_pattern_object_destructured() async {
    await assertNoDiagnostics(r'''
class A {
  int a;
  A(this.a);
}
f() {
  final A(a: int _b) = A(1);
}
''');
  }

  test_pattern_record_destructured() async {
    await assertNoDiagnostics(r'''
f(Object o) {
  switch (o) {
    case (int x, String s):
  }
}
''');
  }

  test_recordLiteral_namedFields() async {
    await assertNoDiagnostics(r'''
f() {
  ({String path}) main = (path: 'main.dart');
}
''');
  }

  test_recordLiteral_positionalFields() async {
    await assertDiagnosticsFromMarkup(r'''
f() {
  [!(int, String)!] main = (1, 'a');
}
''');
  }

  test_switch_pattern_object() async {
    await assertNoDiagnostics(r'''
class A {
  int a;
  A(this.a);
}

f() {
  switch (A(1)) {
    case A(a: >0 && int b):
  }
}
''');
  }

  test_switch_pattern_record() async {
    await assertNoDiagnostics(r'''
f() {
  switch ((1, 2)) {
    case (int a, final int b):
  }
}
''');
  }
}
