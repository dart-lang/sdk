// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/assist.dart';
import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server/src/utilities/extensions/element.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

class ConvertToSetLiteral extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.automatically;

  @override
  AssistKind get assistKind => DartAssistKind.convertToSetLiteral;

  @override
  FixKind get fixKind => DartFixKind.convertToSetLiteral;

  @override
  FixKind get multiFixKind => DartFixKind.convertToSetLiteralMulti;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    //
    // Check whether this is an invocation of `toSet` on a list literal.
    //
    var invocation = _findInvocationOfToSet();
    if (invocation != null) {
      //
      // Extract the information needed to build the edit.
      //
      var target = invocation.target as ListLiteral;
      var hasTypeArgs = target.typeArguments != null;
      var openRange = range.token(target.leftBracket);
      var closeRange = range.startEnd(target.rightBracket, invocation);
      //
      // Build the change and return the assist.
      //
      await builder.addDartFileEdit(file, (builder) {
        if (hasTypeArgs || _listHasUnambiguousElement(target)) {
          builder.addSimpleReplacement(openRange, '{');
        } else {
          builder.addSimpleReplacement(openRange, '<dynamic>{');
        }
        builder.addSimpleReplacement(closeRange, '}');
      });
      return;
    }
    //
    // Check whether this is one of the constructors defined on `Set`.
    //
    var creation = node.thisOrAncestorMatching(
      (node) =>
          node is InstanceCreationExpression ||
          node is DotShorthandConstructorInvocation,
    );
    switch (creation) {
      case InstanceCreationExpression():
        await _convertInstanceCreation(builder, creation);
      case DotShorthandConstructorInvocation():
        await _convertDotShorthand(builder, creation);
    }
  }

  /// Converts `.new()`, `.from([...])`, or `.of([...])` to a set literal.
  ///
  /// The context type of the dot shorthand is the `Set` that it creates, so
  /// the set literal gets the same type argument from it, and an empty `{}`
  /// is a set, not a map.
  Future<void> _convertDotShorthand(
    ChangeBuilder builder,
    DotShorthandConstructorInvocation invocation,
  ) async {
    // A `LinkedHashSet` is not handled: the context type is `LinkedHashSet`
    // then, and a set literal is not one.
    var type = invocation.staticType;
    if (node.offset > invocation.argumentList.offset ||
        invocation.typeArguments != null ||
        type is! InterfaceType ||
        type.element != typeProvider.setElement) {
      return;
    }

    var arguments = invocation.argumentList.arguments;
    SourceRange? elementsRange;
    switch (invocation.constructorName.name) {
      case 'new':
        if (arguments.isNotEmpty) {
          return;
        }
      case 'from':
      case 'of':
        if (arguments.length != 1) {
          return;
        }
        if (arguments[0] case ListLiteral elements) {
          elementsRange = range.endStart(
            elements.leftBracket,
            elements.rightBracket,
          );
        } else {
          return;
        }
      default:
        return;
    }

    await builder.addDartFileEdit(file, (builder) {
      builder.addReplacement(range.node(invocation), (builder) {
        builder.write('{');
        if (elementsRange != null) {
          builder.write(utils.getRangeText(elementsRange));
        }
        builder.write('}');
      });
    });
  }

  /// Converts an invocation of a constructor of `Set` or `LinkedHashSet` to a
  /// set literal.
  Future<void> _convertInstanceCreation(
    ChangeBuilder builder,
    InstanceCreationExpression creation,
  ) async {
    if (!_isSetCreation(creation)) {
      return;
    }
    //
    // Extract the information needed to build the edit.
    //
    var name = creation.constructorName.name?.name;
    var constructorTypeArguments = creation.constructorName.type.typeArguments;
    TypeArgumentList? elementTypeArguments;
    SourceRange? elementsRange;
    if (name == null || name == 'new') {
      // Handle an invocation of the default constructor `Set()`.
    } else if (name == 'from' || name == 'of') {
      // Handle an invocation of the constructor `Set.from()` or `Set.of()`.
      var arguments = creation.argumentList.arguments;
      if (arguments.length != 1) {
        return;
      }
      if (arguments[0] is ListLiteral) {
        var elements = arguments[0] as ListLiteral;
        elementTypeArguments = elements.typeArguments;
        elementsRange = range.endStart(
          elements.leftBracket,
          elements.rightBracket,
        );
      } else {
        // TODO(brianwilkerson): Consider handling other iterables. Literal
        //  sets could be treated like lists, and arbitrary iterables by using
        //  a spread.
        return;
      }
    } else {
      // Invocation of an unhandled constructor.
      return;
    }
    //
    // Build the edit.
    //
    await builder.addDartFileEdit(file, (builder) {
      builder.addReplacement(range.node(creation), (builder) {
        if (constructorTypeArguments != null) {
          builder.write(utils.getNodeText(constructorTypeArguments));
        } else if (elementTypeArguments != null) {
          builder.write(utils.getNodeText(elementTypeArguments));
        } else if (!_setWouldBeInferred(creation)) {
          builder.write('<dynamic>');
        }
        builder.write('{');
        if (elementsRange != null) {
          builder.write(utils.getRangeText(elementsRange));
        }
        builder.write('}');
      });
    });
  }

  /// Return the invocation of `List.toSet` that is to be converted, or `null`
  /// if the cursor is not inside a invocation of `List.toSet`.
  MethodInvocation? _findInvocationOfToSet() {
    var invocation = node.thisOrAncestorOfType<MethodInvocation>();
    if (invocation == null ||
        node.offset > invocation.argumentList.offset ||
        invocation.methodName.name != 'toSet' ||
        invocation.target is! ListLiteral) {
      return null;
    }
    return invocation;
  }

  /// Return `true` if the instance [creation] contains at least one unambiguous
  /// element that would cause a set to be inferred.
  bool _hasUnambiguousElement(InstanceCreationExpression creation) {
    var arguments = creation.argumentList.arguments;
    if (arguments.isEmpty) {
      return false;
    }
    return _listHasUnambiguousElement(arguments[0]);
  }

  /// Whether [creation] invokes a constructor of `Set` or `LinkedHashSet`,
  /// and the cursor is not inside its arguments.
  bool _isSetCreation(InstanceCreationExpression creation) {
    if (node.offset > creation.argumentList.offset) {
      return false;
    }

    var type = creation.staticType;
    if (type is! InterfaceType) {
      return false;
    }

    var element = type.element;
    if (element is! ClassElement) {
      return false;
    }

    if (!element.isDartCoreSet && !element.isDartCollectionLinkedHashSet) {
      return false;
    }
    return true;
  }

  /// Return `true` if the [element] is sufficient to lexically make the
  /// enclosing literal a set literal rather than a map.
  bool _isUnambiguousElement(CollectionElement? element) {
    if (element is ForElement) {
      return _isUnambiguousElement(element.body);
    } else if (element is IfElement) {
      return _isUnambiguousElement(element.thenElement) ||
          _isUnambiguousElement(element.elseElement);
    } else if (element is Expression) {
      return true;
    }
    return false;
  }

  /// Return `true` if the given [node] is a list literal whose elements, if
  /// placed inside curly braces, would lexically make the resulting literal a
  /// set literal rather than a map literal.
  bool _listHasUnambiguousElement(AstNode node) {
    if (node is ListLiteral && node.elements.isNotEmpty) {
      for (var element in node.elements) {
        if (_isUnambiguousElement(element)) {
          return true;
        }
      }
    }
    return false;
  }

  /// Return `true` if a set would be inferred if the literal replacing the
  /// instance [creation] did not have explicit type arguments.
  bool _setWouldBeInferred(InstanceCreationExpression creation) {
    var parent = creation.parent!;
    if (parent is VariableDeclaration) {
      var parent2 = parent.parent;
      if (parent2 is VariableDeclarationList) {
        var type = parent2.type?.type;
        if (type is InterfaceType && type.element == typeProvider.setElement) {
          return true;
        }
      }
    } else if (parent.parent is InvocationExpression) {
      var parameterElement = creation.correspondingParameter;
      var type = parameterElement?.type;
      if (type is InterfaceType && type.element == typeProvider.setElement) {
        return true;
      }
    }
    return _hasUnambiguousElement(creation);
  }
}
