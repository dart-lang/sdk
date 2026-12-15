// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/flow_graph.dart';
import 'package:cfg/ir/instructions.dart';
import 'package:cfg/ir/ir_to_text.dart';
import 'package:cfg/ir/source_position.dart';
import 'package:cfg/ir/types.dart';
import 'package:cfg/ir/visitor.dart';
import 'package:kernel/ast.dart' as ast;
import 'package:meta/meta.dart';
import 'package:wasm_builder/wasm_builder.dart' as w;

import 'ir_log.dart';
import 'utils.dart';
import 'wasm_local_allocator.dart';

/// Translates a [FlowGraph] (CFG IR) to WebAssembly bytecode.
abstract base class CfgToWasm {
  final FlowGraph graph;
  final w.InstructionsBuilder b;
  final CfgLog? cfgLog;

  Map<Instruction, InstructionTextPosition>? _textPositions;

  late final WasmLocalAllocator localAllocator;

  /// Structured Wasm emission tree: `block`-labeled children of each block
  /// indexed by [Block.preorderNumber], sorted by ascending
  /// [Block.postorderNumber].
  ///
  /// Matches the dominator tree except that:
  /// - `TryEntry`'s try body and catch block are omitted (emitted directly
  ///   inside `try_table` by [_emitTryCatch]), and
  /// - blocks outside a `try` that are dominated by its body are hoisted out
  ///   of the `try_table` to their nearest dominator with the same
  ///   [Block.exceptionHandler].
  late final List<List<Block>> _emissionChildren;
  final Map<Block, w.Label> _blockLabels = {};
  final Map<Block, w.Label> _loopContinueLabels = {};

  CfgToWasm(this.graph, this.b, {this.cfgLog});

  @nonVirtual
  ast.Member get member => graph.function.member;

  WasmInstructionLowerer get lowerer;

  @nonVirtual
  void generate() {
    _textPositions = cfgLog?.append(member, graph);

    assert(
      graph.isReducible,
      'CFG should have been lowered to reducible control flow',
    );
    _emissionChildren = _computeEmissionTree();
    localAllocator = WasmLocalAllocator(
      graph,
      b,
      translateType: translateType,
      functionParameterLocal: functionParameterLocal,
    );
    _generateSubtree(graph.entryBlock, lowerer);

    b.end();
  }

  /// Computes [_emissionChildren] by hoisting blocks dominated by a try body
  /// (but outside it, e.g. post-try continuations or non-exceptional finally
  /// blocks) to their nearest dominator with the same [Block.exceptionHandler].
  ///
  /// For example, when a `catch` block always returns or throws, `B2` is
  /// dominated by `B1` in the CFG but must be emitted outside `B1`'s
  /// `try_table`:
  /// ```
  /// Dominator tree:                  Emission tree:
  /// B0 (TryEntry, handler: null)     B0 (TryEntry, handler: null)
  ///  ├─ B1 (tryBody, handler: B3)     ├─ B1 (tryBody, handler: B3)
  ///  │   └─ B2 (after, handler: null) ├─ B3 (catch, returns/throws)
  ///  └─ B3 (catch, returns/throws)    └─ B2 (after, handler: null)
  /// ```
  List<List<Block>> _computeEmissionTree() {
    final children = List<List<Block>>.filled(
      graph.postorder.length,
      const <Block>[],
    );
    // Iterating in postorder keeps every child list sorted by ascending
    // `postorderNumber`.
    for (final block in graph.postorder) {
      if (block == graph.entryBlock || block is CatchBlock) continue;
      var parent = block.dominator!;
      if (parent.exceptionHandler != block.exceptionHandler) {
        if (parent.lastInstruction case TryEntry(:final tryBody)
            when tryBody == block) {
          continue;
        }
        // Try regions are only entered through `TryEntry`, so `block` has left
        // one or more try regions enclosing `parent` and its handler is on
        // `parent`'s handler chain.
        do {
          final handler = parent.exceptionHandler;
          assert(
            handler != null,
            'B${block.preorderNumber} enters a try region without `TryEntry`',
          );
          parent = handler!.dominator!;
        } while (parent.exceptionHandler != block.exceptionHandler);
      }
      final parentChildren = children[parent.preorderNumber];
      if (parentChildren.isEmpty) {
        children[parent.preorderNumber] = [block];
      } else {
        parentChildren.add(block);
      }
    }
    return children;
  }

  void _generateSubtree(Block u, WasmInstructionLowerer lowerer) {
    setDebugPosition(u);
    final isLoopHeader = u.isLoopHeader;

    if (isLoopHeader) {
      final continueLabel = b.loop();
      _loopContinueLabels[u] = continueLabel;
    }

    for (final instr in u) {
      assert(instr is! Block);
      if (instr is Phi) {
        // Predecessors move phi inputs into the phi's Wasm local in
        // `assignPhis`.
        assert(u is JoinBlock);
        continue;
      }
      if (instr is ControlFlowInstruction) {
        // This must be the last instruction in the block and is handled
        // specially below.
        assert(u.lastInstruction == instr);
        break;
      }
      if (instr is Definition &&
          !instr.hasUses &&
          !instr.hasSideEffects &&
          !instr.canThrow) {
        // Unused pure non-throwing instruction has no observable effect.
        assert(!localAllocator.hasLocal(instr));
        continue;
      }
      setDebugPosition(instr);
      instr.accept(lowerer);
    }

    final children = _emissionChildren[u.preorderNumber];

    for (final v in children) {
      _blockLabels[v] = b.block();
    }

    final terminal = u.lastInstruction;
    assert(terminal is ControlFlowInstruction);
    setDebugPosition(terminal);
    if (terminal is TryEntry) {
      _emitTryCatch(terminal, lowerer);
    } else {
      terminal.accept(lowerer);
    }

    for (final v in children.reversed) {
      b.end();
      _blockLabels.remove(v);
      _generateSubtree(v, lowerer);
    }

    if (isLoopHeader) {
      b.end();
      _loopContinueLabels.remove(u);
      b.unreachable();
    }
  }

  /// Emits a `try_table` around the try body of [tryEntry] which catches
  /// exceptions and transfers control to its catch block after assigning the
  /// exception and stack trace [Parameter]s of that catch block.
  ///
  /// If the catch block also catches JS exceptions the emitted code is as
  /// follows (otherwise `$catchBody` and `$catchJS` are omitted):
  /// ```
  /// block $catchBody
  ///   block $catchJS (result externref)
  ///     block $catchDart (result exception stackTrace)
  ///       try_table (catch $dartTag $catchDart) (catch $jsTag $catchJS)
  ///         <try body>
  ///       end
  ///       unreachable
  ///     end
  ///     <store exception and stack trace>
  ///     br $catchBody
  ///   end
  ///   <box JS exception, store exception and stack trace>
  /// end
  /// <catch block>
  /// ```
  /// If the exception is rethrown, `catch_ref` is used instead of `catch` and
  /// `$catchJS` / `$catchDart` have an additional `exnref` result.
  void _emitTryCatch(TryEntry tryEntry, WasmInstructionLowerer lowerer) {
    final tryBody = tryEntry.tryBody;
    final catchBlock = tryEntry.catchBlock;

    w.Local? exceptionLocal;
    w.Local? stackTraceLocal;
    w.Local? thrownExnRef;
    for (final instr in catchBlock) {
      if (instr is! Parameter) break;
      if (instr.variable.isExceptionVariable) {
        exceptionLocal = localAllocator.localOrNull(instr);
        thrownExnRef = localAllocator.catchExnRefLocal(instr);
      } else if (instr.variable.isStackTraceVariable) {
        stackTraceLocal = localAllocator.localOrNull(instr);
      }
    }

    final dartTag = dartExceptionTag;
    final dartTagInputs = dartTag.type.inputs;
    assert(dartTagInputs.length == 2);

    // Either both or none of them are set.
    w.Label? catchBodyLabel;
    w.Label? catchJSLabel;
    if (canCatchJSException(catchBlock)) {
      catchBodyLabel = b.block();
      catchJSLabel = b.block(const [], [
        const w.RefType.extern(nullable: true),
        if (thrownExnRef != null) const w.RefType.exn(nullable: false),
      ]);
    }
    final catchDartLabel = b.block(const [], [
      ...dartTagInputs,
      if (thrownExnRef != null) const w.RefType.exn(nullable: false),
    ]);

    b.try_table([
      thrownExnRef != null
          ? w.CatchRef(dartTag, catchDartLabel)
          : w.Catch(dartTag, catchDartLabel),
      if (catchJSLabel != null)
        thrownExnRef != null
            ? w.CatchRef(jsExceptionTag, catchJSLabel)
            : w.Catch(jsExceptionTag, catchJSLabel),
    ]);
    _generateSubtree(tryBody, lowerer);
    b.end(); // try_table
    b.unreachable();

    // Dart exception: stack has (exception, stackTrace[, exnref]).
    b.end(); // catchDartLabel
    setDebugPosition(catchBlock);
    if (thrownExnRef != null) b.local_set(thrownExnRef);
    _storeOrDrop(stackTraceLocal, dartTagInputs[1]);
    _storeOrDrop(exceptionLocal, dartTagInputs[0]);

    if (catchBodyLabel != null) {
      b.br(catchBodyLabel);

      // JS exception: stack has (externref[, exnref]).
      b.end(); // catchJSLabel
      if (thrownExnRef != null) b.local_set(thrownExnRef);
      unpackJSException(exceptionLocal, stackTraceLocal);
      b.end(); // catchBodyLabel
    }

    _generateSubtree(catchBlock, lowerer);
  }

  void _storeOrDrop(w.Local? local, w.ValueType stackType) {
    if (local != null) {
      convertType(stackType, local.type);
      b.local_set(local);
    } else {
      b.drop();
    }
  }

  @nonVirtual
  void assignPhis(Block from, Block to) {
    if (to is JoinBlock && to.hasPhis) {
      final predIndex = to.predecessors.indexOf(from);
      assert(predIndex >= 0);

      Phi? lastPhi;
      for (final phi in to.phis) {
        if (!phi.hasUses) continue;
        final inputDef = phi.inputDefAt(predIndex);
        if (localAllocator.isPhiMoveNoOp(phi, inputDef)) continue;
        setDebugPosition(phi, inputIndex: predIndex);
        pushValueOrDefault(inputDef, getLocal(phi).type);
        lastPhi = phi;
      }

      if (lastPhi == null) return;
      for (Instruction? instr = lastPhi; instr is Phi; instr = instr.previous) {
        if (!instr.hasUses) continue;
        final inputDef = instr.inputDefAt(predIndex);
        if (localAllocator.isPhiMoveNoOp(instr, inputDef)) continue;
        setDebugPosition(instr, inputIndex: predIndex);
        final phiLocal = getLocal(instr);
        b.local_set(phiLocal);
      }
      setDebugPosition(from.lastInstruction);
    }
  }

  /// Pushes [def] converted to [targetType], or the Wasm default value if [def]
  /// is [UndefinedConstant].
  @nonVirtual
  void pushValueOrDefault(Definition def, w.ValueType targetType) {
    if (isUndefined(def)) {
      // This value will never be observed. Reset value to default to not
      // retain stale references.
      pushDefaultValue(b, targetType);
    } else {
      final local = getLocal(def);
      b.local_get(local);
      convertType(local.type, targetType);
    }
  }

  /// Pushes the Wasm default value (`0` or `ref.null`) for [type].
  static void pushDefaultValue(w.InstructionsBuilder b, w.ValueType type) {
    switch (type) {
      case w.NumType.i32:
        b.i32_const(0);
      case w.NumType.i64:
        b.i64_const(0);
      case w.NumType.f32:
        b.f32_const(0);
      case w.NumType.f64:
        b.f64_const(0);
      case w.NumType.v128:
        b.v128_const_i32x4(0, 0, 0, 0);
      case w.RefType(:final heapType, nullable: true):
        b.ref_null(heapType.bottomType);
      default:
        throw StateError('Non-defaultable local/field type: $type');
    }
  }

  /// Whether [def] is the undefined constant, i.e. a placeholder for a value
  /// which is never observed on the given path.
  @nonVirtual
  bool isUndefined(Definition def) => WasmLocalAllocator.isUndefined(def);

  /// Whether [instr] can accept an [UndefinedConstant] input (lowered to the
  /// Wasm default value via [pushValueOrDefault] rather than a materialized
  /// local).
  bool allowsUndefinedInput(Instruction instr) =>
      instr is Phi || instr is ExceptionalInput;

  /// Updates the current debug position in the emitted wasm bytecode stream.
  ///
  /// While we generate code for a given IR instruction we use it's associated
  /// source position as debug position in the wasm bytecode we emit. If we emit
  /// code specific to an input of the [instr], we may (if [inputIndex] is
  /// given and it has associated source position) use the instruction input
  /// source position instead.
  @nonVirtual
  void setDebugPosition(Instruction instr, {int? inputIndex}) {
    if (!b.recordDebugInfo) return;
    final textPositions = _textPositions;
    if (textPositions != null) {
      final pos = textPositions[instr]!;
      b.setSourcePosition(
        CfgLog.defaultUri,
        pos.line,
        inputIndex != null ? pos.inputColumns[inputIndex] : pos.column,
        member.name.text,
      );
      return;
    }
    var sourcePos = instr.sourcePosition;
    if (inputIndex != null) {
      final inputPos = instr.inputDefAt(inputIndex).sourcePosition;
      if (inputPos != noPosition) {
        sourcePos = inputPos;
      }
    }
    if (sourcePos != noPosition) {
      final fileOffset = sourcePos.fileOffset;
      if (fileOffset != ast.TreeNode.noOffset) {
        final source = member.enclosingComponent?.uriToSource[member.fileUri];
        if (source != null && source.fileUri != null) {
          final location = source.getLocation(source.fileUri!, fileOffset);
          b.setSourcePosition(
            source.fileUri!,
            location.line - 1,
            location.column - 1,
            member.name.text,
          );
          return;
        }
      }
    }
    b.clearSourcePosition();
  }

  @nonVirtual
  w.Label targetLabel(Block to) {
    final continueLabel = _loopContinueLabels[to];
    if (continueLabel != null) return continueLabel;
    final label = _blockLabels[to];
    if (label == null) {
      throw StateError('No label found for target block B${to.preorderNumber}');
    }
    return label;
  }

  @nonVirtual
  w.Local getLocal(Definition def) => localAllocator.localOf(def);

  /// Returns the incoming Wasm parameter local for function parameter [instr]
  /// if it can be used directly (not shared via [WasmLocalAllocator]'s reusable
  /// pool), or `null` if a separate local must be allocated.
  w.Local? functionParameterLocal(Parameter instr);

  /// Wasm exception tag for Dart exceptions (takes `(exception, stackTrace)`).
  w.Tag get dartExceptionTag;

  /// Whether [catchBlock] can catch JavaScript exceptions via [jsExceptionTag].
  bool canCatchJSException(CatchBlock catchBlock);

  /// Wasm exception tag for JavaScript exceptions (takes `(externref)`).
  w.Tag get jsExceptionTag;

  /// Consumes the caught JS exception (`externref` on top of the stack) and
  /// stores the boxed exception in [exceptionLocal] and its stack trace in
  /// [stackTraceLocal] (each only if the local is not `null`).
  void unpackJSException(w.Local? exceptionLocal, w.Local? stackTraceLocal);

  w.ValueType translateType(CType type);

  void convertType(w.ValueType from, w.ValueType to);

  @nonVirtual
  w.ValueType? get returnType {
    final outputs = b.outputs;
    return outputs.isEmpty ? null : outputs.single;
  }
}

/// Lowers individual CFG instructions to Wasm bytecode.
///
/// Code generation for an instruction has to consume all inputs and be done
/// with them before writing the result (as inputs and result may share the
/// same Wasm local).
abstract base class WasmInstructionLowerer<T extends CfgToWasm>
    extends DefaultInstructionVisitor<void> {
  final T gen;

  WasmInstructionLowerer(this.gen);

  @nonVirtual
  w.InstructionsBuilder get b => gen.b;

  /// Stores the top-of-stack value (of [stackType]) into [instr]'s Wasm local,
  /// or drops it if [instr] has no uses.
  @nonVirtual
  void storeResult(Definition instr, w.ValueType stackType) {
    if (instr.hasUses) {
      final resultLocal = gen.getLocal(instr);
      gen.convertType(stackType, resultLocal.type);
      b.local_set(resultLocal);
    } else {
      b.drop();
    }
  }

  @override
  @nonVirtual
  void defaultInstruction(Instruction instr) {
    throw UnimplementedError('Unsupported instruction: ${instr.runtimeType}');
  }

  @override
  @nonVirtual
  void visitEntryBlock(EntryBlock instr) {}

  @override
  @nonVirtual
  void visitTargetBlock(TargetBlock instr) {}

  @override
  @nonVirtual
  void visitJoinBlock(JoinBlock instr) {}

  @override
  @nonVirtual
  void visitCatchBlock(CatchBlock instr) {}

  @override
  @nonVirtual
  void visitParameter(Parameter instr) {
    assert(instr.hasUses);
    if (instr.isCatchParameter) {
      // The exception and stack trace parameters are assigned by
      // `CfgToWasm._emitTryCatch` when entering the catch block.
      if (instr.hasExceptionalInputs) {
        final slotLocal = gen.localAllocator.catchSlotLocal(instr.variable);
        b.local_get(slotLocal);
        storeResult(instr, slotLocal.type);
      }
      return;
    }
    assert(instr.isFunctionParameter);
    visitFunctionParameter(instr);
  }

  void visitFunctionParameter(Parameter instr);

  @override
  @nonVirtual
  void visitPhi(Phi instr) {}

  @override
  @nonVirtual
  void visitExceptionalInput(ExceptionalInput instr) {
    final slotLocal = gen.localAllocator.catchSlotLocal(instr.variable);
    gen.pushValueOrDefault(instr.value, slotLocal.type);
    b.local_set(slotLocal);
  }

  @override
  @nonVirtual
  void visitConstant(Constant instr) {
    assert(instr.hasUses);
    if (instr.value.isTypeArgumentsConstant) {
      // Any use of of a [TypeArgumentsConstant] in the SSA graph will need to
      // handle it there, for example passing the individual type arguments
      // to a generic function invocation.
      // => So there's no need to try to materialize an object in a wasm local
      // for a [TypeArgumentsConstant] here.
      return;
    }
    if (gen.isUndefined(instr)) {
      // The undefined value can only be used as inputs on instructions that
      // populate their target with a Wasm default value (such as `Phi` and
      // `ExceptionalInput`), and we have a guarantee the value will not be
      // observed.
      assert(
        instr.inputUses.every(
          (u) => gen.allowsUndefinedInput(u.getInstruction(gen.graph)),
        ),
      );
      return;
    }
    final expectedType = gen.localAllocator.wasmTypeOf(instr);
    instantiateConstant(instr, expectedType);
    storeResult(instr, expectedType);
  }

  void instantiateConstant(Constant instr, w.ValueType expectedType);

  @override
  @nonVirtual
  void visitBranch(Branch instr) {
    final condLocal = gen.getLocal(instr.condition);
    b.local_get(condLocal);
    gen.convertType(condLocal.type, w.NumType.i32);
    b.br_if(gen.targetLabel(instr.trueSuccessor));
    b.br(gen.targetLabel(instr.falseSuccessor));
  }

  @override
  @nonVirtual
  void visitGoto(Goto instr) {
    gen.assignPhis(instr.block!, instr.target);
    b.br(gen.targetLabel(instr.target));
  }

  @override
  @nonVirtual
  void visitComparison(Comparison instr) {
    switch (instr.op) {
      case ComparisonOpcode.equal:
      case ComparisonOpcode.notEqual:
      case ComparisonOpcode.identical:
      case ComparisonOpcode.notIdentical:
        final isNegated =
            instr.op == ComparisonOpcode.notEqual ||
            instr.op == ComparisonOpcode.notIdentical;
        if (instr.right.type is NullType) {
          _emitEqualsNull(instr.left, isNegated: isNegated);
          storeResult(instr, w.NumType.i32);
          return;
        }
        if (instr.left.type is NullType) {
          _emitEqualsNull(instr.right, isNegated: isNegated);
          storeResult(instr, w.NumType.i32);
          return;
        }
        final isReferenceEqual =
            !instr.left.type.canBeNum &&
            !instr.right.type.canBeNum &&
            (instr.op == ComparisonOpcode.equal ||
                instr.op == ComparisonOpcode.notEqual ||
                !instr.left.type.canBeString ||
                !instr.right.type.canBeString);
        if (isReferenceEqual) {
          const eqRefType = w.RefType.eq(nullable: true);
          final leftLocal = gen.getLocal(instr.left);
          final rightLocal = gen.getLocal(instr.right);
          b.local_get(leftLocal);
          gen.convertType(leftLocal.type, eqRefType);
          b.local_get(rightLocal);
          gen.convertType(rightLocal.type, eqRefType);
          b.ref_eq();
          if (isNegated) b.i32_eqz();
          storeResult(instr, w.NumType.i32);
          return;
        }
        throw UnimplementedError(
          'Comparison ${instr.op} on (${instr.left.type}, ${instr.right.type})',
        );
      default:
        break;
    }

    b.local_get(gen.getLocal(instr.left));
    b.local_get(gen.getLocal(instr.right));

    switch (instr.op) {
      case ComparisonOpcode.intEqual:
        b.i64_eq();
      case ComparisonOpcode.intNotEqual:
        b.i64_ne();
      case ComparisonOpcode.intLess:
        b.i64_lt_s();
      case ComparisonOpcode.intLessOrEqual:
        b.i64_le_s();
      case ComparisonOpcode.intGreater:
        b.i64_gt_s();
      case ComparisonOpcode.intGreaterOrEqual:
        b.i64_ge_s();
      case ComparisonOpcode.doubleEqual:
        b.f64_eq();
      case ComparisonOpcode.doubleNotEqual:
        b.f64_ne();
      case ComparisonOpcode.doubleLess:
        b.f64_lt();
      case ComparisonOpcode.doubleLessOrEqual:
        b.f64_le();
      case ComparisonOpcode.doubleGreater:
        b.f64_gt();
      case ComparisonOpcode.doubleGreaterOrEqual:
        b.f64_ge();
      default:
        throw UnimplementedError('Comparison ${instr.op}');
    }

    storeResult(instr, w.NumType.i32);
  }

  void _emitEqualsNull(Definition operand, {required bool isNegated}) {
    if (operand.type is NullType) {
      b.i32_const(isNegated ? 0 : 1);
      return;
    }
    final local = gen.getLocal(operand);
    if (local.type.nullable) {
      b.local_get(local);
      b.ref_is_null();
      if (isNegated) b.i32_eqz();
    } else {
      b.i32_const(isNegated ? 1 : 0);
    }
  }

  @override
  @nonVirtual
  void visitBinaryIntOp(BinaryIntOp instr) {
    final leftLocal = gen.getLocal(instr.left);
    final rightLocal = gen.getLocal(instr.right);

    switch (instr.op) {
      case BinaryIntOpcode.add:
        b.local_get(leftLocal);
        b.local_get(rightLocal);
        b.i64_add();
      case BinaryIntOpcode.sub:
        b.local_get(leftLocal);
        b.local_get(rightLocal);
        b.i64_sub();
      case BinaryIntOpcode.mul:
        b.local_get(leftLocal);
        b.local_get(rightLocal);
        b.i64_mul();
      case BinaryIntOpcode.bitAnd:
        b.local_get(leftLocal);
        b.local_get(rightLocal);
        b.i64_and();
      case BinaryIntOpcode.bitOr:
        b.local_get(leftLocal);
        b.local_get(rightLocal);
        b.i64_or();
      case BinaryIntOpcode.bitXor:
        b.local_get(leftLocal);
        b.local_get(rightLocal);
        b.i64_xor();
      case BinaryIntOpcode.shiftLeft:
        final right = instr.right;
        if (right is Constant && right.value.intValue < 64) {
          b.local_get(leftLocal);
          b.local_get(rightLocal);
          b.i64_shl();
        } else {
          b.i64_const(0);
          b.local_get(leftLocal);
          b.local_get(rightLocal);
          b.i64_shl();
          b.local_get(rightLocal);
          b.i64_const(64);
          b.i64_ge_u();
          b.select(w.NumType.i64);
        }
      case BinaryIntOpcode.shiftRight:
        final right = instr.right;
        if (right is Constant && right.value.intValue < 64) {
          b.local_get(leftLocal);
          b.local_get(rightLocal);
          b.i64_shr_s();
        } else {
          b.local_get(leftLocal);
          b.i64_const(63);
          b.i64_shr_s();
          b.local_get(leftLocal);
          b.local_get(rightLocal);
          b.i64_shr_s();
          b.local_get(rightLocal);
          b.i64_const(64);
          b.i64_ge_u();
          b.select(w.NumType.i64);
        }
      case BinaryIntOpcode.unsignedShiftRight:
        final right = instr.right;
        if (right is Constant && right.value.intValue < 64) {
          b.local_get(leftLocal);
          b.local_get(rightLocal);
          b.i64_shr_u();
        } else {
          b.i64_const(0);
          b.local_get(leftLocal);
          b.local_get(rightLocal);
          b.i64_shr_u();
          b.local_get(rightLocal);
          b.i64_const(64);
          b.i64_ge_u();
          b.select(w.NumType.i64);
        }
      default:
        throw UnimplementedError('BinaryIntOp ${instr.op}');
    }

    storeResult(instr, w.NumType.i64);
  }

  @override
  @nonVirtual
  void visitUnaryIntOp(UnaryIntOp instr) {
    final operandLocal = gen.getLocal(instr.operand);
    w.ValueType resultType;
    switch (instr.op) {
      case UnaryIntOpcode.neg:
        b.i64_const(0);
        b.local_get(operandLocal);
        b.i64_sub();
        resultType = w.NumType.i64;
      case UnaryIntOpcode.bitNot:
        b.local_get(operandLocal);
        b.i64_const(-1);
        b.i64_xor();
        resultType = w.NumType.i64;
      case UnaryIntOpcode.toDouble:
        b.local_get(operandLocal);
        b.f64_convert_i64_s();
        resultType = w.NumType.f64;
      default:
        throw UnimplementedError('UnaryIntOp ${instr.op}');
    }

    storeResult(instr, resultType);
  }

  @override
  @nonVirtual
  void visitBinaryDoubleOp(BinaryDoubleOp instr) {
    b.local_get(gen.getLocal(instr.left));
    b.local_get(gen.getLocal(instr.right));

    switch (instr.op) {
      case BinaryDoubleOpcode.add:
        b.f64_add();
      case BinaryDoubleOpcode.sub:
        b.f64_sub();
      case BinaryDoubleOpcode.mul:
        b.f64_mul();
      case BinaryDoubleOpcode.div:
        b.f64_div();
      default:
        throw UnimplementedError('BinaryDoubleOp ${instr.op}');
    }

    storeResult(instr, w.NumType.f64);
  }

  @override
  @nonVirtual
  void visitUnaryDoubleOp(UnaryDoubleOp instr) {
    final operandLocal = gen.getLocal(instr.operand);
    b.local_get(operandLocal);

    switch (instr.op) {
      case UnaryDoubleOpcode.neg:
        b.f64_neg();
      case UnaryDoubleOpcode.abs:
        b.f64_abs();
      case UnaryDoubleOpcode.square:
        b.local_get(operandLocal);
        b.f64_mul();
      case UnaryDoubleOpcode.sqrt:
        b.f64_sqrt();
      case UnaryDoubleOpcode.floorToDouble:
        b.f64_floor();
      case UnaryDoubleOpcode.ceilToDouble:
        b.f64_ceil();
      case UnaryDoubleOpcode.truncateToDouble:
        b.f64_trunc();
      default:
        throw UnimplementedError('UnaryDoubleOp ${instr.op}');
    }

    storeResult(instr, w.NumType.f64);
  }

  @override
  @nonVirtual
  void visitUnaryBoolOp(UnaryBoolOp instr) {
    final operandLocal = gen.getLocal(instr.operand);

    switch (instr.op) {
      case UnaryBoolOpcode.not:
        b.local_get(operandLocal);
        gen.convertType(operandLocal.type, w.NumType.i32);
        b.i32_eqz();
    }

    storeResult(instr, w.NumType.i32);
  }

  @override
  @nonVirtual
  void visitTypeCast(TypeCast instr) {
    assert(!instr.isChecked);
    assert(instr.hasUses);
    final operandLocal = gen.getLocal(instr.operand);
    b.local_get(operandLocal);
    storeResult(instr, operandLocal.type);
  }

  @override
  @nonVirtual
  void visitReturn(Return instr) {
    final returnType = gen.returnType;

    if (returnType != null) {
      final valueLocal = gen.getLocal(instr.value);
      b.local_get(valueLocal);
      gen.convertType(valueLocal.type, returnType);
    }

    b.return_();
  }

  @override
  @nonVirtual
  void visitThrow(Throw instr) {
    switch (instr.kind) {
      case ThrowKind.exception:
        emitThrowException(instr.inputDefAt(0));
      case ThrowKind.rethrowException:
        final exnRefLocal = gen.localAllocator.rethrownExnRefLocal(instr);
        if (exnRefLocal != null) {
          b.local_get(exnRefLocal);
          b.throw_ref();
        } else {
          // Fallback when rethrowing an exception/stackTrace pair that does
          // not come directly from an enclosing catch block's `exnref`.
          final tag = gen.dartExceptionTag;
          final exceptionLocal = gen.getLocal(instr.inputDefAt(0));
          b.local_get(exceptionLocal);
          gen.convertType(exceptionLocal.type, tag.type.inputs[0]);
          final stackTraceLocal = gen.getLocal(instr.inputDefAt(1));
          b.local_get(stackTraceLocal);
          gen.convertType(stackTraceLocal.type, tag.type.inputs[1]);
          b.throw_(tag);
        }
      default:
        throw UnimplementedError('Throw ${instr.kind}');
    }
  }

  /// Emits code to throw Dart exception [operand] (with current stack trace).
  void emitThrowException(Definition operand);

  @override
  @nonVirtual
  void visitUnreachable(Unreachable instr) {
    b.unreachable();
  }
}
