// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../../client/completion_driver_test.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SwitchPatternCaseTest);
  });
}

@reflectiveTest
class SwitchPatternCaseTest extends AbstractCompletionDriverTest
    with SwitchPatternCaseTestCases {}

mixin SwitchPatternCaseTestCases on AbstractCompletionDriverTest {
  Future<void> test_afterCase() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case ^
  }
}

class A01 {}
''');
    // TODO(brianwilkerson): Decide whether we should suggest a constructor
    //  (with parens around it) or an object pattern, or both.
    assertResponse(r'''
suggestions
  A01
    kind: class
  A01
    kind: constructorInvocation
  false
    kind: keyword
  true
    kind: keyword
  null
    kind: keyword
  final
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
  var
    kind: keyword
''');
  }

  Future<void> test_afterCase_const_prefixed() async {
    await computeSuggestions('''
enum E0 { v0 }

void f(E0 e) {
  switch (e) {
    case const ^E0.v0:
      break;
  }
}
''');
    assertResponse(r'''
replacement
  right: 2
suggestions
  E0
    kind: enum
  E0.v0
    kind: enumConstant
  null
    kind: keyword
  true
    kind: keyword
  false
    kind: keyword
''');
  }

  Future<void> test_afterCase_const_simple() async {
    await computeSuggestions('''
const c0 = 0;

void f(int x) {
  switch (x) {
    case const ^c0:
      break;
  }
}
''');
    assertResponse(r'''
replacement
  right: 2
suggestions
  c0
    kind: topLevelVariable
  null
    kind: keyword
  true
    kind: keyword
  false
    kind: keyword
''');
  }

  Future<void> test_afterCase_declaredVariablePattern_typeX_name() async {
    // It is essential to import this library.
    // Currently not-yet imported contributor adds classes.
    // But we want to exercise InScopeCompletionPass.
    newFile('$testPackageLibPath/a.dart', r'''
class A01 {}
class A02 {}
class B01 {}
''');

    await computeSuggestions('''
import 'a.dart';

void f(Object? x) {
  switch (x) {
    case 0: break;
    case A0^ y:
      break;
  }
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  A01
    kind: class
  A02
    kind: class
''');
  }

  Future<void> test_afterCase_enum_unqualified_ranksContextEnumFirst() async {
    await computeSuggestions('''
enum E02 { x01 }

enum E01 {
  v01,
  v02;

  String f() {
    switch (this) {
      case ^v01:
        return '';
    }
  }
}
''');
    assertResponse(r'''
replacement
  right: 3
suggestions
  E01
    kind: enum
  E01.v01
    kind: enumConstant
  E01.v02
    kind: enumConstant
  v01
    kind: enumConstant
  v02
    kind: enumConstant
  E02
    kind: enum
  null
    kind: keyword
  false
    kind: keyword
  true
    kind: keyword
  final
    kind: keyword
  const
    kind: keyword
  super
    kind: keyword
  switch
    kind: keyword
  this
    kind: keyword
  var
    kind: keyword
''');
  }

  Future<void> test_afterCase_final_x_name() async {
    await computeSuggestions('''
void f(Object? x) {
  switch (x) {
    case final ^ y:
  }
}

class A01 {}
class A02 {}
class B01 {}
''');
    assertResponse(r'''
suggestions
  A01
    kind: class
  A02
    kind: class
  B01
    kind: class
''');
  }

  Future<void> test_afterCase_nameX_includeClass_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A01 {}
class A02 {}
class B01 {}
''');
    await computeSuggestions('''
import 'a.dart';

void f(Object? x) {
  switch (x) {
    case A0^
  }
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  A01
    kind: class
  A02
    kind: class
  A01
    kind: constructorInvocation
  A02
    kind: constructorInvocation
''');
  }

  Future<void> test_afterCase_nameX_includeClass_local() async {
    await computeSuggestions('''
void f(Object? x) {
  switch (x) {
    case A0^
  }
}

class A01 {}
class A02 {}
class B01 {}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  A01
    kind: class
  A02
    kind: class
  A01
    kind: constructorInvocation
  A02
    kind: constructorInvocation
''');
  }

  Future<void> test_afterCase_nameX_includeClass_notImported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A01 {}
class A02 {}
class B01 {}
''');
    await computeSuggestions('''
void f(Object? x) {
  switch (x) {
    case A0^
  }
}
''');
    // TODO(scheglov): this is wrong, include only const constructors.
    assertResponse(r'''
replacement
  left: 2
suggestions
  A01
    kind: class
  A02
    kind: class
  A01
    kind: constructorInvocation
  A02
    kind: constructorInvocation
''');
  }

  Future<void> test_afterCase_nothing_x_name() async {
    await computeSuggestions('''
void f(Object? x) {
  switch (x) {
    case ^ y:
  }
}

class A01 {}
class A02 {}
class B01 {}
''');
    assertResponse(r'''
suggestions
  A01
    kind: class
  A02
    kind: class
  B01
    kind: class
''');
  }

  Future<void> test_afterCase_partial() async {
    await computeSuggestions('''
void f(Object x) {
  switch (x) {
    case tr^
  }
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  true
    kind: keyword
''');
  }

  Future<void> test_afterCase_qualified_partial() async {
    await computeSuggestions('''
enum E0 { v0 }

void f(E0 e) {
  switch (e) {
    case E^0.v0:
      break;
  }
}
''');
    assertResponse(r'''
replacement
  left: 1
  right: 1
suggestions
  E0
    kind: enum
  E0.v0
    kind: enumConstant
  false
    kind: keyword
  true
    kind: keyword
''');
  }

  Future<void> test_afterCase_qualified_prefix() async {
    await computeSuggestions('''
enum E0 { v0 }

void f(E0 e) {
  switch (e) {
    case ^E0.v0:
      break;
  }
}
''');
    assertResponse(r'''
replacement
  right: 2
suggestions
  E0
    kind: enum
  E0.v0
    kind: enumConstant
  null
    kind: keyword
  false
    kind: keyword
  true
    kind: keyword
  final
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
  var
    kind: keyword
''');
  }

  Future<void> test_afterCase_qualified_when() async {
    await computeSuggestions('''
enum E0 { v0 }

void f(E0 e) {
  switch (e) {
    case ^E0.v0 when true:
      break;
  }
}
''');
    assertResponse(r'''
replacement
  right: 2
suggestions
  E0
    kind: enum
  E0.v0
    kind: enumConstant
  null
    kind: keyword
  false
    kind: keyword
  true
    kind: keyword
  final
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
  var
    kind: keyword
''');
  }

  Future<void> test_afterCase_typeName_nameX() async {
    allowedIdentifiers = {'myValue', 'value'};

    await computeSuggestions('''
class MyValue {}

void f(Object? x) {
  switch (x) {
    case MyValue v^
  }
}
''');
    assertResponse(r'''
replacement
  left: 1
suggestions
  myValue
    kind: identifier
  value
    kind: identifier
''');
  }

  Future<void> test_afterCase_typeName_x() async {
    allowedIdentifiers = {'myValue', 'value'};

    await computeSuggestions('''
class MyValue {}

void f(Object? x) {
  switch (x) {
    case MyValue ^
  }
}
''');
    assertResponse(r'''
suggestions
  myValue
    kind: identifier
  value
    kind: identifier
''');
  }

  Future<void> test_afterColon() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case 'a' : ^
      return;
  }
}
class A01 {}
''');
    assertResponse(r'''
suggestions
  return
    kind: keyword
  break
    kind: keyword
  if
    kind: keyword
  final
    kind: keyword
  throw
    kind: keyword
  A01
    kind: class
  var
    kind: keyword
  A01
    kind: constructorInvocation
  assert
    kind: keyword
  case
    kind: keyword
  const
    kind: keyword
  default:
    kind: keyword
  do
    kind: keyword
  dynamic
    kind: keyword
  false
    kind: keyword
  for
    kind: keyword
  late
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
  true
    kind: keyword
  try
    kind: keyword
  void
    kind: keyword
  while
    kind: keyword
''');
  }

  Future<void> test_afterColon_betweenStatements() async {
    await computeSuggestions('''
void f(int x) {
  switch (x) {
    case 0:
      0;
    ca^
      1;
  }
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  case
    kind: keyword
''');
  }

  Future<void> test_afterColon_notEmpty_case() async {
    await computeSuggestions('''
void f(int x) {
  switch (x) {
    case 0:
      0;
    ca^
  }
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  case
    kind: keyword
''');
  }

  Future<void> test_afterColon_notEmpty_default() async {
    await computeSuggestions('''
void f(int x) {
  switch (x) {
    case 0:
      0;
    de^
  }
}
''');
    assertResponse(r'''
replacement
  left: 2
suggestions
  default:
    kind: keyword
''');
  }

  Future<void> test_afterFinal() async {
    await computeSuggestions('''
void f(Object x) {
  switch (x) {
    case final ^
  }
}
class A01 {}
class A02 {}
class B01 {}
''');
    assertResponse(r'''
suggestions
  A01
    kind: class
  A02
    kind: class
  B01
    kind: class
  dynamic
    kind: keyword
''');
  }

  Future<void> test_afterVar() async {
    await computeSuggestions('''
void f(Object x) {
  switch (x) {
    case var ^
  }
}
class A01 {}
class A02 {}
class B01 {}
''');
    assertResponse(r'''
suggestions
''');
  }

  Future<void> test_beforeColon_afterAs_afterDeclaration() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case var x as ^:
      return;
  }
}
class A01 {}
class A02 {}
class B01 {}
''');
    assertResponse(r'''
suggestions
  A01
    kind: class
  A02
    kind: class
  B01
    kind: class
  dynamic
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterAs_afterReference() async {
    await computeSuggestions('''
void f(Object o) {
  const x = 0;
  switch (o) {
    case x as ^:
      return;
  }
}
class A01 {}
class A02 {}
class B01 {}
''');
    assertResponse(r'''
suggestions
  A01
    kind: class
  A02
    kind: class
  B01
    kind: class
  dynamic
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterConstantPattern() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case 'a' ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterListPattern() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case [2, 3] ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterMapPattern() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case {'a' : 'b'} ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterObjectPattern() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case String(length: 2) ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterParenthesizedPattern() async {
    await computeSuggestions('''
void f(int o) {
  switch (o) {
    case (< 3 || > 7) ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterRecordPattern() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case (1, 2) ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterVariablePattern() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case var x ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterWhen_afterDeclaration() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case var x when ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  false
    kind: keyword
  true
    kind: keyword
  null
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterWhen_afterReference() async {
    await computeSuggestions('''
void f(Object o) {
  const x = 0;
  switch (o) {
    case x when ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  false
    kind: keyword
  true
    kind: keyword
  null
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_beforeColon_afterWildcard() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case var _ ^:
      return;
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }

  Future<void> test_beforeColon_noColonOrStatement() async {
    await computeSuggestions('''
void f(Object o) {
  switch (o) {
    case 'a' ^
  }
}
''');
    assertResponse(r'''
suggestions
  as
    kind: keyword
  when
    kind: keyword
''');
  }
}
