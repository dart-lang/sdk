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
    defineReflectiveTests(OldFunctionTypedParameterTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class OldFunctionTypedParameterTest extends ParserDiagnosticsTest {
  @override
  FeatureSet get testFeatureSet => FeatureSet.fromEnableFlags2(
    sdkLanguageVersion: ExperimentStatus.currentVersion,
    flags: [Feature.remove_old_function_syntax.enableString],
  );

  test_anonymousFunction() {
    parseTestCodeWithDiagnostics(r'''
var f = (int g(String s)) {};
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_constructor() {
    parseTestCodeWithDiagnostics(r'''
class A {
  A(int f(String s));
//      ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_constructor_extensionType() {
    parseTestCodeWithDiagnostics(r'''
extension type A(int it) {
  A.named(int f(String s)) : it = 0;
//            ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_constructor_factory() {
    parseTestCodeWithDiagnostics(r'''
class A {
  factory A(int f(String s)) => throw 0;
//              ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_covariant() {
    parseTestCodeWithDiagnostics(r'''
class A {
  void foo(covariant int f(String s)) {}
//                       ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_declaring_final() {
    parseTestCodeWithDiagnostics(r'''
class A(final int f(String s));
//                ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_declaring_final_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
class A(final T f<T>(T t));
//              ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_declaring_var() {
    parseTestCodeWithDiagnostics(r'''
class A(var int f(String s));
//              ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_fieldFormalParameter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class A {
  final Function f;
  A(int this.f(String s));
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');

    var node = parseResult.findNode.fieldFormalParameter('this.f');
    assertParsedNodeText(node, r'''
FieldFormalParameter
  type: NamedType
    name: int
  thisKeyword: this
  period: .
  name: f
  functionTypedSuffix: FunctionTypedFormalParameterSuffix
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: String
          name: s
      rightParenthesis: )
    formalParameters(v1): FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: String
        name: s
      rightParenthesis: )
''');
  }

  test_fieldFormalParameter_beforeFeature_final() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {
  final Function f;
  A(final this.f());
//  ^^^^^
// [diag.functionTypedParameterVar] Function-typed parameters can't specify 'const', 'final' or 'var' in place of a return type.
// [diag.extraneousModifier] Can't have modifier 'final' here.
}
''');
  }

  test_fieldFormalParameter_beforeFeature_final_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {
  final Function f;
  A(final this.f<T>(T t));
//  ^^^^^
// [diag.functionTypedParameterVar] Function-typed parameters can't specify 'const', 'final' or 'var' in place of a return type.
// [diag.extraneousModifier] Can't have modifier 'final' here.
}
''');
  }

  test_fieldFormalParameter_beforeFeature_primaryConstructor_final() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A(final this.f()) {
//      ^^^^^
// [diag.functionTypedParameterVar] Function-typed parameters can't specify 'const', 'final' or 'var' in place of a return type.
//            ^^^^
// [diag.initializingDeclaringParameter] Declaring parameters can't be initializing.
  final Function f;
}
''');
  }

  test_fieldFormalParameter_const() {
    parseTestCodeWithDiagnostics(r'''
class A {
  final Function f;
  A(const this.f());
//  ^^^^^
// [diag.extraneousModifier] Can't have modifier 'const' here.
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_fieldFormalParameter_final() {
    parseTestCodeWithDiagnostics(r'''
class A {
  final Function f;
  A(final this.f());
//  ^^^^^
// [diag.extraneousModifier] Can't have modifier 'final' here.
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_fieldFormalParameter_final_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
class A {
  final Function f;
  A(final this.f<T>(T t));
//  ^^^^^
// [diag.extraneousModifier] Can't have modifier 'final' here.
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_fieldFormalParameter_noType() {
    parseTestCodeWithDiagnostics(r'''
class A {
  final Function f;
  A(this.f());
//       ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_fieldFormalParameter_nullable() {
    parseTestCodeWithDiagnostics(r'''
class A {
  final Function? f;
  A(this.f()?);
//       ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_fieldFormalParameter_primaryConstructor() {
    parseTestCodeWithDiagnostics(r'''
class A(this.f()) {
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
  final Function f;
}
''');
  }

  test_fieldFormalParameter_primaryConstructor_final() {
    parseTestCodeWithDiagnostics(r'''
class A(final this.f()) {
//            ^^^^
// [diag.initializingDeclaringParameter] Declaring parameters can't be initializing.
//                 ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
  final Function f;
}
''');
  }

  test_fieldFormalParameter_primaryConstructor_var() {
    parseTestCodeWithDiagnostics(r'''
class A(var this.f()) {
//          ^^^^
// [diag.initializingDeclaringParameter] Declaring parameters can't be initializing.
//               ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
  final Function f;
}
''');
  }

  test_fieldFormalParameter_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
class A {
  final Function f;
  A(T this.f<T>(T t));
//         ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_fieldFormalParameter_var() {
    parseTestCodeWithDiagnostics(r'''
class A {
  final Function f;
  A(var this.f());
//  ^^^
// [diag.extraneousModifier] Can't have modifier 'var' here.
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_functionType_parameter() {
    parseTestCodeWithDiagnostics(r'''
void foo(void Function(int g(String s)) f) {}
//                          ^
// [diag.invalidInlineFunctionType] Inline function types can't be used for parameters in a generic function type.
''');
  }

  test_functionType_parameter_nested() {
    parseTestCodeWithDiagnostics(r'''
void foo(void Function(int g(String h())) f) {}
//                          ^
// [diag.invalidInlineFunctionType] Inline function types can't be used for parameters in a generic function type.
//                                  ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_genericFunctionType() {
    parseTestCodeWithDiagnostics(r'''
void foo(int Function(String s) f) {}
''');
  }

  test_genericFunctionType_incomplete() {
    parseTestCodeWithDiagnostics(r'''
void f(int Function(
//                  ^
// [diag.missingIdentifier][column 21][length 0] Expected an identifier.
// [diag.missingFunctionBody][column 21][length 0] A function body must be provided.
// [diag.expectedToken][column 21][length 1] Expected to find ')'.
''');
  }

  test_genericFunctionType_noIdentifier() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
f(Function(void)) {}
//              ^
// [diag.missingIdentifier] Expected an identifier.
''');

    var f = parseResult.findNode.topLevelFunctionDeclaration('f');
    var node = f.formalParameters.allFormalParameters.single;
    assertParsedNodeText(node, r'''
RegularFormalParameter
  type: GenericFunctionType
    functionKeyword: Function
    parameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: void
      rightParenthesis: )
    parameters(v1): FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: void
      rightParenthesis: )
  name: <empty> <synthetic>
''');
  }

  test_incomplete_beforeMethod() {
    parseTestCodeWithDiagnostics(r'''
class C { m( int a(b) => 0; }
//               ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
//                    ^
// [diag.expectedToken] Expected to find ')'.
''');
  }

  test_localFunction() {
    parseTestCodeWithDiagnostics(r'''
void foo() {
  void bar(int f(String s)) {}
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_method() {
    parseTestCodeWithDiagnostics(r'''
class A {
  void foo(int f(String s)) {}
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_method_enum() {
    parseTestCodeWithDiagnostics(r'''
enum E {
  v;
  void foo(int f(String s)) {}
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_method_extension() {
    parseTestCodeWithDiagnostics(r'''
extension E on int {
  void foo(int f(String s)) {}
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_method_extensionType() {
    parseTestCodeWithDiagnostics(r'''
extension type E(int it) {
  void foo(int f(String s)) {}
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_method_mixin() {
    parseTestCodeWithDiagnostics(r'''
mixin M {
  void foo(int f(String s)) {}
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_method_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
class A {
  void foo(T f<T>(T t)) {}
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_missingName() {
    parseTestCodeWithDiagnostics(r'''
void foo(<T>()) {}
//       ^
// [diag.missingIdentifier] Expected an identifier.
''');
  }

  test_missingName_this() {
    parseTestCodeWithDiagnostics(r'''
class A {
  A(this.());
//       ^
// [diag.missingIdentifier] Expected an identifier.
}
''');
  }

  test_missingRightParenthesis() {
    parseTestCodeWithDiagnostics(r'''
void foo(int f(String s {}
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
//                      ^
// [diag.expectedToken] Expected to find ')'.
''');
  }

  test_missingRightParenthesis_nullable() {
    parseTestCodeWithDiagnostics(r'''
void foo(int f(String s ?
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
//                      ^
// [diag.expectedToken] Expected to find ')'.
//                       ^
// [diag.missingFunctionBody][column 26][length 0] A function body must be provided.
// [diag.expectedToken][column 26][length 1] Expected to find ')'.
''');
  }

  test_nested() {
    parseTestCodeWithDiagnostics(r'''
void foo(int f(String g(bool b))) {}
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
//                    ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_primaryConstructor() {
    parseTestCodeWithDiagnostics(r'''
class A(int f(String s));
//          ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_primaryConstructor_enum() {
    parseTestCodeWithDiagnostics(r'''
enum E(int f(String s)) {
//         ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
  v(0);
}
''');
  }

  test_representation_extensionType() {
    parseTestCodeWithDiagnostics(r'''
extension type E(int f(String s)) {}
//                   ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_setter() {
    parseTestCodeWithDiagnostics(r'''
set foo(int f(String s)) {}
//          ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_superFormalParameter() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
class A {
  A(int super.f(String s));
//            ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');

    var node = parseResult.findNode.superFormalParameter('super.f');
    assertParsedNodeText(node, r'''
SuperFormalParameter
  type: NamedType
    name: int
  superKeyword: super
  period: .
  name: f
  functionTypedSuffix: FunctionTypedFormalParameterSuffix
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: String
          name: s
      rightParenthesis: )
    formalParameters(v1): FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: String
        name: s
      rightParenthesis: )
''');
  }

  test_superFormalParameter_beforeFeature_final() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A {
  A(final super.f());
//  ^^^^^
// [diag.functionTypedParameterVar] Function-typed parameters can't specify 'const', 'final' or 'var' in place of a return type.
// [diag.extraneousModifier] Can't have modifier 'final' here.
}
''');
  }

  test_superFormalParameter_beforeFeature_primaryConstructor_final() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
class A(final super.f()) extends B;
//      ^^^^^
// [diag.functionTypedParameterVar] Function-typed parameters can't specify 'const', 'final' or 'var' in place of a return type.
//            ^^^^^
// [diag.superInitializingDeclaringParameter] Declaring parameters can't be super parameters.
''');
  }

  test_superFormalParameter_const() {
    parseTestCodeWithDiagnostics(r'''
class A {
  A(const super.f());
//  ^^^^^
// [diag.extraneousModifier] Can't have modifier 'const' here.
//              ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_superFormalParameter_final() {
    parseTestCodeWithDiagnostics(r'''
class A {
  A(final super.f());
//  ^^^^^
// [diag.extraneousModifier] Can't have modifier 'final' here.
//              ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_superFormalParameter_primaryConstructor() {
    parseTestCodeWithDiagnostics(r'''
class A(super.f()) extends B;
//            ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_superFormalParameter_primaryConstructor_final() {
    parseTestCodeWithDiagnostics(r'''
class A(final super.f()) extends B;
//            ^^^^^
// [diag.superInitializingDeclaringParameter] Declaring parameters can't be super parameters.
//                  ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_superFormalParameter_primaryConstructor_var() {
    parseTestCodeWithDiagnostics(r'''
class A(var super.f()) extends B;
//          ^^^^^
// [diag.superInitializingDeclaringParameter] Declaring parameters can't be super parameters.
//                ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_superFormalParameter_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
class A {
  A(T super.f<T>(T t));
//          ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_superFormalParameter_var() {
    parseTestCodeWithDiagnostics(r'''
class A {
  A(var super.f());
//  ^^^
// [diag.extraneousModifier] Can't have modifier 'var' here.
//            ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
}
''');
  }

  test_topLevelFunction() {
    var parseResult = parseTestCodeWithDiagnostics(r'''
void foo(int f(String s)) {}
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');

    var node = parseResult.findNode.regularFormalParameter('f(');
    assertParsedNodeText(node, r'''
RegularFormalParameter
  type: NamedType
    name: int
  name: f
  functionTypedSuffix: FunctionTypedFormalParameterSuffix
    formalParameters: FormalParameterList
      leftParenthesis: (
      requiredPositionalFormalParameters
        RegularFormalParameter
          type: NamedType
            name: String
          name: s
      rightParenthesis: )
    formalParameters(v1): FormalParameterList
      leftParenthesis: (
      parameter: RegularFormalParameter
        type: NamedType
          name: String
        name: s
      rightParenthesis: )
''');
  }

  test_topLevelFunction_beforeFeature() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
void foo(int f(String s)) {}
''');
  }

  test_topLevelFunction_beforeFeature_final() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
void foo(final f()) {}
//       ^^^^^
// [diag.functionTypedParameterVar] Function-typed parameters can't specify 'const', 'final' or 'var' in place of a return type.
// [diag.extraneousModifier] Can't have modifier 'final' here.
''');
  }

  test_topLevelFunction_beforeFeature_final_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
void foo(final f<T>(T t)) {}
//       ^^^^^
// [diag.functionTypedParameterVar] Function-typed parameters can't specify 'const', 'final' or 'var' in place of a return type.
// [diag.extraneousModifier] Can't have modifier 'final' here.
''');
  }

  test_topLevelFunction_beforeFeature_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
void foo(T f<T>(T t)) {}
''');
  }

  test_topLevelFunction_const() {
    parseTestCodeWithDiagnostics(r'''
void foo(const f()) {}
//       ^^^^^
// [diag.extraneousModifier] Can't have modifier 'const' here.
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_final() {
    parseTestCodeWithDiagnostics(r'''
void foo(final f()) {}
//       ^^^^^
// [diag.extraneousModifier] Can't have modifier 'final' here.
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_final_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
void foo(final f<T>(T t)) {}
//       ^^^^^
// [diag.extraneousModifier] Can't have modifier 'final' here.
//             ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_noReturnType() {
    parseTestCodeWithDiagnostics(r'''
void foo(f()) {}
//       ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_nullable() {
    parseTestCodeWithDiagnostics(r'''
void foo(int f(String s)?) {}
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_optionalNamed() {
    parseTestCodeWithDiagnostics(r'''
void foo({int f(String s)?}) {}
//            ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_optionalNamed_required() {
    parseTestCodeWithDiagnostics(r'''
void foo({required int f(String s)}) {}
//                     ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_optionalPositional_defaultValue() {
    parseTestCodeWithDiagnostics(r'''
void foo([int f(String s)? = null]) {}
//            ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_typeParameters() {
    parseTestCodeWithDiagnostics(r'''
void foo(T f<T>(T t)) {}
//         ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_topLevelFunction_var() {
    parseTestCodeWithDiagnostics(r'''
void foo(var f()) {}
//       ^^^
// [diag.extraneousModifier] Can't have modifier 'var' here.
//           ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }

  test_typedef_parameter() {
    parseTestCodeWithDiagnostics(r'''
typedef void G(int f(String s));
//           ^
// [diag.oldFunctionTypedef] The old syntax for function typedefs is no longer supported.
//                 ^
// [diag.oldFunctionTypedParameter] The old syntax for function-typed parameters is no longer supported.
''');
  }
}
