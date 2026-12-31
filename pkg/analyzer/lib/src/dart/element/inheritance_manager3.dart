// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:math' as math;

import 'package:_fe_analyzer_shared/src/base/analyzer_public_api.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/extensions.dart';
import 'package:analyzer/src/dart/element/member.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/dart/element/type_algebra.dart';
import 'package:analyzer/src/dart/element/type_system.dart';
import 'package:analyzer/src/fine/requirements.dart';
import 'package:analyzer/src/utilities/extensions/collection.dart';

/// The lookup through `super` found a member with the name, but it is not
/// concrete, so it can't be invoked.
final class AbstractMemberSuperLookupRecovery extends SuperLookupRecovery {
  final InternalExecutableElement member;

  new(this.member);
}

/// Failure because of there is no most specific signature in [candidates].
class CandidatesConflict extends Conflict {
  /// The list has at least two items, because the only item is always valid.
  final List<InternalExecutableElement> candidates;

  new({required super.name, required this.candidates});
}

/// Failure to find a valid signature from superinterfaces.
class Conflict {
  /// The name for which we failed to find a valid signature.
  final Name name;

  new({required this.name});
}

/// The extension type inherits a method and a setter with the same name,
/// and does not preclude them.
class ExtensionTypeConflictingInheritedMethodAndSetterConflict
    extends Conflict {
  final InternalMethodElement method;
  final InternalSetterElement setter;

  new({required super.name, required this.method, required this.setter});
}

/// The extension type has a static member that conflicts with an inherited
/// instance member.
class ExtensionTypeConflictingStaticAndInstanceConflict extends Conflict {
  final InternalExecutableElement declared;
  final InternalExecutableElement inherited;

  new({required super.name, required this.declared, required this.inherited});
}

/// Failure because of a getter and a method from direct superinterfaces.
class GetterMethodConflict extends Conflict {
  final InternalGetterElement getter;
  final InternalMethodElement method;

  new({required super.name, required this.getter, required this.method});
}

/// The extension type has both an extension and non-extension member
/// signature with the same name.
class HasNonExtensionAndExtensionMemberConflict extends Conflict {
  final List<InternalExecutableElement> nonExtension;
  final List<InternalExecutableElement> extension;

  new({
    required super.name,
    required this.nonExtension,
    required this.extension,
  });
}

/// Manages knowledge about interface types and their members.
class InheritanceManager3 {
  static final _noSuchMethodName = Name(
    null,
    MethodElement.NO_SUCH_METHOD_METHOD_NAME,
  );

  /// Cached instance interfaces for [InterfaceElementImpl].
  final Map<InterfaceElementImpl, Interface> _interfaces = {};

  /// Tracks signatures from superinterfaces that were combined.
  /// It is used to track dependencies in manifests.
  final Map<InterfaceElementImpl, Map<Name, List<InternalExecutableElement>>>
  _combinedSignatures = {};

  /// The set of classes that are currently being processed, used to detect
  /// self-referencing cycles.
  final Set<InterfaceElementImpl> _processingClasses = {};

  /// Combine types of [candidates] into a single most specific type.
  ///
  /// If such signature does not exist, return `null`, and if [conflicts] is
  /// not `null`, add a new [Conflict] to it.
  ///
  /// If there are several most specific types, they are combined as described
  /// in [_combinedSignatureType].
  FunctionTypeImpl? combineSignatureTypes({
    required TypeSystemImpl typeSystem,
    required List<InternalExecutableElement> candidates,
    required Name name,
    List<Conflict>? conflicts,
  }) {
    if (candidates.length == 1) {
      return candidates[0].type;
    }

    var validOverrides = _getValidOverrides(
      typeSystem: typeSystem,
      candidates: candidates,
    );

    if (validOverrides.isEmpty) {
      conflicts?.add(CandidatesConflict(name: name, candidates: candidates));
      return null;
    }

    // Often there is one most specific signature.
    if (validOverrides.length == 1) {
      return validOverrides[0].type;
    }

    return _combinedSignatureType(
      typeSystem: typeSystem,
      validOverrides: validOverrides,
    );
  }

  /// Returns the concrete instance members with [name] declared in the
  /// superclass chain of [element].
  ///
  /// The chain consists of [element]'s superclass and applied mixins (including
  /// any mixins applied by those mixins), recursively. If [forMixinIndex] is
  /// non-negative, it indexes `element.mixins` and selects the superclass chain
  /// of that mixin application (the nominal superclass `S` and the mixins
  /// before [forMixinIndex]: `S&M0&…&M{k-1}` where `k = forMixinIndex`).
  ///
  /// Only concrete members declared in the chain are included (no
  /// `noSuchMethod` forwarders and no abstract members). Members are returned
  /// without type substitution and in unspecified order. The result is empty
  /// for [MixinElement]s and [ExtensionTypeElement]s.
  List<InternalExecutableElement> getConcreteMembersInSuperclassChain(
    InterfaceElement element,
    Name name, {
    int forMixinIndex = -1,
  }) {
    element as InterfaceElementImpl; // TODO(scheglov): remove cast
    if (element is MixinElementImpl || element is ExtensionTypeElementImpl) {
      return const [];
    }

    var result = <InternalExecutableElement>[];
    var visited = <InterfaceElementImpl>{element};

    bool collectTarget(InterfaceElementImpl target) {
      if (!visited.add(target)) {
        return false;
      }
      if (getMember(target, name, concrete: true) == null) {
        return false;
      }
      var member = _getInterface(target).declared[name];
      if (member != null && !member.isAbstract) {
        result.add(member);
      }
      return true;
    }

    void collectMixin(InterfaceElementImpl mixinElement) {
      if (!collectTarget(mixinElement)) {
        return;
      }
      for (var nestedMixin in mixinElement.mixins) {
        collectMixin(nestedMixin.element);
      }
    }

    InterfaceElementImpl? current = element;
    var mixinIndexLimit = forMixinIndex;

    while (current != null) {
      var mixins = current.mixins;
      var limit = mixinIndexLimit >= 0
          ? math.min(mixinIndexLimit, mixins.length)
          : mixins.length;
      mixinIndexLimit = -1;

      for (var i = 0; i < limit; i++) {
        collectMixin(mixins[i].element);
      }

      var superElement = current.supertype?.element;
      if (superElement == null || !collectTarget(superElement)) {
        break;
      }
      current = superElement;
    }

    return result;
  }

  /// Returns the most specific signature of the member with the given [name]
  /// that [element] inherits from the mixins, superclasses, or interfaces.
  ///
  /// Returns `null` if no member is inherited because the member is not
  /// declared at all, or because there is no the most specific signature.
  ///
  /// This is equivalent to `getInheritedMap(type)[name]`.
  InternalExecutableElement? getInherited(InterfaceElement element, Name name) {
    element as InterfaceElementImpl; // TODO(scheglov): remove cast
    return getInheritedMap(element)[name];
  }

  /// Returns signatures of all concrete members that the given [element]
  /// inherits from the superclasses and mixins.
  Map<Name, InternalExecutableElement> getInheritedConcreteMap(
    InterfaceElement element,
  ) {
    element as InterfaceElementImpl; // TODO(scheglov): remove cast
    if (element is ExtensionTypeElementImpl) {
      return const {};
    }

    var interface = getInterface(element);
    if (interface.superImplemented.isEmpty) {
      assert(element.name == 'Object');
      return const {};
    }

    return interface.superImplemented.last;
  }

  /// Returns the mapping from names to most specific signatures of members
  /// inherited from the super-interfaces (superclasses, mixins, and
  /// interfaces).
  ///
  /// If there is no most specific signature for a name, the corresponding name
  /// will not be included.
  Map<Name, InternalExecutableElement> getInheritedMap(
    InterfaceElement element,
  ) {
    element as InterfaceElementImpl; // TODO(scheglov): remove cast

    var interface = getInterface(element);
    var inheritedMap = interface.inheritedMap;
    if (inheritedMap == null) {
      inheritedMap = interface.inheritedMap = {};
      _findMostSpecificFromNamedCandidates(
        element,
        inheritedMap,
        element is ExtensionTypeElementImpl
            ? interface.redeclared
            : interface.overridden,
      );
    }
    return inheritedMap;
  }

  /// Returns the interface of the given [element].
  ///
  /// The interface might include private members, not necessary accessible in
  /// all libraries.
  Interface getInterface(InterfaceElement element) {
    element as InterfaceElementImpl; // TODO(scheglov): remove cast
    globalResultRequirements?.record_interface_all(element: element);
    return _getInterface(element);
  }

  /// Returns the member with the given [name].
  ///
  /// If [concrete] is `true`, the concrete implementation is returned, whether
  /// from the given [element] or its superclass.
  ///
  /// If [forSuper] is `true`, then [concrete] is implied, and only concrete
  /// members from the superclass are considered.
  ///
  /// If [forMixinIndex] is specified, only the nominal superclass, and the
  /// given number of mixins after it are considered. For example for `1` in
  /// `class C extends S with M1, M2, M3`, only `S` and `M1` are considered.
  InternalExecutableElement? getMember(
    InterfaceElement element,
    Name name, {
    bool concrete = false,
    int forMixinIndex = -1,
    bool forSuper = false,
  }) {
    element as InterfaceElementImpl; // TODO(scheglov): remove cast

    var interface = _getInterface(element);

    InternalExecutableElement? result;
    if (forSuper) {
      if (element is ExtensionTypeElementImpl) {
        return null;
      } else {
        var superImplemented = interface.superImplemented;
        if (forMixinIndex >= 0) {
          result = superImplemented[forMixinIndex][name];
        } else if (superImplemented.isNotEmpty) {
          result = superImplemented.last[name];
        } else {
          assert(element.name == 'Object');
          return null;
        }
      }
    } else if (concrete) {
      result = interface.implemented[name];
    } else {
      result = interface.map[name];
    }

    globalResultRequirements?.record_interface_getMember(
      element: element,
      nameObj: name,
      methodElement: result,
      concrete: concrete,
      forSuper: forSuper,
      forMixinIndex: forMixinIndex,
    );
    return result;
  }

  /// Returns the result of [getMember] with [type] substitution.
  InternalExecutableElement? getMember3(
    InterfaceType type,
    Name name, {
    bool concrete = false,
    int forMixinIndex = -1,
    bool forSuper = false,
  }) {
    type as InterfaceTypeImpl; // TODO(scheglov): remove cast
    var rawElement = getMember(
      type.element,
      name,
      concrete: concrete,
      forMixinIndex: forMixinIndex,
      forSuper: forSuper,
    );
    if (rawElement == null) {
      return null;
    }

    var substitution = Substitution.fromInterfaceType(type);
    return rawElement.substitute(substitution);
  }

  /// Return all members of mixins, superclasses, and interfaces that a member
  /// with the given [name], defined in the [element], would override; or `null`
  /// if no members would be overridden.
  List<InternalExecutableElement>? getOverridden(
    InterfaceElement element,
    Name name,
  ) {
    var interface = getInterface(element);
    return interface.overridden[name];
  }

  /// Returns an instance member of [type], declared in another library than
  /// [name] and spelled like the private [name], or `null` if there is none.
  ///
  /// This is for reporting a failed lookup of [name]: `_foo` of another
  /// library is a different name, so the lookup doesn't find it. The manifests
  /// of interfaces don't include private names, so we ask the declarations,
  /// which records requirements for private names too.
  ///
  /// Static members are ignored, because the lookup of instance members would
  /// not find them even if [name] were accessible.
  InternalExecutableElement? getPrivateMemberOfOtherLibrary(
    InterfaceTypeImpl type,
    Name name,
  ) {
    var spelling = name.forGetter.name;
    for (var candidate in [type, ...type.element.allSupertypes]) {
      var declaration = candidate.element;
      if (declaration.library.uri != name.libraryUri) {
        if (declaration.getGetter(spelling) ??
                declaration.getMethod(spelling) ??
                declaration.getSetter(spelling)
            case var member?) {
          if (!member.isStatic) {
            return member;
          }
        }
      }
    }
    return null;
  }

  /// Returns why the lookup of [name] through `super` in [element] found no
  /// concrete member to invoke.
  ///
  /// This is recovery, for when [getMember] with `forSuper` returned `null`.
  SuperLookupRecovery recoverFailedSuperLookup(
    InterfaceElement element,
    Name name,
  ) {
    element as InterfaceElementImpl; // TODO(scheglov): remove cast

    // What `super` sees, excluding the interfaces that [element] implements.
    var superTypes = switch (element) {
      ClassElementImpl() => [?element.supertype, ...element.mixins],
      EnumElementImpl() => [?element.supertype, ...element.mixins],
      ExtensionTypeElementImpl() => const <InterfaceTypeImpl>[],
      MixinElementImpl() => element.superclassConstraints,
    };

    // Returns the member with [memberName] that `super` has, abstract or
    // concrete. Records requirements for [memberName] only.
    InternalExecutableElement? getSuperMember(Name memberName) {
      if (element is MixinElementImpl) {
        return getMember(element, memberName, forSuper: true);
      }
      for (var type in superTypes.reversed) {
        if (getMember3(type, memberName) case var member?) {
          return member;
        }
      }
      return null;
    }

    // Returns a member that `super` has, declared in another library and
    // spelled like the private [name].
    InternalExecutableElement? getPrivateOfOtherLibrary() {
      for (var superType in superTypes) {
        if (getPrivateMemberOfOtherLibrary(superType, name) case var member?) {
          return member;
        }
      }
      return null;
    }

    if (getSuperMember(name) case var member?) {
      return AbstractMemberSuperLookupRecovery(member);
    }

    // A getter or method instead of a setter, or a setter instead of a getter.
    var otherName = name.isSetter ? name.forGetter : name.forSetter;
    if (getSuperMember(otherName) case var member?) {
      return MissingMemberSuperLookupRecovery(member);
    }

    // The lookups above don't find a private member of another library,
    // because `_foo` of another library is a different name. Look for one,
    // to report that it is private. A public name is the same in every
    // library, so the lookups above would have found it.
    if (!name.isPublic) {
      return MissingMemberSuperLookupRecovery(getPrivateOfOtherLibrary());
    }

    return const MissingMemberSuperLookupRecovery(null);
  }

  /// Remove interfaces for classes defined in specified libraries.
  void removeOfLibraries(Set<Uri> uriSet) {
    _interfaces.removeWhere((element, _) {
      return uriSet.contains(element.library.uri);
    });
  }

  void _addCandidates({
    required Map<Name, List<InternalExecutableElement>> namedCandidates,
    required MapSubstitution substitution,
    required Interface interface,
  }) {
    var map = interface.map;

    /// Optimization: Simple/common case of no substitution.
    if (identical(substitution, Substitution.empty)) {
      for (var entry in map.entries) {
        var candidates = namedCandidates[entry.key] ??=
            <InternalExecutableElement>[];
        candidates.add(entry.value);
      }
    } else {
      for (var entry in map.entries) {
        var candidate = entry.value;
        candidate = candidate.substitute(substitution);
        var candidates = namedCandidates[entry.key] ??=
            <InternalExecutableElement>[];
        candidates.add(candidate);
      }
    }
  }

  void _addImplemented(
    Map<Name, InternalExecutableElement> implemented,
    InterfaceElementImpl element,
  ) {
    var libraryUri = element.library.uri;

    void addMember(InternalExecutableElement member) {
      if (!member.isAbstract && !member.isStatic) {
        var lookupName = member.lookupName;
        if (lookupName != null) {
          var name = Name(libraryUri, lookupName);
          implemented[name] = member;
        }
      }
    }

    element.methods.forEach(addMember);
    element.getters.forEach(addMember);
    element.setters.forEach(addMember);
  }

  void _addMixinMembers({
    required Map<Name, InternalExecutableElement> implemented,
    required MapSubstitution substitution,
    required Interface mixin,
  }) {
    for (var entry in mixin.implemented.entries) {
      var executable = entry.value;
      if (executable.isAbstract) {
        continue;
      }

      var class_ = executable.enclosingElement2;
      if (class_ is ClassElement && class_.isDartCoreObject) {
        continue;
      }

      executable = executable.substitute(substitution);
      implemented[entry.key] = executable;
    }
  }

  /// Check that all [candidates] for the given [name] have the same kind, all
  /// getters, all methods, or all setter.  If a conflict found, return the
  /// new [Conflict] instance that describes it.
  Conflict? _checkForGetterMethodConflict(
    Name name,
    List<InternalExecutableElement> candidates,
  ) {
    assert(candidates.length > 1);

    InternalGetterElement? getter;
    InternalMethodElement? method;
    for (var candidate in candidates) {
      switch (candidate) {
        case InternalGetterElement():
          getter ??= candidate;
        case InternalMethodElement():
          method ??= candidate;
      }
    }

    if (getter == null || method == null) {
      return null;
    } else {
      return GetterMethodConflict(name: name, getter: getter, method: method);
    }
  }

  /// Combine [candidates] into a single signature in the [targetClass].
  ///
  /// If such signature does not exist, return `null`, and if [conflicts] is
  /// not `null`, add a new [Conflict] to it.
  @pragma("vm:prefer-inline")
  InternalExecutableElement? _combineSignatures({
    required InterfaceElementImpl targetClass,
    required List<InternalExecutableElement> candidates,
    required Name name,
    List<Conflict>? conflicts,
  }) {
    // If just one candidate, it is always valid.
    if (candidates.length == 1) {
      return candidates[0];
    }

    return _combineSignaturesImpl(
      targetClass: targetClass,
      candidates: candidates,
      name: name,
      conflicts: conflicts,
    );
  }

  /// Combine [candidates] into a single signature in the [targetClass].
  ///
  /// If such signature does not exist, return `null`, and if [conflicts] is
  /// not `null`, add a new [Conflict] to it.
  ///
  /// Split from [_combineSignatures] to allow the common case (only 1
  /// candidate) to be inlined.
  InternalExecutableElement? _combineSignaturesImpl({
    required InterfaceElementImpl targetClass,
    required List<InternalExecutableElement> candidates,
    required Name name,
    List<Conflict>? conflicts,
  }) {
    var targetLibrary = targetClass.library;
    var typeSystem = targetLibrary.typeSystem;

    var validOverrides = _getValidOverrides(
      candidates: candidates,
      typeSystem: typeSystem,
    );

    if (validOverrides.isEmpty) {
      conflicts?.add(CandidatesConflict(name: name, candidates: candidates));
      return null;
    }

    // https://github.com/flutter/flutter/issues/178925#issuecomment-3573399510
    // TODO(scheglov): Consider having only one merge pass of candidates.
    var expandedCandidates = candidates;
    if (candidates.any((c) => _isCombinedFor(c, targetClass))) {
      expandedCandidates = [];
      for (var candidate in candidates) {
        if (_isCombinedFor(candidate, targetClass)) {
          if (_combinedSignatures[targetClass]?[name] case var previous?) {
            expandedCandidates.addAll(previous);
            continue;
          }
        }
        expandedCandidates.add(candidate);
      }
    }

    (_combinedSignatures[targetClass] ??= {})[name] = expandedCandidates;

    return _topMerge(typeSystem, targetClass, candidates, validOverrides);
  }

  /// The given [namedCandidates] maps names to candidates from direct
  /// superinterfaces.  Find the most specific signature, and put it into the
  /// [map], if there is no one yet (from the class itself).  If there is no
  /// such single most specific signature (i.e. no valid override), then add a
  /// new conflict description.
  List<Conflict> _findMostSpecificFromNamedCandidates(
    InterfaceElementImpl targetClass,
    Map<Name, InternalExecutableElement> map,
    Map<Name, List<InternalExecutableElement>> namedCandidates,
  ) {
    var conflicts = <Conflict>[];

    for (var entry in namedCandidates.entries) {
      var name = entry.key;
      var candidates = entry.value;

      // There is no way to resolve the getter / method conflict.
      if (candidates.length > 1) {
        var conflict = _checkForGetterMethodConflict(name, candidates);
        if (conflict != null) {
          conflicts.add(conflict);
          continue;
        }
      }

      if (map.containsKey(name)) {
        continue;
      }

      var combinedSignature = _combineSignatures(
        targetClass: targetClass,
        candidates: candidates,
        name: name,
        conflicts: conflicts,
      );

      if (combinedSignature != null) {
        map[name] = combinedSignature;
        continue;
      }
    }

    return conflicts;
  }

  /// Implementation of [getInterface], without dependency tracking.
  Interface _getInterface(InterfaceElement element) {
    element as InterfaceElementImpl; // TODO(scheglov): remove cast
    var result = _interfaces[element];
    if (result != null) {
      return result;
    }
    _interfaces[element] = Interface._empty;

    if (!_processingClasses.add(element)) {
      return Interface._empty;
    }

    try {
      if (element is ExtensionTypeElementImpl) {
        result = _getInterfaceExtensionType(element);
      } else if (element is MixinElementImpl) {
        result = _getInterfaceMixin(element);
      } else {
        result = _getInterfaceClass(element);
      }
    } finally {
      _processingClasses.remove(element);
    }

    _interfaces[element] = result;
    return result;
  }

  Interface _getInterfaceClass(InterfaceElementImpl element) {
    var namedCandidates = <Name, List<InternalExecutableElement>>{};
    var superImplemented = <Map<Name, InternalExecutableElement>>[];
    var implemented = <Name, InternalExecutableElement>{};

    InterfaceType? superType = element.supertype;

    Interface? superTypeInterface;
    if (superType != null) {
      superType as InterfaceTypeImpl;
      var substitution = Substitution.fromInterfaceType(superType);
      superTypeInterface = getInterface(superType.element);
      _addCandidates(
        namedCandidates: namedCandidates,
        substitution: substitution,
        interface: superTypeInterface,
      );

      /// Optimization: Simple/common case of no substitution.
      if (identical(substitution, Substitution.empty)) {
        implemented.addAll(superTypeInterface.implemented);
      } else {
        for (var entry in superTypeInterface.implemented.entries) {
          var executable = entry.value;
          executable = executable.substitute(substitution);
          implemented[entry.key] = executable;
        }
      }

      superImplemented.add(implemented);
    }

    // TODO(scheglov): Handling of members for super and mixins is not
    // optimal. We always have just one member for each name in super,
    // multiple candidates happen only when we merge super and multiple
    // interfaces. Consider using `Map<Name, ExecutableElement>` here.

    // Made nullable for the common case that there are no mixins or no
    // conflicts.
    List<List<Conflict>>? mixinsConflicts;
    for (var mixin in element.mixins) {
      var mixinElement = mixin.element;
      var substitution = Substitution.fromInterfaceType(mixin);
      var mixinInterface = getInterface(mixinElement);
      // `class X extends S with M1, M2 {}` is semantically a sequence of:
      //     class S&M1 extends S implements M1 {
      //       // declared M1 members
      //     }
      //     class S&M2 extends S&M1 implements M2 {
      //       // declared M2 members
      //     }
      //     class X extends S&M2 {
      //       // declared X members
      //     }
      // So, each mixin always replaces members in the interface.
      // And there are individual override conflicts for each mixin.
      var candidatesFromSuperAndMixin =
          <Name, List<InternalExecutableElement>>{};
      var mixinConflicts = <Conflict>[];
      for (var entry in mixinInterface.map.entries) {
        var name = entry.key;
        var candidate = entry.value.substitute(substitution);

        var currentList = namedCandidates[name];
        if (currentList == null) {
          namedCandidates[name] = [candidate];
          continue;
        }

        var current = currentList.single;
        if (candidate.enclosingElement2 == mixinElement) {
          namedCandidates[name] = [candidate];
          if (current.kind != candidate.kind) {
            var currentIsGetter = current is InternalGetterElement;
            mixinConflicts.add(
              GetterMethodConflict(
                name: name,
                getter: currentIsGetter
                    ? current
                    : candidate as InternalGetterElement,
                method: currentIsGetter
                    ? candidate as InternalMethodElement
                    : current as InternalMethodElement,
              ),
            );
          }
        } else {
          candidatesFromSuperAndMixin[name] = [current, candidate];
        }
      }

      // Merge members from the superclass and the mixin interface.
      {
        var map = <Name, InternalExecutableElement>{};
        _findMostSpecificFromNamedCandidates(
          element,
          map,
          candidatesFromSuperAndMixin,
        );
        for (var entry in map.entries) {
          namedCandidates[entry.key] = [entry.value];
        }
      }

      (mixinsConflicts ??= <List<Conflict>>[]).add(mixinConflicts);

      implemented = Map.of(implemented);
      _addMixinMembers(
        implemented: implemented,
        substitution: substitution,
        mixin: mixinInterface,
      );

      superImplemented.add(implemented);
    }

    for (var interface in element.interfaces) {
      _addCandidates(
        namedCandidates: namedCandidates,
        substitution: Substitution.fromInterfaceType(interface),
        interface: getInterface(interface.element),
      );
    }

    implemented = Map.of(implemented);
    _addImplemented(implemented, element);

    // If a class declaration has a member declaration, the signature of that
    // member declaration becomes the signature in the interface.
    var declared = _getTypeMembers(element);

    // If a class declaration does not have a member declaration with a
    // particular name, but some super-interfaces do have a member with that
    // name, it's a compile-time error if there is no signature among the
    // super-interfaces that is a valid override of all the other
    // super-interface signatures with the same name. That "most specific"
    // signature becomes the signature of the class's interface.
    var interface = Map.of(declared);
    List<Conflict> conflicts = _findMostSpecificFromNamedCandidates(
      element,
      interface,
      namedCandidates,
    );

    Set<Name>? noSuchMethodForwarders;
    if (element is ClassElementImpl && element.isAbstract) {
      if (superTypeInterface != null) {
        noSuchMethodForwarders = superTypeInterface.noSuchMethodForwarders;
      }
    } else {
      var noSuchMethod = implemented[_noSuchMethodName];
      if (noSuchMethod != null && !_isDeclaredInObject(noSuchMethod)) {
        var superForwarders = superTypeInterface?.noSuchMethodForwarders;
        for (var entry in interface.entries) {
          var name = entry.key;
          if (!implemented.containsKey(name) ||
              superForwarders != null && superForwarders.contains(name)) {
            implemented[name] = entry.value;
            (noSuchMethodForwarders ??= {}).add(name);
          }
        }
      }
    }

    // TODO(scheglov): Instead of merging conflicts we could report them on
    // the corresponding mixins applied in the class.
    if (mixinsConflicts != null) {
      for (var mixinConflicts in mixinsConflicts) {
        if (mixinConflicts.isNotEmpty) {
          conflicts.addAll(mixinConflicts);
        }
      }
    }

    return Interface._(
      map: interface,
      declared: declared,
      implemented: implemented,
      noSuchMethodForwarders: noSuchMethodForwarders ?? const {},
      overridden: namedCandidates,
      redeclared: const {},
      superImplemented: superImplemented,
      conflicts: conflicts.toFixedList(),
      combinedSignatures: _combinedSignatures.remove(element) ?? {},
    );
  }

  /// See https://github.com/dart-lang/language
  ///   blob/main/accepted/future-releases/extension-types/feature-specification.md
  ///   #static-analysis-of-an-extension-type-member-invocation
  ///
  /// We handle "has an extension type member" and "has a non-extension type
  /// member" portions, considering redeclaration and conflicts.
  Interface _getInterfaceExtensionType(ExtensionTypeElementImpl element) {
    // Add instance members implemented by the element itself.
    var declared = <Name, InternalExecutableElement>{};
    _addImplemented(declared, element);

    // Prepare precluded names.
    var precludedNames = <Name>{};
    var precludedMethods = <Name>{};
    var precludedSetters = <Name>{};
    for (var entry in declared.entries) {
      var name = entry.key;
      precludedNames.add(name);
      switch (entry.value) {
        case InternalMethodElement():
          precludedSetters.add(name.forSetter);
        case InternalSetterElement():
          precludedMethods.add(name.forGetter);
      }
    }

    // These declared members take precedence over "inherited" ones.
    var implemented = Map.of(declared);

    // Prepare candidates for inheritance.
    var extensionCandidates = <Name, _ExtensionTypeCandidates>{};
    var notExtensionCandidates = <Name, _ExtensionTypeCandidates>{};
    for (var interface in element.interfaces) {
      var substitution = Substitution.fromInterfaceType(interface);
      for (var entry in getInterface(interface.element).map.entries) {
        var name = entry.key;
        var executable = entry.value.substitute(substitution);
        if (executable.isExtensionTypeMember) {
          (extensionCandidates[name] ??= _ExtensionTypeCandidates(
            name,
          )).add(executable);
        } else {
          (notExtensionCandidates[name] ??= _ExtensionTypeCandidates(
            name,
          )).add(executable);
        }
      }
    }

    var redeclared = <Name, List<InternalExecutableElement>>{};
    var conflicts = <Conflict>[];

    // Add extension type members.
    for (var entry in extensionCandidates.entries) {
      var name = entry.key;
      var candidates = entry.value;
      (redeclared[name] ??= []).addAll(candidates.all);

      var notPrecluded = candidates.notPrecluded(
        precludedNames: precludedNames,
        precludedMethods: precludedMethods,
        precludedSetters: precludedSetters,
      );

      // Stop if all precluded.
      if (notPrecluded.isEmpty) {
        continue;
      }

      // If not precluded, can have either non-extension, or extension.
      var nonExtensionSignatures = notExtensionCandidates[name];
      if (nonExtensionSignatures != null) {
        var notExtensionNotPrecluded = nonExtensionSignatures.notPrecluded(
          precludedNames: precludedNames,
          precludedMethods: precludedMethods,
          precludedSetters: precludedSetters,
        );
        if (notExtensionNotPrecluded.isNotEmpty) {
          conflicts.add(
            HasNonExtensionAndExtensionMemberConflict(
              name: name,
              nonExtension: notExtensionNotPrecluded,
              extension: notPrecluded,
            ),
          );
        }
        continue;
      }

      // The inherited member must be unique.
      InternalExecutableElement? uniqueElement;
      for (var candidate in notPrecluded) {
        if (uniqueElement == null) {
          uniqueElement = candidate;
        } else if (uniqueElement.baseElement != candidate.baseElement) {
          uniqueElement = null;
          break;
        }
      }

      if (uniqueElement == null) {
        conflicts.add(
          NotUniqueExtensionMemberConflict(
            name: name,
            candidates: notPrecluded,
          ),
        );
        continue;
      }

      implemented[name] = uniqueElement;
    }

    // Add non-extension type members.
    for (var entry in notExtensionCandidates.entries) {
      var name = entry.key;
      var candidates = entry.value;
      (redeclared[name] ??= []).addAll(candidates.all);

      var notPrecluded = candidates.notPrecluded(
        precludedNames: precludedNames,
        precludedMethods: precludedMethods,
        precludedSetters: precludedSetters,
      );

      // Stop if all precluded.
      if (notPrecluded.isEmpty) {
        continue;
      }

      // Skip, if also has extension candidates.
      // The conflict is already reported.
      if (extensionCandidates.containsKey(name)) {
        continue;
      }

      var combinedSignature = _combineSignatures(
        targetClass: element,
        candidates: notPrecluded,
        name: name,
      );

      if (combinedSignature == null) {
        conflicts.add(CandidatesConflict(name: name, candidates: notPrecluded));
        continue;
      }

      implemented[name] = combinedSignature;
    }

    // Check for conflicting static and instance members.
    for (var member in [
      ...element.methods,
      ...element.getters,
      ...element.setters,
    ]) {
      if (!member.isStatic) {
        continue;
      }

      var getterName = Name.forElement(member)?.forGetter;
      if (getterName == null) {
        continue;
      }

      if (redeclared[getterName]?.firstOrNull case var inherited?) {
        conflicts.add(
          ExtensionTypeConflictingStaticAndInstanceConflict(
            name: getterName,
            declared: member,
            inherited: inherited,
          ),
        );
        continue;
      }

      var setterName = getterName.forSetter;
      if (redeclared[setterName]?.firstOrNull case var inherited?) {
        conflicts.add(
          ExtensionTypeConflictingStaticAndInstanceConflict(
            name: setterName,
            declared: member,
            inherited: inherited,
          ),
        );
      }
    }

    // Inherited method and setter with the same name.
    for (var redeclaredEntry in redeclared.entries) {
      var methodName = redeclaredEntry.key;
      if (methodName.isSetter) {
        continue;
      }

      // We are looking for a conflict between an inherited method and an
      // inherited setter. If either is precluded by a declaration in the
      // extension type, there is no conflict.
      var setterName = methodName.forSetter;
      if (precludedNames.contains(methodName) ||
          precludedMethods.contains(methodName) ||
          precludedNames.contains(setterName) ||
          precludedSetters.contains(setterName)) {
        continue;
      }

      // Choose any method.
      var methodCandidates = redeclaredEntry.value
          .whereType<InternalMethodElement>();
      var method = methodCandidates.firstOrNull;
      if (method == null) {
        continue;
      }

      // Choose any corresponding setter.
      var setterCandidates = redeclared[setterName]
          ?.whereType<InternalSetterElement>();
      var setter = setterCandidates?.firstOrNull;
      if (setter == null) {
        continue;
      }

      conflicts.add(
        ExtensionTypeConflictingInheritedMethodAndSetterConflict(
          name: methodName,
          method: method,
          setter: setter,
        ),
      );
    }

    var uniqueRedeclared = <Name, List<InternalExecutableElement>>{};
    for (var entry in redeclared.entries) {
      var name = entry.key;
      var elements = entry.value;
      if (elements.length == 1) {
        uniqueRedeclared[name] = elements.toFixedList();
      } else {
        uniqueRedeclared[name] = elements.toSet().toFixedList();
      }
    }

    return Interface._(
      map: implemented,
      declared: declared,
      implemented: implemented,
      noSuchMethodForwarders: const {},
      overridden: const {},
      redeclared: uniqueRedeclared,
      superImplemented: const [],
      conflicts: conflicts.toFixedList(),
      combinedSignatures: _combinedSignatures.remove(element) ?? {},
    );
  }

  Interface _getInterfaceMixin(MixinElementImpl element) {
    var superCandidates = <Name, List<InternalExecutableElement>>{};
    for (var constraint in element.superclassConstraints) {
      var substitution = Substitution.fromInterfaceType(constraint);
      var interfaceObj = getInterface(constraint.element);
      _addCandidates(
        namedCandidates: superCandidates,
        substitution: substitution,
        interface: interfaceObj,
      );
    }

    // `mixin M on S1, S2 {}` can call using `super` any instance member
    // from its superclass constraints, whether it is abstract or concrete.
    var superInterface = <Name, InternalExecutableElement>{};
    var superConflicts = _findMostSpecificFromNamedCandidates(
      element,
      superInterface,
      superCandidates,
    );

    var interfaceCandidates = Map.of(superCandidates);
    for (var interface in element.interfaces) {
      _addCandidates(
        namedCandidates: interfaceCandidates,
        substitution: Substitution.fromInterfaceType(interface),
        interface: getInterface(interface.element),
      );
    }

    var declared = _getTypeMembers(element);

    var interface = Map.of(declared);
    var interfaceConflicts = _findMostSpecificFromNamedCandidates(
      element,
      interface,
      interfaceCandidates,
    );

    var implemented = <Name, InternalExecutableElement>{};
    _addImplemented(implemented, element);

    return Interface._(
      map: interface,
      declared: declared,
      implemented: implemented,
      noSuchMethodForwarders: {},
      overridden: interfaceCandidates,
      redeclared: const {},
      superImplemented: [superInterface],
      conflicts: <Conflict>[
        ...superConflicts,
        ...interfaceConflicts,
      ].toFixedList(),
      combinedSignatures: _combinedSignatures.remove(element) ?? {},
    );
  }

  /// Merges [validOverrides] into a single signature.
  ///
  /// The [validOverrides] are the most specific of [candidates]: their types
  /// are subtypes of the types of all [candidates]. The result overrides all
  /// [candidates], so a parameter of the result is covariant if the
  /// corresponding parameter of any of them is covariant.
  ///
  /// The types of [validOverrides] are mutual subtypes, so the specification
  /// intends their `NNBD_TOP_MERGE` to exist. If it doesn't (see
  /// https://github.com/dart-lang/sdk/issues/65233), the type of the first of
  /// [validOverrides] is used, as declared.
  ///
  /// SPEC-DISCREPANCY (spec defect): the null safety specification says that
  /// it's a compile-time error if the `NNBD_TOP_MERGE` doesn't exist. But that
  /// can only happen because `NORM` doesn't always map mutual subtypes to the
  /// same type, as the specification claims it does
  /// (https://github.com/dart-lang/language/issues/4775,
  /// https://github.com/dart-lang/language/issues/4866,
  /// https://github.com/dart-lang/language/issues/4867). If `NORM` were fixed,
  /// the merge would exist and the program would be accepted, so accepting it
  /// matches what the specification intends. The choice of the first
  /// signature is a stopgap: once `NORM` is fixed, the merged signature may
  /// differ.
  ///
  /// Returns one of [validOverrides] if it has this signature. Otherwise,
  /// returns a view of the first of them with this signature, in the
  /// interface of [targetClass].
  InternalExecutableElement _topMerge(
    TypeSystemImpl typeSystem,
    InterfaceElementImpl targetClass,
    List<InternalExecutableElement> candidates,
    List<InternalExecutableElement> validOverrides,
  ) {
    var firstElement = validOverrides[0];
    var resultType = _combinedSignatureType(
      typeSystem: typeSystem,
      validOverrides: validOverrides,
    );
    resultType = _addCovarianceFrom(resultType, candidates);

    for (var executable in validOverrides) {
      if (_isSameSignature(executable.type, resultType)) {
        return executable;
      }
    }

    return CombinedExecutableElementImpl.forCandidate(
      owner: targetClass,
      candidate: firstElement,
      signature: resultType,
    );
  }

  /// Returns [type], with formal parameters made covariant if the
  /// corresponding parameters of any of [candidates] are covariant.
  static FunctionTypeImpl _addCovarianceFrom(
    FunctionTypeImpl type,
    List<InternalExecutableElement> candidates,
  ) {
    var parameters = type.formalParameters;

    List<InternalFormalParameterElement>? newParameters;
    for (var i = 0; i < parameters.length; i++) {
      var parameter = parameters[i];
      if (parameter.isCovariant) {
        continue;
      }
      var isCovariant = candidates.any((candidate) {
        var corresponding = candidate.formalParameters
            .correspondingFormalParameter(parameter, i);
        return corresponding != null && corresponding.isCovariant;
      });
      if (isCovariant) {
        newParameters ??= parameters.toList(growable: false);
        newParameters[i] = parameter.copyWith(isCovariant: true);
      }
    }

    if (newParameters == null) {
      return type;
    }

    return FunctionTypeImpl(
      typeParameters: type.typeParameters,
      formalParameters: newParameters,
      returnType: type.returnType,
      nullabilitySuffix: type.nullabilitySuffix,
    );
  }

  /// Returns the type of the combined signature of [validOverrides], which
  /// has at least two elements, all of whose types are mutual subtypes.
  ///
  /// The result is the `NNBD_TOP_MERGE` of the normalized types of
  /// [validOverrides], unless it isn't defined (see [_topMerge]) or is equal
  /// to the type of the first of [validOverrides] as determined by
  /// [_isEqualIgnoringDefaults], in which case the first type is used, as
  /// declared.
  ///
  /// The analyzer computes the default type arguments of a generic function
  /// type from the bounds of its type parameters. So when the first type is
  /// used, the default type arguments are those of the first signature, and
  /// otherwise they are the `NNBD_TOP_MERGE` of the default type arguments of
  /// all of them (see `TopMergeHelper._typeParameters`). This means that the
  /// default type arguments can depend on the order of the superinterfaces.
  ///
  /// SPEC-DISCREPANCY (spec defect): no specification says what the default
  /// type arguments of a combined member signature are. The null safety
  /// specification says that the signature is the `NNBD_TOP_MERGE` of the
  /// inherited signatures, but `NNBD_TOP_MERGE` doesn't say whether merging
  /// an omitted bound with a written one gives an omitted bound (which
  /// determines whether the default type argument is `dynamic`). The rule
  /// above is the one proposed in
  /// https://github.com/dart-lang/language/issues/4876. It's what the CFE
  /// does, except in some rare cases.
  ///
  /// The analyzer differs from the CFE in these cases:
  /// - The CFE may ignore the default type arguments of some of the
  ///   signatures, because it skips a signature whose type is equal (ignoring
  ///   default type arguments) to that of another signature or to the result
  ///   of merging the previous ones. For details, see
  ///   https://github.com/dart-lang/language/issues/4876#issuecomment-8225332295.
  /// - [_isEqualIgnoringDefaults] only treats the omitted bounds of the type
  ///   parameters of the signatures themselves as `Object?`, not those of
  ///   generic function types nested inside them. For example, for a getter
  ///   whose type is `U Function<U>()` in one superinterface and
  ///   `U Function<U extends Object?>()` in another, the CFE uses the first
  ///   signature, and the analyzer uses the merged one. The same difference
  ///   exists when `ClassHierarchy` merges the type arguments of a generic
  ///   class that's implemented more than once.
  /// - Similarly, when a nested omitted bound is merged with `dynamic`, the
  ///   merged bound is `dynamic` (see `TopMergeHelper._typeParameters`), so
  ///   the merged type may be equal to the first type here when it isn't in
  ///   the CFE.
  /// - When the CFE generates a forwarding stub for a combined member
  ///   signature for some other reason (for example, to merge covariance, or
  ///   for a `noSuchMethod` forwarder), the stub has the merged signature's
  ///   default type arguments even if the merged type is equal to the first
  ///   type.
  static FunctionTypeImpl _combinedSignatureType({
    required TypeSystemImpl typeSystem,
    required List<InternalExecutableElement> validOverrides,
  }) {
    var firstType = validOverrides[0].type;
    if (validOverrides.every((e) => e.type == firstType)) {
      return firstType;
    }

    var merged = _topMergeSignatureTypes(
      typeSystem: typeSystem,
      validOverrides: validOverrides,
    );
    if (merged == null ||
        _isEqualIgnoringDefaults(typeSystem, merged, firstType)) {
      return firstType;
    }
    return merged;
  }

  static Map<Name, InternalExecutableElement> _getTypeMembers(
    InterfaceElementImpl element,
  ) {
    var declared = <Name, InternalExecutableElement>{};
    var libraryUri = element.library.uri;

    void addMember(InternalExecutableElement member) {
      if (!member.isStatic) {
        var lookupName = member.lookupName;
        if (lookupName != null) {
          var name = Name(libraryUri, lookupName);
          declared[name] = member;
        }
      }
    }

    element.methods.forEach(addMember);
    element.getters.forEach(addMember);
    element.setters.forEach(addMember);

    return declared;
  }

  /// Returns executables that are valid overrides of [candidates].
  static List<InternalExecutableElement> _getValidOverrides({
    required TypeSystemImpl typeSystem,
    required List<InternalExecutableElement> candidates,
  }) {
    var validOverrides = <InternalExecutableElement>[];
    outer:
    for (var i = 0; i < candidates.length; i++) {
      var validOverride = candidates[i];
      var validOverrideType = validOverride.type;
      for (var j = 0; j < candidates.length; j++) {
        var candidate = candidates[j];
        if (!typeSystem.isSubtypeOf(validOverrideType, candidate.type)) {
          continue outer;
        }
      }
      validOverrides.add(validOverride);
    }
    return validOverrides;
  }

  /// Whether [executable] is the result of combining signatures for
  /// [targetClass], for example of a mixin layer.
  static bool _isCombinedFor(
    InternalExecutableElement executable,
    InterfaceElementImpl targetClass,
  ) {
    return executable is CombinedExecutableElementImpl &&
        executable.owner == targetClass;
  }

  static bool _isDeclaredInObject(InternalExecutableElement element) {
    var enclosing = element.enclosingElement2;
    return enclosing is ClassElement && enclosing.isDartCoreObject;
  }

  /// Whether [a] and [b] are equal, treating an omitted bound of a type
  /// parameter of [a] or [b] as `Object?`.
  ///
  /// This is how the CFE compares function types when combining member
  /// signatures, since in the CFE the bound of a type parameter is `Object?`
  /// when it's omitted, and the default type argument is stored separately
  /// and isn't compared. In contrast, `==` treats an omitted bound as
  /// `dynamic`.
  ///
  /// Only the type parameters of [a] and [b] themselves are compared this
  /// way; the type parameters of generic function types nested inside them
  /// are compared with `==`.
  static bool _isEqualIgnoringDefaults(
    TypeSystemImpl typeSystem,
    FunctionTypeImpl a,
    FunctionTypeImpl b,
  ) {
    var aParameters = a.typeParameters;
    var bParameters = b.typeParameters;
    if (aParameters.length != bParameters.length) {
      return false;
    }
    if (aParameters.isEmpty) {
      return a == b;
    }

    var freshTypes = [
      for (var i = 0; i < aParameters.length; i++)
        TypeParameterTypeImpl(
          element: TypeParameterElementImpl.synthetic(name: 'T$i'),
          nullabilitySuffix: NullabilitySuffix.none,
        ),
    ];
    var aSubstitution = Substitution.fromPairs2(aParameters, freshTypes);
    var bSubstitution = Substitution.fromPairs2(bParameters, freshTypes);
    for (var i = 0; i < aParameters.length; i++) {
      var aBound = aParameters[i].bound;
      var bBound = bParameters[i].bound;
      var aEffectiveBound = aBound == null
          ? typeSystem.objectQuestion
          : aSubstitution.substituteType(aBound);
      var bEffectiveBound = bBound == null
          ? typeSystem.objectQuestion
          : bSubstitution.substituteType(bBound);
      if (aEffectiveBound != bEffectiveBound) {
        return false;
      }
    }
    return a.instantiate(freshTypes) == b.instantiate(freshTypes);
  }

  /// Whether [a] and [b] are equal function types with the same covariant
  /// parameters. Equality of function types ignores covariance.
  static bool _isSameSignature(FunctionTypeImpl a, FunctionTypeImpl b) {
    if (a != b) {
      return false;
    }
    // Equal function types have the same parameters, named ones are sorted.
    var aParameters = a.formalParameters;
    var bParameters = b.formalParameters;
    for (var i = 0; i < aParameters.length; i++) {
      if (aParameters[i].isCovariant != bParameters[i].isCovariant) {
        return false;
      }
    }
    return true;
  }

  /// Returns the `NNBD_TOP_MERGE` of the normalized types of
  /// [validOverrides], or `null` if it isn't defined.
  static FunctionTypeImpl? _topMergeSignatureTypes({
    required TypeSystemImpl typeSystem,
    required List<InternalExecutableElement> validOverrides,
  }) {
    FunctionTypeImpl? result;
    for (var validOverride in validOverrides) {
      var type = typeSystem.normalizeFunctionType(validOverride.type);
      if (result == null) {
        result = type;
      } else {
        var merged = typeSystem.topMerge(result, type);
        if (merged == null) return null;
        result = merged as FunctionTypeImpl;
      }
    }
    return result;
  }
}

/// The instance interface of an [InterfaceType].
class Interface {
  static final _empty = Interface._(
    map: const {},
    declared: const {},
    implemented: const {},
    noSuchMethodForwarders: <Name>{},
    overridden: const {},
    redeclared: const {},
    superImplemented: const [{}],
    conflicts: const [],
    combinedSignatures: const {},
  );

  /// The map of names to their signature in the interface.
  final Map<Name, InternalExecutableElement> map;

  /// The map of declared names to their signatures.
  final Map<Name, InternalExecutableElement> declared;

  /// The map of names to their concrete implementations.
  final Map<Name, InternalExecutableElement> implemented;

  /// The set of names that are `noSuchMethod` forwarders in [implemented].
  final Set<Name> noSuchMethodForwarders;

  /// The map of names to their signatures from the mixins, superclasses,
  /// or interfaces.
  final Map<Name, List<InternalExecutableElement>> overridden;

  /// The map of names to the signatures from superinterfaces that a member
  /// declaration in this extension type redeclares.
  final Map<Name, List<InternalExecutableElement>> redeclared;

  /// Each item of this list maps names to their concrete implementations.
  /// The first item of the list is the nominal superclass, next the nominal
  /// superclass plus the first mixin, etc. So, for the class like
  /// `class C extends S with M1, M2`, we get `[S, S&M1, S&M1&M2]`.
  final List<Map<Name, InternalExecutableElement>> superImplemented;

  /// The list of conflicts between superinterfaces - the nominal superclass,
  /// mixins, and interfaces.  Does not include conflicts with the declared
  /// members of the class.
  final List<Conflict> conflicts;

  /// Tracks signatures from superinterfaces that were combined.
  /// It is used to track dependencies in manifests.
  final Map<Name, List<InternalExecutableElement>> combinedSignatures;

  /// The map of names to the most specific signatures from the mixins,
  /// superclasses, or interfaces.
  Map<Name, InternalExecutableElement>? inheritedMap;

  new _({
    required this.map,
    required this.declared,
    required this.implemented,
    required this.noSuchMethodForwarders,
    required this.overridden,
    required this.redeclared,
    required this.superImplemented,
    required this.conflicts,
    required this.combinedSignatures,
  });

  /// Return `true` if the [name] is implemented in the supertype.
  bool isSuperImplemented(Name name) {
    return superImplemented.last.containsKey(name);
  }
}

/// The lookup through `super` found no member with the name.
final class MissingMemberSuperLookupRecovery extends SuperLookupRecovery {
  /// The member that explains the failure, or `null` if there is none.
  ///
  /// This is the member with the same name, but of the other kind, such as
  /// a getter when a setter was looked up. Otherwise, it is a private getter
  /// or setter of another library, which is spelled like the name.
  final InternalExecutableElement? foundInstead;

  const new(this.foundInstead);
}

/// A public name, or a private name qualified by a library URI.
@AnalyzerPublicApi(message: 'Exposed by InterfaceElement2 methods')
class Name {
  /// If the name is private, the URI of the defining library.
  /// Otherwise, it is `null`.
  final Uri? libraryUri;

  /// The name of this name object.
  /// If the name starts with `_`, then the name is private.
  /// Names of setters end with `=`.
  final String name;

  /// Precomputed
  final bool isPublic;

  /// The cached, pre-computed hash code.
  @override
  final int hashCode;

  factory(Uri? libraryUri, String name) {
    if (name.startsWith('_')) {
      var hashCode = Object.hash(libraryUri, name);
      return Name._internal(libraryUri, name, false, hashCode);
    } else {
      return Name._internal(null, name, true, name.hashCode);
    }
  }

  factory forLibrary(LibraryElement? library, String name) {
    return Name(library?.uri, name);
  }

  new _internal(this.libraryUri, this.name, this.isPublic, this.hashCode);

  Name get forGetter {
    if (isSetter) {
      var getterName = name.substring(0, name.length - 1);
      return Name(libraryUri, getterName);
    } else {
      return this;
    }
  }

  Name get forSetter {
    if (isSetter) {
      return this;
    } else {
      return Name(libraryUri, '$name=');
    }
  }

  bool get isSetter {
    return name.endsWith('=') &&
        !const {'[]=', '==', '<=', '>='}.contains(name);
  }

  @override
  bool operator ==(Object other) {
    return other is Name &&
        name == other.name &&
        libraryUri == other.libraryUri;
  }

  bool isAccessibleFor(Uri libraryUri) {
    return isPublic || this.libraryUri == libraryUri;
  }

  @override
  String toString() => libraryUri != null ? '$libraryUri::$name' : name;

  /// Returns the name that corresponds to [element].
  ///
  /// If the element is private, the name includes the library URI.
  ///
  /// If the name is a setter, the name ends with `=`.
  static Name? forElement(Element element) {
    var name = element.lookupName;
    if (name == null) {
      return null;
    }

    if (name.startsWith('_')) {
      var libraryUri = element.library!.uri;
      return Name(libraryUri, name);
    } else {
      return Name(null, name);
    }
  }
}

/// Failure because of not unique extension type member.
class NotUniqueExtensionMemberConflict extends Conflict {
  final List<InternalExecutableElement> candidates;

  new({required super.name, required this.candidates});
}

/// Why a lookup through `super` found no concrete member to invoke.
sealed class SuperLookupRecovery {
  const new();
}

class _ExtensionTypeCandidates {
  final Name name;
  final List<InternalMethodElement> methods = [];
  final List<InternalGetterElement> getters = [];
  final List<InternalSetterElement> setters = [];

  new(this.name);

  List<InternalExecutableElement> get all {
    return [...methods, ...getters, ...setters];
  }

  void add(InternalExecutableElement element) {
    switch (element) {
      case InternalMethodElement():
        methods.add(element);
      case InternalGetterElement():
        getters.add(element);
      case InternalSetterElement():
        setters.add(element);
    }
  }

  List<InternalExecutableElement> notPrecluded({
    required Set<Name> precludedNames,
    required Set<Name> precludedMethods,
    required Set<Name> precludedSetters,
  }) {
    if (precludedNames.contains(name)) {
      return const [];
    }
    return [
      if (!precludedMethods.contains(name)) ...methods,
      ...getters,
      if (!precludedSetters.contains(name)) ...setters,
    ];
  }
}
