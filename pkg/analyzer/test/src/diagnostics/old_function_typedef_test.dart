// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/src/dart/analysis/experiments.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/node_text_expectations.dart';
import 'parser_diagnostics.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(OldFunctionTypedefTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class OldFunctionTypedefTest extends ParserDiagnosticsTest {
  @override
  FeatureSet get testFeatureSet => FeatureSet.fromEnableFlags2(
    sdkLanguageVersion: ExperimentStatus.currentVersion,
    flags: [Feature.remove_old_function_syntax.enableString],
  );

  test_beforeFeature() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
typedef int F(String s);
''');
  }

  test_builtInName() {
    parseTestCodeWithDiagnostics(r'''
typedef void dynamic();
//           ^^^^^^^
// [diag.expectedIdentifierButGotKeyword] 'dynamic' can't be used as an identifier because it's a keyword.
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');
  }

  test_genericTypeAlias_functionType() {
    parseTestCodeWithDiagnostics(r'''
typedef F = int Function(String s);
''');
  }

  test_genericTypeAlias_missingFunctionKeyword() {
    parseTestCodeWithDiagnostics(r'''
typedef F = int (String s);
//              ^
// [diag.expectedToken] Expected to find 'Function'.
''');
  }

  test_genericTypeAlias_nonFunctionType() {
    parseTestCodeWithDiagnostics(r'''
typedef F = List<int>;
''');
  }

  test_incomplete_beforeFunction() {
    parseTestCodeWithDiagnostics(r'''
class A {}
class B extends A {}

typedef T

main() {
// [diag.oldFunctionTypedef][column 1][length 4] The old syntax for function typedefs is no longer supported.
//   ^
// [diag.expectedToken] Expected to find ';'.
//     ^
// [diag.expectedExecutable] Expected a method, getter, setter or operator declaration.
  Function<
}
''');
  }

  test_missingParameterList() {
    parseTestCodeWithDiagnostics(r'''
typedef int F;
//           ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');
  }

  test_missingParameterList_noReturnType() {
    parseTestCodeWithDiagnostics(r'''
typedef F;
//       ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');
  }

  test_missingParameterList_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
typedef int F<T>;
//              ^
// [diag.missingTypedefParameters] Typedefs must specify the type that they alias.
''');
  }

  test_missingRightParenthesis() {
    parseTestCodeWithDiagnostics(r'''
typedef int F(String s;
//          ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
  }

  test_missingSemicolon() {
    parseTestCodeWithDiagnostics(r'''
typedef int F(String s)
//          ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
//                    ^
// [diag.expectedToken] Expected to find ';'.
var v = 0;
''');
  }

  test_name_typeName() {
    parseTestCodeWithDiagnostics(r'''
typedef int (String s);
//      ^^^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');
  }

  test_noReturnType() {
    parseTestCodeWithDiagnostics(r'''
typedef F(String s);
//      ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');
  }

  test_returnType() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
typedef int F(String s);
//          ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');

    var node = parseResult.findNode.functionTypeAlias('F');
    assertParsedNodeText(node, r'''
FunctionTypeAlias2
  typedefKeyword: typedef
  returnType: NamedType
    name: int
  name: F
  parameters: FormalParameterList
    leftParenthesis: (
    requiredPositionalFormalParameters
      RegularFormalParameter
        type: NamedType
          name: String
        name: s
    rightParenthesis: )
  semicolon: ;
V1: FunctionTypeAlias
  typedefKeyword: typedef
  returnType: NamedType
    name: int
  name: F
  parameters: FormalParameterList
    leftParenthesis: (
    parameter: RegularFormalParameter
      type: NamedType
        name: String
      name: s
    rightParenthesis: )
  semicolon: ;
''');
  }

  test_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
typedef T F<T>(T t);
//        ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
''');
  }
}
