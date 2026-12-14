// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AddCurlyBracesBulkTest);
    defineReflectiveTests(AddCurlyBracesTest);
  });
}

@reflectiveTest
class AddCurlyBracesBulkTest extends BulkFixProcessorTest {
  @override
  String get lintCode => LintNames.curly_braces_in_flow_control_structures;

  Future<void> test_if_elseIf_chain() async {
    await resolveTestCode('''
void foo(bool x, bool y) {
  if (x)
    print(0);
  else if (y)
    print(1);
  else
    print(2);
}
''');
    await assertHasFix('''
void foo(bool x, bool y) {
  if (x) {
    print(0);
  } else if (y) {
    print(1);
  } else {
    print(2);
  }
}
''');
  }
}

@reflectiveTest
class AddCurlyBracesTest extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.addCurlyBraces;

  @override
  String get lintCode => LintNames.curly_braces_in_flow_control_structures;

  // More coverage in the `use_curly_braces_test.dart` assist test.

  Future<void> test_do_block() async {
    await resolveTestCode('''
void f() {
  do print(0); while (true);
}
''');
    await assertHasFix('''
void f() {
  do {
    print(0);
  } while (true);
}
''');
  }

  Future<void> test_if_elseIf_else() async {
    await resolveTestCode('''
void f(bool x, bool y) {
  if (x) {
    print(0);
  } else if (y) {
    print(1);
  } else
    print(2);
}
''');
    await assertHasFix('''
void f(bool x, bool y) {
  if (x) {
    print(0);
  } else if (y) {
    print(1);
  } else {
    print(2);
  }
}
''');
  }

  Future<void> test_if_elseIf_then() async {
    await resolveTestCode('''
void f(bool x, bool y) {
  if (x) {
    print(0);
  } else if (y)
    print(1);
}
''');
    await assertHasFix('''
void f(bool x, bool y) {
  if (x) {
    print(0);
  } else if (y) {
    print(1);
  }
}
''');
  }
}
