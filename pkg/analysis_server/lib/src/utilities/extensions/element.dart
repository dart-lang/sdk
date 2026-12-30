// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/element/element.dart';

extension ClassElementExtensions on ClassElement {
  /// Return `true` if this element represents the class `LinkedHashSet` from
  /// `dart:collection`.
  bool get isDartCollectionLinkedHashSet =>
      name == 'LinkedHashSet' && library.isDartCollection;

  /// Return `true` if this element represents the class `Iterable` from
  /// `dart:core`.
  bool get isDartCoreIterable => name == 'Iterable' && library.isDartCore;

  /// Return `true` if this element represents the class `List` from
  /// `dart:core`.
  bool get isDartCoreList => name == 'List' && library.isDartCore;

  /// Return `true` if this element represents the class `Map` from
  /// `dart:core`.
  bool get isDartCoreMap => name == 'Map' && library.isDartCore;

  /// Return `true` if this element represents the class `Set` from
  /// `dart:core`.
  bool get isDartCoreSet => name == 'Set' && library.isDartCore;
}

extension ElementExtensions on Element {
  /// Canonicalizes an element so that field formal parameters map to their
  /// fields and property accessors map to their variables.
  // TODO(FMorschel): Move this when the occurrences are removed and only LSP is
  //  supported.
  Element? get canonical => switch (this) {
    FieldFormalParameterElement(:var field) when field?.name == name =>
      field?.baseElement,
    PropertyAccessorElement(:var variable, :var isOriginVariable)
        when isOriginVariable ||
            variable is FieldElement &&
                variable.isOriginDeclaringFormalParameter =>
      variable.baseElement,
    _ => baseElement,
  };

  /// The fragments that declare this element in source.
  ///
  /// If this is a field or a top-level variable, includes explicit
  /// declarations of its getter and setter. There can be some even when the
  /// variable is declared, because they can augment the accessors that are
  /// induced by the variable.
  ///
  /// If this element is not declared in source, returns the fragments of the
  /// element that causes it to exist, such as the class for its implicit
  /// default constructor.
  List<Fragment> get declarationFragments {
    if (this case PropertyInducingElement variable) {
      // Induced fragments don't have names in source.
      bool isExplicit(Fragment fragment) => fragment.nameOffset != null;

      return [
        // For example, a declaring formal parameter.
        if (!variable.isOriginDeclaration && !variable.isOriginGetterSetter)
          ...variable.nonSynthetic.fragments,
        ...variable.fragments.where(isExplicit),
        ...?variable.getter?.fragments.where(isExplicit),
        ...?variable.setter?.fragments.where(isExplicit),
      ];
    }
    return nonSynthetic.fragments;
  }

  /// Whether this element, the enclosing class (if there is one), or
  /// the enclosing library, has been annotated with the `@Deprecated()`
  /// annotation.
  bool get hasOrInheritsDeprecated {
    if (isDeprecatedWithKind('use')) {
      return true;
    }

    var ancestor = enclosingElement2;
    if (ancestor is InterfaceElement) {
      if (ancestor.isDeprecatedWithKind('use')) {
        return true;
      }
      ancestor = ancestor.enclosingElement2;
    }
    return ancestor is LibraryElement && ancestor.isDeprecatedWithKind('use');
  }

  /// Return this element and all its enclosing elements.
  Iterable<Element> get withAncestors sync* {
    var current = this;
    while (true) {
      yield current;
      var enclosing = current.enclosingElement2;
      if (enclosing == null) {
        break;
      }
      current = enclosing;
    }
  }
}

extension FragmentExtensions on Fragment {
  /// Return this fragment and all its enclosing fragment.
  Iterable<Fragment> get withAncestors sync* {
    var current = this;
    while (true) {
      yield current;
      var enclosing = current.enclosingFragment;
      if (enclosing == null) {
        break;
      }
      current = enclosing;
    }
  }
}

extension LibraryElementExtensions on LibraryElement {
  /// Return `true` if this element represents `dart:collection`.
  bool get isDartCollection => uri.toString() == 'dart:collection';
}

extension LibraryFragmentExtensions on LibraryFragment {
  /// Returns a list containing the receiver and any parts that are children of
  /// the receiver, either directly or indirectly.
  List<LibraryFragment> get withAllNestedFragments {
    var fragments = <LibraryFragment>[this];
    _addNestedFragments(fragments, this);
    return fragments;
  }

  /// Adds all children of the [containingFragment] to the list of [fragments].
  ///
  /// Used by [withAllNestedFragments].
  void _addNestedFragments(
    List<LibraryFragment> fragments,
    LibraryFragment containingFragment,
  ) {
    for (var part in containingFragment.partIncludes) {
      var nestedFragment = part.includedFragment;
      if (nestedFragment != null) {
        fragments.add(nestedFragment);
        _addNestedFragments(fragments, nestedFragment);
      }
    }
  }
}

extension MethodElementExtensions on MethodElement {
  /// Return `true` if this element represents the method `cast` from either
  /// `Iterable`, `List`, `Map`, or `Set`.
  bool get isCastMethod {
    if (name != 'cast') {
      return false;
    }
    var definingClass = enclosingElement2;
    if (definingClass is! ClassElement) {
      return false;
    }
    return definingClass.isDartCoreIterable ||
        definingClass.isDartCoreList ||
        definingClass.isDartCoreMap ||
        definingClass.isDartCoreSet;
  }
}
