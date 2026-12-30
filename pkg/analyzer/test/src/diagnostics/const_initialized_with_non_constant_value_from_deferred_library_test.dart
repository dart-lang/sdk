// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(
      ConstInitializedWithNonConstantValueFromDeferredLibraryTest,
    );
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ConstInitializedWithNonConstantValueFromDeferredLibraryTest
    extends PubPackageResolutionTest {
  test_constructorTearOff_generic() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  A.named();
}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' deferred as p;

const a = p.A.named;
//          ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }

  test_constructorTearOff_generic_inferTypeFromContext() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  A.named();
}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';
import 'a.dart' deferred as p;

const A<int> Function() a = p.A.named;
//                            ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }

  test_constructorTearOff_generic_withTypeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  A.named();
}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' deferred as p;

const a = p.A<int>.named;
//          ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }

  test_constructorTearOff_notGeneric() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A.named();
}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' deferred as p;

const a = p.A.named;
//          ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }

  test_constructorTearOff_onDeclaration() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
import 'a.dart';

extension E<T> on A<T> {
  factory named() => throw 0;
}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' deferred as p;
import 'b.dart';

const a = p.A.named;
//          ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }

  test_constructorTearOff_typeAlias() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  A.named();
}

typedef X<T> = A<T>;
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' deferred as p;

const a = p.X.named;
//          ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }

  test_constructorTearOff_unresolved() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' deferred as p;

const a = p.A.named;
//          ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
//            ^^^^^
// [diag.undefinedStaticMemberReadNotFoundConstant] The class 'A' doesn't have a static member or constructor named 'named'.
''');
  }

  test_deferred() async {
    newFile('$testPackageLibPath/lib1.dart', '''
library lib1;
const V = 1;
''');
    await resolveTestCodeWithDiagnostics(r'''
library root;
import 'lib1.dart' deferred as a;
const B = a.V;
//          ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }

  test_nested() async {
    newFile('$testPackageLibPath/lib1.dart', '''
library lib1;
const V = 1;
''');
    await resolveTestCodeWithDiagnostics(r'''
library root;
import 'lib1.dart' deferred as a;
const B = a.V + 1;
//          ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }

  test_staticMethod_ofExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
import '' deferred as self;
//     ^^
// [diag.deferredImportOfExtension] Deferred library imports must hide all extension declarations.
extension E on int {
  static int f(String s) => 7;
}
const g = self.E.f;
//             ^
// [diag.constInitializedWithNonConstantValueFromDeferredLibrary] Constant values from a deferred library can't be used to initialize a 'const' variable.
''');
  }
}
