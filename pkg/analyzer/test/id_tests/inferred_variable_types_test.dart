// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:_fe_analyzer_shared/src/testing/id.dart' show ActualDataMap, Id;
import 'package:_fe_analyzer_shared/src/testing/id_testing.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/analysis/testing_data.dart';
import 'package:analyzer/src/util/ast_data_extractor.dart';

import '../util/id_testing_helper.dart';

main(List<String> args) {
  Directory dataDir = Directory.fromUri(
    Platform.script.resolve(
      '../../../_fe_analyzer_shared/test/inference/'
      'inferred_variable_types/data',
    ),
  );
  return runTests<DartType>(
    dataDir,
    args: args,
    createUriForFileName: createUriForFileName,
    onFailure: onFailure,
    runTest: runTestFor(const _InferredVariableTypesDataComputer(), [
      analyzerDefaultConfig,
    ]),
  );
}

class _InferredVariableTypesDataComputer extends DataComputer<DartType> {
  const new();

  @override
  DataInterpreter<DartType> get dataValidator =>
      const _InferredVariableTypesDataInterpreter();

  @override
  bool get supportsErrors => true;

  @override
  void computeUnitData(
    TestingData testingData,
    CompilationUnit unit,
    ActualDataMap<DartType> actualMap,
  ) {
    var unitUri = unit.declaredFragment!.source.uri;
    _InferredVariableTypesDataExtractor(unitUri, actualMap).run(unit);
  }
}

class _InferredVariableTypesDataExtractor extends AstDataExtractor<DartType> {
  new(super.uri, super.actualMap);

  @override
  DartType? computeNodeValue(Id id, AstNode node) {
    if (node is Field2) {
      var element = node.declaredFragment!.element;
      if (element.hasImplicitType) {
        return element.type;
      }
    } else if (node is TopLevelVariable2) {
      var element = node.declaredFragment!.element;
      if (element.hasImplicitType) {
        return element.type;
      }
    } else if (node is LocalVariable) {
      var element = node.declaredFragment!.element;
      if (element.hasImplicitType) {
        return element.type;
      }
    } else if (node is FormalParameter) {
      var element = node.declaredFragment!.element;
      if (element.hasImplicitType) {
        return element.type;
      }
    } else if (node is LocalFunctionDeclaration) {
      var element = node.declaredFragment!.element;
      if (element.hasImplicitReturnType) {
        return element.returnType2;
      }
    } else if (node is FunctionExpression) {
      var element = node.declaredFragment!.element;
      if (element.hasImplicitReturnType) {
        return element.returnType2;
      }
    }
    return null;
  }
}

class _InferredVariableTypesDataInterpreter
    implements DataInterpreter<DartType> {
  const new();

  @override
  String getText(DartType actualData, [String? indentation]) {
    return actualData.getDisplayString();
  }

  @override
  String? isAsExpected(DartType actualData, String? expectedData) {
    var actualDataText = getText(actualData);
    if (actualDataText == expectedData) {
      return null;
    } else {
      return 'Expected $expectedData, got $actualDataText';
    }
  }

  @override
  bool isEmpty(DartType? actualData) => actualData == null;
}
