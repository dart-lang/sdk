// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/protocol_server.dart' show ElementKind;
import 'package:analysis_server/src/services/completion/dart/completion_location.dart';
import 'package:analysis_server/src/services/completion/dart/probability_range.dart';
import 'package:analyzer_testing/src/single_unit.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../tool/code_completion/relevance_table_generator.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(GeneratedRelevanceTablesTest);
    defineReflectiveTests(RelevanceDataCollectorTest);
  });
}

@reflectiveTest
class GeneratedRelevanceTablesTest {
  void test_fallback_doesNotMixDatasets() {
    var data = RelevanceData()
      ..recordElementKind(CompletionLocation.annotationName, .CLASS)
      ..recordKeyword(CompletionLocation.asExpressionType, .RETURN);
    var testData = RelevanceData()
      ..recordElementKind(CompletionLocation.annotationName, .FIELD)
      ..recordKeyword(CompletionLocation.annotationName, .FACTORY)
      ..recordElementKind(CompletionLocation.asExpressionType, .FIELD)
      ..recordKeyword(CompletionLocation.asExpressionType, .FACTORY);

    var tables = GeneratedRelevanceTables.compute(
      data: data,
      testData: testData,
      minimumSampleCount: 1,
    );

    var fullRange = ProbabilityRange(lower: 0.0, upper: 1.0);
    var kindRange = ProbabilityRange(lower: 0.0, upper: 0.5);
    var keywordRange = ProbabilityRange(lower: 0.5, upper: 1.0);

    expect(tables.elementKindRelevance, {
      CompletionLocation.annotationName: {ElementKind.CLASS: fullRange},
    });
    expect(tables.keywordRelevance, {
      CompletionLocation.asExpressionType: {'return': fullRange},
    });
    expect(tables.testElementKindRelevance, {
      CompletionLocation.annotationName: {ElementKind.FIELD: kindRange},
      CompletionLocation.asExpressionType: {ElementKind.FIELD: kindRange},
    });
    expect(tables.testKeywordRelevance, {
      CompletionLocation.annotationName: {'factory': keywordRange},
      CompletionLocation.asExpressionType: {'factory': keywordRange},
    });
  }

  void test_minimumSampleCount_fallbackToNonTest() {
    var data = RelevanceData();
    var testData = RelevanceData();

    // Non-test data has 10 * 2 = 20 samples, at the threshold.
    for (var i = 0; i < 10; i++) {
      data.recordElementKind(CompletionLocation.blockStatement, .CLASS);
      data.recordKeyword(CompletionLocation.blockStatement, .CLASS);
    }
    // Test data has 10 + 9 = 19 samples, just below the threshold.
    for (var i = 0; i < 10; i++) {
      testData.recordElementKind(CompletionLocation.blockStatement, .ENUM);
    }
    for (var i = 0; i < 9; i++) {
      testData.recordKeyword(CompletionLocation.blockStatement, .ENUM);
    }

    var tables = GeneratedRelevanceTables.compute(
      data: data,
      testData: testData,
      minimumSampleCount: 20,
    );

    expect(
      tables.elementKindRelevance[CompletionLocation.blockStatement]?.keys,
      [ElementKind.CLASS],
    );
    expect(tables.keywordRelevance[CompletionLocation.blockStatement]?.keys, [
      'class',
    ]);
    expect(
      tables.testElementKindRelevance[CompletionLocation.blockStatement]?.keys,
      [ElementKind.CLASS],
    );
    expect(
      tables.testKeywordRelevance[CompletionLocation.blockStatement]?.keys,
      ['class'],
    );
  }

  void test_minimumSampleCount_fallbackToTest() {
    var data = RelevanceData();
    var testData = RelevanceData();

    // Non-test data has 10 + 9 = 19 samples, just below the threshold.
    for (var i = 0; i < 10; i++) {
      data.recordElementKind(CompletionLocation.blockStatement, .CLASS);
    }
    for (var i = 0; i < 9; i++) {
      data.recordKeyword(CompletionLocation.blockStatement, .CLASS);
    }
    // Test data has 10 * 2 = 20 samples, at the threshold.
    for (var i = 0; i < 10; i++) {
      testData.recordElementKind(CompletionLocation.blockStatement, .ENUM);
      testData.recordKeyword(CompletionLocation.blockStatement, .ENUM);
    }

    var tables = GeneratedRelevanceTables.compute(
      data: data,
      testData: testData,
      minimumSampleCount: 20,
    );

    expect(
      tables.elementKindRelevance[CompletionLocation.blockStatement]?.keys,
      [ElementKind.ENUM],
    );
    expect(tables.keywordRelevance[CompletionLocation.blockStatement]?.keys, [
      'enum',
    ]);
    expect(
      tables.testElementKindRelevance[CompletionLocation.blockStatement]?.keys,
      [ElementKind.ENUM],
    );
    expect(
      tables.testKeywordRelevance[CompletionLocation.blockStatement]?.keys,
      ['enum'],
    );
  }

  void test_minimumSampleCount_noCrossDatasetMixing() {
    var data = RelevanceData();
    var testData = RelevanceData();

    // Non-test data meets the threshold with elements only (no keywords).
    for (var i = 0; i < 20; i++) {
      data.recordElementKind(CompletionLocation.blockStatement, .CLASS);
    }
    // Test data meets the threshold with both elements and keywords.
    for (var i = 0; i < 10; i++) {
      testData.recordElementKind(CompletionLocation.blockStatement, .ENUM);
      testData.recordKeyword(CompletionLocation.blockStatement, .ENUM);
    }

    var tables = GeneratedRelevanceTables.compute(
      data: data,
      testData: testData,
      minimumSampleCount: 20,
    );

    expect(
      tables.elementKindRelevance[CompletionLocation.blockStatement]?.keys,
      [ElementKind.CLASS],
    );
    expect(tables.keywordRelevance[CompletionLocation.blockStatement], isNull);
    expect(
      tables.testElementKindRelevance[CompletionLocation.blockStatement]?.keys,
      [ElementKind.ENUM],
    );
    expect(
      tables.testKeywordRelevance[CompletionLocation.blockStatement]?.keys,
      ['enum'],
    );
  }

  void test_minimumSampleCount_omitsBelowThreshold() {
    var data = RelevanceData();
    var testData = RelevanceData();

    // Both only have 5 * 2 = 10 samples, below the threshold.
    for (var i = 0; i < 5; i++) {
      data.recordElementKind(CompletionLocation.blockStatement, .CLASS);
      data.recordKeyword(CompletionLocation.blockStatement, .CLASS);
      testData.recordElementKind(CompletionLocation.blockStatement, .CLASS);
      testData.recordKeyword(CompletionLocation.blockStatement, .CLASS);
    }

    var tables = GeneratedRelevanceTables.compute(
      data: data,
      testData: testData,
      minimumSampleCount: 20,
    );

    // Nothing falls back.
    expect(
      tables.elementKindRelevance[CompletionLocation.blockStatement],
      isNull,
    );
    expect(tables.keywordRelevance[CompletionLocation.blockStatement], isNull);
    expect(
      tables.testElementKindRelevance[CompletionLocation.blockStatement],
      isNull,
    );
    expect(
      tables.testKeywordRelevance[CompletionLocation.blockStatement],
      isNull,
    );
  }

  void test_precomputedFallback() {
    var data = RelevanceData()
      ..recordElementKind(CompletionLocation.annotationName, .CLASS)
      ..recordKeyword(CompletionLocation.annotationName, .CASE)
      ..recordElementKind(
        CompletionLocation.asExpressionType,
        .TOP_LEVEL_VARIABLE,
      )
      ..recordKeyword(CompletionLocation.asExpressionType, .THROW);
    var testData = RelevanceData()
      ..recordElementKind(CompletionLocation.annotationName, .FIELD)
      ..recordKeyword(CompletionLocation.annotationName, .FACTORY)
      ..recordElementKind(CompletionLocation.blockStatement, .METHOD)
      ..recordKeyword(CompletionLocation.blockStatement, .MIXIN);

    var tables = GeneratedRelevanceTables.compute(
      data: data,
      testData: testData,
      minimumSampleCount: 1,
    );

    var kindRange = ProbabilityRange(lower: 0.0, upper: 0.5);
    var keywordRange = ProbabilityRange(lower: 0.5, upper: 1.0);

    expect(tables.elementKindRelevance, {
      // For the shared key, `CLASS` was in the non-test data.
      CompletionLocation.annotationName: {ElementKind.CLASS: kindRange},
      CompletionLocation.asExpressionType: {
        ElementKind.TOP_LEVEL_VARIABLE: kindRange,
      },
      CompletionLocation.blockStatement: {ElementKind.METHOD: kindRange},
    });
    expect(tables.keywordRelevance, {
      // For the shared key, `case` was in the non-test data.
      CompletionLocation.annotationName: {'case': keywordRange},
      CompletionLocation.asExpressionType: {'throw': keywordRange},
      CompletionLocation.blockStatement: {'mixin': keywordRange},
    });
    expect(tables.testElementKindRelevance, {
      // For the shared key, `FIELD` was in the test data.
      CompletionLocation.annotationName: {ElementKind.FIELD: kindRange},
      CompletionLocation.asExpressionType: {
        ElementKind.TOP_LEVEL_VARIABLE: kindRange,
      },
      CompletionLocation.blockStatement: {ElementKind.METHOD: kindRange},
    });
    expect(tables.testKeywordRelevance, {
      // For the shared key, `factory` was in the test data.
      CompletionLocation.annotationName: {'factory': keywordRange},
      CompletionLocation.asExpressionType: {'throw': keywordRange},
      CompletionLocation.blockStatement: {'mixin': keywordRange},
    });
  }

  void test_roundTrip_keywordSequence() {
    var data = RelevanceData()
      ..recordKeywordSequence(CompletionLocation.compilationUnitDirective, [
        .PART,
        .OF,
      ]);

    var map = data.toMap();
    expect(map, {
      'compilationUnitDirective': {'kpart of': '1'},
    });

    var roundTripped = RelevanceData.fromMap(map);
    var tables = GeneratedRelevanceTables.compute(
      data: roundTripped,
      testData: RelevanceData(),
      minimumSampleCount: 1,
    );

    expect(
      tables.keywordRelevance[CompletionLocation.compilationUnitDirective],
      {'part of': ProbabilityRange(lower: 0.0, upper: 1.0)},
    );
    expect(
      () => RelevanceData.fromMap({
        'compilationUnitDirective': {'kpart invalid': '1'},
      }),
      throwsStateError,
    );
  }
}

@reflectiveTest
class RelevanceDataCollectorTest extends SingleUnitTest {
  /// `CompilationUnit_start` should record the first directive plus the first
  /// top-level declaration, `CompilationUnit_directive` should record
  /// subsequent directives plus the first top-level declaration, and
  /// `CompilationUnit_declaration` should record all top-level declarations.
  Future<void> test_compilationUnit() async {
    newFile('$testPackageLibPath/part.dart', "part of 'test.dart';");
    var tables = await _computeTables('''
import 'dart:async';
part 'part.dart';

class A {}
enum B { a }
''');
    var startKeywords =
        tables.keywordRelevance[CompletionLocation.compilationUnitStart];
    var directiveKeywords =
        tables.keywordRelevance[CompletionLocation.compilationUnitDirective];
    var declarationKeywords =
        tables.keywordRelevance[CompletionLocation.compilationUnitDeclaration];

    expect(startKeywords?.keys, unorderedEquals(['import', 'class']));
    expect(directiveKeywords?.keys, unorderedEquals(['part', 'class']));
    expect(declarationKeywords?.keys, unorderedEquals(['class', 'enum']));
  }

  Future<void> test_compilationUnitDirective_part() async {
    newFile('$testPackageLibPath/part.dart', "part of 'test.dart';");
    var tables = await _computeTables('''
import 'dart:async';
part 'part.dart';

class A {}
''');
    var startKeywords =
        tables.keywordRelevance[CompletionLocation.compilationUnitStart];
    var directiveKeywords =
        tables.keywordRelevance[CompletionLocation.compilationUnitDirective];

    expect(startKeywords?.keys, unorderedEquals(['import', 'class']));
    expect(directiveKeywords?.keys, unorderedEquals(['part', 'class']));
  }

  Future<void> test_compilationUnitStart_partOf() async {
    newFile('$testPackageLibPath/lib.dart', "part 'test.dart';");
    var tables = await _computeTables('''
part of 'lib.dart';

class A {}
''');
    var startKeywords =
        tables.keywordRelevance[CompletionLocation.compilationUnitStart];
    var directiveKeywords =
        tables.keywordRelevance[CompletionLocation.compilationUnitDirective];

    expect(startKeywords?.keys, unorderedEquals(['part of', 'class']));
    expect(directiveKeywords?.keys, unorderedEquals(['class']));
  }

  /// `const A()` in a pattern is parsed as a `ConstantPattern` whose
  /// `constKeyword` belongs to the pattern, so the pattern location records
  /// only `const` while `ConstantPattern_expression` records `CONSTRUCTOR`.
  Future<void> test_constantPattern_constConstructor() async {
    var tables = await _computeTables('''
class A {
  const A();
}

void f(Object x) {
  if (x case const A()) {}
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.caseClausePattern], isNull);
    expect(keywords[CompletionLocation.caseClausePattern]?.keys, ['const']);
    expect(elements[CompletionLocation.constantPatternExpression]?.keys, [
      ElementKind.CONSTRUCTOR,
    ]);
    expect(keywords[CompletionLocation.constantPatternExpression], isNull);
  }

  /// `dynamic` in type positions should be recorded as the keyword `dynamic`,
  /// not as `ElementKind.UNKNOWN` because completion suggests it as a keyword.
  Future<void> test_dynamic_typePositions() async {
    var tables = await _computeTables('''
dynamic v;
dynamic f(dynamic p, Object? o) {
  var x = o as dynamic;
  // ignore: unnecessary_type_check
  if (o is dynamic) {}
  List<dynamic> y = [];
  return [x, y];
}
extension E on dynamic {}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    for (var location in [
      CompletionLocation.variableDeclarationListType,
      CompletionLocation.functionDeclarationReturnType,
      CompletionLocation.formalParameterListParameter,
      CompletionLocation.simpleFormalParameterType,
      CompletionLocation.asExpressionType,
      CompletionLocation.isExpressionType,
      CompletionLocation.typeArgumentListArgument,
      CompletionLocation.extensionOnClauseExtendedType,
    ]) {
      expect(
        keywords[location]?.keys,
        contains('dynamic'),
        reason: location.name,
      );
      expect(
        elements[location]?.keys,
        isNot(contains(ElementKind.UNKNOWN)),
        reason: location.name,
      );
    }
  }

  /// Untyped parameters named `dynamic` should not record `dynamic` as a
  /// keyword or type.
  Future<void> test_dynamic_untypedParameter() async {
    var tables = await _computeTables('''
void h(dynamic) {}
void i({required dynamic}) {}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(keywords[CompletionLocation.formalParameterListParameter]?.keys, [
      'required',
    ]);
    expect(elements[CompletionLocation.formalParameterListParameter], isNull);
    expect(keywords[CompletionLocation.simpleFormalParameterType], isNull);
  }

  /// Identifiers whose names are keywords should only be recorded as their
  /// element kind, not keywords.
  Future<void> test_identifier_keywordAsName() async {
    var tables = await _computeTables('''
int await = 0;

void f() {
  await;
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    // Variable elements in both locations.
    expect(elements[CompletionLocation.blockStatement]?.keys, [
      ElementKind.TOP_LEVEL_VARIABLE,
    ]);
    expect(elements[CompletionLocation.expressionStatementExpression]?.keys, [
      ElementKind.TOP_LEVEL_VARIABLE,
    ]);

    // No keywords.
    expect(keywords[CompletionLocation.blockStatement], isNull);
    expect(keywords[CompletionLocation.expressionStatementExpression], isNull);
  }

  /// An `else` keyword in an `IfElement` is recorded under
  /// `IfElement_afterThen`.
  Future<void> test_ifElement_afterThen() async {
    var tables = await _computeTables('''
int foo() => 0;
int bar() => 1;

Object f(bool b) {
  var list = [if (b) 1 else 2, if (b) 3, foo()];
  var set = {if (b) 1 else 2, bar()};
  return (list, set);
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.ifElementAfterThen], isNull);
    expect(keywords[CompletionLocation.ifElementAfterThen]?.keys, ['else']);

    expect(elements[CompletionLocation.listLiteralElement]?.keys, [
      ElementKind.FUNCTION,
    ]);
    expect(keywords[CompletionLocation.listLiteralElement]?.keys, ['if']);

    expect(elements[CompletionLocation.setOrMapLiteralElement]?.keys, [
      ElementKind.FUNCTION,
    ]);
    expect(keywords[CompletionLocation.setOrMapLiteralElement]?.keys, ['if']);
  }

  /// Statements immediately following an `else if` without a trailing `else`
  /// should be recorded under `IfStatement_afterThen`, while statements
  /// following an `else if` with a trailing `else` remain in `Block_statement`.
  Future<void> test_ifStatement_afterElseIf() async {
    var tables = await _computeTables('''
void foo() {}

void f(bool a, bool b) {
  if (a) {} else if (b) {} else {}
  if (a) {} else if (b) {}
  foo();
  return;
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.ifStatementAfterThen]?.keys, [
      ElementKind.FUNCTION,
    ]);
    expect(keywords[CompletionLocation.ifStatementAfterThen]?.keys, ['else']);

    expect(elements[CompletionLocation.blockStatement], isNull);
    expect(
      keywords[CompletionLocation.blockStatement]?.keys,
      unorderedEquals(['if', 'return']),
    );
  }

  /// An `else` keyword and any statement immediately following an `if`
  /// statement without an `else` clause should both be recorded under
  /// `IfStatement_afterThen` (without duplicating into `Block_statement`),
  /// while statements following an `if` with an `else` remain in
  /// `Block_statement`.
  Future<void> test_ifStatement_afterThen() async {
    var tables = await _computeTables('''
void foo() {}

void f(bool b) {
  if (b) {} else {}
  if (b) {}
  foo();
  return;
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.ifStatementAfterThen]?.keys, [
      ElementKind.FUNCTION,
    ]);
    expect(keywords[CompletionLocation.ifStatementAfterThen]?.keys, ['else']);

    expect(elements[CompletionLocation.blockStatement], isNull);
    expect(
      keywords[CompletionLocation.blockStatement]?.keys,
      unorderedEquals(['if', 'return']),
    );
  }

  /// Unqualified `const` constructor calls should record both
  /// `ElementKind.CONSTRUCTOR` and the `const` keyword in outer expression
  /// locations (such as variable initializers and default parameter values), as
  /// well as `CONSTRUCTOR` in the fallback `Expression` table.
  Future<void> test_instanceCreationExpression_const() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  const A();
  const A.named();
}
''');
    var tables = await _computeTables('''
import 'a.dart';

void f({A a = const A()}) {
  var v1 = const A();
  var v2 = const A.named();
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.variableDeclarationInitializer]?.keys, [
      ElementKind.CONSTRUCTOR,
    ]);
    expect(keywords[CompletionLocation.variableDeclarationInitializer]?.keys, [
      'const',
    ]);
    expect(
      elements[CompletionLocation.defaultFormalParameterDefaultValue]?.keys,
      [ElementKind.CONSTRUCTOR],
    );
    expect(
      keywords[CompletionLocation.defaultFormalParameterDefaultValue]?.keys,
      ['const'],
    );
    expect(elements[CompletionLocation.expression]?.keys, [
      ElementKind.CONSTRUCTOR,
    ]);
  }

  /// Prefixed `const` constructor calls should record both `ElementKind.PREFIX`
  /// and the `const` keyword in outer expression locations.
  Future<void> test_instanceCreationExpression_const_prefixed() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  const A();
}
''');
    var tables = await _computeTables('''
import 'a.dart' as p;

void f() {
  var v = const p.A();
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.variableDeclarationInitializer]?.keys, [
      ElementKind.PREFIX,
    ]);
    expect(keywords[CompletionLocation.variableDeclarationInitializer]?.keys, [
      'const',
    ]);
    expect(elements[CompletionLocation.expression]?.keys, [ElementKind.PREFIX]);
  }

  /// Property accesses on `const` constructor calls (such as `const A().f`)
  /// should record both `ElementKind.CONSTRUCTOR` and the `const` keyword in
  /// outer expression locations.
  Future<void> test_instanceCreationExpression_const_propertyAccess() async {
    var tables = await _computeTables('''
class A {
  final int f = 0;
  const A();
}

void f() {
  var v = const A().f;
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.variableDeclarationInitializer]?.keys, [
      ElementKind.CONSTRUCTOR,
    ]);
    expect(keywords[CompletionLocation.variableDeclarationInitializer]?.keys, [
      'const',
    ]);
    expect(
      elements[CompletionLocation.expression]?.keys,
      contains(ElementKind.CONSTRUCTOR),
    );
  }

  /// Prefixed constructor calls in `InstanceCreationExpression` should record
  /// `ElementKind.PREFIX` for both `InstanceCreationExpression_constructorName`
  /// and outer expressions, plus `const` when prefixed with `const`.
  Future<void>
  test_instanceCreationExpression_constructorName_prefixed() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  const A();
}
''');
    var tables = await _computeTables('''
import 'a.dart' as p;

Object f() {
  var v1 = p.A();
  var v2 = new p.A();
  var v3 = const p.A();
  return (v1, v2, v3);
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(
      elements[CompletionLocation.instanceCreationExpressionConstructorName]
          ?.keys,
      [ElementKind.PREFIX],
    );
    expect(
      keywords[CompletionLocation.instanceCreationExpressionConstructorName],
      isNull,
    );
    // All 3 initializers (`p.A()`, `new p.A()`, `const p.A()`) record
    // `PREFIX`, and `const p.A()` also records `const`, giving 4 total
    // observations (1/4 = 0.25 for `const`, 3/4 = 0.75 for `PREFIX`).
    expect(elements[CompletionLocation.variableDeclarationInitializer], {
      ElementKind.PREFIX: ProbabilityRange(lower: 0.25, upper: 1.0),
    });
    expect(keywords[CompletionLocation.variableDeclarationInitializer], {
      'const': ProbabilityRange(lower: 0.0, upper: 0.25),
    });
  }

  /// Unqualified constructor calls (including `new` and `const`) should record
  /// `ElementKind.CONSTRUCTOR` for `InstanceCreationExpression_constructorName`
  /// and outer expressions (plus `const` when prefixed with `const`).
  Future<void>
  test_instanceCreationExpression_constructorName_unqualified() async {
    var tables = await _computeTables('''
class A {
  const A();
  const A.named();
}

Object f() {
  var v1 = A();
  var v2 = A.named();
  var v3 = new A();
  var v4 = const A.named();
  return (v1, v2, v3, v4);
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(
      elements[CompletionLocation.instanceCreationExpressionConstructorName]
          ?.keys,
      [ElementKind.CONSTRUCTOR],
    );
    expect(
      keywords[CompletionLocation.instanceCreationExpressionConstructorName],
      isNull,
    );
    // All 4 initializers (`A()`, `A.named()`, `new A()`, `const A.named()`)
    // record `CONSTRUCTOR`, and `const A.named()` also records `const`, giving
    // 5 total observations (1/5 = 0.2 for `const`, 4/5 = 0.8 for `CONSTRUCTOR`).
    expect(elements[CompletionLocation.variableDeclarationInitializer], {
      ElementKind.CONSTRUCTOR: ProbabilityRange(lower: 0.2, upper: 1.0),
    });
    expect(keywords[CompletionLocation.variableDeclarationInitializer], {
      'const': ProbabilityRange(lower: 0.0, upper: 0.2),
    });
  }

  /// Unqualified `new` constructor calls should record `ElementKind.CONSTRUCTOR`
  /// in outer expression locations without recording the `new` keyword.
  Future<void> test_instanceCreationExpression_new() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  A();
  A.named();
}
''');
    var tables = await _computeTables('''
import 'a.dart';

void f() {
  var v1 = new A();
  var v2 = new A.named();
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.variableDeclarationInitializer]?.keys, [
      ElementKind.CONSTRUCTOR,
    ]);
    expect(keywords[CompletionLocation.variableDeclarationInitializer], isNull);
    expect(elements[CompletionLocation.expression]?.keys, [
      ElementKind.CONSTRUCTOR,
    ]);
  }

  /// Prefixed `new` constructor calls should record `ElementKind.PREFIX` in
  /// outer expression locations without recording the `new` keyword.
  Future<void> test_instanceCreationExpression_new_prefixed() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  A();
}
''');
    var tables = await _computeTables('''
import 'a.dart' as p;

void f() {
  var v = new p.A();
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.variableDeclarationInitializer]?.keys, [
      ElementKind.PREFIX,
    ]);
    expect(keywords[CompletionLocation.variableDeclarationInitializer], isNull);
    expect(elements[CompletionLocation.expression]?.keys, [ElementKind.PREFIX]);
  }

  /// `Never` in type positions should not be recorded as `ElementKind.UNKNOWN`
  /// (it is suggested as a `NameSuggestion`), but a `typedef` to `Never` should
  /// still be recorded as `TYPE_ALIAS`.
  Future<void> test_never_notRecordedAsUnknown() async {
    var tables = await _computeTables('''
typedef MyNever = Never;

Never f(Never p, MyNever m) {
  Never v = throw 0;
  List<Never> l = [];
  return throw 0;
}

extension E on Never {}
''');
    var elements = tables.elementKindRelevance;

    for (var location in [
      CompletionLocation.functionDeclarationReturnType,
      CompletionLocation.formalParameterListParameter,
      CompletionLocation.simpleFormalParameterType,
      CompletionLocation.variableDeclarationListType,
      CompletionLocation.typeArgumentListArgument,
      CompletionLocation.extensionOnClauseExtendedType,
    ]) {
      expect(
        elements[location]?.keys,
        isNot(contains(ElementKind.UNKNOWN)),
        reason: location.name,
      );
    }

    expect(
      elements[CompletionLocation.formalParameterListParameter]?.keys,
      contains(ElementKind.TYPE_ALIAS),
    );
    expect(
      elements[CompletionLocation.simpleFormalParameterType]?.keys,
      contains(ElementKind.TYPE_ALIAS),
    );
  }

  /// Untyped parameters whose names are keywords should not be recorded as
  /// keywords.
  Future<void> test_parameter_keywordAsName() async {
    var tables = await _computeTables('''
void f(required) {
  required;
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.formalParameterListParameter], isNull);
    expect(keywords[CompletionLocation.formalParameterListParameter], isNull);
    expect(elements[CompletionLocation.simpleFormalParameterType], isNull);
    expect(keywords[CompletionLocation.simpleFormalParameterType], isNull);

    expect(elements[CompletionLocation.blockStatement]?.keys, [
      ElementKind.PARAMETER,
    ]);
    expect(elements[CompletionLocation.expressionStatementExpression]?.keys, [
      ElementKind.PARAMETER,
    ]);
  }

  /// If the getter is named explicitly, record the keyword.
  Future<void> test_patternFieldPattern_explicit() async {
    var tables = await _computeTables('''
class A {
  final int f = 0;
}
void f(A a) {
  if (a case A(f: final y)) {}
}
''');
    expect(
      tables.elementKindRelevance[CompletionLocation.patternFieldPattern],
      isNull,
    );
    expect(
      tables.keywordRelevance[CompletionLocation.patternFieldPattern]?.keys,
      ['final'],
    );
  }

  /// If using shorthand, record the elements.
  Future<void> test_patternFieldPattern_shorthand() async {
    var tables = await _computeTables('''
class A {
  int m() => 0;
}
void f(A a, ({int x}) r) {
  if (a case A(: final m)) {}
  if (r case (: final x)) {}
}
''');
    expect(
      tables.elementKindRelevance[CompletionLocation.patternFieldPattern]?.keys,
      unorderedEquals([ElementKind.METHOD, ElementKind.FIELD]),
    );
    expect(
      tables.keywordRelevance[CompletionLocation.patternFieldPattern],
      isNull,
    );
  }

  /// Shorthand fields on `dynamic` have no resolved `element` and are not on a
  /// record pattern, so they should not be recorded as `ElementKind.FIELD`.
  Future<void> test_patternFieldPattern_shorthand_dynamic() async {
    var tables = await _computeTables('''
void f(dynamic d) {
  if (d case dynamic(: final z)) {}
}
''');
    expect(
      tables.elementKindRelevance[CompletionLocation.patternFieldPattern],
      isNull,
    );
    expect(
      tables.keywordRelevance[CompletionLocation.patternFieldPattern],
      isNull,
    );
  }

  Future<void>
  test_switchExpressionCaseExpression_castPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p, Object o) => switch (o) { _ as int => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_castPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(Object o) => switch (o) { var x as int => x };
''', withPatternVariables: true);
  }

  Future<void> test_switchExpressionCaseExpression_constantPattern() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p) => switch (p) { 0 => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_declaredVariablePattern() async {
    await _assertSwitchExpressionCaseLocation('''
int f(Object o) => switch (o) { var x => x.hashCode };
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_listPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p, List<int> list) => switch (list) { [0, ...] => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_listPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(List<int> list) => switch (list) {
  [0, var x] => x,
  [...var rest] => rest.length,
};
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_logicalAndPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p) => switch (p) { > 0 && < 10 => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_logicalAndPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(Object o) => switch (o) {
  int _ && var x => x,
  var x && String _ => x.hashCode,
  var other => other.hashCode,
};
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_logicalOrPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p) => switch (p) { 0 || -1 => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_logicalOrPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f((int, int) r) => switch (r) {
  (var x, 0) || (0, var x) => x,
  (var x, _) => x,
};
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_mapPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p, Map<String, int> map) => switch (map) { {'a': _} => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_mapPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(Map<String, int> map) => switch (map) {
  {'a': var x} => x,
  var other => other.length,
};
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_nullAssertPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p, int? n) => switch (n) { _! => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_nullAssertPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int? n) => switch (n) { var x! => x };
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_nullCheckPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p, int? n) => switch (n) { _? => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_nullCheckPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int? n) => switch (n) { var x? => x, var other => other ?? 0 };
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_objectPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
class A {
  final int f = 0;
}
int f(int p, A a) => switch (a) { A(f: 0) => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_objectPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
class A {
  final int f = 0;
  final int g = 0;
}
int f(A a) => switch (a) { A(f: 0, g: var x) => x, A(:var f) => f };
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_parenthesizedPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p, Object o) => switch (o) { (_) => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_parenthesizedPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(Object o) => switch (o) { (var x) => x.hashCode };
''', withPatternVariables: true);
  }

  Future<void>
  test_switchExpressionCaseExpression_recordPattern_withoutPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p, (int, int) r) => switch (r) { (0, _) => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void>
  test_switchExpressionCaseExpression_recordPattern_withPatternVariables() async {
    await _assertSwitchExpressionCaseLocation('''
int f((int, int) r) => switch (r) { (0, var x) => x, (var x, _) => x };
''', withPatternVariables: true);
  }

  Future<void> test_switchExpressionCaseExpression_relationalPattern() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p) => switch (p) { > 0 => p, _ => p };
''', withPatternVariables: false);
  }

  Future<void> test_switchExpressionCaseExpression_wildcardPattern() async {
    await _assertSwitchExpressionCaseLocation('''
int f(int p, Object o) => switch (o) { int _ => p, _ => p };
''', withPatternVariables: false);
  }

  /// Statements immediately following a `try` with at least one `catch`/`on`
  /// clause and no `finally` clause should be recorded under
  /// `TryStatement_catch` (without duplicating into `Block_statement`), while
  /// statements following a `try` with a `finally` remain in `Block_statement`.
  Future<void> test_tryStatement_afterCatch() async {
    var tables = await _computeTables('''
void foo() {}

void f() {
  try {} catch (e) {}
  foo();
  try {} on int {} catch (e) {} finally {}
  return;
}
''');
    var elements = tables.elementKindRelevance;
    var keywords = tables.keywordRelevance;

    expect(elements[CompletionLocation.tryStatementTry], isNull);
    expect(
      keywords[CompletionLocation.tryStatementTry]?.keys,
      unorderedEquals(['catch', 'on']),
    );

    expect(elements[CompletionLocation.tryStatementCatch]?.keys, [
      ElementKind.FUNCTION,
    ]);
    expect(
      keywords[CompletionLocation.tryStatementCatch]?.keys,
      unorderedEquals(['catch', 'finally']),
    );

    expect(elements[CompletionLocation.blockStatement], isNull);
    expect(
      keywords[CompletionLocation.blockStatement]?.keys,
      unorderedEquals(['try', 'return']),
    );
  }

  Future<void> _assertSwitchExpressionCaseLocation(
    String content, {
    required bool withPatternVariables,
  }) async {
    var tables = await _computeTables(content);
    var expectedLocation = withPatternVariables
        ? CompletionLocation.switchExpressionCaseExpressionWithPatternVariables
        : CompletionLocation.switchExpressionCaseExpression;
    var otherLocation = withPatternVariables
        ? CompletionLocation.switchExpressionCaseExpression
        : CompletionLocation.switchExpressionCaseExpressionWithPatternVariables;
    var expectedKey = withPatternVariables
        ? ElementKind.LOCAL_VARIABLE
        : ElementKind.PARAMETER;

    expect(tables.elementKindRelevance[expectedLocation]?.keys, [expectedKey]);
    expect(tables.keywordRelevance[expectedLocation], isNull);
    expect(tables.elementKindRelevance[otherLocation], isNull);
    expect(tables.keywordRelevance[otherLocation], isNull);
  }

  Future<GeneratedRelevanceTables> _computeTables(String content) async {
    await resolveTestCode(content);
    var data = RelevanceData();
    var collector = RelevanceDataCollector(data)
      ..initializeFrom(testAnalysisResult);
    testUnit.accept(collector);
    return GeneratedRelevanceTables.compute(
      data: data,
      testData: RelevanceData(),
      minimumSampleCount: 1,
    );
  }
}
