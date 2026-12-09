// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NotEnoughPositionalArgumentsTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class NotEnoughPositionalArgumentsTest extends PubPackageResolutionTest {
  test_annotation_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A.named(int p);
}
@A.named()
//       ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'named', but 0 found.
void f() {
}
''');
  }

  test_annotation_withArgumentList() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int p);
}
@A()
// ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'A.new', but 0 found.
void f() {
}
''');
  }

  test_annotation_withoutArgumentList() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int p);
}
const a = A();
//          ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'A.new', but 0 found.
@a
void f() {
}
''');
  }

  test_constructorInvocation_const() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int p);
}
main() {
  const A();
//        ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'A.new', but 0 found.
}
''');
  }

  test_constructorInvocation_const_namedArgument_insteadOfRequiredPositional() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int p);
}
main() {
  const A(p: 0);
//        ^
// [diag.undefinedNamedParameter] The named parameter 'p' isn't defined.
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'A.new', but 0 found.
}
''');
  }

  test_constructorInvocation_missingArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C(int x, int y);
}
void f() {
  new C(;
//      ^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedToken] Expected to find ')'.
}
''');
  }

  test_constructorInvocation_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A.named(int x, int y, {int? n});
}

void f() {
  A.named(5, n: 1);
//         ^
// [diag.notEnoughPositionalArgumentsNamePlural] 2 positional arguments expected by 'named', but 1 found.
}
''');
  }

  test_constructorInvocation_positionalAndNamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int x, int y, {int? n});
}

void f() {
  A(5, n: 1);
//   ^
// [diag.notEnoughPositionalArgumentsNamePlural] 2 positional arguments expected by 'A.new', but 1 found.
}
''');
  }

  test_dotShorthandConstructorInvocation_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A.named(int x);
}
A f() => .named();
//              ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'named', but 0 found.
''');
  }

  test_dotShorthandConstructorInvocation_named_plural() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A.named(int x, int y);
}
A f() => .named(1);
//               ^
// [diag.notEnoughPositionalArgumentsNamePlural] 2 positional arguments expected by 'named', but 1 found.
''');
  }

  test_dotShorthandConstructorInvocation_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int x);
}
A f() => .new();
//            ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'new', but 0 found.
''');
  }

  test_dotShorthandMethodInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  static A make(int x) => throw 0;
}
A f() => .make();
//             ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'make', but 0 found.
''');
  }

  test_dotShorthandMethodInvocation_plural() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  static A make(int x, int y) => throw 0;
}
A f() => .make(1);
//              ^
// [diag.notEnoughPositionalArgumentsNamePlural] 2 positional arguments expected by 'make', but 1 found.
''');
  }

  test_enumConstant_withArgumentList() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v();
//  ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'E', but 0 found.
  const E(int a);
}
''');
  }

  test_enumConstant_withoutArgumentList() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
//^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'E', but 0 found.
  const E(int a);
}
''');
  }

  test_functionExpressionInvocation_getter() async {
    await resolveTestCodeWithDiagnostics('''
typedef Getter = Function(dynamic self);
Getter getter = (x) => x;
main() {
  getter();
//       ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'getter', but 0 found.
}''');
  }

  test_functionExpressionInvocation_plural() async {
    await resolveTestCodeWithDiagnostics('''
main() {
  (int x, int y) {} ();
//                   ^
// [diag.notEnoughPositionalArgumentsPlural] 2 positional arguments expected, but 0 found.
}''');
  }

  test_functionExpressionInvocation_singular() async {
    await resolveTestCodeWithDiagnostics('''
main() {
  (int x) {} ();
//            ^
// [diag.notEnoughPositionalArgumentsSingular] 1 positional argument expected, but 0 found.
}''');
  }

  test_methodInvocation_function() async {
    await resolveTestCodeWithDiagnostics('''
f(int a, String b) {}
main() {
  f();
//  ^
// [diag.notEnoughPositionalArgumentsNamePlural] 2 positional arguments expected by 'f', but 0 found.
}''');
  }

  test_redirectingConstructorInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int p);
  const A.named(int p) : this();
//                            ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'A.new', but 0 found.
}
''');
  }

  test_redirectingConstructorInvocation_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A.named(int p);
  const A(int p) : this.named();
//                            ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'named', but 0 found.
}
''');
  }

  test_superConstructorInvocation() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int p);
}
class B extends A {
  const B() : super();
//                  ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'A.new', but 0 found.
}
''');
  }

  test_superConstructorInvocation_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A.named(int p);
}
class B extends A {
  const B() : super.named();
//                        ^
// [diag.notEnoughPositionalArgumentsNameSingular] 1 positional argument expected by 'named', but 0 found.
}
''');
  }

  test_superConstructorInvocation_superParameter_optional() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int? a);
}

class B extends A {
  B([super.a]) : super();
}
''');
  }

  test_superConstructorInvocation_superParameter_required() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int a);
}

class B extends A {
  B(super.a) : super();
}
''');
  }
}
