// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer_testing/package_config_file_builder.dart';
import 'package:analyzer_testing/utilities/utilities.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DeprecatedMemberUse_BlazeWorkspaceTest);
    defineReflectiveTests(DeprecatedMemberUse_GnWorkspaceTest);
    defineReflectiveTests(DeprecatedMemberUse_PackageBuildWorkspaceTest);
    defineReflectiveTests(DeprecatedMemberUse_PackageConfigWorkspaceTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class DeprecatedMemberUse_BlazeWorkspaceTest
    extends BlazeWorkspaceResolutionTest {
  String get aaaPackageRootPath => '$workspaceRootPath/aaa';

  test_dart() async {
    newFile('$workspaceRootPath/foo/bar/lib/a.dart', r'''
@deprecated
class A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:foo.bar/a.dart';

void f(A a) {}
//     ^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
''');
  }

  test_thirdPartyDart() async {
    newFile('$workspaceThirdPartyDartPath/aaa/lib/a.dart', r'''
@deprecated
class A {}
''');

    assertBlazeWorkspaceFor(testFile);

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {}
//     ^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
''');
  }
}

@reflectiveTest
class DeprecatedMemberUse_GnWorkspaceTest extends ContextResolutionTest {
  String get aaaPackageRootPath => '$workspaceRootPath/aaa';

  @override
  List<String> get collectionIncludedPaths => [workspaceRootPath];

  String get genPath => '$outPath/dartlang/gen';

  String get myPackageLibPath => '$myPackageRootPath/lib';

  String get myPackageRootPath => '$workspaceRootPath/my';

  Folder get outFolder => getFolder(outPath);

  String get outPath => '$workspaceRootPath/out/default';

  @override
  File get testFile => getFile('$myPackageLibPath/my.dart');

  String get workspaceRootPath => '/workspace';

  @override
  void setUp() {
    super.setUp();
    newFolder('$workspaceRootPath/.jiri_root');

    newFile('$workspaceRootPath/.fx-build-dir', '''
${outFolder.path}
''');

    newBuildGnFile(myPackageRootPath, '');
  }

  test_differentPackage() async {
    newBuildGnFile('$workspaceRootPath/aaa', '');

    var myPackageConfig = getFile('$genPath/my/my_package_config.json');
    _writeWorkspacePackagesFile(myPackageConfig, {
      'aaa': '$workspaceRootPath/aaa/lib',
      'my': myPackageLibPath,
    });

    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {}
//     ^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
''');
  }

  @override
  void verifyCreatedCollection() {
    super.verifyCreatedCollection();
    assertGnWorkspaceFor(testFile);
  }

  void _writeWorkspacePackagesFile(
    File file,
    Map<String, String> nameToLibPath,
  ) {
    var packages = nameToLibPath.entries.map(
      (entry) =>
          '''{
    "languageVersion": "2.2",
    "name": "${entry.key}",
    "packageUri": ".",
    "rootUri": "${toUriStr(entry.value)}"
  }''',
    );

    newFile(file.path, '''{
  "configVersion": 2,
  "packages": [ ${packages.join(', ')} ]
}''');
  }
}

@reflectiveTest
class DeprecatedMemberUse_PackageBuildWorkspaceTest
    extends PubPackageResolutionTest {
  String get aaaPackageRootPath => '$workspaceRootPath/aaa';

  String get testPackageGeneratedPath {
    return '$testPackageRootPath/.dart_tool/build/generated';
  }

  test_generated() async {
    writeTestPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'aaa', rootFolder: getFolder(aaaPackageRootPath)),
    );

    newPubspecYamlFile(testPackageRootPath, 'name: test');
    _newTestPackageGeneratedFile(
      packageName: 'aaa',
      pathInLib: 'a.dart',
      content: r'''
@deprecated
class A {}
''',
    );

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {}
//     ^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
''');
  }

  test_lib() async {
    writeTestPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'aaa', rootFolder: getFolder(aaaPackageRootPath)),
    );

    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}
''');

    newPubspecYamlFile(testPackageRootPath, 'name: test');
    _createTestPackageBuildMarker();

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {}
//     ^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
''');
  }

  @override
  void verifyCreatedCollection() {
    super.verifyCreatedCollection();
    assertPackageConfigWorkspaceFor(testFile);
  }

  void _createTestPackageBuildMarker() {
    newFolder(testPackageGeneratedPath);
  }

  void _newTestPackageGeneratedFile({
    required String packageName,
    required String pathInLib,
    required String content,
  }) {
    newFile('$testPackageGeneratedPath/$packageName/lib/$pathInLib', content);
  }
}

@reflectiveTest
class DeprecatedMemberUse_PackageConfigWorkspaceTest
    extends PubPackageResolutionTest {
  String get aaaPackageRootPath => '$workspaceRootPath/aaa';

  @override
  void setUp() {
    super.setUp();

    writeTestPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: 'aaa', rootFolder: getFolder(aaaPackageRootPath)),
    );
  }

  test_assignmentExpression_compound_deprecatedGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int get x => 0;

set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x += 2;
//^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_assignmentExpression_compound_deprecatedSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
int get x => 0;

@deprecated
set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x += 2;
//^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_assignmentExpression_ifNull_deprecatedGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  int? get x => null;
  set x(int? value) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.x ??= 0;
//  ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
  (a).x ??= 0;
//    ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
  a..x ??= 0;
//   ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_assignmentExpression_ifNull_deprecatedSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  int? get x => null;
  @deprecated
  set x(int? value) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.x ??= 0;
//  ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
  (a).x ??= 0;
//    ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
  a..x ??= 0;
//   ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_assignmentExpression_simple_deprecatedField_combinedSignature_covariance() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
abstract class A {
  set foo(covariant int _);
}

class B {
  @deprecated
  num foo = 0;
}

class C extends B implements A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(C c) {
  c.foo = 0;
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_assignmentExpression_simple_deprecatedGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int get x => 0;

set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x = 0;
}
''');
  }

  test_assignmentExpression_simple_deprecatedGetter_noSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int get x => 0;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x = 0;
//^
// [diag.undefinedUnqualifiedNameWriteGetterOnly] There's a getter 'x', but no setter.
}
''');
  }

  test_assignmentExpression_simple_deprecatedGetterSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x = 0;
//^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_assignmentExpression_simple_deprecatedSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
int get x => 0;

@deprecated
set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x = 0;
//^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_assignmentTarget_importPrefixed_deprecatedGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int get value => 0;

set value(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart' as prefix;

void f() {
  prefix.value = 0;
  prefix.value += 1;
//       ^^^^^
// [diag.deprecatedMemberUse] 'value' is deprecated and shouldn't be used.
  prefix.value++;
//       ^^^^^
// [diag.deprecatedMemberUse] 'value' is deprecated and shouldn't be used.
  ++prefix.value;
//         ^^^^^
// [diag.deprecatedMemberUse] 'value' is deprecated and shouldn't be used.
}
''');
  }

  test_assignmentTarget_importPrefixed_deprecatedSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
int get value => 0;

@deprecated
set value(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart' as prefix;

void f() {
  prefix.value = 0;
//       ^^^^^
// [diag.deprecatedMemberUse] 'value' is deprecated and shouldn't be used.
  prefix.value += 1;
//       ^^^^^
// [diag.deprecatedMemberUse] 'value' is deprecated and shouldn't be used.
  prefix.value++;
//       ^^^^^
// [diag.deprecatedMemberUse] 'value' is deprecated and shouldn't be used.
  ++prefix.value;
//         ^^^^^
// [diag.deprecatedMemberUse] 'value' is deprecated and shouldn't be used.
}
''');
  }

  test_call() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  call() {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a();
//^^^
// [diag.deprecatedMemberUse] 'call' is deprecated and shouldn't be used.
}
''');
  }

  test_class() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {}
//     ^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
''');
  }

  test_class_inDeprecatedFunctionTypeAlias() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
import 'package:aaa/a.dart';

@deprecated
typedef A T();
''');
  }

  test_class_inDeprecatedGenericTypeAlias() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@deprecated
typedef T = A Function();
''');
  }

  test_compoundAssignment() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A operator+(A a) { return a; }
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

f(A a, A b) {
  a += b;
//  ^^
// [diag.deprecatedMemberUse] '+' is deprecated and shouldn't be used.
}
''');
  }

  test_constructor_inAnnotation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class MyAnnotation {
  @deprecated
  const MyAnnotation();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@MyAnnotation()
// [diag.deprecatedMemberUse][column 2][length 12] 'MyAnnotation.new' is deprecated and shouldn't be used.
void g() {}
''');
  }

  test_deprecatedField_inObjectPattern_explicitName() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class C {
  @Deprecated('')
  final int foo = 0;
}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

int g(Object s) =>
  switch (s) {
    C(foo: var f) => f,
//    ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
    _ => 7,
  };
''');
  }

  test_deprecatedField_inObjectPattern_inferredName() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class C {
  @Deprecated('')
  final int foo = 0;
}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

int g(Object s) =>
  switch (s) {
    C(:var foo) => foo,
//         ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
    _ => 7,
  };
''');
  }

  test_dotShorthandConstructorInvocation_deprecatedClass_deprecatedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  @deprecated
  A();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.new());
//      ^^^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
//       ^^^
// [diag.deprecatedMemberUse] 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandConstructorInvocation_deprecatedClass_undeprecatedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  const A(int _);
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(const .new(0));
//            ^^^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandConstructorInvocation_deprecatedClass_undeprecatedNamedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  A.a();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.a());
//      ^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandConstructorInvocation_namedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A.named(int i) {}
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

f() {
  wantA(.named(1));
//       ^^^^^
// [diag.deprecatedMemberUse] 'A.named' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandConstructorInvocation_undeprecatedClass_deprecatedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.new());
//       ^^^
// [diag.deprecatedMemberUse] 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandConstructorTearOff_deprecatedClass() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}
A makeA() => A();
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

bool f() {
  return makeA() == .new;
//                  ^^^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandInvocation_deprecatedClass() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  static A m<T>(T _) => A();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.m<int>(0));
//      ^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandInvocation_deprecatedMethod() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  static A m() => A();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.m());
//       ^
// [diag.deprecatedMemberUse] 'm' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandInvocation_extensionConstructor_deprecatedClass() async {
    newAnalysisOptionsYamlFile(
      aaaPackageRootPath,
      analysisOptionsContent(experimentalFeatures: experimentalFeatures),
    );

    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}

extension E on A {
  factory named() => throw 0;
}

void useA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  useA(.named());
//     ^^^^^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandInvocation_extensionConstructor_deprecatedExtension() async {
    newAnalysisOptionsYamlFile(
      aaaPackageRootPath,
      analysisOptionsContent(experimentalFeatures: experimentalFeatures),
    );

    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {}

@deprecated
extension E on A {
  factory named() => throw 0;
}

void useA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  useA(.named());
}
''');
  }

  test_dotShorthandInvocation_extensionMember_deprecatedClass() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}

extension E on A {
  static A foo() => A();
  static A get bar => A();
}

void useA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  useA(.foo());
//     ^^^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandInvocation_extensionMember_deprecatedExtension() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {}

@deprecated
extension E on A {
  static A foo() => A();
  static A get bar => A();
}

void useA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  useA(.foo());
}
''');
  }

  test_dotShorthandPropertyAccess() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  static A get x => A();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.x);
//       ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandPropertyAccess_deprecatedClass() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  static A get x => A();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.x);
//      ^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandPropertyAccess_deprecatedClass_deprecatedGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@Deprecated('Use B instead')
class A {
  @Deprecated('Use y instead')
  static A get x => A();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.x);
//      ^^
// [diag.deprecatedMemberUseImplicitTypeWithMessage] The implicitly referenced type 'A' is deprecated and shouldn't be used. Use B instead.
//       ^
// [diag.deprecatedMemberUseWithMessage] 'x' is deprecated and shouldn't be used. Use y instead.
}
''');
  }

  test_dotShorthandPropertyAccess_deprecatedClass_samePackage() async {
    newFile('$testPackageLibPath/a.dart', r'''
@deprecated
class A {
  static A get x => A();
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';

void f() {
  wantA(.x);
}
''');
  }

  test_dotShorthandPropertyAccess_deprecatedEnum() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
enum A { x }
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.x);
//      ^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandPropertyAccess_deprecatedExtensionType() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
extension type A(int it) {
  static A get x => A(0);
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.x);
//      ^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandPropertyAccess_extensionMember_deprecatedClass() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}

extension E on A {
  static A foo() => A();
  static A get bar => A();
}

void useA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  useA(.bar);
//     ^^^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_dotShorthandPropertyAccess_extensionMember_deprecatedExtension() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {}

@deprecated
extension E on A {
  static A foo() => A();
  static A get bar => A();
}

void useA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  useA(.bar);
}
''');
  }

  test_dotShorthandPropertyAccess_recovery_deprecatedClass() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  A get x => this;
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.x);
//      ^^
// [diag.deprecatedMemberUseImplicitType] The implicitly referenced type 'A' is deprecated and shouldn't be used.
//       ^
// [diag.staticAccessToInstanceMember] Instance member 'x' can't be accessed using static access.
}
''');
  }

  test_dotShorthandPropertyAccess_recovery_instanceGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A get x => this;
}
void wantA(A _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  wantA(.x);
//       ^
// [diag.staticAccessToInstanceMember] Instance member 'x' can't be accessed using static access.
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_export() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
library a;
''');

    await resolveTestCodeWithDiagnostics(r'''
export 'package:aaa/a.dart';
// [diag.deprecatedMemberUse][column 1][length 28] 'package:aaa/a.dart' is deprecated and shouldn't be used.
''');
  }

  test_export_fromSamePackage() async {
    newFile('$testPackageLibPath/lib2.dart', r'''
@deprecated
library a;
''');

    await resolveTestCodeWithDiagnostics(r'''
export 'lib2.dart';
''');
  }

  test_export_inPart() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
library a;
''');
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
''',
      b: r'''
part of 'a.dart';
export 'package:aaa/a.dart';
// [diag.deprecatedMemberUse][column 1][length 28] 'package:aaa/a.dart' is deprecated and shouldn't be used.
''',
    });
  }

  test_export_inPart_nested() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
library a;
''');
    var a = getFile('$testPackageLibPath/a.dart');
    var b = getFile('$testPackageLibPath/b.dart');
    var c = getFile('$testPackageLibPath/c.dart');

    await resolveFilesWithDiagnostics({
      a: r'''
part 'b.dart';
''',
      b: r'''
part of 'a.dart';
part 'c.dart';
''',
      c: r'''
part of 'b.dart';
export 'package:aaa/a.dart';
// [diag.deprecatedMemberUse][column 1][length 28] 'package:aaa/a.dart' is deprecated and shouldn't be used.
''',
    });
  }

  test_extensionOverride() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
extension E on int {
  int get foo => 0;
}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

void f() {
  E(0).foo;
//^
// [diag.deprecatedMemberUse] 'E' is deprecated and shouldn't be used.
}
''');
  }

  test_field_implicitGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  int foo = 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo;
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_field_implicitSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  int foo = 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo = 0;
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_field_inDeprecatedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  int x = 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  @deprecated
  B() {
    x;
    x = 1;
  }
}
''');
  }

  test_forEachPartsWithIdentifier_deprecatedGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int get x => 0;

set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  for (x in [0]) {}
}
''');
  }

  test_forEachPartsWithIdentifier_deprecatedGetter_noSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int get x => 0;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  for (x in [0]) {}
//     ^
// [diag.undefinedUnqualifiedNameWriteGetterOnly] There's a getter 'x', but no setter.
}
''');
  }

  test_forEachPartsWithIdentifier_deprecatedGetterSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  for (x in [0]) {}
//     ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_forEachPartsWithIdentifier_deprecatedSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
int get x => 0;

@deprecated
set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  for (x in [0]) {}
//     ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_hideCombinator() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
// ignore: unused_import
import 'package:aaa/a.dart' hide A;
''');
  }

  test_import() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
library a;
''');

    await resolveTestCodeWithDiagnostics(r'''
// ignore:unused_import
import 'package:aaa/a.dart';
// [diag.deprecatedMemberUse][column 1][length 28] 'package:aaa/a.dart' is deprecated and shouldn't be used.
''');
  }

  test_incorrectlyNestedNamedParameterDeclaration() async {
    // This is a regression test; previously this code would cause an analyzer
    // crash in DeprecatedMemberUseVerifier.
    await resolveTestCodeWithDiagnostics(r'''
class C {
  final String x;
  final bool y;

  const C({
//      ^
// [diag.finalNotInitializedConstructor1] All final variables must be initialized, but 'y' isn't.
    required this.x,
    {this.y = false}
//  ^
// [diag.missingIdentifier] Expected an identifier.
// [diag.expectedToken] Expected to find '}'.
  });
}

const z = C(x: '');
''');
  }

  test_inDeprecatedClass() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
f() {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@deprecated
class C {
  m() {
    f();
  }
}
''');
  }

  test_inDeprecatedDefaultFormalParameter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class C {
  const C();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

f({@deprecated C? c = const C()}) {}
''');
  }

  test_inDeprecatedEnum() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
void f() {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@deprecated
enum E {
  one, two;

  void m() {
    f();
  }
}
''');
  }

  test_inDeprecatedExtension() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
void f() {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@deprecated
extension E on int {
  void m() {
    f();
  }
}
''');
  }

  test_inDeprecatedExtensionType() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
f() {}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

@deprecated
extension type E(int i) {
  m() {
    f();
  }
}
''');
  }

  test_inDeprecatedField() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class C {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class X {
  @deprecated
  C f;
  X(this.f);
}
''');
  }

  test_inDeprecatedFieldFormalParameter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class C {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A {
  Object? o;
  A({@deprecated C? this.o});
}
''');
  }

  test_inDeprecatedFunction() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
f() {}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

@deprecated
g() {
  f();
}
''');
  }

  test_inDeprecatedFunctionTypedFormalParameter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class C {}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
import 'package:aaa/a.dart';

f({@deprecated C? callback()?}) {}
''');
  }

  test_inDeprecatedLibrary() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
f() {}
''');
    await resolveTestCodeWithDiagnostics(r'''
@deprecated
library lib;
import 'package:aaa/a.dart';

class C {
  m() {
    f();
  }
}
''');
  }

  test_inDeprecatedMethod() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
f() {}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

class C {
  @deprecated
  m() {
    f();
  }
}
''');
  }

  test_inDeprecatedMethod_inDeprecatedClass() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
f() {}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

@deprecated
class C {
  @deprecated
  m() {
    f();
  }
}
''');
  }

  test_inDeprecatedMixin() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
f() {}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

@deprecated
mixin M {
  m() {
    f();
  }
}
''');
  }

  test_inDeprecatedSimpleFormalParameter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class C {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

f({@deprecated C? c}) {}
''');
  }

  test_inDeprecatedSuperFormalParameter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class C {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A {
  A({Object? o});
}
class B extends A {
  B({@deprecated C? super.o});
}
''');
  }

  test_inDeprecatedTopLevelVariable() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class C {}
var x = C();
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@deprecated
C v = x;
''');
  }

  test_indexExpression() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  operator[](int i) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  return a[1];
//       ^^^^
// [diag.deprecatedMemberUse] '[]' is deprecated and shouldn't be used.
}
''');
  }

  test_inEnum() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
void f() {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

enum E {
  one, two;

  void m() {
    f();
//  ^
// [diag.deprecatedMemberUse] 'f' is deprecated and shouldn't be used.
  }
}
''');
  }

  test_inExtension() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
void f() {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

extension E on int {
  void m() {
    f();
//  ^
// [diag.deprecatedMemberUse] 'f' is deprecated and shouldn't be used.
  }
}
''');
  }

  test_instanceCreation_deprecatedClass_deprecatedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  @deprecated
  A();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  A();
//^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
// [diag.deprecatedMemberUse] 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_instanceCreation_deprecatedClass_undeprecatedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  A();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  A();
//^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_instanceCreation_deprecatedClass_undeprecatedNamedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  A.a();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  A.a();
//^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_instanceCreation_namedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A.named(int i) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

f() {
  return new A.named(1);
//           ^^^^^^^
// [diag.deprecatedMemberUse] 'A.named' is deprecated and shouldn't be used.
}
''');
  }

  test_instanceCreation_undeprecatedClass_deprecatedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  A();
//^
// [diag.deprecatedMemberUse] 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_instanceCreation_undeprecatedClass_deprecatedConstructor_primary() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A() {
  @deprecated
  this;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  A();
//^
// [diag.deprecatedMemberUse] 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_instanceCreation_unnamedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A(int i) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

f() {
  return new A(1);
//           ^
// [diag.deprecatedMemberUse] 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_methodInvocation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  void foo() {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo();
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_methodInvocation_combinedSignature_covariance() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
abstract class A {
  void foo(covariant int x);
}

class B {
  @deprecated
  void foo(num x) {}
}

class C extends B implements A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(C c) {
  c.foo(0);
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_methodInvocation_combinedSignature_mergedType() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
abstract class A {
  Future<dynamic> foo();
}

class B {
  @deprecated
  Future<void> foo() async {}
}

class C extends B implements A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(C c) {
  c.foo();
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_methodInvocation_constantAnnotation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int f() => 0;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

var x = f();
//      ^
// [diag.deprecatedMemberUse] 'f' is deprecated and shouldn't be used.
''');
  }

  test_methodInvocation_constructorAnnotation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@Deprecated('0.9')
int f() => 0;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

var x = f();
//      ^
// [diag.deprecatedMemberUseWithMessage] 'f' is deprecated and shouldn't be used. 0.9.
''');
  }

  test_methodInvocation_constructorAnnotation_dot() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@Deprecated('0.9.')
int f() => 0;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

var x = f();
//      ^
// [diag.deprecatedMemberUseWithMessage] 'f' is deprecated and shouldn't be used. 0.9.
''');
  }

  test_methodInvocation_constructorAnnotation_exclamationMark() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@Deprecated(' Really! ')
int f() => 0;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

var x = f();
//      ^
// [diag.deprecatedMemberUseWithMessage] 'f' is deprecated and shouldn't be used. Really!
''');
  }

  test_methodInvocation_constructorAnnotation_onlyDot() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@Deprecated('.')
int f() => 0;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

var x = f();
//      ^
// [diag.deprecatedMemberUse] 'f' is deprecated and shouldn't be used.
''');
  }

  test_methodInvocation_constructorAnnotation_questionMark() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@Deprecated('Are you sure?')
int f() => 0;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

var x = f();
//      ^
// [diag.deprecatedMemberUseWithMessage] 'f' is deprecated and shouldn't be used. Are you sure?
''');
  }

  test_methodInvocation_fromSamePackage() async {
    newFile('$testPackageLibPath/lib2.dart', r'''
class A {
  @deprecated
  void foo() {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'lib2.dart';

void f(A a) {
  a.foo();
}
''');
  }

  test_methodInvocation_inDeprecatedConstructor() async {
    newFile('$testPackageLibPath/lib2.dart', r'''
@deprecated
void foo() {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'lib2.dart';
class A {
  @deprecated
  A() {
    foo();
  }
}
''');
  }

  test_methodInvocation_inDeprecatedPrimaryConstructor() async {
    newFile('$testPackageLibPath/lib2.dart', r'''
@deprecated
void foo() {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'lib2.dart';
class A() {
  @deprecated
  this {
    foo();
  }
}
''');
  }

  test_methodInvocation_nonUseKind() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @Deprecated.extend()
  void foo() {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo();
}
''');
  }

  test_methodInvocation_unrelatedAnnotation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @override
  void foo() {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo();
}
''');
  }

  test_methodInvocation_unresolvedReturnType() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  Unresolved foo() => throw 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo();
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_methodInvocation_withMessage() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @Deprecated('0.9')
  void foo() {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo();
//  ^^^
// [diag.deprecatedMemberUseWithMessage] 'foo' is deprecated and shouldn't be used. 0.9.
}
''');
  }

  test_mixin_inDeprecatedClassTypeAlias() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
mixin A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@deprecated
class B = Object with A;
''');
  }

  test_namedParameterMissingName() async {
    // This is a regression test; previously this code would cause an analyzer
    // crash in DeprecatedMemberUseVerifier.
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C({this.});
//         ^^^^^
// [diag.initializingFormalForNonExistentField] '' isn't a field in the enclosing class.
//              ^
// [diag.missingIdentifier] Expected an identifier.
}
var z = C(x: '');
//        ^
// [diag.undefinedNamedParameter] The named parameter 'x' isn't defined.
''');
  }

  test_operator() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  operator+(A a) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

f(A a, A b) {
  return a + b;
//         ^
// [diag.deprecatedMemberUse] '+' is deprecated and shouldn't be used.
}
''');
  }

  test_operator_increment() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A operator +(int _) => this;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a++;
// ^^
// [diag.deprecatedMemberUse] '+' is deprecated and shouldn't be used.
  ++a;
//^^
// [diag.deprecatedMemberUse] '+' is deprecated and shouldn't be used.
}
''');
  }

  test_operator_unary() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A operator -() => this;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  -(a);
//^
// [diag.deprecatedMemberUse] 'unary-' is deprecated and shouldn't be used.
}
''');
  }

  test_parameter_named() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
void f({@deprecated int x = 0}) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void g() => f(x: 1);
//            ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
''');
  }

  test_parameter_named_inAnnotation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class MyAnnotation {
  const MyAnnotation({@deprecated int? x});
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@MyAnnotation(x: 1)
//            ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
void g() {}
''');
  }

  test_parameter_named_inDefiningConstructor_asFieldFormalParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  int x;
  C({@deprecated this.x = 0});
}
''');
  }

  test_parameter_named_inDefiningConstructor_assertInitializer() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  C({@deprecated int y = 0}) : assert(y > 0);
}
''');
  }

  test_parameter_named_inDefiningConstructor_fieldInitializer() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  int x;
  C({@deprecated int y = 0}) : x = y;
}
''');
  }

  test_parameter_named_inDefiningConstructor_inFieldFormalParameter_notName() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {}

@deprecated
class B extends A {
  const B();
}

const B instance = const B();
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class C {
  final A a;
  C({B this.a = instance});
//   ^
// [diag.deprecatedMemberUse] 'B' is deprecated and shouldn't be used.
}
''');
  }

  test_parameter_named_inDefiningFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
f({@deprecated int x = 0}) => x;
''');
  }

  test_parameter_named_inDefiningLocalFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  m() {
    f({@deprecated int x = 0}) {
      return x;
    }
    return f();
  }
}
''');
  }

  test_parameter_named_inDefiningMethod() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  m({@deprecated int x = 0}) {
    return x;
  }
}
''');
  }

  test_parameter_named_inNestedLocalFunction() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  m({@deprecated int x = 0}) {
    f() {
      return x;
    }
    return f();
  }
}
''');
  }

  test_parameter_named_ofFunction() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
void foo({@deprecated int a}) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  foo(a: 0);
//    ^
// [diag.deprecatedMemberUse] 'a' is deprecated and shouldn't be used.
}
''');
  }

  test_parameter_named_ofMethod() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  void foo({@deprecated int a}) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo(a: 0);
//      ^
// [diag.deprecatedMemberUse] 'a' is deprecated and shouldn't be used.
}
''');
  }

  test_parameter_named_ofMethod_combinedSignature_covariance() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
abstract class A {
  void foo({covariant int? a});
}

class B {
  void foo({@deprecated num? a}) {}
}

class C extends B implements A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(C c) {
  c.foo(a: 0);
//      ^
// [diag.deprecatedMemberUse] 'a' is deprecated and shouldn't be used.
}
''');
  }

  test_parameter_namedInPrimaryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A({@deprecated int x = 0});
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

var x = A(x: 7);
//        ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
''');
  }

  test_parameter_positionalOptional() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  void foo([@deprecated int x = 0]) {}
}
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo(0);
//      ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_parameter_positionalOptional_inDeprecatedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
void foo([@deprecated int x = 0]) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A {
  @deprecated
  A() {
    foo(0);
  }
}
''');
  }

  test_parameter_positionalOptional_inDeprecatedFunction() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  void foo([@deprecated int x = 0]) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

@deprecated
void f(A a) {
  a.foo(0);
}
''');
  }

  test_parameter_positionalOptional_inDeprecatedPrimaryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
void foo([@deprecated int x = 0]) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A() {
  @deprecated
  this {
    foo(0);
  }
}
''');
  }

  test_parameter_positionalOptionalInPrimaryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A([@deprecated int x = 0]);
''');

    await resolveTestCodeWithDiagnostics('''
import 'package:aaa/a.dart';

var x = A(7);
//        ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
''');
  }

  test_parameter_positionalRequired() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  void foo(@deprecated int x) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo(0);
}
''');
  }

  test_parameterInSuper_explicitInvocation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B() : super(7);
//            ^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_parameterInSuper_explicitInvocation_inPrimaryConstructorBody() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B() extends A {
  this : super(7);
//             ^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_parameterInSuper_explicitInvocation_namedParameter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A({@deprecated int? p});
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B() : super(p: 7);
//            ^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_parameterInSuper_implicitArgument() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B([super.p]);
//   ^^^^^^^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_parameterInSuper_implicitArgument_alsoDeprecated() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B([@deprecated super.p]);
}
''');
  }

  test_parameterInSuper_implicitArgument_alsoDeprecated_inPrimaryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B([@deprecated super.p]) extends A;
''');
  }

  test_parameterInSuper_implicitArgument_explicitInvocation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A.named([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B([super.p]) : super.named();
//   ^^^^^^^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_parameterInSuper_implicitArgument_explicitInvocation_inPrimaryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A.named([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B([super.p]) extends A {
//       ^^^^^^^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
  this : super.named();
}
''');
  }

  test_parameterInSuper_implicitArgument_inPrimaryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B([super.p]) extends A;
//       ^^^^^^^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
''');
  }

  test_parameterInSuper_implicitInvocation_namedParameter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  A({@deprecated int? p});
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B({super.p});
//   ^^^^^^^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_parameterOfGenericFunctionType_inCommentReference() async {
    await resolveTestCodeWithDiagnostics(r'''
/// [x]
typedef F = void Function(@deprecated int x);
''');
  }

  test_postfixExpression_deprecatedGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int get x => 0;

set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x++;
//^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_postfixExpression_deprecatedNothing() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
int get x => 0;

set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x++;
}
''');
  }

  test_postfixExpression_deprecatedSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
int get x => 0;

@deprecated
set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x++;
//^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_prefixedIdentifier_identifier() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  static const foo = 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  A.foo;
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_prefixedIdentifier_identifier_combinedSignature_mergedType() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
abstract class A {
  Future<dynamic> get foo;
}

class B {
  @deprecated
  final Future<void> foo = Future.value();
}

class C extends B implements A {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(C c) {
  c.foo;
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_prefixedIdentifier_prefix() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {
  static const foo = 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  A.foo;
//^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
}
''');
  }

  test_prefixExpression_deprecatedGetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int get x => 0;

set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  ++x;
//  ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_prefixExpression_deprecatedSetter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
int get x => 0;

@deprecated
set x(int _) {}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  ++x;
//  ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_propertyAccess_super() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  int get foo => 0;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  void bar() {
    super.foo;
//        ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
  }
}
''');
  }

  test_redirectedConstructor_fromFactoryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
import 'package:test/test.dart';
class B extends A {
  @deprecated
  B();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A {
  factory A.two() = B;
//                  ^
// [diag.deprecatedMemberUse] 'B.new' is deprecated and shouldn't be used.
}
''');
  }

  test_redirectedParameter_redirectingFactoryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
import 'package:test/test.dart';
class B extends A {
  B([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A {
  factory A.two([int? p]) = B;
//               ^^^^^^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_redirectedParameter_redirectingFactoryConstructor_deprecatedFunctionTypedParameter() async {
    newFileWithLanguageFeatureDirective('$aaaPackageRootPath/lib/a.dart', r'''
// %before-language-feature: remove-old-function-syntax
import 'package:test/test.dart';
class B extends A {
  B([@deprecated void p()?]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
import 'package:aaa/a.dart';

class A {
  factory A.two([@deprecated void p()?]) = B;
}
''');
  }

  test_redirectedParameter_redirectingFactoryConstructor_deprecatedParameter() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
import 'package:test/test.dart';
class B extends A {
  B([@deprecated int? p]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A {
  factory A.two([@deprecated int? p]) = B;
}
''');
  }

  test_redirectedParameter_redirectingFactoryConstructor_functionTypedParameter() async {
    newFileWithLanguageFeatureDirective('$aaaPackageRootPath/lib/a.dart', r'''
// %before-language-feature: remove-old-function-syntax
import 'package:test/test.dart';
class B extends A {
  B([@deprecated void p()?]);
}
''');

    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
import 'package:aaa/a.dart';

class A {
  factory A.two([void p()?]) = B;
//               ^^^^^^^^^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_redirectedParameter_redirectingFactoryConstructor_named() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
import 'package:test/test.dart';
class B extends A {
  B({@deprecated int? p});
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A {
  factory A.two({int? p}) = B;
//               ^^^^^^
// [diag.deprecatedMemberUse] 'p' is deprecated and shouldn't be used.
}
''');
  }

  test_redirectingConstructorInvocation_namedParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A({@deprecated int a = 0}) {}
  A.named() : this(a: 0);
}
''');
  }

  test_setterInvocation() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  set foo(int _) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(A a) {
  a.foo = 0;
//  ^^^
// [diag.deprecatedMemberUse] 'foo' is deprecated and shouldn't be used.
}
''');
  }

  test_showCombinator() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
// ignore: unused_import
import 'package:aaa/a.dart' show A;
//                               ^
// [diag.deprecatedMemberUse] 'A' is deprecated and shouldn't be used.
''');
  }

  test_superConstructor_factoryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A();
  A.two();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  factory B() => B.two();
  B.two() : super.two();
}
''');
  }

  test_superConstructor_implicitCall() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B();
//^
// [diag.deprecatedMemberUseImplicitSuperConstructorInvocation] The implicitly invoked super constructor 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_superConstructor_implicitCall_namedConstructorWithBody() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B.named(int x) {
//^^^^^^^
// [diag.deprecatedMemberUseImplicitSuperConstructorInvocation] The implicitly invoked super constructor 'A.new' is deprecated and shouldn't be used.
    print(x);
  }
}
''');
  }

  test_superConstructor_implicitCall_withMessage() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @Deprecated('Use A.named instead')
  A();
  A.named();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B();
//^
// [diag.deprecatedMemberUseImplicitSuperConstructorInvocationWithMessage] The implicitly invoked super constructor 'A.new' is deprecated and shouldn't be used. Use A.named instead.

  B.explicit() : super();
//               ^^^^^
// [diag.deprecatedMemberUseWithMessage] 'A.new' is deprecated and shouldn't be used. Use A.named instead.
}
''');
  }

  test_superConstructor_namedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A.named(int _) {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B() : super.named(0) {}
//      ^^^^^^^^^^^
// [diag.deprecatedMemberUse] 'A.named' is deprecated and shouldn't be used.
}
''');
  }

  test_superConstructor_primaryConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A() {
  @deprecated
  this;
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B() : super();
//      ^^^^^
// [diag.deprecatedMemberUse] 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_superConstructor_redirectingConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A();
  A.two();
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B() : this.two();
  B.two() : super.two();
}
''');
  }

  test_superConstructor_unnamedConstructor() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
class A {
  @deprecated
  A() {}
}
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class B extends A {
  B() : super() {}
//      ^^^^^
// [diag.deprecatedMemberUse] 'A.new' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_argument() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  print(x);
//      ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_assignment_right() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(int a) {
  a = x;
//    ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_binaryExpression() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x + 1;
//^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_constructorFieldInitializer() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
const int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

class A {
  final int f;
  A() : f = x;
//          ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_expressionFunctionBody() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

int f() => x;
//         ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
''');
  }

  test_topLevelVariable_expressionStatement() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  x;
//^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_forElement_condition() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
var x = true;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  [for (;x;) 0];
//       ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_forStatement_condition() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
var x = true;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  for (;x;) {}
//      ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_ifElement_condition() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
var x = true;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  [if (x) 0];
//     ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_ifStatement_condition() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
var x = true;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  if (x) {}
//    ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_listLiteral() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  [x];
// ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_mapLiteralEntry() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  ({0: x, x: 0});
//     ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
//        ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_namedExpression() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void g({int a = 0}) {}
void f() {
  g(a: x);
//     ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_returnStatement() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

int f() {
  return x;
//       ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_setLiteral() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  ({x});
//  ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_spreadElement() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
var x = [0];
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  [...x];
//    ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_switchCase() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
const int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f(int a) {
  switch (a) {
    case x:
//       ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
      break;
  }
}
''');
  }

  test_topLevelVariable_switchCase_beforePatterns() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
const int x = 1;
''');
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: patterns
import 'package:aaa/a.dart';
void f(int a) {
  switch (a) {
    case x:
//       ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
      break;
  }
}
''');
  }

  test_topLevelVariable_switchStatement() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  switch (x) {}
//        ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_switchStatement_beforePatterns() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: patterns
import 'package:aaa/a.dart';
void f() {
  switch (x) {}
//        ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_unaryExpression() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
int x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  -x;
// ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_variableDeclaration_initializer() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
var x = 1;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  // ignore: unused_local_variable
  var v = x;
//        ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  test_topLevelVariable_whileStatement_condition() async {
    newFile('$aaaPackageRootPath/lib/a.dart', r'''
@deprecated
var x = true;
''');

    await resolveTestCodeWithDiagnostics(r'''
import 'package:aaa/a.dart';

void f() {
  while (x) {}
//       ^
// [diag.deprecatedMemberUse] 'x' is deprecated and shouldn't be used.
}
''');
  }

  @override
  void verifyCreatedCollection() {
    super.verifyCreatedCollection();
    assertPackageConfigWorkspaceFor(testFile);
  }
}
