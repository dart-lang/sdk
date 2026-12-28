// Copyright (c) 2014, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:collection';

import 'package:analysis_server/src/protocol_server.dart' hide Element;
import 'package:analysis_server/src/services/correction/name_suggestion.dart';
import 'package:analysis_server/src/services/correction/status.dart';
import 'package:analysis_server/src/services/correction/util.dart';
import 'package:analysis_server/src/services/refactoring/legacy/naming_conventions.dart';
import 'package:analysis_server/src/services/refactoring/legacy/refactoring.dart';
import 'package:analysis_server/src/services/refactoring/legacy/refactoring_internal.dart';
import 'package:analysis_server/src/utilities/extensions/ast.dart';
import 'package:analysis_server/src/utilities/strings.dart';
import 'package:analysis_server_plugin/edit/correction_utils.dart';
import 'package:analyzer/dart/analysis/code_style_options.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer/src/generated/java_core.dart';
import 'package:analyzer/src/utilities/dot_shorthands.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

const String _tokenSeparator = '\uFFFF';

/// [ExtractLocalRefactoring] implementation.
class ExtractLocalRefactoringImpl extends RefactoringImpl
    implements ExtractLocalRefactoring {
  final ResolvedUnitResult resolveResult;
  final int selectionOffset;
  final int selectionLength;
  late SourceRange selectionRange;
  final CorrectionUtils utils;

  late String name;
  bool extractAll = true;
  @override
  final List<int> coveringExpressionOffsets = <int>[];
  @override
  final List<int> coveringExpressionLengths = <int>[];
  @override
  final List<String> names = <String>[];
  @override
  final List<int> offsets = <int>[];
  @override
  final List<int> lengths = <int>[];

  FunctionBody? coveringFunctionBody;
  Expression? singleExpression;
  String? stringLiteralPart;
  final List<SourceRange> occurrences = <SourceRange>[];
  final Map<Element, int> elementIds = <Element, int>{};
  Set<String> _excludedVariableNames = <String>{};

  new(this.resolveResult, this.selectionOffset, this.selectionLength)
    : selectionRange = SourceRange(selectionOffset, selectionLength),
      utils = CorrectionUtils(resolveResult);

  CodeStyleOptions get codeStyleOptions => resolveResult.session.analysisContext
      .getAnalysisOptionsForFile(resolveResult.file)
      .codeStyleOptions;

  String get file => resolveResult.path;

  LibraryFragment get libraryFragment => unit.declaredFragment!;

  @override
  String get refactoringName => 'Extract Local Variable';

  CompilationUnit get unit => resolveResult.unit;

  String get _declarationKeywordAndType {
    bool useConst;
    bool dotShorthandRequiresType;
    var expression = singleExpression;
    if (expression != null) {
      useConst = stringLiteralPart == null && expression.inConstantContext;
      // If the expression that we're extracting is a dot shorthand or we have a
      // dependent dot shorthand, we need to retain the type in the new
      // declaration.
      dotShorthandRequiresType =
          isDotShorthand(expression) || hasDependentDotShorthand(expression);
    } else {
      dotShorthandRequiresType = false;
      useConst = false;
    }

    String? typeString;
    if (codeStyleOptions.specifyTypes || dotShorthandRequiresType) {
      typeString = expression != null
          ? expression.staticType?.getDisplayString()
          : stringLiteralPart != null
          ? 'String'
          : null;
    }

    var useFinal = codeStyleOptions.makeLocalsFinal;
    if (useConst) {
      return typeString != null ? 'const $typeString' : 'const';
    } else if (useFinal) {
      return typeString != null ? 'final $typeString' : 'final';
    } else {
      return typeString ?? 'var';
    }
  }

  Future<void> buildChange({required ChangeBuilder builder}) async {
    // Prepare the list of occurrences that will be replaced.
    var occurrences = extractAll ? this.occurrences : [selectionRange];
    occurrences.sort((a, b) => a.offset - b.offset);

    // If the whole expression of a statement is selected, like '1 + 2',
    // then convert it into a variable declaration statement.
    var singleExpression = this.singleExpression;
    if (singleExpression != null &&
        singleExpression.parent is ExpressionStatement &&
        occurrences.length == 1) {
      var keywordAndType = _declarationKeywordAndType;
      var declarationCode = '$keywordAndType $name = ';
      await builder.addDartFileEdit(libraryFragment.source.fullName, (builder) {
        builder.addSimpleInsertion(singleExpression.offset, declarationCode);
      });
      return;
    }

    // Add the declaration of the variable.
    var keywordAndType = _declarationKeywordAndType;
    var declarationPrefix = '$keywordAndType ';
    String declarationInitializer;
    if (stringLiteralPart != null) {
      // TODO(dantup): This does not correctly handle escaping (for example
      //  unescaped single quotes in a double quoted string).
      declarationInitializer = " = '$stringLiteralPart';";
    } else {
      var initializerCode = utils.getRangeText(selectionRange);
      declarationInitializer = ' = $initializerCode;';
    }
    await builder.addDartFileEdit(libraryFragment.source.fullName, (builder) {
      // Prepare the location for the declaration.
      var target = _findDeclarationTarget(occurrences);
      var eol = utils.endOfLine;

      // Insert the variable declaration.
      if (target is Statement) {
        var prefix = utils.getNodePrefix(target);
        builder.addInsertion(target.offset, (builder) {
          builder.write(declarationPrefix);
          builder.addSimpleLinkedEdit(
            'variableName',
            name,
            kind: LinkedEditSuggestionKind.VARIABLE,
            suggestions: names,
          );
          builder.write(declarationInitializer + eol + prefix);
        });
      } else if (target is ExpressionFunctionBody) {
        var prefix = utils.getNodePrefix(target.parent!);
        var indent = utils.oneIndent;
        var expr = target.expression;
        // Replace starting at the `=>`, not at the start of the body, so that
        // a leading `async` modifier is preserved.
        // https://github.com/dart-lang/sdk/issues/39542
        builder.addReplacement(
          range.startStart(target.functionDefinition, expr),
          (builder) {
            builder.write('{$eol$prefix$indent');
            builder.write(declarationPrefix);
            builder.addSimpleLinkedEdit(
              'variableName',
              name,
              kind: LinkedEditSuggestionKind.VARIABLE,
              suggestions: names,
            );
            builder.write(declarationInitializer);
            builder.write('$eol$prefix${indent}return ');
          },
        );
        builder.addSimpleReplacement(
          range.startOffsetEndOffset(expr.end, target.end),
          ';$eol$prefix}',
        );
      }

      // Prepare the replacement for each occurrence of the extracted
      // expression.
      var occurrencePrefix = '';
      var occurrenceSuffix = '';
      if (stringLiteralPart != null) {
        // TODO(dantup): Don't include braces if unnecessary.
        occurrencePrefix = '\${';
        occurrenceSuffix = '}';
      }

      // Replace occurrences of the extracted expression with a reference to the
      // variable.
      for (var range in occurrences) {
        builder.addReplacement(range, (builder) {
          builder.write(occurrencePrefix);
          builder.addSimpleLinkedEdit('variableName', name);
          builder.write(occurrenceSuffix);
        });
      }
    });
  }

  @override
  Future<RefactoringStatus> checkFinalConditions() {
    var result = RefactoringStatus();
    result.addStatus(checkName());
    return Future.value(result);
  }

  @override
  Future<RefactoringStatus> checkInitialConditions() {
    var result = RefactoringStatus();
    // selection
    result.addStatus(_checkSelection());
    if (result.hasFatalError) {
      return Future.value(result);
    }
    // occurrences
    _prepareOccurrences();
    _prepareOffsetsLengths();
    // names
    _excludedVariableNames = unit.findPossibleLocalVariableConflicts(
      selectionOffset,
    );
    _prepareNames();
    // done
    return Future.value(result);
  }

  @override
  RefactoringStatus checkName() {
    var result = RefactoringStatus();
    result.addStatus(validateVariableName(name));
    if (_excludedVariableNames.contains(name)) {
      result.addError(
        formatList("The name '{0}' is already used in the scope.", [name]),
      );
    }
    return result;
  }

  @override
  Future<SourceChange> createChange({ChangeBuilder? builder}) async {
    builder ??= ChangeBuilder(
      session: resolveResult.session,
      defaultEol: utils.endOfLine,
    );
    await buildChange(builder: builder);
    var sourceChange = builder.sourceChange;
    sourceChange.message = refactoringName;
    return sourceChange;
  }

  @override
  bool isAvailable() {
    return !_checkSelection().hasFatalError;
  }

  /// Checks if [selectionRange] selects [Expression] which can be extracted,
  /// and location of this [Expression] in AST allows extracting.
  RefactoringStatus _checkSelection() {
    if (selectionOffset <= 0) {
      return RefactoringStatus.fatal(
        'The selection offset must be greater than zero.',
      );
    }
    if (selectionOffset + selectionLength >= resolveResult.content.length) {
      return RefactoringStatus.fatal(
        'The selection end offset must be less than the length of the file.',
      );
    }

    var selectionStr = utils.getRangeText(selectionRange);

    // exclude whitespaces
    {
      var numLeading = countLeadingWhitespaces(selectionStr);
      var numTrailing = countTrailingWhitespaces(selectionStr);
      var offset = selectionRange.offset + numLeading;
      var end = selectionRange.end - numTrailing;
      selectionRange = SourceRange(offset, end - offset);
    }

    var coveringNode = unit.nodeCovering(
      offset: selectionRange.offset,
      length: selectionRange.length,
    );

    // We need an enclosing function.
    // If it has a block body, we can add a new variable declaration statement
    // into this block.  If it has an expression body, we can convert it into
    // the block body first.
    coveringFunctionBody = coveringNode?.thisOrAncestorOfType<FunctionBody>();
    if (coveringFunctionBody == null) {
      return RefactoringStatus.fatal(
        'An expression inside a function must be selected '
        'to activate this refactoring.',
      );
    }

    // part of string literal
    if (coveringNode is StringLiteral) {
      if (selectionRange.length != 0 &&
          selectionRange.offset > coveringNode.offset &&
          selectionRange.end < coveringNode.end) {
        stringLiteralPart = selectionStr;
        return RefactoringStatus();
      }
    }
    // compute covering expressions
    for (var node = coveringNode; node != null; node = node.parent) {
      var parent = node.parent;
      // skip some nodes
      if (node is ArgumentList ||
          node is AssignmentExpression ||
          node is NamedArgument ||
          node is TypeArgumentList) {
        continue;
      }
      if (node is ConstructorName || node is Label || node is NamedType) {
        singleExpression = null;
        coveringExpressionOffsets.clear();
        coveringExpressionLengths.clear();
        continue;
      }
      // cannot extract the name part of a property access
      if (parent is PrefixedIdentifier && parent.identifier == node ||
          parent is PropertyAccess && parent.propertyName == node) {
        continue;
      }
      // a type name or import prefix that qualifies a static member is not a
      // value, so keep looking for the enclosing expression
      if (_isStaticQualifier(node)) {
        continue;
      }
      // stop if not an Expression
      if (node is! Expression) {
        break;
      }
      // stop at void method invocations
      if (node is MethodInvocation) {
        var invocation = node;
        var element = invocation.methodName.element;
        if (element is ExecutableElement && element.returnType2 is VoidType) {
          if (singleExpression == null) {
            return RefactoringStatus.fatal(
              'Cannot extract the void expression.',
              newLocation_fromNode(node),
            );
          }
          break;
        }
      }
      // fatal selection problems
      if (coveringExpressionOffsets.isEmpty) {
        if (node is SimpleIdentifier) {
          if (node.inDeclarationContext()) {
            return RefactoringStatus.fatal(
              'Cannot extract the name part of a declaration.',
              newLocation_fromNode(node),
            );
          }
          var element = node.element;
          if (element is LocalFunctionElement ||
              element is MethodElement ||
              element is TopLevelFunctionElement) {
            continue;
          }
        }
        if (parent is AssignmentExpression && parent.leftHandSide == node) {
          return RefactoringStatus.fatal(
            'Cannot extract the left-hand side of an assignment.',
            newLocation_fromNode(node),
          );
        }
      }
      // set selected expression
      singleExpression ??= node;
      // add the expression range
      coveringExpressionOffsets.add(node.offset);
      coveringExpressionLengths.add(node.length);
    }
    // single node selected
    if (singleExpression != null) {
      selectionRange = range.node(singleExpression!);
      return RefactoringStatus();
    }
    // invalid selection
    return RefactoringStatus.fatal(
      'Expression must be selected to activate this refactoring.',
    );
  }

  /// Return an unique identifier for the given [Element], or `null` if
  /// [element] is `null`.
  int? _encodeElement(Element? element) {
    if (element == null) {
      return null;
    }
    var id = elementIds[element];
    if (id == null) {
      id = elementIds.length;
      elementIds[element] = id;
    }
    return id;
  }

  /// Returns an [Element]-sensitive encoding of [tokens].
  /// Each [Token] with a [LocalVariableElement] has a suffix of the element
  /// ID.
  ///
  /// So, we can distinguish different local variables with the same name, if
  /// there are multiple variables with the same name are declared in the
  /// function we are searching occurrences in.
  String _encodeExpressionTokens(Expression expr, List<Token> tokens) {
    // prepare Token -> LocalElement map
    Map<Token, Element> map = HashMap<Token, Element>(
      equals: (Token a, Token b) => a.lexeme == b.lexeme,
      hashCode: (Token t) => t.lexeme.hashCode,
    );
    expr.accept(_TokenLocalElementVisitor(map));
    // map and join tokens
    var result = tokens
        .map((Token token) {
          var tokenString = token.lexeme;
          // append token's Element id
          var element = map[token];
          if (element != null) {
            var elementId = _encodeElement(element);
            if (elementId != null) {
              tokenString += '-$elementId';
            }
          }
          // done
          return tokenString;
        })
        .join(_tokenSeparator);
    return result + _tokenSeparator;
  }

  /// Return the [AstNode] to defined the variable before.
  /// It should be accessible by all the given [occurrences].
  AstNode? _findDeclarationTarget(List<SourceRange> occurrences) {
    var nodes = _findNodes(occurrences);
    var commonParent = getNearestCommonAncestor(nodes);
    // Block
    if (commonParent is Block) {
      var firstParents = getParents(nodes[0]);
      var commonIndex = firstParents.indexOf(commonParent);
      return firstParents[commonIndex + 1];
    }
    // SwitchCase, SwitchPatternCase
    if (commonParent != null) {
      if (commonParent is SwitchCase || commonParent is SwitchPatternCase) {
        var firstParents = getParents(nodes[0]);
        var commonIndex = firstParents.indexOf(commonParent);
        return firstParents[commonIndex + 1];
      }
    }
    // ExpressionFunctionBody
    var expressionBody = _getEnclosingExpressionBody(commonParent);
    if (expressionBody != null) {
      return expressionBody;
    }
    // single Statement
    AstNode? target = commonParent?.thisOrAncestorOfType<Statement>();
    while (target != null) {
      var parent = target.parent;
      if (parent is Block ||
          parent is SwitchCase ||
          parent is SwitchPatternCase) {
        break;
      }
      target = parent;
    }
    return target;
  }

  /// Returns [AstNode]s at the offsets of the given [SourceRange]s.
  List<AstNode> _findNodes(List<SourceRange> ranges) {
    var nodes = <AstNode>[];
    for (var range in ranges) {
      var node = unit.nodeCovering(offset: range.offset)!;
      nodes.add(node);
    }
    return nodes;
  }

  /// Returns the [ExpressionFunctionBody] that encloses [node], or `null`
  /// if [node] is not enclosed with an [ExpressionFunctionBody].
  ExpressionFunctionBody? _getEnclosingExpressionBody(AstNode? node) {
    while (node != null) {
      if (node is Statement) {
        return null;
      }
      if (node is ExpressionFunctionBody) {
        return node;
      }
      node = node.parent;
    }
    return null;
  }

  /// Whether [node] is a type name or an import prefix that qualifies a
  /// static member access, such as `A` in `A.foo()`, `A.bar` or `p.A.foo()`,
  /// or `p` in `p.A.foo()`.
  bool _isStaticQualifier(AstNode node) {
    if (node is! Identifier) {
      return false;
    }
    var element = node.element;
    if (element is PrefixElement) {
      return true;
    }
    if (element is! InterfaceElement &&
        element is! ExtensionElement &&
        element is! TypeAliasElement) {
      return false;
    }
    var parent = node.parent;
    return parent is MethodInvocation && parent.target == node ||
        parent is PrefixedIdentifier && parent.prefix == node ||
        parent is PropertyAccess && parent.target == node;
  }

  void _prepareNames() {
    names.clear();
    var stringLiteralPart = this.stringLiteralPart;
    var singleExpression = this.singleExpression;
    if (stringLiteralPart != null) {
      names.addAll(
        getVariableNameSuggestionsForText(
          stringLiteralPart,
          _excludedVariableNames.contains,
        ),
      );
    } else if (singleExpression != null) {
      names.addAll(
        getVariableNameSuggestionsForExpression(
          singleExpression.staticType,
          singleExpression,
          _excludedVariableNames.contains,
        ),
      );
    }
  }

  /// Prepares all occurrences of the source which matches given selection,
  /// sorted by offsets.
  void _prepareOccurrences() {
    occurrences.clear();
    elementIds.clear();

    // prepare selection
    String? selectionSource;
    var singleExpression = this.singleExpression;
    if (singleExpression != null) {
      var tokens = singleExpression.tokens;
      selectionSource = _encodeExpressionTokens(singleExpression, tokens);
    }
    // visit function
    coveringFunctionBody!.accept(
      _OccurrencesVisitor(this, occurrences, selectionSource, unit.featureSet),
    );
  }

  void _prepareOffsetsLengths() {
    offsets.clear();
    lengths.clear();
    for (var occurrence in occurrences) {
      offsets.add(occurrence.offset);
      lengths.add(occurrence.length);
    }
  }
}

class _OccurrencesVisitor extends GeneralizingAstVisitor<void> {
  final ExtractLocalRefactoringImpl ref;
  final List<SourceRange> occurrences;
  final String? selectionSource;
  final FeatureSet featureSet;

  new(this.ref, this.occurrences, this.selectionSource, this.featureSet);

  @override
  void visitExpression(Expression node) {
    _tryToFindOccurrence(node);
    super.visitExpression(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    var parent = node.parent;
    if (parent is AssignmentExpression && parent.leftHandSide == node) {
      return;
    }
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitStringLiteral(StringLiteral node) {
    var stringLiteralPart = ref.stringLiteralPart;
    if (stringLiteralPart != null) {
      var length = stringLiteralPart.length;
      var value = ref.utils.getNodeText(node);
      var lastIndex = 0;
      while (true) {
        var index = value.indexOf(stringLiteralPart, lastIndex);
        if (index == -1) {
          break;
        }
        lastIndex = index + length;
        var start = node.offset + index;
        var range = SourceRange(start, length);
        occurrences.add(range);
      }
      return;
    }
    visitExpression(node);
  }

  void _addOccurrence(SourceRange range) {
    if (range.intersects(ref.selectionRange)) {
      occurrences.add(ref.selectionRange);
    } else {
      occurrences.add(range);
    }
  }

  void _tryToFindOccurrence(Expression node) {
    var nodeSource = ref._encodeExpressionTokens(node, node.tokens);
    if (nodeSource == selectionSource) {
      _addOccurrence(range.node(node));
    }
  }
}

class _TokenLocalElementVisitor extends RecursiveAstVisitor<void> {
  final Map<Token, Element> map;

  new(this.map);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    var element = node.element;
    if (element is LocalVariableElement) {
      map[node.token] = element;
    }
  }
}
