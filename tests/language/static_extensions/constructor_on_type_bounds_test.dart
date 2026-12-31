// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=static-extensions

// Tests that an extension can declare a constructor if its on-type is
// regular-bounded both as written and after type alias expansion. Also tests
// that the restriction doesn't apply to an extension that doesn't declare a
// constructor.

import 'package:expect/expect.dart';

class A<T extends A<T>> {}

class C extends A<C> {}

class Box<T> {}

typedef Id<T> = T;
typedef Id2<T> = Id<T>;
typedef B<T extends num> = List<T>;

// `Id<A<C>>` is regular-bounded, and so is its expansion, `A<C>`.
extension RegularBounded on Id<A<C>> {
  factory regularBounded() => C();
}

// Type aliases are expanded transitively: `Id2<A<C>>` expands to `Id<A<C>>`,
// which expands to `A<C>`. All three are regular-bounded.
extension TransitiveRegularBounded on Id2<A<C>> {
  factory transitiveRegularBounded() => C();
}

// The on-type only has to be regular-bounded itself; its type arguments may be
// super-bounded.
extension SuperBoundedTypeArgument on Id<Box<A<dynamic>>> {
  factory superBoundedTypeArgument() => Box<A<dynamic>>();
}

// The on-type is checked under the assumption that the type arguments of the
// extension satisfy their bounds.
extension Generic<T extends A<T>> on Id<A<T>> {
  factory generic() => A<T>();
}

// `B<int>` is regular-bounded, and so is its expansion, `List<int>`.
extension BoundedAlias on B<int> {
  factory boundedAlias() => [1];
}

// `B<T>` is regular-bounded, because the extension declares `T` with the
// bound `num`, so `T` satisfies the bound of the type parameter of `B`. Its
// expansion, `List<T>`, is regular-bounded too.
extension GenericBoundedAlias<T extends num> on B<T> {
  factory genericBoundedAlias() => <T>[];
}

// `Id<B<dynamic>>` is regular-bounded as written, and so is its transitive
// alias expansion, `List<dynamic>`. The intermediate expansion step,
// `B<dynamic>`, is super-bounded, but that isn't an error, because the on-type
// is only checked before and after type alias expansion, not at each step.
//
// This follows the soft preference expressed in
// https://github.com/dart-lang/language/issues/4883#issuecomment-8068381909,
// which hasn't been settled. If the language team decides that each step
// should be checked, this case should become an error.
extension IntermediateStep on Id<B<dynamic>> {
  factory intermediateStep() => [];
}

// These on-types aren't regular-bounded (the first after type alias expansion,
// the second as written), but that's only an error if the extension declares a
// constructor.
extension NoConstructor1 on Id<A<dynamic>> {
  static int staticMember = 1;
  int get instanceMember => 2;
}

extension NoConstructor2 on B<dynamic> {
  static int staticMember = 3;
  int get instanceMember => 4;
}

main() {
  Expect.type<C>(RegularBounded.regularBounded());
  Expect.type<C>(TransitiveRegularBounded.transitiveRegularBounded());
  Expect.type<Box<A<dynamic>>>(
    SuperBoundedTypeArgument.superBoundedTypeArgument(),
  );
  Expect.type<A<C>>(Generic<C>.generic());
  Expect.listEquals([1], BoundedAlias.boundedAlias());
  Expect.type<List<int>>(GenericBoundedAlias<int>.genericBoundedAlias());
  Expect.type<List<dynamic>>(IntermediateStep.intermediateStep());

  Expect.equals(1, NoConstructor1.staticMember);
  Expect.equals(2, C().instanceMember);
  Expect.equals(3, NoConstructor2.staticMember);
  Expect.equals(4, <Object?>[].instanceMember);
}
