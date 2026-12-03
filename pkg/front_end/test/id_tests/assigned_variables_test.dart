// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io' show Directory, Platform;

import 'package:_fe_analyzer_shared/src/testing/id.dart'
    show Id, IdKind, ActualDataMap;
import 'package:_fe_analyzer_shared/src/testing/id_testing.dart'
    show DataInterpreter, runTests;
import 'package:_fe_analyzer_shared/src/type_inference/assigned_variables.dart';
import 'package:_fe_analyzer_shared/src/type_inference/promotion_key_store.dart';
import 'package:front_end/src/kernel/internal_ast.dart';
import 'package:front_end/src/source/source_loader.dart';
import 'package:front_end/src/source/source_member_builder.dart';
import 'package:front_end/src/testing/id_testing_helper.dart';
import 'package:front_end/src/testing/id_testing_utils.dart';
import 'package:kernel/ast.dart';

Future<void> main(List<String> args) async {
  Directory dataDir = new Directory.fromUri(
    Platform.script.resolve(
      '../../../_fe_analyzer_shared/test/flow_analysis/assigned_variables/'
      'data',
    ),
  );
  await runTests<_Data>(
    dataDir,
    args: args,
    createUriForFileName: createUriForFileName,
    onFailure: onFailure,
    runTest: runTestFor<_Data>(const AssignedVariablesDataComputer(), [
      defaultCfeConfig,
    ]),
  );
}

class AssignedVariablesDataComputer extends CfeDataComputer<_Data> {
  const new();

  @override
  DataInterpreter<_Data> get dataValidator =>
      const _AssignedVariablesDataInterpreter();

  /// Function that computes a data mapping for [member].
  ///
  /// Fills [actualMap] with the data.
  @override
  void computeMemberData(
    CfeTestResultData testResultData,
    Member member,
    ActualDataMap<_Data> actualMap, {
    bool? verbose,
  }) {
    SourceMemberBuilder memberBuilder = lookupMemberBuilder(
      testResultData.compilerResult,
      member,
    ) as SourceMemberBuilder;
    AssignedVariablesForTesting<InternalNode, InternalVariable>?
    assignedVariables = memberBuilder
        .dataForTesting!
        .inferenceData
        .flowAnalysisResult
        .assignedVariables;
    if (assignedVariables == null) return;
    member.accept(
      new AssignedVariablesDataExtractor(
        testResultData.compilerResult,
        actualMap,
        assignedVariables,
      ),
    );
  }
}

class AssignedVariablesDataExtractor extends CfeDataExtractor<_Data> {
  final SourceLoaderDataForTesting _sourceLoaderDataForTesting;
  final AssignedVariablesForTesting<InternalNode, InternalVariable>
  _assignedVariables;

  new(super.compilerResult, super.actualMap, this._assignedVariables)
    : _sourceLoaderDataForTesting =
          compilerResult.kernelTargetForTesting!.loader.dataForTesting!;

  @override
  _Data computeMemberValue(Id id, Member member) {
    return new _Data(
      _convertVars(_assignedVariables.declaredAtTopLevel),
      _convertVars(_assignedVariables.readAnywhere),
      _convertVars(_assignedVariables.readCapturedAnywhere),
      _convertVars(_assignedVariables.writtenAnywhere),
      _convertVars(_assignedVariables.capturedAnywhere),
    );
  }

  Set<String> _convertVars(Iterable<PromotionKey> x) =>
      x.map((e) => _assignedVariables.variableForKey(e).cosmeticName!).toSet();

  @override
  _Data? computeNodeValue(Id id, TreeNode node) {
    switch (id.kind) {
      case IdKind.iterator:
      case IdKind.current:
      case IdKind.moveNext:
        return null;
      default:
    }
    InternalNode? alias = _sourceLoaderDataForTesting.toInternalNode(node);
    if (alias == null || !_assignedVariables.isTracked(alias)) return null;
    Set<PromotionKey>? writtenAfter = _assignedVariables.writtenAfterNode(
      alias,
    );
    return new _Data(
      _convertVars(_assignedVariables.declaredInNode(alias)),
      _convertVars(_assignedVariables.readInNode(alias)),
      _convertVars(_assignedVariables.readCapturedInNode(alias)),
      _convertVars(_assignedVariables.writtenInNode(alias)),
      _convertVars(_assignedVariables.capturedInNode(alias)),
      writtenAfter: writtenAfter == null ? null : _convertVars(writtenAfter),
    );
  }
}

class _AssignedVariablesDataInterpreter implements DataInterpreter<_Data> {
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
