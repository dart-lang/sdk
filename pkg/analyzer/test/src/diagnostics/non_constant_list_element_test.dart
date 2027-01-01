// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NonConstantListElementTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class NonConstantListElementTest extends PubPackageResolutionTest {
  test_const_ifElement_thenElseFalse_finalElse() async {
    await resolveTestCodeWithDiagnostics('''
final dynamic a = 0;
var v = const [if (1 < 0) 0 else a];
//                               ^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_ifElement_thenElseFalse_finalThen() async {
    await resolveTestCodeWithDiagnostics('''
final dynamic a = 0;
var v = const [if (1 < 0) a else 0];
//                        ^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_ifElement_thenElseTrue_finalElse() async {
    await resolveTestCodeWithDiagnostics('''
final dynamic a = 0;
var v = const [if (1 > 0) 0 else a];
//                               ^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_ifElement_thenElseTrue_finalThen() async {
    await resolveTestCodeWithDiagnostics('''
final dynamic a = 0;
var v = const [if (1 > 0) a else 0];
//                        ^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_ifElement_thenFalse_constThen() async {
    await resolveTestCodeWithDiagnostics('''
const dynamic a = 0;
var v = const [if (1 < 0) a];
''');
  }

  test_const_ifElement_thenFalse_deferredPrefix_constructorTearOff() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A.named();
}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' deferred as p;

const a = [if (false) p.A.named];
//                    ^^^^^^^^^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_ifElement_thenFalse_deferredPrefix_typeLiteral() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' deferred as p;

const a = [if (false) p.A];
//                    ^^^
// [diag.deadCode] Dead code.
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_ifElement_thenFalse_finalThen() async {
    await resolveTestCodeWithDiagnostics('''
final dynamic a = 0;
var v = const [if (1 < 0) a];
//                        ^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_ifElement_thenTrue_constThen() async {
    await resolveTestCodeWithDiagnostics('''
const dynamic a = 0;
var v = const [if (1 > 0) a];
''');
  }

  test_const_ifElement_thenTrue_finalThen() async {
    await resolveTestCodeWithDiagnostics('''
final dynamic a = 0;
var v = const [if (1 > 0) a];
//                        ^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_topVar() async {
    await resolveTestCodeWithDiagnostics('''
final dynamic a = 0;
var v = const [a];
//             ^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_const_topVar_nested() async {
    await resolveTestCodeWithDiagnostics(r'''
final dynamic a = 0;
var v = const [a + 1];
//             ^
// [diag.nonConstantListElement] The values in a const list literal must be constants.
''');
  }

  test_invalidNamedRead() async {
    await resolveTestCodeWithDiagnostics(r'''
const x = [foo];
//         ^^^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'foo'.
''');
  }

  test_invalidNamedRead_ifElement_false() async {
    await resolveTestCodeWithDiagnostics(r'''
const c = false;
const x = [if (c) foo else 0];
//                ^^^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'foo'.
''');
  }

  test_invalidNamedRead_ifElement_true() async {
    await resolveTestCodeWithDiagnostics(r'''
const c = true;
const x = [if (c) foo else 0];
//                ^^^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'foo'.
''');
  }

  test_invalidNamedRead_ifElement_unknown() async {
    await resolveTestCodeWithDiagnostics(r'''
const c = identical(0, 0.0);
const x = [if (c) foo else 0];
//                ^^^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'foo'.
''');
  }

  test_nonConst_topVar() async {
    await resolveTestCodeWithDiagnostics('''
final dynamic a = 0;
var v = [a];
''');
  }
}
