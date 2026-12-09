// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=remove-old-function-syntax

// The old syntax for function-typed parameters is reported together with the
// errors for invalid `const`, `final`, and `var` modifiers, when the
// `remove-old-function-syntax` feature is enabled.

void constModifier(const f()) {}
//                 ^^^^^
// [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
// [cfe] Can't have modifier 'const' here.
//                       ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void finalModifier(final f()) {}
//                 ^^^^^
// [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
// [cfe] Can't have modifier 'final' here.
//                       ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void varModifier(var f()) {}
//               ^^^
// [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
// [cfe] Can't have modifier 'var' here.
//                   ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void finalModifierGeneric(final f<T>(T t)) {}
//                        ^^^^^
// [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
// [cfe] Can't have modifier 'final' here.
//                              ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

class A {
  final Function f;

  A(this.f);

  A.finalModifier(final this.f());
  //              ^^^^^
  // [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
  // [cfe] Can't have modifier 'final' here.
  //                         ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  A.varModifier(var this.f());
  //            ^^^
  // [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
  // [cfe] Can't have modifier 'var' here.
  //                     ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  A.finalModifierGeneric(final this.f<T>(T t));
  //                     ^^^^^
  // [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
  // [cfe] Can't have modifier 'final' here.
  //                                ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}

class B extends A {
  B.finalModifier(final super.f());
  //              ^^^^^
  // [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
  // [cfe] Can't have modifier 'final' here.
  //                          ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  B.varModifier(var super.f());
  //            ^^^
  // [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
  // [cfe] Can't have modifier 'var' here.
  //                      ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  B.finalModifierGeneric(final super.f<T>(T t));
  //                     ^^^^^
  // [analyzer] SYNTACTIC_ERROR.EXTRANEOUS_MODIFIER
  // [cfe] Can't have modifier 'final' here.
  //                                 ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}

class C(final this.f()) {
  //          ^^^^
  // [analyzer] SYNTACTIC_ERROR.INITIALIZING_DECLARING_PARAMETER
  // [cfe] Declaring parameters can't be initializing.
  //               ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
  final Function f;
  //             ^
  // [cfe] 'f' is already declared in this scope.
}

class D(var this.f()) {
  //        ^^^^
  // [analyzer] SYNTACTIC_ERROR.INITIALIZING_DECLARING_PARAMETER
  // [cfe] Declaring parameters can't be initializing.
  //             ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
  final Function f;
  //             ^
  // [cfe] 'f' is already declared in this scope.
}

class E(final super.f()) extends A;
//            ^^^^^
// [analyzer] SYNTACTIC_ERROR.SUPER_INITIALIZING_DECLARING_PARAMETER
// [cfe] Declaring parameters can't be super parameters.
//                  ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

class F(var super.f()) extends A;
//          ^^^^^
// [analyzer] SYNTACTIC_ERROR.SUPER_INITIALIZING_DECLARING_PARAMETER
// [cfe] Declaring parameters can't be super parameters.
//                ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void main() {}
