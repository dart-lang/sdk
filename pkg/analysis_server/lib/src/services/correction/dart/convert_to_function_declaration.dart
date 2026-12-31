// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

class ConvertToFunctionDeclaration extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  FixKind get fixKind => DartFixKind.convertToFunctionDeclaration;

  @override
  FixKind get multiFixKind => DartFixKind.convertToFunctionDeclarationMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var node = this.node;
    if (node is! VariableDeclaration) return;
    var equals = node.equals;
    if (equals == null) return;
    var initializer = node.initializer;

    var parent = node.parent;
    if (parent is! VariableDeclarationList) return;
    var lateKeyword = parent.lateKeyword;
    var keyword = parent.keyword;
    var type = parent.type;

    var variables = parent.variables;

    var grandParent = parent.parent;
    Token grandParentSemicolon;
    if (grandParent is VariableDeclarationStatement) {
      grandParentSemicolon = grandParent.semicolon;
    } else if (grandParent is FieldDeclaration) {
      grandParentSemicolon = grandParent.semicolon;
    } else if (grandParent is TopLevelVariableDeclaration) {
      grandParentSemicolon = grandParent.semicolon;
    } else {
      return;
    }

    var previous = _previous(variables, node);
    var next = _next(variables, node);

    await builder.addDartFileEdit(file, (builder) {
      void replaceWithNewLine(
        SourceRange range, {
        String? before,
        String? after,
      }) {
        builder.addReplacement(range, (builder) {
          if (before != null) {
            builder.write(before);
          }
          builder.writeln();
          builder.write(utils.getLinePrefix(range.offset));
          if (after != null) {
            builder.write(after);
          }
        });
      }

      if (previous == null) {
        if (lateKeyword != null) {
          builder.addDeletion(range.startStart(lateKeyword, lateKeyword.next!));
        }
        if (keyword != null) {
          builder.addDeletion(range.startStart(keyword, keyword.next!));
        }
        if (type != null) {
          builder.addDeletion(range.startStart(type, type.endToken.next!));
        }
      } else if (previous.initializer is! FunctionExpression) {
        var r = range.endStart(
          previous.endToken,
          previous.endToken.next!.next!,
        );
        replaceWithNewLine(r, before: ';');
      }

      var initializerTypeParameters = initializer is FunctionExpression
          ? initializer.typeParameters?.typeParameters
                .map((tp) => tp.declaredFragment!.element)
                .toList()
          : null;

      DartType? returnType;
      List<FormalParameterElement?>? parameterList;
      if (type?.type case FunctionType functionType) {
        if (initializerTypeParameters != null &&
            functionType.typeParameters.isNotEmpty &&
            functionType.typeParameters.length ==
                initializerTypeParameters.length) {
          functionType = functionType.instantiate([
            for (var tp in initializerTypeParameters)
              tp.instantiate(nullabilitySuffix: NullabilitySuffix.none),
          ]);
        }
        returnType = type is GenericFunctionType && type.returnType == null
            ? null
            : functionType.returnType;
        parameterList = functionType.formalParameters;
      } else if (initializer case FunctionExpression(
        declaredFragment: ExecutableFragment(:var element),
        :var body,
      )) {
        returnType = element.returnType2;
        var visitor = _ReturnVisitor();
        body.accept(visitor);
        if (visitor.noReturnFounds) {
          if (typeProvider.nullType == element.returnType2) {
            returnType = typeProvider.voidType;
          } else if (typeProvider.futureNullType == element.returnType2) {
            returnType = typeProvider.futureType(typeProvider.voidType);
          }
        }
      }

      if (builder.canWriteType(
        returnType,
        offset: node.offset,
        typeParametersInScope: initializerTypeParameters,
      )) {
        builder.addInsertion(node.offset, (builder) {
          builder.writeType(
            returnType,
            typeParametersInScope: initializerTypeParameters,
          );
          builder.write(' ');
        });
      }

      builder.addDeletion(range.endStart(equals.previous!, equals.next!));

      if (parameterList != null) {
        var staticParameters = parameterList;
        if (initializer case FunctionExpression(
          formalParameters: var parameters?,
        )) {
          for (var (index, parameter) in parameters.parameters.indexed) {
            if (parameter.isExplicitlyTyped) {
              continue;
            }
            FormalParameterElement? staticParameter;
            if (parameter.isNamed) {
              var name = parameter.name?.lexeme;
              for (var p in staticParameters) {
                if (p != null && p.isNamed && p.name == name) {
                  staticParameter = p;
                  break;
                }
              }
            } else if (index < staticParameters.length &&
                !(staticParameters[index]?.isNamed ?? false)) {
              staticParameter = staticParameters[index];
            }
            var staticParameterType = staticParameter?.type;
            var targetOffset = parameter.name?.offset;
            if (targetOffset == null) {
              continue;
            }
            if (builder.canWriteType(
              staticParameterType,
              offset: targetOffset,
              typeParametersInScope: initializerTypeParameters,
            )) {
              builder.addInsertion(targetOffset, (builder) {
                builder.writeType(
                  staticParameterType,
                  typeParametersInScope: initializerTypeParameters,
                );
                builder.write(' ');
              });
            }
          }
        }
      }

      if (next != null) {
        var r = range.endStart(node.endToken, node.endToken.next!.next!);
        if (next.initializer is FunctionExpression) {
          replaceWithNewLine(r);
        } else {
          var replacement = '';
          if (lateKeyword != null) {
            replacement += '$lateKeyword ';
          }
          if (keyword != null) {
            replacement += '$keyword ';
          }
          if (type != null) {
            replacement += '${utils.getNodeText(type)} ';
          }
          replaceWithNewLine(r, after: replacement);
        }
      } else if (initializer is FunctionExpression &&
          initializer.body is BlockFunctionBody) {
        builder.addDeletion(range.token(grandParentSemicolon));
      }
    });
  }

  VariableDeclaration? _next(
    NodeList<VariableDeclaration> variables,
    VariableDeclaration variable,
  ) {
    var i = variables.indexOf(variable);
    return i < variables.length - 1 ? variables[i + 1] : null;
  }

  VariableDeclaration? _previous(
    NodeList<VariableDeclaration> variables,
    VariableDeclaration variable,
  ) {
    var i = variables.indexOf(variable);
    return i > 0 ? variables[i - 1] : null;
  }
}

class _ReturnVisitor extends RecursiveAstVisitor<void> {
  int _count = 0;

  bool get noReturnFounds => _count == 0;

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    _count++;
    super.visitExpressionFunctionBody(node);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    // Inner function expressions are not counted.
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    _count++;
    super.visitReturnStatement(node);
  }
}
