// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/constant_value.dart';
import 'package:cfg/ir/field.dart';
import 'package:cfg/ir/instructions.dart';
import 'package:cfg/ir/ir_to_text.dart';
import 'package:cfg/ir/types.dart';
import 'package:cfg/ir/use_lists.dart';
import 'package:cfg/ir/visitor.dart';
import 'package:cfg/passes/pass.dart';

/// Check integrity of the flow graph.
final class FlowGraphChecker extends Pass implements InstructionVisitor<void> {
  bool constantsAllowed = false;
  bool parametersAllowed = false;
  bool phisAllowed = false;

  FlowGraphChecker([super.name = 'FlowGraphChecker']);

  @override
  void run() {
    assert(graph.postorder.length == graph.preorder.length);
    assert(graph.reversePostorder.length == graph.preorder.length);

    for (final block in graph.preorder) {
      currentBlock = block;
      block.accept(this);
    }
  }

  void visitBlock(Block block) {
    assert(block.previous == null);
    assert(block.block == block);
    assert(block.graph == graph);
    assert(graph.preorder[block.preorderNumber] == block);
    assert(graph.postorder[block.postorderNumber] == block);

    // Constants are only allowed at the beginning of EntryBlock.
    constantsAllowed = block is EntryBlock;
    // Parameters are allowed in the beginning of CatchBlock, or
    // after Constants in the EntryBlock.
    parametersAllowed = block is CatchBlock;
    // Phis are only allowed at the beginning of JoinBlock.
    phisAllowed = block is JoinBlock;

    Instruction previous = block;
    for (final instr in block) {
      currentInstruction = instr;
      assert(graph.instructions[instr.id] == instr);
      assert(instr.previous == previous);
      assert(previous.next == instr);
      assert(instr.block == block);
      assert(instr.graph == graph);
      assert(instr.isInGraph);
      if (constantsAllowed && instr is! Constant) {
        constantsAllowed = false;
        parametersAllowed = true;
      }
      if (parametersAllowed && instr is! Parameter) {
        parametersAllowed = false;
      }
      if (phisAllowed && instr is! Phi) {
        phisAllowed = false;
      }
      instr.accept(this);
      verifyInputs(instr);
      if (instr is Definition) {
        verifyUses(instr);
      }
      previous = instr;
    }
    assert(previous is ControlFlowInstruction);
    assert(previous.next == null);
    assert(previous == block.lastInstruction);
    currentInstruction = null;
  }

  void verifyInputs(Instruction instr) {
    for (int i = 0, n = instr.inputCount; i < n; ++i) {
      _verifyInput(instr, i, instr.inputAt(i), isImplicit: false);
    }
    for (int i = 0, n = instr.implicitInputCount; i < n; ++i) {
      _verifyInput(instr, i, instr.implicitInputAt(i), isImplicit: true);
    }
  }

  void _verifyInput(
    Instruction instr,
    int i,
    Use input, {
    required bool isImplicit,
  }) {
    assert(input.getInstruction(graph) == instr);
    final def = input.getDefinition(graph);
    assert(def.isInGraph);
    assert(graph.preorder[def.block!.preorderNumber] == def.block);
    // Check that input can be found in the use list of 'def'.
    var seen = false;
    for (final use in isImplicit ? def.implicitUses : def.inputUses) {
      if (use == input) {
        assert(!seen);
        seen = true;
      }
    }
    assert(seen);
    // Check that every use is dominated by def.
    if (instr is Phi) {
      assert(!isImplicit);
      assert(instr.block!.predecessors[i].lastInstruction.isDominatedBy(def));
    } else {
      assert(instr.isDominatedBy(def));
    }
  }

  void verifyUses(Definition def) {
    _verifyUseList(def, def.inputUses);
    _verifyUseList(def, def.implicitUses);
  }

  void _verifyUseList(Definition def, UsesIterable uses) {
    Use previous = Use.Null;
    for (final use in uses) {
      assert(use != Use.Null);
      assert(use.getDefinition(graph) == def);
      final user = use.getInstruction(graph);
      assert(user.isInGraph);
      assert(graph.preorder[user.block!.preorderNumber] == user.block);
      assert(use.getPrevious(graph) == previous);
      if (previous != Use.Null) {
        assert(previous.getNext(graph) == use);
      }
      previous = use;
    }
    if (previous != Use.Null) {
      assert(previous.getNext(graph) == Use.Null);
    }
  }

  /// Verify type arguments input of the [user].
  void verifyTypeArgumentsInput(Definition typeArguments, Instruction user) {
    switch (typeArguments) {
      case TypeArguments():
      case Constant(value: ConstantValue(constant: TypeArgumentsConstant())):
        assert(typeArguments.type is TypeArgumentsType);
        return;
      default:
        throw 'Unexpected type arguments ${IrToText.instruction(typeArguments)} in ${IrToText.instruction(user)}';
    }
  }

  // Verify uses of type arguments definition.
  void verifyUsesOfTypeArguments(Definition def) {
    for (final use in def.inputUses) {
      final user = use.getInstruction(graph);
      switch (user) {
        case CallInstruction():
          if (!user.hasTypeArguments) {
            // Exception: direct call to _instantiateClosure from dart:_internal
            // may take type arguments as a regular argument.
            final target = (user as DirectCall).target;
            assert(target.member.name.text == '_instantiateClosure');
            assert(
              target.member.enclosingLibrary.importUri.toString() ==
                  'dart:_internal',
            );
          } else {
            assert(user.typeArguments == def);
          }
        case AllocateObject():
          assert(user.typeArguments == def);
        case AllocateListLiteral():
          assert(user.typeArguments == def);
        case AllocateMapLiteral():
          assert(user.typeArguments == def);
        case AllocateArray():
          assert(user.typeArguments == def);
        case InstantiateClosure():
          assert(user.typeArguments == def);
        case EnterSuspendableFunction():
          assert(user.typeArguments == def);
        case Suspend(op: .awaitWithTypeCheck):
          assert(user.typeArguments == def);
        case StoreLocal(:var variable) || Phi(:var variable)
            when variable.isFunctionTypeParametersVariable:
          // Default function type arguments of a generic closure.
          assert(graph.function.hasOptionalFunctionTypeParameters);
        default:
          throw 'Unexpected user ${IrToText.instruction(user)} of type arguments ${IrToText.instruction(def)}';
      }
    }
  }

  void verifyCall(CallInstruction instr) {
    if (instr.hasTypeArguments) {
      verifyTypeArgumentsInput(instr.typeArguments!, instr);
    }
  }

  @override
  void visitEntryBlock(EntryBlock block) {
    assert(block == graph.entryBlock);
    assert(block.predecessors.isEmpty);
    assert(graph.preorder.first == block);
    assert(graph.postorder.last == block);
    assert(graph.reversePostorder.first == block);
    visitBlock(block);
  }

  @override
  void visitJoinBlock(JoinBlock block) {
    assert(block.predecessors.isNotEmpty);
    for (final pred in block.predecessors) {
      assert(pred.lastInstruction is Goto);
      assert(pred.successors.single == block);
    }
    visitBlock(block);
  }

  @override
  void visitTargetBlock(TargetBlock block) {
    final predecessor = block.predecessors.single;
    assert(block.dominator == predecessor);
    final predLast = predecessor.lastInstruction;
    switch (predLast) {
      case Goto():
        assert(predLast.target == block);
      case Branch():
        assert(
          predLast.trueSuccessor == block || predLast.falseSuccessor == block,
        );
      case CompareAndBranch():
        assert(
          predLast.trueSuccessor == block || predLast.falseSuccessor == block,
        );
      case TryEntry():
        assert(predLast.tryBody == block);
      default:
        assert(false);
    }
    visitBlock(block);
  }

  @override
  void visitCatchBlock(CatchBlock block) {
    final predecessor = block.predecessors.single;
    assert(block.dominator == predecessor);
    final predLast = predecessor.lastInstruction as TryEntry;
    assert(predLast.catchBlock == block);
    visitBlock(block);
  }

  @override
  void visitGoto(Goto instr) {
    assert(instr.next == null);
    final target = instr.target;
    assert(instr.block!.successors.single == target);
    assert(target is TargetBlock || target is JoinBlock);
  }

  @override
  void visitBranch(Branch instr) {
    assert(instr.condition.type is BoolType);
    assert(instr.next == null);
    final trueSuccessor = instr.trueSuccessor;
    final falseSuccessor = instr.falseSuccessor;
    assert(instr.block!.successors.length == 2);
    assert(instr.block!.successors[0] == trueSuccessor);
    assert(instr.block!.successors[1] == falseSuccessor);
  }

  @override
  void visitCompareAndBranch(CompareAndBranch instr) {
    if (instr.op.isIntComparison) {
      assert(instr.left.type is IntType);
      assert(instr.right.type is IntType);
    } else if (instr.op.isDoubleComparison) {
      assert(instr.left.type is DoubleType);
      assert(instr.right.type is DoubleType);
    }
    assert(instr.next == null);
    final trueSuccessor = instr.trueSuccessor;
    final falseSuccessor = instr.falseSuccessor;
    assert(instr.block!.successors.length == 2);
    assert(instr.block!.successors[0] == trueSuccessor);
    assert(instr.block!.successors[1] == falseSuccessor);
  }

  @override
  void visitTryEntry(TryEntry instr) {
    assert(instr.next == null);
    final tryBody = instr.tryBody;
    final catchBlock = instr.catchBlock;
    assert(instr.block!.successors.length == 2);
    assert(instr.block!.successors[0] == tryBody);
    assert(instr.block!.successors[1] == catchBlock);
    assert(tryBody.exceptionHandler == catchBlock);
    assert(catchBlock.exceptionHandler == instr.block!.exceptionHandler);
  }

  @override
  void visitPhi(Phi instr) {
    assert(phisAllowed);
    assert(instr.block is JoinBlock);
    assert(instr.inputCount == instr.block!.predecessors.length);
    assert(instr.variable == graph.localVariables[instr.variable.index]);
  }

  @override
  void visitReturn(Return instr) {
    assert(instr.next == null);
    assert(instr.block!.successors.isEmpty);
  }

  @override
  void visitUnreachable(Unreachable instr) {
    assert(instr.next == null);
    assert(instr.block!.successors.isEmpty);
  }

  @override
  void visitConstant(Constant instr) {
    assert(constantsAllowed);
    assert(instr.block is EntryBlock);
    assert(graph.getConstant(instr.value) == instr);
    if (instr.value.isTypeArgumentsConstant) {
      verifyUsesOfTypeArguments(instr);
    }
  }

  @override
  void visitDirectCall(DirectCall instr) {
    verifyCall(instr);
  }

  @override
  void visitInterfaceCall(InterfaceCall instr) {
    verifyCall(instr);
  }

  @override
  void visitClosureCall(ClosureCall instr) {
    verifyCall(instr);
  }

  @override
  void visitDynamicCall(DynamicCall instr) {
    verifyCall(instr);
  }

  @override
  void visitExternalCall(ExternalCall instr) {
    verifyCall(instr);
  }

  @override
  void visitParameter(Parameter instr) {
    assert(parametersAllowed);
    final block = instr.block!;
    assert(block is EntryBlock || block is CatchBlock);
    assert(instr.variable == graph.localVariables[instr.variable.index]);
  }

  @override
  void visitLoadLocal(LoadLocal instr) {
    assert(!graph.inSSAForm);
    assert(instr.variable == graph.localVariables[instr.variable.index]);
  }

  @override
  void visitStoreLocal(StoreLocal instr) {
    assert(!graph.inSSAForm);
    assert(instr.variable == graph.localVariables[instr.variable.index]);
  }

  @override
  void visitExceptionalInput(ExceptionalInput instr) {
    assert(graph.inSSAForm);
    final variable = instr.variable;
    assert(variable == graph.localVariables[variable.index]);
    // There should be a catch block parameter corresponding to the
    // variable in one of the enclosing exception handlers.
    CatchBlock? handler = instr.block!.exceptionHandler;
    while (handler != null) {
      if (handler.findParameter(variable) != null) {
        break;
      }
      handler = handler.exceptionHandler;
    }
    assert(handler != null);
  }

  @override
  void visitLoadInstanceField(LoadInstanceField instr) {}

  @override
  void visitStoreInstanceField(StoreInstanceField instr) {}

  @override
  void visitLoadStaticField(LoadStaticField instr) {}

  @override
  void visitStoreStaticField(StoreStaticField instr) {}

  @override
  void visitLoadExternalField(LoadExternalField instr) {}

  @override
  void visitStoreExternalField(StoreExternalField instr) {}

  @override
  void visitLoadArrayElement(LoadArrayElement instr) {
    assert(instr.index.type is IntType);
  }

  @override
  void visitStoreArrayElement(StoreArrayElement instr) {
    assert(instr.index.type is IntType);
  }

  @override
  void visitLoadExternalArrayElement(LoadExternalArrayElement instr) {
    assert(instr.array.type is IntType);
    assert(instr.index.type is IntType);
  }

  @override
  void visitCopyArrayElements(CopyArrayElements instr) {
    assert(instr.srcStart.type is IntType);
    assert(instr.dstStart.type is IntType);
    assert(instr.length.type is IntType);
  }

  @override
  void visitThrow(Throw instr) {
    assert(instr.next == null);
    assert(instr.block!.successors.isEmpty);
    assert(instr.canThrow);
  }

  @override
  void visitNullCheck(NullCheck instr) {}

  @override
  void visitIndexCheck(IndexCheck instr) {
    assert(instr.index.type is IntType);
    assert(instr.length.type is IntType);
  }

  @override
  void visitSubtypeCheck(SubtypeCheck instr) {
    assert(instr.bound is! TopType);
    assert(instr.bound is! ExtendedType);
    assert(instr.type is! ExtendedType);
  }

  @override
  void visitTypeParameters(TypeParameters instr) {
    // Function type parameters of generic closures may follow
    // a check for optional function type arguments in the prologue.
    assert(
      instr.block is EntryBlock ||
          (instr.kind == .functionTypeParameters &&
              graph.function.hasOptionalFunctionTypeParameters),
    );
    // TypeParameters can only be used in TypeCast, TypeTest,
    // TypeArguments, TypeLiteral, SubtypeCheck and StoreInstanceField
    // for capturing.
    for (final use in instr.inputUses) {
      final user = use.getInstruction(graph);
      switch (user) {
        case TypeCast() || TypeTest() || TypeArguments() || TypeLiteral():
        case SubtypeCheck():
        case StoreInstanceField(:var field)
            when field.isSynthetic &&
                (field.asSynthetic is ClosureField ||
                    field.asSynthetic is ContextField):
          break;
        default:
          throw 'Unexpected user ${IrToText.instruction(user)} of TypeParameters';
      }
    }
  }

  @override
  void visitTypeCast(TypeCast instr) {
    assert(instr.testedType is! TopType || !instr.isChecked);
    assert(instr.testedType is! ExtendedType);
  }

  @override
  void visitTypeTest(TypeTest instr) {
    assert(instr.testedType is! TopType);
    assert(instr.testedType is! ExtendedType);
  }

  @override
  void visitTypeArguments(TypeArguments instr) {
    verifyUsesOfTypeArguments(instr);
  }

  @override
  void visitTypeLiteral(TypeLiteral instr) {}

  @override
  void visitAllocateObject(AllocateObject instr) {
    if (instr.hasTypeArguments) {
      verifyTypeArgumentsInput(instr.typeArguments!, instr);
    }
  }

  @override
  void visitAllocateClosure(AllocateClosure instr) {}

  @override
  void visitAllocateContext(AllocateContext instr) {}

  @override
  void visitAllocateListLiteral(AllocateListLiteral instr) {
    verifyTypeArgumentsInput(instr.typeArguments, instr);
  }

  @override
  void visitAllocateMapLiteral(AllocateMapLiteral instr) {
    verifyTypeArgumentsInput(instr.typeArguments, instr);
  }

  @override
  void visitAllocateRecordLiteral(AllocateRecordLiteral instr) {}

  @override
  void visitStringInterpolation(StringInterpolation instr) {}

  @override
  void visitInstantiateClosure(InstantiateClosure instr) {
    verifyTypeArgumentsInput(instr.typeArguments, instr);
  }

  @override
  void visitEnterSuspendableFunction(EnterSuspendableFunction instr) {
    assert(graph.function.isSuspendable);
    verifyTypeArgumentsInput(instr.typeArguments, instr);
  }

  @override
  void visitSuspend(Suspend instr) {
    assert(graph.function.isSuspendable);
    final asyncMarker = graph.function.asyncMarker;
    switch (instr.op) {
      case .await || .awaitWithTypeCheck:
        assert(asyncMarker == .Async || asyncMarker == .AsyncStar);
        break;
      case .asyncYield || .asyncYieldStar:
        assert(asyncMarker == .AsyncStar);
        break;
      case .syncYield || .syncYieldStar:
        assert(asyncMarker == .SyncStar);
        break;
    }
    if (instr.op == .awaitWithTypeCheck) {
      verifyTypeArgumentsInput(instr.typeArguments!, instr);
    } else {
      assert(instr.typeArguments == null);
    }
  }

  @override
  void visitDeferredLibraryAction(DeferredLibraryAction instr) {}

  @override
  void visitComparison(Comparison instr) {
    if (instr.op.isIntComparison) {
      assert(instr.left.type is IntType);
      assert(instr.right.type is IntType);
    } else if (instr.op.isDoubleComparison) {
      assert(instr.left.type is DoubleType);
      assert(instr.right.type is DoubleType);
    }
  }

  @override
  void visitBinaryIntOp(BinaryIntOp instr) {
    assert(instr.left.type is IntType);
    assert(instr.right.type is IntType);
  }

  @override
  void visitUnaryIntOp(UnaryIntOp instr) {
    assert(instr.operand.type is IntType);
  }

  @override
  void visitBinaryDoubleOp(BinaryDoubleOp instr) {
    assert(instr.left.type is DoubleType);
    assert(instr.right.type is DoubleType);
  }

  @override
  void visitUnaryDoubleOp(UnaryDoubleOp instr) {
    assert(instr.operand.type is DoubleType);
  }

  @override
  void visitUnaryBoolOp(UnaryBoolOp instr) {
    assert(instr.operand.type is BoolType);
  }

  @override
  void visitAllocateArray(AllocateArray instr) {
    if (instr.hasTypeArguments) {
      verifyTypeArgumentsInput(instr.typeArguments!, instr);
    }
  }

  @override
  void visitAllocateRecord(AllocateRecord instr) {}

  @override
  void visitBoxInt(BoxInt instr) {
    assert(instr.operand.type is IntType);
  }

  @override
  void visitBoxDouble(BoxDouble instr) {
    assert(instr.operand.type is DoubleType);
  }

  @override
  void visitBoxSimd(BoxSimd instr) {
    switch (instr.type) {
      case Float32x4Type():
        assert(instr.operand.type is Float32x4Type);
      case Float64x2Type():
        assert(instr.operand.type is Float64x2Type);
      case Int32x4Type():
        assert(instr.operand.type is Int32x4Type);
    }
  }

  @override
  void visitUnboxInt(UnboxInt instr) {
    assert(instr.operand.type is IntType);
  }

  @override
  void visitUnboxDouble(UnboxDouble instr) {
    assert(instr.operand.type is DoubleType);
  }

  @override
  void visitUnboxSimd(UnboxSimd instr) {
    switch (instr.type) {
      case Float32x4Type():
        assert(instr.operand.type is Float32x4Type);
      case Float64x2Type():
        assert(instr.operand.type is Float64x2Type);
      case Int32x4Type():
        assert(instr.operand.type is Int32x4Type);
    }
  }

  @override
  void visitSimdOp(SimdOp instr) {
    switch (instr.op) {
      case .float32x4Factory:
      case .float64x2Factory:
        for (var i = 0, n = instr.inputCount; i < n; ++i) {
          assert(instr.inputDefAt(i).type is DoubleType);
        }
      case .int32x4Factory:
        for (var i = 0, n = instr.inputCount; i < n; ++i) {
          assert(instr.inputDefAt(i).type is IntType);
        }
      case .float32x4GetX || .float32x4GetY || .float32x4GetZ || .float32x4GetW:
        assert(instr.inputDefAt(0).type is Float32x4Type);
      case .float64x2GetX || .float64x2GetY:
        assert(instr.inputDefAt(0).type is Float64x2Type);
      case .int32x4GetX || .int32x4GetY || .int32x4GetZ || .int32x4GetW:
        assert(instr.inputDefAt(0).type is Int32x4Type);
    }
  }

  @override
  void visitReachabilityFence(ReachabilityFence instr) {}

  @override
  void visitInterruptCheck(InterruptCheck instr) {}

  @override
  void visitFfiNativeAddress(FfiNativeAddress instr) {}

  @override
  void visitFfiCall(FfiCall instr) {
    assert(instr.address.type is IntType);
    for (var i = 0, n = instr.argumentTypes.length; i < n; ++i) {
      final argType = instr.argumentAt(i).type;
      switch (instr.argumentTypes[i].representationType) {
        case IntType():
          assert(argType is IntType);
        case DoubleType():
          assert(argType is DoubleType);
        case BoolType():
          assert(argType is BoolType);
        default:
      }
    }
  }

  @override
  void visitFfiHandleScope(FfiHandleScope instr) {}

  @override
  void visitParallelMove(ParallelMove instr) {}
}
