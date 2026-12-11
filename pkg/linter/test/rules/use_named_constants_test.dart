// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UseNamedConstantsTest);
  });
}

@reflectiveTest
class UseNamedConstantsTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.use_named_constants;

  test_annotation_argument() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A();
  static const a = A();
}

class B {
  const B(A a);
}

@B([!A()!])
void f() {}
''');
  }

  test_annotation_constantOfSupertype() async {
    await assertNoDiagnostics(r'''
class A {
  final int x;
  const A(this.x);
  static const Object zero = A(0);
}

@A(0)
void f() {}
''');
  }

  test_annotation_constantOfSupertype_typeArgument() async {
    await assertNoDiagnostics(r'''
class A<T> {
  final T x;
  const A(this.x);
  static const A<num> zero = A<int>(0);
}

@A(0)
@A<int>(0)
void f() {}
''');
  }

  test_annotation_enclosingField() async {
    await assertNoDiagnostics(r'''
class A {
  const A();
  static const a = A();
  static final f = (@A() int v) => v;
}
''');
  }

  /// The annotation of a local variable is not in the variable, so the
  /// nearest enclosing variable is the field.
  test_annotation_enclosingField_annotatedLocalVariable() async {
    await assertNoDiagnostics(r'''
class A {
  const A();
  static const a = A();
  static final f = () {
    @A()
    final x = 0;
    return x;
  };
}
''');
  }

  test_annotation_enclosingField_localVariable() async {
    await assertDiagnostics(
      r'''
class A {
  const A();
  static const a = A();
  static final f = () {
    final g = (@A() int v) => v;
    return g;
  };
}
''',
      [lint(87, 3, correctionContains: "'A.a'")],
    );
  }

  test_annotation_enclosingField_otherClass() async {
    await assertDiagnostics(
      r'''
class A {
  const A();
  static const a = A();
}

class B {
  static final f = (@A() int v) => v;
}
''',
      [lint(81, 3, correctionContains: "'A.a'")],
    );
  }

  test_annotation_extensionType() async {
    await assertDiagnosticsFromMarkup(r'''
extension type const E(int it) {
  static const zero = E(0);
}

@[!E(0)!]
void f() {}
''');
  }

  test_annotation_inaccessibleConstant() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A();
  static const _a = A();
}
''');
    await assertNoDiagnostics(r'''
import 'a.dart';

@A()
void f() {}
''');
  }

  test_annotation_inferredTypeArguments() async {
    await assertDiagnosticsFromMarkup(r'''
class A<T> {
  final T x;
  const A(this.x);
  static const zero = A(0);
}

@[!A(0)!]
void f() {}
''');
  }

  test_annotation_matchingConstant() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A();
  static const a = A();
}

@[!A()!]
void f() {}
''');
  }

  test_annotation_namedConstructor() async {
    await assertDiagnostics(
      r'''
class A {
  const A.named(int value);
  static const zero = A.named(0);
}

@A.named(0)
void f() {}
''',
      [lint(76, 10, correctionContains: "'A.zero'")],
    );
  }

  test_annotation_noArguments() async {
    await assertDiagnostics(
      r'''
class A {
  const A.named();
  static const a = A.named();
}

@A.named
void f() {}
''',
      [error(diag.noAnnotationConstructorArguments, 62, 8)],
    );
  }

  test_annotation_notConstructor() async {
    await assertNoDiagnostics(r'''
class A {
  const A();
  static const a = A();
}

@A.a
void f() {}
''');
  }

  test_annotation_notMatchingConstant() async {
    await assertNoDiagnostics(r'''
class A {
  const A(this.x);
  final int x;
  static const zero = A(0);
}

@A(1)
void f() {}
''');
  }

  test_annotation_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A(int value);
  static const zero = A(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

@p.A(0)
void f() {}
''',
      [lint(24, 6, correctionContains: "'p.A.zero'")],
    );
  }

  test_annotation_redirectingFactory() async {
    await assertDiagnostics(
      r'''
@A.b()
void f() {}
class A {
  const A();
  const factory A.b() = B;
  static const A named = B();
}
class B extends A {
  const B();
}
''',
      [lint(1, 5, correctionContains: "'A.named'")],
    );
  }

  test_annotation_typeAlias() async {
    await assertDiagnostics(
      r'''
typedef B = A;

@B(0)
void f() {}

class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(17, 4, correctionContains: "'B.zero'")],
    );
  }

  test_annotation_typeArguments() async {
    await assertDiagnostics(
      r'''
@A<int>(0)
void f() {}

class A<T> {
  const A(int value);
  static const zero = A<int>(0);
}
''',
      [lint(1, 9, correctionContains: "'A.zero'")],
    );
  }

  test_annotation_unknownConstant_list() async {
    await assertNoDiagnostics(r'''
class A {
  final List<int> v;
  const A(this.v);
  static const a = A([if (bool.fromEnvironment('dart.library.js_interop')) 1]);
}

@A([])
void f() {}
''');
  }

  test_annotation_unknownValue() async {
    await assertDiagnostics(
      r'''
int nonConst = 0;

class A {
  const A(int x);
  static const int bad = nonConst;
}

@A(nonConst)
void f() {}
''',
      [
        error(diag.constInitializedWithNonConstantValue, 72, 8),
        error(diag.constWithNonConstantArgument, 88, 8),
      ],
    );
  }

  test_annotation_unknownValue_environment() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A(bool.fromEnvironment('dart.library.js_interop'));
}

@A(bool.fromEnvironment('dart.library.js_util'))
void f() {}
''');
  }

  test_annotation_unknownValue_environment_emptyConstant() async {
    await assertNoDiagnostics(r'''
class A {
  final List<int> v;
  const A(this.v);
  static const empty = A([]);
}

@A([if (bool.fromEnvironment('dart.library.js_interop')) 1])
void f() {}
''');
  }

  test_constantOfDynamicType() async {
    await assertNoDiagnostics(r'''
void f() {
  const A a = A(0);
  a;
}
class A {
  final int x;
  const A(this.x);
  static const dynamic zero = A(0);
}
''');
  }

  test_constantOfNullableType() async {
    await assertNoDiagnostics(r'''
void f() {
  const A a = A(0);
  a;
}
class A {
  final int x;
  const A(this.x);
  static const A? zero = A(0);
}
''');
  }

  test_constantOfSubtype_extensionType() async {
    await assertNoDiagnostics(r'''
void f() {
  var l = [const A(0)];
  l.add(A(1));
}
extension type const A(int i) {
  static const B zero = B(0);
}
extension type const B(int i) implements A {}
''');
  }

  test_constantOfSubtype_redirectingFactory() async {
    await assertNoDiagnostics(r'''
void f() {
  var l = [const A.b()];
  l.add(A());
}
class A {
  const A();
  const factory A.b() = B;
  static const B zero = B();
}
class B extends A {
  const B();
}
''');
  }

  test_constantOfSupertype() async {
    await assertNoDiagnostics(r'''
void f() {
  const A a = A(0);
  a;
}
class A {
  final int x;
  const A(this.x);
  static const Object zero = A(0);
}
''');
  }

  test_constantOfSupertype_beforeMatching() async {
    await assertNoDiagnostics(r'''
void f() {
  const A a = A(0);
  a;
}
class A {
  final int x;
  const A(this.x);
  static const Object zero = A(0);
  static const A zero2 = A(0);
}
''');
  }

  test_constantOfSupertype_dotShorthand() async {
    await assertNoDiagnostics(r'''
void f() {
  const A a = .new(0);
  a;
}
class A {
  final int x;
  const A(this.x);
  static const Object zero = A(0);
}
''');
  }

  test_constantOfSupertype_typeArgument() async {
    await assertNoDiagnostics(r'''
void f() {
  const A<int> a = A(0);
  a;
}
class A<T> {
  final T x;
  const A(this.x);
  static const A<Object?> zero = A<int>(0);
}
''');
  }

  test_constantOfSupertype_unknownValue_beforeMatching() async {
    await assertNoDiagnostics(r'''
const items = [if (bool.fromEnvironment('dart.library.js_interop')) 1];
Object f() => const A([...items]);
class A {
  final List<int> xs;
  const A(this.xs);
  static const Object platform = A(items);
  static const A empty = A([]);
}
''');
  }

  test_constantOfTypeAlias() async {
    await assertDiagnostics(
      r'''
void f() {
  const A a = A(0);
  a;
}
class A {
  final int x;
  const A(this.x);
  static const B zero = A(0);
}
typedef B = A;
''',
      [lint(25, 4, correctionContains: "'A.zero'")],
    );
  }

  /// https://github.com/dart-lang/linter/issues/4201
  test_constantPattern_ifCase() async {
    await assertDiagnosticsFromMarkup(r'''
class A {
  const A(this.value);
  final int value;

  static const zero = A(0);
}

void f(A a) {
  if (a case const [!A(0)!]) {}
}
''');
  }

  /// https://github.com/dart-lang/linter/issues/4201
  test_constantPattern_switch() async {
    await assertDiagnostics(
      r'''
class A {
  const A(this.value);
  final int value;

  static const zero = A(0);
  static const one = A(1);
}

void f(A a) {
  switch (a) {
    case const A(1):
  }
}
''',
      [lint(155, 4, correctionContains: "'A.one'")],
    );
  }

  test_dotShorthand() async {
    await assertDiagnostics(
      r'''
void f() {
  const A a = .new(0);
}
class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(25, 7, correctionContains: "'.zero'")],
    );
  }

  test_dotShorthand_const() async {
    await assertDiagnostics(
      r'''
void f() {
  A a = const .new(0);
}
class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(19, 13, correctionContains: "'.zero'")],
    );
  }

  test_dotShorthand_named() async {
    await assertDiagnostics(
      r'''
void f() {
  A a = const .named(0);
  a;
}
class A {
  const A.named(int value);
  static const zero = A.named(0);
}
''',
      [lint(19, 15, correctionContains: "'.zero'")],
    );
  }

  test_duplicate_inDefinition() async {
    await assertNoDiagnostics(r'''
class A {
  const A(int value);
  static const zero = A(0);
  static const zeroAgain = A(0);
}
''');
  }

  test_extensionType() async {
    await assertDiagnostics(
      r'''
void f() {
  const a = A(0);
}
extension type const A(int i) {
  static const zero = A(0);
}
''',
      [lint(23, 4, correctionContains: "'A.zero'")],
    );
  }

  test_extensionType_representationTypeConstant() async {
    await assertNoDiagnostics(r'''
void f() {
  const A a = A(0);
  a;
}
extension type const A(int i) {
  static const int zero = 0;
}
''');
  }

  test_extensionType_representationTypeConstant_dotShorthand() async {
    await assertNoDiagnostics(r'''
void f() {
  const A a = .new(0);
  a;
}
extension type const A(int i) {
  static const int zero = 0;
}
''');
  }

  test_inaccessibleConstant_laterMatches() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A();
  static const _a = A();
  static const a = A();
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart';
const x = A();
''',
      [lint(27, 3, correctionContains: "'A.a'")],
    );
  }

  test_invalidConstant_otherMatches() async {
    await assertDiagnostics(
      r'''
int nonConst = 0;

class A {
  const A(int value);
  static const A bad = A(nonConst);
  static const zero = A(0);
}

const x = A(0);
''',
      [
        error(diag.constInitializedWithNonConstantValue, 76, 8),
        error(diag.constWithNonConstantArgument, 76, 8),
        lint(128, 4, correctionContains: "'A.zero'"),
      ],
    );
  }

  test_knownValue_nested() async {
    await assertDiagnostics(
      r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A((A([1]), {'a': {2}}, x: true));
}

const x = A((A([1]), {'a': {2}}, x: true));
''',
      [lint(121, 32, correctionContains: "'A.a'")],
    );
  }

  test_namedConstructor() async {
    await assertDiagnostics(
      r'''
void f() {
  const a = A.named(0);
}
class A {
  const A.named(int value);
  static const zero = A.named(0);
}
''',
      [lint(23, 10, correctionContains: "'A.zero'")],
    );
  }

  test_namedConstructor_explicitConst() async {
    await assertDiagnostics(
      r'''
void f() {
  const A.named(0);
}
class A {
  const A.named(int value);
  static const zero = A.named(0);
}
''',
      [lint(13, 16, correctionContains: "'A.zero'")],
    );
  }

  test_namedConstructor_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A.named(int value);
  static const zero = A.named(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

void f() {
  const p.A.named(0);
}
''',
      [lint(36, 18, correctionContains: "'p.A.zero'")],
    );
  }

  test_notConst() async {
    await assertDiagnostics(
      r'''
class C {
  final int i;
  const C(this.i) : assert(i >= 0);
  static const broken = C(-1);
}

void f() {
  C(1);
  C c = .new(1);
  c;
}
''',
      [error(diag.constEvalThrowsException, 85, 5)],
    );
  }

  test_nullArgument() async {
    await assertDiagnostics(
      r'''
class A {
  final Null x;
  const A(this.x);
  static const a = A(null);
}
const x = A(null);
''',
      [lint(85, 7)],
    );
  }

  test_prefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A(int value);
  static const zero = A(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

void f() {
  const a = p.A(0);
}
''',
      [lint(46, 6, correctionContains: "'p.A.zero'")],
    );
  }

  test_prefixed_typeAlias_generic() async {
    newFile('$testPackageLibPath/a.dart', r'''
typedef B<T> = A<T>;

class A<T> {
  const A(int value);
  static const zero = A<int>(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

void f() {
  const a = p.B<int>(0);
}
''',
      [lint(46, 11, correctionContains: "'p.B.zero'")],
    );
  }

  test_prefixed_typeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  const A(int value);
  static const zero = A<int>(0);
}
''');
    await assertDiagnostics(
      r'''
import 'a.dart' as p;

void f() {
  const a = p.A<int>(0);
}
''',
      [lint(46, 11, correctionContains: "'p.A.zero'")],
    );
  }

  test_reconstructed_sameAsPrivateName() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  [!const A(1)!];
}
class A {
  const A(int value);
  // ignore: unused_field
  static const _zero = A(0);
}
''');
  }

  test_reconstructed_sameAsPublicName_explicitConst() async {
    await assertDiagnostics(
      r'''
void f() {
  const A(0);
}
class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(13, 10, correctionContains: "'A.zero'")],
    );
  }

  test_reconstructed_sameAsPublicName_implicitConst() async {
    await assertDiagnosticsFromMarkup(r'''
void f() {
  const a = [!A(0)!];
}
class A {
  const A(int value);
  static const zero = A(0);
}
''');
  }

  test_sharedValues_matching() async {
    await assertDiagnostics(
      r'''
const leaf = [1];

class A {
  final Object x;
  const A(this.x);
  static const a = A([leaf, leaf]);
}

const x = A([leaf, leaf]);
''',
      [lint(115, 15, correctionContains: "'A.a'")],
    );
  }

  test_typeAlias() async {
    await assertDiagnostics(
      r'''
typedef B = A;

void f() {
  const a = B(0);
}
class A {
  const A(int value);
  static const zero = A(0);
}
''',
      [lint(39, 4, correctionContains: "'B.zero'")],
    );
  }

  test_typeAlias_generic() async {
    await assertDiagnostics(
      r'''
typedef B<T> = A<T>;

void f() {
  const a = B<int>(0);
}
class A<T> {
  const A(int value);
  static const zero = A<int>(0);
}
''',
      [lint(45, 9, correctionContains: "'B.zero'")],
    );
  }

  test_unknownConstant_beforeMatching() async {
    await assertDiagnostics(
      r'''
class A {
  final bool v;
  const A(this.v);
  static const platform = A(bool.fromEnvironment('dart.library.js_interop'));
  static const off = A(false);
}

const x = A(false);
''',
      [lint(167, 8, correctionContains: "'A.off'")],
    );
  }

  test_unknownConstant_conditional() async {
    await assertNoDiagnostics(r'''
class A {
  const A();
  static const a = bool.fromEnvironment('dart.library.js_interop') ? A() : B();
}

class B extends A {
  const B();
}

const x = A();
''');
  }

  /// A later equal constant isn't a safer match.
  test_unknownConstant_laterMatches() async {
    await assertNoDiagnostics(r'''
class A {
  final List<int> v;
  const A(this.v);
  static const a = A([if (bool.fromEnvironment('dart.library.js_interop')) 1]);
  static const empty = A([]);
}

const x = A([]);
''');
  }

  test_unknownConstant_list() async {
    await assertNoDiagnostics(r'''
class A {
  final List<int> v;
  const A(this.v);
  static const a = A([if (bool.fromEnvironment('dart.library.js_interop')) 1]);
}

const x = A([]);
''');
  }

  test_unknownConstant_spread() async {
    await assertNoDiagnostics(r'''
const items = [if (bool.fromEnvironment('dart.library.js_interop')) 1];

class A {
  final List<int> xs;
  const A(this.xs);
  static const platform = A(items);
  static const empty = A([]);
}

const x = A([...items]);
''');
  }

  test_unknownValue() async {
    await assertDiagnostics(
      r'''
int nonConst = 0;

class A {
  const A(int x);
  static const int bad = nonConst;
}

void f() {
  const A(nonConst);
}
''',
      [
        error(diag.constInitializedWithNonConstantValue, 72, 8),
        error(diag.constWithNonConstantArgument, 106, 8),
      ],
    );
  }

  test_unknownValue_environment() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A(bool.fromEnvironment('dart.library.js_interop'));
}

const x = A(bool.fromEnvironment('dart.library.js_util'));
''');
  }

  test_unknownValue_environment_emptyConstant() async {
    await assertNoDiagnostics(r'''
class A {
  final List<int> v;
  const A(this.v);
  static const empty = A([]);
}

const x = A([if (bool.fromEnvironment('dart.library.js_interop')) 1]);
''');
  }

  test_unknownValue_environment_list() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A([bool.fromEnvironment('dart.library.js_interop')]);
}

const x = A([bool.fromEnvironment('dart.library.js_util')]);
''');
  }

  test_unknownValue_environment_map() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A({0: bool.fromEnvironment('dart.library.js_interop')});
}

const x = A({0: bool.fromEnvironment('dart.library.js_util')});
''');
  }

  test_unknownValue_environment_map_emptyConstant() async {
    await assertNoDiagnostics(r'''
class A {
  final Map<int, int> v;
  const A(this.v);
  static const empty = A({});
}

const x = A({if (bool.fromEnvironment('dart.library.js_interop')) 1: 1});
''');
  }

  test_unknownValue_environment_mapKey() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A({bool.fromEnvironment('dart.library.js_interop'): 0});
}

const x = A({bool.fromEnvironment('dart.library.js_util'): 0});
''');
  }

  test_unknownValue_environment_nested() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A(A(bool.fromEnvironment('dart.library.js_interop')));
}

const x = A(A(bool.fromEnvironment('dart.library.js_util')));
''');
  }

  test_unknownValue_environment_record() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A((bool.fromEnvironment('dart.library.js_interop'),));
}

const x = A((bool.fromEnvironment('dart.library.js_util'),));
''');
  }

  test_unknownValue_environment_recordNamed() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A((x: bool.fromEnvironment('dart.library.js_interop')));
}

const x = A((x: bool.fromEnvironment('dart.library.js_util')));
''');
  }

  /// Equal values that aren't fully known don't match, even when they are
  /// the same at run time.
  test_unknownValue_environment_sameVariable() async {
    await assertNoDiagnostics(r'''
const flag = bool.fromEnvironment('dart.library.js_interop');

class A {
  final bool x;
  const A(this.x);
  static const a = A(flag);
}

const x = A(flag);
''');
  }

  test_unknownValue_environment_set() async {
    await assertNoDiagnostics(r'''
class A {
  final Object value;
  const A(this.value);
  static const a = A({bool.fromEnvironment('dart.library.js_interop')});
}

const x = A({bool.fromEnvironment('dart.library.js_util')});
''');
  }

  test_unknownValue_environment_set_emptyConstant() async {
    await assertNoDiagnostics(r'''
class A {
  final Set<int> v;
  const A(this.v);
  static const empty = A({});
}

const x = A({if (bool.fromEnvironment('dart.library.js_interop')) 1});
''');
  }

  test_unknownValue_environment_sharedAfter() async {
    await assertNoDiagnostics(r'''
const leaf = [1];

class A {
  final List<Object> v;
  const A(this.v);
  static const a = A([leaf, leaf, bool.fromEnvironment('dart.library.js_interop')]);
}

const x = A([leaf, leaf, bool.fromEnvironment('dart.library.js_util')]);
''');
  }

  test_unknownValue_environment_sharedBefore() async {
    await assertNoDiagnostics(r'''
const leaf = [1];

class A {
  final List<Object> v;
  const A(this.v);
  static const a = A([bool.fromEnvironment('dart.library.js_interop'), leaf, leaf]);
}

const x = A([bool.fromEnvironment('dart.library.js_util'), leaf, leaf]);
''');
  }

  /// Objects are visited by identity: the unknown list is equal to the empty
  /// one.
  test_unknownValue_environment_sharedUnknownAndEmpty() async {
    await assertNoDiagnostics(r'''
class A {
  final List<Object> v;
  const A(this.v);
  static const bothEmpty = A([<int>[], <int>[]]);
}

const x = A([<int>[if (bool.fromEnvironment('dart.library.js_interop')) 1], <int>[]]);
''');
  }

  test_unknownValue_environment_superclassField() async {
    await assertNoDiagnostics(r'''
class B {
  final bool x;
  const B(this.x);
}

class A extends B {
  const A(super.x);
  static const a = A(bool.fromEnvironment('dart.library.js_interop'));
}

const x = A(bool.fromEnvironment('dart.library.js_util'));
''');
  }

  test_unresolvedArgument() async {
    await assertDiagnostics(
      r'''
class A {
  final int x;
  const A(this.x);
  static const a = A(undef1);
}
const x = A(undef2);
''',
      [
        error(diag.undefinedUnqualifiedNameReadNotFoundConstant, 65, 6),
        error(diag.undefinedUnqualifiedNameReadNotFoundConstant, 88, 6),
      ],
    );
  }

  test_unresolvedArgument_inConstant() async {
    await assertDiagnostics(
      r'''
class A {
  final Null x;
  const A(this.x);
  static const a = A(undef);
}
const x = A(null);
''',
      [error(diag.undefinedUnqualifiedNameReadNotFoundConstant, 66, 5)],
    );
  }

  test_unresolvedArgument_nullConstant() async {
    await assertDiagnostics(
      r'''
class A {
  final Null x;
  const A(this.x);
  static const a = A(null);
}
const x = A(undef);
''',
      [error(diag.undefinedUnqualifiedNameReadNotFoundConstant, 87, 5)],
    );
  }

  test_unresolvedTypeArgument() async {
    await assertDiagnostics(
      r'''
class A {
  final Object x;
  const A(this.x);
  static const a = A(List<Undef1>);
}
const x = A(List<Undef2>);
''',
      [
        error(diag.nonTypeAsTypeArgument, 73, 6),
        error(diag.nonTypeAsTypeArgument, 102, 6),
      ],
    );
  }

  test_usesNamed() async {
    await assertNoDiagnostics(r'''
void f() {
  A.zero;
}
class A {
  const A(int value);
  static const zero = A(0);
}
''');
  }
}
