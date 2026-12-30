// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that a constant invocation of a redirecting factory constructor binds
// the type parameters of the target to the type arguments of the redirection.
// They can differ from the type arguments of the redirecting constructor, also
// in number.

import 'package:expect/expect.dart';

class A {
  const A();
  const factory A.direct(Object? v) = B<int>;
  const factory A.chain(Object? v) = AMiddle<List<int>>.named;
  const factory A.generative(Object? v) = B<int>.redirecting;
}

class AMiddle<T> extends A {
  const AMiddle();
  const factory AMiddle.named(Object? v) = B<T>;
}

class B<T> extends AMiddle<T> {
  final Type type;
  final bool isT;
  final T asT;

  const B(Object? v) : assert(v is T), type = T, isT = v is T, asT = v as T;

  const B.redirecting(Object? v) : this(v);
}

class C<T> {
  const C();
  const factory C.other() = D<String, bool>;
  const factory C.swapped() = D<List<T>, T>;
}

class D<T, U> extends C<Never> {
  final Type first;
  final Type second;

  const D() : first = T, second = U;
}

extension type const E(Type type) {
  const factory E.named() = F<int>.named;
}

extension type const F<T>._(Type type) implements E {
  const F.named() : type = T;
}

const direct = A.direct(42);
const chain = A.chain(<int>[42]);
const generative = A.generative(42);
const other = C<int>.other();
const swapped = C<int>.swapped();
const extensionType = E.named();

void main() {
  const b = direct as B<int>;
  Expect.equals(int, b.type);
  Expect.isTrue(b.isT);
  Expect.equals(42, b.asT);
  Expect.identical(const B<int>(42), direct);

  Expect.identical(const B<List<int>>(<int>[42]), chain);
  Expect.equals(List<int>, (chain as B<List<int>>).type);

  Expect.identical(const B<int>(42), generative);
  Expect.equals(int, (generative as B<int>).type);

  Expect.identical(const D<String, bool>(), other);
  Expect.equals(String, (other as D<String, bool>).first);
  Expect.equals(bool, (other as D<String, bool>).second);

  Expect.identical(const D<List<int>, int>(), swapped);
  Expect.equals(List<int>, (swapped as D<List<int>, int>).first);
  Expect.equals(int, (swapped as D<List<int>, int>).second);

  Expect.equals(int, extensionType.type);
}
