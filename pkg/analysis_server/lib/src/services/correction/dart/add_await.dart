// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server/src/utilities/extensions/ast.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

/// Adds an `await` keyword before an expression or a `for-in` loop.
///
/// Supports six modes corresponding to its constructors:
///
/// * `argumentType`: inserts `await` before a `Future`-typed expression passed
///   as a positional or named argument, used as an index, or assigned via
///   `[]=` when the awaited value is assignable to the expected type (for
///   example, `foo(bar())` to `foo(await bar())` or `list[0] = bar()` to
///   `list[0] = await bar()`).
/// * `assignment`: inserts `await` before a `Future`-typed expression in a
///   variable initializer or on the right-hand side of an assignment when the
///   awaited value is assignable to the target type (for example,
///   `String s = bar();` to `String s = await bar();`).
/// * `forIn`: for a `for-in` loop whose iterated expression has an invalid
///   type, inserts `await` before `for` if the expression is a `Stream` (for
///   example, `for (var x in stream)` to `await for (var x in stream)`), or
///   before the iterated expression if it is a `Future` of an `Iterable` (for
///   example, `for (var x in future)` to `for (var x in await future)`).
/// * `nonBool`: inserts `await` before a `Future<bool>` expression used as a
///   condition where a `bool` is expected (for example, `if (check())` to
///   `if (await check())`).
/// * `return_`: inserts `await` before the returned expression in a `return`
///   statement or arrow function body (for example, `return future;` to
///   `return await future;` or `=> future;` to `=> await future;`).
/// * `unawaited`: inserts `await` before an unawaited `Future` or `FutureOr`
///   expression (for example, `a.m();` to `await a.m();`), skipping cascades
///   where adding `await` alone would be invalid or change precedence.
///
/// For `argumentType`, `assignment`, `forIn`, and `nonBool`, also converts an
/// enclosing synchronous non-generator function body to `async` (and updates
/// its return type to `Future` when appropriate).
///
/// Applies only at a single location (not in bulk) because adding `await` can
/// change execution behavior and may not be the intended fix.
class AddAwait extends ResolvedCorrectionProducer {
  /// The kind of correction to be made.
  final _CorrectionKind _correctionKind;

  new argumentType({required super.context}) : _correctionKind = .argumentType;

  new assignment({required super.context})
    : _correctionKind = .invalidAssignment;

  new forIn({required super.context}) : _correctionKind = .forIn;

  new nonBool({required super.context}) : _correctionKind = .nonBool;

  new return_({required super.context}) : _correctionKind = .return_;

  new unawaited({required super.context}) : _correctionKind = .unawaited;

  @override
  CorrectionApplicability get applicability =>
      // Adding `await` can change behaviour and is not clearly the right
      // choice. See https://github.com/dart-lang/sdk/issues/54022.
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => DartFixKind.addAwait;

  FunctionBody? get _functionBodyIfNotAsync {
    var body = node.thisOrAncestorOfType<FunctionBody>();
    if (body != null && !body.isAsynchronous && body.star == null) {
      return body;
    }
    return null;
  }

  @override
  Future<void> compute(ChangeBuilder builder) async {
    switch (_correctionKind) {
      case .argumentType:
        if (_isValidFutureType(
          expectedTypeFromExp: (exp) => exp.argumentType,
        )) {
          await _addAwait(builder, convertToAsync: _functionBodyIfNotAsync);
        }
      case .invalidAssignment:
        if (_isValidFutureType(
          expectedTypeFromExp: (exp) => exp.assignmentType,
        )) {
          await _addAwait(builder, convertToAsync: _functionBodyIfNotAsync);
        }
      case .nonBool:
        if (_isValidFutureType(isValid: (type) => type.isDartCoreBool)) {
          await _addAwait(builder, convertToAsync: _functionBodyIfNotAsync);
        }
      case .unawaited:
        if (node is CascadeExpression) {
          // If this is the target of a cascade, than adding `await` is not
          // necesarily correct because parentheses may be needed.
          // For example, `a..b().c` should become `await (a..b()).c`.
          // So we don't do anything here.
          return;
        }
        // The reported node may be the `identifier` in a PrefixedIdentifier,
        // the `propertyName` in a PropertyAccess, or the `methodName` in a
        // MethodInvocation. Check whether the grandparent is a
        // CascadeExpression. If it is, we cannot simply add an await
        // expression; we must also change the cascade(s) into a regular
        // property access or method call.
        // If this is ever broken we must fix here and at:
        // - DartFixKind.ADD_ASYNC
        // - DartFixKind.WRAP_IN_UNAWAITED
        if (node.parent case AstNode(:var offset, :var parent)
            when parent is! CascadeExpression) {
          await _addAwait(builder, offset: offset);
        }
      case .forIn:
        if (node.parent
            case ForEachPartsWithDeclaration(:var iterable, :var parent)
            when iterable == node) {
          var type = iterable.staticType;
          var isStream =
              type != null &&
              typeSystem.isAssignableTo(type, typeProvider.streamDynamicType);
          if (isStream ||
              _isValidFutureType(
                isValid: (type) => typeSystem.isAssignableTo(
                  type,
                  typeProvider.iterableDynamicType,
                ),
              )) {
            await _addAwait(
              builder,
              offset: isStream ? parent.offset : null,
              convertToAsync: _functionBodyIfNotAsync,
            );
          }
        }
      case .return_:
        var node = this.node;
        int offset;
        if (node case ReturnStatement(:var expression?)) {
          offset = expression.offset;
        } else if (node case ExpressionFunctionBody(:var expression)) {
          offset = expression.offset;
        } else {
          return;
        }
        await _addAwait(builder, offset: offset);
    }
  }

  Future<void> _addAwait(
    ChangeBuilder builder, {
    int? offset,
    FunctionBody? convertToAsync,
  }) async {
    await builder.addDartFileEdit(file, (builder) {
      if (convertToAsync != null) {
        builder.convertFunctionFromSyncToAsync(
          body: convertToAsync,
          typeSystem: typeSystem,
          typeProvider: typeProvider,
        );
      }
      builder.addSimpleInsertion(
        offset ?? diagnosticOffset ?? node.offset,
        'await ',
      );
    });
  }

  /// If the expression is not a future it is not valid.
  /// If the expression is a future, we check if the type of the future is
  /// assignable to the expected type using either [isValid] or
  /// [expectedTypeFromExp].
  /// If [isValid] is provided, it is used to check if the future's type is
  /// valid.
  /// If [expectedTypeFromExp] is provided the return type should be the
  /// underlying expected type of the expression. The future type will then be
  /// checked if it is assignable to it.
  bool _isValidFutureType({
    DartType? Function(Expression expr)? expectedTypeFromExp,
    bool Function(DartType type)? isValid,
  }) {
    assert(
      (isValid != null) ^ (expectedTypeFromExp != null),
      'Use either isValid or expectedTypeFromExp, but not both',
    );
    var expr = node;
    if (expr is! Expression) {
      return false;
    }
    var staticType = expr.staticType;
    if (staticType is! InterfaceType) {
      return false;
    }
    if (!staticType.isDartAsyncFuture) {
      return false;
    }

    var typeArg = expectedTypeFromExp?.call(expr);
    if (typeArg == null && isValid == null) {
      return false;
    }

    var type = staticType.typeArguments.first;
    if (typeArg == null) {
      return isValid!(type);
    } else {
      return typeSystem.isAssignableTo(type, typeArg);
    }
  }
}

/// The kinds of corrections supported by [AddAwait].
enum _CorrectionKind {
  argumentType,
  invalidAssignment,
  nonBool,
  unawaited,
  forIn,
  return_,
}

extension on Expression {
  DartType? get argumentType {
    if (argumentParameterType case var type?) {
      return type;
    }
    if (parent case AssignmentExpression assignment) {
      // A non-assignable value assigned through `operator []=` is reported as
      // an argument error.
      return assignment.writeType;
    }
    return null;
  }

  DartType? get assignmentType {
    return switch (parent) {
      VariableDeclaration variableDeclaration =>
        variableDeclaration.declaredFragment!.element.type,
      AssignmentExpression assignment => assignment.writeType,
      _ => null,
    };
  }
}
