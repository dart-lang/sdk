// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=static-extensions

// Tests that it's a compile-time error for an extension to declare a
// constructor if its on-type is not regular-bounded, either as written or
// after type alias expansion.

class A<T extends A<T>> {}

class F<T extends void Function(int)> {}

class Pair<T extends num, U> {}

class Box2<T, U> {}

typedef Id<T> = T;
typedef Id2<T> = Id<T>;
typedef B<T extends num> = List<T>;
typedef W<T extends A<T>> = A<T>;
typedef D<T extends A<T>> = List<T>;
typedef BoundedBox2<T extends num, U> = Box2<T, U>;
typedef SuperBoundedA = Id<A<dynamic>>;

// No type alias: `A<dynamic>` is super-bounded.
extension NoAlias on A<dynamic> {
  factory noAlias() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// `Id<A<dynamic>>` is regular-bounded as written, but it expands to
// `A<dynamic>`, which is super-bounded.
extension AfterExpansion on Id<A<dynamic>> {
  factory afterExpansion() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// `B<dynamic>` is super-bounded as written, although it expands to
// `List<dynamic>`, which is regular-bounded.
extension BeforeExpansion on B<dynamic> {
  factory beforeExpansion() => [];
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// `W<dynamic>` is super-bounded as written, and it expands to `A<dynamic>`,
// which is super-bounded too.
extension BeforeAndAfterExpansion on W<dynamic> {
  factory beforeAndAfterExpansion() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// Type aliases are expanded transitively. `Id2<A<dynamic>>` is regular-bounded
// as written, but it expands to `Id<A<dynamic>>`, which expands to
// `A<dynamic>`, which is super-bounded.
extension TransitiveAfterExpansion on Id2<A<dynamic>> {
  factory transitiveAfterExpansion() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// The on-type doesn't need to have any type arguments. `SuperBoundedA` is
// regular-bounded as written, but it expands to `Id<A<dynamic>>`, which expands
// to `A<dynamic>`, which is super-bounded.
extension NonGenericAlias on SuperBoundedA {
  factory nonGenericAlias() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// The same errors occur if the type arguments are omitted, and instantiation
// to bound produces a type that's super-bounded.

// No type alias: `A` means `A<A<dynamic>>`, which is super-bounded.
extension RawNoAlias on A {
  factory rawNoAlias() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// `Id<A>` means `Id<A<A<dynamic>>>`, which is regular-bounded as written, but
// it expands to `A<A<dynamic>>`, which is super-bounded.
extension RawAfterExpansion on Id<A> {
  factory rawAfterExpansion() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// `D` means `D<A<dynamic>>`, which is super-bounded as written, although it
// expands to `List<A<dynamic>>`, which is regular-bounded.
extension RawBeforeExpansion on D {
  factory rawBeforeExpansion() => [];
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// `W` means `W<A<dynamic>>`, which is super-bounded as written, and it expands
// to `A<A<dynamic>>`, which is super-bounded too.
extension RawBeforeAndAfterExpansion on W {
  factory rawBeforeAndAfterExpansion() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// The same errors occur if the extension is generic and its on-type refers to
// its type parameter.

// `Id<Pair<dynamic, U>>` is regular-bounded as written, but it expands to
// `Pair<dynamic, U>`, which is super-bounded.
extension GenericAfterExpansion<U> on Id<Pair<dynamic, U>> {
  factory genericAfterExpansion() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// `BoundedBox2<dynamic, U>` is super-bounded as written, although it expands
// to `Box2<dynamic, U>`, which is regular-bounded.
extension GenericBeforeExpansion<U> on BoundedBox2<dynamic, U> {
  factory genericBeforeExpansion() => Box2<dynamic, U>();
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// A type can also be super-bounded because of an occurrence of `Never` in a
// contravariant position. `Id<F<void Function(Never)>>` is regular-bounded as
// written, but it expands to `F<void Function(Never)>`, which is
// super-bounded.
extension ContravariantAfterExpansion on Id<F<void Function(Never)>> {
  factory contravariantAfterExpansion() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// The error doesn't depend on the form of the constructor; here it's an
// unnamed factory. `Id<A<dynamic>>` is regular-bounded as written, but it
// expands to `A<dynamic>`, which is super-bounded.
extension Unnamed on Id<A<dynamic>> {
  factory() => throw 0;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// The same applies to a redirecting factory. `Id<A<dynamic>>` is
// regular-bounded as written, but it expands to `A<dynamic>`, which is
// super-bounded.
extension Redirecting on Id<A<dynamic>> {
  factory redirecting() = A<Never>;
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

// Every constructor that the extension declares is an error. `B<dynamic>` is
// super-bounded as written, although it expands to `List<dynamic>`, which is
// regular-bounded.
extension Multiple on B<dynamic> {
  factory first() => [];
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified

  factory second() => [];
  // [error column 3, length 7]
  // [analyzer] COMPILE_TIME_ERROR.EXTENSION_FACTORY_NOT_REGULAR_BOUNDED
  // [cfe] unspecified
}

main() {}
