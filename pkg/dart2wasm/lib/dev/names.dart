// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/functions.dart';
import 'package:kernel/ast.dart' as ast;

/// Returns [function]'s label.
///
/// Getters and setters are prefixed with `get:` and `set:`.
///
/// Example: `package:foo/foo.dart::Foo.bar`, or
/// `package:foo/foo.dart::Foo.get:bar` for a getter.
String memberLabel(CFunction function) {
  final member = function.member;
  final libraryUri = member.enclosingLibrary.importUri;
  final className = member.enclosingClass?.name;
  var name = member.name.text;
  if (member is ast.Constructor && name.isEmpty) {
    name = 'new';
  } else if (function is GetterFunction) {
    name = 'get:$name';
  } else if (function is SetterFunction) {
    name = 'set:$name';
  }
  if (className != null) {
    return '$libraryUri::$className.$name';
  }
  return '$libraryUri::$name';
}

/// Returns [cls]'s label.
///
/// Example: `package:foo/foo.dart::Foo`
String classLabel(ast.Class cls) =>
    '${cls.enclosingLibrary.importUri}::${cls.name}';

/// Returns instance member [function]'s name.
///
/// Getters and setters are prefixed with `get:` and `set:`.
///
/// Example: `mem`, `get:mem`, or `_mem@package:foo/foo.dart` if private.
String instanceMemberName(CFunction function) {
  final name = function.member.name;
  final text = name.isPrivate
      ? '${name.text}@${name.library!.importUri}'
      : name.text;
  return switch (function) {
    GetterFunction() => 'get:$text',
    SetterFunction() => 'set:$text',
    _ => text,
  };
}

/// Returns the label of [cls]'s instance member [name] with [shape].
///
/// Example: `package:foo/foo.dart::Foo#bar(1,a)`
String instanceMemberLabel(ast.Class cls, String name, String shape) =>
    '${classLabel(cls)}#$name($shape)';

/// Returns the Wasm function name of [cls]'s forwarder to [target] for calls
/// with [shape].
///
/// Example: `package:foo/foo.dart::Foo.bar(1,a)`
///
/// Note: This is a debug name only and not registered with the runtime.
String forwarderFunctionName(ast.Class cls, ast.Member target, String shape) =>
    '${classLabel(cls)}.${target.name.text}($shape)';

/// Returns [function]'s shape label.
///
/// Consists of its positional parameter count and named parameters (sorted).
/// Example: `1,a,b` for `foo(x, {b, a})`.
String shapeLabel(ast.FunctionNode function) => [
  function.positionalParameters.length,
  ...sortedNamedParameterNames(function),
].join(',');

/// Returns the names of [function]'s named parameters (sorted).
///
/// Wasm functions take named parameters in this order.
List<String> sortedNamedParameterNames(ast.FunctionNode function) =>
    [for (final parameter in function.namedParameters) parameter.parameterName]
      ..sort();
