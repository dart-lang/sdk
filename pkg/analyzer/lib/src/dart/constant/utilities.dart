// Copyright (c) 2014, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:collection';

import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer/src/dart/constant/evaluation.dart';
import 'package:analyzer/src/dart/element/element.dart';

/// Callback used by [ReferenceFinder] to report that a dependency was found.
typedef ReferenceFinderCallback = void Function(
  ConstantEvaluationTarget dependency,
);

/// A visitor used to traverse the AST structures of all of the compilation
/// units being resolved and build the full set of dependencies for all constant
/// expressions.
class ConstantExpressionsDependenciesFinder extends RecursiveAstVisitor2 {
  /// The constants whose values need to be computed.
  HashSet<ConstantEvaluationTarget> dependencies =
      HashSet<ConstantEvaluationTarget>();

  @override
  visitConstantPattern(ConstantPattern node) {
    _find(node.expression2);
  }

  @override
  void visitDotShorthandConstructorInvocation2(
    DotShorthandConstructorInvocation2 node,
  ) {
    if (node.isConst) {
      _find(node);
    } else {
      super.visitDotShorthandConstructorInvocation2(node);
    }
  }

  @override
  void visitListLiteral(ListLiteral node) {
    if (node.isConst) {
      _find(node);
    } else {
      super.visitListLiteral(node);
    }
  }

  @override
  void visitMapPatternEntry(MapPatternEntry node) {
    _find(node.key2);
    super.visitMapPatternEntry(node);
  }

  @override
  void visitRecordLiteral(RecordLiteral node) {
    if (node.isConst) {
      _find(node);
    } else {
      super.visitRecordLiteral(node);
    }
  }

  @override
  void visitRelationalPattern(RelationalPattern node) {
    _find(node.operand2);
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    if (node.isConst) {
      _find(node);
    } else {
      if (node.isMap) {
        // Values of keys are computed to check that they are unique.
        for (var entry in node.elements2) {
          // TODO(mfairhurst): How do if/for loops/spreads affect this?
          _find(entry);
        }
      } else if (node.isSet) {
        // values of sets are computed to check that they are unique.
        for (var entry in node.elements2) {
          _find(entry);
        }
      }
      super.visitSetOrMapLiteral(node);
    }
  }

  @override
  void visitSwitchCase(SwitchCase node) {
    _find(node.expression2);
    node.statements2.accept2(this);
  }

  @override
  void visitTypeQualifiedConstructorInvocation(
    TypeQualifiedConstructorInvocation node,
  ) {
    if (node.isConst) {
      _find(node);
    } else {
      super.visitTypeQualifiedConstructorInvocation(node);
    }
  }

  /// Add dependencies of a [CollectionElement] or [Expression] (which is a type
  /// of [CollectionElement]).
  void _find(CollectionElement node) {
    ReferenceFinder referenceFinder = ReferenceFinder(dependencies.add);
    node.accept2(referenceFinder);
  }
}

/// A visitor used to traverse the AST structures of all of the compilation
/// units being resolved and build tables of the constant variables, constant
/// constructors, and constant constructor invocations found in those
/// compilation units.
///
/// Annotations are not included. An annotation is verified like any other
/// constant expression, by `ConstantVerifier`, which evaluates it; its value
/// as an `ElementAnnotation` is computed only when requested.
class ConstantFinder extends RecursiveAstVisitor2<void> {
  final ConstantEvaluationConfiguration configuration;

  /// The elements and AST nodes whose constant values need to be computed.
  List<ConstantEvaluationTarget> constantsToCompute =
      <ConstantEvaluationTarget>[];

  /// A flag indicating whether instance variables marked as "final" should be
  /// treated as "const".
  bool treatFinalInstanceVarAsConst = false;

  new({required this.configuration});

  @override
  void visitClassDeclaration2(covariant ClassDeclaration2Impl node) {
    bool prevTreatFinalInstanceVarAsConst = treatFinalInstanceVarAsConst;
    if (node.declaredFragment!.constructors.any((e) => e.isConst) &&
        node.namePart is! PrimaryConstructorDeclaration) {
      // Instance vars marked "final" need to be included in the dependency
      // graph, since constant constructors implicitly use the values in their
      // initializers.
      treatFinalInstanceVarAsConst = true;
    }
    try {
      super.visitClassDeclaration2(node);
    } finally {
      treatFinalInstanceVarAsConst = prevTreatFinalInstanceVarAsConst;
    }
  }

  @override
  void visitEnumConstantDeclaration2(
    covariant EnumConstantDeclaration2Impl node,
  ) {
    super.visitEnumConstantDeclaration2(node);

    var element = node.declaredFragment!.element;
    constantsToCompute.add(element);

    configuration.addErrorNode(
      fromElement: element.constantInitializer2,
      fromAst: node,
    );
  }

  @override
  void visitField2(covariant Field2Impl node) {
    super.visitField2(node);
    _visitVariable(node);
  }

  @override
  void visitFieldFormalParameter(covariant FieldFormalParameterImpl node) {
    super.visitFieldFormalParameter(node);
    _visitFormalParameter(node);
  }

  @override
  void visitInBodyConstructorDeclaration(
    covariant InBodyConstructorDeclarationImpl node,
  ) {
    super.visitInBodyConstructorDeclaration(node);
    if (node.constKeyword != null) {
      var fragment = node.declaredFragment;
      if (fragment != null) {
        var element = fragment.element;
        constantsToCompute.add(element);
        constantsToCompute.addAll(element.baseElement.formalParameters);
      }
    }
  }

  @override
  void visitLocalVariable(covariant LocalVariableImpl node) {
    super.visitLocalVariable(node);
    _visitVariable(node);
  }

  @override
  void visitRegularFormalParameter(covariant RegularFormalParameterImpl node) {
    super.visitRegularFormalParameter(node);
    _visitFormalParameter(node);
  }

  @override
  void visitSuperFormalParameter(covariant SuperFormalParameterImpl node) {
    super.visitSuperFormalParameter(node);
    _visitFormalParameter(node);
  }

  @override
  void visitTopLevelVariable2(covariant TopLevelVariable2Impl node) {
    super.visitTopLevelVariable2(node);
    _visitVariable(node);
  }

  void _visitFormalParameter(FormalParameterImpl node) {
    if (node.defaultClause != null && node.declaredFragment != null) {
      constantsToCompute.add(node.declaredFragment!.element);
    }
  }

  void _visitVariable(VariableBindingImpl node) {
    var initializer = node.initializer2;
    var fragment = node.declaredFragment!;
    var element = fragment.element;
    if (initializer != null &&
        (fragment.isConst ||
            treatFinalInstanceVarAsConst &&
                element is FieldElementImpl &&
                fragment.isFinal &&
                !element.isStatic)) {
      constantsToCompute.add(element);
      // Fill error nodes.
      if (element.constantInitializer2 case var constantInitializer?) {
        configuration.addErrorNode(
          fromElement: constantInitializer,
          fromAst: node.initializer2,
        );
      }
    }
  }
}

/// An object used to add reference information for a given variable to the
/// bi-directional mapping used to order the evaluation of constants.
class ReferenceFinder extends RecursiveAstVisitor2<void> {
  /// The callback which should be used to report any dependencies that were
  /// found.
  final ReferenceFinderCallback _callback;

  /// Initialize a newly created reference finder to find references from a
  /// given variable to other variables and to add those references to the given
  /// graph. The [_callback] will be invoked for every dependency found.
  new(this._callback);

  @override
  void visitDotShorthandConstructorInvocation2(
    covariant DotShorthandConstructorInvocation2Impl node,
  ) {
    if (node.isConst) {
      var constructor = node.element?.baseElement;
      if (constructor != null && constructor.isConst) {
        _callback(constructor);
      }
    }
    super.visitDotShorthandConstructorInvocation2(node);
  }

  @override
  void visitDotShorthandNameExpression(DotShorthandNameExpression node) {
    if (node.resolution case GetterInvocationResolution(:var element)) {
      var variable = element.variable;
      if (variable case ConstantEvaluationTarget dependency
          when variable.isConst) {
        _callback(dependency);
      }
    }
  }

  @override
  void visitImportPrefixedNameExpression(ImportPrefixedNameExpression node) {
    _recordNamedReadDependency(node.resolution);
  }

  @override
  void visitLabel(Label node) {
    // We are visiting the "label" part of a named expression in a function
    // call (presumably a constructor call), e.g. "const C(label: ...)".  We
    // don't want to visit the SimpleIdentifier for the label because that's a
    // reference to a function parameter that needs to be filled in; it's not a
    // constant whose value we depend on.
  }

  @override
  void visitReceiverPropertyExtraction(ReceiverPropertyExtraction node) {
    _recordNamedReadDependency(node.resolution);
    node.receiver.accept2(this);
  }

  @override
  void visitRedirectingConstructorInvocation(
    covariant RedirectingConstructorInvocationImpl node,
  ) {
    super.visitRedirectingConstructorInvocation(node);
    var target = node.element?.baseElement;
    if (target != null) {
      _callback(target);
    }
  }

  @override
  void visitSuperConstructorInvocation(
    covariant SuperConstructorInvocationImpl node,
  ) {
    super.visitSuperConstructorInvocation(node);
    var constructor = node.element?.baseElement;
    if (constructor != null) {
      _callback(constructor);
    }
  }

  @override
  void visitTypeQualifiedConstructorInvocation(
    covariant TypeQualifiedConstructorInvocationImpl node,
  ) {
    if (node.isConst) {
      var constructor = node.constructorReference.element?.baseElement;
      if (constructor != null && constructor.isConst) {
        _callback(constructor);
      }
    }
    super.visitTypeQualifiedConstructorInvocation(node);
  }

  @override
  void visitUnqualifiedNameExpression(UnqualifiedNameExpression node) {
    _recordNamedReadDependency(node.resolution);
  }

  void _recordNamedReadDependency(NamedReadResolution? resolution) {
    var element = resolution?.elementOrRecovery;
    if (element is GetterElementImpl) {
      element = element.variable;
    }
    if (element is VariableElementImpl && element.isConst) {
      _callback(element);
    }
  }
}
