// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ReplaceContainerWithColoredBoxTest);
    defineReflectiveTests(ReplaceContainerWithColoredBoxMultiTest);
  });
}

@reflectiveTest
class ReplaceContainerWithColoredBoxMultiTest extends BulkFixProcessorTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  String get lintCode => LintNames.use_colored_box;

  @override
  void setUp() {
    super.setUp();
    createAnalysisOptionsFile(lints: [LintNames.use_colored_box]);
  }

  Future<void> test_singleFile() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

Widget buildRow() {
  return Container(
    color: Colors.red,
    child: Container(
      color: Colors.red,
      child: Row(),
    ),
  );
}
''');
    await assertHasFix('''
import 'package:flutter/material.dart';

Widget buildRow() {
  return ColoredBox(
    color: Colors.red,
    child: ColoredBox(
      color: Colors.red,
      child: Row(),
    ),
  );
}
''');
  }
}

@reflectiveTest
class ReplaceContainerWithColoredBoxTest
    extends FixProcessorForBuiltInLintRuleTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  FixKind get kind => DartFixKind.replaceContainerWithColoredBox;

  @override
  String get lintCode => LintNames.use_colored_box;

  @override
  void setUp() {
    super.setUp();
    createAnalysisOptionsFile(lints: [LintNames.use_colored_box]);
  }

  Future<void> test_dotShorthand() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

Container buildRow() {
  return .new(
    color: Colors.red,
    child: Row(),
  );
}
''');
    await assertNoFix();
  }

  Future<void> test_simple() async {
    await resolveTestCode('''
import 'package:flutter/material.dart';

Widget buildRow() {
  return Container(
    color: Colors.red,
    child: Row(),
  );
}
''');
    await assertHasFix('''
import 'package:flutter/material.dart';

Widget buildRow() {
  return ColoredBox(
    color: Colors.red,
    child: Row(),
  );
}
''');
  }
}
