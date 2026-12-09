// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/namespace.dart';
import 'package:analysis_server/src/utilities/extensions/element.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/source/source.dart';
import 'package:analyzer/src/dart/ast/element_locator.dart';
import 'package:analyzer/src/dart/ast/token.dart';
import 'package:analyzer/src/utilities/extensions/ast.dart';
import 'package:analyzer/src/utilities/extensions/collection.dart';
import 'package:analyzer/src/utilities/extensions/element.dart';

/// Returns the names referenced without a prefix, and the names of the
/// variables declared, in the [Block] enclosing [node].
Set<String> _namesReferencedInEnclosingBlock(AstNode node) {
  var enclosingBlock = node.thisOrAncestorOfType<Block>();
  if (enclosingBlock == null) {
    return {};
  }

  var visitor = _ReferencedUnprefixedNamesCollector();
  enclosingBlock.accept(visitor);
  return visitor.names;
}

class ThrowStatement {
  final ExpressionStatement statement;
  final ThrowExpression expression;

  new({required this.statement, required this.expression});
}

class _ReferencedUnprefixedNamesCollector extends RecursiveAstVisitor<void> {
  final Set<String> names = <String>{};

  @override
  void visitNamedType(NamedType node) {
    if (node.importPrefix == null) {
      names.add(node.name.lexeme);
    }

    super.visitNamedType(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (!_isPrefixed(node) && !_isLabelName(node)) {
      names.add(node.name);
    }
  }

  @override
  visitVariableDeclaration(VariableDeclaration node) {
    names.add(node.name.lexeme);
    return super.visitVariableDeclaration(node);
  }

  static bool _isLabelName(SimpleIdentifier node) {
    return node.parent is Label;
  }

  static bool _isPrefixed(SimpleIdentifier node) {
    var parent = node.parent;
    return parent is ConstructorName && parent.name == node ||
        parent is MethodInvocation &&
            parent.methodName == node &&
            parent.realTarget != null ||
        parent is PrefixedIdentifier && parent.identifier == node ||
        parent is PropertyAccess && parent.target == node;
  }
}

extension AnnotatedNodeExtension on AnnotatedNode {
  /// Return the first token in this node that is not a comment.
  Token get firstNonCommentToken {
    var metadata = this.metadata;
    if (metadata.isEmpty) {
      return firstTokenAfterCommentAndMetadata;
    }
    return metadata.beginToken!;
  }
}

extension AstNodeExtension on AstNode {
  /// The annotation whose name is, or contains, this identifier.
  ///
  /// The name of an annotation is its `name` and, if present, its
  /// `constructorName`, which is the third identifier of `@p.C.name` whether
  /// or not it names a constructor.
  ///
  /// An undefined name in an annotation is reported at the name, with the
  /// same diagnostic as any other reference to it. But an annotation can
  /// reference only a constant variable or a constant constructor, so fixes
  /// use this to skip what the annotation can't use, such as fields, getters,
  /// or parameters, and to look at the whole annotation, for example whether
  /// it has arguments.
  Annotation? get annotationContainingName {
    var name = switch (this) {
      SimpleIdentifier(:PrefixedIdentifier parent) => parent,
      Identifier self => self,
      _ => null,
    };
    if (name?.parent case Annotation annotation
        when identical(annotation.name, name) ||
            identical(annotation.constructorName, name)) {
      return annotation;
    }
    return null;
  }

  /// Return the [IfStatement] associated with `this`.
  IfStatement? get enclosingIfStatement {
    for (var node in withAncestors) {
      if (node is IfStatement) {
        return node;
      } else if (node is! Expression) {
        return null;
      }
    }
    return null;
  }

  /// Return `true` if this node has an `override` annotation.
  bool get hasOverride {
    if (this is AnnotatedNode) {
      for (var annotation in metadata) {
        if (annotation.name.name == 'override' &&
            annotation.arguments == null) {
          return true;
        }
      }
    }
    return false;
  }

  bool get inAsyncMethodOrFunction {
    var body = thisOrAncestorOfType<FunctionBody>();
    return body != null && body.isAsynchronous && body.star == null;
  }

  bool get inAsyncStarOrSyncStarMethodOrFunction {
    var body = thisOrAncestorOfType<FunctionBody>();
    return body != null && body.keyword != null && body.star != null;
  }

  bool get inCatchClause => thisOrAncestorOfType<CatchClause>() != null;

  bool get inClassMemberBody {
    var node = this;
    while (true) {
      var body = node.thisOrAncestorOfType<FunctionBody>();
      if (body == null) {
        return false;
      }
      var parent = body.parent;
      if (parent is ConstructorDeclaration || parent is MethodDeclaration) {
        return true;
      } else if (parent == null) {
        return false;
      }
      node = parent;
    }
  }

  bool get inDoLoop => thisOrAncestorOfType<DoStatement>() != null;

  bool get inForLoop =>
      thisOrAncestorMatching((p) => p is ForStatement) != null;

  bool get inLoop => inDoLoop || inForLoop || inWhileLoop;

  bool get inSwitch => thisOrAncestorOfType<SwitchStatement>() != null;

  bool get inWhileLoop => thisOrAncestorOfType<WhileStatement>() != null;

  /// The [Token]s contained within `this`.
  List<Token> get tokens {
    var result = <Token>[];
    for (var token = beginToken; ; token = token.next!) {
      result.add(token);
      if (token == endToken) {
        break;
      }
    }
    return result;
  }

  /// Returns the [ExpressionStatement] associated with `this` if `this` points
  /// to the identifier for a simple `print`, and `null` otherwise.
  ExpressionStatement? findSimplePrintInvocation() {
    var parent = this.parent;
    var grandparent = parent?.parent;
    if (this case SimpleIdentifier(:var element)) {
      if (element is TopLevelFunctionElement &&
          element.name == 'print' &&
          element.library.isDartCore &&
          parent is MethodInvocation &&
          grandparent is ExpressionStatement) {
        return grandparent;
      }
    }
    return null;
  }

  /// Returns the element associated with `this`.
  ///
  /// If [useMockForImport] is `true` then a [MockLibraryImportElement] will be
  /// returned when an import directive or a prefix element is associated with
  /// `this`. The rename-prefix refactoring should be updated to not require
  /// this work-around.
  ///
  /// Returns `null` if `this` is `null` or doesn't have an element.
  Element? getElement({bool useMockForImport = false}) {
    AstNode? node = this;
    if (node is DottedName) {
      node = node.parent;
    }
    if (node is StringLiteral && node.parent is UriBasedDirective) {
      return null;
    }

    Element? element;
    if (useMockForImport && node is ImportDirective) {
      element = MockLibraryImportElement(node.libraryImport!);
    } else {
      element = ElementLocator.locate(node);
    }
    if (useMockForImport &&
        node is SimpleIdentifier &&
        element is PrefixElement) {
      element = MockLibraryImportElement(getImportElement(node)!);
    }
    return element;
  }

  /// Returns a predicate that tells whether a new local variable with a given
  /// name, declared in the scope of this node, would conflict with existing
  /// code.
  ///
  /// The name conflicts if it is the name of a local variable, parameter, or
  /// local function in scope here, including one declared later in the same
  /// block. It also conflicts if it is referenced without a prefix in the
  /// enclosing block, because the new variable would capture the reference.
  bool Function(String name) nameConflictPredicateForNewLocal() {
    var scope = enclosingNameScope;
    var referencedNames = _namesReferencedInEnclosingBlock(this);
    return (name) {
      if (referencedNames.contains(name)) {
        return true;
      }
      var element = scope?.lookup(name).getter;
      return element is LocalVariableElement ||
          element is FormalParameterElement ||
          element is LocalFunctionElement;
    };
  }
}

extension BinaryExpressionExtension on BinaryExpression {
  bool get isNotEqNull {
    return operator.type == TokenType.BANG_EQ && rightOperand is NullLiteral;
  }
}

extension CollectionElementExtension on CollectionElement {
  /// Whether this collection element ends with an `if` element that has a
  /// non-synthetic `then` element and no `else` clause, so an `else` keyword
  /// can follow it.
  bool get canHaveTrailingElse {
    CollectionElement finalElement = this;
    while (finalElement is IfElement || finalElement is ForElement) {
      if (finalElement is IfElement) {
        var elseElement = finalElement.elseElement;
        if (elseElement == null) {
          break;
        }
        finalElement = elseElement;
      } else if (finalElement is ForElement) {
        finalElement = finalElement.body;
      }
    }
    return finalElement is IfElement &&
        finalElement.elseKeyword == null &&
        !finalElement.thenElement.isSynthetic;
  }
}

extension CollectionElementListExtension on NodeList<CollectionElement> {
  /// Whether [offset] is immediately after a collection element that can be
  /// followed by an `else` clause (before any comma or closing delimiter).
  bool canHaveTrailingElseAt(int offset) {
    var precedingElement = elementBefore(offset);
    if (precedingElement == null) {
      return false;
    }
    var nextToken = precedingElement.endToken.next;
    if (nextToken != null &&
        !nextToken.isSynthetic &&
        offset > nextToken.offset) {
      return false;
    }
    // If the cursor is directly at the end of `precedingElement` (like
    // `[if (c) a^]`), the user is still completing the `then` element rather
    // than typing after the `if` element.
    var index = indexOf(precedingElement);
    if (precedingElement.end < offset && precedingElement.canHaveTrailingElse) {
      if (nextToken == null || !nextToken.isSynthetic) {
        return true;
      }
      // If recovery inserted a synthetic comma, only treat [offset] as after
      // the `if` element if it hasn't moved into a following element (other
      // than a partial identifier like `[if (true) 1 e^l]`).
      if (index + 1 >= length) {
        return true;
      }
      var nextElement = this[index + 1];
      return offset <= nextElement.offset ||
          (nextElement is SimpleIdentifier && offset <= nextElement.end);
    }
    // If the user has started typing after an `if` element without a comma
    // (like `[if (true) 1 e^]`), recovery parses `e` as the next element with a
    // synthetic comma between them.
    return index > 0 &&
        precedingElement is SimpleIdentifier &&
        precedingElement.end == offset &&
        this[index - 1].endToken.next?.isSynthetic == true &&
        this[index - 1].canHaveTrailingElse;
  }
}

extension CompilationUnitExtension on CompilationUnit {
  /// Return the list of tokens that comprise the file header comment for this
  /// compilation unit.
  ///
  /// If there is no file comment the list will be empty. If the file comment is
  /// a block comment the list will contain a single token. If the file comment
  /// is comprised of one or more single line comments, then the list will
  /// contain all of the tokens, and the comment is assumed to stop at the first
  /// line that contains anything other than a single line comment (either a
  /// blank line, a directive, a declaration, or a multi-line comment). The list
  /// will never include a documentation comment.
  List<Token> get fileHeader {
    var lineInfo = this.lineInfo;
    var firstToken = beginToken;
    if (firstToken.type == TokenType.SCRIPT_TAG) {
      firstToken = firstToken.next!;
    }
    var firstComment = firstToken.precedingComments;
    if (firstComment == null ||
        firstComment.lexeme.startsWith('/**') ||
        firstComment.lexeme.startsWith('///')) {
      return const [];
    } else if (firstComment.lexeme.startsWith('/*')) {
      return [firstComment];
    } else if (!firstComment.lexeme.startsWith('//')) {
      return const [];
    }
    var header = <Token>[firstComment];
    var previousLine = lineInfo.getLocation(firstComment.offset).lineNumber;
    var currentToken = firstComment.next;
    while (currentToken != null) {
      if (!currentToken.lexeme.startsWith('//') ||
          currentToken.lexeme.startsWith('///')) {
        return header;
      }
      var currentLine = lineInfo.getLocation(currentToken.offset).lineNumber;
      if (currentLine != previousLine + 1) {
        return header;
      }
      header.add(currentToken);
      currentToken = currentToken.next;
      previousLine = currentLine;
    }
    return header;
  }

  /// Returns names of elements that might conflict with a new local variable
  /// declared at [offset].
  Set<String> findPossibleLocalVariableConflicts(int offset) {
    var enclosingNode = nodeCovering(offset: offset)!;
    return _namesReferencedInEnclosingBlock(enclosingNode);
  }
}

extension DartPatternExtension on DartPattern {
  /// Whether this pattern (or any nested subpattern) declares at least one
  /// pattern variable.
  bool get hasDeclaredVariable {
    bool visit(AstNode node) => switch (node) {
      DeclaredVariablePattern() => true,
      // Don't descend into the expressions.
      Expression() || TypeAnnotation() => false,
      // Handle nested patterns (for example MapPatternEntry, PatternField)...
      _ => node.childEntities.whereType<AstNode>().any(visit),
    };
    return visit(this);
  }
}

extension DeclaredVariablePatternExtension on DeclaredVariablePattern {
  Token? get finalKeyword {
    return keyword.asFinalKeyword;
  }

  Token? get varKeyword {
    return keyword.asVarKeyword;
  }
}

extension DirectiveExtension on Directive {
  /// If the target imports or exports a [LibraryElement], returns it.
  LibraryElement? get referencedLibrary {
    switch (this) {
      case ExportDirective directive:
        return directive.libraryExport?.exportedLibrary;
      case ImportDirective directive:
        return directive.libraryImport?.importedLibrary;
      default:
        return null;
    }
  }

  /// If [referencedUri] is a [DirectiveUriWithSource], returns the [Source]
  /// from it.
  Source? get referencedSource {
    var uri = referencedUri;
    if (uri is DirectiveUriWithSource) {
      return uri.source;
    }
    return null;
  }

  /// Returns the [DirectiveUri] from the element.
  DirectiveUri? get referencedUri {
    switch (this) {
      case ExportDirective directive:
        return directive.libraryExport?.uri;
      case ImportDirective directive:
        return directive.libraryImport?.uri;
      case PartDirective directive:
        return directive.partInclude?.uri;
      default:
        return null;
    }
  }
}

extension ExpressionExtension on Expression {
  /// The parameter type if this expression is passed as an argument in an
  /// argument list or as the index in an index expression.
  DartType? get argumentParameterType {
    var parent = this.parent;
    if (parent case NamedArgument named) {
      return named.correspondingParameter?.type;
    }
    if (parent is ArgumentList ||
        (parent is IndexExpression && this == parent.index)) {
      return correspondingParameter?.type;
    }
    return null;
  }

  /// Whether this [Expression] should be wrapped with parentheses when we want
  /// to use it as operand of a logical and-expression.
  bool get shouldWrapParenthesisBeforeAnd {
    if (this is! BinaryExpression) {
      return false;
    }
    var precedence = operator.type.precedence;
    return precedence < TokenClass.LOGICAL_AND_OPERATOR.precedence;
  }
}

extension FunctionBodyExtension on FunctionBody {
  bool get isEmpty =>
      this is EmptyFunctionBody ||
      (this is BlockFunctionBody && beginToken.isSynthetic);
}

extension MethodDeclarationExtension on MethodDeclaration {
  Token? get propertyKeywordGet {
    var propertyKeyword = this.propertyKeyword;
    return propertyKeyword != null && propertyKeyword.keyword == Keyword.GET
        ? propertyKeyword
        : null;
  }
}

extension MethodInvocationExtension on MethodInvocation {
  /// Returns whether this expression is an invocation of the method `cast`
  /// from either Iterable`, `List`, `Map`, or `Set`.
  bool get isCastMethodInvocation {
    var element = methodName.element;
    return element is MethodElement && element.isCastMethod;
  }
}

extension NamedTypeExtension on NamedType {
  String get qualifiedName {
    var importPrefix = this.importPrefix;
    if (importPrefix != null) {
      return '${importPrefix.name.lexeme}.${name.lexeme}';
    } else {
      return name.lexeme;
    }
  }
}

extension NodeListExtension<E extends AstNode> on NodeList<E> {
  /// Return the last element of the list whose end is at or before the
  /// [offset], or `null` if the list is empty or if the offset is before the
  /// end of the first element.
  E? elementBefore(int offset) {
    for (var i = length - 1; i >= 0; i--) {
      var element = this[i];
      if (element.end <= offset) {
        return element;
      }
    }
    return null;
  }
}

extension SimpleIdentifierExtension on SimpleIdentifier {
  /// Whether this is the name of a method invocation, as in `a.foo()`.
  ///
  /// A diagnostic for a failed read covers both `a.foo` and `a.foo()`; the
  /// fixes that declare something that can only be read, such as a getter or
  /// a field, don't apply to an invoked name.
  bool get isInvocationName {
    var parent = this.parent;
    return parent is MethodInvocation && parent.methodName == this;
  }
}

extension StatementExtension on Statement {
  /// Whether this statement ends with an `if` statement that has a
  /// non-synthetic `then` statement and no `else` clause, so an `else`
  /// keyword can follow it (including `else if` chains).
  bool get canHaveTrailingElse {
    Statement finalStatement = this;
    while (finalStatement is IfStatement) {
      var elseStatement = finalStatement.elseStatement;
      if (elseStatement == null) {
        break;
      }
      finalStatement = elseStatement;
    }
    return finalStatement is IfStatement &&
        finalStatement.elseKeyword == null &&
        !finalStatement.thenStatement.isSynthetic;
  }

  ThrowStatement? get followingThrow {
    var block = parent;
    if (block is Block) {
      var next = block.statements.nextOrNull(this);
      if (next is ExpressionStatement) {
        var throwExpression = next.expression;
        if (throwExpression is ThrowExpression) {
          return ThrowStatement(statement: next, expression: throwExpression);
        }
      }
    }
    return null;
  }

  List<Statement> get selfOrBlockStatements {
    return this is Block ? statements : [this];
  }
}

extension TokenQuestionExtension on Token? {
  Token? get asFinalKeyword {
    return this != null && keyword == Keyword.FINAL ? this : null;
  }

  Token? get asVarKeyword {
    return this != null && keyword == Keyword.VAR ? this : null;
  }
}

extension VariableDeclarationListExtension on VariableDeclarationList {
  Token? get finalKeyword {
    return keyword.asFinalKeyword;
  }

  Token? get varKeyword {
    return keyword.asVarKeyword;
  }
}
