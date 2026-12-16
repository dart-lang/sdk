// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/field.dart';
import 'package:cfg/ir/global_context.dart';
import 'package:kernel/ast.dart'
    as ast
    show DartType, InterfaceType, LibraryDependency, Name;
import 'package:cfg/ir/constant_value.dart';
import 'package:cfg/ir/flow_graph.dart';
import 'package:cfg/ir/functions.dart';
import 'package:cfg/ir/local_variable.dart';
import 'package:cfg/ir/loops.dart';
import 'package:cfg/ir/simd_operations.dart';
import 'package:cfg/ir/source_position.dart';
import 'package:cfg/ir/types.dart';
import 'package:cfg/ir/use_lists.dart';
import 'package:cfg/ir/visitor.dart';
import 'package:cfg/utils/misc.dart';

/// Base class for all instructions.
abstract base class Instruction {
  /// Enclosing control-flow graph.
  final FlowGraph graph;

  /// Index in the [FlowGraph.instructions].
  final int id;

  /// Source position associated with this instruction.
  final SourcePosition sourcePosition;

  /// Explicit inputs.
  final UsesArray _inputs;

  /// Enclosing basic block.
  Block? block;

  /// Next instruction in basic block.
  Instruction? next;

  /// Previous instruction in basic block.
  Instruction? previous;

  /// Values implicitly used by this instruction
  /// e.g. for debugging and deoptimization.
  UsesArray? _implicitInputs;

  /// Create a new instruction.
  ///
  /// The newly created instruction belongs to [graph] but not linked into
  /// a basic block and uses lists.
  Instruction(this.graph, this.sourcePosition, {required int inputCount})
    : id = graph.instructions.length,
      _inputs = inputCount == 0
          ? graph.emptyUsesArray
          : UsesArray.allocate(graph, inputCount) {
    for (var i = 0; i < inputCount; ++i) {
      _inputs.at(graph, i).init(graph, this);
    }
    graph.instructions.add(this);
  }

  /// Returns true if this instruction is linked into a list of instructions
  /// in a basic block (also implies inputs are linked in their use lists).
  bool get isInGraph => block != null;

  /// Number of explicit inputs.
  int get inputCount => _inputs.getLength(graph);

  /// [Use] corresponding to an [i]-th explicit input.
  Use inputAt(int i) => _inputs.at(graph, i);

  /// [Definition] of [i]-th explicit input.
  Definition inputDefAt(int i) => inputAt(i).getDefinition(graph);

  /// Set [i]-th input to the given [value]. Can be done only once.
  void setInputAt(int i, Definition value) {
    _setInput(inputAt(i), value);
  }

  /// Replace [i]-th input with [value]. This instruction should be
  /// linked into a basic block.
  void replaceInputAt(int i, Definition value) {
    assert(isInGraph);
    removeInputFromUseList(i);
    setInputAt(i, value);
    addInputToUseList(i);
  }

  /// Reduce number of inputs to [newInputCount].
  void truncateInputs(int newInputCount) {
    _inputs.truncateTo(graph, newInputCount);
  }

  int getInputIndex(Use use) => _inputs.indexOf(graph, use);

  /// Number of implicit inputs.
  int get implicitInputCount => _implicitInputs?.getLength(graph) ?? 0;

  /// [Use] corresponding to an [i]-th implicit input.
  Use implicitInputAt(int i) => _implicitInputs!.at(graph, i);

  /// [Definition] of [i]-th implicit input.
  Definition implicitInputDefAt(int i) =>
      implicitInputAt(i).getDefinition(graph);

  int getImplicitInputIndex(Use use) => _implicitInputs!.indexOf(graph, use);

  /// Allocate [count] implicit inputs for this unlinked instruction.
  void allocateImplicitInputs(int count) {
    assert(!isInGraph);
    _allocateImplicitInputs(count);
  }

  /// Set [i]-th implicit input to the given [value]. Can be done only once.
  void setImplicitInputAt(int i, Definition value) {
    _setInput(implicitInputAt(i), value);
  }

  /// Replace [i]-th implicit input with [value]. This instruction should be
  /// linked into a basic block.
  void replaceImplicitInputAt(int i, Definition value) {
    assert(isInGraph);
    removeImplicitInputFromUseList(i);
    setImplicitInputAt(i, value);
    addImplicitInputToUseList(i);
  }

  /// Set implicit inputs of this instruction to [values].
  ///
  /// If this instruction is already linked into a basic block, replaces any
  /// existing implicit inputs and updates use lists.
  void setImplicitInputs(List<Definition> values) {
    if (isInGraph) {
      removeImplicitInputs();
    } else {
      assert(_implicitInputs == null);
    }
    final n = values.length;
    if (n == 0) return;
    _allocateImplicitInputs(n);
    for (var i = 0; i < n; ++i) {
      setImplicitInputAt(i, values[i]);
      if (isInGraph) {
        addImplicitInputToUseList(i);
      }
    }
  }

  /// Copy implicit inputs to an unlinked [other] instruction.
  void copyImplicitInputsTo(Instruction other) {
    assert(!other.isInGraph);
    final n = implicitInputCount;
    if (n == 0) return;
    other.allocateImplicitInputs(n);
    for (var i = 0; i < n; ++i) {
      other.setImplicitInputAt(i, implicitInputDefAt(i));
    }
  }

  /// Remove all implicit inputs and unlink them from use lists.
  void removeImplicitInputs() {
    assert(isInGraph);
    for (int i = 0, n = implicitInputCount; i < n; ++i) {
      removeImplicitInputFromUseList(i);
    }
    _implicitInputs = null;
  }

  void _allocateImplicitInputs(int count) {
    assert(this is! Phi && this is! Block);
    assert(_implicitInputs == null);
    assert(count > 0);
    final array = UsesArray.allocate(graph, count);
    for (var i = 0; i < count; ++i) {
      array.at(graph, i).init(graph, this);
    }
    _implicitInputs = array;
  }

  void _setInput(Use input, Definition value) {
    assert(input.getNext(graph) == Use.Null);
    assert(input.getPrevious(graph) == Use.Null);
    input.setDefinition(graph, value);
  }

  /// Link this instruction to the [next] instruction in basic block.
  void linkTo(Instruction next) {
    assert(!identical(this, next));
    this.next = next;
    next.previous = this;
    next.block = this.block;
  }

  /// Add [inputIndex]-th input to use list of its definition.
  ///
  /// This is a low-level operation which is rarely needed.
  /// Prefer using [appendInstruction] or [insertAfter].
  void addInputToUseList(int inputIndex) {
    _addToUseList(inputAt(inputIndex), isImplicit: false);
  }

  /// Add [inputIndex]-th implicit input to implicit use list of its definition.
  ///
  /// This is a low-level operation which is rarely needed.
  /// Prefer using [appendInstruction] or [insertAfter].
  void addImplicitInputToUseList(int inputIndex) {
    _addToUseList(implicitInputAt(inputIndex), isImplicit: true);
  }

  void _addToUseList(Use input, {required bool isImplicit}) {
    assert(input.getNext(graph) == Use.Null);
    assert(input.getPrevious(graph) == Use.Null);
    final def = input.getDefinition(graph);
    final nextUse = isImplicit ? def._implicitUses : def._inputUses;
    if (nextUse != Use.Null) {
      assert(nextUse.getPrevious(graph) == Use.Null);
      input.setNext(graph, nextUse);
      nextUse.setPrevious(graph, input);
    }
    if (isImplicit) {
      def._implicitUses = input;
    } else {
      def._inputUses = input;
    }
  }

  void _addInputsToUseLists() {
    for (int i = 0, n = inputCount; i < n; ++i) {
      addInputToUseList(i);
    }
    for (int i = 0, n = implicitInputCount; i < n; ++i) {
      addImplicitInputToUseList(i);
    }
  }

  /// Remove [inputIndex]-th input from use list of its definition.
  ///
  /// This is a low-level operation which is rarely needed.
  /// Prefer using [replaceInputAt] or [removeFromGraph].
  void removeInputFromUseList(int inputIndex) {
    _removeFromUseList(inputAt(inputIndex), isImplicit: false);
  }

  /// Remove [inputIndex]-th implicit input from implicit use list of its
  /// definition.
  ///
  /// This is a low-level operation which is rarely needed.
  /// Prefer using [replaceImplicitInputAt], [removeImplicitInputs], or
  /// [removeFromGraph].
  void removeImplicitInputFromUseList(int inputIndex) {
    _removeFromUseList(implicitInputAt(inputIndex), isImplicit: true);
  }

  void _removeFromUseList(Use input, {required bool isImplicit}) {
    assert(input.getInstruction(graph) == this);
    final nextUse = input.getNext(graph);
    final prevUse = input.getPrevious(graph);
    if (prevUse == Use.Null) {
      final def = input.getDefinition(graph);
      if (isImplicit) {
        assert(def._implicitUses == input);
        def._implicitUses = nextUse;
      } else {
        assert(def._inputUses == input);
        def._inputUses = nextUse;
      }
    } else {
      prevUse.setNext(graph, nextUse);
    }
    if (nextUse != Use.Null) {
      nextUse.setPrevious(graph, prevUse);
    }
    input.setNext(graph, Use.Null);
    input.setPrevious(graph, Use.Null);
  }

  /// Remove all inputs from their use lists.
  void removeInputsFromUseLists() {
    for (int i = 0, n = inputCount; i < n; ++i) {
      removeInputFromUseList(i);
    }
    for (int i = 0, n = implicitInputCount; i < n; ++i) {
      removeImplicitInputFromUseList(i);
    }
  }

  /// Append an unlinked [instr] after this instruction,
  /// which should be the last instruction appended into basic block.
  ///
  /// Also, add all inputs of [instr] to their use lists.
  void appendInstruction(Instruction instr) {
    assert(isInGraph);
    assert(!instr.isInGraph);
    assert(this.next == null);
    assert(this.block!.lastInstruction == this);
    assert(instr.next == null);
    assert(instr.previous == null);
    assert(instr.block == null);
    linkTo(instr);
    instr._addInputsToUseLists();
    block!.lastInstruction = instr;
  }

  /// Insert this instruction between [previous] and [previous.next].
  /// (which should be linked into a basic block).
  ///
  /// If [addInputsToUseLists], then also add all inputs to their use lists.
  void insertAfter(Instruction previous, {bool addInputsToUseLists = true}) {
    assert(previous.isInGraph);
    assert(!isInGraph);
    final next = previous.next!;
    assert(previous.block != null);
    assert(this.next == null);
    assert(this.previous == null);
    assert(this.block == null);

    this.previous = previous;
    this.next = next;
    this.block = previous.block;
    next.previous = this;
    previous.next = this;

    if (addInputsToUseLists) {
      _addInputsToUseLists();
    }
  }

  /// Insert this instruction between [next.previous] and [next].
  /// (which should be linked into a basic block).
  ///
  /// If [addInputsToUseLists], then also add all inputs to their use lists.
  void insertBefore(Instruction next, {bool addInputsToUseLists = true}) {
    assert(next.isInGraph);
    insertAfter(next.previous!, addInputsToUseLists: addInputsToUseLists);
  }

  /// Unlink this instruction from its basic block and use lists.
  void removeFromGraph() {
    assert(isInGraph);
    assert(block != null);
    assert(this != block);

    removeInputsFromUseLists();
    final next = this.next;
    final previous = this.previous!;
    previous.next = next;
    if (next != null) {
      next.previous = previous;
    } else {
      assert(this is ControlFlowInstruction);
      assert(this == block!.lastInstruction);
      block!.lastInstruction = previous;
    }
    this.next = null;
    this.previous = null;
    this.block = null;
    assert(!isInGraph);
  }

  /// Whether this instruction can potentially throw a Dart exception.
  bool get canThrow;

  /// Whether this instruction can have any visible side-effects.
  bool get hasSideEffects;

  /// Whether this instruction can be removed if its result is not used.
  ///
  /// Note that instructions which do not yield a value (non-[Definition]s)
  /// never have uses, so they can be removed unconditionally if this
  /// getter returns true. Such instructions usually exist only for their
  /// effects and should override [canBeEliminated] to return false
  /// unless they are covered by [canThrow] or [hasSideEffects].
  bool get canBeEliminated => !(canThrow || hasSideEffects);

  /// Returns true if this instruction is idempotent (i.e. repeating this
  /// instruction with the same inputs does not have any effects after
  /// executing it once), and it is a subject to value numbering.
  bool get isIdempotent => false;

  /// Returns true if extra instruction attributes are equal.
  /// Used only for idempotent instructions of the same type.
  bool attributesEqual(Instruction other) =>
      throw 'Not implemented for ${runtimeType}';

  /// Return true if [other] dominates this instruction, i.e. every path from
  /// graph entry to this instruction goes through [other].
  bool isDominatedBy(Instruction other) =>
      graph.dominators.isDominatedBy(this, other);

  R accept<R>(InstructionVisitor<R> v);
}

/// Trait of instructions which can potentially throw Dart exceptions.
base mixin CanThrow on Instruction {
  bool get canThrow => true;
}

/// Trait of instructions which cannot throw Dart exceptions.
base mixin NoThrow on Instruction {
  bool get canThrow => false;
}

/// Trait of instructions which can have visible side-effects.
base mixin HasSideEffects on Instruction {
  bool get hasSideEffects => true;
}

/// Trait of instructions which do not have any side-effects.
base mixin Pure on Instruction {
  bool get hasSideEffects => false;
}

/// Trait of idempotent instructions.
base mixin Idempotent on Instruction {
  bool get isIdempotent => true;
}

/// Base class for instructions which yield a value.
abstract base class Definition extends Instruction {
  Use _inputUses = Use.Null;
  Use _implicitUses = Use.Null;

  Definition(super.graph, super.sourcePosition, {required super.inputCount});

  UsesIterable get inputUses => UsesIterable(graph, _inputUses);
  UsesIterable get implicitUses => UsesIterable(graph, _implicitUses);

  bool get hasInputUses => _inputUses != Use.Null;
  bool get hasImplicitUses => _implicitUses != Use.Null;
  bool get hasUses => hasInputUses || hasImplicitUses;

  /// Replace all uses of this instruction with [other].
  void replaceUsesWith(Definition other) {
    if (hasInputUses) {
      Use last = Use.Null;
      for (final use in inputUses) {
        use.setDefinition(graph, other);
        last = use;
      }
      final tail = other._inputUses;
      last.setNext(graph, tail);
      if (tail != Use.Null) {
        tail.setPrevious(graph, last);
      }
      other._inputUses = this._inputUses;
      this._inputUses = Use.Null;
    }
    if (hasImplicitUses) {
      Use last = Use.Null;
      for (final use in implicitUses) {
        use.setDefinition(graph, other);
        last = use;
      }
      final tail = other._implicitUses;
      last.setNext(graph, tail);
      if (tail != Use.Null) {
        tail.setPrevious(graph, last);
      }
      other._implicitUses = this._implicitUses;
      this._implicitUses = Use.Null;
    }
  }

  /// Result type of this instruction.
  CType get type;

  /// Whether this instruction can yield a `null` value.
  bool get canBeNull => type.canBeNull;

  /// Whether this instruction can yield a zero value.
  bool get canBeZero => true;

  /// Whether this instruction can yield a negative value.
  bool get canBeNegative => true;

  /// Returns the only instruction which uses result of this instruction as
  /// an explicit input.
  ///
  /// Returns `null` if there are no or multiple uses.
  Instruction? get singleUser {
    if (hasInputUses && !hasImplicitUses) {
      final use = _inputUses;
      if (use.getNext(graph) == Use.Null) {
        return use.getInstruction(graph);
      }
    }
    return null;
  }
}

/// Forward iterator over instructions in the block.
final class _InstructionsIterator implements Iterator<Instruction> {
  Instruction? _current;
  Instruction? _next;

  _InstructionsIterator(this._next);

  @override
  bool moveNext() {
    _current = _next;
    _next = _current?.next;
    return (_current != null);
  }

  @override
  Instruction get current => _current!;
}

/// Backwards iterator over instructions in the block.
final class _ReverseInstructionsIterator implements Iterator<Instruction> {
  Instruction? _current;
  Instruction _previous;

  _ReverseInstructionsIterator(this._previous);

  @override
  bool moveNext() {
    final instr = _previous.previous;
    if (instr == null) {
      assert(_previous is Block);
      _current = null;
      return false;
    } else {
      _current = _previous;
      _previous = instr;
      return true;
    }
  }

  @override
  Instruction get current => _current!;
}

/// Iterable for backwards iteration of instructions in the block.
final class _ReverseInstructionsIterable extends Iterable<Instruction> {
  final Block _block;

  _ReverseInstructionsIterable(this._block);

  @override
  Iterator<Instruction> get iterator =>
      _ReverseInstructionsIterator(_block.lastInstruction);
}

/// Basic block.
abstract base class Block extends Instruction
    with NoThrow, Pure, Iterable<Instruction> {
  final List<Block> predecessors = [];
  final List<Block> successors = [];
  late Instruction lastInstruction;
  CatchBlock? exceptionHandler;

  int preorderNumber = -1;
  int postorderNumber = -1;

  Block(super.graph, super.sourcePosition) : super(inputCount: 0) {
    this.block = this;
    this.lastInstruction = this;
  }

  Block? get dominator {
    int idom = graph.dominators.idom[preorderNumber];
    return (idom < 0) ? null : graph.preorder[idom];
  }

  List<Block> get dominatedBlocks => graph.dominators.dominated[preorderNumber];

  Loop? get loop => graph.loops[this];

  int get loopDepth => loop?.depth ?? 0;

  bool get isLoopHeader => loop?.header == this;

  /// Replace [oldPredecessor] with [newPredecessor].
  void replacePredecessor(Block oldPredecessor, Block newPredecessor) {
    final predecessors = this.predecessors;
    for (int i = 0, n = predecessors.length; i < n; ++i) {
      if (predecessors[i] == oldPredecessor) {
        predecessors[i] = newPredecessor;
      }
    }
  }

  /// Remove all instructions from this block.
  void clearInstructions() {
    for (final instr in this) {
      instr.removeFromGraph();
    }
  }

  /// Iterate over instructions in the block from the first to the last.
  /// Iteration is robust wrt removal of the current instruction.
  @override
  Iterator<Instruction> get iterator => _InstructionsIterator(next);

  /// Iterate over instructions in the block from the last to the first.
  /// Iteration is robust wrt removal of the current instruction.
  Iterable<Instruction> get reversed => _ReverseInstructionsIterable(this);

  @override
  bool get canBeEliminated => false;
}

/// The entry block in the [FlowGraph].
///
/// Contains all [Constant] instructions and [Parameter] instructions
/// corresponding to the function parameters.
final class EntryBlock extends Block {
  EntryBlock(super.graph, super.sourcePosition);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitEntryBlock(this);
}

/// Iterator over [Phi] instructions in the [JoinBlock].
final class _PhiIterator implements Iterator<Phi> {
  Phi? _current;
  Phi? _next;

  _PhiIterator(JoinBlock block) {
    final nextInstruction = block.next;
    _next = (nextInstruction is Phi) ? nextInstruction : null;
  }

  @override
  bool moveNext() {
    _current = _next;
    final nextInstruction = _current?.next;
    _next = (nextInstruction is Phi) ? nextInstruction : null;
    return (_current != null);
  }

  @override
  Phi get current => _current!;
}

/// Iterable over [Phi] instructions in the [JoinBlock].
final class _PhiIterable(final JoinBlock _block) extends Iterable<Phi> {
  @override
  Iterator<Phi> get iterator => _PhiIterator(_block);
}

/// Basic block which can have multiple predecessors.
///
/// May contain [Phi] instructions in the beginning of the block.
final class JoinBlock extends Block {
  JoinBlock(super.graph, super.sourcePosition);

  Iterable<Phi> get phis => _PhiIterable(this);

  bool get hasPhis => next is Phi;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitJoinBlock(this);
}

/// Target block of a branch.
final class TargetBlock extends Block {
  TargetBlock(super.graph, super.sourcePosition);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitTargetBlock(this);
}

/// Exception handler block.
///
/// May contain [Parameter] instructions in the beginning of the block
/// to represent incoming values of local variables, exception object and
/// stack trace.
final class CatchBlock extends Block {
  final List<ast.DartType> guardTypes;
  final bool isSynthetic;

  CatchBlock(
    super.graph,
    super.sourcePosition,
    this.guardTypes, {
    required this.isSynthetic,
  });

  /// Returns the [Parameter] of this catch block corresponding to
  /// [variable], or null if there is no such parameter.
  Parameter? findParameter(LocalVariable variable) {
    for (final instr in this) {
      if (instr is! Parameter) return null;
      if (instr.variable == variable) return instr;
    }
    return null;
  }

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitCatchBlock(this);
}

/// Trait of instructions which can end basic block.
base mixin ControlFlowInstruction on Instruction {
  @override
  bool get canBeEliminated => false;
}

/// Unconditional jump to the sole successor of this basic block.
final class Goto extends Instruction
    with NoThrow, Pure, ControlFlowInstruction {
  Goto(super.graph, super.sourcePosition) : super(inputCount: 0);

  Block get target => block!.successors.single;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitGoto(this);
}

/// Conditional branch to either true of false successors of this basic block.
final class Branch extends Instruction
    with NoThrow, Pure, ControlFlowInstruction {
  Branch(super.graph, super.sourcePosition, Definition condition)
    : super(inputCount: 1) {
    setInputAt(0, condition);
  }

  Definition get condition => inputDefAt(0);
  TargetBlock get trueSuccessor => block!.successors[0] as TargetBlock;
  TargetBlock get falseSuccessor => block!.successors[1] as TargetBlock;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitBranch(this);
}

/// Unconditional jump to the try block body (the first succesor of this
/// basic block). The second successor of this basic block is a catch block.
final class TryEntry extends Instruction
    with NoThrow, Pure, ControlFlowInstruction {
  TryEntry(super.graph, super.sourcePosition) : super(inputCount: 0);

  TargetBlock get tryBody => block!.successors[0] as TargetBlock;
  CatchBlock get catchBlock => block!.successors[1] as CatchBlock;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitTryEntry(this);
}

/// The result of instruction `v = Phi(v[0],...,v[N-1])` is `v[i]` when
/// control is transferred from the i-th predecessor block.
///
/// Number of inputs always matches number of predecessor blocks.
final class Phi extends Definition with NoThrow, Pure {
  /// Local variable for which this [Phi] was originally created.
  final LocalVariable variable;

  Phi(
    super.graph,
    super.sourcePosition,
    this.variable, {
    required super.inputCount,
  });

  @override
  CType get type => variable.type;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitPhi(this);
}

/// Return value from the current function.
final class Return extends Instruction
    with NoThrow, Pure, ControlFlowInstruction {
  Return(super.graph, super.sourcePosition, Definition value)
    : super(inputCount: 1) {
    setInputAt(0, value);
  }

  Definition get value => inputDefAt(0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitReturn(this);
}

/// A point in the control flow which should not be reachable at runtime.
final class Unreachable extends Instruction
    with NoThrow, Pure, ControlFlowInstruction {
  /// Message which could be displayed if this instruction is reached.
  final String message;
  Unreachable(super.graph, super.sourcePosition, this.message)
    : super(inputCount: 0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitUnreachable(this);
}

enum ComparisonOpcode(final String token) {
  // Simple object pointer equality.
  equal('=='),
  notEqual('!='),
  // identical with special cases for num.
  identical('==='),
  notIdentical('!=='),
  // int comparisons.
  intEqual('int =='),
  intNotEqual('int !='),
  intLess('int <'),
  intLessOrEqual('int <='),
  intGreater('int >'),
  intGreaterOrEqual('int >='),
  // int bitwise tests
  intTestIsZero('int & == 0'),
  intTestIsNotZero('int & != 0'),
  // double comparisons.
  doubleEqual('double =='),
  doubleNotEqual('double !='),
  doubleLess('double <'),
  doubleLessOrEqual('double <='),
  doubleGreater('double >'),
  doubleGreaterOrEqual('double >=');

  bool get isIntComparison => switch (this) {
    intEqual ||
    intNotEqual ||
    intLess ||
    intLessOrEqual ||
    intGreater ||
    intGreaterOrEqual ||
    intTestIsZero ||
    intTestIsNotZero => true,
    _ => false,
  };

  bool get isDoubleComparison => switch (this) {
    doubleEqual ||
    doubleNotEqual ||
    doubleLess ||
    doubleLessOrEqual ||
    doubleGreater ||
    doubleGreaterOrEqual => true,
    _ => false,
  };

  /// The opcode for an equivalent comparison with the operands swapped.
  ///
  /// For example, `a < b` is equivalent to `b > a`,
  /// so [intLess] becomes [intGreater].
  /// Symmetric opcodes, such as those for equality,
  /// stay the same when swapped.
  ///
  /// Swapping preserves the comparison's result and strictness,
  /// unlike [negate], which inverts the result.
  ComparisonOpcode get swapped => switch (this) {
    equal ||
    notEqual ||
    identical ||
    notIdentical ||
    intEqual ||
    intNotEqual ||
    intTestIsZero ||
    intTestIsNotZero ||
    doubleEqual ||
    doubleNotEqual => this,
    intLess => intGreater,
    intLessOrEqual => intGreaterOrEqual,
    intGreater => intLess,
    intGreaterOrEqual => intLessOrEqual,
    doubleLess => doubleGreater,
    doubleLessOrEqual => doubleGreaterOrEqual,
    doubleGreater => doubleLess,
    doubleGreaterOrEqual => doubleLessOrEqual,
  };

  bool get canBeNegated => switch (this) {
    doubleLess ||
    doubleLessOrEqual ||
    doubleGreater ||
    doubleGreaterOrEqual => false,
    _ => true,
  };

  ComparisonOpcode negate() => switch (this) {
    equal => notEqual,
    notEqual => equal,
    identical => notIdentical,
    notIdentical => identical,
    intEqual => intNotEqual,
    intNotEqual => intEqual,
    intLess => intGreaterOrEqual,
    intLessOrEqual => intGreater,
    intGreater => intLessOrEqual,
    intGreaterOrEqual => intLess,
    intTestIsZero => intTestIsNotZero,
    intTestIsNotZero => intTestIsZero,
    doubleEqual => doubleNotEqual,
    doubleNotEqual => doubleEqual,
    doubleLess ||
    doubleLessOrEqual ||
    doubleGreater ||
    doubleGreaterOrEqual => throw '${token} cannot be negated',
  };
}

/// Compare two operands.
final class Comparison extends Definition with NoThrow, Pure, Idempotent {
  ComparisonOpcode op;

  Comparison(
    super.graph,
    super.sourcePosition,
    this.op,
    Definition left,
    Definition right,
  ) : super(inputCount: 2) {
    setInputAt(0, left);
    setInputAt(1, right);
  }

  Definition get left => inputDefAt(0);
  Definition get right => inputDefAt(1);

  @override
  CType get type => const BoolType();

  @override
  bool attributesEqual(covariant Comparison other) => op == other.op;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitComparison(this);
}

/// Instruction representing a constant value.
///
/// Should not be created directly, use [FlowGraph.getConstant] instead.
final class Constant extends Definition with NoThrow, Pure {
  final ConstantValue value;

  Constant(FlowGraph graph, this.value)
    : super(graph, noPosition, inputCount: 0);

  @override
  bool get canBeNull => value.isNull;

  @override
  bool get canBeZero => value.isZero;

  @override
  bool get canBeNegative => value.isNegative;

  @override
  CType get type => value.type;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitConstant(this);
}

/// Base class for various calls.
abstract base class CallInstruction extends Definition
    with CanThrow, HasSideEffects {
  final ArgumentsShape argumentsShape;

  CallInstruction(
    super.graph,
    super.sourcePosition, {
    required super.inputCount,
    required this.argumentsShape,
  }) {
    assert(
      inputCount ==
          ((argumentsShape.types > 0) ? 1 : 0) +
              argumentsShape.positional +
              argumentsShape.named.length,
    );
  }

  bool get hasTypeArguments => argumentsShape.types > 0;
  Definition? get typeArguments => hasTypeArguments ? inputDefAt(0) : null;
}

/// Direct call of the target function.
final class DirectCall extends CallInstruction {
  final CFunction target;

  @override
  final CType type;

  DirectCall(
    super.graph,
    super.sourcePosition,
    this.target,
    this.type, {
    required super.inputCount,
    required super.argumentsShape,
  });

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitDirectCall(this);
}

/// Interface call via given interface target.
final class InterfaceCall extends CallInstruction {
  final CFunction interfaceTarget;

  @override
  final CType type;

  InterfaceCall(
    super.graph,
    super.sourcePosition,
    this.interfaceTarget,
    this.type, {
    required super.inputCount,
    required super.argumentsShape,
  }) : assert(argumentsShape.positional > 0);

  Definition get receiver => inputDefAt(hasTypeArguments ? 1 : 0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitInterfaceCall(this);
}

/// Call closure function using the given closure instance.
final class ClosureCall extends CallInstruction {
  @override
  final CType type;

  ClosureCall(
    super.graph,
    super.sourcePosition,
    this.type, {
    required super.inputCount,
    required super.argumentsShape,
  }) : assert(argumentsShape.positional > 0);

  Definition get closure => inputDefAt(hasTypeArguments ? 1 : 0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitClosureCall(this);
}

enum DynamicCallKind { method, getter, setter }

/// Dynamic call via given selector.
final class DynamicCall extends CallInstruction {
  final ast.Name selector;
  final DynamicCallKind kind;

  DynamicCall(
    super.graph,
    super.sourcePosition,
    this.selector,
    this.kind, {
    required super.inputCount,
    required super.argumentsShape,
  }) : assert(argumentsShape.positional > 0);

  Definition get receiver => inputDefAt(hasTypeArguments ? 1 : 0);

  @override
  CType get type => const TopType();

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitDynamicCall(this);
}

/// Parameter of a function or a catch block.
final class Parameter extends Definition with NoThrow, Pure {
  final LocalVariable variable;

  Parameter(super.graph, super.sourcePosition, this.variable)
    : super(inputCount: 0);

  bool get isFunctionParameter => block is EntryBlock;
  bool get isCatchParameter => block is CatchBlock;

  /// Whether this is a catch block parameter which holds the value of
  /// a local variable (as opposed to the exception object and stack trace).
  /// Values of such parameters are provided by [ExceptionalInput]
  /// instructions.
  bool get hasExceptionalInputs =>
      isCatchParameter &&
      !variable.isExceptionVariable &&
      !variable.isStackTraceVariable;

  @override
  CType get type => (isFunctionParameter && variable.isCovariant)
      ? const TopType()
      : variable.type;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitParameter(this);
}

/// Loads value from the local variable.
///
/// [LoadLocal] instructions are only used before
/// IR is converted to SSA form.
final class LoadLocal extends Definition with NoThrow, Pure {
  final LocalVariable variable;

  LoadLocal(super.graph, super.sourcePosition, this.variable)
    : super(inputCount: 0);

  @override
  CType get type => variable.type;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitLoadLocal(this);
}

/// Store value to the local variable.
///
/// [StoreLocal] instructions are only used before
/// IR is converted to SSA form.
final class StoreLocal extends Instruction with NoThrow, HasSideEffects {
  final LocalVariable variable;

  StoreLocal(super.graph, super.sourcePosition, this.variable, Definition value)
    : super(inputCount: 1) {
    setInputAt(0, value);
  }

  Definition get value => inputDefAt(0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitStoreLocal(this);
}

/// Save [value] of the local [variable] for the exception handlers.
///
/// Each local variable which is assigned inside a try block and is live
/// at the entry of the corresponding catch block has a dedicated slot
/// holding the current value of the variable for exception handlers.
/// The slot is shared by all [ExceptionalInput] instructions and all
/// catch block [Parameter]s of the same [variable].
///
/// [ExceptionalInput] instructions are created when converting the flow graph
/// to SSA form. They are inserted into try blocks at assignments to
/// [variable] and at the beginning of try blocks (to save the value of
/// [variable] incoming into the try block). Each [ExceptionalInput]
/// is located in a block with an exception handler.
///
/// The value of a catch block [Parameter] corresponding to [variable] is
/// the value saved by the last [ExceptionalInput] (or the value of
/// a catch block [Parameter] of a nested try block) executed before the
/// exception was thrown.
final class ExceptionalInput extends Instruction with NoThrow, HasSideEffects {
  final LocalVariable variable;

  ExceptionalInput(
    super.graph,
    super.sourcePosition,
    this.variable,
    Definition value,
  ) : super(inputCount: 1) {
    setInputAt(0, value);
  }

  Definition get value => inputDefAt(0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitExceptionalInput(this);
}

/// Load value from a field.
///
/// Check if field is initialized if [checkInitialized].
/// If it is not, then either call initializer or throw exception.
abstract base class LoadField extends Definition {
  final CField field;
  bool checkInitialized;

  LoadField(
    super.graph,
    super.sourcePosition,
    this.field, {
    required super.inputCount,
    required this.checkInitialized,
  });

  @override
  bool get canThrow => checkInitialized;

  @override
  bool get hasSideEffects => checkInitialized && field.hasInitializer;

  @override
  bool get isIdempotent => field.isFinal;

  @override
  bool attributesEqual(covariant LoadField other) =>
      // 'checkInitialized' is not taken into account as checked and unchecked loads
      // of the same field are congruent wrt value numbering.
      this.field == other.field;

  @override
  CType get type => field.type;
}

/// Store value to a field.
///
/// For late final fields, check if field is not initialized if [checkNotInitialized].
/// If it is already initialized, then throw exception.
abstract base class StoreField extends Instruction with HasSideEffects {
  final CField field;
  bool checkNotInitialized;

  StoreField(
    super.graph,
    super.sourcePosition,
    this.field, {
    required super.inputCount,
    required this.checkNotInitialized,
  }) {
    assert((field.isLate && field.isFinal) || !checkNotInitialized);
  }

  @override
  bool get canThrow => checkNotInitialized;
}

/// Load value from an instance field.
///
/// For late fields, check if field is initialized if [checkInitialized].
/// If it is not, then either call initializer or throw exception.
final class LoadInstanceField extends LoadField {
  @override
  final CType type;

  LoadInstanceField(
    super.graph,
    super.sourcePosition,
    super.field,
    Definition object, {
    bool checkInitialized = false,
    CType? type,
  }) : type = type ?? field.type,
       super(inputCount: 1, checkInitialized: checkInitialized) {
    assert(field.isLate || !checkInitialized);
    setInputAt(0, object);
  }

  Definition get object => inputDefAt(0);

  @override
  bool attributesEqual(covariant LoadInstanceField other) =>
      super.attributesEqual(other) && this.type == other.type;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitLoadInstanceField(this);
}

/// Store value to an instance field.
///
/// For late final fields, check if field is not initialized if [checkNotInitialized].
/// If it is already initialized, then throw exception.
final class StoreInstanceField extends StoreField {
  StoreInstanceField(
    super.graph,
    super.sourcePosition,
    super.field,
    Definition object,
    Definition value, {
    bool checkNotInitialized = false,
  }) : super(inputCount: 2, checkNotInitialized: checkNotInitialized) {
    setInputAt(0, object);
    setInputAt(1, value);
  }

  Definition get object => inputDefAt(0);
  Definition get value => inputDefAt(1);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitStoreInstanceField(this);
}

/// Load value from a static field.
///
/// Check if field is initialized if [checkInitialized].
/// If it is not, then either call initializer or throw exception.
final class LoadStaticField extends LoadField {
  LoadStaticField(
    super.graph,
    super.sourcePosition,
    super.field, {
    bool checkInitialized = false,
  }) : super(inputCount: 0, checkInitialized: checkInitialized);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitLoadStaticField(this);
}

/// Store value to a static field.
///
/// For late final fields, check if field is not initialized if [checkNotInitialized].
/// If it is already initialized, then throw exception.
final class StoreStaticField extends StoreField {
  StoreStaticField(
    super.graph,
    super.sourcePosition,
    super.field,
    Definition value, {
    bool checkNotInitialized = false,
  }) : super(inputCount: 1, checkNotInitialized: checkNotInitialized) {
    setInputAt(0, value);
  }

  Definition get value => inputDefAt(0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitStoreStaticField(this);
}

/// Array is a sequence of elements of known size and type, such as typed data, String or a built-in List.
enum ArrayKind {
  // Built-in fixed-length List.
  fixedLengthList,
  // Record objects (elements are record fields).
  record,
  // String objects with 1-byte and 2-byte characters.
  oneByteString,
  twoByteString,
  // Typed data lists holding their elements.
  int8List,
  uint8List,
  uint8ClampedList,
  int16List,
  uint16List,
  int32List,
  uint32List,
  int64List,
  uint64List,
  float32List,
  float64List,
  float32x4List,
  float64x2List,
  int32x4List,
  // Typed data list views reference elements through indirection.
  // On the VM this also includes external typed data lists.
  int8ListView,
  uint8ListView,
  uint8ClampedListView,
  int16ListView,
  uint16ListView,
  int32ListView,
  uint32ListView,
  int64ListView,
  uint64ListView,
  float32ListView,
  float64ListView,
  float32x4ListView,
  float64x2ListView,
  int32x4ListView,
  // ByteData provides access to elements of different types via byte offsets.
  int8ByteData,
  uint8ByteData,
  int16ByteData,
  uint16ByteData,
  int32ByteData,
  uint32ByteData,
  int64ByteData,
  uint64ByteData,
  float32ByteData,
  float64ByteData,
  float32x4ByteData,
  float64x2ByteData,
  int32x4ByteData,
}

/// Load value from an array element.
///
/// [LoadArrayElement] assumes index was already checked to be within
/// array bounds, e.g. via [IndexCheck].
final class LoadArrayElement extends Definition with NoThrow, Pure {
  final ArrayKind kind;

  @override
  final CType type;

  LoadArrayElement(
    super.graph,
    super.sourcePosition,
    this.kind,
    this.type,
    Definition array,
    Definition index,
  ) : super(inputCount: 2) {
    setInputAt(0, array);
    setInputAt(1, index);
  }

  Definition get array => inputDefAt(0);
  Definition get index => inputDefAt(1);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitLoadArrayElement(this);
}

/// Store value to an array element.
///
/// [StoreArrayElement] assumes index was already checked to be within
/// array bounds, e.g. via [IndexCheck].
final class StoreArrayElement extends Instruction with NoThrow, HasSideEffects {
  final ArrayKind kind;

  StoreArrayElement(
    super.graph,
    super.sourcePosition,
    this.kind,
    Definition array,
    Definition index,
    Definition value,
  ) : super(inputCount: 3) {
    setInputAt(0, array);
    setInputAt(1, index);
    setInputAt(2, value);
  }

  Definition get array => inputDefAt(0);
  Definition get index => inputDefAt(1);
  Definition get value => inputDefAt(2);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitStoreArrayElement(this);
}

/// Kinds of exceptions thrown via [Throw].
enum ThrowKind {
  // Throw given exception object.
  exception,
  // Rethrow given exception object with a given stack trace.
  rethrowException,

  /// Throw LateError when local variable has not been initialized.
  lateLocalNotInitialized,
  // Throw LateError when local variable has already been initialized.
  lateLocalAlreadyInitialized,
  // Throw LateError when local variable has been assigned during initialization.
  lateLocalAssignedDuringInitialization,
  // Throw AssertionError when assert statement fails.
  assertionError,
}

/// Throw exception, either using provided exception object or
/// one of the standard errors. Also takes optional stack trace
/// input to rethrow exception object without collecting a new stack trace.
final class Throw extends Instruction
    with CanThrow, HasSideEffects, ControlFlowInstruction {
  final ThrowKind kind;

  Throw(
    super.graph,
    super.sourcePosition,
    this.kind, {
    required super.inputCount,
  }) {
    assert(
      inputCount ==
          switch (kind) {
            .exception => 1, // Exception object.
            .rethrowException => 2, // Exception object and stack trace.
            .lateLocalNotInitialized ||
            .lateLocalAlreadyInitialized ||
            .lateLocalAssignedDuringInitialization => 1, // Variable name.
            .assertionError =>
              5, // Condition source, source URI, line, column, message.
          },
    );
  }

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitThrow(this);
}

/// Checks that input object is not null. Throws TypeError if object is null.
final class NullCheck extends Definition with CanThrow, Pure, Idempotent {
  @override
  late final CType type = operand.type.toNonNullableType;

  NullCheck(super.graph, super.sourcePosition, Definition object)
    : super(inputCount: 1) {
    setInputAt(0, object);
  }

  Definition get operand => inputDefAt(0);

  @override
  bool attributesEqual(covariant NullCheck other) => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitNullCheck(this);
}

/// Checks that 0 <= index < length. Throws RangeError if index is out of bounds.
final class IndexCheck extends Definition with CanThrow, Pure, Idempotent {
  IndexCheck(
    super.graph,
    super.sourcePosition,
    Definition index,
    Definition length,
  ) : super(inputCount: 2) {
    setInputAt(0, index);
    setInputAt(1, length);
  }

  Definition get index => inputDefAt(0);
  Definition get length => inputDefAt(1);

  @override
  CType get type => const IntType();

  @override
  bool attributesEqual(covariant IndexCheck other) => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitIndexCheck(this);
}

// Checks that a [type] is subtype of a [bound].
//
// Throws TypeError if relationship doesn't hold.
// Inputs to this instructions are type parameters needed for type
// instantiation.
final class SubtypeCheck extends Instruction with CanThrow, Pure, Idempotent {
  final CType type;
  final CType bound;
  final String name;

  SubtypeCheck(
    super.graph,
    super.sourcePosition,
    this.type,
    this.bound,
    this.name, {
    required super.inputCount,
  }) : assert(inputCount > 0);

  @override
  bool attributesEqual(covariant SubtypeCheck other) =>
      type == other.type && bound == other.bound && name == other.name;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitSubtypeCheck(this);
}

enum TypeParametersKind {
  /// All type parameters of the current function and all enclosing functions.
  functionTypeParameters,

  /// All type parameters of the current class.
  classTypeParameters,
  // Add kinds for a single function/class type parameter.
}

/// Represents collection of type parameters.
/// Can be used as inputs in [TypeCast], [TypeTest], [TypeArguments] and
/// [TypeLiteral] instructions.
final class TypeParameters extends Definition with NoThrow, Pure {
  final TypeParametersKind kind;

  TypeParameters(
    super.graph,
    super.sourcePosition,
    this.kind, {
    required super.inputCount,
  }) : assert(inputCount > 0);

  @override
  CType get type => const TypeParametersType();

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitTypeParameters(this);
}

/// Casts input object to the given type.
///
/// Checked casts throw TypeError if object is not assignable to the given type.
final class TypeCast extends Definition with CanThrow, Pure, Idempotent {
  /// Target type for the type cast.
  final CType testedType;

  /// Whether this type cast involves check at runtime.
  bool isChecked;

  TypeCast(
    super.graph,
    super.sourcePosition,
    Definition object,
    this.testedType, {
    required super.inputCount,
    this.isChecked = true,
  }) {
    assert(inputCount > 0);
    setInputAt(0, object);
  }

  Definition get operand => inputDefAt(0);

  @override
  CType get type => testedType;

  @override
  bool get canThrow => isChecked;

  @override
  bool attributesEqual(covariant TypeCast other) =>
      // 'isChecked' is not taken into account as checked and unchecked casts
      // against the same type are congruent wrt value numbering.
      testedType == other.testedType;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitTypeCast(this);
}

/// Test if input object is assignable to the given type.
final class TypeTest extends Definition with NoThrow, Pure, Idempotent {
  final CType testedType;

  TypeTest(
    super.graph,
    super.sourcePosition,
    Definition object,
    this.testedType, {
    required super.inputCount,
  }) {
    assert(inputCount > 0);
    setInputAt(0, object);
  }

  Definition get operand => inputDefAt(0);

  @override
  CType get type => const BoolType();

  @override
  bool attributesEqual(covariant TypeTest other) =>
      testedType == other.testedType;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitTypeTest(this);
}

/// Represents a list of type arguments which use type parameters and
/// passed to a call or an instance allocation.
///
/// Only used as the first input of call instructions, [AllocateObject],
/// [AllocateListLiteral], [AllocateMapLiteral], [AllocateArray],
/// [InstantiateClosure] and [EnterSuspendableFunction].
final class TypeArguments extends Definition with NoThrow, Pure, Idempotent {
  final List<ast.DartType> types;
  TypeArguments(
    super.graph,
    super.sourcePosition,
    this.types, {
    required super.inputCount,
  });

  @override
  CType get type => const TypeArgumentsType();

  @override
  bool attributesEqual(covariant TypeArguments other) =>
      listEquals(types, other.types);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitTypeArguments(this);
}

/// Represents a type literal which uses type parameters.
final class TypeLiteral extends Definition with NoThrow, Pure, Idempotent {
  final ast.DartType uninstantiatedType;
  TypeLiteral(
    super.graph,
    super.sourcePosition,
    this.uninstantiatedType, {
    required super.inputCount,
  });

  @override
  CType get type =>
      StaticType(GlobalContext.instance.coreTypes.typeNonNullableRawType);

  @override
  bool attributesEqual(covariant TypeLiteral other) =>
      this.uninstantiatedType == other.uninstantiatedType;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitTypeLiteral(this);
}

/// Allocate an instance of given type.
///
/// If type is a generic class, then [AllocateObject] takes type arguments
/// as an input.
final class AllocateObject extends Definition with CanThrow, Pure {
  @override
  final CType type;

  AllocateObject(
    super.graph,
    super.sourcePosition,
    this.type,
    Definition? typeArguments,
  ) : super(inputCount: typeArguments != null ? 1 : 0) {
    if (typeArguments != null) {
      setInputAt(0, typeArguments);
    } else {
      assert(
        (type.dartType as ast.InterfaceType).classNode.typeParameters.isEmpty,
      );
    }
  }

  bool get hasTypeArguments => inputCount > 0;
  Definition? get typeArguments => hasTypeArguments ? inputDefAt(0) : null;

  @override
  bool get canBeEliminated => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitAllocateObject(this);
}

/// Allocate a closure instance.
final class AllocateClosure extends Definition with CanThrow, Pure {
  final ClosureFunction function;
  final ClosureLayout closureLayout;

  @override
  final CType type;

  AllocateClosure(
    super.graph,
    super.sourcePosition,
    this.function,
    this.closureLayout,
    this.type,
  ) : super(inputCount: 0);

  @override
  bool get canBeEliminated => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitAllocateClosure(this);
}

/// Allocate a context instance to hold values of captured variables.
final class AllocateContext extends Definition with CanThrow, Pure {
  final int length;

  AllocateContext(super.graph, super.sourcePosition, this.length)
    : super(inputCount: 0);

  CType get type => const ContextType();

  @override
  bool get canBeEliminated => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitAllocateContext(this);
}

/// Allocate a new List literal with given type arguments and elements.
final class AllocateListLiteral extends Definition with CanThrow, Pure {
  @override
  final CType type;

  AllocateListLiteral(
    super.graph,
    super.sourcePosition,
    this.type, {
    required super.inputCount,
  }) : assert(inputCount > 0);

  Definition get typeArguments => inputDefAt(0);
  Definition elementAt(int index) => inputDefAt(index + 1);
  int get length => inputCount - 1;

  @override
  bool get canBeEliminated => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitAllocateListLiteral(this);
}

/// Allocate a new Map literal with given type arguments and key-value pairs.
final class AllocateMapLiteral extends Definition with CanThrow, Pure {
  @override
  final CType type;

  AllocateMapLiteral(
    super.graph,
    super.sourcePosition,
    this.type, {
    required super.inputCount,
  }) : assert(inputCount > 0 && inputCount.isOdd);

  Definition get typeArguments => inputDefAt(0);
  Definition keyAt(int index) => inputDefAt((index << 1) + 1);
  Definition valueAt(int index) => inputDefAt((index << 1) + 2);
  int get length => (inputCount - 1) >> 1;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitAllocateMapLiteral(this);
}

/// Allocate a new Record literal with given elements.
final class AllocateRecordLiteral extends Definition with CanThrow, Pure {
  @override
  final RecordType type;

  AllocateRecordLiteral(
    super.graph,
    super.sourcePosition,
    this.type, {
    required super.inputCount,
  }) : assert(inputCount == type.numFields);

  Definition elementAt(int index) => inputDefAt(index);

  @override
  bool get canBeEliminated => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitAllocateRecordLiteral(this);
}

/// Interpolate given objects into a String.
final class StringInterpolation extends Definition
    with CanThrow, HasSideEffects {
  StringInterpolation(
    super.graph,
    super.sourcePosition, {
    required super.inputCount,
  });

  @override
  CType get type => const StringType();

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitStringInterpolation(this);
}

/// Instantiate a generic closure with given type arguments.
final class InstantiateClosure extends Definition with CanThrow, Pure {
  @override
  final CType type;

  InstantiateClosure(
    super.graph,
    super.sourcePosition,
    Definition typeArguments,
    Definition closure,
    this.type,
  ) : super(inputCount: 2) {
    setInputAt(0, typeArguments);
    setInputAt(1, closure);
  }

  Definition get typeArguments => inputDefAt(0);
  Definition get closure => inputDefAt(1);

  @override
  bool get canBeEliminated => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitInstantiateClosure(this);
}

/// Enter a suspendable function.
/// Type arguments of the function return value are provided as input.
final class EnterSuspendableFunction extends Instruction
    with CanThrow, HasSideEffects {
  EnterSuspendableFunction(
    super.graph,
    super.sourcePosition,
    Definition typeArguments,
  ) : super(inputCount: 1) {
    setInputAt(0, typeArguments);
  }

  Definition get typeArguments => inputDefAt(0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitEnterSuspendableFunction(this);
}

enum SuspendOpcode {
  await,
  awaitWithTypeCheck,
  asyncYield,
  asyncYieldStar,
  syncYield,
  syncYieldStar,
}

/// A point where execution of a suspendable function can be suspended
/// and resumed (await, yield or yield*).
final class Suspend extends Definition with CanThrow, HasSideEffects {
  final SuspendOpcode op;

  @override
  final CType type;

  Suspend(
    super.graph,
    super.sourcePosition,
    this.op,
    this.type,
    Definition operand, {
    Definition? typeArguments,
  }) : super(inputCount: (typeArguments != null ? 2 : 1)) {
    setInputAt(0, operand);
    if (typeArguments != null) {
      assert(op == SuspendOpcode.awaitWithTypeCheck);
      setInputAt(1, typeArguments);
    }
  }

  Definition get operand => inputDefAt(0);
  Definition? get typeArguments => inputCount > 1 ? inputDefAt(1) : null;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitSuspend(this);
}

enum DeferredLibraryActionOpcode {
  /// Start loading the deferred library and return a [Future] that completes
  /// when loading finishes.
  loadLibrary,

  /// Check that the deferred library has been loaded and throw an error if not.
  checkLibraryIsLoaded,
}

/// Action related to deferred library loading.
final class DeferredLibraryAction extends Definition with CanThrow {
  final DeferredLibraryActionOpcode op;
  final ast.LibraryDependency dependency;

  DeferredLibraryAction(
    super.graph,
    super.sourcePosition,
    this.op,
    this.dependency,
  ) : assert(dependency.isDeferred),
      super(inputCount: 0);

  @override
  bool get hasSideEffects => op == .loadLibrary;

  @override
  bool get isIdempotent => op == .checkLibraryIsLoaded;

  @override
  bool attributesEqual(covariant DeferredLibraryAction other) =>
      op == other.op && dependency == other.dependency;

  @override
  CType get type => switch (op) {
    .loadLibrary => StaticType(
      GlobalContext.instance.coreTypes.futureNonNullableRawType,
    ),
    .checkLibraryIsLoaded => const TopType(),
  };

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitDeferredLibraryAction(this);
}

enum BinaryIntOpcode(final String token) {
  add('+'),
  sub('-'),
  mul('*'),
  truncatingDiv('~/'),
  mod('%'),
  rem('remainder'),
  bitOr('|'),
  bitAnd('&'),
  bitXor('^'),
  shiftLeft('<<'),
  shiftRight('>>'),
  unsignedShiftRight('>>>');

  bool get isCommutative => switch (this) {
    add || mul || bitOr || bitAnd || bitXor => true,
    _ => false,
  };
}

/// Binary operation on two int operands.
final class BinaryIntOp extends Definition with Pure, Idempotent {
  BinaryIntOpcode op;

  BinaryIntOp(
    super.graph,
    super.sourcePosition,
    this.op,
    Definition left,
    Definition right,
  ) : super(inputCount: 2) {
    setInputAt(0, left);
    setInputAt(1, right);
  }

  Definition get left => inputDefAt(0);
  Definition get right => inputDefAt(1);

  @override
  bool get canThrow => switch (op) {
    BinaryIntOpcode.truncatingDiv ||
    BinaryIntOpcode.mod ||
    BinaryIntOpcode.rem => right.canBeZero,
    BinaryIntOpcode.shiftLeft ||
    BinaryIntOpcode.shiftRight ||
    BinaryIntOpcode.unsignedShiftRight => right.canBeNegative,
    _ => false,
  };

  @override
  CType get type => const IntType();

  @override
  bool attributesEqual(covariant BinaryIntOp other) => op == other.op;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitBinaryIntOp(this);
}

enum UnaryIntOpcode(final String token) {
  neg('-'),
  bitNot('~'),
  toDouble('toDouble'),
  abs('abs'),
  sign('sign'),
  hash('hash'),
  bitLength('bitLength'),
}

/// Unary operation on the int operand.
final class UnaryIntOp extends Definition with NoThrow, Pure, Idempotent {
  UnaryIntOpcode op;

  UnaryIntOp(super.graph, super.sourcePosition, this.op, Definition operand)
    : super(inputCount: 1) {
    setInputAt(0, operand);
  }

  Definition get operand => inputDefAt(0);

  @override
  CType get type => switch (op) {
    UnaryIntOpcode.toDouble => const DoubleType(),
    _ => const IntType(),
  };

  @override
  bool attributesEqual(covariant UnaryIntOp other) => op == other.op;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitUnaryIntOp(this);
}

enum BinaryDoubleOpcode(final String token) {
  add('+'),
  sub('-'),
  mul('*'),
  div('/'),
  mod('%'),
  rem('remainder'),
  pow('pow'),
  atan2('atan2');

  bool get isCommutative => switch (this) {
    add || mul => true,
    _ => false,
  };
}

/// Binary operation on two double operands.
final class BinaryDoubleOp extends Definition with NoThrow, Pure, Idempotent {
  BinaryDoubleOpcode op;

  BinaryDoubleOp(
    super.graph,
    super.sourcePosition,
    this.op,
    Definition left,
    Definition right,
  ) : super(inputCount: 2) {
    setInputAt(0, left);
    setInputAt(1, right);
  }

  Definition get left => inputDefAt(0);
  Definition get right => inputDefAt(1);

  @override
  CType get type => const DoubleType();

  @override
  bool attributesEqual(covariant BinaryDoubleOp other) => op == other.op;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitBinaryDoubleOp(this);
}

enum UnaryDoubleOpcode(final String token) {
  neg('-'),
  abs('abs'),
  square('square'),
  round('round'),
  floor('floor'),
  ceil('ceil'),
  truncate('truncate'),
  roundToDouble('roundToDouble'),
  floorToDouble('floorToDouble'),
  ceilToDouble('ceilToDouble'),
  truncateToDouble('truncateToDouble'),
  isNegative('isNegative'),
  isInfinite('isInfinite'),
  hash('hash'),
  sin('sin'),
  cos('cos'),
  tan('tan'),
  asin('asin'),
  acos('acos'),
  atan('atan'),
  sqrt('sqrt'),
  exp('exp'),
  log('log'),
}

/// Unary operation on the double operand.
final class UnaryDoubleOp extends Definition with Pure, Idempotent {
  UnaryDoubleOpcode op;

  UnaryDoubleOp(super.graph, super.sourcePosition, this.op, Definition operand)
    : super(inputCount: 1) {
    setInputAt(0, operand);
  }

  Definition get operand => inputDefAt(0);

  @override
  CType get type => switch (op) {
    .round || .floor || .ceil || .truncate || .hash => const IntType(),
    .isNegative || .isInfinite => const BoolType(),
    _ => const DoubleType(),
  };

  @override
  bool get canThrow => switch (op) {
    .round || .floor || .ceil || .truncate => true,
    _ => false,
  };

  @override
  bool attributesEqual(covariant UnaryDoubleOp other) => op == other.op;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitUnaryDoubleOp(this);
}

enum UnaryBoolOpcode(final String token) {
  not('!'),
}

/// Unary operation on the bool operand.
final class UnaryBoolOp extends Definition with NoThrow, Pure, Idempotent {
  UnaryBoolOpcode op;

  UnaryBoolOp(super.graph, super.sourcePosition, this.op, Definition operand)
    : super(inputCount: 1) {
    setInputAt(0, operand);
  }

  Definition get operand => inputDefAt(0);

  @override
  CType get type => const BoolType();

  @override
  bool attributesEqual(covariant UnaryBoolOp other) => op == other.op;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitUnaryBoolOp(this);
}

/// Marker for the back-end specific instructions.
base mixin BackendInstruction on Instruction {}

/// Combined comparison and branch.
///
/// Certain back-ends may create [CompareAndBranch] during lowering.
final class CompareAndBranch extends Instruction
    with NoThrow, Pure, ControlFlowInstruction, BackendInstruction {
  ComparisonOpcode op;

  CompareAndBranch(
    super.graph,
    super.sourcePosition,
    this.op,
    Definition left,
    Definition right,
  ) : super(inputCount: 2) {
    setInputAt(0, left);
    setInputAt(1, right);
  }

  Definition get left => inputDefAt(0);
  Definition get right => inputDefAt(1);
  TargetBlock get trueSuccessor => block!.successors[0] as TargetBlock;
  TargetBlock get falseSuccessor => block!.successors[1] as TargetBlock;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitCompareAndBranch(this);
}

/// Call implementation of the external function.
final class ExternalCall extends CallInstruction with BackendInstruction {
  final CFunction target;

  @override
  final CType type;

  ExternalCall(
    super.graph,
    super.sourcePosition,
    this.target,
    this.type, {
    required super.inputCount,
    required super.argumentsShape,
  }) : assert(target.member.isExternal);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitExternalCall(this);
}

/// Load value from a field of a non-Dart object.
final class LoadExternalField extends LoadField with BackendInstruction {
  LoadExternalField(
    super.graph,
    super.sourcePosition,
    super.field, {
    Definition? object,
  }) : super(inputCount: object != null ? 1 : 0, checkInitialized: false) {
    if (object != null) {
      setInputAt(0, object);
    }
  }

  bool get hasObject => inputCount > 0;
  Definition? get object => hasObject ? inputDefAt(0) : null;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitLoadExternalField(this);
}

/// Store value to a field of a non-Dart object.
final class StoreExternalField extends StoreField with BackendInstruction {
  StoreExternalField(
    super.graph,
    super.sourcePosition,
    super.field,
    Definition? object,
    Definition value,
  ) : super(inputCount: object != null ? 2 : 1, checkNotInitialized: false) {
    if (object != null) {
      setInputAt(0, object);
      setInputAt(1, value);
    } else {
      setInputAt(0, value);
    }
  }

  bool get hasObject => inputCount > 1;
  Definition? get object => hasObject ? inputDefAt(0) : null;
  Definition get value => inputDefAt(inputCount - 1);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitStoreExternalField(this);
}

/// Load value from an element of a non-Dart array.
final class LoadExternalArrayElement extends Definition
    with NoThrow, Pure, BackendInstruction {
  @override
  final CType type;

  LoadExternalArrayElement(
    super.graph,
    super.sourcePosition,
    this.type,
    Definition array,
    Definition index,
  ) : super(inputCount: 2) {
    setInputAt(0, array);
    setInputAt(1, index);
  }

  Definition get array => inputDefAt(0);
  Definition get index => inputDefAt(1);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitLoadExternalArrayElement(this);
}

/// Copy array elements from one array into another.
///
/// [CopyArrayElements] assumes source and destination regions are within array bounds.
final class CopyArrayElements extends Instruction
    with NoThrow, HasSideEffects, BackendInstruction {
  final ArrayKind kind;

  /// Whether the source and destination regions can overlap.
  bool canOverlap;

  CopyArrayElements(
    super.graph,
    super.sourcePosition,
    this.kind,
    Definition srcArray,
    Definition srcStart,
    Definition dstArray,
    Definition dstStart,
    Definition length, {
    required this.canOverlap,
  }) : super(inputCount: 5) {
    setInputAt(0, srcArray);
    setInputAt(1, srcStart);
    setInputAt(2, dstArray);
    setInputAt(3, dstStart);
    setInputAt(4, length);
  }

  Definition get srcArray => inputDefAt(0);
  Definition get srcStart => inputDefAt(1);
  Definition get dstArray => inputDefAt(2);
  Definition get dstStart => inputDefAt(3);
  Definition get length => inputDefAt(4);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitCopyArrayElements(this);
}

/// Allocate an array (built-in list or typed data list) of given length.
///
/// When creating built-in lists, [AllocateArray] can optionally take type arguments
/// as an input.
final class AllocateArray extends Definition
    with CanThrow, Pure, BackendInstruction {
  final ArrayKind kind;

  @override
  final CType type;

  AllocateArray(
    super.graph,
    super.sourcePosition,
    this.kind,
    this.type,
    Definition? typeArguments,
    Definition length,
  ) : super(inputCount: typeArguments != null ? 2 : 1) {
    if (typeArguments != null) {
      assert(kind == .fixedLengthList);
      setInputAt(0, typeArguments);
      setInputAt(1, length);
    } else {
      setInputAt(0, length);
    }
  }

  bool get hasTypeArguments => inputCount > 1;
  Definition? get typeArguments => hasTypeArguments ? inputDefAt(0) : null;
  Definition get length => inputDefAt(hasTypeArguments ? 1 : 0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitAllocateArray(this);
}

/// Allocate a Record instance of given type.
final class AllocateRecord extends Definition
    with CanThrow, Pure, BackendInstruction {
  @override
  final RecordType type;

  AllocateRecord(super.graph, super.sourcePosition, this.type)
    : super(inputCount: 0);

  @override
  bool get canBeEliminated => true;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitAllocateRecord(this);
}

/// Base class for boxing instructions.
abstract base class Box extends Definition
    with CanThrow, Pure, Idempotent, BackendInstruction {
  Box(super.graph, super.sourcePosition, Definition operand)
    : super(inputCount: 1) {
    setInputAt(0, operand);
  }

  @override
  bool get canBeEliminated => true;

  @override
  bool attributesEqual(Instruction other) => true;

  Definition get operand => inputDefAt(0);
}

/// Create a box out of raw int value.
final class BoxInt extends Box {
  BoxInt(super.graph, super.sourcePosition, super.operand);

  @override
  CType get type => const IntType();

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitBoxInt(this);
}

/// Create a box out of raw double value.
final class BoxDouble extends Box {
  BoxDouble(super.graph, super.sourcePosition, super.operand);

  @override
  CType get type => const DoubleType();

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitBoxDouble(this);
}

/// Create a box out of raw SIMD value.
final class BoxSimd extends Box {
  @override
  final SimdType type;

  BoxSimd(super.graph, super.sourcePosition, super.operand, this.type);

  @override
  bool attributesEqual(covariant BoxSimd other) => this.type == other.type;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitBoxSimd(this);
}

/// Base class for unboxing instructions.
abstract base class Unbox extends Definition
    with NoThrow, Pure, Idempotent, BackendInstruction {
  Unbox(super.graph, super.sourcePosition, Definition operand)
    : super(inputCount: 1) {
    setInputAt(0, operand);
  }

  Definition get operand => inputDefAt(0);

  @override
  bool attributesEqual(Instruction other) => true;
}

/// Get raw int value out of the box.
final class UnboxInt extends Unbox {
  UnboxInt(super.graph, super.sourcePosition, super.operand);

  @override
  CType get type => const IntType();

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitUnboxInt(this);
}

/// Get raw double value out of the box.
final class UnboxDouble extends Unbox {
  UnboxDouble(super.graph, super.sourcePosition, super.operand);

  @override
  CType get type => const DoubleType();

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitUnboxDouble(this);
}

/// Get raw SIMD value out of the box.
final class UnboxSimd extends Unbox {
  @override
  final SimdType type;

  UnboxSimd(super.graph, super.sourcePosition, super.operand, this.type);

  @override
  bool attributesEqual(covariant UnboxSimd other) => this.type == other.type;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitUnboxSimd(this);
}

/// Operation involving Dart SIMD vector values.
///
/// Inputs correspond to [SimdOpcode.inputTypes] in order (with the receiver as
/// input 0 for instance operations). [SimdOp] never throws and assumes any
/// range checks required by the Dart API (such as checking shuffle masks are
/// in `0..255`) have already been performed.
final class SimdOp extends Definition
    with NoThrow, Pure, Idempotent, BackendInstruction {
  final SimdOpcode op;

  SimdOp(super.graph, super.sourcePosition, this.op)
    : super(inputCount: op.inputCount);

  /// Returns the constant shuffle mask in `0..255` if this is a shuffle
  /// operation with an in-range integer constant mask, or `null` otherwise.
  int? get constantShuffleMask {
    final maskIndex = switch (op) {
      .float32x4Shuffle || .int32x4Shuffle => 1,
      .float32x4ShuffleMix || .int32x4ShuffleMix => 2,
      _ => -1,
    };
    if (maskIndex < 0) return null;
    final mask = inputDefAt(maskIndex);
    if (mask is Constant &&
        mask.value.isInt &&
        0 <= mask.value.intValue &&
        mask.value.intValue <= 255) {
      return mask.value.intValue;
    }
    return null;
  }

  /// Returns the constant shift count masked to `0..31` if this is an `Int32x4`
  /// shift operation with an integer constant shift amount, or `null` otherwise.
  int? get constantShiftCount {
    if (op != .int32x4Shl && op != .int32x4ShrS && op != .int32x4ShrU) {
      return null;
    }
    final shift = inputDefAt(1);
    if (shift is Constant && shift.value.isInt) {
      return shift.value.intValue & 31;
    }
    return null;
  }

  @override
  CType get type => op.resultType;

  @override
  bool attributesEqual(covariant SimdOp other) => op == other.op;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitSimdOp(this);
}

/// Keep the value alive.
final class ReachabilityFence extends Instruction
    with NoThrow, Pure, BackendInstruction {
  ReachabilityFence(super.graph, super.sourcePosition, Definition value)
    : super(inputCount: 1) {
    setInputAt(0, value);
  }

  Definition get value => inputDefAt(0);

  @override
  bool get canBeEliminated => false;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitReachabilityFence(this);
}

/// Check for pending interrupts (such as OOB messages, isolate kill
/// requests or GC requests).
final class InterruptCheck extends Instruction
    with CanThrow, HasSideEffects, BackendInstruction {
  InterruptCheck(super.graph, super.sourcePosition) : super(inputCount: 0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitInterruptCheck(this);
}

/// Lookup address of the FFI native function or variable.
final class FfiNativeAddress extends Definition
    with CanThrow, HasSideEffects, BackendInstruction {
  /// Constant instance of `Native` class from dart:ffi describing
  /// native symbol (taken from the `@Native` annotation).
  final ConstantValue nativeAnnotation;

  FfiNativeAddress(super.graph, super.sourcePosition, this.nativeAnnotation)
    : super(inputCount: 0);

  @override
  CType get type => const IntType();

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitFfiNativeAddress(this);
}

/// Native types of arguments and results of [FfiCall].
enum FfiType {
  int8,
  int16,
  int32,
  int64,
  uint8,
  uint16,
  uint32,
  uint64,
  float32,
  float64,
  // C bool, represented as Dart bool.
  boolean,
  pointer,
  // Handle to a Dart object.
  handle,
  // Compound type (array/struct/union)
  compound,
  // No value, represented as null. Only allowed as a return type.
  voidType;

  /// Representation of values of this type in [FfiCall] inputs and results.
  CType get representationType => switch (this) {
    int8 ||
    int16 ||
    int32 ||
    int64 ||
    uint8 ||
    uint16 ||
    uint32 ||
    uint64 ||
    pointer => const IntType(),
    float32 || float64 => const DoubleType(),
    boolean => const BoolType(),
    handle || compound => const TopType(),
    voidType => const NullType(),
  };

  bool get isFloatingPoint => switch (this) {
    .float32 || .float64 => true,
    _ => false,
  };
}

/// Call native function using FFI.
///
/// The first input is an address of the target native function,
/// followed by the arguments.
final class FfiCall extends Definition with HasSideEffects, BackendInstruction {
  final CFunction function;

  /// Native types of the arguments.
  final List<FfiType> argumentTypes;

  /// Native type of the result.
  final FfiType returnType;

  /// Whether this is a leaf call which does not transition
  /// into native state (and cannot call back into Dart).
  final bool isLeaf;

  /// Index of the first variadic argument in [argumentTypes],
  /// or `null` if target native function is not variadic.
  ///
  /// Arguments starting from [varArgsIndex] are passed
  /// as variadic arguments (`...` in C).
  final int? varArgsIndex;

  FfiCall(
    super.graph,
    super.sourcePosition,
    this.function,
    this.argumentTypes,
    this.returnType, {
    required this.isLeaf,
    this.varArgsIndex,
  }) : assert(!argumentTypes.contains(FfiType.voidType)),
       assert(
         varArgsIndex == null ||
             (0 <= varArgsIndex && varArgsIndex <= argumentTypes.length),
       ),
       // Leaf calls cannot have handle arguments or return value.
       assert(!isLeaf || !argumentTypes.contains(FfiType.handle)),
       assert(!isLeaf || returnType != FfiType.handle),
       super(inputCount: 1 + argumentTypes.length);

  Definition get address => inputDefAt(0);
  Definition argumentAt(int i) => inputDefAt(i + 1);

  /// Whether [i]-th argument is passed as a variadic argument.
  bool isVarArg(int i) {
    final varArgsIndex = this.varArgsIndex;
    return varArgsIndex != null && i >= varArgsIndex;
  }

  /// Number of arguments with [FfiType.handle] type.
  int get numberOfHandleArguments =>
      argumentTypes.where((type) => type == FfiType.handle).length;

  @override
  CType get type => returnType.representationType;

  @override
  bool get canThrow => !isLeaf;

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitFfiCall(this);
}

enum FfiHandleScopeOp { enter, exit }

/// Enter or exit Dart API handle scope around an [FfiCall].
final class FfiHandleScope extends Instruction
    with NoThrow, HasSideEffects, BackendInstruction {
  final FfiHandleScopeOp op;

  FfiHandleScope(super.graph, super.sourcePosition, this.op)
    : super(inputCount: 0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitFfiHandleScope(this);
}

/// Base class for move operations, part of [ParallelMove].
abstract base class MoveOp {}

/// Purpose of the [ParallelMove] operation, used to distinguish multiple
/// independent moves.
///
/// This enum also specifies the order of successive [ParallelMove] instructions,
/// e.g. for every two successive [ParallelMove] instructions it is guaranteed
/// that `instr.stage.index < instr.next.stage.index`.
enum ParallelMoveStage {
  // Control flow moves at the beginning of basic block.
  control,
  // Move fixed output of the instruction to its desired location.
  // Moves which split live ranges between instructions.
  // Spill a non-fixed output of the instruction.
  output,
  // Spill output of the instruction in case of a fixed location
  // (output is defined only after [ParallelMoveStage.output]).
  spill,
  // Move instruction inputs to their fixed locations.
  // Moves which split live ranges at the next instructions.
  // Also control flow moves at the end of basic block.
  input,
}

/// In native back-ends, register allocator inserts [ParallelMove]
/// instructions to copy values atomically between registers
/// and memory locations.
final class ParallelMove extends Instruction
    with NoThrow, HasSideEffects, BackendInstruction {
  final ParallelMoveStage stage;
  final List<MoveOp> moves = [];

  ParallelMove(FlowGraph graph, this.stage)
    : super(graph, noPosition, inputCount: 0);

  @override
  R accept<R>(InstructionVisitor<R> v) => v.visitParallelMove(this);
}
