// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/resolver/static_namespace.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/listener.dart';
import 'package:analyzer/src/utilities/extensions/string.dart';

/// Several accessible extensions declare the name.
final class AmbiguousStaticExtensionResult({
  required final String name,
  required final List<ExtensionElementImpl> extensions,
}) extends StaticExtensionResult<Never> {
  diag.LocatableDiagnostic get diagnostic {
    return diag.ambiguousStaticExtensionMember
        .withArguments(
          name: name,
          extensions: extensions.map((extension) {
            if (extension.name case var name?) return "extension '$name'";
            var extendedType = extension.extendedType.getDisplayString();
            return "unnamed extension on '$extendedType'";
          }).commaSeparatedWithAnd,
        )
        .withContextMessages(convertTypeNames(<Object>[...extensions]));
  }
}

/// Exactly one accessible extension declares the name. The [element] is the
/// static member or the constructor.
final class FoundStaticExtensionResult<E extends InternalExecutableElement>(
  final E element,
) extends StaticExtensionResult<E>;

/// No accessible extension declares what is looked up, or the on-declaration
/// itself declares the name, so extensions are not considered.
final class const NotFoundStaticExtensionResult()
    extends StaticExtensionResult<Never>;

/// Looks up static members and constructors of a class, enum, mixin, or
/// extension type that are declared by extensions, as `foo` in `C.foo`, where
/// `C` is the on-declaration of an extension.
///
/// Names are base names, `foo` for both `C.foo` and `C.foo = 0`.
///
/// Nothing is found if there is no on-declaration, which is the case for some
/// type aliases, see [InterfaceStaticNamespace.onDeclaration].
class StaticExtensionResolver(final LibraryFragmentImpl _libraryFragment) {
  /// Looks up the constructor [name] for `new C.name()`, or another syntax that
  /// can denote only a constructor, where `C` is the [declaration]. The unnamed
  /// constructor has the name `new`.
  ///
  /// A static member with the same name in another extension makes the
  /// constructor ambiguous. If no extension declares the constructor, static
  /// members are not considered.
  StaticExtensionResult<ConstructorElementImpl> lookupConstructor(
    InterfaceElementImpl? declaration,
    String name,
  ) {
    var extensions = _extensionsOn(declaration, name);
    if (extensions.isEmpty) return const NotFoundStaticExtensionResult();

    if (!extensions.hasConstructor(name)) {
      return const NotFoundStaticExtensionResult();
    }

    switch (_lookupRead(name, extensions)) {
      case FoundStaticExtensionResult(:var element):
        // The only declaration, so it is the constructor.
        return FoundStaticExtensionResult(element as ConstructorElementImpl);
      case AmbiguousStaticExtensionResult result:
        return result;
      case NotFoundStaticExtensionResult result:
        return result;
    }
  }

  /// Looks up the getter, method, or constructor [name] for `C.name`, where `C`
  /// is the [declaration]. The unnamed constructor has the name `new`.
  StaticExtensionResult<InternalExecutableElement> lookupRead(
    InterfaceElementImpl? declaration,
    String name,
  ) {
    var extensions = _extensionsOn(declaration, name);
    if (extensions.isEmpty) return const NotFoundStaticExtensionResult();

    return _lookupRead(name, extensions);
  }

  /// Looks up the setter [name] for `C.name = 0`, where `C` is the
  /// [declaration].
  StaticExtensionResult<InternalExecutableElement> lookupWrite(
    InterfaceElementImpl? declaration,
    String name,
  ) {
    var extensions = _extensionsOn(declaration, name);
    if (extensions.isEmpty) return const NotFoundStaticExtensionResult();

    return _result(
      name,
      extensions,
      getElement: (extension) {
        return extension.getSetter(name).ifStatic;
      },
    );
  }

  /// The accessible extensions that can give a meaning to `C.name`, where `C`
  /// is the [declaration].
  List<ExtensionElementImpl> _extensionsOn(
    InterfaceElementImpl? declaration,
    String name,
  ) {
    if (declaration == null) return const [];

    var library = _libraryFragment.library;
    if (!library.featureSet.isEnabled(Feature.static_extensions)) {
      return const [];
    }

    // If `C` itself declares the name, extensions are not considered. A
    // private name of `C` from another library is not visible here, so it
    // doesn't hide.
    var lookupName = Name(library.uri, name);
    if (lookupName.isAccessibleFor(declaration.library.uri) &&
        declaration.hasStaticMemberOrConstructorNamed(name)) {
      return const [];
    }

    return [
      for (var extension in _libraryFragment.accessibleExtensions)
        if (extension is ExtensionElementImpl &&
            extension.onDeclaration == declaration &&
            lookupName.isAccessibleFor(extension.library.uri))
          extension,
    ];
  }

  /// Finds which of the [extensions] declare the getter, method, or
  /// constructor [name].
  ///
  /// The [extensions] are the result of [_extensionsOn]. They are passed in,
  /// because [lookupConstructor] first checks whether any of them declares the
  /// constructor.
  StaticExtensionResult<InternalExecutableElement> _lookupRead(
    String name,
    List<ExtensionElementImpl> extensions,
  ) {
    // A constructor conflicts with every static member that has the same name,
    // including a setter.
    var hasConstructor = extensions.hasConstructor(name);

    return _result(
      name,
      extensions,
      getElement: (extension) {
        return extension.getNamedConstructor(name) ??
            extension.getGetter(name).ifStatic ??
            extension.getMethod(name).ifStatic ??
            (hasConstructor ? extension.getSetter(name).ifStatic : null);
      },
    );
  }

  /// Returns the result for the elements that [getElement] finds in the
  /// [extensions].
  StaticExtensionResult<InternalExecutableElement> _result(
    String name,
    List<ExtensionElementImpl> extensions, {
    required InternalExecutableElement? Function(ExtensionElementImpl)
    getElement,
  }) {
    var declaringExtensions = <ExtensionElementImpl>[];
    InternalExecutableElement? element;
    for (var extension in extensions) {
      if (getElement(extension) case var extensionElement?) {
        declaringExtensions.add(extension);
        element = extensionElement;
        // The import is used even if the name is ambiguous.
        _libraryFragment.scope.notifyExtensionUsed(extension);
      }
    }

    if (element == null) return const NotFoundStaticExtensionResult();
    if (declaringExtensions.length == 1) {
      return FoundStaticExtensionResult(element);
    }
    return AmbiguousStaticExtensionResult(
      name: name,
      extensions: declaringExtensions,
    );
  }
}

/// The result of a lookup by [StaticExtensionResolver].
sealed class const StaticExtensionResult<E extends InternalExecutableElement>();

extension on InterfaceElementImpl {
  /// Whether this declaration itself gives a meaning to `C.name`, even if it
  /// is not the requested one, as for the setter when it declares only the
  /// getter.
  bool hasStaticMemberOrConstructorNamed(String name) {
    return getGetter(name).ifStatic != null ||
        getMethod(name).ifStatic != null ||
        getSetter(name).ifStatic != null ||
        getNamedConstructor(name) != null;
  }
}

extension on List<ExtensionElementImpl> {
  /// Whether at least one of these extensions declares the constructor [name].
  bool hasConstructor(String name) {
    return any((extension) => extension.getNamedConstructor(name) != null);
  }
}

extension on InternalExecutableElement? {
  /// This element, if it is static, or `null`.
  InternalExecutableElement? get ifStatic {
    var self = this;
    return self != null && self.isStatic ? self : null;
  }
}
