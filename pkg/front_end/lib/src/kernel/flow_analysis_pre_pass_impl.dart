// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass.dart';
import 'package:_fe_analyzer_shared/src/type_inference/promotion_key_store.dart';

import '../api_prototype/lowering_predicates.dart' show isExtensionThis;
import 'internal_ast.dart';

class FlowAnalysisPrePassImpl
    implements FlowAnalysisPrePass<InternalNode, InternalVariable> {
  final FlowAnalysisPrePass<InternalNode, InternalVariable> _delegate;
  final FlowAnalysisPrePass<InternalNode, InternalVariable>? _insideAsserts;
  final FlowAnalysisPrePass<InternalNode, InternalVariable>? _outsideAsserts;
  int _assertDepth = 0;
  final Map<FlowAnalysisPrePassNodeInfo, FlowAnalysisPrePassNodeInfo>?
  _deferredInsideAssertsByDeferredDelegate;
  final Map<FlowAnalysisPrePassNodeInfo, FlowAnalysisPrePassNodeInfo>?
  _deferredOutsideAssertsByDeferredDelegate;

  new(this._delegate, {required bool isClosureContextLoweringEnabled})
    : _insideAsserts = isClosureContextLoweringEnabled
          ? new FlowAnalysisPrePass()
          : null,
      _outsideAsserts = isClosureContextLoweringEnabled
          ? new FlowAnalysisPrePass()
          : null,
      _deferredInsideAssertsByDeferredDelegate = isClosureContextLoweringEnabled
          ? new Map<
              FlowAnalysisPrePassNodeInfo,
              FlowAnalysisPrePassNodeInfo
            >.identity()
          : null,
      _deferredOutsideAssertsByDeferredDelegate =
          isClosureContextLoweringEnabled
          ? new Map<
              FlowAnalysisPrePassNodeInfo,
              FlowAnalysisPrePassNodeInfo
            >.identity()
          : null;

  bool get _isInsideAssert => _assertDepth > 0;

  void enterAssert() {
    _assertDepth++;
  }

  void exitAssert() {
    _assertDepth--;
  }

  @override
  FlowAnalysisPrePassNodeInfo get anywhere {
    return _delegate.anywhere;
  }

  FlowAnalysisPrePassNodeInfo get insideAsserts {
    return _insideAsserts!.anywhere;
  }

  FlowAnalysisPrePassNodeInfo get outsideAsserts {
    return _outsideAsserts!.anywhere;
  }

  @override
  void beginArm() {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.beginArm();
  }

  @override
  void beginExclusiveGroup() {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.beginExclusiveGroup();
  }

  @override
  void beginForLoopUpdaters() {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.beginForLoopUpdaters();
  }

  @override
  void beginNode() {
    _delegate.beginNode();
    _insideAsserts?.beginNode();
    _outsideAsserts?.beginNode();
  }

  @override
  void confirmDeferredFunctionLiteralArgument(
    FlowAnalysisPrePassNodeInfo info,
  ) {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.confirmDeferredFunctionLiteralArgument(info);
  }

  @override
  void declare(
    InternalVariable variable, {
    bool ignoreDuplicates = false,
    bool isThisVariable = false,
  }) {
    // Flow analysis treats reads of the internal `this` variable (used by
    // closure context lowering) and of the `this` parameter of an extension
    // member as `this` expressions, so they're declared as `this` variables.
    // For the internal `this` variable, the pre-pass records reads via
    // [BodyBuilder.readInternalThisVariable], and inference handles them in
    // [InferenceVisitor.visitThisExpression]. For the extension `this`
    // parameter, see [InferenceVisitorBase.inferVariableGet].
    isThisVariable =
        isThisVariable ||
        variable is InternalThisVariable ||
        isExtensionThis(variable.astVariable);
    _delegate.declare(
      variable,
      ignoreDuplicates: ignoreDuplicates,
      isThisVariable: isThisVariable,
    );
    _insideAsserts?.declare(variable, ignoreDuplicates: ignoreDuplicates);
    _outsideAsserts?.declare(variable, ignoreDuplicates: ignoreDuplicates);
  }

  @override
  FlowAnalysisPrePassNodeInfo deferNode({
    bool isClosureOrLateVariableInitializer = false,
    bool isLoop = false,
  }) {
    FlowAnalysisPrePassNodeInfo delegateDeferred = _delegate.deferNode(
      isClosureOrLateVariableInitializer: isClosureOrLateVariableInitializer,
      isLoop: isLoop,
    );
    _deferredInsideAssertsByDeferredDelegate?[delegateDeferred] =
        _insideAsserts!.deferNode(
          isClosureOrLateVariableInitializer:
              isClosureOrLateVariableInitializer,
          isLoop: isLoop,
        );
    _deferredOutsideAssertsByDeferredDelegate?[delegateDeferred] =
        _outsideAsserts!.deferNode(
          isClosureOrLateVariableInitializer:
              isClosureOrLateVariableInitializer,
          isLoop: isLoop,
        );
    return delegateDeferred;
  }

  @override
  void discardNode() {
    _delegate.discardNode();
    _insideAsserts
        // Coverage-ignore(suite): Not run.
        ?.discardNode();
    _outsideAsserts
        // Coverage-ignore(suite): Not run.
        ?.discardNode();
  }

  @override
  void endArm() {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.endArm();
  }

  @override
  void endExclusiveGroup() {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.endExclusiveGroup();
  }

  @override
  void endForLoopUpdaters() {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.endForLoopUpdaters();
  }

  @override
  void endNode(
    InternalNode node, {
    bool isClosureOrLateVariableInitializer = false,
    bool isLoop = false,
  }) {
    _delegate.endNode(
      node,
      isClosureOrLateVariableInitializer: isClosureOrLateVariableInitializer,
      isLoop: isLoop,
    );
    _insideAsserts?.endNode(
      node,
      isClosureOrLateVariableInitializer: isClosureOrLateVariableInitializer,
      isLoop: isLoop,
    );
    _outsideAsserts?.endNode(
      node,
      isClosureOrLateVariableInitializer: isClosureOrLateVariableInitializer,
      isLoop: isLoop,
    );
  }

  @override
  void finish() {
    _delegate.finish();
    _insideAsserts?.finish();
    _outsideAsserts?.finish();
  }

  @override
  FlowAnalysisPrePassNodeInfo getInfoForNode(InternalNode node) {
    return _delegate.getInfoForNode(node);
  }

  @override
  bool get hasErrors {
    return _delegate.hasErrors;
  }

  @override
  bool get isFinished {
    return _delegate.isFinished;
  }

  @override
  void markHasErrors() {
    _delegate.markHasErrors();
  }

  @override
  void moveDeclarationIntoCurrentNode(InternalVariable variable) {
    _delegate.moveDeclarationIntoCurrentNode(variable);
    _insideAsserts?.moveDeclarationIntoCurrentNode(variable);
    _outsideAsserts?.moveDeclarationIntoCurrentNode(variable);
  }

  @override
  FlowAnalysisPrePassNodeInfo popNode() {
    _insideAsserts?.popNode();
    _outsideAsserts?.popNode();
    return _delegate.popNode();
  }

  @override
  PromotionKeyStore<InternalVariable> get promotionKeyStore {
    return _delegate.promotionKeyStore;
  }

  @override
  void pushNode(FlowAnalysisPrePassNodeInfo node) {
    _delegate.pushNode(node);
    _insideAsserts?.pushNode(node);
    _outsideAsserts?.pushNode(node);
  }

  @override
  void read(InternalVariable variable) {
    _delegate.read(variable);
    if (_isInsideAssert) {
      _insideAsserts?.read(variable);
    } else {
      _outsideAsserts?.read(variable);
    }
  }

  @override
  void recordForLoopHeaderVariables(
    FlowAnalysisPrePassNodeInfo loopInfo,
    Iterable<InternalVariable> variables,
  ) {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.recordForLoopHeaderVariables(loopInfo, variables);
  }

  @override
  void recordFunctionLiteralArgument(FlowAnalysisPrePassNodeInfo info) {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.recordFunctionLiteralArgument(info);
  }

  @override
  void recordImplicitLoopWrite(
    FlowAnalysisPrePassNodeInfo loopInfo,
    InternalVariable variable,
  ) {
    // [writtenAfter] only uses the info stored in [_delegate].
    _delegate.recordImplicitLoopWrite(loopInfo, variable);
  }

  @override
  int reserveWriteCount() {
    // [writtenAfter] only uses the info stored in [_delegate].
    return _delegate.reserveWriteCount();
  }

  @override
  void storeInfo(InternalNode node, FlowAnalysisPrePassNodeInfo info) {
    assert(_deferredInsideAssertsByDeferredDelegate?.containsKey(info) ?? true);
    assert(
      _deferredOutsideAssertsByDeferredDelegate?.containsKey(info) ?? true,
    );
    _delegate.storeInfo(node, info);
    _insideAsserts?.storeInfo(
      node,
      _deferredInsideAssertsByDeferredDelegate!.remove(info)!,
    );
    _outsideAsserts?.storeInfo(
      node,
      _deferredOutsideAssertsByDeferredDelegate!.remove(info)!,
    );
  }

  @override
  Set<PromotionKey> get thisVariables {
    return _delegate.thisVariables;
  }

  @override
  void write(InternalVariable variable, {int? writeCount}) {
    // [writtenAfter] only uses the info stored in [_delegate], so
    // [writeCount] (which was reserved from [_delegate]) is only passed to
    // [_delegate].
    _delegate.write(variable, writeCount: writeCount);
    if (_isInsideAssert) {
      _insideAsserts
      // Coverage-ignore(suite): Not run.
      ?.write(variable);
    } else {
      _outsideAsserts?.write(variable);
    }
  }

  @override
  Set<PromotionKey> writtenAfter(FlowAnalysisPrePassNodeInfo info) {
    return _delegate.writtenAfter(info);
  }
}
