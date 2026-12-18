// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server/src/services/correction/levenshtein.dart';
import 'package:analysis_server/src/services/correction/util.dart';
import 'package:analysis_server/src/services/search/hierarchy.dart';
import 'package:analysis_server/src/utilities/extensions/ast.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/utilities/extensions/ast.dart';
import 'package:analyzer/src/utilities/extensions/element.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

/// A predicate is a one-argument function that returns a boolean value.
typedef _ElementPredicate = bool Function(Element argument);

class ChangeTo extends ResolvedCorrectionProducer {
  /// The kind of elements that should be proposed.
  final _ReplacementKind _kind;

  /// The name to which the undefined name will be changed.
  String _proposedName = '';

  /// Initializes a newly created instance that will propose classes and mixins.
  new classOrMixin({required super.context})
    : _kind = _ReplacementKind.classOrMixin;

  /// Initializes a newly created instance that will propose fields.
  new field({required super.context}) : _kind = _ReplacementKind.field;

  /// Initializes a newly created instance that will propose functions.
  new function({required super.context}) : _kind = _ReplacementKind.function;

  /// Initializes a newly created instance that will propose getters and
  /// setters.
  new getterOrSetter({required super.context})
    : _kind = _ReplacementKind.getterOrSetter;

  /// Initializes a newly created instance that will propose methods.
  new method({required super.context}) : _kind = _ReplacementKind.method;

  /// Initializes a newly created instance that will propose super formal
  /// parameters.
  new superFormalParameter({required super.context})
    : _kind = _ReplacementKind.superFormalParameter;

  @override
  CorrectionApplicability get applicability =>
      // TODO(applicability): comment on why.
      CorrectionApplicability.singleLocation;

  @override
  List<String> get fixArguments => [_proposedName];

  @override
  FixKind get fixKind => DartFixKind.changeTo;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    // TODO(brianwilkerson): Unify these separate methods as much as is
    //  reasonably possible.
    // TODO(brianwilkerson): Consider proposing all of the names within a
    //  reasonable distance, rather than just the first near match we find.
    await switch (_kind) {
      _ReplacementKind.classOrMixin => _proposeClassOrMixin(builder, node),
      _ReplacementKind.field => _proposeField(builder),
      _ReplacementKind.function => _proposeFunction(builder),
      _ReplacementKind.getterOrSetter => _proposeGetterOrSetter(builder),
      _ReplacementKind.method => _proposeMethod(builder),
      _ReplacementKind.superFormalParameter => _proposeSuperFormalParameter(
        builder,
      ),
    };
  }

  Iterable<FormalParameterElement> _formalParameterSuggestions(
    FunctionTypedElement element,
    Iterable<FormalParameter> formalParameters,
  ) {
    return element.formalParameters.where(
      (superParam) =>
          superParam.isNamed &&
          !formalParameters.any(
            (param) => superParam.name == param.name?.lexeme,
          ),
    );
  }

  /// Whether [element] is a getter or a field whose value can be invoked.
  bool _hasInvocableValue(Element element) {
    var type = switch (element) {
      GetterElement() => element.returnType2,
      FieldElement() => element.type,
      _ => null,
    };
    if (type == null) {
      return false;
    }
    type = typeSystem.resolveToBound(type);
    if (type is DynamicType) {
      return true;
    }
    if (typeSystem.isPotentiallyNullable(type)) {
      return false;
    }
    return type is FunctionType ||
        type.isDartCoreFunction ||
        type is InterfaceType &&
            type.lookUpMethod('call', unitResult.libraryElement) != null;
  }

  /// Proposes a static constant for the undefined [node], which is the name,
  /// or the last part of the name, of an annotation.
  ///
  /// Among members, an annotation can reference only a static constant.
  /// Static members are not inherited, so the candidates are the constants
  /// declared in the [target] of a qualified name, or, for an unqualified
  /// name, in the declaration whose body contains the annotation. The
  /// metadata of a declaration is not in the scope of its body. A [target]
  /// that is a type alias denotes the declaration of the aliased type.
  ///
  /// Top-level constants are not proposed.
  Future<void> _proposeAnnotationStaticConstant(
    ChangeBuilder builder,
    SimpleIdentifier node,
    Expression? target,
  ) async {
    var container = switch (target) {
      null =>
        node
            .thisOrAncestorMatching(
              (node) => node is ClassMember || node is EnumConstantDeclaration,
            )
            ?.enclosingInstanceElement,
      Identifier(:InstanceElement element) => element,
      Identifier(
        element: TypeAliasElement(aliasedType: InterfaceType(:var element)),
      ) =>
        element,
      _ => null,
    };
    if (container == null) {
      return;
    }
    var finder = _ClosestElementFinder(node.name, (element) {
      return element is FieldElement && element.isStatic && element.isConst;
    });
    finder._updateList(container.fields);
    await _suggest(builder, node.token, finder._element?.displayName);
  }

  Future<void> _proposeClassOrMixin(ChangeBuilder builder, AstNode node) async {
    // Prepare the optional import prefix.
    PrefixElement? prefix;
    Token? nameToken;
    if (node is NamedType) {
      if (node.importPrefix case var importPrefix?) {
        if (importPrefix.element case PrefixElement element) {
          prefix = element;
        } else {
          return;
        }
      }
      nameToken = node.name;
    } else if (node is PrefixedIdentifier &&
        node.parent is NamedType &&
        node.prefix.element is PrefixElement) {
      prefix = node.prefix.element as PrefixElement;
      nameToken = node.identifier.token;
    } else if (node is SimpleIdentifier) {
      nameToken = node.token;
    }
    // Process if looks like a type.
    if (nameToken != null) {
      // Prepare for selecting the closest element.
      var finder = _ClosestElementFinder(
        nameToken.lexeme,
        (element) => element is InterfaceElement,
      );
      // Check elements of this library.
      if (prefix == null) {
        finder._updateList(unitResult.libraryElement.classes);
      }
      // Check elements from imports.
      var imports =
          prefix?.scopeImports ??
          unitResult.libraryFragment.unprefixedImportsWithEnclosing;
      for (var importElement in imports) {
        var namespace = getImportNamespace(importElement);
        finder._updateList(namespace.values);
      }
      // If we have a close enough element, suggest to use it.
      await _suggest(builder, nameToken, finder._element?.name);
    }
  }

  Future<void> _proposeClassOrMixinMember(
    ChangeBuilder builder,
    Token node,
    Expression? target,
    _ElementPredicate predicate,
  ) async {
    var targetIdentifierElement = target is Identifier ? target.element : null;
    var finder = _ClosestElementFinder(node.lexeme, predicate);
    // unqualified invocation
    if (target == null) {
      var clazz = this.node.thisOrAncestorOfType<ClassDeclaration>();
      if (clazz != null) {
        var interfaceElement = clazz.declaredFragment!.element;
        _updateFinderWithClassMembers(finder, interfaceElement);
      }
    } else if (target is ExtensionOverride) {
      _updateFinderWithExtensionMembers(finder, target.element);
    } else if (targetIdentifierElement is ExtensionElement) {
      _updateFinderWithExtensionMembers(finder, targetIdentifierElement);
    } else {
      var interfaceElement = getTargetInterfaceElement(target);
      if (interfaceElement != null) {
        _updateFinderWithClassMembers(finder, interfaceElement);
      }
    }
    // if we have close enough element, suggest to use it
    await _suggest(builder, node, finder._element?.displayName);
  }

  /// Using the context type of the [dotShorthandNode], we'll propose the
  /// closest element that we believe the user was attempting to write.
  Future<void> _proposeClassOrMixinMemberForDotShorthand(
    ChangeBuilder builder,
    Expression dotShorthandNode,
    Token dotShorthandIdentifier,
    _ElementPredicate predicate,
  ) async {
    var contextElement = computeDotShorthandContextTypeElement(
      dotShorthandNode,
      unitResult.libraryElement,
    );
    if (contextElement == null) return;

    var finder = _ClosestElementFinder(
      dotShorthandIdentifier.lexeme,
      predicate,
    );
    _updateFinderWithClassMembers(finder, contextElement);
    await _suggest(builder, node, finder._element?.displayName);
  }

  Future<void> _proposeField(ChangeBuilder builder) async {
    var node = this.node;
    if (node is! FieldFormalParameter) return;

    var exclusions = <String>{};
    var constructorDeclaration = node
        .thisOrAncestorOfType<ConstructorDeclaration>();
    var initializers = constructorDeclaration?.initializers;
    if (initializers != null) {
      for (var initializer in initializers) {
        if (initializer is ConstructorFieldInitializer) {
          exclusions.add(initializer.fieldName.name);
        }
      }
    }
    var formalParameterList = node.thisOrAncestorOfType<FormalParameterList>();
    if (formalParameterList != null) {
      for (var parameter in formalParameterList.parameters) {
        var name = parameter.name?.lexeme;
        if (name != null) {
          exclusions.add(name);
        }
      }
    }

    var type = node.type?.type;
    await _proposeClassOrMixinMember(builder, node.name, null, (element) {
      return element is FieldElement &&
          !exclusions.contains(element.name) &&
          element.isOriginDeclaration &&
          !element.isExternal &&
          (type == null ||
              typeSystem.isAssignableTo(
                type,
                element.type,
                strictCasts: analysisOptions.strictCasts,
              ));
    });
  }

  Future<void> _proposeFunction(ChangeBuilder builder) async {
    var node = this.node;
    if (node is SimpleIdentifier) {
      // A function can be invoked or torn off, but it can't be an annotation,
      // or be written, as in `foo += 1`.
      if (node.annotationContainingName != null || node.inSetterContext()) {
        return;
      }
      // Prepare the optional import prefix, for `p.foo()` and `p.foo`.
      var prefix = switch (node.parent) {
        MethodInvocation(
          target: SimpleIdentifier(:PrefixElement element),
          :var methodName,
        )
            when methodName == node =>
          element,
        PrefixedIdentifier(
          prefix: SimpleIdentifier(:PrefixElement element),
          :var identifier,
        )
            when identifier == node =>
          element,
        _ => null,
      };
      // Prepare for selecting the closest element.
      var finder = _ClosestElementFinder(
        node.name,
        (element) => element is TopLevelFunctionElement,
      );
      // Check to this library units.
      if (prefix == null) {
        for (var function in unitResult.libraryElement.topLevelFunctions) {
          finder._update(function);
        }
      }
      // Check imports.
      var imports =
          prefix?.scopeImports ??
          unitResult.libraryFragment.unprefixedImportsWithEnclosing;
      for (var importElement in imports) {
        var namespace = getImportNamespace(importElement);
        finder._updateList(namespace.values);
      }
      // If we have a close enough element, suggest to use it.
      await _suggest(builder, node, finder._element?.name);
    }
  }

  Future<void> _proposeGetterOrSetter(ChangeBuilder builder) async {
    var node = this.node;
    if (node is SimpleIdentifier) {
      var parent = node.parent;
      if (parent is DotShorthandPropertyAccess) {
        await _proposeClassOrMixinMemberForDotShorthand(
          builder,
          parent,
          node.token,
          (element) => element is GetterElement || element is FieldElement,
        );
      }

      // prepare target
      Expression? target;
      if (parent is PrefixedIdentifier) {
        target = parent.prefix;
      } else if (parent is PropertyAccess) {
        target = parent.target;
      } else if (parent is MethodInvocation && parent.methodName == node) {
        target = parent.realTarget;
      } else if (parent is Annotation && parent.constructorName == node) {
        // In `@p.C.name`, the target of `name` is `p.C`.
        target = parent.name;
      }
      if (node.annotationContainingName != null) {
        await _proposeAnnotationStaticConstant(builder, node, target);
        return;
      }
      // find getter or setter
      var wantGetter = node.inGetterContext();
      var wantSetter = node.inSetterContext();
      // In `foo()` the value of the getter is invoked.
      var wantInvocable = node.isInvocationName;
      await _proposeClassOrMixinMember(builder, node.token, target, (element) {
        if (wantInvocable && !_hasInvocableValue(element)) {
          return false;
        }
        if (element is GetterElement) {
          return wantGetter;
        } else if (element is SetterElement) {
          return wantSetter;
        } else if (element is FieldElement) {
          return wantGetter && element.getter != null ||
              wantSetter && element.setter != null;
        }
        return false;
      });
    }
  }

  Future<void> _proposeMethod(ChangeBuilder builder) async {
    var node = this.node;
    var parent = node.parent;
    if (node is SimpleIdentifier) {
      if (parent is DotShorthandInvocation) {
        await _proposeClassOrMixinMemberForDotShorthand(
          builder,
          parent,
          node.token,
          (element) => element is MethodElement,
        );
      } else if (parent is MethodInvocation) {
        await _proposeClassOrMixinMember(
          builder,
          node.token,
          parent.realTarget,
          (element) => element is MethodElement && !element.isOperator,
        );
      }
    }
  }

  Future<void> _proposeSuperFormalParameter(ChangeBuilder builder) async {
    var superParameter = node;
    if (superParameter is! SuperFormalParameter) return;

    var constructorDeclaration = superParameter
        .thisOrAncestorOfType<ConstructorDeclaration>();
    if (constructorDeclaration == null) return;

    var formalParameters = constructorDeclaration.parameters.parameters
        .whereType<SuperFormalParameter>();

    var finder = _ClosestElementFinder(superParameter.name.lexeme, (e) => true);

    var superInvocation = constructorDeclaration.initializers.lastOrNull;

    if (superInvocation is SuperConstructorInvocation) {
      var element = superInvocation.element;
      if (element == null) return;

      var list = _formalParameterSuggestions(element, formalParameters);
      finder._updateList(list);
    } else {
      var targetClassNode = superParameter
          .thisOrAncestorOfType<ClassDeclaration>();
      if (targetClassNode == null) return;

      var targetClassElement = targetClassNode.declaredFragment!.element;
      var superType = targetClassElement.supertype;
      if (superType == null) return;

      for (var constructor in superType.constructors) {
        if (constructor.name == 'new') {
          var list = _formalParameterSuggestions(constructor, formalParameters);
          finder._updateList(list);
          break;
        }
      }
    }

    // If we have a close enough element, suggest to use it.
    await _suggest(builder, superParameter.name, finder._element?.name);
  }

  Future<void> _suggest(
    ChangeBuilder builder,
    SyntacticEntity node,
    String? name,
  ) async {
    if (name != null) {
      _proposedName = name;
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(range.entity(node), _proposedName);
      });
    }
  }

  void _updateFinderWithClassMembers(
    _ClosestElementFinder finder,
    InterfaceElement clazz,
  ) {
    var members = getMembers(clazz);
    finder._updateList(members);
  }

  void _updateFinderWithExtensionMembers(
    _ClosestElementFinder finder,
    ExtensionElement? element,
  ) {
    if (element != null) {
      finder._updateList(getExtensionMembers(element));
    }
  }
}

/// Helper for finding [Element] with name closest to the given.
class _ClosestElementFinder {
  /// The maximum Levenshtein distance between the existing name and a possible
  /// replacement before the replacement is deemed to not be worth offering.
  static const _maxDistance = 3;

  /// The name to be replaced.
  final String _targetName;

  /// A function used to filter the possible elements to those of the right
  /// kind.
  final _ElementPredicate _predicate;

  int _distance = _maxDistance;

  Element? _element;

  new(this._targetName, this._predicate);

  void _update(Element element) {
    if (_predicate(element)) {
      var name = element.name;
      if (name != null) {
        var memberDistance = levenshtein(name, _targetName, _distance);
        if (memberDistance < _distance) {
          _element = element;
          _distance = memberDistance;
        }
      }
    }
  }

  void _updateList(Iterable<Element> elements) {
    for (var element in elements) {
      _update(element);
    }
  }
}

/// A representation of the kind of element that should be suggested.
enum _ReplacementKind {
  classOrMixin,
  field,
  function,
  getterOrSetter,
  method,
  superFormalParameter,
}
