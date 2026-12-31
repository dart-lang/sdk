// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/src/dart/analysis/session_helper.dart';
import 'package:analyzer/src/dart/ast/ast.dart' show V1Ast;
import 'package:analyzer/src/dart/element/element.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../resolution/context_collection_resolution.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AnalysisSessionHelperTest);
  });
}

@reflectiveTest
class AnalysisSessionHelperTest extends PubPackageResolutionTest {
  late final AnalysisSessionHelper helper;

  @override
  void setUp() {
    super.setUp();
    var session = contextFor(testFile).currentSession;
    helper = AnalysisSessionHelper(session);
  }

  test_getClass_defined() async {
    var file = newFile('$testPackageLibPath/c.dart', r'''
class C {}
int v = 0;
''');
    String uri = file.toUri().toString();

    var element = (await helper.getClass(uri, 'C'))!;
    expect(element.displayName, 'C');
  }

  test_getClass_defined_notClass() async {
    var file = newFile('$testPackageLibPath/c.dart', r'''
int v = 0;
''');
    String uri = file.toUri().toString();

    var element = await helper.getClass(uri, 'v');
    expect(element, isNull);
  }

  test_getClass_exported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var bFile = newFile('$testPackageLibPath/b.dart', r'''
export 'a.dart';
''');
    String bUri = bFile.toUri().toString();

    var element = (await helper.getClass(bUri, 'A'))!;
    expect(element.displayName, 'A');
  }

  test_getClass_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var bFile = newFile('$testPackageLibPath/b.dart', r'''
import 'a.dart';
''');
    String bUri = bFile.toUri().toString();

    var element = await helper.getClass(bUri, 'A');
    expect(element, isNull);
  }

  @V1Ast('Tests the V1 projection.')
  test_getElementDeclaration_class() async {
    var unitResult = await resolveTestCode(r'''
class A {}
''');
    var element = unitResult.findElement.class_('A');
    var result = (await helper.getFragmentDeclaration(element.firstFragment))!;
    var node = result.node as ClassDeclaration;
    expect(node.namePart.typeName.lexeme, 'A');
  }

  test_getElementDeclaration_class_v2() async {
    var unitResult = await resolveTestCode(r'''
class A {}
''');
    var element = unitResult.findElement.class_('A');
    var result = (await helper.getFragmentDeclaration2(element.firstFragment))!;
    var node = result.node as ClassDeclaration2;
    expect(node.namePart.typeName.lexeme, 'A');
  }

  @V1Ast('Tests the V1 projection.')
  test_getElementDeclaration_dynamic() async {
    var unitResult = await resolveTestCode('');
    var element = unitResult.typeProvider.dynamicType.element!;
    var result = await helper.getFragmentDeclaration(element.firstFragment);
    expect(result, isNull);
  }

  test_getElementDeclaration_dynamic_v2() async {
    var unitResult = await resolveTestCode('');
    var element = unitResult.typeProvider.dynamicType.element!;
    var result = await helper.getFragmentDeclaration2(element.firstFragment);
    expect(result, isNull);
  }

  @V1Ast('Tests the V1 projection.')
  test_getElementDeclaration_functionTypeFormalParameter_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo(void Function(int a) f) {}
''');
    var unitResult = await resolveTestCode(r'''
import 'a.dart';
''');
    var foo = unitResult.findElement
        .importFind('package:test/a.dart')
        .topFunction('foo');
    var type = foo.formalParameters.single.type as FunctionType;
    var fragment = type.formalParameters.single.firstFragment;
    var result = await helper.getFragmentDeclaration(fragment);
    expect(result, isNull);
  }

  test_getElementDeclaration_functionTypeFormalParameter_imported_v2() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo(void Function(int a) f) {}
''');
    var unitResult = await resolveTestCode(r'''
import 'a.dart';
''');
    var foo = unitResult.findElement
        .importFind('package:test/a.dart')
        .topFunction('foo');
    var type = foo.formalParameters.single.type as FunctionType;
    var fragment = type.formalParameters.single.firstFragment;
    var result = await helper.getFragmentDeclaration2(fragment);
    expect(result, isNull);
  }

  test_getResolvedUnitByElement() async {
    var result = await resolveTestCode(r'''
class A {}
class B {}
''');
    var element = result.findNode
        .classDeclaration('A')
        .declaredFragment!
        .element;
    var resolvedUnit = (await helper.getResolvedUnitByElement(element))!;
    expect(resolvedUnit.unit.declarations2, hasLength(2));
  }

  test_getResolvedUnitByFragment() async {
    var a = newFile('$testPackageLibPath/a.dart', r'''
part of 'test.dart';
augment class A {}
''');

    var result = await resolveTestCode(r'''
part 'a.dart';
class A {}
''');
    var firstFragment = result.findNode.classDeclaration('A').declaredFragment!;

    var firstUnit = await helper.getResolvedUnitByFragment(firstFragment);
    expect(firstUnit!.path, testFile.path);

    var nextFragment = firstFragment.nextFragment!;
    var nextUnit = await helper.getResolvedUnitByFragment(nextFragment);
    expect(nextUnit!.path, a.path);
  }

  test_getResolvedUnitByFragment_noLibraryFragment() async {
    var fragment = DynamicElementImpl.instance.firstFragment;
    expect(await helper.getResolvedUnitByFragment(fragment), isNull);
  }

  test_getTopLevelPropertyAccessor_defined_getter() async {
    var file = newFile('$testPackageLibPath/test.dart', r'''
int get a => 0;
''');
    String uri = file.toUri().toString();

    var element = (await helper.getTopLevelPropertyAccessor(uri, 'a'))!;
    expect(element.kind, ElementKind.GETTER);
    expect(element.displayName, 'a');
  }

  test_getTopLevelPropertyAccessor_defined_setter() async {
    var file = newFile('$testPackageLibPath/test.dart', r'''
set a(_) {}
''');
    String uri = file.toUri().toString();

    var element = (await helper.getTopLevelPropertyAccessor(uri, 'a='))!;
    expect(element.kind, ElementKind.SETTER);
    expect(element.displayName, 'a');
  }

  test_getTopLevelPropertyAccessor_defined_variable() async {
    var file = newFile('$testPackageLibPath/test.dart', r'''
int a;
''');
    String uri = file.toUri().toString();

    var element = (await helper.getTopLevelPropertyAccessor(uri, 'a'))!;
    expect(element.kind, ElementKind.GETTER);
    expect(element.displayName, 'a');
  }

  test_getTopLevelPropertyAccessor_exported() async {
    newFile('$testPackageLibPath/a.dart', r'''
int a;
''');
    var bFile = newFile('$testPackageLibPath/b.dart', r'''
export 'a.dart';
''');
    String bUri = bFile.toUri().toString();

    var element = (await helper.getTopLevelPropertyAccessor(bUri, 'a'))!;
    expect(element.kind, ElementKind.GETTER);
    expect(element.displayName, 'a');
  }

  test_getTopLevelPropertyAccessor_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
int a;
''');
    var bFile = newFile('$testPackageLibPath/b.dart', r'''
import 'a.dart';
''');
    String bUri = bFile.toUri().toString();

    var element = await helper.getTopLevelPropertyAccessor(bUri, 'a');
    expect(element, isNull);
  }

  test_getTopLevelPropertyAccessor_notDefined() async {
    var file = newFile('$testPackageLibPath/test.dart', r'''
int a;
''');
    String uri = file.toUri().toString();

    var element = await helper.getTopLevelPropertyAccessor(uri, 'b');
    expect(element, isNull);
  }

  test_getTopLevelPropertyAccessor_notPropertyAccessor() async {
    var file = newFile('$testPackageLibPath/test.dart', r'''
int a() {}
''');
    String uri = file.toUri().toString();

    var element = await helper.getTopLevelPropertyAccessor(uri, 'a');
    expect(element, isNull);
  }
}
