// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart'
    show DiagnosticMessageImpl;
import 'package:meta/meta.dart';

class MockLibraryImportElement implements Element {
  final LibraryImportImpl import;

  new(LibraryImport import) : import = import as LibraryImportImpl;

  @override
  Element get baseElement => this;

  @Deprecated('Use enclosingElement2 instead')
  @override
  LibraryElement get enclosingElement => enclosingElement2;

  @override
  LibraryElement get enclosingElement2 => library;

  @override
  ElementKind get kind => ElementKind.IMPORT;

  @override
  LibraryElementImpl get library => libraryFragment.element;

  LibraryFragmentImpl get libraryFragment => import.libraryFragment;

  @override
  String? get name => import.prefix?.name;

  @override
  noSuchMethod(invocation) => super.noSuchMethod(invocation);
}

extension CompilationUnitElementImplExtension on LibraryFragmentImpl {
  /// Returns this library fragment, and all its enclosing fragments.
  List<LibraryFragmentImpl> get withEnclosing {
    var result = <LibraryFragmentImpl>[];
    var current = this;
    while (true) {
      result.add(current);
      if (current.enclosingFragment case var enclosing?) {
        current = enclosing;
      } else {
        break;
      }
    }
    return result;
  }
}

extension Element2Extension on Element {
  /// Whether the element is effectively [internal].
  bool get isInternal {
    if (metadata.hasInternal) {
      return true;
    }
    if (this case PropertyAccessorElement accessor) {
      var variable = accessor.variable;
      if (variable.metadata.hasInternal) {
        return true;
      }
    }
    return false;
  }

  /// Whether the element is effectively [protected].
  bool get isProtected {
    var self = this;
    if (self is PropertyAccessorElement &&
        self.enclosingElement2 is InterfaceElement) {
      if (self.metadata.hasProtected) {
        return true;
      }
      var variable = self.variable;
      if (variable.metadata.hasProtected) {
        return true;
      }
    }
    if (self is MethodElement &&
        self.enclosingElement2 is InterfaceElement &&
        self.metadata.hasProtected) {
      return true;
    }
    return false;
  }

  /// Whether the element is effectively [visibleForTesting].
  bool get isVisibleForTesting {
    if (metadata.hasVisibleForTesting) {
      return true;
    }
    if (this case PropertyAccessorElement accessor) {
      var variable = accessor.variable;
      if (variable.metadata.hasVisibleForTesting) {
        return true;
      }
    }
    return false;
  }
}

extension ElementIfAccessibleExtension<T extends Element> on T {
  /// This element, if it is accessible in the [library], otherwise `null`.
  T? ifAccessibleIn(LibraryElement library) {
    return isAccessibleIn(library) ? this : null;
  }
}

extension ExecutableElement2OrMemberExtension on InternalExecutableElement {
  ExecutableFragmentImpl get declarationImpl => baseElement.firstFragment;

  /// Returns a context message pointing at the first fragment of the
  /// non-synthetic element, e.g. the field of an induced getter.
  ///
  /// See [FragmentImplExtension.contextMessageAt] for when it is `null`.
  DiagnosticMessageImpl? contextMessageAt(String message) {
    var element = nonSynthetic.baseElement as ElementImpl;
    return element.firstFragment.contextMessageAt(message);
  }
}

/// Members that have the same name, and are declared by different extensions,
/// so that a reference to this name is ambiguous.
extension ExtensionMembersExtension on List<InternalExecutableElement> {
  /// Context messages pointing at each of these members.
  List<DiagnosticMessageImpl> get ambiguousExtensionContextMessages {
    return [
      for (var member in this)
        ?member.contextMessageAt(
          "The declaration in '${member.enclosingElement2!.displayString()}' "
          "is here.",
        ),
    ];
  }

  /// The descriptions of the extensions that declare these members, such as
  /// `extension E on int`.
  List<String> get extensionDescriptions {
    return [for (var member in this) member.enclosingElement2!.displayString()];
  }
}

extension FormalParameterElementExtension on FormalParameterElement {
  void appendToWithoutDelimiters(
    StringBuffer buffer, {
    @Deprecated('Only non-nullable by default mode is supported')
    bool withNullability = true,
  }) {
    buffer.write(
      type.getDisplayString(
        // ignore:deprecated_member_use_from_same_package
        withNullability: withNullability,
      ),
    );
    buffer.write(' ');
    buffer.write(displayName);
    if (defaultValueCode != null) {
      buffer.write(' = ');
      buffer.write(defaultValueCode);
    }
  }
}

extension FragmentImplExtension on FragmentImpl {
  /// Returns a context message pointing at the name of this fragment, or at the
  /// keyword of an unnamed `new ()` or `factory ()`.
  ///
  /// Returns `null` if the location is not known, e.g. for a fragment read
  /// from a summary without informative data.
  DiagnosticMessageImpl? contextMessageAt(String message) {
    var libraryFragment = this.libraryFragment;
    if (libraryFragment == null) {
      return null;
    }

    var (:offset, :length) = switch (this) {
      ConstructorFragmentImpl(:var nameOffset?, :var name) => (
        offset: nameOffset,
        length: name.length,
      ),
      ConstructorFragmentImpl(:var typeNameOffset?, :var typeName) => (
        offset: typeNameOffset,
        length: typeName?.length,
      ),
      ConstructorFragmentImpl(:var newKeywordOffset?) => (
        offset: newKeywordOffset,
        length: Keyword.NEW.lexeme.length,
      ),
      ConstructorFragmentImpl(:var factoryKeywordOffset?) => (
        offset: factoryKeywordOffset,
        length: Keyword.FACTORY.lexeme.length,
      ),
      // An implicit constructor, e.g. of a mixin application class, has no
      // declaration of its own, so point at the name of the enclosing class.
      ConstructorFragmentImpl(:var enclosingFragment) => (
        offset: enclosingFragment.nameOffset,
        length: enclosingFragment.name?.length,
      ),
      _ => (offset: nameOffset, length: name?.length),
    };
    if (offset == null || length == null) {
      return null;
    }

    return DiagnosticMessageImpl(
      filePath: libraryFragment.source.fullName,
      message: message,
      offset: offset,
      length: length,
      url: null,
    );
  }
}

extension LibraryFragmentExtension on LibraryFragment {
  /// The imports without a prefix of this fragment and of its enclosing
  /// fragments, innermost first.
  ///
  /// For the imports reachable through a prefix, use
  /// [PrefixElementExtension.scopeImports].
  Iterable<LibraryImport> get unprefixedImportsWithEnclosing => withEnclosing2
      .expand((fragment) => fragment.libraryImports)
      .where((import) => import.prefix == null);

  /// Returns a list containing this library fragment and all of its enclosing
  /// fragments.
  List<LibraryFragment> get withEnclosing2 {
    var result = <LibraryFragment>[];
    var current = this;
    while (true) {
      result.add(current);
      if (current.enclosingFragment case var enclosing?) {
        current = enclosing;
      } else {
        break;
      }
    }
    return result;
  }
}

extension LibraryImportExtension on LibraryImport {
  /// Whether this import has any combinators.
  bool get hasCombinator => combinators.isNotEmpty;

  /// The hide combinators declared on this import.
  Iterable<HideElementCombinator> get hideCombinators =>
      combinators.whereType<HideElementCombinator>();

  /// The show combinators declared on this import.
  Iterable<ShowElementCombinator> get showCombinators =>
      combinators.whereType<ShowElementCombinator>();
}

extension ListOfTypeParameterElement2Extension on List<TypeParameterElement> {
  List<TypeParameterType> instantiateNone() {
    return map((e) {
      return e.instantiate(nullabilitySuffix: NullabilitySuffix.none);
    }).toList();
  }
}

extension PrefixElementExtension on PrefixElement {
  /// The imports whose names are reachable through this prefix: its own, then
  /// those of the prefix it extends in an enclosing fragment, if any.
  List<LibraryImport> get scopeImports {
    return (this as PrefixElementImpl).scope.imports;
  }
}

extension PropertyInducingElementExtension on PropertyInducingElement {
  bool get definesSetter {
    if (isConst) {
      return false;
    }
    if (isFinal) {
      return isLate && !hasInitializer;
    } else {
      return true;
    }
  }
}

extension TypeParameterElement2Extension on TypeParameterElement {
  TypeParameterElementImpl freshCopy() {
    var fragment = TypeParameterFragmentImpl(name: name);
    var element = TypeParameterElementImpl(firstFragment: fragment);
    element.bound = bound as TypeImpl?;
    return element;
  }
}
