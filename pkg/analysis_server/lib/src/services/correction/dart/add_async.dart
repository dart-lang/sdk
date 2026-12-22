// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/dart/element/type_system.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

/// Adds the `async` modifier to a synchronous function, method, or closure.
///
/// Supports four modes corresponding to its constructors:
///
/// * Default constructor: converts the enclosing synchronous non-generator
///   function body to `async` when `await` or `await for` is used in a
///   synchronous context, wrapping an explicit non-`Future`, non-`dynamic`
///   return type in `Future` (for example, `void f() { await g(); }` to
///   `Future<void> f() async { await g(); }`).
/// * `discardedFutures`: converts the enclosing synchronous non-generator
///   function body to `async` (updating its return type to `Future` when
///   appropriate) and inserts `await` before a discarded `Future` or
///   `FutureOr` expression (for example, `void f() { g(); }` to
///   `Future<void> f() async { await g(); }`), skipping cascades where adding
///   `await` alone would be invalid or change precedence.
/// * `missingReturn`: adds `async` to a synchronous function or method
///   declared to return `Future<void>` whose body can complete normally and
///   contains no `return` statements (for example, `Future<void> f() {}` to
///   `Future<void> f() async {}`).
/// * `wrongReturnType`: adds `async` to a synchronous non-generator function,
///   method, or closure whose expected return type is `Future<T>` when all of
///   its returned values (ignoring nested functions and closures) are valid for
///   an `async` return of `Future<T>` (for example,
///   `Future<String> f() { return ''; }` to
///   `Future<String> f() async { return ''; }`).
///
/// Does not apply when the function body already has a modifier (`async`,
/// `async*`, or `sync*`). Applies only at a single location (not in bulk)
/// because adding `async` changes behavior and return types and may not be the
/// intended fix.
class AddAsync extends ResolvedCorrectionProducer {
  final _Type _type;

  /// Initialize a newly created producer.
  new({required super.context}) : _type = _Type.others;

  new discardedFutures({required super.context})
    : _type = _Type.discardedFutures;

  new missingReturn({required super.context}) : _type = _Type.missingReturn;

  new wrongReturnType({required super.context}) : _type = _Type.wrongReturnType;

  @override
  CorrectionApplicability get applicability =>
      // Not predictably the correct action.
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => DartFixKind.addAsync;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    switch (_type) {
      case _Type.missingReturn:
        var node = this.node;
        FunctionBody body;
        DartType returnType;
        switch (node) {
          case FunctionDeclaration():
            body = node.functionExpression.body;
            if (node.declaredFragment case var declaredFragment?) {
              returnType = declaredFragment.element.returnType2;
            } else {
              return;
            }
          case MethodDeclaration():
            body = node.body;
            returnType = node.declaredFragment!.element.returnType2;
          default:
            return;
        }
        if (_isFutureVoid(returnType) && _hasNoReturns(body)) {
          await builder.addDartFileEdit(file, (builder) {
            builder.addSimpleInsertion(body.offset, 'async ');
          });
        }
      case _Type.wrongReturnType:
        var body = node.thisOrAncestorOfType<FunctionBody>();
        if (body == null) {
          return;
        }
        if (body.keyword != null) {
          return;
        }
        var expectedReturnType = _getStaticFunctionType(body);
        if (expectedReturnType == null) {
          return;
        }

        if (expectedReturnType is! InterfaceType ||
            !expectedReturnType.isDartAsyncFuture) {
          return;
        }

        var visitor = _ReturnTypeTester(
          typeSystem,
          expectedReturnType.typeArguments.first,
        );
        if (visitor.returnsAreAssignable(body)) {
          await builder.addDartFileEdit(file, (builder) {
            builder.convertFunctionFromSyncToAsync(
              body: body,
              typeSystem: typeSystem,
              typeProvider: typeProvider,
            );
          });
        }
      default:
        int? offset;
        if (_type == _Type.discardedFutures) {
          // The reported node may be the `identifier` in a PrefixedIdentifier,
          // the `propertyName` in a PropertyAccess, or the `methodName` in a
          // MethodInvocation. Check whether the grandparent is a
          // CascadeExpression. If it is, we cannot simply add an await
          // expression; we must also change the cascade(s) into a regular
          // property access or method call.
          // If this is ever broken we must fix here and at:
          // - DartFixKind.ADD_AWAIT
          // - DartFixKind.WRAP_IN_UNAWAITED
          if (node.parent?.parent is CascadeExpression) {
            return;
          }
          if (node is CascadeExpression) {
            // If this is the target of a cascade, than adding `await` is not
            // necesarily correct because parentheses may be needed.
            // For example, `a..b().c` should become `await (a..b()).c`.
            // So we don't do anything here.
            return;
          }
          var expr = node;
          if (expr.parent case MethodInvocation function) {
            expr = function;
            offset = function.offset;
          }
          if (expr.parent case FunctionExpressionInvocation function) {
            expr = function;
            offset = function.offset;
          }
          if (expr.parent case AwaitExpression awaitExpression) {
            expr = awaitExpression;
            offset = null;
          }
        }
        var body = node.thisOrAncestorOfType<FunctionBody>();
        if (body != null && body.keyword == null) {
          await builder.addDartFileEdit(file, (builder) {
            builder.convertFunctionFromSyncToAsync(
              body: body,
              typeSystem: typeSystem,
              typeProvider: typeProvider,
            );
            if (offset != null) {
              builder.addSimpleInsertion(offset, 'await ');
            }
          });
        }
    }
  }

  DartType? _getStaticFunctionType(FunctionBody body) {
    // Gets return type for expression functions.
    if (body case ExpressionFunctionBody(:FunctionExpression parent)) {
      return parent.declaredFragment?.element.returnType2;
    }

    if (body is! BlockFunctionBody) {
      return null;
    }

    // Gets return type for methods.
    if (node.thisOrAncestorOfType<MethodDeclaration>() case var method?
        when method.body == body) {
      return method.declaredFragment?.element.returnType2;
    }

    // Gets return type for functions.
    if (node.thisOrAncestorOfType<FunctionDeclaration>() case var function?
        when function.functionExpression.body == body) {
      return function.declaredFragment?.element.returnType2;
    }

    return null;
  }

  /// Return `true` if there are no return statements in the given function
  /// [body].
  bool _hasNoReturns(FunctionBody body) {
    var finder = _ReturnFinder();
    body.accept(finder);
    return !finder.foundReturn;
  }

  /// Return `true` if the [type] is `Future<void>`.
  bool _isFutureVoid(DartType type) {
    if (type is InterfaceType && type.isDartAsyncFuture) {
      return type.typeArguments[0] is VoidType;
    }
    return false;
  }
}

/// An AST visitor used to find return statements in function bodies.
class _ReturnFinder extends RecursiveAstVisitor<void> {
  /// A flag indicating whether a return statement was visited.
  bool foundReturn = false;

  /// Initialize a newly created visitor.
  new();

  @override
  void visitFunctionExpression(FunctionExpression node) {
    // Return statements within closures aren't counted.
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    foundReturn = true;
  }
}

/// An AST visitor used to test if all return statements in a function body
/// are assignable to a given type.
class _ReturnTypeTester extends RecursiveAstVisitor<void> {
  /// A flag indicating whether a return statement was visited.
  bool _foundOneReturn = false;

  /// A flag indicating whether the return type is assignable considering
  /// [isAssignable].
  bool _returnsAreAssignable = true;

  /// The type system used to check assignability.
  final TypeSystem typeSystem;

  /// The type that the return statements should be assignable to.
  final DartType futureOf;

  /// Initialize a newly created visitor.
  new(this.typeSystem, this.futureOf);

  /// Tests whether a type is assignable to the [futureOf] type.
  bool isAssignable(DartType type) {
    if (typeSystem.isAssignableTo(type, futureOf)) {
      return true;
    }
    if (type is InterfaceType && type.isDartAsyncFuture) {
      return typeSystem.isAssignableTo(type.typeArguments.first, futureOf);
    }
    return false;
  }

  /// Returns `true` if all return statements in the given [node] are
  /// assignable to the [futureOf] type.
  bool returnsAreAssignable(AstNode node) {
    _returnsAreAssignable = true;
    _foundOneReturn = false;
    node.accept(this);
    return _returnsAreAssignable && _foundOneReturn;
  }

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    _foundOneReturn = true;
    if (node.expression.staticType case var type?) {
      _returnsAreAssignable &= isAssignable(type);
    } else {
      _returnsAreAssignable = false;
    }
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    // Return statements within closures aren't counted.
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    _foundOneReturn = true;
    if (node.expression?.staticType case var type?) {
      _returnsAreAssignable &= isAssignable(type);
    } else {
      _returnsAreAssignable = false;
    }
  }
}

enum _Type {
  /// Indicates whether the producer is producing a fix in the case
  /// where a function has a return statement with the wrong return type.
  wrongReturnType,

  /// Indicates whether the producer is producing a fix in the case
  /// where a function is missing a return at the end.
  missingReturn,

  /// Indicates whether the producer is producing a fix in the case
  /// where the discaded_futures lint is triggered.
  discardedFutures,

  /// Indicates whether the producer is producing a fix that adds `async`
  /// to a function that is missing it. In cases where the error/lint is
  /// good enough to suggest adding `async` to a function, this is valid.
  others,
}
