// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/error/listener.dart';
import 'package:analyzer/src/utilities/extensions/string.dart';

/// Several accessible extensions declare the name.
final class AmbiguousStaticExtensionResult({
  required final String name,
  required final List<ExtensionElementImpl> extensions,
}) extends StaticExtensionResult {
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

/// Exactly one accessible extension declares the name.
final class FoundStaticExtensionResult(final InternalExecutableElement element)
    extends StaticExtensionResult;

/// No accessible extension declares the name, or the on-declaration itself
/// does, so extensions are not considered.
final class const NotFoundStaticExtensionResult() extends StaticExtensionResult;

/// Looks up static members of a class, enum, mixin, or extension type that are
/// declared by extensions, as `foo` in `C.foo`, where `C` is the
/// on-declaration of an extension.
///
/// Names are base names, `foo` for both `C.foo` and `C.foo = 0`.
class StaticExtensionResolver(final LibraryFragmentImpl _libraryFragment) {
  /// Looks up the getter or method [name] for `C.name`, where `C` is the
  /// [declaration].
  StaticExtensionResult lookupRead(
    InterfaceElementImpl declaration,
    String name,
  ) {
    return _lookup(
      declaration,
      name,
      getMember: (extension) =>
          (extension.getGetter(name) ?? extension.getMethod(name)).ifStatic,
    );
  }

  /// Looks up the setter [name] for `C.name = 0`, where `C` is the
  /// [declaration].
  StaticExtensionResult lookupWrite(
    InterfaceElementImpl declaration,
    String name,
  ) {
    return _lookup(
      declaration,
      name,
      getMember: (extension) => extension.getSetter(name).ifStatic,
    );
  }

  StaticExtensionResult _lookup(
    InterfaceElementImpl declaration,
    String name, {
    required InternalExecutableElement? Function(ExtensionElementImpl)
    getMember,
  }) {
    var library = _libraryFragment.library;
    if (!library.featureSet.isEnabled(Feature.static_extensions)) {
      return const NotFoundStaticExtensionResult();
    }

    // If `C` itself declares the name, extensions are not considered. A
    // private name of `C` from another library is not visible here, so it
    // doesn't hide.
    var lookupName = Name(library.uri, name);
    if (lookupName.isAccessibleFor(declaration.library.uri) &&
        declaration.hasStaticMemberOrConstructorNamed(name)) {
      return const NotFoundStaticExtensionResult();
    }

    var extensions = <ExtensionElementImpl>[];
    InternalExecutableElement? element;
    for (var extension in _libraryFragment.accessibleExtensions) {
      extension as ExtensionElementImpl;
      if (extension.onDeclaration != declaration) continue;
      if (!lookupName.isAccessibleFor(extension.library.uri)) continue;
      if (getMember(extension) case var member?) {
        extensions.add(extension);
        element = member;
        // The import is used even if the name is ambiguous.
        _libraryFragment.scope.notifyExtensionUsed(extension);
      }
    }

    if (element == null) return const NotFoundStaticExtensionResult();
    if (extensions.length == 1) return FoundStaticExtensionResult(element);
    return AmbiguousStaticExtensionResult(name: name, extensions: extensions);
  }
}

/// The result of a lookup by [StaticExtensionResolver].
sealed class const StaticExtensionResult();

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

extension on InternalExecutableElement? {
  /// This element, if it is static, or `null`.
  InternalExecutableElement? get ifStatic {
    var self = this;
    return self != null && self.isStatic ? self : null;
  }
}
