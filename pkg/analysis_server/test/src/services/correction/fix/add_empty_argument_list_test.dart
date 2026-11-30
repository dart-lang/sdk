// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AddEmptyArgumentListTest);
    defineReflectiveTests(AddEmptyArgumentListMultiTest);
    defineReflectiveTests(AddEmptyArgumentListRemoveOldFunctionSyntaxTest);
  });
}

@reflectiveTest
class AddEmptyArgumentListMultiTest
    extends FixProcessorForBuiltInDiagnosticTest {
  @override
  FixKind get kind => DartFixKind.addEmptyArgumentListMulti;

  Future<void> test_singleFile() async {
    await resolveTestCode('''
class A {
  const A();
}
@A
@A
main() {}
''');
    await assertHasFixAllFix(diag.noAnnotationConstructorArguments, '''
class A {
  const A();
}
@A()
@A()
main() {}
''');
  }
}

@reflectiveTest
class AddEmptyArgumentListRemoveOldFunctionSyntaxTest
    extends FixProcessorForBuiltInDiagnosticTest {
  @override
  List<Feature> get experimentalFeatures => [
    ...super.experimentalFeatures,
    Feature.remove_old_function_syntax,
  ];

  @override
  FixKind get kind => DartFixKind.addEmptyArgumentList;

  Future<void> test_annotationConstructorMissingArgs() async {
    await resolveTestCode('''
class A {
  const A();
}
@A
main() {}
''');
    await assertHasFix('''
class A {
  const A();
}
@A()
main() {}
''');
  }

  Future<void> test_missingTypedefParameters() async {
    await resolveTestCode('''
typedef F<E>;
''');
    await assertNoFix();
  }
}

@reflectiveTest
class AddEmptyArgumentListTest extends FixProcessorForBuiltInDiagnosticTest {
  @override
  FixKind get kind => DartFixKind.addEmptyArgumentList;

  Future<void> test_annotationConstructorMissingArgs() async {
    await resolveTestCode('''
class A {
  const A();
}
@A
main() {}
''');
    await assertHasFix('''
class A {
  const A();
}
@A()
main() {}
''');
  }

  Future<void> test_missingTypedefParameters() async {
    await resolveTestCode('''
// @dart = 3.14
typedef F<E>;
''');
    await assertHasFix('''
// @dart = 3.14
typedef F<E>();
''');
  }
}
