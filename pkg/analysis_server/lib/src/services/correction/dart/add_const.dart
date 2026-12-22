// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server/src/utilities/extensions/ast.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/protocol/protocol_common.dart';
import 'package:analyzer_plugin/src/utilities/change_builder/change_builder_dart.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:linter/src/diagnostic.dart' as diag;

/// Adds a `const` modifier to make a constructor, pattern, expression, or
/// variable declaration constant.
///
/// Depending on the target construct, this correction:
///
/// * Adds `const` to a constructor or primary constructor declaration (for
///   example, `A();` becomes `const A();`, and `class A();` becomes
///   `class const A();`).
/// * Makes a pattern expression a valid constant pattern by adding `const`
///   before it, or by wrapping a generic type literal, binary expression, or
///   prefix expression in `const (...)`, reusing existing parentheses when
///   present (for example, `case 5 * 5:` and `case (5 * 5):` become
///   `case const (5 * 5):`, and `case List<A>:` becomes
///   `case const (List<A>):`).
/// * Adds `const` before a list, set, or map literal, a constructor
///   invocation without a `new` keyword, or a dot-shorthand constructor
///   invocation (for example, `[]` becomes `const []`, `C()` becomes
///   `const C()`, and `.new()` becomes `const .new()`), removing any nested
///   `const` keywords that become redundant outside of closures.
/// * Replaces `final` with `const` on a non-`late` top-level, local, or
///   `static` field declaration initialized by a constructor invocation when
///   the `prefer_const_declarations` lint is enabled and every variable in
///   the declaration list can be made `const` (for example, `final c = C();`
///   becomes `const c = C();`). Instance fields instead receive `const` on
///   the initializer.
///
/// When applied across a file, avoids inserting a redundant `const` on an
/// expression if an enclosing expression or variable declaration was already
/// made `const` in the same edit.
class AddConst extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  FixKind get fixKind => DartFixKind.addConst;

  @override
  FixKind get multiFixKind => DartFixKind.addConstMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var targetNode = _computeTargetNode();
    if (targetNode == null) {
      return;
    }

    if (targetNode is PrimaryConstructorDeclaration) {
      var offset = targetNode.offset;
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleInsertion(offset, 'const ');
      });
      return;
    }

    if (targetNode is ConstructorDeclaration) {
      var offset = targetNode.firstTokenAfterCommentAndMetadata.offset;
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleInsertion(offset, 'const ');
      });
      return;
    }

    Future<void> addParensAndConst(AstNode parent) async {
      var offset = parent.offset;
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleInsertion(offset + parent.length, ')');
        builder.addSimpleInsertion(offset, 'const (');
      });
    }

    if (targetNode is ConstantPattern) {
      var expression = targetNode.expression;
      var canBeConst = expression.canBeConst;
      if (canBeConst) {
        await builder.addDartFileEdit(file, (builder) {
          var offset = expression.offset;
          builder.addSimpleInsertion(offset, 'const ');
        });
      } else if (expression is TypeLiteral) {
        var parent = targetNode.parent!;
        if (parent is ParenthesizedPattern) {
          await builder.addDartFileEdit(file, (builder) {
            builder.addSimpleInsertion(parent.offset, 'const ');
          });
        } else {
          await addParensAndConst(parent);
        }
      }
      return;
    }
    if (targetNode case BinaryExpression() || PrefixExpression()) {
      var parent = targetNode.parent!;
      if (parent.parent is ParenthesizedPattern) {
        // Add `const`.
        var offset = parent.parent!.offset;
        await builder.addDartFileEdit(file, (builder) {
          builder.addSimpleInsertion(offset, 'const ');
        });
      } else {
        // Add `const` and parentheses.
        await addParensAndConst(parent);
      }
      return;
    }

    if (targetNode is ListLiteral) {
      await _insertBeforeNode(builder, targetNode);
      return;
    }
    if (targetNode is SetOrMapLiteral) {
      await _insertBeforeNode(builder, targetNode);
      return;
    }
    if (targetNode
        case InstanceCreationExpression(:var parent, :var keyword) ||
            DotShorthandConstructorInvocation(
              :var parent,
              constKeyword: var keyword,
            )) {
      var preferConstDeclarations = getCodeStyleOptions(unitResult.file)
          .preferConstDeclarations;

      if (parent is VariableDeclaration && preferConstDeclarations) {
        if (parent.parent
            case VariableDeclarationList(
              :var finalKeyword?,
              :var variables,
              parent: var declaration,
            )
            when _declarationListIsFullyConst(variables)) {
          if (declaration is! FieldDeclaration || declaration.isStatic) {
            await builder.addDartFileEdit(file, (builder) {
              builder.addSimpleReplacement(range.token(finalKeyword), 'const');
            });
            return;
          }
        }
      }
      if (keyword == null && targetNode is Expression) {
        await _insertBeforeNode(builder, targetNode);
        return;
      }
    }
  }

  /// Computes the node which this correction should treat as the target.
  AstNode? _computeTargetNode() {
    AstNode? targetNode = node;
    if (targetNode is SimpleIdentifier) {
      targetNode = targetNode.parent;
    }
    if (targetNode is FormalParameterList) {
      targetNode = targetNode.parent;
    }
    if (targetNode is TypeArgumentList) {
      while (targetNode is! CompilationUnit && targetNode is! ConstantPattern) {
        targetNode = targetNode?.parent;
      }
    }
    if (targetNode is CompilationUnit) {
      return null;
    }
    if (targetNode is NamedType) {
      targetNode = targetNode.parent;
    }
    if (targetNode is ConstructorName) {
      targetNode = targetNode.parent;
    }
    if (targetNode is PrimaryConstructorName) {
      targetNode = targetNode.parent;
    }
    return targetNode;
  }

  /// Considers if the given [variables] to be declared with `const` if all of
  /// them are contained in the list of errors that suggest using `const` (
  /// `prefer_const_constructors` triggers).
  ///
  /// This is used to determine if a `const` keyword should be added to a
  /// variable declaration list. E.g.:
  ///
  /// ```dart
  /// final a = 1, b = 2;
  /// ```
  ///
  /// Would then be transformed to:
  ///
  /// ```dart
  /// const a = 1, b = 2;
  /// ```
  ///
  /// If not all of the variables are contained in the list of errors that
  /// suggest using `const` then the `const` keyword should not be added. E.g.:
  ///
  /// ```dart
  /// class C {
  ///   const C();
  /// }
  /// final c = C(), d = Future.value(1);
  /// ```
  ///
  /// Would be transformed to:
  ///
  /// ```dart
  /// final c = const C(), d = Future.value(1);
  /// ```
  ///
  /// If other diagnostics are to be fixed with this CorrectionProducer the
  /// inner test for `prefer_const_constructors` will need to be amended.
  bool _declarationListIsFullyConst(NodeList<VariableDeclaration> variables) {
    var diagnostics = [
      ...unitResult.diagnostics.where(
        (error) => error.diagnosticCode == diag.preferConstConstructors,
      ),
    ];
    var ranges = diagnostics.map(range.diagnostic);
    var variablesRanges = variables.map((v) => range.node(v.initializer ?? v));
    // If each of the variable ranges is contained in the list of error ranges.
    return variablesRanges.every(ranges.contains);
  }

  /// Inserts `const ` before [targetNode].
  Future<void> _insertBeforeNode(
    ChangeBuilder builder,
    Expression targetNode,
  ) async {
    var finder = _ConstRangeFinder();
    targetNode.accept(finder);
    await builder.addDartFileEdit(file, (builder) {
      if (builder is DartFileEditBuilderImpl &&
          _isAncestorConstant(builder.fileEdit.edits, targetNode)) {
        return;
      }
      builder.addSimpleInsertion(targetNode.offset, 'const ');
      for (var range in finder.ranges) {
        builder.addDeletion(range);
      }
    });
  }

  /// Returns whether any [edits] start with 'const' and have the same offset as
  /// one of [targetNode]s ancestors.
  bool _isAncestorConstant(List<SourceEdit> edits, Expression targetNode) {
    var child = targetNode.parent;
    var editsWhichStartWithConst = edits
        .where((e) => e.replacement.startsWith('const'))
        .toList();
    if (editsWhichStartWithConst.isEmpty) {
      return false;
    }
    while (child is Expression ||
        child is ArgumentList ||
        child is VariableDeclaration ||
        child is VariableDeclarationList) {
      if (editsWhichStartWithConst.any((e) => e.offset == child!.offset)) {
        return true;
      }
      child = child!.parent;
    }
    return false;
  }
}

class _ConstRangeFinder extends RecursiveAstVisitor<void> {
  final List<SourceRange> ranges = [];

  @override
  void visitFunctionExpression(FunctionExpression node) {
    // Stop visiting when we get to a closure.
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _removeKeyword(node.keyword);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitListLiteral(ListLiteral node) {
    _removeKeyword(node.constKeyword);
    super.visitListLiteral(node);
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    _removeKeyword(node.constKeyword);
    super.visitSetOrMapLiteral(node);
  }

  void _removeKeyword(Token? keyword) {
    if (keyword != null && keyword.type == Keyword.CONST) {
      ranges.add(range.startStart(keyword, keyword.next!));
    }
  }
}
