// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/instructions.dart';
import 'package:cfg/ir/local_variable.dart';

/// Tracks dependencies between [ExceptionalInput] instructions and
/// catch block [Parameter]s.
///
/// An [ExceptionalInput] of a local variable `v` provides a value for
/// a catch block [Parameter] of `v` if the catch block is one of the
/// enclosing exception handlers of the block containing the
/// [ExceptionalInput] (i.e. it is reachable via the chain of
/// [Block.exceptionHandler]).
///
/// Usage: register all relevant instructions using [addExceptionalInput]
/// and [addParameter] (in any order and any number of times),
/// then query dependencies using [parametersOf] and [exceptionalInputsOf].
///
/// Dependencies are computed lazily, on the first query after
/// registering instructions.
class ExceptionalDependencies {
  /// Registered [ExceptionalInput] instructions.
  final Set<ExceptionalInput> _exceptionalInputs = {};

  /// Registered catch block [Parameter]s, per catch block and variable.
  final Map<CatchBlock, Map<LocalVariable, Parameter>> _parameters = {};

  /// Catch block parameters corresponding to each [ExceptionalInput].
  final Map<ExceptionalInput, List<Parameter>> _parametersOf = {};

  /// [ExceptionalInput] instructions corresponding to each catch
  /// block parameter.
  final Map<Parameter, List<ExceptionalInput>> _exceptionalInputsOf = {};

  /// Whether [_parametersOf] and [_exceptionalInputsOf] were computed.
  bool _computed = false;

  /// All registered [ExceptionalInput] instructions.
  Iterable<ExceptionalInput> get exceptionalInputs => _exceptionalInputs;

  /// Register given [ExceptionalInput] instruction.
  void addExceptionalInput(ExceptionalInput instr) {
    assert(!_computed);
    assert(instr.block!.exceptionHandler != null);
    _exceptionalInputs.add(instr);
  }

  /// Register given [Parameter] instruction.
  ///
  /// Parameters which do not receive values from [ExceptionalInput]
  /// instructions (function parameters, exception and stack trace
  /// parameters of catch blocks) are ignored.
  void addParameter(Parameter instr) {
    assert(!_computed);
    if (!instr.hasExceptionalInputs) {
      return;
    }
    final catchBlock = instr.block as CatchBlock;
    final params = _parameters[catchBlock] ??= {};
    final previous = params[instr.variable];
    if (previous == null) {
      params[instr.variable] = instr;
    } else {
      assert(
        identical(previous, instr),
        'Multiple parameters for ${instr.variable} in the same catch block',
      );
    }
  }

  /// Returns all registered catch block [Parameter]s which can receive
  /// a value from the given [ExceptionalInput].
  List<Parameter> parametersOf(ExceptionalInput instr) {
    _computeDependencies();
    return _parametersOf[instr] ?? const [];
  }

  /// Returns all registered [ExceptionalInput] instructions which can
  /// provide a value for the given catch block [Parameter].
  List<ExceptionalInput> exceptionalInputsOf(Parameter instr) {
    _computeDependencies();
    return _exceptionalInputsOf[instr] ?? const [];
  }

  void _computeDependencies() {
    if (_computed) {
      return;
    }
    _computed = true;
    _parametersOf.clear();
    _exceptionalInputsOf.clear();
    if (_parameters.isEmpty) {
      return;
    }
    for (final instr in _exceptionalInputs) {
      final variable = instr.variable;
      for (
        CatchBlock? handler = instr.block!.exceptionHandler;
        handler != null;
        handler = handler.exceptionHandler
      ) {
        final param = _parameters[handler]?[variable];
        if (param != null) {
          (_parametersOf[instr] ??= []).add(param);
          (_exceptionalInputsOf[param] ??= []).add(instr);
        }
      }
    }
  }
}
