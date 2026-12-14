// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:kernel/ast.dart' as ast;
import 'package:kernel/class_hierarchy.dart';

import 'names.dart';

/// Finds shape forwarders defined by every class.
class Forwarders {
  final ClassHierarchy _hierarchy;
  final Map<ast.Class, _ShapesByName> _callShapesCache = {};

  Forwarders(this._hierarchy);

  /// Returns forwarders defined by [cls].
  List<Forwarder> forwardersOf(ast.Class cls) {
    final forwarders = <Forwarder>[];
    for (final MapEntry(key: name, value: shapes) in _callShapes(cls).entries) {
      // Methods declared with a single shape don't need a forwarder.
      if (shapes.length == 1) continue;
      final target = _instanceMethodImplementation(cls, name);
      if (target == null) continue;
      // Forwarders call their implementation directly, so [cls] only inherits
      // them from a superclass with the same implementation.
      final superclass = cls.superclass;
      var inherited = const <CallerShape>{};
      if (superclass != null &&
          _instanceMethodImplementation(superclass, name) == target) {
        inherited = _forwardedShapes(superclass, name);
      }
      for (final callerShape in _forwardedShapes(cls, name)) {
        if (!inherited.contains(callerShape)) {
          forwarders.add(Forwarder(cls, callerShape, target));
        }
      }
    }
    return forwarders;
  }

  /// Returns the shapes [name] can be called with on [cls] that differ from
  /// the shape of its implementation.
  Set<CallerShape> _forwardedShapes(ast.Class cls, ast.Name name) {
    final target = _instanceMethodImplementation(cls, name);
    if (target == null) return const {};
    final targetShape = CallerShape.fromFunction(target.function);
    final forwarded = <CallerShape>{};
    for (final shape in _callShapes(cls)[name]!) {
      if (shape == targetShape) continue;
      // Abstract shapes are safe to ignore, as we use their implementations'
      // forwarders instead.
      assert(cls.isAbstract || targetShape.accepts(shape));
      if (!targetShape.accepts(shape)) continue;
      forwarded.add(shape);
    }
    return forwarded;
  }

  /// Returns [cls]'s implementation of instance method [name] or `null`.
  ast.Procedure? _instanceMethodImplementation(ast.Class cls, ast.Name name) {
    final target = _hierarchy.getDispatchTarget(cls, name);
    if (target is ast.Procedure && target.kind == .Method) {
      return target;
    }
    return null;
  }

  /// Maps each instance method of [cls] and its supertypes to the shapes
  /// statically declared for it.
  _ShapesByName _callShapes(ast.Class cls) {
    final cached = _callShapesCache[cls];
    if (cached != null) return cached;
    final callShapes = _ShapesByName();
    for (final supertype in cls.supers) {
      _callShapes(supertype.classNode).forEach((name, shapes) {
        (callShapes[name] ??= {}).addAll(shapes);
      });
    }
    for (final procedure in cls.procedures) {
      if (procedure.isInstanceMember && procedure.kind == .Method) {
        (callShapes[procedure.name] ??= {}).add(
          CallerShape.fromFunction(procedure.function),
        );
      }
    }
    return _callShapesCache[cls] = callShapes;
  }
}

// Maps a member name to all the shapes it can be called with.
typedef _ShapesByName = Map<ast.Name, Set<CallerShape>>;

/// A forwarder on [cls] that accepts calls with [callerShape] and passes them
/// to [target].
final class Forwarder {
  final ast.Class cls;
  final CallerShape callerShape;
  final ast.Procedure target;
  final String functionName;

  Forwarder(this.cls, this.callerShape, this.target)
    : functionName = forwarderFunctionName(cls, target, callerShape.label);
}

/// The shape of a call, which consists of its positional argument count and
/// its named arguments (sorted).
final class CallerShape {
  final int positional;
  final List<String> named;

  /// A string composed of [positional] and [named] used to identify this shape
  /// (e.g., `4,foo,bar`).
  ///
  /// Used to register shapes in the runtime.
  final String label;

  /// Returns the shape of a call that passes every parameter of [function].
  factory CallerShape.fromFunction(ast.FunctionNode function) {
    return CallerShape._(
      function.positionalParameters.length,
      sortedNamedParameterNames(function),
      shapeLabel(function),
    );
  }

  CallerShape._(this.positional, this.named, this.label);

  int get parameterCount => positional + named.length;

  /// True if this shape has a parameter for each of [other]'s parameters.
  bool accepts(CallerShape other) =>
      positional >= other.positional && other.named.every(named.contains);

  @override
  bool operator ==(Object other) =>
      other is CallerShape && label == other.label;

  @override
  int get hashCode => label.hashCode;

  @override
  String toString() => label;
}
