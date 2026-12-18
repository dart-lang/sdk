// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/scanner/token.dart';
import 'package:analysis_server/src/services/correction/assist.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_dart.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

import '../fix.dart';

class ConvertIntoBlockBody extends ResolvedCorrectionProducer {
  /// The kind of correction to be made.
  final _CorrectionKind _correctionKind;

  @override
  CorrectionApplicability applicability;

  /// Initialize a newly created instance that adds a function body.
  new missingBody({required super.context})
    : _correctionKind = _CorrectionKind.missingBody,
      applicability = CorrectionApplicability.singleLocation;

  /// Initialize a newly created instance that converts the set literal to
  /// a function body.
  new setLiteral({required super.context})
    : _correctionKind = _CorrectionKind.setLiteral,
      applicability = CorrectionApplicability.automatically;

  @override
  AssistKind get assistKind => DartAssistKind.convertIntoBlockBody;

  @override
  FixKind get fixKind => DartFixKind.convertIntoBlockBody;

  @override
  FixKind get multiFixKind => DartFixKind.convertIntoBlockBodyMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    if (_correctionKind == _CorrectionKind.missingBody) {
      await _computeMissingBody(builder);
    } else {
      await _computeSetLiteral(builder);
    }
  }

  Future<void> _computeMissingBody(ChangeBuilder builder) async {
    var body = getEnclosingFunctionBody();
    if (body != null) {
      if (!body.isGenerator) {
        await _computeMissingFunctionBody(builder, body);
      }
      return;
    }

    var container = node.thisOrAncestorOfType<CompilationUnitMember>();
    if (container != null) {
      await _computeMissingContainerBody(builder, container);
    }
  }

  Future<void> _computeMissingContainerBody(
    ChangeBuilder builder,
    CompilationUnitMember container,
  ) async {
    var body = switch (container) {
      ClassDeclaration() => container.body,
      EnumDeclaration() => container.body,
      ExtensionDeclaration() => container.body,
      ExtensionTypeDeclaration() => container.body,
      MixinDeclaration() => container.body,
      _ => null,
    };
    if (body == null) {
      return;
    }
    if (body is EmptyClassBody || body is EmptyEnumBody) {
      var bodyRange = body.sourceRange;
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(bodyRange, ' {}');
      });
    }
  }

  Future<void> _computeMissingFunctionBody(
    ChangeBuilder builder,
    FunctionBody body,
  ) async {
    List<String>? codeLines;

    CommentToken? afterKeywordComments;
    CommentToken? beforeLinesComment;
    CommentToken? afterLinesComment;
    if (body is ExpressionFunctionBody) {
      afterKeywordComments = body.functionDefinition.precedingComments;
      beforeLinesComment = body.functionDefinition.next?.precedingComments;
      afterLinesComment = body.semicolon?.precedingComments;
      codeLines = _getCodeForFunctionBody(body);
    } else if (body is EmptyFunctionBody) {
      afterLinesComment = body.semicolon.precedingComments;
      codeLines = _getCodeForEmptyBody(body);
    }
    if (codeLines == null) return;

    // prepare prefix
    var prefix = utils.getNodePrefix(body.parent!);
    var indent = utils.oneIndent;
    var beginToken = body.beginToken;
    SourceRange sourceRange;
    bool writeLeadingSpace;
    if (body is EmptyFunctionBody || beginToken.precedingComments == null) {
      sourceRange = range.endEnd(beginToken.previous!, body);
      writeLeadingSpace = true;
    } else {
      sourceRange = range.startEnd(beginToken, body);
      writeLeadingSpace = false;
    }

    await builder.addDartFileEdit(file, (builder) {
      builder.addReplacement(sourceRange, (builder) {
        if (writeLeadingSpace) builder.write(' ');
        if (body.isAsynchronous) {
          builder.write('async ');
        }
        if (body.keyword != null) {
          builder.writeComment(
            afterKeywordComments,
            prefix: prefix,
            after: AfterCommentWrite.space,
          );
        }
        builder.writeln('{');
        if (beforeLinesComment != null) {
          builder.write('$prefix$indent');
          builder.writeComment(
            beforeLinesComment,
            prefix: prefix,
            after: AfterCommentWrite.newLine,
            indentTrailingNewLine: false,
          );
        }
        for (var (index, line) in codeLines!.indexed) {
          // `writeComment` already wrote the prefix after its trailing new line.
          if (index == 0 && beforeLinesComment != null) {
            builder.write(indent);
          } else {
            builder.write('$prefix$indent');
          }
          if (index < codeLines.length - 1) {
            builder.writeln(line);
          } else {
            builder.write(line);
          }
        }
        builder.selectHere();
        builder.writeln();
        if (afterLinesComment != null) {
          builder.write('$prefix$indent');
          builder.writeComment(
            afterLinesComment,
            prefix: prefix,
            after: AfterCommentWrite.newLine,
            indentTrailingNewLine: false,
          );
          builder.write('}');
        } else {
          builder.write('$prefix}');
        }
      });
    });
  }

  Future<void> _computeSetLiteral(ChangeBuilder builder) async {
    var node = this.node;
    if (node is! SetOrMapLiteral || !node.isSet) return;
    var parent = node.parent;
    if (parent is! ExpressionFunctionBody) return;
    var functionDefinition = parent.functionDefinition;
    var elements = node.elements;
    await builder.addDartFileEdit(file, (builder) {
      var next = functionDefinition.next!;
      builder.addDeletion(
        range.startStart(functionDefinition, next.precedingComments ?? next),
      );

      for (var element in elements) {
        bool isCommaAdded;
        if (element is IfElement) {
          builder.addSimpleInsertion(element.thenElement.end, ';');
          var elseElement = element.elseElement;
          if (elseElement != null) {
            builder.addSimpleInsertion(elseElement.end, ';');
          }
          isCommaAdded = true;
        } else if (element is ForElement) {
          builder.addSimpleInsertion(element.body.end, ';');
          isCommaAdded = true;
        } else {
          isCommaAdded = false;
        }
        var endToken = element.endToken;
        var next = endToken.next;
        if (next?.type == TokenType.COMMA) {
          builder.addSimpleReplacement(
            range.token(next!),
            isCommaAdded ? '' : ';',
          );
        } else if (!isCommaAdded) {
          builder.addSimpleInsertion(endToken.end, ';');
        }
      }

      var semiColon = parent.semicolon;
      if (semiColon != null) {
        var precedingComments = semiColon.precedingComments;
        var next = precedingComments?.next;
        while (next is CommentToken) {
          precedingComments = next;
          next = next.next;
        }
        builder.addDeletion(
          range.endEnd(precedingComments ?? semiColon.previous!, semiColon),
        );
      }
    });
  }

  List<String>? _getCodeForEmptyBody(EmptyFunctionBody body) {
    var functionElement = _getFunctionElement(body.parent);
    if (functionElement == null) return null;

    var lines = ['// TODO: implement ${functionElement.displayName}'];

    var returnValueType = functionElement.returnType2;
    if (returnValueType is! VoidType) {
      lines.add('throw UnimplementedError();');
    }
    return lines;
  }

  List<String>? _getCodeForFunctionBody(ExpressionFunctionBody body) {
    var returnValue = body.expression;

    // Return expressions can be quite large, e.g. Flutter build() methods.
    // It is surprising to see this Quick Assist deep in the function body.
    if (selectionOffset >= returnValue.offset) {
      return null;
    }

    var functionElement = _getFunctionElement(body.parent);
    if (functionElement == null) return null;

    var returnValueType = returnValue.typeOrThrow;
    var returnValueCode = utils.getNodeText(returnValue);
    var returnCode = '';
    if (returnValueType is! VoidType &&
        !returnValueType.isBottom &&
        functionElement.returnType2 is! VoidType) {
      returnCode = 'return ';
    }
    returnCode += '$returnValueCode;';
    return [returnCode];
  }

  ExecutableElement? _getFunctionElement(AstNode? node) {
    if (node is MethodDeclaration) {
      return node.declaredFragment?.element;
    } else if (node is ConstructorDeclaration) {
      return node.declaredFragment?.element;
    } else if (node is FunctionExpression) {
      return node.declaredFragment?.element;
    } else if (node is PrimaryConstructorBody) {
      return node.declaration?.declaredFragment?.element;
    }
    return null;
  }
}

/// The kinds of corrections supported by [ConvertIntoBlockBody].
enum _CorrectionKind { missingBody, setLiteral }
