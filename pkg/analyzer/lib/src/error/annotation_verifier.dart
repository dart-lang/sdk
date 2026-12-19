// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/element/annotation_target.dart';
import 'package:analyzer/src/dart/element/extensions.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/listener.dart';
import 'package:analyzer/src/utilities/extensions/ast.dart';
import 'package:analyzer/src/utilities/extensions/string.dart';
import 'package:analyzer/src/workspace/workspace.dart';
import 'package:meta/meta_meta.dart';

/// Helper for verifying the validity of annotations.
class AnnotationVerifier {
  final DiagnosticReporter _diagnosticReporter;

  /// The current library.
  final LibraryElement _currentLibrary;

  /// The [WorkspacePackageImpl] in which [_currentLibrary] is declared.
  final WorkspacePackageImpl? _workspacePackage;

  /// Whether [_currentLibrary] is part of its containing package's public API.
  late final bool _inPackagePublicApi =
      _workspacePackage != null &&
      _workspacePackage.sourceIsInPublicApi(
        _currentLibrary.firstFragment.source,
      );

  new(this._diagnosticReporter, this._currentLibrary, this._workspacePackage);

  void checkAnnotation(Annotation node) {
    var element = node.elementAnnotation;
    if (element == null) {
      return;
    }
    var parent = node.parent2!;
    if (element.isAwaitNotRequired) {
      _checkAwaitNotRequired(node);
    } else if (element.isDeprecated) {
      _checkDeprecated(node);
    } else if (element.isFactory) {
      _checkFactory(node);
    } else if (element.isInternal) {
      _checkInternal(node);
    } else if (element.isLiteral) {
      _checkLiteral(node);
    } else if (element.isNonVirtual) {
      _checkNonVirtual(node);
    } else if (element.isReopen) {
      _checkReopen(node);
    } else if (element.isRedeclare) {
      _checkRedeclare(node);
    } else if (element.isUseResult) {
      _checkUseResult(node, element);
    } else if (element.isVisibleForTemplate ||
        element.isVisibleForTesting ||
        element.isVisibleForOverriding) {
      _checkVisibility(node, element);
    } else if (element.isVisibleOutsideTemplate) {
      _checkVisibility(node, element);
      _checkVisibleOutsideTemplate(node);
    }

    _checkKinds(node, parent, element);
  }

  void _checkAwaitNotRequired(Annotation node) {
    void checkType(DartType? type, {AstNode? errorNode}) {
      if (type == null || type.isDartAsyncFuture || type.isDartAsyncFutureOr) {
        return;
      }

      var element = type.element;
      if (element is InterfaceElement &&
          element.allSupertypes.any((t) => t.isDartAsyncFuture)) {
        return;
      }

      _diagnosticReporter.report(
        diag.invalidAwaitNotRequiredAnnotation.at(errorNode ?? node.nameEntity),
      );
    }

    var parent = node.parent2;
    if (parent case MethodDeclarationV1OriginImpl(:var declaredFragment)) {
      if (declaredFragment?.element.type case var type?) {
        checkType(type.returnType);
      }
    } else if (parent is LocalFunctionDeclaration) {
      var type = parent.declaredFragment?.element.type;
      checkType(type?.returnType);
    } else if (parent is TopLevelFunctionDeclaration) {
      var type = parent.declaredFragment?.element.type;
      checkType(type?.returnType);
    } else if (parent is TopLevelGetterDeclaration) {
      var type = parent.declaredFragment?.element.type;
      checkType(type?.returnType);
    } else if (parent is TopLevelSetterDeclaration) {
      var type = parent.declaredFragment?.element.type;
      checkType(type?.returnType);
    } else if (parent case FieldsDeclaration(:var variables)) {
      for (var field in variables) {
        checkType(field.declaredElement.type, errorNode: field);
      }
    } else if (parent case TopLevelVariablesDeclaration(:var variables)) {
      for (var variable in variables) {
        checkType(variable.declaredElement.type, errorNode: variable);
      }
    } else if (parent case GenericTypeAlias2(:GenericFunctionType type)) {
      checkType(type.returnType?.type);
    } else {
      // Warning reported by `_checkKinds`.
    }
  }

  void _checkDeprecated(Annotation node) {
    var element = node.elementAnnotation;
    if (element == null) return;
    assert(element.isDeprecated);
    switch (element.deprecationKind) {
      case 'extend':
        _checkDeprecatedExtend(node);
      case 'implement':
        _checkDeprecatedImplement(node);
      case 'instantiate':
        _checkDeprecatedInstantiate(node);
      case 'mixin':
        _checkDeprecatedMixin(node);
      case 'optional':
        _checkDeprecatedOptional(node);
      case 'subclass':
        _checkDeprecatedSubclass(node);
    }
  }

  void _checkDeprecatedExtend(Annotation node) {
    Element? declaredElement;
    if (node.parent2
        case ClassDeclaration2(:var declaredFragment) ||
            ClassTypeAlias2(:var declaredFragment)) {
      declaredElement = declaredFragment!.element;
    } else if (node.parent2 case GenericTypeAlias2 parent) {
      declaredElement = parent.type.type?.element;
    }

    if (declaredElement is ClassElement) {
      if (declaredElement.isPublic &&
          declaredElement.isExtendableOutside &&
          declaredElement.hasGenerativeConstructor) {
        return;
      }
    }

    _diagnosticReporter.report(
      diag.invalidDeprecatedExtendAnnotation.at(node.nameEntity),
    );
  }

  void _checkDeprecatedImplement(Annotation node) {
    Element? declaredElement;
    if (node.parent2
        case ClassDeclaration2(:var declaredFragment) ||
            ClassTypeAlias2(:var declaredFragment)) {
      declaredElement = declaredFragment!.element;
    } else if (node.parent2 case MixinDeclaration2 parent) {
      declaredElement = parent.declaredFragment!.element;
    } else if (node.parent2 case GenericTypeAlias2 parent) {
      declaredElement = parent.type.type?.element;
    }

    if (declaredElement is ClassElement &&
        declaredElement.isPublic &&
        declaredElement.isImplementableOutside) {
      return;
    } else if (declaredElement is MixinElement &&
        declaredElement.isPublic &&
        declaredElement.isImplementableOutside) {
      return;
    }

    _diagnosticReporter.report(
      diag.invalidDeprecatedImplementAnnotation.at(node.nameEntity),
    );
  }

  void _checkDeprecatedInstantiate(Annotation node) {
    Element? declaredElement;
    if (node.parent2
        case ClassDeclaration2(:var declaredFragment) ||
            ClassTypeAlias2(:var declaredFragment)) {
      declaredElement = declaredFragment!.element;
    } else if (node.parent2 case GenericTypeAlias2 parent) {
      declaredElement = parent.type.type?.element;
    }

    if (declaredElement is ClassElement &&
        declaredElement.isPublic &&
        !declaredElement.isAbstract &&
        declaredElement.hasGenerativeConstructor) {
      return;
    }

    _diagnosticReporter.report(
      diag.invalidDeprecatedInstantiateAnnotation.at(node.nameEntity),
    );
  }

  void _checkDeprecatedMixin(Annotation node) {
    var parent = node.parent2;
    if (parent is ClassDeclaration2 &&
        parent.declaredFragment!.element.isPublic &&
        parent.mixinKeyword != null) {
      return;
    }

    _diagnosticReporter.report(
      diag.invalidDeprecatedMixinAnnotation.at(node.nameEntity),
    );
  }

  void _checkDeprecatedOptional(Annotation node) {
    var parent = node.parent2;
    if (parent is FormalParameter) {
      var parameterList = parent.parentFormalParameterList2;

      // This annotation is only valid on method declarations, constructor
      // declarations, and top-level function declarations. An optional
      // parameter of a top-level getter or setter is a parser recovery
      // result, and the parser has already reported it.
      var isValidFunction =
          parameterList.parent2 is MethodDeclarationV1OriginImpl ||
          parameterList.parent2 is InBodyConstructorDeclaration ||
          parameterList.parent2 is TopLevelFunctionDeclaration ||
          parameterList.parent2 is TopLevelGetterDeclaration ||
          parameterList.parent2 is TopLevelSetterDeclaration;

      if (parent.isOptional && isValidFunction) return;
    }

    _diagnosticReporter.report(
      diag.invalidDeprecatedOptionalAnnotation.at(node.nameEntity),
    );
  }

  void _checkDeprecatedSubclass(Annotation node) {
    Element? declaredElement;
    if (node.parent2
        case ClassDeclaration2(:var declaredFragment) ||
            ClassTypeAlias2(:var declaredFragment)) {
      declaredElement = declaredFragment!.element;
    } else if (node.parent2 case MixinDeclaration2 parent) {
      declaredElement = parent.declaredFragment!.element;
    } else if (node.parent2 case GenericTypeAlias2 parent) {
      declaredElement = parent.type.type?.element;
    }

    if (declaredElement is ClassElement &&
        declaredElement.isPublic &&
        (declaredElement.isImplementableOutside ||
            declaredElement.isExtendableOutside)) {
      return;
    } else if (declaredElement is MixinElement &&
        declaredElement.isPublic &&
        declaredElement.isImplementableOutside) {
      return;
    }

    _diagnosticReporter.report(
      diag.invalidDeprecatedSubclassAnnotation.at(node.nameEntity),
    );
  }

  /// Reports a warning at [node] if its parent is not a valid target for a
  /// `@factory` annotation.
  void _checkFactory(Annotation node) {
    var parent = node.parent2;
    if (parent is! MethodDeclarationV1OriginImpl) {
      // Warning reported by `_checkKinds`.
      return;
    }
    var returnType = parent.returnType?.type;
    if (returnType is VoidType) {
      _diagnosticReporter.report(
        diag.invalidFactoryMethodDecl
            .withArguments(name: parent.nameToken.lexeme)
            .at(parent.nameToken),
      );
      return;
    }

    FunctionBody body = parent.body;
    if (body is EmptyFunctionBody) {
      // Abstract methods are OK.
      return;
    }

    // Returns `true` for expressions like `new Foo()`, `.new()`, `null`,
    // `throw ...`, or a switch expression whose cases all return factory
    // expressions.
    bool factoryExpression(Expression? expression) {
      expression = expression?.unParenthesized2;
      return expression is ConstructorInvocation ||
          expression is NullLiteral ||
          expression is ThrowExpression ||
          (expression is SwitchExpression &&
              expression.cases.isNotEmpty &&
              expression.cases.every((c) => factoryExpression(c.expression2)));
    }

    if (body is ExpressionFunctionBody && factoryExpression(body.expression2)) {
      return;
    } else if (body is BlockFunctionBody) {
      NodeList<Statement> statements = body.block.statements2;
      if (statements.isNotEmpty) {
        Statement last = statements.last;
        if (last is ReturnStatement && factoryExpression(last.expression2)) {
          return;
        }
      }
    }

    _diagnosticReporter.report(
      diag.invalidFactoryMethodImpl
          .withArguments(name: parent.nameToken.lexeme)
          .at(parent.nameToken),
    );
  }

  /// Reports a warning at [node] if its parent is not a valid target for an
  /// `@internal` annotation.
  void _checkInternal(Annotation node) {
    var parent = node.parent2!;
    var parentElement = _declaredElement(parent);
    var parentElementIsPrivate = parentElement?.isPrivate ?? false;
    if (parent is TopLevelVariablesDeclaration) {
      for (var variable in parent.variables) {
        var element = variable.declaredElement;
        if (element.isPrivate) {
          _diagnosticReporter.report(
            diag.invalidInternalAnnotation.at(variable),
          );
        }
      }
    } else if (parent is FieldsDeclaration) {
      for (var variable in parent.variables) {
        var element = variable.declaredElement;
        if (element.isPrivate) {
          _diagnosticReporter.report(
            diag.invalidInternalAnnotation.at(variable),
          );
        }
      }
    } else if (parent is InBodyConstructorDeclaration) {
      var element = parent.declaredFragment!.element;
      if (element.isPrivate || element.enclosingElement2.isPrivate) {
        _diagnosticReporter.report(
          diag.invalidInternalAnnotation.at(node.nameEntity),
        );
      }
    } else if (parent is PrimaryConstructorBody2) {
      var element = parent.declaration?.declaredFragment?.element;
      if (element != null) {
        if (element.isPrivate || element.enclosingElement2.isPrivate) {
          _diagnosticReporter.report(
            diag.invalidInternalAnnotation.at(node.nameEntity),
          );
        }
      }
    } else if (parentElementIsPrivate) {
      _diagnosticReporter.report(
        diag.invalidInternalAnnotation.at(node.nameEntity),
      );
    } else if (_inPackagePublicApi) {
      _diagnosticReporter.report(
        diag.invalidInternalAnnotation.at(node.nameEntity),
      );
    }
  }

  void _checkKinds(Annotation node, AstNode parent, ElementAnnotation element) {
    var kinds = element.targetKinds;
    if (kinds != null && kinds.isNotEmpty) {
      if (!_isValidTarget(parent, kinds)) {
        var invokedElement = element.element!;
        var name = invokedElement.name;
        if (invokedElement is ConstructorElement) {
          var className = invokedElement.enclosingElement2.name;
          if (name!.isEmpty) {
            name = className;
          } else {
            name = '$className.$name';
          }
        }
        var kindNames = kinds.map((kind) => kind.displayString).toList()
          ..sort();
        var validKinds = kindNames.commaSeparatedWithOr;
        _diagnosticReporter.report(
          diag.invalidAnnotationTarget
              .withArguments(annotationName: name!, validTargets: validKinds)
              .at(node.nameEntity),
        );
        return;
      }
    }
  }

  /// Reports a warning if at [node] if its parent is not a valid target for a
  /// `@literal` annotation.
  void _checkLiteral(Annotation node) {
    var parent = node.parent2;
    if (parent is InBodyConstructorDeclaration) {
      if (parent.constKeyword == null) {
        _diagnosticReporter.report(
          diag.invalidLiteralAnnotation.at(node.nameEntity),
        );
      }
    } else if (parent is PrimaryConstructorBody2) {
      if (parent.declaration?.constKeyword == null) {
        _diagnosticReporter.report(
          diag.invalidLiteralAnnotation.at(node.nameEntity),
        );
      }
    }
  }

  /// Reports a warning at [node] if its parent is not a valid target for a
  /// `@nonVirtual` annotation.
  void _checkNonVirtual(Annotation node) {
    var parent = node.parent2;
    if (parent is MethodDeclarationV1OriginImpl) {
      if (parent.enclosingDeclaration is ExtensionTypeDeclaration2 ||
          !parent.isComplete) {
        _diagnosticReporter.report(
          diag.invalidNonVirtualAnnotation.at(node.nameEntity),
        );
      }
    }
  }

  /// Reports a warning at [node] if its parent is not a valid target for a
  /// `@redeclare` annotation.
  void _checkRedeclare(Annotation node) {
    var parent = node.parent2!;
    var parent2 = parent.parent2;
    var parent3 = parent2?.parent2;
    if (parent2 is! BlockInstanceDeclarationBody ||
        parent3 is! ExtensionTypeDeclaration2 ||
        parent is MethodDeclarationV1OriginImpl &&
            parent.staticKeyword != null) {
      _diagnosticReporter.report(
        diag.invalidAnnotationTarget
            .withArguments(
              annotationName: node.nameSource,
              validTargets: 'instance members of extension types',
            )
            .at(node.nameEntity),
      );
    }
  }

  /// Reports a warning at [node] if its parent is not a valid target for a
  /// `@reopen` annotation.
  void _checkReopen(Annotation node) {
    ClassElement? classElement;
    InterfaceElement? superElement;

    var parent = node.parent2;
    if (parent is ClassDeclaration2) {
      classElement = parent.declaredFragment?.element;
      superElement = classElement?.supertype?.element;
    } else if (parent is ClassTypeAlias2) {
      classElement = parent.declaredFragment?.element;
      superElement = classElement?.supertype?.element;
    } else {
      // If `parent` is neither of the above types, then `_checkKinds` will
      // report a warning.
      return;
    }

    if (classElement == null) {
      return;
    }
    if (superElement is! ClassElement) {
      return;
    }
    if (classElement.isFinal ||
        classElement.isMixinClass ||
        classElement.isSealed) {
      _diagnosticReporter.report(
        diag.invalidReopenAnnotation.at(node.nameEntity),
      );
      return;
    }
    if (classElement.library != superElement.library) {
      _diagnosticReporter.report(
        diag.invalidReopenAnnotation.at(node.nameEntity),
      );
      return;
    }
    if (classElement.isBase) {
      if (!superElement.isFinal && !superElement.isInterface) {
        _diagnosticReporter.report(
          diag.invalidReopenAnnotation.at(node.nameEntity),
        );
        return;
      }
    } else if (!classElement.isBase &&
        !classElement.isFinal &&
        !classElement.isInterface &&
        !classElement.isSealed) {
      if (!superElement.isInterface) {
        _diagnosticReporter.report(
          diag.invalidReopenAnnotation.at(node.nameEntity),
        );
        return;
      }
    }
  }

  /// Reports a warning if [node], a `@UseResult` annotation, references an
  /// unknown parameter as an argument to 'unless'.
  void _checkUseResult(Annotation node, ElementAnnotation element) {
    var target = _useResultTarget(node.parent2!);
    if (target == null) {
      return;
    }

    var undefinedParameter = _findUndefinedUseResultParameter(
      element,
      node,
      target.formalParameters,
    );
    if (undefinedParameter == null) {
      return;
    }

    var parameterName = undefinedParameter is SimpleStringLiteral
        ? undefinedParameter.value
        : undefinedParameter.correspondingParameter?.name;
    _diagnosticReporter.report(
      diag.undefinedReferencedParameter
          .withArguments(
            undefinedParameterName:
                parameterName ?? undefinedParameter.toString(),
            targetedMemberName: target.name,
          )
          .at(undefinedParameter),
    );
  }

  /// Reports a warning at [node] if it is not a valid target for a visibility
  /// (`visibleForTemplate`, `visibleOutsideTemplate`, `visibleForTesting`,
  /// `visibleForOverride`) annotation.
  void _checkVisibility(Annotation node, ElementAnnotation element) {
    var parent = node.parent2!;
    if (parent is! Declaration &&
        parent is! TopLevelDeclaration &&
        parent is! MemberDeclaration &&
        parent is! EnumConstantDeclaration2) {
      // This is reported by `_checkKinds`.
      return;
    }

    void reportInvalidAnnotation(String name) {
      // This method is only called on named elements, so it is safe to
      // assume that `declaredElement.name` is non-`null`.
      _diagnosticReporter.report(
        diag.invalidVisibilityAnnotation
            .withArguments(memberName: name, annotationName: node.nameSource)
            .at(node.nameEntity),
      );
    }

    if (parent is TopLevelVariablesDeclaration) {
      for (var variable in parent.variables) {
        var variableElement = variable.declaredElement;

        var variableName = variableElement.name;
        if (variableName != null && variableName.isPrivateName) {
          reportInvalidAnnotation(variableName);
        }
      }
    } else if (parent is FieldsDeclaration) {
      for (var variable in parent.variables) {
        var fieldElement = variable.declaredElement;
        if (parent.staticKeyword != null && element.isVisibleForOverriding) {
          // This is reported by `_checkKinds`.
          return;
        }

        var fieldName = fieldElement.name;
        if (fieldName != null && fieldName.isPrivateName) {
          reportInvalidAnnotation(fieldName);
        }
      }
    } else {
      Element? declaredElement;
      if (parent is PrimaryConstructorBody2) {
        declaredElement = parent.declaration?.declaredFragment?.element;
      } else {
        declaredElement = _declaredElement(parent);
      }

      if (declaredElement != null) {
        if (element.isVisibleForOverriding &&
            (!declaredElement.isInstanceMember ||
                declaredElement.enclosingElement2 is ExtensionTypeElement)) {
          // This is reported by `_checkKinds`.
          return;
        }

        var name = declaredElement.name;
        if (name != null && name.isPrivateName) {
          reportInvalidAnnotation(name);
        }
      }
    }
  }

  /// Reports a warning at [node] if its parent is not a valid target for an
  /// `@visibleOutsideTemplate` annotation.
  void _checkVisibleOutsideTemplate(Annotation node) {
    void reportError() {
      _diagnosticReporter.report(
        diag.invalidVisibleOutsideTemplateAnnotation.at(node.nameEntity),
      );
    }

    AstNode? containedDeclaration;
    switch (node.parent2) {
      case InBodyConstructorDeclaration constructorDeclaration:
        containedDeclaration = constructorDeclaration;
      case EnumConstantDeclaration2 enumConstant:
        containedDeclaration = enumConstant;
      case FieldsDeclaration fieldDeclaration:
        containedDeclaration = fieldDeclaration;
      case MethodDeclarationV1OriginImpl methodDeclaration:
        containedDeclaration = methodDeclaration;
      default:
        reportError();
        return;
    }

    InterfaceElement? declaredElement;
    switch (containedDeclaration.parent2?.parent2) {
      case ClassDeclaration2 classDeclaration:
        declaredElement = classDeclaration.declaredFragment?.element;
      case EnumDeclaration2 enumDeclaration:
        declaredElement = enumDeclaration.declaredFragment?.element;
      case MixinDeclaration2 mixinDeclaration:
        declaredElement = mixinDeclaration.declaredFragment?.element;
      default:
        reportError();
        return;
    }

    if (declaredElement == null) {
      reportError();
      return;
    }

    for (var annotation in declaredElement.metadata.annotations) {
      if (annotation.isVisibleForTemplate) {
        return;
      }
    }

    reportError();
  }

  /// The element declared by [node], if [node] is a V1 [Declaration] or a V2
  /// [TopLevelDeclaration] that declares a fragment.
  Element? _declaredElement(AstNode node) {
    return switch (node) {
      Declaration(:var declaredFragment) => declaredFragment?.element,
      (TopLevelDeclaration() ||
              MemberDeclaration() ||
              EnumConstantDeclaration2()) &&
          FragmentDeclaringNode(:var declaredFragment) =>
        declaredFragment?.element,
      _ => null,
    };
  }

  /// Returns an expression (for error-reporting purposes) associated with a
  /// `@useResult` `unless` argument, if the associated parameter is undefined.
  Expression? _findUndefinedUseResultParameter(
    ElementAnnotation element,
    Annotation node,
    FormalParameterList formalParameters,
  ) {
    var isUnless = switch (node.expression) {
      TypeQualifiedConstructorInvocation(
        constructorReference: ConstructorReference2(
          selector: ConstructorSelector(:var name2),
        ),
      ) =>
        name2.lexeme == 'unless',
      _ => false,
    };
    if (!isUnless) {
      return null;
    }

    var unlessParam = element
        .computeConstantValue()
        ?.getField('parameterDefined')
        ?.toStringValue();
    if (unlessParam == null) {
      return null;
    }

    for (var parameter in formalParameters.allFormalParameters) {
      if (parameter.declaredFragment!.element.name == unlessParam) {
        return null;
      }
    }

    // Find and return the parameter value node.
    var arguments = node.argumentList?.arguments2;
    if (arguments == null) {
      return null;
    }

    for (var arg in arguments) {
      if (arg is NamedArgument && arg.name.lexeme == 'parameterDefined') {
        return arg.argumentExpression2;
      }
    }

    return null;
  }

  /// Returns whether it is valid to have an annotation on the given [target]
  /// when the annotation is marked as being valid for the given [kinds] of
  /// targets.
  bool _isValidTarget(AstNode target, Set<TargetKind> kinds) {
    // Handle the case of the deprecated `TargetKind.directive` before handling
    // the Directive subclasses below.
    // ignore: deprecated_member_use
    if (kinds.contains(TargetKind.directive) && target is Directive) {
      return true;
    }

    // To support Dart language versions where unnamed libraries did not exist,
    // we allow annotating the first directive, if the annotation is intended for
    // a library directive.
    if (kinds.contains(TargetKind.library)) {
      if (target is Directive &&
          (target.parent2 as CompilationUnit).directives.first == target) {
        return true;
      }
    }

    for (var element in _targetElements(target)) {
      if (isValidAnnotationTargetElement(element, kinds)) {
        return true;
      }
    }

    return switch (target) {
      ExportDirective() => kinds.contains(TargetKind.exportDirective),
      ImportDirective() => kinds.contains(TargetKind.importDirective),
      PartOfDirective() => kinds.contains(TargetKind.partOfDirective),
      _ => false,
    };
  }

  /// Maps the syntax where an annotation is written to the element targets it
  /// can be understood to annotate.
  ///
  /// Usually this is a single declared element, but some syntax, such as a
  /// field declaration with multiple variables or a declaring formal parameter,
  /// can correspond to multiple element targets.
  List<Element> _targetElements(AstNode target) {
    switch (target) {
      case FieldsDeclaration(:var variables):
        return [
          for (var variable in variables) ?variable.declaredFragment?.element,
        ];
      case FormalParameter():
        var element = target.declaredFragment?.element;
        if (element is FieldFormalParameterElement && element.isDeclaring) {
          return [element, ?element.field];
        }
        return [?element];
      case PrimaryConstructorBody2(:var declaration):
        return [?declaration?.declaredFragment?.element];
      case TopLevelVariablesDeclaration(:var variables):
        return [
          for (var variable in variables) ?variable.declaredFragment?.element,
        ];
      case FragmentDeclaringNode(:var declaredFragment):
        return [?declaredFragment?.element];
      default:
        return const [];
    }
  }

  /// Returns the declaration that a `@UseResult` annotation with the [parent]
  /// is on, or `null` if it is not on a declaration with formal parameters.
  static _UseResultTarget? _useResultTarget(AstNode parent) {
    switch (parent) {
      case InBodyConstructorDeclarationImpl():
        return _UseResultTarget(
          name: parent.declaredFragment!.element.displayName,
          formalParameters: parent.formalParameters,
        );
      case PrimaryConstructorBody2Impl(:var declaration?):
        return _UseResultTarget(
          name: declaration.declaredFragment!.element.displayName,
          formalParameters: declaration.formalParameters,
        );
      case LocalFunctionDeclarationImpl():
        return _UseResultTarget(
          name: parent.name.lexeme,
          formalParameters: parent.formalParameters,
        );
      case MethodDeclarationV1OriginImpl(:var writtenFormalParameters?):
        return _UseResultTarget(
          name: parent.nameToken.lexeme,
          formalParameters: writtenFormalParameters,
        );
      case TopLevelFunctionDeclarationImpl():
        return _UseResultTarget(
          name: parent.name.lexeme,
          formalParameters: parent.formalParameters,
        );
      case TopLevelSetterDeclarationImpl():
        return _UseResultTarget(
          name: parent.name.lexeme,
          formalParameters: parent.formalParameters,
        );
    }
    return null;
  }
}

/// The declaration that a `@UseResult` annotation is on.
class _UseResultTarget {
  /// The name of the declaration, used in diagnostics.
  final String name;

  /// The formal parameters that `UseResult.unless` can reference.
  final FormalParameterList formalParameters;

  new({required this.name, required this.formalParameters});
}

extension on ClassElement {
  bool get hasGenerativeConstructor =>
      constructors.any((c) => c.isPublic && c.isGenerative);
}
