// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(OldFunctionSyntaxBulkTest);
    defineReflectiveTests(OldFunctionTypedefTest);
    defineReflectiveTests(OldFunctionTypedParameterTest);
    defineReflectiveTests(PreferGenericFunctionTypeAliasesBulkTest);
    defineReflectiveTests(PreferGenericFunctionTypeAliasesTest);
    defineReflectiveTests(UseFunctionTypeSyntaxForParametersBulkTest);
    defineReflectiveTests(UseFunctionTypeSyntaxForParametersTest);
  });
}

bool _isOldFunctionTypedef(Diagnostic diagnostic) {
  return diagnostic.diagnosticCode == diag.oldFunctionTypedef;
}

bool _isOldFunctionTypedParameter(Diagnostic diagnostic) {
  return diagnostic.diagnosticCode == diag.oldFunctionTypedParameter;
}

@reflectiveTest
class OldFunctionSyntaxBulkTest extends BulkFixProcessorTest {
  @override
  List<Feature> get experimentalFeatures => [
    ...super.experimentalFeatures,
    Feature.remove_old_function_syntax,
  ];

  Future<void> test_singleFile() async {
    await resolveTestCode('''
typedef int F(String s);
typedef void G(int f(String s));
void f(int g(String s), h(x)) {}
void g(int f(String h(bool b))) {}
''');
    await assertHasFix('''
typedef F = int Function(String s);
typedef G = void Function(int Function(String s) f);
void f(int Function(String s) g, Function(dynamic x) h) {}
void g(int Function(String Function(bool b) h) f) {}
''');
  }
}

@reflectiveTest
class OldFunctionTypedefTest extends FixProcessorForBuiltInDiagnosticTest {
  @override
  List<Feature> get experimentalFeatures => [
    ...super.experimentalFeatures,
    Feature.remove_old_function_syntax,
  ];

  @override
  FixKind get kind => DartFixKind.convertToGenericFunctionSyntax;

  Future<void> test_fieldFormalParameter() async {
    await resolveTestCode('''
typedef void F(this.x);
''');
    await assertNoFix(filter: _isOldFunctionTypedef);
  }

  Future<void> test_final() async {
    await resolveTestCode('''
typedef void F(final int x);
''');
    await assertHasFix('''
typedef F = void Function(int x);
''', filter: _isOldFunctionTypedef);
  }

  Future<void> test_final_noType() async {
    await resolveTestCode('''
typedef void F(final x);
''');
    await assertHasFix('''
typedef F = void Function(dynamic x);
''', filter: _isOldFunctionTypedef);
  }

  Future<void> test_missingParameter() async {
    await resolveTestCode('''
typedef void F(int x,,);
''');
    await assertNoFix(filter: _isOldFunctionTypedef);
  }

  Future<void> test_nested() async {
    await resolveTestCode('''
typedef void F(int f(String s));
''');
    await assertHasFix('''
typedef F = void Function(int Function(String s) f);
''', filter: _isOldFunctionTypedef);
  }

  Future<void> test_nested_inner() async {
    await resolveTestCode('''
typedef void F(int f(String s));
''');
    await assertHasFix('''
typedef void F(int Function(String s) f);
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_noParameterTypes() async {
    await resolveTestCode('''
typedef F(x, [y]);
''');
    await assertHasFix('''
typedef F = Function(dynamic x, [dynamic y]);
''');
  }

  Future<void> test_noReturnType() async {
    await resolveTestCode('''
typedef F(int x);
''');
    await assertHasFix('''
typedef F = Function(int x);
''');
  }

  Future<void> test_returnType() async {
    await resolveTestCode('''
typedef int F(String s);
''');
    await assertHasFix('''
typedef F = int Function(String s);
''');
  }

  Future<void> test_typeParameters() async {
    await resolveTestCode('''
typedef T F<T>(T t);
''');
    await assertHasFix('''
typedef F<T> = T Function(T t);
''');
  }

  Future<void> test_var() async {
    await resolveTestCode('''
typedef void F(var x);
''');
    await assertHasFix('''
typedef F = void Function(dynamic x);
''', filter: _isOldFunctionTypedef);
  }
}

@reflectiveTest
class OldFunctionTypedParameterTest
    extends FixProcessorForBuiltInDiagnosticTest {
  @override
  List<Feature> get experimentalFeatures => [
    ...super.experimentalFeatures,
    Feature.remove_old_function_syntax,
  ];

  @override
  FixKind get kind => DartFixKind.convertToGenericFunctionSyntax;

  Future<void> test_anonymousFunction() async {
    await resolveTestCode('''
var f = (int g(String s)) {};
''');
    await assertHasFix('''
var f = (int Function(String s) g) {};
''');
  }

  Future<void> test_constructor() async {
    await resolveTestCode('''
class A {
  A(int f(String s));
}
''');
    await assertHasFix('''
class A {
  A(int Function(String s) f);
}
''');
  }

  Future<void> test_constructor_extensionType() async {
    await resolveTestCode('''
extension type A(int it) {
  A.named(int f(String s)) : it = 0;
}
''');
    await assertHasFix('''
extension type A(int it) {
  A.named(int Function(String s) f) : it = 0;
}
''');
  }

  Future<void> test_constructor_factory() async {
    await resolveTestCode('''
class A {
  factory A(int f(String s)) => throw 0;
}
''');
    await assertHasFix('''
class A {
  factory A(int Function(String s) f) => throw 0;
}
''');
  }

  Future<void> test_covariant() async {
    await resolveTestCode('''
class A {
  void foo(covariant int f(String s)) {}
}
''');
    await assertHasFix('''
class A {
  void foo(covariant int Function(String s) f) {}
}
''');
  }

  Future<void> test_declaring_final() async {
    await resolveTestCode('''
class A(final int f(String s));
''');
    await assertHasFix('''
class A(final int Function(String s) f);
''');
  }

  Future<void> test_declaring_final_typeParameters() async {
    await resolveTestCode('''
class A(final T f<T>(T t));
''');
    await assertHasFix('''
class A(final T Function<T>(T t) f);
''');
  }

  Future<void> test_declaring_var() async {
    await resolveTestCode('''
class A(var int f(String s));
''');
    await assertHasFix('''
class A(var int Function(String s) f);
''');
  }

  Future<void> test_fieldFormalParameter() async {
    await resolveTestCode('''
class A {
  final Function f;
  A(int this.f(String s));
}
''');
    await assertHasFix('''
class A {
  final Function f;
  A(int Function(String s) this.f);
}
''');
  }

  Future<void> test_fieldFormalParameter_final() async {
    await resolveTestCode('''
class A {
  final Function f;
  A(final this.f());
}
''');
    await assertHasFix('''
class A {
  final Function f;
  A(Function() this.f);
}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_fieldFormalParameter_noType() async {
    await resolveTestCode('''
class A {
  final Function f;
  A(this.f());
}
''');
    await assertHasFix('''
class A {
  final Function f;
  A(Function() this.f);
}
''');
  }

  Future<void> test_fieldFormalParameter_nullable() async {
    await resolveTestCode('''
class A {
  final Function? f;
  A(this.f()?);
}
''');
    await assertHasFix('''
class A {
  final Function? f;
  A(Function()? this.f);
}
''');
  }

  Future<void> test_fieldFormalParameter_primaryConstructor() async {
    await resolveTestCode('''
class A(this.f()) {
  final Function f;
}
''');
    await assertHasFix('''
class A(Function() this.f) {
  final Function f;
}
''');
  }

  Future<void> test_fieldFormalParameter_typeParameters() async {
    await resolveTestCode('''
class A {
  final Function f;
  A(T this.f<T>(T t));
}
''');
    await assertHasFix('''
class A {
  final Function f;
  A(T Function<T>(T t) this.f);
}
''');
  }

  Future<void> test_localFunction() async {
    await resolveTestCode('''
void f() {
  void g(int h(String s)) {}
}
''');
    await assertHasFix('''
void f() {
  void g(int Function(String s) h) {}
}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_method() async {
    await resolveTestCode('''
class A {
  void foo(int f(String s)) {}
}
''');
    await assertHasFix('''
class A {
  void foo(int Function(String s) f) {}
}
''');
  }

  Future<void> test_method_enum() async {
    await resolveTestCode('''
enum E {
  v;
  void foo(int f(String s)) {}
}
''');
    await assertHasFix('''
enum E {
  v;
  void foo(int Function(String s) f) {}
}
''');
  }

  Future<void> test_method_extension() async {
    await resolveTestCode('''
extension E on int {
  void foo(int f(String s)) {}
}
''');
    await assertHasFix('''
extension E on int {
  void foo(int Function(String s) f) {}
}
''');
  }

  Future<void> test_method_extensionType() async {
    await resolveTestCode('''
extension type A(int it) {
  void foo(int f(String s)) {}
}
''');
    await assertHasFix('''
extension type A(int it) {
  void foo(int Function(String s) f) {}
}
''');
  }

  Future<void> test_method_mixin() async {
    await resolveTestCode('''
mixin M {
  void foo(int f(String s)) {}
}
''');
    await assertHasFix('''
mixin M {
  void foo(int Function(String s) f) {}
}
''');
  }

  Future<void> test_method_typeParameters() async {
    await resolveTestCode('''
class A {
  void foo(T f<T>(T t)) {}
}
''');
    await assertHasFix('''
class A {
  void foo(T Function<T>(T t) f) {}
}
''');
  }

  Future<void> test_nested() async {
    await resolveTestCode('''
void foo(int f(String g(bool b))) {}
''');
    await assertHasFix('''
void foo(int Function(String Function(bool b) g) f) {}
''', filter: (diagnostic) => _isOldFunctionTypedParameterAt(diagnostic, 'f('));
  }

  Future<void> test_nested_fieldFormalParameter() async {
    await resolveTestCode('''
class A {
  Object? x;
  A(void f(this.x));
}
''');
    await assertNoFix(filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_nested_final() async {
    await resolveTestCode('''
void foo(void f(final int x)) {}
''');
    await assertHasFix('''
void foo(void Function(int x) f) {}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_nested_final_comment() async {
    await resolveTestCode('''
void foo(void f(final /* c */ int x)) {}
''');
    await assertHasFix('''
void foo(void Function(/* c */ int x) f) {}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_nested_final_functionTyped() async {
    await resolveTestCode('''
void foo(void f(final int g())) {}
''');
    await assertHasFix('''
void foo(void Function(int Function() g) f) {}
''', filter: (diagnostic) => _isOldFunctionTypedParameterAt(diagnostic, 'f('));
  }

  Future<void> test_nested_final_required() async {
    await resolveTestCode('''
void foo(void f({required final x})) {}
''');
    await assertHasFix('''
void foo(void Function({required dynamic x}) f) {}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_nested_inner() async {
    await resolveTestCode('''
void foo(int f(String g(bool b))) {}
''');
    await assertHasFix('''
void foo(int f(String Function(bool b) g)) {}
''', filter: (diagnostic) => _isOldFunctionTypedParameterAt(diagnostic, 'g('));
  }

  Future<void> test_nested_missingParameter() async {
    await resolveTestCode('''
void foo(void f(int x,,)) {}
''');
    await assertNoFix(filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_nested_missingParameter_optionalNamed() async {
    await resolveTestCode('''
void foo(void f({})) {}
''');
    await assertNoFix(filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_nested_missingParameter_optionalPositional() async {
    await resolveTestCode('''
void foo(void f([])) {}
''');
    await assertNoFix(filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_nested_noParameterTypes() async {
    await resolveTestCode('''
void foo(f(g(x))) {}
''');
    await assertHasFix('''
void foo(Function(Function(dynamic x) g) f) {}
''', filter: (diagnostic) => _isOldFunctionTypedParameterAt(diagnostic, 'f('));
  }

  Future<void> test_nested_superFormalParameter() async {
    await resolveTestCode('''
class A {
  A(Object? x);
}

class B extends A {
  B(void f(super.x));
}
''');
    await assertNoFix(filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_nested_var() async {
    await resolveTestCode('''
void foo(void f(var x)) {}
''');
    await assertHasFix('''
void foo(void Function(dynamic x) f) {}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_noParameterTypes() async {
    await resolveTestCode('''
void foo(int f(x, String y)) {}
''');
    await assertHasFix('''
void foo(int Function(dynamic x, String y) f) {}
''');
  }

  Future<void> test_noParameterTypes_optionalNamed() async {
    await resolveTestCode('''
void foo(int f({required x, y})) {}
''');
    await assertHasFix('''
void foo(int Function({required dynamic x, dynamic y}) f) {}
''');
  }

  Future<void> test_noParameterTypes_optionalPositional() async {
    await resolveTestCode('''
void foo(int f([x])) {}
''');
    await assertHasFix('''
void foo(int Function([dynamic x]) f) {}
''');
  }

  Future<void> test_primaryConstructor() async {
    await resolveTestCode('''
class A(int f(String s));
''');
    await assertHasFix('''
class A(int Function(String s) f);
''');
  }

  Future<void> test_primaryConstructor_enum() async {
    await resolveTestCode('''
enum E(int f(String s)) {
  v(_length);
}

int _length(String s) => s.length;
''');
    await assertHasFix('''
enum E(int Function(String s) f) {
  v(_length);
}

int _length(String s) => s.length;
''');
  }

  Future<void> test_representation_extensionType() async {
    await resolveTestCode('''
extension type A(int f(String s)) {}
''');
    await assertHasFix('''
extension type A(int Function(String s) f) {}
''');
  }

  Future<void> test_setter() async {
    await resolveTestCode('''
set foo(int f(String s)) {}
''');
    await assertHasFix('''
set foo(int Function(String s) f) {}
''');
  }

  Future<void> test_superFormalParameter() async {
    await resolveTestCode('''
class A {
  A(int Function(String s) f);
}

class B extends A {
  B(int super.f(String s));
}
''');
    await assertHasFix('''
class A {
  A(int Function(String s) f);
}

class B extends A {
  B(int Function(String s) super.f);
}
''');
  }

  Future<void> test_superFormalParameter_final() async {
    await resolveTestCode('''
class A {
  A(Function() f);
}

class B extends A {
  B(final super.f());
}
''');
    await assertHasFix('''
class A {
  A(Function() f);
}

class B extends A {
  B(Function() super.f);
}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_superFormalParameter_primaryConstructor() async {
    await resolveTestCode('''
class A {
  A(Function() f);
}

class B(super.f()) extends A;
''');
    await assertHasFix('''
class A {
  A(Function() f);
}

class B(Function() super.f) extends A;
''');
  }

  Future<void> test_superFormalParameter_typeParameters() async {
    await resolveTestCode('''
class A {
  A(T Function<T>(T t) f);
}

class B extends A {
  B(T super.f<T>(T t));
}
''');
    await assertHasFix('''
class A {
  A(T Function<T>(T t) f);
}

class B extends A {
  B(T Function<T>(T t) super.f);
}
''');
  }

  Future<void> test_topLevelFunction() async {
    await resolveTestCode('''
void foo(int f(String s)) {}
''');
    await assertHasFix('''
void foo(int Function(String s) f) {}
''');
  }

  Future<void> test_topLevelFunction_const() async {
    await resolveTestCode('''
void foo(const f()) {}
''');
    await assertHasFix('''
void foo(Function() f) {}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_topLevelFunction_final() async {
    await resolveTestCode('''
void foo(final f()) {}
''');
    await assertHasFix('''
void foo(Function() f) {}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_topLevelFunction_final_typeParameters() async {
    await resolveTestCode('''
void foo(final f<T>(T t)) {}
''');
    await assertHasFix('''
void foo(Function<T>(T t) f) {}
''', filter: _isOldFunctionTypedParameter);
  }

  Future<void> test_topLevelFunction_noReturnType() async {
    await resolveTestCode('''
void foo(f()) {}
''');
    await assertHasFix('''
void foo(Function() f) {}
''');
  }

  Future<void> test_topLevelFunction_nullable() async {
    await resolveTestCode('''
void foo(int f(String s)?) {}
''');
    await assertHasFix('''
void foo(int Function(String s)? f) {}
''');
  }

  Future<void> test_topLevelFunction_optionalNamed() async {
    await resolveTestCode('''
void foo({int f(String s)?}) {}
''');
    await assertHasFix('''
void foo({int Function(String s)? f}) {}
''');
  }

  Future<void> test_topLevelFunction_optionalNamed_required() async {
    await resolveTestCode('''
void foo({required int f(String s)}) {}
''');
    await assertHasFix('''
void foo({required int Function(String s) f}) {}
''');
  }

  Future<void> test_topLevelFunction_optionalPositional_defaultValue() async {
    await resolveTestCode('''
void foo([int f(String s)? = null]) {}
''');
    await assertHasFix('''
void foo([int Function(String s)? f = null]) {}
''');
  }

  Future<void> test_topLevelFunction_typeParameters() async {
    await resolveTestCode('''
void foo(T f<T>(T t)) {}
''');
    await assertHasFix('''
void foo(T Function<T>(T t) f) {}
''');
  }

  Future<void> test_topLevelFunction_var() async {
    await resolveTestCode('''
void foo(var f()) {}
''');
    await assertHasFix('''
void foo(Function() f) {}
''', filter: _isOldFunctionTypedParameter);
  }

  bool _isOldFunctionTypedParameterAt(Diagnostic diagnostic, String search) {
    return _isOldFunctionTypedParameter(diagnostic) &&
        diagnostic.offset == testCode.indexOf(search);
  }
}

@reflectiveTest
class PreferGenericFunctionTypeAliasesBulkTest extends BulkFixProcessorTest {
  @override
  String get lintCode => LintNames.prefer_generic_function_type_aliases;

  Future<void> test_singleFile() async {
    await parseTestCode('''
typedef String F(int x);
typedef F2<P, R>(P x);
''');
    await assertHasFix('''
typedef F = String Function(int x);
typedef F2<P, R> = Function(P x);
''', isParse: true);
  }
}

@reflectiveTest
class PreferGenericFunctionTypeAliasesTest
    extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.convertToGenericFunctionSyntax;

  @override
  String get lintCode => LintNames.prefer_generic_function_type_aliases;

  Future<void> test_functionTypeAlias_nested() async {
    await resolveTestCode('''
// @dart = 3.14
typedef void F(int f(String s));
''');
    await assertHasFix('''
// @dart = 3.14
typedef F = void Function(int Function(String s) f);
''');
  }

  Future<void> test_functionTypeAlias_noParameterTypes() async {
    await resolveTestCode('''
// @dart = 3.14
typedef String F(x);
''');
    await assertHasFix('''
// @dart = 3.14
typedef F = String Function(dynamic x);
''');
  }

  Future<void> test_functionTypeAlias_noReturnType_noTypeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
typedef String F(int x);
''');
    await assertHasFix('''
// @dart = 3.14
typedef F = String Function(int x);
''');
  }

  Future<void> test_functionTypeAlias_noReturnType_typeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
typedef F<P, R>(P x);
''');
    await assertHasFix('''
// @dart = 3.14
typedef F<P, R> = Function(P x);
''');
  }

  Future<void> test_functionTypeAlias_returnType_noTypeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
typedef String F(int x);
''');
    await assertHasFix('''
// @dart = 3.14
typedef F = String Function(int x);
''');
  }

  Future<void> test_functionTypeAlias_returnType_typeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
typedef R F<P, R>(P x);
''');
    await assertHasFix('''
// @dart = 3.14
typedef F<P, R> = R Function(P x);
''');
  }
}

@reflectiveTest
class UseFunctionTypeSyntaxForParametersBulkTest extends BulkFixProcessorTest {
  @override
  String get lintCode => LintNames.use_function_type_syntax_for_parameters;

  Future<void> test_singleFile() async {
    await parseTestCode('''
g(String f(int x), int h()) {}
''');
    await assertHasFix('''
g(String Function(int x) f, int Function() h) {}
''', isParse: true);
  }

  Future<void> test_singleFile_declaring() async {
    await parseTestCode('''
class E(final int f(String s), var g(int x)) {}
''');
    await assertHasFix('''
class E(final int Function(String s) f, var Function(int x) g) {}
''', isParse: true);
  }

  Future<void> test_singleFile_nested() async {
    await parseTestCode('''
g(String f(int h())) {}
''');
    await assertHasFix('''
g(String Function(int Function() h) f) {}
''', isParse: true);
  }
}

@reflectiveTest
class UseFunctionTypeSyntaxForParametersTest
    extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.convertToGenericFunctionSyntax;

  @override
  String get lintCode => LintNames.use_function_type_syntax_for_parameters;

  Future<void> test_functionTypedParameter_declaring_annotation() async {
    await resolveTestCode('''
// @dart = 3.14
class E(@deprecated final int ^f(String s)) {}
''');
    await assertHasFix('''
// @dart = 3.14
class E(@deprecated final int Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_defaultValue() async {
    await resolveTestCode('''
// @dart = 3.14
int id(String s) => 0;
class E({final int ^f(String s) = id}) {}
''');
    await assertHasFix('''
// @dart = 3.14
int id(String s) => 0;
class E({final int Function(String s) f = id}) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_docComment() async {
    await resolveTestCode('''
// @dart = 3.14
class E(
  /// The callback.
  final int ^f(String s),
) {}
''');
    await assertHasFix('''
// @dart = 3.14
class E(
  /// The callback.
  final int Function(String s) f,
) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_enum() async {
    await resolveTestCode('''
// @dart = 3.14
int id(String s) => 0;
enum E(final int ^f(String s)) {
  a(id);
}
''');
    await assertHasFix('''
// @dart = 3.14
int id(String s) => 0;
enum E(final int Function(String s) f) {
  a(id);
}
''');
  }

  Future<void>
  test_functionTypedParameter_declaring_extensionType_final() async {
    await resolveTestCode('''
// @dart = 3.14
extension type E(final int ^f(String s)) {}
''');
    await assertHasFix('''
// @dart = 3.14
extension type E(final int Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_extensionType_var() async {
    // `var` is illegal on a representation field. The field stays final.
    await resolveTestCode('''
extension type E(var int ^f(String s)) {}
''');
    await assertHasFix('''
extension type E(int Function(String s) f) {}
''', filter: (diagnostic) => '${diagnostic.diagnosticCode}' == lintCode);
  }

  Future<void> test_functionTypedParameter_declaring_final() async {
    await resolveTestCode('''
// @dart = 3.14
class E(final int ^f(String s)) {}
''');
    await assertHasFix('''
// @dart = 3.14
class E(final int Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_nullable() async {
    await resolveTestCode('''
// @dart = 3.14
class E(final int ^f(String s)?) {}
''');
    await assertHasFix('''
// @dart = 3.14
class E(final int Function(String s)? f) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_requiredNamed() async {
    await resolveTestCode('''
// @dart = 3.14
class E({required final int ^f(String s)}) {}
''');
    await assertHasFix('''
// @dart = 3.14
class E({required final int Function(String s) f}) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_typeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
class E(final void ^f<T>(T t)) {}
''');
    await assertHasFix('''
// @dart = 3.14
class E(final void Function<T>(T t) f) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_var() async {
    await resolveTestCode('''
// @dart = 3.14
class E(var ^f(String s)) {}
''');
    await assertHasFix('''
// @dart = 3.14
class E(var Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_declaring_varWithReturnType() async {
    await resolveTestCode('''
// @dart = 3.14
class E(var int ^f(String s)) {}
''');
    await assertHasFix('''
// @dart = 3.14
class E(var int Function(String s) f) {}
''');
  }

  Future<void> test_functionTypedParameter_fieldFormal() async {
    await resolveTestCode('''
// @dart = 3.14
class C {
  String Function(int) f;
  C(String this.f(int x));
}
''');
    await assertHasFix('''
// @dart = 3.14
class C {
  String Function(int) f;
  C(String Function(int x) this.f);
}
''');
  }

  Future<void> test_functionTypedParameter_fieldFormal_final() async {
    await resolveTestCode('''
class C {
  String Function(int) f;
  C(final String this.f(int x));
}
''');
    await assertHasFix('''
class C {
  String Function(int) f;
  C(String Function(int x) this.f);
}
''', filter: (diagnostic) => '${diagnostic.diagnosticCode}' == lintCode);
  }

  Future<void> test_functionTypedParameter_nested() async {
    await resolveTestCode('''
g(String ^f(int h())) {}
''');
    await assertHasFix(
      '''
g(String Function(int Function() h) f) {}
''',
      filter: (diagnostic) =>
          '${diagnostic.diagnosticCode}' == lintCode &&
          diagnostic.offset == testCode.indexOf('String'),
    );
  }

  Future<void> test_functionTypedParameter_noParameterTypes() async {
    await resolveTestCode('''
// @dart = 3.14
g(String f(x)) {}
''');
    await assertHasFix('''
// @dart = 3.14
g(String Function(dynamic x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_nullable() async {
    await resolveTestCode('''
// @dart = 3.14
g(List<String> f()?) {}
''');
    await assertHasFix('''
// @dart = 3.14
g(List<String> Function()? f) {}
''');
  }

  Future<void> test_functionTypedParameter_ordinaryMethod_final() async {
    await resolveTestCode('''
class C {
  void m(final int ^f(String s)) {}
}
''');
    await assertHasFix('''
class C {
  void m(int Function(String s) f) {}
}
''', filter: (diagnostic) => '${diagnostic.diagnosticCode}' == lintCode);
  }

  Future<void> test_functionTypedParameter_primaryConstructor() async {
    await resolveTestCode('''
// @dart = 3.14
class C(String ^f(int x)) {}
''');
    await assertHasFix('''
// @dart = 3.14
class C(String Function(int x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_requiredNamed() async {
    await resolveTestCode('''
// @dart = 3.14
g({required List<Object?> f()}) {}
''');
    await assertHasFix('''
// @dart = 3.14
g({required List<Object?> Function() f}) {}
''');
  }

  Future<void> test_functionTypedParameter_returnType() async {
    await resolveTestCode('''
// @dart = 3.14
g(String f(int x)) {}
''');
    await assertHasFix('''
// @dart = 3.14
g(String Function(int x) f) {}
''');
  }

  Future<void> test_functionTypedParameter_superParameter() async {
    await resolveTestCode('''
// @dart = 3.14
class C {
  C(String Function(int x) f);
}
class D extends C {
  D(String super.f(int x));
}
''');
    await assertHasFix('''
// @dart = 3.14
class C {
  C(String Function(int x) f);
}
class D extends C {
  D(String Function(int x) super.f);
}
''');
  }

  Future<void> test_functionTypedParameter_superParameter_final() async {
    await resolveTestCode('''
class C {
  C(String Function(int x) f);
}
class D extends C {
  D(final String super.f(int x));
}
''');
    await assertHasFix('''
class C {
  C(String Function(int x) f);
}
class D extends C {
  D(String Function(int x) super.f);
}
''', filter: (diagnostic) => '${diagnostic.diagnosticCode}' == lintCode);
  }

  Future<void> test_typeParameters() async {
    await resolveTestCode('''
// @dart = 3.14
void f(void a<E>()) {}
''');
    await assertHasFix('''
// @dart = 3.14
void f(void Function<E>() a) {}
''');
  }
}
