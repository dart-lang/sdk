// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test/expect.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ReplaceWithDecoratedBoxTest);
    defineReflectiveTests(ReplaceWithDecoratedBoxInFileTest);
    defineReflectiveTests(ReplaceWithDecoratedBoxBulkTest);
  });
}

@reflectiveTest
class ReplaceWithDecoratedBoxBulkTest extends BulkFixProcessorTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  String get lintCode => LintNames.use_decorated_box;

  Future<void> test_dotShorthand_insideContainer() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

Widget wrap({required Container c}) => c;

Widget f() {
  return Container(
    decoration: BoxDecoration(),
    child: wrap(
      c: .new(
        decoration: BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''');
    await assertHasFix('''
import 'package:flutter/material.dart';

Widget wrap({required Container c}) => c;

Widget f() {
  return DecoratedBox(
    decoration: BoxDecoration(),
    child: wrap(
      c: .new(
        decoration: BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''');
  }

  Future<void> test_singleFile() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

void f(Color color) {
  Container(
    decoration: BoxDecoration(),
    child: Container(
      decoration: const BoxDecoration(),
      child: const Text(''),
    ),
  );
}
''');
    await assertHasFix('''
import 'package:flutter/material.dart';

void f(Color color) {
  const DecoratedBox(
    decoration: BoxDecoration(),
    child: DecoratedBox(
      decoration: BoxDecoration(),
      child: Text(''),
    ),
  );
}
''');
  }
}

@reflectiveTest
class ReplaceWithDecoratedBoxInFileTest extends FixInFileProcessorTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  List<String> get lintCodes => [LintNames.use_decorated_box];

  Future<void> test_functionExpression() async {
    await resolveTestCode(r'''
import 'package:flutter/material.dart';

void f() {
  Container(
    decoration: const BoxDecoration(),
    child: InkWell(
      onHover: (b) {
        Container(
          decoration: const BoxDecoration(),
          child: const Text(''),
        );
      },
      child: Container(
        decoration: const BoxDecoration(),
        child: const Text(''),
      ),
    ),
  );
}
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, r'''
import 'package:flutter/material.dart';

void f() {
  DecoratedBox(
    decoration: const BoxDecoration(),
    child: InkWell(
      onHover: (b) {
        Container(
          decoration: const BoxDecoration(),
          child: const Text(''),
        );
      },
      child: Container(
        decoration: const BoxDecoration(),
        child: const Text(''),
      ),
    ),
  );
}
''');
  }

  Future<void> test_notDirectParent() async {
    await resolveTestCode(r'''
import 'package:flutter/material.dart';

void f() {
  Container(
    decoration: const BoxDecoration(),
    child: Container(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, r'''
import 'package:flutter/material.dart';

void f() {
  DecoratedBox(
    decoration: const BoxDecoration(),
    child: Container(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''');
  }

  Future<void> test_parentConst_childConst() async {
    await resolveTestCode(r'''
import 'package:flutter/material.dart';

void f() {
  Container(
    decoration: const BoxDecoration(),
    child: Container(
      decoration: const BoxDecoration(),
      child: const Text(''),
    ),
  );
}
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, r'''
import 'package:flutter/material.dart';

void f() {
  const DecoratedBox(
    decoration: BoxDecoration(),
    child: DecoratedBox(
      decoration: BoxDecoration(),
      child: Text(''),
    ),
  );
}
''');
  }

  Future<void> test_parentConst_childNotConst() async {
    await resolveTestCode(r'''
import 'package:flutter/material.dart';

void f(int i) {
  Container(
    decoration: const BoxDecoration(),
    child: Container(
      decoration: const BoxDecoration(),
      child: Text('$i'),
    ),
  );
}
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, r'''
import 'package:flutter/material.dart';

void f(int i) {
  DecoratedBox(
    decoration: const BoxDecoration(),
    child: DecoratedBox(
      decoration: const BoxDecoration(),
      child: Text('$i'),
    ),
  );
}
''');
  }

  Future<void> test_parentNotConst_childConst() async {
    await resolveTestCode(r'''
import 'package:flutter/material.dart';

void f(Color color) {
  Container(
    decoration: BoxDecoration(color: color),
    child: Container(
      decoration: const BoxDecoration(),
      child: Text(''),
    ),
  );
}
''');
    var fixes = await getFixesForFirstError();
    expect(fixes, hasLength(1));
    assertProduces(fixes.first, r'''
import 'package:flutter/material.dart';

void f(Color color) {
  DecoratedBox(
    decoration: BoxDecoration(color: color),
    child: const DecoratedBox(
      decoration: BoxDecoration(),
      child: Text(''),
    ),
  );
}
''');
  }
}

@reflectiveTest
class ReplaceWithDecoratedBoxTest extends FixProcessorForBuiltInLintRuleTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  FixKind get kind => DartFixKind.replaceWithDecoratedBox;

  @override
  String get lintCode => LintNames.use_decorated_box;

  Future<void> test_canBeConst() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

void f() {
  Container(
    decoration: BoxDecoration(),
    child: Text(''),
  );
}
''');
    await assertHasFix('''
import 'package:flutter/material.dart';

void f() {
  const DecoratedBox(
    decoration: BoxDecoration(),
    child: Text(''),
  );
}
''');
  }

  Future<void> test_const() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

void f() {
  Container(
    decoration: const BoxDecoration(),
    child: const Text(''),
  );
}
''');
    await assertHasFix('''
import 'package:flutter/material.dart';

void f() {
  const DecoratedBox(
    decoration: BoxDecoration(),
    child: Text(''),
  );
}
''');
  }

  Future<void> test_dotShorthand() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

Container f() {
  return .new(
    decoration: BoxDecoration(),
    child: Text(''),
  );
}
''');
    await assertNoFix();
  }

  Future<void> test_dotShorthand_insideContainer() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

Widget wrap({required Container c}) => c;

Widget f() {
  return Container(
    decoration: BoxDecoration(),
    child: wrap(
      c: .new(
        decoration: BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''');
    await assertNoFix(
      filter: (error) => error.offset == testCode.indexOf('new('),
    );
  }

  Future<void> test_hierarchy() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

void f() {
  Container( // 1
    decoration: BoxDecoration(),
    child: Container( // 2
      decoration: const BoxDecoration(),
      child: Container( // 3
        decoration: BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''');

    await assertHasFix(
      '''
import 'package:flutter/material.dart';

void f() {
  DecoratedBox( // 1
    decoration: BoxDecoration(),
    child: Container( // 2
      decoration: const BoxDecoration(),
      child: Container( // 3
        decoration: BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''',
      allowFixAllFixes: true,
      filter: (error) => error.offset == testCode.indexOf('Container( // 1'),
    );

    await assertHasFix(
      '''
import 'package:flutter/material.dart';

void f() {
  Container( // 1
    decoration: BoxDecoration(),
    child: DecoratedBox( // 2
      decoration: const BoxDecoration(),
      child: Container( // 3
        decoration: BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''',
      allowFixAllFixes: true,
      filter: (error) => error.offset == testCode.indexOf('Container( // 2'),
    );

    await assertHasFix(
      '''
import 'package:flutter/material.dart';

void f() {
  Container( // 1
    decoration: BoxDecoration(),
    child: Container( // 2
      decoration: const BoxDecoration(),
      child: const DecoratedBox( // 3
        decoration: BoxDecoration(),
        child: Text(''),
      ),
    ),
  );
}
''',
      allowFixAllFixes: true,
      filter: (error) => error.offset == testCode.indexOf('Container( // 3'),
    );
  }

  Future<void> test_nonConst() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

void f() {
  Container(
    key: UniqueKey(),
    decoration: const BoxDecoration(),
    child: const Text(''),
  );
}
''');
    await assertHasFix('''
import 'package:flutter/material.dart';

void f() {
  DecoratedBox(
    key: UniqueKey(),
    decoration: const BoxDecoration(),
    child: const Text(''),
  );
}
''');
  }
}
