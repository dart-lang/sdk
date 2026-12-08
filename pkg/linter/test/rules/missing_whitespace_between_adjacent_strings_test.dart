// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MissingWhitespaceBetweenAdjacentStringsTest);
  });
}

@reflectiveTest
class MissingWhitespaceBetweenAdjacentStringsTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.missing_whitespace_between_adjacent_strings;

  test_argumentToConstructor_dotShorthand() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  A(String s);
}

A x = .new([!'a b'!] 'c');
''');
  }

  test_argumentToMatches() async {
    await assertNoDiagnostics(r'''
var x = matches('(\n)+' '(\n)+' '(\n)+');
void matches(String s) {}
''');
  }

  test_argumentToMatches_withTarget() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  void matches(String s) {}
}
void f(A a) {
  a.matches([!'a b'!] 'c');
}
''');
  }

  test_argumentToRegExpConstructor() async {
    await assertNoDiagnostics(r'''
var x = RegExp('(\n)+' '(\n)+' '(\n)+');
''');
  }

  test_argumentToRegExpConstructor_dotShorthand() async {
    await assertNoDiagnostics(r'''
RegExp x = .new('(\n)+' '(\n)+' '(\n)+');
''');
  }

  test_extraPositionalArgument() async {
    await assertDiagnostics(
      r'''
void f() {
  new Unresolved('aaa' 'bbb');
}
''',
      [
        // No lint
        error(diag.newWithNonType, 17, 10),
      ],
    );
  }

  test_firstPartEndsWithCarriageReturn() async {
    await assertNoDiagnostics(r'''
var x= 'long line\r' 'is long';
''');
  }

  test_firstPartEndsWithSpace() async {
    await assertNoDiagnostics(r'''
var x = 'long line ' 'is long';
''');
  }

  test_firstPartEndsWithTab() async {
    await assertNoDiagnostics(r'''
var x = 'long line\t' 'is long';
''');
  }

  test_leftPartEndsWithInteroplation() async {
    await assertNoDiagnostics(r'''
var f = 1;
var x = 'a $f' 'b';
''');
  }

  test_leftPartEndsWithInterpolation() async {
    await assertNoDiagnostics(r'''
var x = '${1 == 2 ? 'Hello ' : ''}' 'world';
''');
  }

  test_leftPartEndsWithNewline() async {
    await assertNoDiagnostics(r'''
var x = 'long line\n' 'is long';
''');
  }

  test_leftPartEndsWithOpenParenthesis() async {
    await assertNoDiagnostics(r'''
var x = '${1 + 1}(' 'long line)';
''');
  }

  test_leftPartEndsWithSpace_leftPartHasInterpolation() async {
    await assertNoDiagnostics(r'''
var f = 1;
var x = 'long $f line ' 'is long';
''');
  }

  test_leftPartHasNoSpaces() async {
    await assertNoDiagnostics(r'''
var x = 'longLineWithoutSpaceCouldBe' 'AnURL';
''');
  }

  test_noSpacesBetweenStringParts() async {
    await assertDiagnosticsFromMarkup(r'''
var x = [!'long line'!] 'is long';
''');
  }

  test_noSpacesBetweenStringParts_leftHasInterpolation() async {
    await assertDiagnosticsFromMarkup(r'''
var f = 1;
var x = [!'long $f line'!] 'is long';
''');
  }

  test_rightPartStartsWithInterpolation() async {
    await assertNoDiagnostics(r'''
var f = 1;
var x = 'a' '$f b';
''');
  }

  test_secondPartStartsWithSpace() async {
    await assertNoDiagnostics(r'''
var x = 'long line' ' is long';
''');
  }

  test_secondPartStartsWithSpace_eachHasInterpolation_doubleQuotes() async {
    await assertNoDiagnostics(r'''
var f = 1;
var x = "a $f b" " c$f";
''');
  }
}
