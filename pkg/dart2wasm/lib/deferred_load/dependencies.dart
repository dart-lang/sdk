// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:kernel/class_hierarchy.dart';
import 'package:kernel/core_types.dart';
import 'package:kernel/kernel.dart';
import 'package:kernel/library_index.dart';
import 'package:vm/metadata/procedure_attributes.dart';

import '../js/util.dart' show JsInteropMemberData;
import '../modules.dart';
import '../translator.dart' show PerModuleConstant, TranslatorOptions;
import 'devirtualization_oracle.dart';
import 'id_table.dart';

class DependenciesCollector {
  final IdTable _idTable;
  final CoreTypes _coreTypes;
  final ClosedWorldClassHierarchy _classHierarchy;
  final DevirtualizionOracle _devirtualizionOracle;
  final DeferredModuleLoadingMap _loadingMap;
  final bool _assertsEnabled;
  final TranslatorOptions _translatorOptions;

  final Map<TreeNode, ProcedureAttributesMetadata> procedureAttributeMetadata;

  final _references = _DependencyBuffer<ReferenceId>();
  final _constants = _DependencyBuffer<ConstantId>();
  final _selectors = _DependencyBuffer<SelectorId>();
  final _names = _DependencyBuffer<NameId>();
  final Map<Procedure, bool> _isJsInteropImportCache = {};

  late final _checkLibraryIsLoadedFromLoadId = _coreTypes.index.getProcedure(
    'dart:_internal',
    LibraryIndex.topLevel,
    'checkLibraryIsLoadedFromLoadId',
  );

  late final _loadLibraryFromLoadId = _coreTypes.index.getProcedure(
    'dart:_internal',
    LibraryIndex.topLevel,
    'loadLibraryFromLoadId',
  );

  late final _exportWasmFunction = _coreTypes.index.getTopLevelMember(
    'dart:_internal',
    'exportWasmFunction',
  );

  DependenciesCollector(
    this._idTable,
    this.procedureAttributeMetadata,
    this._coreTypes,
    this._classHierarchy,
    this._devirtualizionOracle,
    this._loadingMap,
    this._assertsEnabled,
    this._translatorOptions,
  );

  /// Returns the set of constants referred to by the (possibly composed)
  /// [constant].
  DirectConstantDependencies directConstantDependencies(Constant constant) {
    Reference? extraReference;
    if (constant is InstanceConstant) {
      extraReference = constant.classReference;
    } else if (constant is TearOffConstant) {
      extraReference = constant.targetReference;
    } else {
      // The classes needed for  {List,Map,Set,Record}Constants are
      // marked as @pragma('wasm:entry-point') and do not have to be explicitly
      // modeled as dependencies (they land in the root unit).
    }

    final extraReferenceId = extraReference != null
        ? _idTable.referenceId(extraReference)
        : null;

    _constants.reset();
    constant.visitChildren(_ConstantDependenciesCollector._(this));
    if (_constants.isEmpty && extraReferenceId == null) {
      return DirectConstantDependencies.empty;
    }
    return DirectConstantDependencies(
      _constants.toDirectList(),
      extraReferenceId,
    );
  }

  DirectReferenceDependencies directReferenceDependencies(Reference reference) {
    final TreeNode node = reference.node!;

    _references.reset();
    _constants.reset();
    _selectors.reset();
    _names.reset();

    if (node is Class) {
      _enqueueInstanceMembers(node);
      return _buildReferenceDependencies();
    }

    final collector = _ReferenceDependenciesCollector._(this, reference);

    // We collect dependencies of [node] and therefore only have to visit
    // AST elements that represent code (such as `FunctionNode`, `Initializer`).
    if (node is Procedure) {
      node.function.accept(collector);
      return _buildReferenceDependencies();
    }
    if (node is Constructor) {
      node.function.accept(collector);
      for (final init in node.initializers) {
        init.accept(collector);
      }
      for (final field in node.enclosingClass.fields) {
        if (field.isInstanceMember) {
          field.initializer?.accept(collector);
        }
      }
      collector.addReference(node.enclosingClass.reference);
      return _buildReferenceDependencies();
    }
    if (node is Field) {
      if (node.isInstanceMember) {
        // Instance field getters/setters have no dependencies: The field
        // initializers are initialized at constructor invocation time not at
        // field access time. The field itself doesn't have a storage location
        // (like a static field).
        assert(
          node.getterReference == reference ||
              node.hasSetter && node.setterReference == reference,
        );
      } else {
        if (node.getterReference == reference) {
          // A static getter may invoke the initializer and accesses the storage
          // location of the field.
          collector.addReference(node.fieldReference);
          node.initializer?.accept(collector);
        } else if (node.setterReference == reference) {
          // A static setter only accesses the storage location of the field.
          collector.addReference(node.fieldReference);
        } else {
          assert(node.fieldReference == reference);
          // The field storage itself has no dependencies.
        }
      }
      return _buildReferenceDependencies();
    }
    throw UnsupportedError('Unexpected reference: $reference');
  }

  DirectReferenceDependencies _buildReferenceDependencies() {
    if (_references.isEmpty &&
        _constants.isEmpty &&
        _selectors.isEmpty &&
        _names.isEmpty) {
      return DirectReferenceDependencies.empty;
    }
    return DirectReferenceDependencies(
      _references.toDirectList(),
      _references.toDeferredList(),
      _constants.toDirectList(),
      _constants.toDeferredList(),
      _selectors.toDirectList(),
      _selectors.toDeferredList(),
      _names.toDirectList(),
      _names.toDeferredList(),
    );
  }

  PrefixId? _recognizeDeferredLoadingGuard(StaticInvocation node) {
    final target = node.target;
    if (target != _loadLibraryFromLoadId &&
        target != _checkLibraryIsLoadedFromLoadId) {
      return null;
    }
    if (target == _loadLibraryFromLoadId && node.parent is! AwaitExpression) {
      // Only a `await D.loadLibrary()` guarantees `D` is loaded.
      // A `var future = D.loadLibrary()` doesn't guarantee `D` is loaded.
      return null;
    }

    final args = node.arguments.positional;
    final loadId = (args[0] as IntLiteral).value;
    assert(loadId > 0); // 0 means root
    return _idTable.prefixId(_loadingMap.loadIdToDeferredImport[loadId]);
  }

  bool _isJsInteropImport(Procedure target) =>
      _isJsInteropImportCache[target] ??=
          JsInteropMemberData.fromMember(target, _coreTypes)?.isImport == true;

  bool _disableAllGuards(StaticInvocation node) {
    return node.target == _exportWasmFunction;
  }

  void _enqueueInstanceMembers(Class klass) {
    final superReference = klass.superclass?.reference;
    if (superReference != null) {
      _addDirectReference(superReference);
    }
    for (final m in klass.members) {
      if (m.isInstanceMember && !m.isAbstract) {
        if (m is Field) {
          if (!_devirtualizionOracle.isAlwaysStaticallyDispatchedTo(
            m.getterReference,
          )) {
            _addDirectReference(m.getterReference);
          }
          if (m.hasSetter) {
            if (!_devirtualizionOracle.isAlwaysStaticallyDispatchedTo(
              m.setterReference!,
            )) {
              _addDirectReference(m.setterReference!);
            }
          }
          continue;
        }
        assert(m is Procedure);
        if (!_devirtualizionOracle.isAlwaysStaticallyDispatchedTo(
          m.reference,
        )) {
          _addDirectReference(m.reference);
        }
      }
    }
  }

  void _addDirectReference(Reference used) {
    _references.addDirect(_idTable.referenceId(used));
  }
}

class _ConstantDependenciesCollector extends RecursiveVisitor {
  final DependenciesCollector _owner;
  _ConstantDependenciesCollector._(this._owner);

  @override
  void defaultConstantReference(Constant node) {
    if (node.isInstantiatedPerModule(_owner._translatorOptions)) {
      return;
    }
    _owner._constants.addDirect(_owner._idTable.constantId(node));
  }
}

class _ReferenceDependenciesCollector extends RecursiveVisitor {
  final DependenciesCollector _owner;
  final Reference reference;
  final List<PrefixId> _activeLoadGuards = [];

  _ReferenceDependenciesCollector._(this._owner, this.reference);

  // ---------------------------------------------------------------------------
  // Ensure all AST nodes are handled - in case future AST nodes are added, they
  // may affect control flow or dependency collection, so we want to know about
  // them by throwing here.
  // ---------------------------------------------------------------------------

  @override
  void defaultExpression(Expression node) => throw UnimplementedError();

  @override
  void defaultStatement(Statement node) => throw UnimplementedError();

  // ---------------------------------------------------------------------------
  // Only node that needs dependency collection & load active load guard
  // handling.
  // ---------------------------------------------------------------------------

  @override
  void visitStaticInvocation(StaticInvocation node) {
    if (_owner._disableAllGuards(node)) {
      // If a function looks like this:
      // ```
      //   void foo() {
      //     ...
      //     D.baz();
      //     ...
      //     _exportWasmFunction(baz);
      //     ...
      //   }
      //
      //   @pragma('wasm:weak-export')
      //   external ... baz(...);
      // ```
      // Then the intrinsifier will recognize `_exportWasmFunction(baz)`
      // specially and export the `baz` function from the same module as
      // `foo`. We therefore do not want `baz` to land in another module.
      final saved = _activeLoadGuards.toList();
      _activeLoadGuards.clear();
      node.visitChildren(this);
      addReference(node.targetReference);
      _activeLoadGuards.addAll(saved);
      return;
    }
    node.visitChildren(this);
    // JS interop helper imports live in the shared JS runtime import object, so
    // leave them unassigned and let each calling module import them directly.
    final target = node.target;
    if (!target.isExternal || !_owner._isJsInteropImport(target)) {
      addReference(node.targetReference);
    }
    if (_owner._recognizeDeferredLoadingGuard(node) case var guard?) {
      _activeLoadGuards.add(guard);
    }
  }

  // ---------------------------------------------------------------------------
  // AST Expressions & Statements that have merge points in them which need to
  // save & restore active load guards.
  // ---------------------------------------------------------------------------

  @override
  void visitAssertBlock(AssertBlock node) {
    if (_owner._assertsEnabled) {
      node.visitChildren(this);
      // Either the assert throws (in which case code after the assert is
      // unreachable) or the load guards produced in the assert evaluation still
      // hold.
    }
  }

  @override
  void visitAssertStatement(AssertStatement node) {
    if (_owner._assertsEnabled) {
      node.visitChildren(this);
      // Either the assert throws (in which case code after the assert is
      // unreachable) or the load guards produced in the assert evaluation still
      // hold.
    }
  }

  @override
  void visitLabeledStatement(LabeledStatement node) {
    final saved = _activeLoadGuards.length;
    node.body.accept(this);
    _activeLoadGuards.length = saved;
  }

  @override
  void visitWhileStatement(WhileStatement node) {
    // We execute the condition at least once.
    node.condition.accept(this);
    final saved = _activeLoadGuards.length;
    node.body.accept(this);
    _activeLoadGuards.length = saved;
  }

  @override
  void visitDoStatement(DoStatement node) {
    // We execute the body & condition at least once.
    //
    // NOTE: If the body contains a `break` it will target a separate
    // [LabeledStatement] which already handles re-setting guards.
    node.body.accept(this);
    node.condition.accept(this);
  }

  @override
  void visitForStatement(ForStatement node) {
    // We initialize the variables always.
    for (final variable in node.variableInitializations) {
      variable.accept(this);
    }
    // We alway execute the condition at least once.
    node.condition?.accept(this);
    final saved = _activeLoadGuards.length;
    node.body.accept(this);
    // If we perform updates then the body must have successfully been
    // executed.
    // (NOTE: break/continue are handled in kernel via lowering to
    // [LabeledStatement]s which will save&restore guards)
    for (final update in node.updates) {
      update.accept(this);
    }
    _activeLoadGuards.length = saved;
  }

  @override
  void visitForInStatement(ForInStatement node) {
    node.iterable.accept(this);

    final saved = _activeLoadGuards.length;
    node.body.accept(this);
    _activeLoadGuards.length = saved;
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    node.expression.accept(this);
    final saved = _activeLoadGuards.length;
    for (final c in node.cases) {
      for (final expression in c.expressions) {
        expression.accept(this);
        _activeLoadGuards.length = saved;
      }
      c.body.accept(this);
      _activeLoadGuards.length = saved;
    }
    assert(_activeLoadGuards.length == saved);
  }

  @override
  void visitIfStatement(IfStatement node) {
    node.condition.accept(this);

    final saved = _activeLoadGuards.length;
    node.then.accept(this);
    _activeLoadGuards.length = saved;
    node.otherwise?.accept(this);
    _activeLoadGuards.length = saved;
  }

  @override
  void visitTryCatch(TryCatch node) {
    final saved = _activeLoadGuards.length;
    node.body.accept(this);
    _activeLoadGuards.length = saved;
    for (final c in node.catches) {
      c.body.accept(this);
      _activeLoadGuards.length = saved;
    }
  }

  @override
  void visitTryFinally(TryFinally node) {
    final saved = _activeLoadGuards.length;
    node.body.accept(this);
    _activeLoadGuards.length = saved;
    node.finalizer.accept(this);
    // NOTE: Finalizer will always be executed and as such any load guard in it
    // will continue to hold after the finally block.
  }

  @override
  void visitLogicalExpression(LogicalExpression node) {
    node.left.accept(this);
    final saved = _activeLoadGuards.length;
    node.right.accept(this);
    _activeLoadGuards.length = saved;
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    node.condition.accept(this);

    final saved = _activeLoadGuards.length;
    node.then.accept(this);
    _activeLoadGuards.length = saved;
    node.otherwise.accept(this);
    _activeLoadGuards.length = saved;
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    final saved = _activeLoadGuards.length;
    node.visitChildren(this);
    _activeLoadGuards.length = saved;
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    final saved = _activeLoadGuards.length;
    node.visitChildren(this);
    _activeLoadGuards.length = saved;
  }

  @override
  void visitBreakStatement(BreakStatement node) {
    // Unreachable after [node].
  }
  @override
  void visitContinueSwitchStatement(ContinueSwitchStatement node) {
    // Unreachable after [node].
  }
  @override
  void visitRethrow(Rethrow node) {
    // Unreachable after [node].
  }
  @override
  void visitThrow(Throw node) {
    node.expression.accept(this);
    // Unreachable after [node].
  }

  @override
  void visitLoadLibrary(LoadLibrary node) =>
      throw StateError('Should have been lowered by now');

  @override
  void visitCheckLibraryIsLoaded(CheckLibraryIsLoaded node) =>
      throw StateError('Should have been lowered by now');

  // ---------------------------------------------------------------------------
  // Expressions that need to collect dependencies, but do not have control flow
  // in them and therefore don't need load guard handling.
  // ---------------------------------------------------------------------------

  @override
  void visitSuperPropertyGet(SuperPropertyGet node) {
    // NOTE: Super calls are direct calls and as such don't need to call
    // [addSelectorUse]/[addDynamicSelectorUse].
    node.visitChildren(this);
    _addSuperTargetReference(node.interfaceTarget, setter: false);
  }

  @override
  void visitSuperPropertySet(SuperPropertySet node) {
    // NOTE: Super calls are direct calls and as such don't need to call
    // [addSelectorUse]/[addDynamicSelectorUse].
    node.visitChildren(this);
    _addSuperTargetReference(node.interfaceTarget, setter: true);
  }

  @override
  void visitSuperMethodInvocation(SuperMethodInvocation node) {
    // NOTE: Super calls are direct calls and as such don't need to call
    // [addSelectorUse]/[addDynamicSelectorUse].
    node.visitChildren(this);
    _addSuperTargetReference(node.interfaceTarget, setter: false);
  }

  @override
  void visitInstanceGet(InstanceGet node) {
    node.visitChildren(this);
    final target = _owner._devirtualizionOracle.staticDispatchTargetForGet(
      node,
    );
    if (target != null) {
      addReference(target);
    } else {
      addSelectorUse(node.interfaceTarget, getter: true);
    }
  }

  @override
  void visitInstanceSet(InstanceSet node) {
    node.visitChildren(this);
    final target = _owner._devirtualizionOracle.staticDispatchTargetForSet(
      node,
    );
    if (target != null) {
      addReference(target);
    } else {
      addSelectorUse(node.interfaceTarget, getter: false);
    }
  }

  @override
  void visitInstanceInvocation(InstanceInvocation node) {
    node.visitChildren(this);
    final target = _owner._devirtualizionOracle.staticDispatchTargetForCall(
      node,
    );
    if (target != null) {
      addReference(target);
    } else {
      addSelectorUse(node.interfaceTarget, getter: false);
    }
  }

  @override
  void visitInstanceTearOff(InstanceTearOff node) {
    node.visitChildren(this);
    // There's no [Reference] in pure Kernel AST to represent the tear-off of a
    // method (**). So for the purpose of this code that works on pure Kernel
    // AST and collects dependencies, the method and it's tear-off are one
    // entity. We treat it as such by making any use of the method be a use of
    // tear-off as well - and vice versa.
    //
    // (**) The dart2wasm backend code does use multiple [Reference]s to
    // represent the same method, constructor etc - including tear-offs. Though
    // this is in the backend.
    addSelectorUse(node.interfaceTarget, getter: true);
    addSelectorUse(node.interfaceTarget, getter: false);
  }

  @override
  void visitDynamicGet(DynamicGet node) {
    node.visitChildren(this);
    addDynamicSelectorUse(node.name);
  }

  @override
  void visitDynamicSet(DynamicSet node) {
    node.visitChildren(this);
    addDynamicSelectorUse(node.name);
  }

  @override
  void visitDynamicInvocation(DynamicInvocation node) {
    node.visitChildren(this);
    addDynamicSelectorUse(node.name);
  }

  @override
  void visitFunctionInvocation(FunctionInvocation node) {
    // NOTE: [_Closure.call] is marked as `@pragma('wasm:entry-point')` and will
    // therefore be considered a selector use by the root.
    node.visitChildren(this);
  }

  @override
  void visitStaticGet(StaticGet node) {
    node.visitChildren(this);
    addReference(node.targetReference);
  }

  @override
  void visitStaticSet(StaticSet node) {
    node.visitChildren(this);
    addReference(node.targetReference);
  }

  @override
  void visitConstructorInvocation(ConstructorInvocation node) {
    node.visitChildren(this);
    addReference(node.targetReference);
  }

  @override
  void visitSuperInitializer(SuperInitializer node) {
    node.visitChildren(this);
    addReference(node.targetReference);
  }

  @override
  void visitRedirectingInitializer(RedirectingInitializer node) {
    node.visitChildren(this);
    addReference(node.targetReference);
  }

  @override
  void visitStaticTearOff(StaticTearOff node) {
    node.visitChildren(this);
    addReference(node.targetReference);
  }

  @override
  void defaultDartType(DartType node) {
    // Ignore: Dart2wasm doesn't defer RTI information atm.
  }

  @override
  void visitSupertype(Supertype node) {
    // Ignore: Dart2wasm doesn't defer RTI information atm.
  }

  @override
  void visitNullLiteral(NullLiteral node) {
    addConstant(NullConstant());
  }

  @override
  void visitStringLiteral(StringLiteral node) {
    if (_owner._translatorOptions.isPerModuleString(node.value)) {
      return;
    }
    addConstant(StringConstant(node.value));
  }

  @override
  void visitBoolLiteral(BoolLiteral node) {
    addConstant(BoolConstant(node.value));
  }

  @override
  void visitIntLiteral(IntLiteral node) {
    // Integers don't have identity, they are compared by value.
  }

  @override
  void visitDoubleLiteral(DoubleLiteral node) {
    // Doubles don't have identity, they are compared by value.
  }

  // The references needed by the codegen to handle
  // {List,Map,Set,Record}Literals are all marked with
  // @pragma('wasm:entry-point') and do not have to be explicitly
  // modeled as dependencies (they land in the root unit).

  @override
  void visitConstantExpression(ConstantExpression node) {
    final constant = node.constant;
    if (constant.isInstantiatedPerModule(_owner._translatorOptions)) {
      return;
    }
    addConstant(constant);
  }

  void addReference(Reference used) {
    _add(_owner._references, _owner._idTable.referenceId(used));
  }

  void addConstant(Constant used) {
    _add(_owner._constants, _owner._idTable.constantId(used));
  }

  void _addSuperTargetReference(
    Member interfaceTarget, {
    required bool setter,
  }) {
    final member = _owner._classHierarchy.getDispatchTarget(
      (reference.asMember).enclosingClass!.superclass!,
      interfaceTarget.name,
      setter: setter,
    )!;
    if (setter) {
      addReference(
        member is Field ? member.setterReference! : member.reference,
      );
    } else {
      addReference(member is Field ? member.getterReference : member.reference);
    }
  }

  void addDynamicSelectorUse(Name used) {
    _add(_owner._names, _owner._idTable.nameId(used));
  }

  void addSelectorUse(Member member, {required bool getter}) {
    final metadata = _owner.procedureAttributeMetadata[member]!;
    final selectorId = getter
        ? metadata.getterSelectorId
        : metadata.methodOrSetterSelectorId;
    _add(_owner._selectors, SelectorId(selectorId));
  }

  @pragma('vm:prefer-inline')
  void _add<K extends DenseId>(_DependencyBuffer<K> buffer, K id) {
    if (_activeLoadGuards.isEmpty) {
      buffer.addDirect(id);
    } else {
      buffer.addDeferred(id, _activeLoadGuards.last);
    }
  }

  // ---------------------------------------------------------------------------
  // Expressions & Statements that do not need special handling:
  //
  //   * they don't introduce reference/constant/selector depencencies
  //   * they don't introduce control flow and as such: any load guard valid
  //     before the node is still valid after the node, any load guard activated
  //     in the children stays active after the node
  // ---------------------------------------------------------------------------

  @override
  void visitExpressionStatement(ExpressionStatement node) =>
      node.visitChildren(this);
  @override
  void visitBlock(Block node) => node.visitChildren(this);
  @override
  void visitEmptyStatement(EmptyStatement node) => node.visitChildren(this);
  @override
  void defaultVariable(Variable node) => node.visitChildren(this);
  @override
  void visitReturnStatement(ReturnStatement node) => node.visitChildren(this);
  @override
  void visitYieldStatement(YieldStatement node) => node.visitChildren(this);
  @override
  void visitVariableStatement(VariableStatement node) =>
      node.visitChildren(this);

  @override
  void visitLet(Let node) => node.visitChildren(this);
  @override
  void visitAuxiliaryExpression(AuxiliaryExpression node) =>
      throw UnimplementedError();
  @override
  void visitInvalidExpression(InvalidExpression node) =>
      throw UnimplementedError();
  @override
  void visitVariableGet(VariableGet node) => node.visitChildren(this);
  @override
  void visitVariableSet(VariableSet node) => node.visitChildren(this);
  @override
  void visitFunctionTearOff(FunctionTearOff node) => node.visitChildren(this);
  @override
  void visitAbstractSuperPropertyGet(AbstractSuperPropertyGet node) =>
      node.visitChildren(this);
  @override
  void visitAbstractSuperPropertySet(AbstractSuperPropertySet node) =>
      node.visitChildren(this);

  @override
  void visitLocalFunctionInvocation(LocalFunctionInvocation node) =>
      node.visitChildren(this);
  @override
  void visitInstanceGetterInvocation(InstanceGetterInvocation node) =>
      node.visitChildren(this);
  @override
  void visitEqualsNull(EqualsNull node) => node.visitChildren(this);
  @override
  void visitEqualsCall(EqualsCall node) => node.visitChildren(this);
  @override
  void visitAbstractSuperMethodInvocation(AbstractSuperMethodInvocation node) =>
      node.visitChildren(this);
  @override
  void visitRedirectingFactoryInvocation(RedirectingFactoryInvocation node) =>
      node.visitChildren(this);
  @override
  void visitNot(Not node) => node.visitChildren(this);
  @override
  void visitNullCheck(NullCheck node) => node.visitChildren(this);
  @override
  void visitStringConcatenation(StringConcatenation node) =>
      node.visitChildren(this);
  @override
  void visitListConcatenation(ListConcatenation node) =>
      node.visitChildren(this);
  @override
  void visitSetConcatenation(SetConcatenation node) => node.visitChildren(this);
  @override
  void visitMapConcatenation(MapConcatenation node) => node.visitChildren(this);
  @override
  void visitInstanceCreation(InstanceCreation node) => node.visitChildren(this);
  @override
  void visitFileUriExpression(FileUriExpression node) =>
      node.visitChildren(this);
  @override
  void visitIsExpression(IsExpression node) => node.visitChildren(this);
  @override
  void visitAsExpression(AsExpression node) => node.visitChildren(this);
  @override
  void visitSymbolLiteral(SymbolLiteral node) => node.visitChildren(this);
  @override
  void visitTypeLiteral(TypeLiteral node) => node.visitChildren(this);
  @override
  void visitThisExpression(ThisExpression node) => node.visitChildren(this);
  @override
  void visitListLiteral(ListLiteral node) => node.visitChildren(this);
  @override
  void visitSetLiteral(SetLiteral node) => node.visitChildren(this);
  @override
  void visitMapLiteral(MapLiteral node) => node.visitChildren(this);
  @override
  void visitRecordLiteral(RecordLiteral node) => node.visitChildren(this);
  @override
  void visitAwaitExpression(AwaitExpression node) => node.visitChildren(this);
  @override
  void visitBlockExpression(BlockExpression node) => node.visitChildren(this);
  @override
  void visitInstantiation(Instantiation node) => node.visitChildren(this);
  @override
  void visitTypedefTearOff(TypedefTearOff node) => node.visitChildren(this);
  @override
  void visitRecordIndexGet(RecordIndexGet node) => node.visitChildren(this);
  @override
  void visitRecordNameGet(RecordNameGet node) => node.visitChildren(this);
  @override
  void visitConstructorTearOff(ConstructorTearOff node) =>
      node.visitChildren(this);
}

class DirectReferenceDependencies {
  static final empty = DirectReferenceDependencies(
    IdList.empty(),
    DeferredEdgeList.empty(),
    IdList.empty(),
    DeferredEdgeList.empty(),
    IdList.empty(),
    DeferredEdgeList.empty(),
    IdList.empty(),
    DeferredEdgeList.empty(),
  );

  // The static dependencies.
  final IdList<ReferenceId> references;
  final DeferredEdgeList<ReferenceId> deferredReferences;
  final IdList<ConstantId> constants;
  final DeferredEdgeList<ConstantId> deferredConstants;

  // The selectors used during calls.
  final IdList<SelectorId> selectorIds;
  final DeferredEdgeList<SelectorId> deferredSelectorIds;
  final IdList<NameId> dynamicSelectors;
  final DeferredEdgeList<NameId> deferredDynamicSelectors;

  DirectReferenceDependencies(
    this.references,
    this.deferredReferences,
    this.constants,
    this.deferredConstants,
    this.selectorIds,
    this.deferredSelectorIds,
    this.dynamicSelectors,
    this.deferredDynamicSelectors,
  );

  DirectReferenceDependencies withUpdatedReferences(
    IdList<ReferenceId> references,
    DeferredEdgeList<ReferenceId> deferredReferences,
  ) => DirectReferenceDependencies(
    references,
    deferredReferences,
    constants,
    deferredConstants,
    selectorIds,
    deferredSelectorIds,
    dynamicSelectors,
    deferredDynamicSelectors,
  );

  bool get isEmpty =>
      references.isEmpty &&
      deferredReferences.isEmpty &&
      constants.isEmpty &&
      deferredConstants.isEmpty &&
      selectorIds.isEmpty &&
      deferredSelectorIds.isEmpty &&
      dynamicSelectors.isEmpty &&
      deferredDynamicSelectors.isEmpty;
}

class DirectConstantDependencies {
  static final empty = DirectConstantDependencies(IdList.empty(), null);

  final IdList<ConstantId> constants;
  final ReferenceId? reference;

  DirectConstantDependencies(this.constants, this.reference);

  bool get isEmpty => constants.isEmpty && reference == null;
}

/// Computes the roots for each deferred import.
ProgramPrefixUsages computePrefixRoots(
  IdTable idTable,
  IdList<ReferenceId> programRoots,
  IdList<SelectorId> programSelectorRoots,
  IdMap<ReferenceId, DirectReferenceDependencies> directReferenceDependencies,
) {
  final prefixCount = idTable.prefixCount;
  final builders = IdMap<PrefixId, _PrefixUsagesBuilder?>.filled(
    prefixCount,
    null,
  );

  @pragma('vm:prefer-inline')
  void collectEdges<K extends DenseId>(
    DeferredEdgeList<K> edges,
    IdBuffer<K> Function(_PrefixUsagesBuilder) bufferOf,
  ) {
    for (int i = 0; i < edges.length; ++i) {
      final (targetId, prefixId) = edges[i];
      assert(prefixId != PrefixId.root);
      bufferOf(builders[prefixId] ??= _PrefixUsagesBuilder()).add(targetId);
    }
  }

  for (final deps in directReferenceDependencies.values) {
    collectEdges(deps.deferredReferences, (b) => b.references);
    collectEdges(deps.deferredConstants, (b) => b.constants);
    collectEdges(deps.deferredSelectorIds, (b) => b.selectorIds);
    collectEdges(deps.deferredDynamicSelectors, (b) => b.selectorNames);
  }

  final usages = IdMap<PrefixId, PrefixUsages?>.generate(
    prefixCount,
    (prefixId) => builders[prefixId]?.build(),
  );
  usages[PrefixId.root] = PrefixUsages(
    programRoots,
    IdList.empty(),
    programSelectorRoots,
    IdList.empty(),
  );
  return usages;
}

/// Maps each deferred library import to [PrefixUsages].
///
/// Depending on the usage, the [PrefixUsages] may only be the roots (i.e. the
/// ones accessed directly via `D.*` accesses) or it may be the transitive
/// closure of them or the transitive closure minus that of dominators.
typedef ProgramPrefixUsages = IdMap<PrefixId, PrefixUsages?>;

class PrefixUsages {
  final IdList<ReferenceId> references;
  final IdList<ConstantId> constants;

  // Sorted by the constructor, so that [usesSelector] can binary-search them.
  final IdList<SelectorId> selectorIds;
  final IdList<NameId> selectorNames;

  PrefixUsages(
    this.references,
    this.constants,
    this.selectorIds,
    this.selectorNames,
  ) {
    selectorIds.sort();
    selectorNames.sort();
  }

  bool usesSelector(SelectorId selectorId, NameId? nameId) =>
      selectorIds.containsSorted(selectorId) ||
      (nameId != null && selectorNames.containsSorted(nameId));
}

class _PrefixUsagesBuilder {
  final references = IdBuffer<ReferenceId>();
  final constants = IdBuffer<ConstantId>();
  final selectorIds = IdBuffer<SelectorId>();
  final selectorNames = IdBuffer<NameId>();

  PrefixUsages build() => PrefixUsages(
    references.toIdList(),
    constants.toIdList(),
    selectorIds.toIdList(),
    selectorNames.toIdList(),
  );
}

/// The direct and deferred dependencies of one kind collected for a single
/// reference or constant. Reused across them via [reset].
class _DependencyBuffer<K extends DenseId> {
  final Set<K> _direct = {};
  final Map<K, Set<PrefixId>> _deferred = {};

  bool get isEmpty => _direct.isEmpty && _deferred.isEmpty;

  void reset() {
    _direct.clear();
    _deferred.clear();
  }

  @pragma('vm:prefer-inline')
  void addDirect(K id) {
    if (_direct.add(id) && _deferred.isNotEmpty) {
      _deferred.remove(id);
    }
  }

  @pragma('vm:prefer-inline')
  void addDeferred(K id, PrefixId guard) {
    if (!_direct.contains(id)) {
      (_deferred[id] ??= {}).add(guard);
    }
  }

  IdList<K> toDirectList() => IdList.of(_direct);
  DeferredEdgeList<K> toDeferredList() => DeferredEdgeList.fromMap(_deferred);
}
