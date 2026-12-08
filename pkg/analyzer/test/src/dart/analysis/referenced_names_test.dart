// Copyright (c) 2016, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/dart/analysis/referenced_names.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../diagnostics/parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ComputeReferencedNamesTest);
    defineReflectiveTests(ComputeSubtypedNamesTest);
  });
}

@reflectiveTest
class ComputeReferencedNamesTest extends ParserDiagnosticsTest {
  test_analyzerDiagnosticExpectation_ignoredByDefault() {
    var names = _computeReferencedNames(r'''
void f() {
  '// [diag.foo]';
}
''');
    expect(names, unorderedEquals(['void']));
  }

  test_analyzerDiagnosticExpectation_included() {
    var names = _computeReferencedNames(r'''
void f() {
  '// [diag.foo]';
}
''', includeAnalyzerDiagnosticExpectations: true);
    expect(names, unorderedEquals(['foo', 'void']));
  }

  test_cascadeName_lexicalShadowing() {
    var names = _computeReferencedNames('''
f(A a, m, p) {
  a..m(m)..p;
}
''');
    expect(names, unorderedEquals(['A', 'm', 'p']));
  }

  test_cascadePropertyAssignmentTarget() {
    var names = _computeReferencedNames('''
f(A a) {
  a..foo = 0;
  a..bar += 1;
  a..baz ??= 2;
}
''');
    expect(names, unorderedEquals(['A', 'foo', 'bar', '+', 'baz']));
  }

  test_class_constructor() {
    var names = _computeReferencedNames('''
class U {
  U.named(A a, B b) {
    C c = null;
  }
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_class_constructor_invocation() {
    var names = _computeReferencedNames('''
f() {
  const A.foo();
}
''');
    expect(names, unorderedEquals(['A', 'foo']));
  }

  test_class_constructor_invocation_prefixed() {
    var names = _computeReferencedNames('''
import 'a.dart' as p;

f() {
  const p.A();
}
''');
    expect(names, unorderedEquals(['A']));
  }

  test_class_constructor_parameters() {
    var names = _computeReferencedNames('''
class U {
  U(A a) {
    a;
    b;
  }
}
''');
    expect(names, unorderedEquals(['A', 'b']));
  }

  test_class_constructor_superFormalParameter() {
    var names = _computeReferencedNames('''
class A {
  A({x});
}
class B extends A {
  B({super.x});
}
''');
    expect(names, unorderedEquals(['x']));
  }

  test_class_extends_sameName_importPrefix() {
    var names = _computeReferencedNames('''
import 'a.dart' as p;
class A extends p.A {}
''');
    expect(names, unorderedEquals(['A']));
  }

  test_class_field() {
    var names = _computeReferencedNames('''
class U {
  A f = new B();
}
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_class_getter() {
    var names = _computeReferencedNames('''
class U {
  A get a => new B();
}
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_class_members() {
    var names = _computeReferencedNames('''
class U {
  int a;
  int get b;
  set c(_) {}
  m(D d) {
    a;
    b;
    c = 1;
    m();
  }
}
''');
    expect(names, unorderedEquals(['int', 'D']));
  }

  test_class_members_dontHideDotShorthand() {
    var names = _computeReferencedNames('''
class U {
  int a;
  m() {}
  f() {
    g(.a);
    g(.m());
  }
}
''');
    expect(names, unorderedEquals(['int', 'g', 'a', 'm']));
  }

  test_class_members_dontHideQualified() {
    var names = _computeReferencedNames('''
class U {
  int a;
  int get b;
  set c(_) {}
  m(D d) {
    d.a;
    d.b;
    d.c;
  }
}
''');
    expect(names, unorderedEquals(['int', 'D', 'a', 'b', 'c']));
  }

  test_class_method() {
    var names = _computeReferencedNames('''
class U {
  A m(B p) {
    C v = 0;
  }
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_class_method_localVariables() {
    var names = _computeReferencedNames('''
class U {
  A m() {
    B b = null;
    b;
    {
      C c = null;
      b;
      c;
    }
    d;
  }
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'd']));
  }

  test_class_method_parameters() {
    var names = _computeReferencedNames('''
class U {
  m(A a) {
    a;
    b;
  }
}
''');
    expect(names, unorderedEquals(['A', 'b']));
  }

  test_class_method_parameters_dontHideNamedExpressionName() {
    var names = _computeReferencedNames('''
main() {
  var p;
  new C(p: p);
}
''');
    expect(names, unorderedEquals(['C', 'p']));
  }

  test_class_method_typeParameters() {
    var names = _computeReferencedNames('''
class U {
  A m<T>(B b, T t) {
    C c = 0;
  }
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_class_setter() {
    var names = _computeReferencedNames('''
class U {
  set a(A a) {
    B b = null;
  }
}
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_class_typeParameters() {
    var names = _computeReferencedNames('''
class U<T> {
  T f = new A<T>();
}
''');
    expect(names, unorderedEquals(['A']));
  }

  test_combinatorName() {
    var names = _computeReferencedNames('''
import 'a.dart' show A hide B;
//                     ^^^^
// [diag.multipleCombinators] At most one 'show' or 'hide' combinator can be used on an import or export directive.
export 'b.dart' show C hide D;
//                     ^^^^
// [diag.multipleCombinators] At most one 'show' or 'hide' combinator can be used on an import or export directive.
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'D']));
  }

  test_extensionType_typeParameters() {
    var names = _computeReferencedNames('''
extension type Z<T>(int it) {
  A m(B b, T t, Z z) {
    C c = 0;
  }
}
''');
    expect(names, unorderedEquals(['int', 'A', 'B', 'C']));
  }

  test_importPrefix_dontHideDotShorthand() {
    var names = _computeReferencedNames('''
import 'a.dart' as p;
import 'b.dart' as q;
import 'c.dart' as r;

f() {
  g(.p);
  g(.q());
  g(const .r());
}
''');
    expect(names, unorderedEquals(['g', 'p', 'q', 'r']));
  }

  test_instantiatedNames_importPrefix() {
    var names = _computeReferencedNames('''
import 'a.dart' as p1;
import 'b.dart' as p2;
main() {
  new p1.A();
  new p1.A.c1();
  new p1.B();
  new p2.C();
  new D();
  new D.c2();
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'D', 'c1', 'c2']));
  }

  test_localFunction() {
    var names = _computeReferencedNames('''
f(A a) {
  g(B b) {}
}
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_operator_binary() {
    var names = _computeReferencedNames('''
f(A a, A b) {
  a + b;
  a < b;
  a >>> b;
}
''');
    expect(names, unorderedEquals(['A', '+', '<', '>>>']));
  }

  test_operator_binary_equality() {
    var names = _computeReferencedNames('''
f(A a, A b) {
  a != b;
}
''');
    expect(names, unorderedEquals(['A', '==']));
  }

  test_operator_compoundAssignment_property() {
    var names = _computeReferencedNames('''
f(A a) {
  a.foo += 1;
  a.foo -= 1;
}
''');
    expect(names, unorderedEquals(['A', '+', '-', 'foo']));
  }

  test_operator_compoundAssignment_unqualifiedName() {
    var names = _computeReferencedNames('''
f(A a) {
  var x = a;
  x += 1;
  x -= 1;
}
''');
    expect(names, unorderedEquals(['A', '+', '-']));
  }

  test_operator_incrementOrDecrement() {
    var names = _computeReferencedNames('''
f(A a) {
  var x = a;
  x++;
  --x;
  a.foo++;
  --a.foo;
}
''');
    expect(names, unorderedEquals(['A', '+', '-', 'foo']));
  }

  test_operator_index_assignmentTarget() {
    var names = _computeReferencedNames('''
f(A a) {
  a[0] = 1;
}
''');
    expect(names, unorderedEquals(['A', '[]=']));
  }

  test_operator_index_assignmentTarget_cascade() {
    var names = _computeReferencedNames('''
f(A a) {
  a..[0] = 1;
}
''');
    expect(names, unorderedEquals(['A', '[]=']));
  }

  test_operator_index_assignmentTarget_cascade_hasRead() {
    var names = _computeReferencedNames('''
f(A a) {
  a..[0] ??= 1;
}
''');
    expect(names, unorderedEquals(['A', '[]', '[]=']));
  }

  test_operator_index_assignmentTarget_hasRead() {
    var names = _computeReferencedNames('''
f(A a) {
  a[0] += 1;
  a[1]++;
}
''');
    expect(names, unorderedEquals(['A', '+', '[]', '[]=']));
  }

  test_operator_index_read() {
    var names = _computeReferencedNames('''
f(A a) {
  a[0];
}
''');
    expect(names, unorderedEquals(['A', '[]']));
  }

  test_operator_index_read_cascade() {
    var names = _computeReferencedNames('''
f(A a) {
  a..[0];
}
''');
    expect(names, unorderedEquals(['A', '[]']));
  }

  test_operator_relationalPattern() {
    var names = _computeReferencedNames('''
f(A a) {
  if (a case < 0) {}
  if (a case >= 0) {}
  if (a case == 0) {}
}
''');
    expect(names, unorderedEquals(['A', '<', '>=', '==']));
  }

  test_operator_relationalPattern_equality() {
    var names = _computeReferencedNames('''
f(A a) {
  if (a case != 0) {}
}
''');
    expect(names, unorderedEquals(['A', '==']));
  }

  test_operator_unary() {
    var names = _computeReferencedNames('''
f(A a) {
  -a;
  ~a;
}
''');
    expect(names, unorderedEquals(['A', '-', '~']));
  }

  test_patternField_objectPattern_explicitName() {
    var names = _computeReferencedNames('''
f(Object? x) {
  if (x case A(foo: 0)) {}
}
''');
    expect(names, unorderedEquals(['Object', 'A', 'foo']));
  }

  test_patternField_objectPattern_implicitName() {
    var names = _computeReferencedNames('''
f(Object? x) {
  if (x case A(: var foo)) {}
}
''');
    expect(names, unorderedEquals(['Object', 'A', 'foo']));
  }

  test_patternField_objectPattern_nested() {
    var names = _computeReferencedNames('''
f(Object? x) {
  if (x case A(foo: B(bar: 0))) {}
}
''');
    expect(names, unorderedEquals(['Object', 'A', 'B', 'foo', 'bar']));
  }

  test_patternField_recordPattern_named() {
    var names = _computeReferencedNames('''
f(Object? x) {
  if (x case (foo: 0)) {}
}
''');
    expect(names, unorderedEquals(['Object', 'foo']));
  }

  test_superToSubs_importPrefix() {
    var names = _computeReferencedNames('''
import 'a.dart' as p1;
import 'b.dart' as p2;
class U extends p1.A with p2.B implements p2.C {}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_topLevelVariable() {
    var names = _computeReferencedNames('''
A v = new B(c);
''');
    expect(names, unorderedEquals(['A', 'B', 'c']));
  }

  test_topLevelVariable_multiple() {
    var names = _computeReferencedNames('''
A v1 = new B(c), v2 = new D<E>(f);
''');
    expect(names, unorderedEquals(['A', 'B', 'c', 'D', 'E', 'f']));
  }

  test_unit_classTypeAlias() {
    var names = _computeReferencedNames('''
class U = A with B implements C;
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_unit_classTypeAlias_typeParameters() {
    var names = _computeReferencedNames('''
class U<T1, T2 extends D> = A<T1> with B<T2> implements C<T1, T2>;
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'D']));
  }

  test_unit_extension() {
    var names = _computeReferencedNames('''
extension E on int {}
f() {
  E;
}
''');
    expect(names, unorderedEquals(['int']));
  }

  test_unit_function() {
    var names = _computeReferencedNames('''
A f(B b) {
  C c = 0;
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_unit_function_doc() {
    var names = _computeReferencedNames('''
/**
 * Documentation [C.d] reference.
 */
A f(B b) {}
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'd']));
  }

  test_unit_function_doc_prefixed() {
    var names = _computeReferencedNames('''
import 'a.dart' as p;
/// [p.C.d]
A f(B b) {}
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'd']));
  }

  test_unit_function_doc_typeArguments() {
    var names = _computeReferencedNames('''
import 'a.dart' as p;
/// [C<D>.e<p.F>]
A f(B b) {}
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'D', 'e', 'F']));
  }

  test_unit_function_dontHideQualified() {
    var names = _computeReferencedNames('''
class U {
  int a;
  int get b;
  set c(_) {}
  m(D d) {
    d.a;
    d.b;
    d.c;
  }
}
''');
    expect(names, unorderedEquals(['int', 'D', 'a', 'b', 'c']));
  }

  test_unit_function_localFunction_parameter() {
    var names = _computeReferencedNames('''
A f() {
  B g(x) {
    x;
    return null;
  }
  return null;
}
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_unit_function_localFunctions() {
    var names = _computeReferencedNames('''
A f() {
  B b = null;
  C g() {}
  g();
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_unit_function_localsDontHideDotShorthand() {
    var names = _computeReferencedNames('''
f() {
  var u = 0;
  var v = 0;
  var w = 0;
  g(.u);
  g(.v());
  g(const .w());
}
''');
    expect(names, unorderedEquals(['g', 'u', 'v', 'w']));
  }

  test_unit_function_localsDontHideQualified() {
    var names = _computeReferencedNames('''
f(A a, B b) {
  var v = 0;
  a.v;
  a.b;
}
''');
    expect(names, unorderedEquals(['A', 'B', 'v', 'b']));
  }

  test_unit_function_localVariables() {
    var names = _computeReferencedNames('''
A f() {
  B b = null;
  b;
  {
    C c = null;
    b;
    c;
  }
  d;
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'd']));
  }

  test_unit_function_parameters() {
    var names = _computeReferencedNames('''
A f(B b) {
  C c = 0;
  b;
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_unit_function_parameters_dontHideDotShorthand() {
    var names = _computeReferencedNames('''
f(u, v) {
  g(.u);
  g(.v());
}
''');
    expect(names, unorderedEquals(['g', 'u', 'v']));
  }

  test_unit_function_parameters_dontHideQualified() {
    var names = _computeReferencedNames('''
f(x, C Function() g) {
  g().x;
}
''');
    expect(names, unorderedEquals(['C', 'x']));
  }

  test_unit_function_typeParameters() {
    var names = _computeReferencedNames('''
A f<T>(B b, T t) {
  C c = 0;
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_unit_functionTypeAlias() {
    var names = _computeReferencedNames('''
// %before-language-feature: remove-old-function-syntax
typedef A F(B B, C c(D d));
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'D']));
  }

  test_unit_functionTypeAlias_typeParameters() {
    var names = _computeReferencedNames('''
// %before-language-feature: remove-old-function-syntax
typedef A F<T>(B b, T t);
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_unit_getter() {
    var names = _computeReferencedNames('''
A get aaa {
  return new B();
}
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_unit_getter_recoveryFormalParameters() {
    var names = _computeReferencedNames('''
A get aaa(B b) => b;
//       ^
// [diag.getterWithParameters] Getters must be declared without a parameter list.
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_unit_setter() {
    var names = _computeReferencedNames('''
set aaa(A a) {
  B b = null;
}
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  test_unit_setter_parameter() {
    var names = _computeReferencedNames('''
set aaa(A a) {
  a;
}
''');
    expect(names, unorderedEquals(['A']));
  }

  test_unit_topLevelDeclarations() {
    var names = _computeReferencedNames('''
class L1 {}
class L2 = A with B implements C;
A L3() => null;
typedef L4 = A Function(B b);
A get L5 => null;
set L6(_) {}
A L7, L8;
main() {
  L1;
  L2;
  L3;
  L4;
  L5;
  L6;
  L7;
  L8;
}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  test_unit_topLevelDeclarations_dontHideDotShorthand() {
    var names = _computeReferencedNames('''
class L1 {}
L2() {}
var L3;
f() {
  g(.L1);
  g(.L2());
  g(.L3);
}
''');
    expect(names, unorderedEquals(['g', 'L1', 'L2', 'L3']));
  }

  Set<String> _computeReferencedNames(
    String code, {
    bool includeAnalyzerDiagnosticExpectations = false,
  }) {
    var parseResult = parseTestCodeWithDiagnostics(code);
    var unit = parseResult.unit;
    return computeReferencedNames(
      unit,
      includeAnalyzerDiagnosticExpectations:
          includeAnalyzerDiagnosticExpectations,
    );
  }
}

@reflectiveTest
class ComputeSubtypedNamesTest extends ParserDiagnosticsTest {
  void test_classDeclaration() {
    var names = _computeSubtypedNames('''
import 'lib.dart';
class X extends A {}
class Y extends A with B {}
class Z implements A, B, C {}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  void test_classTypeAlias() {
    var names = _computeSubtypedNames('''
import 'lib.dart';
class X = A with B implements C, D, E;
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'D', 'E']));
  }

  void test_extensionTypeDeclaration() {
    var names = _computeSubtypedNames('''
extension type E1(X it) implements A {}
extension type E2(X it) implements B {}
''');
    expect(names, unorderedEquals(['A', 'B']));
  }

  void test_mixinDeclaration() {
    var names = _computeSubtypedNames('''
import 'lib.dart';
mixin M on A, B implements C, D {}
''');
    expect(names, unorderedEquals(['A', 'B', 'C', 'D']));
  }

  void test_prefixed() {
    var names = _computeSubtypedNames('''
import 'lib.dart' as p;
class X extends p.A with p.B implements p.C {}
''');
    expect(names, unorderedEquals(['A', 'B', 'C']));
  }

  void test_typeArguments() {
    var names = _computeSubtypedNames('''
import 'lib.dart';
class X extends A<B> {}
''');
    expect(names, unorderedEquals(['A']));
  }

  Set<String> _computeSubtypedNames(String code) {
    var parseResult = parseTestCodeWithDiagnostics(code);
    var unit = parseResult.unit;
    return computeSubtypedNames(unit);
  }
}
