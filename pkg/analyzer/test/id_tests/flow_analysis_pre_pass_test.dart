// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass.dart';
import 'package:_fe_analyzer_shared/src/testing/id.dart' show ActualDataMap, Id;
import 'package:_fe_analyzer_shared/src/testing/id_testing.dart';
import 'package:_fe_analyzer_shared/src/type_inference/promotion_key_store.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/src/dart/analysis/testing_data.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/resolver/flow_analysis_visitor.dart';
import 'package:analyzer/src/util/ast_data_extractor.dart';

import '../util/id_testing_helper.dart';

main(List<String> args) {
  Directory dataDir = Directory.fromUri(
    Platform.script.resolve(
      '../../../_fe_analyzer_shared/test/flow_analysis/flow_analysis_pre_pass/'
      'data',
    ),
  );
  return runTests<_Data>(
    dataDir,
    args: args,
    createUriForFileName: createUriForFileName,
    onFailure: onFailure,
    runTest: runTestFor(const _FlowAnalysisPrePassDataComputer(), [
      analyzerDefaultConfig,
    ]),
  );
}

class _Data {
  final Set<String> declared;

  final Set<String> read;

  final Set<String> readCaptured;

  final Set<String> assigned;

  final Set<String> captured;

  /// For closures, local functions, and late variable initializers, the
  /// variables that might be written after the node is created; otherwise
  /// `null`.
  final Set<String>? writtenAfter;

  new(
    this.declared,
    this.read,
    this.readCaptured,
    this.assigned,
    this.captured, {
    this.writtenAfter,
  });
}

class _FlowAnalysisPrePassDataComputer extends DataComputer<_Data> {
  const new();

  @override
  DataInterpreter<_Data> get dataValidator =>
      const _FlowAnalysisPrePassDataInterpreter();

  @override
  void computeUnitData(
    TestingData testingData,
    CompilationUnit unit,
    ActualDataMap<_Data> actualMap,
  ) {
    var unitElement = unit.declaredFragment!.element;
    var uri = unitElement.firstFragment.source.uri;
    var flowResult = testingData.uriToFlowAnalysisData[uri]!;
    _FlowAnalysisPrePassDataExtractor(uri, actualMap, flowResult).run(unit);
  }
}

class _FlowAnalysisPrePassDataExtractor extends AstDataExtractor<_Data> {
  final FlowAnalysisDataForTesting _flowResult;

  AstNode? _currentDeclaration;

  FlowAnalysisPrePassForTesting<AstNode, PromotableElementImpl>?
  _currentFlowAnalysisPrePass;

  new(super.uri, super.actualMap, this._flowResult);

  @override
  _Data? computeNodeValue(Id id, AstNode node) {
    var currentFlowAnalysisPrePass = _currentFlowAnalysisPrePass;
    if (currentFlowAnalysisPrePass == null) return null;
    if (node == _currentDeclaration) {
      return _Data(
        _convertVars(currentFlowAnalysisPrePass.declaredAtTopLevel),
        _convertVars(currentFlowAnalysisPrePass.readAnywhere),
        _convertVars(currentFlowAnalysisPrePass.readCapturedAnywhere),
        _convertVars(currentFlowAnalysisPrePass.writtenAnywhere),
        _convertVars(currentFlowAnalysisPrePass.capturedAnywhere),
      );
    }
    if (!currentFlowAnalysisPrePass.isTracked(node)) return null;
    var writtenAfter = currentFlowAnalysisPrePass.writtenAfterNode(node);
    return _Data(
      _convertVars(currentFlowAnalysisPrePass.declaredInNode(node)),
      _convertVars(currentFlowAnalysisPrePass.readInNode(node)),
      _convertVars(currentFlowAnalysisPrePass.readCapturedInNode(node)),
      _convertVars(currentFlowAnalysisPrePass.writtenInNode(node)),
      _convertVars(currentFlowAnalysisPrePass.capturedInNode(node)),
      writtenAfter: writtenAfter == null ? null : _convertVars(writtenAfter),
    );
  }

  @override
  void visitField2(Field2 node) {
    _handlePossibleTopLevelDeclaration(node, () => super.visitField2(node));
  }

  @override
  visitInBodyConstructorDeclaration(InBodyConstructorDeclaration node) {
    _handlePossibleTopLevelDeclaration(
      node,
      () => super.visitInBodyConstructorDeclaration(node),
    );
  }

  @override
  void visitTopLevelFunctionDeclaration(TopLevelFunctionDeclaration node) {
    _handlePossibleTopLevelDeclaration(
      node,
      () => super.visitTopLevelFunctionDeclaration(node),
    );
  }

  @override
  void visitTopLevelVariable2(TopLevelVariable2 node) {
    _handlePossibleTopLevelDeclaration(
      node,
      () => super.visitTopLevelVariable2(node),
    );
  }

  Set<String> _convertVars(Iterable<PromotionKey> x) => x
      .map((e) => _currentFlowAnalysisPrePass!.variableForKey(e).name!)
      .toSet();

  void _handlePossibleTopLevelDeclaration(
    AstNode node,
    void Function() callback,
  ) {
    if (_currentDeclaration == null) {
      _currentDeclaration = node;
      _currentFlowAnalysisPrePass = _flowResult.flowAnalysisPrePass[node];
      callback();
      _currentDeclaration = null;
      _currentFlowAnalysisPrePass = null;
    } else {
      callback();
    }
  }
}

class _FlowAnalysisPrePassDataInterpreter implements DataInterpreter<_Data> {
  const new();

  @override
  String getText(_Data actualData, [String? indentation]) {
    var parts = <String>[];
    if (actualData.declared.isNotEmpty) {
      parts.add('declared=${_setToString(actualData.declared)}');
    }
    if (actualData.read.isNotEmpty) {
      parts.add('read=${_setToString(actualData.read)}');
    }
    if (actualData.readCaptured.isNotEmpty) {
      parts.add('readCaptured=${_setToString(actualData.readCaptured)}');
    }
    if (actualData.assigned.isNotEmpty) {
      parts.add('assigned=${_setToString(actualData.assigned)}');
    }
    if (actualData.captured.isNotEmpty) {
      parts.add('captured=${_setToString(actualData.captured)}');
    }
    if (actualData.writtenAfter case var writtenAfter?
        when writtenAfter.isNotEmpty) {
      parts.add('writtenAfter=${_setToString(writtenAfter)}');
    }
    if (parts.isEmpty) return 'none';
    return parts.join(', ');
  }

  @override
  String? isAsExpected(_Data actualData, String? expectedData) {
    var actualDataText = getText(actualData);
    if (actualDataText == expectedData) {
      return null;
    } else {
      return 'Expected "$expectedData", got "$actualDataText"';
    }
  }

  @override
  bool isEmpty(_Data actualData) =>
      actualData.assigned.isEmpty &&
      actualData.captured.isEmpty &&
      (actualData.writtenAfter?.isEmpty ?? true);

  String _setToString(Set<String> values) {
    List<String> sortedValues = values.toList()..sort();
    return '{${sortedValues.join(', ')}}';
  }
}
