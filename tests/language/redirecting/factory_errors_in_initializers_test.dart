// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Test that errors in redirecting factories are reported when the factories
// are used in initializers of variables without types. To infer these types,
// compilers might follow the redirections before the errors are found.

class Cycle<T> {
  factory Cycle.a() = Cycle<T>.b;
  //      ^
  // [cfe] Cyclic definition of factory 'Cycle.a'.
  //                  ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.RECURSIVE_CONSTRUCTOR_REDIRECT
  factory Cycle.b() = Cycle<T>.a;
  //      ^
  // [cfe] Cyclic definition of factory 'Cycle.b'.
  //                  ^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.RECURSIVE_CONSTRUCTOR_REDIRECT
  factory Cycle.toCycle() = Cycle<T>.a;
  factory Cycle.self() = Cycle<T>.self;
  //      ^
  // [cfe] Cyclic definition of factory 'Cycle.self'.
  //                     ^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.RECURSIVE_CONSTRUCTOR_REDIRECT
}

class ConstCycle<T> {
  const factory ConstCycle.a() = ConstCycle<T>.b;
  //            ^
  // [cfe] Cyclic definition of factory 'ConstCycle.a'.
  //                             ^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.RECURSIVE_CONSTRUCTOR_REDIRECT
  const factory ConstCycle.b() = ConstCycle<T>.a;
  //            ^
  // [cfe] Cyclic definition of factory 'ConstCycle.b'.
  //                             ^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.RECURSIVE_CONSTRUCTOR_REDIRECT
}

class Generic<T> {
  Generic();
  factory Generic.redirecting() = Generic<T>;
  factory Generic.wrongCount() = Generic<T, int>.redirecting;
  //                             ^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_NUMBER_OF_TYPE_ARGUMENTS
  // [cfe] Expected 1 type arguments.
  factory Generic.toWrongCount() = Generic<T>.wrongCount;
  factory Generic.wrongCountOfGenerative() = Generic<T, int>;
  //                                         ^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_NUMBER_OF_TYPE_ARGUMENTS
  // [cfe] Expected 1 type arguments.
}

class NotGeneric {
  NotGeneric();
  factory NotGeneric.redirecting() = NotGeneric;
  factory NotGeneric.wrongCount() = NotGeneric<int>.redirecting;
  //                                ^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.WRONG_NUMBER_OF_TYPE_ARGUMENTS
  // [cfe] Expected 0 type arguments.
}

var cycle = Cycle<int>.a();
var toCycle = Cycle<int>.toCycle();
var self = Cycle<int>.self();
const constCycle = ConstCycle<int>.a();
var wrongCount = Generic<int>.wrongCount();
var toWrongCount = Generic<int>.toWrongCount();
var wrongCountOfGenerative = Generic<int>.wrongCountOfGenerative();
var wrongCountNotGeneric = NotGeneric.wrongCount();

var tearOffCycle = Cycle<int>.a;
var tearOffWrongCount = Generic<int>.wrongCount;

void main() {
  Cycle<int>.a();
  ConstCycle<int>.a();
  Generic<int>.wrongCount();
  NotGeneric.wrongCount();
}
