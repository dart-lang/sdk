// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:math' show min;

import 'package:cfg/ir/global_context.dart';
import 'package:cfg/ir/types.dart';
import 'package:kernel/ast.dart' as ast;
import 'package:kernel/type_algebra.dart' show Substitution;

bool hasInstantiatorTypeArguments(ast.Class cls) {
  for (ast.Class? c = cls; c != null; c = c.superclass) {
    if (c.typeParameters.isNotEmpty) {
      return true;
    }
  }
  return false;
}

bool _canReuseSuperclassTypeArguments(
  List<ast.DartType> superTypeArgs,
  List<ast.TypeParameter> typeParameters,
  int overlap,
) {
  for (var i = 0; i < overlap; ++i) {
    final superTypeArg = superTypeArgs[superTypeArgs.length - overlap + i];
    final typeParam = typeParameters[i];
    if (!(superTypeArg is ast.TypeParameterType &&
        superTypeArg.parameter == typeParameters[i] &&
        superTypeArg.nullability == typeParam.computeNullabilityFromBound())) {
      return false;
    }
  }
  return true;
}

List<ast.DartType> flattenInstantiatorTypeArguments(
  ast.Class instantiatedClass,
  List<ast.DartType> typeArgs,
) {
  final typeParameters = instantiatedClass.typeParameters;
  assert(typeArgs.length == typeParameters.length);

  final supertype = instantiatedClass.supertype;
  if (supertype == null) {
    return typeArgs;
  }

  final superTypeArgs = flattenInstantiatorTypeArguments(
    supertype.classNode,
    supertype.typeArguments,
  );

  // Shrink type arguments by reusing portion of superclass type arguments
  // if there is an overlapping. This optimization should be consistent with
  // VM in order to correctly reuse instantiator type arguments.
  int overlap = min(superTypeArgs.length, typeArgs.length);
  for (; overlap > 0; --overlap) {
    if (_canReuseSuperclassTypeArguments(
      superTypeArgs,
      typeParameters,
      overlap,
    )) {
      break;
    }
  }

  assert(typeParameters.length == typeArgs.length);

  final substitution = Substitution.fromPairs(typeParameters, typeArgs);

  final flatTypeArgs = <ast.DartType>[];
  for (var type in superTypeArgs) {
    flatTypeArgs.add(substitution.substituteType(type));
  }
  flatTypeArgs.addAll(typeArgs.getRange(overlap, typeArgs.length));

  return flatTypeArgs;
}

List<ast.DartType>? getInstantiatorTypeArguments(
  ast.Class instantiatedClass,
  List<ast.DartType> typeArgs,
) {
  final flatTypeArgs = flattenInstantiatorTypeArguments(
    instantiatedClass,
    typeArgs,
  );
  if (isAllDynamic(flatTypeArgs)) {
    return null;
  }
  return flatTypeArgs;
}

int getNumberOfInstantiatorTypeArguments(ast.Class cls) =>
    flattenInstantiatorTypeArguments(
      cls,
      List<ast.DartType>.filled(
        cls.typeParameters.length,
        const ast.DynamicType(),
      ),
    ).length;

bool isAllDynamic(List<ast.DartType> typeArgs) {
  for (var t in typeArgs) {
    if (t != const ast.DynamicType()) {
      return false;
    }
  }
  return true;
}

/// Calculate index of [tp] in the type arguments vector.
int computeIndexOfTypeParameter(ast.TypeParameter tp) {
  final decl = tp.declaration!;
  int index = decl.typeParameters.indexOf(tp);
  assert(index >= 0);
  switch (decl) {
    case ast.Class():
      return getNumberOfInstantiatorTypeArguments(decl) -
          decl.typeParameters.length +
          index;
    case ast.LocalFunction():
      ast.TreeNode node = decl.parent!;
      while (node is! ast.Member) {
        if (node is ast.FunctionNode) {
          index += node.typeParameters.length;
        }
        node = node.parent!;
      }
      break;
    case ast.Procedure():
      break;
    default:
      throw 'Unexpected type parameter declaration ${decl.runtimeType} $decl';
  }
  return index;
}

enum TypeArgumentsReuse {
  /// Indicates that instantiator type arguments from corresponding receiver instance
  /// can be reused when instantiating type arguments.
  instantiator,

  /// Indicates that function type arguments from the enclosing function
  /// can be reused when instantiating type arguments.
  function,

  /// Type arguments cannot be reused and should be instantiated.
  none,
}

bool _isPrefixOf(List<ast.DartType> prefix, List<ast.DartType> types) {
  if (prefix.length > types.length) {
    return false;
  }
  for (var i = 0; i < prefix.length; ++i) {
    if (prefix[i] != types[i]) {
      return false;
    }
  }
  return true;
}

TypeArgumentsReuse computeTypeArgumentsReuse(List<ast.DartType> types) {
  if (types.isEmpty) {
    return .none;
  }
  final type = types.last;
  if (type is! ast.TypeParameterType || type.nullability == .nullable) {
    return .none;
  }
  final decl = type.parameter.declaration;
  switch (decl) {
    case ast.Class():
      final instantiatorTypeArgs = flattenInstantiatorTypeArguments(
        decl,
        decl.typeParameters
            .map(ast.TypeParameterType.withDefaultNullability)
            .toList(),
      );
      return _isPrefixOf(types, instantiatorTypeArgs) ? .instantiator : .none;
    case ast.Procedure():
      final functionTypeArgs = decl.typeParameters
          .map(ast.TypeParameterType.withDefaultNullability)
          .toList();
      return _isPrefixOf(types, functionTypeArgs) ? .function : .none;
    default:
      return .none;
  }
}

/// Return enclosing member of the given [node].
ast.Member getEnclosingMember(ast.TreeNode node) {
  do {
    node = node.parent!;
  } while (node is! ast.Member);
  return node;
}

/// Returns true if [field] has a non-trivial initializer.
///
/// VM does not allow field initializer functions for fields
/// with trivial initializers.
bool hasNonTrivialInitializer(ast.Field field) {
  final initializer = field.initializer;
  if (initializer == null) return false;
  if (field.isStatic) {
    return switch (initializer) {
      ast.StringLiteral() ||
      ast.BoolLiteral() ||
      ast.IntLiteral() ||
      ast.DoubleLiteral() ||
      ast.NullLiteral() ||
      ast.ConstantExpression(constant: ast.PrimitiveConstant()) => false,
      _ => true,
    };
  } else {
    return switch (initializer) {
      ast.NullLiteral() ||
      ast.ConstantExpression(constant: ast.NullConstant()) => false,
      _ => true,
    };
  }
}

/// Built-in types with specialized inline type tests / casts in codegen.
enum SpecializedTypeCheck {
  object,
  nullType,
  int,
  smi,
  mint,
  double,
  bool,
  string,
  oneByteString,
  twoByteString,
}

/// Returns the specialized inline type check kind for [type], or `null` if a
/// general type testing stub / subtype test cache should be used.
SpecializedTypeCheck? getSpecializedTypeCheck(CType type) {
  switch (type) {
    case ObjectType():
      return .object;
    case NullType():
      return .nullType;
    case IntType():
      final cls = type.dartClass;
      if (cls == null) {
        return null;
      }
      if (cls == GlobalContext.instance.coreTypes.intClass) {
        return .int;
      }
      final coreLibraries = GlobalContext.instance.coreLibraries;
      if (cls == coreLibraries.getClass('dart:core', '_Smi')) {
        return .smi;
      }
      if (cls == coreLibraries.getClass('dart:core', '_Mint')) {
        return .mint;
      }
      return null;
    case DoubleType():
      if (type.dartClass == null) {
        return null;
      }
      return .double;
    case BoolType():
      if (type.dartClass == null) {
        return null;
      }
      return .bool;
    case StringType():
      final cls = type.dartClass;
      if (cls == null) {
        return null;
      }
      if (cls == GlobalContext.instance.coreTypes.stringClass) {
        return .string;
      }
      final coreLibraries = GlobalContext.instance.coreLibraries;
      if (cls == coreLibraries.getClass('dart:core', '_OneByteString')) {
        return .oneByteString;
      }
      if (cls == coreLibraries.getClass('dart:core', '_TwoByteString')) {
        return .twoByteString;
      }
      if (cls == coreLibraries.getClass('dart:core', '_StringBase')) {
        return .string;
      }
      return null;
    default:
      return null;
  }
}
