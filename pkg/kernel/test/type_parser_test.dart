// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart' show Expect;

import 'package:kernel/ast.dart';
import 'package:kernel/testing/type_parser.dart';
import 'package:kernel/testing/type_parser_environment.dart';

void testParse(String text) {
  Expect.stringEquals(text.trim(), "${parse(text).join('\n')}");
}

void main() {
  testParse("""
() ->? void
() -> void
(int) -> dynamic
([int]) -> int
({double parameter}) -> int
(num, [int]) -> int
(num, {double parameter}) -> int
(num, {required double parameter}) -> int
class Object;
class Comparable<T>;
class num implements Comparable<num>;
class int extends num;
class double extends num;
class Function;
class Iterable<E>;
class EfficientLength;
class List<E> implements Iterable<E>, EfficientLength;
class Intersection implements Comparable<int>, Comparable<double>;
typedef OtherObject Object;
typedef MyList<T> List<T>;
typedef StringList List<String>;
typedef VoidFunction () -> void;
typedef GenericFunction<T> () -> T;
List<List<Object>>
List<List<List<Object>>>
class A<T extends List<Object>>;
class B<T extends List<List<Object>>>;
<E>(E) -> int
S & T
S & T & U
class C;
<E>(E) -> int & <E>(E) -> void
C?
C
A<C>?
A<C>
A<C?>
A<C>
<T extends bool>(T) -> void
extension type ExtensionType(int it);
extension type GenericExtensionType<T>(T it);
extension type GenericExtensionType(int it) implements num;
class Covariant<out T>;
class Contravariant<in T>;
class Invariant<inout T extends Object>;
class MixedVariance<out T, inout U, in V>;
class VarianceNames<out, inout extends Object>;
class OutNamedOut<out out>;
class OutExtendsOut<out T extends out>;
extension type InvariantExtensionType<inout T>(Object? it);
""");

  Env env = new Env(
    "class C<out T, inout U, in V, W>; "
    "class VarianceNames<out, inout extends Object>; "
    "extension type E<out T, inout U, in V, W>(Object? it);",
  );
  List<TypeParameter> classParams = (env.parseType(
    "C<int, int, int, int>",
  ) as InterfaceType).classNode.typeParameters;
  Expect.equals(Variance.covariant, classParams[0].variance);
  Expect.isFalse(classParams[0].isLegacyCovariant);
  Expect.equals(Variance.invariant, classParams[1].variance);
  Expect.isFalse(classParams[1].isLegacyCovariant);
  Expect.equals(Variance.contravariant, classParams[2].variance);
  Expect.isFalse(classParams[2].isLegacyCovariant);
  Expect.equals(Variance.covariant, classParams[3].variance);
  Expect.isTrue(classParams[3].isLegacyCovariant);

  List<TypeParameter> keywordNameParams = (env.parseType(
    "VarianceNames<int, int>",
  ) as InterfaceType).classNode.typeParameters;
  Expect.equals("out", keywordNameParams[0].name);
  Expect.equals(Variance.covariant, keywordNameParams[0].variance);
  Expect.isTrue(keywordNameParams[0].isLegacyCovariant);
  Expect.equals("inout", keywordNameParams[1].name);
  Expect.equals(Variance.covariant, keywordNameParams[1].variance);
  Expect.isTrue(keywordNameParams[1].isLegacyCovariant);

  List<TypeParameter> extensionTypeParams = (env.parseType(
    "E<int, int, int, int>",
  ) as ExtensionType).extensionTypeDeclaration.typeParameters;
  Expect.equals(Variance.covariant, extensionTypeParams[0].variance);
  Expect.isFalse(extensionTypeParams[0].isLegacyCovariant);
  Expect.equals(Variance.invariant, extensionTypeParams[1].variance);
  Expect.isFalse(extensionTypeParams[1].isLegacyCovariant);
  Expect.equals(Variance.contravariant, extensionTypeParams[2].variance);
  Expect.isFalse(extensionTypeParams[2].isLegacyCovariant);
  Expect.equals(Variance.covariant, extensionTypeParams[3].variance);
  Expect.isTrue(extensionTypeParams[3].isLegacyCovariant);

  void expectDisallowedVariance(String modifier, void Function() action) {
    Expect.throws<String>(
      action,
      (String e) =>
          e ==
          "Variance modifier '$modifier' is only allowed on "
              "class and extension type parameters.",
    );
  }

  expectDisallowedVariance("in", () => env.parseType("<in T>() -> void"));
  expectDisallowedVariance("inout", () => env.parseType("<inout T>() -> void"));
  expectDisallowedVariance("out", () => env.parseType("<out T>() -> void"));
  expectDisallowedVariance(
    "in",
    () => new Env("extension Ext<in T> on Object;"),
  );
  expectDisallowedVariance("in", () => new Env("typedef F<in T> (T) -> void;"));
  expectDisallowedVariance("out", () => new Env("class C { <out T>() -> T }"));
  expectDisallowedVariance(
    "in",
    () => new Env("class C { () -> <in T>() -> T }"),
  );
  expectDisallowedVariance(
    "in",
    () => env.extendWithStructuralParameters("in T"),
  );
  List<TypeParameter> extendedParams = env.extendWithTypeParameters(
    "out T, inout U, in V, W",
  );
  Expect.equals(Variance.covariant, extendedParams[0].variance);
  Expect.isFalse(extendedParams[0].isLegacyCovariant);
  Expect.equals(Variance.invariant, extendedParams[1].variance);
  Expect.isFalse(extendedParams[1].isLegacyCovariant);
  Expect.equals(Variance.contravariant, extendedParams[2].variance);
  Expect.isFalse(extendedParams[2].isLegacyCovariant);
  Expect.equals(Variance.covariant, extendedParams[3].variance);
  Expect.isTrue(extendedParams[3].isLegacyCovariant);
}
