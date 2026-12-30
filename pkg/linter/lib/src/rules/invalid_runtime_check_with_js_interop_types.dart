// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
// ignore: implementation_imports
import 'package:analyzer/src/dart/element/element.dart'
    show TypeParameterElementImpl;
// ignore: implementation_imports
import 'package:analyzer/src/dart/element/type.dart';
// ignore: implementation_imports
import 'package:analyzer/src/dart/element/type_system.dart'
    show TypeSystemImpl, ExtensionTypeErasure;
// ignore: implementation_imports
import 'package:analyzer/src/dart/element/type_visitor.dart';

import '../analyzer.dart';
import '../diagnostic.dart' as diag;

const String _dartAsyncUri = 'dart:async';
const String _dartCollectionUri = 'dart:collection';
const String _dartCoreUri = 'dart:core';
const String _dartJsAnnotationsUri = 'dart:_js_annotations';
const String _dartJsInteropUri = 'dart:js_interop';
const String _dartJsUri = 'dart:js';

const _desc =
    'Avoid runtime type tests with JS interop types where the result may not '
    'be platform-consistent.';

/// The maximum depth of nested type tests that are checked, see
/// [_Visitor.getInvalidJsInteropTypeTest].
const _maxNestingDepth = 10;

const Set<String> _sdkWebLibraries = {
  'dart:html',
  'dart:indexed_db',
  'dart:svg',
  'dart:web_audio',
  'dart:web_gl',
};

/// The `(libraryUri, className, memberName)` triples for SDK collection
/// constructors and static `castFrom` methods that perform runtime element or
/// entry casts.
///
/// `Set.unmodifiable` is intentionally omitted because it takes `Iterable<E>`
/// and is statically type-checked, unlike `List.unmodifiable(Iterable)` and
/// `Map.unmodifiable(Map)`.
const Set<(String, String, String)> _staticSdkCollectionCastMembers = {
  (_dartAsyncUri, 'Stream', 'castFrom'),
  (_dartCollectionUri, 'DoubleLinkedQueue', 'from'),
  (_dartCollectionUri, 'HashMap', 'from'),
  (_dartCollectionUri, 'HashSet', 'from'),
  (_dartCollectionUri, 'LinkedHashMap', 'from'),
  (_dartCollectionUri, 'LinkedHashSet', 'from'),
  (_dartCollectionUri, 'ListQueue', 'from'),
  (_dartCollectionUri, 'Queue', 'castFrom'),
  (_dartCollectionUri, 'Queue', 'from'),
  (_dartCollectionUri, 'SplayTreeMap', 'from'),
  (_dartCollectionUri, 'SplayTreeSet', 'from'),
  (_dartCoreUri, 'Iterable', 'castFrom'),
  (_dartCoreUri, 'List', 'castFrom'),
  (_dartCoreUri, 'List', 'from'),
  (_dartCoreUri, 'List', 'unmodifiable'),
  (_dartCoreUri, 'Map', 'castFrom'),
  (_dartCoreUri, 'Map', 'from'),
  (_dartCoreUri, 'Map', 'unmodifiable'),
  (_dartCoreUri, 'Set', 'castFrom'),
  (_dartCoreUri, 'Set', 'from'),
};

/// Whether [type] is a type declared in `dart:js` or a type parameter that is
/// bound to one.
bool _isDartJsType(DartType type) {
  if (type is TypeParameterType) return _isDartJsType(type.bound);
  return type is InterfaceType && type.element.isFromLibrary(_dartJsUri);
}

/// Given a [type], determine if it is a JS interop type that corresponds to
/// [kind].
bool _isJsInteropType(DartType type, _InteropTypeKind kind) {
  if (type is TypeParameterType) return _isJsInteropType(type.bound, kind);
  if (type is InterfaceType) {
    var element = type.element;
    var dartJsInteropTypeKind =
        kind == _InteropTypeKind.dartJsInteropType ||
        kind == _InteropTypeKind.any;
    var userJsInteropTypeKind =
        kind == _InteropTypeKind.userJsInteropType ||
        kind == _InteropTypeKind.any;
    if (element is ExtensionTypeElement) {
      if (dartJsInteropTypeKind && element.isFromLibrary(_dartJsInteropUri)) {
        return true;
      } else if (userJsInteropTypeKind) {
        var representationType = element.representation.type;
        return _isJsInteropType(
              representationType,
              _InteropTypeKind.dartJsInteropType,
            ) ||
            _isJsInteropType(
              representationType,
              _InteropTypeKind.userJsInteropType,
            );
      }
    } else if (userJsInteropTypeKind && _jsTypeForStaticInterop(type) != null) {
      return true;
    }
  }
  return false;
}

/// Whether [type] comes from a JS interop library that is unavailable in
/// dart2wasm.
///
/// Currently, the set of interop libraries that declare types or allow users to
/// declare types includes `package:js`, the SDK web libraries, and `dart:js`.
///
/// Since dart2wasm doesn't support these libraries, users can't come across
/// platform-inconsistent type tests, and therefore we should not lint for these
/// types.
///
/// Note that type tests between `dart:js` types and `dart:js_interop` types are
/// still linted separately in [_Visitor.getInvalidJsInteropTypeTest].
bool _isWasmIncompatibleJsInterop(DartType type) {
  if (type is TypeParameterType) {
    return _isWasmIncompatibleJsInterop(type.bound);
  }
  if (type is! InterfaceType) return false;
  var element = type.element;
  // Ignore if `package:js` class.
  for (var annotation in element.metadata.annotations) {
    var annotationElement = annotation.element;
    if (annotationElement is ConstructorElement &&
        annotationElement.isFromLibrary(_dartJsAnnotationsUri) &&
        annotationElement.enclosingElement2.name == 'JS') {
      return true;
    }
  }
  return _sdkWebLibraries.any((uri) => element.isFromLibrary(uri)) ||
      _isDartJsType(type);
}

/// If [type] is a type declared using `@staticInterop` through
/// `dart:js_interop`, returns the JS type equivalent for that class, which is
/// just `JSObject`.
///
/// `@staticInterop` types that were declared using `package:js` do not apply as
/// that package is incompatible with dart2wasm.
///
/// Returns null if `type` is not a `dart:js_interop` `@staticInterop` class.
DartType? _jsTypeForStaticInterop(InterfaceType type) {
  var element = type.element;
  if (element is! ClassElement) return null;
  var metadata = element.metadata;
  if (!metadata.hasJS) return null;

  var hasStaticInterop = false;
  LibraryElement? dartJsInterop;
  for (var annotation in metadata.annotations) {
    var annotationElement = annotation.element;
    if (annotationElement is ConstructorElement &&
        annotationElement.isFromLibrary(_dartJsInteropUri) &&
        annotationElement.enclosingElement2.name == 'JS') {
      dartJsInterop = annotationElement.library;
    } else if (annotationElement is GetterElement &&
        annotationElement.isFromLibrary(_dartJsInteropUri) &&
        annotationElement.name == 'staticInterop') {
      hasStaticInterop = true;
    }
  }
  return (hasStaticInterop && dartJsInterop != null)
      ? dartJsInterop.extensionTypes
            .singleWhere((extType) => extType.name == 'JSObject')
            // Nullability is ignored in this lint, so just return `thisType`.
            .thisType
      : null;
}

/// Erases extension types except for JS interop types so that
/// [_Visitor.getInvalidJsInteropTypeTest] can determine if the type test is
/// safe.
class EraseNonJSInteropTypes extends ExtensionTypeErasure {
  /// Determines whether we erase JS interop types to their `dart:js_interop`
  /// equivalent, or keep them as is.
  bool _keepUserInteropTypes = false;

  final _visitedTypes = <DartType>{};

  @override
  TypeImpl perform(TypeImpl type, {bool keepUserInteropTypes = false}) {
    _keepUserInteropTypes = keepUserInteropTypes;
    _visitedTypes.clear();
    return super.perform(type);
  }

  @override
  TypeImpl? visitInterfaceType(covariant InterfaceTypeImpl type) {
    if (_keepUserInteropTypes
        ? _isJsInteropType(type, _InteropTypeKind.any)
        : _isJsInteropType(type, _InteropTypeKind.dartJsInteropType)) {
      // Nullability and generics on interop types are ignored for this lint.
      // In order to just compare the interfaces themselves, we replace type
      // args with their bounds and treat the type as non-nullable.
      // TODO(srujzs): We shouldn't ignore generics when doing an `is` check.
      // https://github.com/dart-lang/sdk/issues/63248
      var typeArguments = <TypeImpl>[];
      for (var typeParam in type.element.typeParameters) {
        typeArguments.add(typeParam.bound ?? DynamicTypeImpl.instance);
      }
      return createInterfaceType(
        type: type,
        newAlias: type.alias,
        newTypeArguments: typeArguments,
        newNullability: NullabilitySuffix.none,
      );
    } else {
      // TODO(scheglov): remove this cast
      var jsType = _jsTypeForStaticInterop(type) as TypeImpl?;
      return jsType ?? super.visitInterfaceType(type);
    }
  }

  @override
  TypeImpl? visitTypeParameterType(TypeParameterType type) {
    // Visiting the bound may result in a cycle e.g. `class C<T extends C<T>>`.
    // TODO(scheglov): remove this cast
    if (!_visitedTypes.add(type)) return type as TypeParameterTypeImpl;
    // If the bound is a JS interop type, replace it with its `dart:js_interop`
    // equivalent.
    var newBound = type.bound.accept(this);
    return createPromotedTypeParameterType(
      type: type,
      // Remove any nullability for comparison.
      newNullability: NullabilitySuffix.none,
      newPromotedBound: newBound,
    );
  }
}

/// Determines whether a given [DartType] is or contains a type that is a JS
/// interop type.
class InteropTypeChecker extends RecursiveTypeVisitor {
  bool _hasInteropType = false;
  bool _includeSupertypes = false;
  final _visitedTypes = <DartType>{};

  new() : super(includeTypeAliasArguments: false);

  /// Whether [type] is or contains a JS interop type.
  ///
  /// Extension types are erased to their representation types, so an
  /// extension type contains a JS interop type if its representation type does,
  /// e.g. `extension type E(List<JSString> _) {}`.
  ///
  /// If [includeSupertypes] is true, the declared supertypes of any interface
  /// type in [type] are also checked, e.g. `class D extends R<JSString> {}` is
  /// considered to contain a JS interop type.
  bool hasInteropType(DartType type, {bool includeSupertypes = false}) {
    _hasInteropType = false;
    _includeSupertypes = includeSupertypes;
    _visitedTypes.clear();
    type.accept(this);
    return _hasInteropType;
  }

  @override
  bool visitInterfaceType(InterfaceType type) {
    _hasInteropType |= _isJsInteropType(type, _InteropTypeKind.any);
    var element = type.element;
    // Any JS interop type in a substituted (not declared) supertype or
    // representation type either comes from the declared type or from the type
    // arguments of `type`, which are visited below. Therefore, it's sufficient
    // to visit the declared types once per element and add to `_visitedTypes`,
    // which also avoids cycles e.g. `class C implements Comparable<C>`.
    if (!_hasInteropType && _visitedTypes.add(element.thisType)) {
      if (_includeSupertypes) {
        for (var supertype in element.allSupertypes) {
          supertype.accept(this);
        }
      }
      if (element is ExtensionTypeElement) {
        element.representation.type.accept(this);
      }
    }
    return super.visitInterfaceType(type);
  }

  @override
  bool visitTypeParameterType(TypeParameterType type) {
    // Visiting the bound may result in a cycle e.g. `class C<T extends C<T>>`.
    if (_visitedTypes.add(type)) return type.bound.accept(this);
    return super.visitTypeParameterType(type);
  }
}

class InvalidRuntimeCheckWithJSInteropTypes extends MultiAnalysisRule {
  new()
    : super(
        name: LintNames.invalid_runtime_check_with_js_interop_types,
        description: _desc,
      );

  @override
  List<DiagnosticCode> get diagnosticCodes => [
    diag.invalidRuntimeCheckWithJsInteropTypesCatchClauseJsInteropType,
    diag.invalidRuntimeCheckWithJsInteropTypesDartAsJs,
    diag.invalidRuntimeCheckWithJsInteropTypesDartIsJs,
    diag.invalidRuntimeCheckWithJsInteropTypesJsAndDartJs,
    diag.invalidRuntimeCheckWithJsInteropTypesJsAsDart,
    diag.invalidRuntimeCheckWithJsInteropTypesJsAsIncompatibleJs,
    diag.invalidRuntimeCheckWithJsInteropTypesJsIsDart,
    diag.invalidRuntimeCheckWithJsInteropTypesJsIsInconsistentJs,
    diag.invalidRuntimeCheckWithJsInteropTypesJsIsUnrelatedJs,
  ];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _Visitor(this, context.typeSystem as TypeSystemImpl);
    registry.addAsExpression(this, visitor);
    registry.addCastPattern(this, visitor);
    registry.addCatchClause(this, visitor);
    registry.addDeclaredVariablePattern(this, visitor);
    registry.addDotShorthandConstructorInvocation(this, visitor);
    registry.addDotShorthandInvocation(this, visitor);
    registry.addInstanceCreationExpression(this, visitor);
    registry.addIsExpression(this, visitor);
    registry.addListPattern(this, visitor);
    registry.addMapPattern(this, visitor);
    registry.addMethodInvocation(this, visitor);
    registry.addObjectPattern(this, visitor);
    registry.addRecordPattern(this, visitor);
    registry.addWildcardPattern(this, visitor);
  }
}

/// The kind of JS interop type to check for.
///
/// [dartJsInteropType] corresponds to either an extension type from
/// `dart:js_interop` or a type parameter that is bound to one.
/// [userJsInteropType] corresponds to either an extension type whose
/// representation type is a JS interop type, an `@staticInterop` type, or a
/// type parameter that is bound to either.
/// [any] corresponds to either a [dartJsInteropType] or [userJsInteropType].
enum _InteropTypeKind { dartJsInteropType, userJsInteropType, any }

/// A type test that compares JS interop types in a way that might not be
/// platform-consistent, or that has such a nested type test, and should be
/// reported with [code].
final class _InvalidInteropTypeTest extends _TypeTestResult {
  final DiagnosticCode code;

  const new(this.code);
}

/// A type test that has nothing to report, but that doesn't show that the
/// type test is valid with respect to JS interop either, e.g. because the
/// types are unrelated and don't involve JS interop types.
///
/// Such a type test is not reported, but it also doesn't make a group of type
/// tests valid, see [_Visitor._nestedTypePairs].
final class _NeutralTypeTest extends _TypeTestResult {
  const new();
}

/// The result of checking a type test, see
/// [_Visitor.getInvalidJsInteropTypeTest].
sealed class _TypeTestResult {
  const new();
}

/// A type test that compares JS interop types validly, or whose nested type
/// tests are all valid.
final class _ValidInteropTypeTest extends _TypeTestResult {
  const new();
}

class _Visitor(final MultiAnalysisRule rule, final TypeSystemImpl typeSystem)
    extends SimpleAstVisitor<void> {
  final EraseNonJSInteropTypes eraseNonJsInteropTypes =
      EraseNonJSInteropTypes();

  final InteropTypeChecker interopTypeChecker = InteropTypeChecker();

  /// The expansions of type parameters for the current type test, see
  /// [_expandTypeParameter].
  final Map<TypeParameterElement, TypeImpl?> _typeParameterExpansions = {};

  /// Determines if a type test from [leftType] to [rightType] is a valid test
  /// for JS interop, and if not, returns the [LintCode] associated with the
  /// specific invalid case.
  ///
  /// If [check] is true, this determines if it's a valid `is` check. Otherwise,
  /// determines if it's a valid `as` cast.
  ///
  /// If neither type contains a JS interop type, it's a valid test and this
  /// returns null.
  ///
  /// `dart:js_interop` types are represented by platform-dependent values and
  /// therefore, type tests that aren't statically guaranteed may be
  /// inconsistent. In order to determine if this test is valid, this function
  /// erases any interop types to its `dart:js_interop` equivalent and any other
  /// extension type to its erasure type. If there are nested types involved, it
  /// nests as needed, see [_nestedTypePairs].
  ///
  /// Let `l` be the positionally-equivalent type in [leftType] and `r` be the
  /// positionally-equivalent type in [rightType]. Let `le` be the
  /// `dart:js_interop` type or the extension type erasure of `l`, and `re` be
  /// the `dart:js_interop` type or the extension type erasure of `r`. If `l` or
  /// `r` are JS interop types, an `is` check is valid only if `l` <: `r`, `le`
  /// <: `re` and `r` is a `dart:js_interop` type, or `r` is `dynamic` or
  /// `Object`. An `as` cast is valid only if `le` <: `re`, `le` :> `re`, `l`
  /// is `dynamic`, or `r` is `dynamic`.
  ///
  /// These restrictions come from the difference in the representation of
  /// `dart:js_interop` types. When compiling to Wasm, JS values are not
  /// differentiated at runtime, and therefore there's only one runtime type.
  /// When compiling to JS, JS values are differentiated and each
  /// `dart:js_interop` has a separate runtime type. An additional restriction
  /// is placed on `is` checks so that type checks between unrelated types that
  /// would be trivially true e.g. `jsObject is Window` aren't interpreted as
  /// doing a runtime check that `jsObject` actually is a JS `Window`.
  ///
  /// Types that belong to JS interop libraries that are not available when
  /// compiling to Wasm are ignored. Nullability is also ignored for the purpose
  /// of this test.
  ///
  /// `FutureOr<T>` is treated as a union of `T` and `Future<T>`, whose
  /// alternatives are compared as nested types, see [_nestedTypePairs].
  ///
  /// The exception to the above is when `le` or `re` is a `dart:js_interop`
  /// type and the other is a `dart:js` type. Such a test is always invalid, as
  /// `dart:js` types are Dart wrapper classes that are unrelated to JS interop
  /// types, and users often mistakenly conflate the two. While we could treat
  /// `dart:js` types are non-JS interop types to make that work, a more helpful
  /// lint is better.
  DiagnosticCode? getInvalidJsInteropTypeTest(
    DartType leftType,
    DartType rightType, {
    required bool check,
  }) {
    /// Checks the type test from [left] to [right], without nested types.
    ///
    /// Returns the result of the type test if it compares a JS interop type,
    /// or neutral if it doesn't, in which case its result is determined by its
    /// nested type tests. Also returns [left] and [right] with non-JS interop
    /// extension types erased but user JS interop types kept, to look for
    /// nested type pairs in them.
    (_TypeTestResult, TypeImpl, TypeImpl) checkTypes(
      TypeImpl left,
      TypeImpl right,
    ) {
      var erasedLeft = typeSystem.promoteToNonNull(
        eraseNonJsInteropTypes.perform(left),
      );
      var erasedRight = typeSystem.promoteToNonNull(
        eraseNonJsInteropTypes.perform(right),
      );
      var erasedLeftWithUserTypes = typeSystem.promoteToNonNull(
        eraseNonJsInteropTypes.perform(left, keepUserInteropTypes: true),
      );
      var erasedRightWithUserTypes = typeSystem.promoteToNonNull(
        eraseNonJsInteropTypes.perform(right, keepUserInteropTypes: true),
      );
      // A `FutureOr` is not a single type, so it can't be compared as a whole.
      // Its alternatives are instead compared as nested type pairs. The same
      // applies to type parameters that are bounded by a `FutureOr`.
      if (_resolveTypeParameter(erasedLeft).isDartAsyncFutureOr ||
          _resolveTypeParameter(erasedRight).isDartAsyncFutureOr) {
        return (
          const _NeutralTypeTest(),
          erasedLeftWithUserTypes,
          erasedRightWithUserTypes,
        );
      }
      var leftIsInteropType = _isJsInteropType(
        erasedLeft,
        _InteropTypeKind.dartJsInteropType,
      );
      var rightIsInteropType = _isJsInteropType(
        erasedRight,
        _InteropTypeKind.dartJsInteropType,
      );

      DiagnosticCode? lintCode;
      if (leftIsInteropType && _isDartJsType(erasedRight) ||
          rightIsInteropType && _isDartJsType(erasedLeft)) {
        lintCode = diag.invalidRuntimeCheckWithJsInteropTypesJsAndDartJs;
      } else if (leftIsInteropType || rightIsInteropType) {
        if (!_isWasmIncompatibleJsInterop(erasedLeft) &&
            !_isWasmIncompatibleJsInterop(erasedRight)) {
          var erasedLeftIsSubtype = typeSystem.isSubtypeOf(
            erasedLeft,
            erasedRight,
          );
          var erasedRightIsSubtype = typeSystem.isSubtypeOf(
            erasedRight,
            erasedLeft,
          );
          var erasedLeftIsDynamic = erasedLeft is DynamicType;
          var erasedRightIsDynamic = erasedRight is DynamicType;
          if (check) {
            if (!erasedLeftIsSubtype && !erasedRightIsDynamic) {
              if (leftIsInteropType && rightIsInteropType) {
                lintCode = diag
                    .invalidRuntimeCheckWithJsInteropTypesJsIsInconsistentJs;
              } else if (leftIsInteropType) {
                lintCode = diag.invalidRuntimeCheckWithJsInteropTypesJsIsDart;
              } else {
                lintCode = diag.invalidRuntimeCheckWithJsInteropTypesDartIsJs;
              }
            } else if (erasedLeftIsSubtype &&
                leftIsInteropType &&
                rightIsInteropType) {
              // Only report if the right type is a user JS interop type.
              // Checks like `window is JSAny` are not confusing and not worth
              // linting.
              if (_isJsInteropType(right, _InteropTypeKind.userJsInteropType) &&
                  !typeSystem.isSubtypeOf(
                    erasedLeftWithUserTypes,
                    erasedRightWithUserTypes,
                  )) {
                lintCode =
                    diag.invalidRuntimeCheckWithJsInteropTypesJsIsUnrelatedJs;
              }
            }
          } else {
            if (!erasedLeftIsSubtype &&
                !erasedRightIsSubtype &&
                !erasedLeftIsDynamic &&
                !erasedRightIsDynamic) {
              if (leftIsInteropType && rightIsInteropType) {
                lintCode = diag
                    .invalidRuntimeCheckWithJsInteropTypesJsAsIncompatibleJs;
              } else if (leftIsInteropType) {
                lintCode = diag.invalidRuntimeCheckWithJsInteropTypesJsAsDart;
              } else {
                lintCode = diag.invalidRuntimeCheckWithJsInteropTypesDartAsJs;
              }
            }
          }
        }
      } else {
        // Neither type is a JS interop type, so whether the type test is valid
        // depends on the nested types.
        return (
          const _NeutralTypeTest(),
          erasedLeftWithUserTypes,
          erasedRightWithUserTypes,
        );
      }
      // Keep user interop types when recursing.
      return (
        lintCode == null
            ? const _ValidInteropTypeTest()
            : _InvalidInteropTypeTest(lintCode),
        erasedLeftWithUserTypes,
        erasedRightWithUserTypes,
      );
    }

    /// Checks the type test from [left] to [right], including its nested type
    /// tests, where [depth] is the number of enclosing type tests.
    ///
    /// The nested type tests are grouped, see [_nestedTypePairs]: a group is
    /// valid if any of its type tests are valid, invalid if none are valid but
    /// at least one is invalid, and "neutral" otherwise.
    ///
    /// The type test is invalid if it compares JS interop types invalidly or
    /// any group is invalid. Otherwise, it's valid if it compares JS interop
    /// types validly, or if it doesn't compare JS interop types but has groups
    /// that are all valid. In all other cases, including when it doesn't
    /// compare JS interop types and has no nested type tests, it's neutral.
    ///
    /// Type tests nested deeper than [_maxNestingDepth] are neutral. Supertypes
    /// can make nested type pairs repeat, e.g. `class E extends R<R<E>> {}`, or
    /// grow indefinitely, e.g. `class E<T> extends R<R<E<R<T>>>> {}`, and such
    /// type pairs have nothing new to report.
    _TypeTestResult checkTypesNested(
      TypeImpl left,
      TypeImpl right, {
      int depth = 0,
    }) {
      if (depth > _maxNestingDepth) return const _NeutralTypeTest();
      var (result, erasedLeft, erasedRight) = checkTypes(left, right);
      if (result is _InvalidInteropTypeTest) return result;
      var groups = _nestedTypePairs(erasedLeft, erasedRight);
      var allGroupsValid = true;
      for (var group in groups) {
        _TypeTestResult groupResult = const _NeutralTypeTest();
        for (var (nestedLeft, nestedRight) in group) {
          var nestedResult = checkTypesNested(
            nestedLeft,
            nestedRight,
            depth: depth + 1,
          );
          if (nestedResult is _ValidInteropTypeTest) {
            groupResult = nestedResult;
            break;
          }
          if (nestedResult is _InvalidInteropTypeTest &&
              groupResult is! _InvalidInteropTypeTest) {
            groupResult = nestedResult;
          }
        }
        if (groupResult is _InvalidInteropTypeTest) return groupResult;
        if (groupResult is _NeutralTypeTest) allGroupsValid = false;
      }
      // Since there were no invalid nested type tests, if the original result
      // was valid, the whole check is valid.
      if (result is _ValidInteropTypeTest) return result;
      // The original result was neutral, so the nested groups decide.
      return groups.isNotEmpty && allGroupsValid
          ? const _ValidInteropTypeTest()
          : const _NeutralTypeTest();
    }

    // If there are no relevant interop types, exit early. Supertypes are
    // included, as `_nestedTypePairs` may align a type with one of its
    // supertypes that contains an interop type.
    if (!interopTypeChecker.hasInteropType(leftType, includeSupertypes: true) &&
        !interopTypeChecker.hasInteropType(
          rightType,
          includeSupertypes: true,
        )) {
      return null;
    }
    _typeParameterExpansions.clear();
    return switch (checkTypesNested(
      leftType as TypeImpl,
      rightType as TypeImpl,
    )) {
      _InvalidInteropTypeTest(:var code) => code,
      _ => null,
    };
  }

  @override
  void visitAsExpression(AsExpression node) {
    var leftType = node.expression.staticType;
    var rightType = node.type.type;
    if (leftType == null || rightType == null) return;
    var code = getInvalidJsInteropTypeTest(leftType, rightType, check: false);
    if (code != null) {
      rule.reportAtNode(
        node,
        arguments: [leftType, rightType],
        diagnosticCode: code,
      );
    }
  }

  @override
  void visitCastPattern(CastPattern node) {
    _checkPattern(node, node.type.type, check: false);
  }

  @override
  void visitCatchClause(CatchClause node) {
    var catchType = node.exceptionType?.type;
    if (catchType == null) return;
    if (interopTypeChecker.hasInteropType(catchType)) {
      rule.reportAtNode(
        node.exceptionType,
        arguments: [catchType],
        diagnosticCode:
            diag.invalidRuntimeCheckWithJsInteropTypesCatchClauseJsInteropType,
      );
    }
  }

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    _checkPattern(node, node.type?.type);
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    _checkConstructorInvocation(node, node.element, node.argumentList);
  }

  @override
  void visitDotShorthandInvocation(DotShorthandInvocation node) {
    _checkMethodInvocation(node, node.memberName.element);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _checkConstructorInvocation(
      node,
      node.constructorName.element,
      node.argumentList,
    );
  }

  @override
  void visitIsExpression(IsExpression node) {
    var leftType = node.expression.staticType;
    var rightType = node.type.type;
    if (leftType == null || rightType == null) return;
    var code = getInvalidJsInteropTypeTest(leftType, rightType, check: true);
    if (code != null) {
      rule.reportAtNode(
        node,
        arguments: [leftType, rightType],
        diagnosticCode: code,
      );
    }
  }

  @override
  void visitListPattern(ListPattern node) {
    _checkPattern(node, node.requiredType);
  }

  @override
  void visitMapPattern(MapPattern node) {
    _checkPattern(node, node.requiredType);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _checkMethodInvocation(node, node.methodName.element);
  }

  @override
  void visitObjectPattern(ObjectPattern node) {
    _checkPattern(node, node.type.type);
  }

  @override
  void visitRecordPattern(RecordPattern node) {
    // A record pattern tests that the value is a record of its shape, but
    // [RecordPattern] doesn't provide that type, so `Record` is used instead.
    _checkPattern(node, typeSystem.typeProvider.recordType);
  }

  @override
  void visitWildcardPattern(WildcardPattern node) {
    _checkPattern(node, node.type?.type);
  }

  void _checkCollectionTypeTest(
    AstNode node,
    DartType? sourceType,
    DartType? targetType, {
    required InterfaceElement collectionElement,
    required bool check,
  }) {
    if (sourceType == null || targetType == null) return;
    var sourceAsCollection = sourceType.asInstanceOf(collectionElement);
    var targetAsCollection = targetType.asInstanceOf(collectionElement);
    if (sourceAsCollection == null || targetAsCollection == null) return;
    var sourceTypeArgs = sourceAsCollection.typeArguments;
    var targetTypeArgs = targetAsCollection.typeArguments;
    assert(sourceTypeArgs.length == targetTypeArgs.length);
    for (var i = 0; i < sourceTypeArgs.length; i++) {
      var leftType = sourceTypeArgs[i];
      var rightType = targetTypeArgs[i];
      var code = getInvalidJsInteropTypeTest(leftType, rightType, check: check);
      if (code != null) {
        rule.reportAtNode(
          node,
          arguments: [leftType, rightType],
          diagnosticCode: code,
        );
      }
    }
  }

  void _checkConstructorInvocation(
    Expression node,
    ConstructorElement? element,
    ArgumentList argumentList,
  ) {
    if (element == null) return;
    var collectionElement = _collectionElementFor(
      element.enclosingElement2,
      element.name,
      isStaticSdkMember: true,
    );
    if (collectionElement == null) return;
    var sourceType = argumentList.arguments
        .where((a) => a is! NamedArgument)
        .firstOrNull
        ?.argumentExpression
        .staticType;
    _checkCollectionTypeTest(
      node,
      sourceType,
      node.staticType,
      collectionElement: collectionElement,
      check: false,
    );
  }

  void _checkMethodInvocation(InvocationExpression node, Element? element) {
    if (element is! MethodElement) return;
    if (!element.isStatic &&
        (node is! MethodInvocation || node.argumentList.arguments.isNotEmpty)) {
      return;
    }
    var name = element.name;
    var collectionElement = _collectionElementFor(
      element.enclosingElement2,
      name,
      isStaticSdkMember: element.isStatic,
    );
    if (collectionElement == null) return;
    if (element.isStatic) {
      var sourceType = node.argumentList.arguments
          .where((a) => a is! NamedArgument)
          .firstOrNull
          ?.argumentExpression
          .staticType;
      if (sourceType is DynamicType) {
        if (node.staticInvokeType case FunctionType(:var formalParameters)) {
          sourceType = formalParameters
              .where((p) => p.isPositional)
              .firstOrNull
              ?.type;
        }
      }
      _checkCollectionTypeTest(
        node,
        sourceType,
        node.staticType,
        collectionElement: collectionElement,
        check: false,
      );
    } else if (node is MethodInvocation) {
      _checkCollectionTypeTest(
        node,
        _getTargetType(node),
        node.staticType,
        collectionElement: collectionElement,
        check: name == 'whereType',
      );
    }
  }

  /// Reports if the type test that [node] does against [rightType] is invalid.
  ///
  /// If [check] is null, the type test is a check if [node] is in a matching
  /// context (not in an irrefutable context).
  void _checkPattern(DartPattern node, DartType? rightType, {bool? check}) {
    var leftType = node.matchedValueType;
    if (leftType == null || rightType == null) return;
    var code = getInvalidJsInteropTypeTest(
      leftType,
      rightType,
      check: check ?? _isInMatchingContext(node),
    );
    if (code != null) {
      rule.reportAtNode(
        node,
        arguments: [leftType, rightType],
        diagnosticCode: code,
      );
    }
  }

  /// Returns the base collection interface (`Iterable`, `Map`, or `Stream`)
  /// whose type arguments are tested by [memberName] on [enclosingElement], or
  /// `null` if the member is not a tracked collection cast or `whereType` call.
  ///
  /// When [isStaticSdkMember] is `true` (for constructors and static methods,
  /// which are not inherited through subtypes), `(libraryUri, className,
  /// memberName)` must match [_staticSdkCollectionCastMembers]. When `false`
  /// (for instance methods), [enclosingElement] must be a subtype of
  /// `Iterable` (for `cast` or `whereType`), `Map` (for `cast`), or `Stream`
  /// (for `cast`).
  InterfaceElement? _collectionElementFor(
    Element? enclosingElement,
    String? memberName, {
    required bool isStaticSdkMember,
  }) {
    if (enclosingElement is! InterfaceElement || memberName == null) {
      return null;
    }
    if (isStaticSdkMember) {
      if (memberName != 'from' &&
          memberName != 'castFrom' &&
          memberName != 'unmodifiable') {
        return null;
      }
      var libraryUri = enclosingElement.library.uri.toString();
      var className = enclosingElement.name;
      if (!_staticSdkCollectionCastMembers.contains((
        libraryUri,
        className,
        memberName,
      ))) {
        return null;
      }
    } else if (memberName != 'cast' && memberName != 'whereType') {
      return null;
    }
    var typeProvider = typeSystem.typeProvider;
    var thisType = enclosingElement.thisType;
    if (thisType.asInstanceOf(typeProvider.iterableElement) != null) {
      return typeProvider.iterableElement;
    }
    if (memberName == 'whereType') return null;
    if (thisType.asInstanceOf(typeProvider.mapElement) != null) {
      return typeProvider.mapElement;
    }
    if (thisType.asInstanceOf(typeProvider.streamElement) != null) {
      return typeProvider.streamElement;
    }
    return null;
  }

  /// Returns the expansion of [type], which is its bound with each of the
  /// bound's type arguments or fields replaced with a fresh type parameter that
  /// is bounded by it.
  ///
  /// Returns null if the bound has no nested types, or if it's a JS interop
  /// type, whose generics are ignored.
  ///
  /// A type parameter may be instantiated with any subtype of its bound, so
  /// each type nested in it may be any subtype of the corresponding type in
  /// the bound, which is what the fresh type parameters represent. For
  /// example, `T extends List<JSObject>` expands to `List<T0>` where
  /// `T0 extends JSObject`, so `List<JSObject> is T` compares `JSObject` and
  /// `T0`, and is reported just like `JSObject is U` where `U extends JSObject`
  /// is.
  ///
  /// Expansions are cached, and a type parameter that is bounded by another
  /// type parameter is expanded using the other type parameter's expansion, so
  /// that relationships between type parameters are kept, e.g. `V` where
  /// `V extends U` expands to `List<V0>` where `V0 extends U0`.
  TypeImpl? _expandTypeParameter(TypeParameterTypeImpl type) {
    var typeParameter = type.element;
    if (_typeParameterExpansions.containsKey(typeParameter)) {
      return _typeParameterExpansions[typeParameter];
    }
    var bound = type.bound;
    var structure = bound is TypeParameterTypeImpl
        ? _expandTypeParameter(bound)
        : bound;
    TypeParameterTypeImpl fresh(TypeImpl bound) => TypeParameterTypeImpl(
      element: TypeParameterElementImpl.synthetic(
        name: typeParameter.displayName,
      )..bound = bound,
      nullabilitySuffix: NullabilitySuffix.none,
    );
    var expansion = switch (structure) {
      null => null,
      _ when _isJsInteropType(structure, _InteropTypeKind.any) => null,
      InterfaceTypeImpl(:var element, :var typeArguments)
          when typeArguments.isNotEmpty =>
        element.instantiate(
          typeArguments: [for (var argument in typeArguments) fresh(argument)],
          nullabilitySuffix: structure.nullabilitySuffix,
        ),
      RecordTypeImpl(:var positionalFields, :var namedFields) => RecordTypeImpl(
        positionalFields: [
          for (var field in positionalFields)
            RecordTypePositionalFieldImpl(type: fresh(field.type)),
        ],
        namedFields: [
          for (var field in namedFields)
            RecordTypeNamedFieldImpl(name: field.name, type: fresh(field.type)),
        ],
        nullabilitySuffix: structure.nullabilitySuffix,
      ),
      _ => null,
    };
    _typeParameterExpansions[typeParameter] = expansion;
    return expansion;
  }

  DartType? _getTargetType(MethodInvocation node) {
    if (node.realTarget case var target?) {
      return target.staticType;
    }
    for (
      AstNode? child = node, parent = node.parent;
      parent != null;
      child = parent, parent = parent.parent
    ) {
      switch (parent) {
        case IfStatement(
              expression: IsExpression(
                expression: ThisExpression(),
                notOperator: null,
                type: NamedType(:var type?),
              ),
              :var thenStatement,
            )
            when identical(child, thenStatement):
          return type;
        case ClassDeclaration(
          declaredFragment: InterfaceFragment(:var element),
        ):
        case EnumDeclaration(declaredFragment: InterfaceFragment(:var element)):
        case ExtensionTypeDeclaration(
          declaredFragment: InterfaceFragment(:var element),
        ):
        case MixinDeclaration(
          declaredFragment: InterfaceFragment(:var element),
        ):
          return element.thisType;
        case ExtensionDeclaration(:var onClause?):
          return onClause.extendedType.type;
      }
    }
    return null;
  }

  /// Returns the groups of type pairs nested in [left] and [right] that a
  /// runtime type test from [left] to [right] compares with each other.
  ///
  /// Every group must be valid for the type test to be valid, and a group is
  /// valid if any of its type pairs is valid, see
  /// [getInvalidJsInteropTypeTest].
  ///
  /// `FutureOr<T>` is either `T` or `Future<T>`. If [left] is a `FutureOr`, the
  /// value may be either, so each alternative is its own group. If [right] is
  /// a `FutureOr`, the type test succeeds if the value is either, so both
  /// alternatives are in one group.
  ///
  /// Type parameters have no nested types, so they're compared using their
  /// expansions instead, see [_expandTypeParameter].
  ///
  /// The type arguments of interface types are compared after aligning them to
  /// the same element, so `List<A>` and `Iterable<B>` compare `A` and `B`. Each
  /// pair of type arguments is its own group, as are the fields of records.
  /// Generics of JS interop types are ignored, so they have no nested type
  /// pairs.
  ///
  /// Type arguments and fields of [right] that [left] doesn't determine, e.g.
  /// because [left] is `Object`, may be anything in the value, so they're
  /// compared with their type parameter's bound, or `Object?` for fields. For
  /// example, `object is List<JSAny>` compares the bound of `E` and `JSAny`,
  /// and is reported like `object is JSAny` is.
  List<List<(TypeImpl, TypeImpl)>> _nestedTypePairs(
    TypeImpl left,
    TypeImpl right,
  ) {
    if (left case InterfaceTypeImpl(
      isDartAsyncFutureOr: true,
      typeArguments: [var base],
    )) {
      var future = typeSystem.typeProvider.futureType(base);
      return [
        [(base, right)],
        [(future, right)],
      ];
    }
    if (right case InterfaceTypeImpl(
      isDartAsyncFutureOr: true,
      typeArguments: [var base],
    )) {
      var future = typeSystem.typeProvider.futureType(base);
      return [
        [(left, base), (left, future)],
      ];
    }

    var leftExpansion = left is TypeParameterTypeImpl
        ? _expandTypeParameter(left)
        : null;
    var rightExpansion = right is TypeParameterTypeImpl
        ? _expandTypeParameter(right)
        : null;
    if (leftExpansion != null || rightExpansion != null) {
      return [
        [(leftExpansion ?? left, rightExpansion ?? right)],
      ];
    }

    // In practice, this doesn't make a difference unless we treat generics
    // differently for interop types. This is just here as an early exit.
    if (_isJsInteropType(left, _InteropTypeKind.any) ||
        _isJsInteropType(right, _InteropTypeKind.any)) {
      return const [];
    }

    var objectQuestionType = typeSystem.typeProvider.objectQuestionType;
    // At this point, if [left] is a type parameter, its bound has no nested
    // types, as it would have been expanded otherwise. We replace it with its
    // bound (which subtype transitivity guarantees is safe) so that we can
    // align [left] with [right].
    var leftStructure = _resolveTypeParameter(left);
    // Replace non-interface top types with `Object?` if needed e.g. `dynamic`.
    if (typeSystem.isTop(leftStructure)) leftStructure = objectQuestionType;

    if (leftStructure is InterfaceTypeImpl && right is InterfaceTypeImpl) {
      if (leftStructure.asInstanceOf(right.element) case var leftAsRight?) {
        return _zipTypes(leftAsRight.typeArguments, right.typeArguments);
      }
      if (right.asInstanceOf(leftStructure.element) case var rightAsLeft?) {
        // Which of [right]'s type parameters [left] determines, e.g. `T` in
        // `R<T>` for `class G<T, U> extends R<T>`.
        var sharedTypeArguments = right.element.thisType
            .asInstanceOf(leftStructure.element)!
            .typeArguments;
        var rightBounds = typeSystem
            .instantiateInterfaceToBounds(
              element: right.element,
              nullabilitySuffix: NullabilitySuffix.none,
            )
            .typeArguments;
        return [
          ..._zipTypes(leftStructure.typeArguments, rightAsLeft.typeArguments),
          // The value may have any type argument within the bound where [left]
          // doesn't determine it, e.g. `object is List<JSAny>` compares
          // `dynamic` (the bound of `E`) and `JSAny`.
          for (var (i, typeParameter) in right.element.typeParameters.indexed)
            if (!sharedTypeArguments.any(
              (argument) => argument.referencesAny({typeParameter}),
            ))
              [(rightBounds[i], right.typeArguments[i])],
        ];
      }
      return const [];
    }

    if (leftStructure is RecordTypeImpl && right is RecordTypeImpl) {
      var leftNamed = leftStructure.namedFields;
      var rightNamed = right.namedFields;
      if (leftStructure.positionalFields.length !=
              right.positionalFields.length ||
          leftNamed.length != rightNamed.length) {
        return const [];
      }
      for (var i = 0; i < leftNamed.length; i++) {
        if (leftNamed[i].name != rightNamed[i].name) {
          return const [];
        }
      }
      return [
        ..._zipTypes(
          [for (var field in leftStructure.positionalFields) field.type],
          [for (var field in right.positionalFields) field.type],
        ),
        ..._zipTypes(
          [for (var field in leftNamed) field.type],
          [for (var field in rightNamed) field.type],
        ),
      ];
    }

    // A supertype of a record type, e.g. `Object` or `Record`, determines none
    // of its fields.
    if (right is RecordTypeImpl &&
        typeSystem.isSubtypeOf(right, leftStructure)) {
      return [
        for (var field in [...right.positionalFields, ...right.namedFields])
          [(objectQuestionType, field.type)],
      ];
    }

    return const [];
  }

  /// Returns the bound of [type] if it's a type parameter, recursively, or
  /// [type] otherwise.
  TypeImpl _resolveTypeParameter(TypeImpl type) {
    var result = type;
    while (result is TypeParameterTypeImpl) {
      result = result.bound;
    }
    return result;
  }

  /// Whether [pattern] is in a matching context, e.g. a `switch` case, instead
  /// of a declaration or assignment.
  static bool _isInMatchingContext(DartPattern pattern) {
    var node = pattern.parent;
    while (node is DartPattern ||
        node is PatternField ||
        node is MapPatternEntry ||
        node is RestPatternElement) {
      node = node!.parent;
    }
    return node is GuardedPattern;
  }

  /// Pairs up [left] and [right], with each pair in its own group.
  static List<List<(TypeImpl, TypeImpl)>> _zipTypes(
    List<TypeImpl> left,
    List<TypeImpl> right,
  ) {
    assert(left.length == right.length);
    return [
      for (var i = 0; i < left.length; i++) [(left[i], right[i])],
    ];
  }
}

extension on Element {
  /// Returns whether this is from the Dart library at [uri].
  bool isFromLibrary(String uri) => library?.uri.toString() == uri;
}
