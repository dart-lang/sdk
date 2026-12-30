// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Test dot shorthands that invoke a constructor with arguments that don't match
// its formal parameters.

class C<T> {
  final T value;

  const C.generative(this.value);
  const factory C.redirecting(T value) = C<T>.generative;
  const factory C.redirectingNamed({required T value}) = D<T>;
  factory C.nonRedirecting(T value) => C.generative(value);
}

class D<T> extends C<T> {
  const D({required T value}) : super.generative(value);
}

// This constructor can't be evaluated without an argument.
class WithInitializer {
  final int next;

  const WithInitializer.named(int value) : next = value + 1;
}

extension type const ET<T>(T value) {
  const factory ET.redirecting(T value) = ET<T>;
}

void main() {
  C<int> generative = .generative();
  //                             ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                              ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  C<int> generativeConst = const .generative();
  //                                        ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                         ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  C<int> generativeTooMany = .generative(0, 1);
  //                                    ^
  // [cfe] Too many positional arguments: 1 allowed, but 2 found.
  //                                        ^
  // [analyzer] COMPILE_TIME_ERROR.EXTRA_POSITIONAL_ARGUMENTS

  C<int> redirecting = .redirecting();
  //                               ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  C<int> redirectingConst = const .redirecting();
  //                                          ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                           ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  C<int> redirectingTooMany = .redirecting(0, 1);
  //                                      ^
  // [cfe] Too many positional arguments: 1 allowed, but 2 found.
  //                                          ^
  // [analyzer] COMPILE_TIME_ERROR.EXTRA_POSITIONAL_ARGUMENTS
  C<int> redirectingMissing = .redirectingNamed();
  //                           ^^^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.MISSING_REQUIRED_ARGUMENT
  //                                           ^
  // [cfe] Required named parameter 'value' must be provided.
  C<int> redirectingUndefined = .redirectingNamed(value: 0, other: 1);
  //                                                        ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_NAMED_PARAMETER
  // [cfe] No named parameter with the name 'other'.

  C<int> nonRedirecting = .nonRedirecting();
  //                                     ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                      ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS

  WithInitializer withInitializer = .named();
  //                                      ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                       ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  WithInitializer withInitializerConst = const .named();
  //                                     ^^^^^^^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.INVALID_CONSTANT
  //                                                 ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                                  ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  const WithInitializer withInitializerImplicitConst = .named();
  //                                                   ^^^^^^^^
  // [analyzer] COMPILE_TIME_ERROR.CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE
  // [analyzer] COMPILE_TIME_ERROR.INVALID_CONSTANT
  //                                                         ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                                          ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS

  ET<int> etGenerative = .new();
  //                         ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                          ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  ET<int> etGenerativeConst = const .new();
  //                                    ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                     ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  ET<int> etRedirecting = .redirecting();
  //                                  ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                   ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
  ET<int> etRedirectingConst = const .redirecting();
  //                                             ^
  // [cfe] Too few positional arguments: 1 required, 0 given.
  //                                              ^
  // [analyzer] COMPILE_TIME_ERROR.NOT_ENOUGH_POSITIONAL_ARGUMENTS
}
