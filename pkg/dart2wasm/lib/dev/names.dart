// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:kernel/ast.dart' as ast;

/// Returns [member]'s label.
///
/// Getters and setters are prefixed with `get:` and `set:`.
///
/// Example: `package:foo/foo.dart::Foo.bar`, or
/// `package:foo/foo.dart::Foo.get:bar` for a getter.
String memberLabel(ast.Member member) {
  final libraryUri = member.enclosingLibrary.importUri;
  final className = member.enclosingClass?.name;
  var name = member.name.text;
  if (member is ast.Constructor && name.isEmpty) {
    name = 'new';
  } else if (member is ast.Procedure && member.isGetter) {
    name = 'get:$name';
  } else if (member is ast.Procedure && member.isSetter) {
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

/// Returns instance [member]'s name.
///
/// Example: `mem` or `_mem@package:foo/foo.dart` if private.
String instanceMemberName(ast.Member member) {
  final name = member.name;
  return name.isPrivate ? '${name.text}@${name.library!.importUri}' : name.text;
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
