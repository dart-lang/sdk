// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'shape_forwarder_helper1.dart';
import 'shape_forwarder_helper2.dart';

// Equivalent of Expect.equals until package:expect is supported.
void expectEquals(int expected, int actual) {
  if (expected != actual) {
    print('expectEquals failed');
    _trap();
  }
}

void _trap() => _trap();

class Base {
  int positional(int a) => a;

  int named(int x, {int b = 2, int d = 4}) => x + 100 * b + 10000 * d;
}

class Sub extends Base {
  // Adds an optional positional param.
  @override
  int positional(int a, [int b = 2]) => a + 10 * b;

  // Adds named params that change sort order.
  @override
  int named(int x, {int e = 5, int c = 3, int a = 1, int d = 4, int b = 2}) =>
      x + 10 * a + 100 * b + 1000 * c + 10000 * d + 100000 * e;
}

// Keeps Sub's shape, but defines a forwarder for its own implementation.
class SameShape extends Sub {
  @override
  int positional(int a, [int b = 3]) => a + 10 * b;
}

// Inherits Sub's implementations and forwarders.
class NoOverride extends Sub {}

// Changes Sub's shape again, so it forwards both Base's and Sub's shapes.
class Chained extends Sub {
  @override
  int positional(int a, [int b = 2, int c = 3]) => a + 10 * b + 100 * c;
}

int callPositional(Base o) => o.positional(1);

int callSubPositional(Sub o) => o.positional(1, 5);

int callNamed(Base o) => o.named(8, d: 7, b: 6);

// Inherits an implementation with a different shape.
abstract class ImplementedInterface {
  int implemented(int x);
}

class ImplementedBase {
  int implemented(int x, [int y = 2]) => x + 10 * y;
}

class ImplementedImpl extends ImplementedBase implements ImplementedInterface {}

int callImplemented(ImplementedInterface o) => o.implemented(1);

// Implements a shape from a transitive interface.
abstract class TransitiveInterface {
  int transitive(int x);
}

abstract class TransitiveSubInterface implements TransitiveInterface {
  @override
  int transitive(int x, [int y]);
}

class TransitiveImpl implements TransitiveSubInterface {
  @override
  int transitive(int x, [int y = 2, int z = 3]) => x + 10 * y + 100 * z;
}

int callTransitiveInterface(TransitiveInterface o) => o.transitive(1);

int callTransitiveSubInterface(TransitiveSubInterface o) => o.transitive(1, 5);

// An abstract class can inherit an implementation that doesn't accept its
// interface's shape.
class NarrowBase {
  int narrow(int x) => x;
}

abstract class NarrowInterface {
  int narrow(int x, [int y]);
}

abstract class NarrowAbstract extends NarrowBase implements NarrowInterface {}

class NarrowImpl extends NarrowAbstract {
  @override
  int narrow(int x, [int y = 2, int z = 3]) => x + 10 * y + 100 * z;
}

int callNarrowBase(NarrowBase o) => o.narrow(1);

int callNarrowInterface(NarrowInterface o) => o.narrow(1, 5);

// A mixin can widen the shape of a superclass method.
class MixedBase {
  int mixed(int x) => x;
}

mixin WideningMixin {
  int mixed(int x, [int y = 2]) => x + 10 * y;
}

class MixedImpl extends MixedBase with WideningMixin {}

int callMixed(MixedBase o) => o.mixed(1);

// Overrides can widen the shape of an `Object` member.
class Verbose {
  @override
  String toString({bool verbose = true}) => verbose ? 'verbose' : 'terse';
}

String callToString(Object o) => o.toString();

// Base class, override, and caller in three different libraries.
int callCrossLibrary(HelperBase o) => o.crossLibrary(1);

// Forwards to an implementation inherited from another library.
abstract class WideInterface {
  int wide(int x);
}

class WideImpl extends HelperWide implements WideInterface {}

int callWide(WideInterface o) => o.wide(1);

// A super call to an implementation in another library.
class CrossLibrarySuperCaller extends HelperSub {
  @override
  int crossLibrary(int x, {int y = 3, int z = 4}) => 1000;

  int callSuper() => super.crossLibrary(1);
}

// A super call runs the superclass's implementation (not the receiver's).
class SuperBase {
  int superCalled(int x) => x;
}

class SuperSub extends SuperBase {
  @override
  int superCalled(int x, [int y = 2]) => x + 10 * y;
}

class SuperCaller extends SuperSub {
  @override
  int superCalled(int x, [int y = 3, int z = 4]) => 1000;

  int callSuper() => super.superCalled(1);
}

int callSuperCalled(SuperBase o) => o.superCalled(1);

// A super call from a mixin runs the previous mixin's implementation.
class MixinChainBase {
  int chained(int x) => x;
}

mixin FirstMixin on MixinChainBase {
  @override
  int chained(int x, [int y = 2]) => x + 10 * y;
}

mixin SecondMixin on MixinChainBase {
  @override
  int chained(int x, [int y = 3]) => super.chained(x) + 100 * y;
}

class MixinChain extends MixinChainBase with FirstMixin, SecondMixin {}

int callChained(MixinChainBase o) => o.chained(1);

void main() {
  // No forwarders.
  expectEquals(1, callPositional(Base()));
  expectEquals(51, callSubPositional(Sub()));
  expectEquals(70608, callNamed(Base()));

  // Forwarders.
  expectEquals(21, callPositional(Sub()));
  expectEquals(573618, callNamed(Sub()));

  // Forwarders for each implementation.
  expectEquals(31, callPositional(SameShape()));
  expectEquals(321, callPositional(Chained()));
  expectEquals(351, callSubPositional(Chained()));

  // Inherited forwarders.
  expectEquals(21, callPositional(NoOverride()));
  expectEquals(573618, callNamed(NoOverride()));

  // Forwarders for interfaces.
  expectEquals(21, callImplemented(ImplementedImpl()));
  expectEquals(321, callTransitiveInterface(TransitiveImpl()));
  expectEquals(351, callTransitiveSubInterface(TransitiveImpl()));
  expectEquals(321, callNarrowBase(NarrowImpl()));
  expectEquals(351, callNarrowInterface(NarrowImpl()));

  // Forwarders for mixins, `Object` members, and other libraries.
  expectEquals(21, callMixed(MixedImpl()));
  expectEquals(21, callCrossLibrary(HelperSub()));
  expectEquals(21, callWide(WideImpl()));

  // Super calls.
  expectEquals(1000, callSuperCalled(SuperCaller()));
  expectEquals(21, SuperCaller().callSuper());
  expectEquals(321, callChained(MixinChain()));
  expectEquals(1000, callCrossLibrary(CrossLibrarySuperCaller()));
  expectEquals(21, CrossLibrarySuperCaller().callSuper());

  // TODO(dart2wasm): Compare strings once String is a Dart object.
  print(callToString(Verbose())); // verbose
}
