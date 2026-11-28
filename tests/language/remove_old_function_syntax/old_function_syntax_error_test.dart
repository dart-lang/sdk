// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=remove-old-function-syntax

// The old syntax for function-typed parameters and function typedefs is an
// error when the `remove-old-function-syntax` feature is enabled.

typedef OldFunction(int x);
//      ^^^^^^^^^^^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPEDEF
// [cfe] The old syntax for function typedefs is no longer supported.

typedef int OldReturn(String s);
//          ^^^^^^^^^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPEDEF
// [cfe] The old syntax for function typedefs is no longer supported.

typedef T OldGeneric<T>(T t);
//        ^^^^^^^^^^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPEDEF
// [cfe] The old syntax for function typedefs is no longer supported.

typedef void OldNested(int f(String s));
//           ^^^^^^^^^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPEDEF
// [cfe] The old syntax for function typedefs is no longer supported.
//                         ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void topLevel(int f(String s)) {}
//                ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void noReturnType(f()) {}
//                ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void generic(T f<T>(T t)) {}
//             ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void nullable(int f(String s)?) {}
//                ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void optionalPositional([int f(String s)?]) {}
//                           ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void optionalNamed({int f(String s)?}) {}
//                      ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void requiredNamed({required int f(String s)}) {}
//                               ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

void nested(int f(String g(bool b))) {}
//              ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.
//                       ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

set setter(int f(String s)) {}
//             ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

class A {
  final Function? f;
  A(int this.f(String s));
  //         ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  A.generic(T this.f<T>(T t));
  //               ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  A.noReturnType(this.f());
  //                  ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  A.nullable(this.f()?);
  //              ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  factory A.factory(int f(String s)) => throw 0;
  //                    ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  void method(covariant int f(String s)) {}
  //                        ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  void genericMethod(T f<T>(T t)) {}
  //                   ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}

class B extends A {
  B(int super.f(String s));
  //          ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  B.generic(T super.f<T>(T t)) : super.generic();
  //                ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}

class C(final int f(String s));
//                ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

class D(var int f(String s));
//              ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

class E(this.f()) {
  //         ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
  final Function f;
}

class F(int super.f(String s)) extends A;
//                ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

class G(final T f<T>(T t));
//              ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.

enum EnumPrimary(int f(String s)) {
  //                 ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
  v(length),
}

enum EnumMembers {
  v;

  void method(int f(String s)) {}
  //              ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}

mixin M {
  void method(int f(String s)) {}
  //              ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}

extension Ext on int {
  void method(int f(String s)) {}
  //              ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}

extension type ET(int f(String s)) {}
//                    ^
// [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
// [cfe] The old syntax for function-typed parameters is no longer supported.
// [cfe] Primary constructors in extension types can't use function formal parameter syntax.

extension type ETMembers(int it) {
  void method(int f(String s)) {}
  //              ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  ETMembers.named(int f(String s)) : it = 0;
  //                  ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}

int length(String s) => s.length;

void main() {
  void local(int f(String s)) {}
  //             ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.

  var closure = (int f(String s)) {};
  //                 ^
  // [analyzer] SYNTACTIC_ERROR.OLD_FUNCTION_TYPED_PARAMETER
  // [cfe] The old syntax for function-typed parameters is no longer supported.
}
