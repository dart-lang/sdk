// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';
import '../dart/resolution/node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConstructorBodyTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class ConstructorBodyTest extends PubPackageResolutionTest {
  test_class_inBodyConstructor_constFactory_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
  const factory C.named() {
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
    return const C();
  }
}
''');
  }

  test_class_inBodyConstructor_constFactory_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const factory C();
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//              ^
// [diag.factoryWithoutBody] A non-redirecting 'factory' constructor must have a body.
}
''');
  }

  test_class_inBodyConstructor_constFactory_emptyBody_augmentation_redirecting() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C.named();
  const factory();
}

augment class C {
  augment const factory() = C.named;
}
''');
  }

  test_class_inBodyConstructor_constFactory_emptyBody_beforeAugmentations() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: augmentations
class C {
  const factory C();
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//                 ^
// [diag.missingFunctionBody] A function body must be provided.
}
''');
  }

  test_class_inBodyConstructor_constFactory_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const factory C() => null;
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//                     ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'C.new' because it has a return type of 'C'.
}
''');
  }

  test_class_inBodyConstructor_constFactory_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external const factory C() {}
//                       ^
// [diag.bodyMightCompleteNormally] The body might complete normally, causing 'null' to be returned, but the return type, 'C', is a potentially non-nullable type.
//                           ^
// [diag.externalFactoryWithBody] External factories can't have a body.
}
''');
  }

  test_class_inBodyConstructor_constFactory_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external const factory C();
}
''');
  }

  test_class_inBodyConstructor_constFactory_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external const factory C() => null;
//                           ^^
// [diag.externalFactoryWithBody] External factories can't have a body.
//                              ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'C.new' because it has a return type of 'C'.
}
''');
  }

  test_class_inBodyConstructor_constFactory_redirecting() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
  const factory C.named() = C;
}
''');
  }

  test_class_inBodyConstructor_constFactory_redirecting_unresolved() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const factory C.named() = Unresolved;
//                          ^^^^^^^^^^
// [diag.redirectToNonClass] The name 'Unresolved' isn't a type and can't be used in a redirected constructor.
}
''');
  }

  test_class_inBodyConstructor_constGenerative_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C() {}
//          ^
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_class_inBodyConstructor_constGenerative_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
}
''');
  }

  test_class_inBodyConstructor_constGenerative_emptyBody_hasAssert() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C() : assert(true);
}
''');
  }

  test_class_inBodyConstructor_constGenerative_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
  const C.named() => C();
//                ^^
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                ^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
}
''');
  }

  test_class_inBodyConstructor_constGenerative_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external const C() {}
//                   ^
// [diag.externalMethodWithBody] An external or native method can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_class_inBodyConstructor_constGenerative_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external const C();
}
''');
  }

  test_class_inBodyConstructor_constGenerative_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external const C() => null;
//                   ^^
// [diag.externalMethodWithBody] An external or native method can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                   ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                      ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'C.new' because it has a return type of 'C'.
}
''');
  }

  test_class_inBodyConstructor_constGenerativeRedirecting_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
  const C.named() : this() {}
//                         ^
// [diag.redirectingConstructorWithBody] Redirecting constructors can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_class_inBodyConstructor_constGenerativeRedirecting_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
  const C.named() : this();
}
''');
  }

  test_class_inBodyConstructor_constGenerativeRedirecting_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
  const C.named() : this() => null;
//                         ^^
// [diag.redirectingConstructorWithBody] Redirecting constructors can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                         ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                            ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'C.named' because it has a return type of 'C'.
}
''');
  }

  test_class_inBodyConstructor_factory_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external factory C() {}
//                 ^
// [diag.bodyMightCompleteNormally] The body might complete normally, causing 'null' to be returned, but the return type, 'C', is a potentially non-nullable type.
//                     ^
// [diag.externalFactoryWithBody] External factories can't have a body.
}
''');
  }

  test_class_inBodyConstructor_factory_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external factory C();
}
''');
  }

  test_class_inBodyConstructor_factory_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external factory C() => null;
//                     ^^
// [diag.externalFactoryWithBody] External factories can't have a body.
//                        ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'C.new' because it has a return type of 'C'.
}
''');
  }

  test_class_inBodyConstructor_factory_factoryHead_named_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory named();
  augment factory named() => throw 0;
}
''');
  }

  test_class_inBodyConstructor_factory_factoryHead_named_augmentation_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory named();
//^^^^^^^^^^^^^
// [diag.factoryNotCompleteAfterAugmentations] The factory constructor 'named' must have a body or redirection after all augmentations are applied.
  augment factory named();
}
''');
  }

  test_class_inBodyConstructor_factory_factoryHead_named_external_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  external factory named();
}
''');
  }

  test_class_inBodyConstructor_factory_factoryHead_named_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory named() => throw 0;
}
''');
  }

  test_class_inBodyConstructor_factory_factoryHead_named_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory named();
//^^^^^^^^^^^^^
// [diag.factoryWithoutBody] A non-redirecting 'factory' constructor must have a body.
}
''');
  }

  test_class_inBodyConstructor_factory_factoryHead_unnamed_augmentation_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory ();
//^^^^^^^
// [diag.factoryNotCompleteAfterAugmentations] The factory constructor 'new' must have a body or redirection after all augmentations are applied.
  augment factory ();
}
''');
  }

  test_class_inBodyConstructor_factory_factoryHead_unnamed_hasBody_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A._();
  factory () => A._();
//^^^^^^^
// [context 1] The complete declaration is here.
  augment factory () => A._();
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_factory_factoryHead_unnamed_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory ();
//^^^^^^^
// [diag.factoryWithoutBody] A non-redirecting 'factory' constructor must have a body.
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_named_augmentation_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory A.named();
//        ^^^^^^^
// [diag.factoryNotCompleteAfterAugmentations] The factory constructor 'named' must have a body or redirection after all augmentations are applied.
  augment factory A.named();
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_named_external_noBody_beforeAugmentations() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: augmentations
class A {
  external factory A.named();
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_named_hasBody_beforeAugmentations() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: augmentations
class A {
  factory A.named() => throw 0;
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_named_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory A.named();
//        ^^^^^^^
// [diag.factoryWithoutBody] A non-redirecting 'factory' constructor must have a body.
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_named_noBody_beforeAugmentations() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: augmentations
class A {
  factory A.named();
//                 ^
// [diag.missingFunctionBody] A function body must be provided.
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_unnamed_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A._();
  factory A();
  augment factory A() => A._();
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_unnamed_hasBody_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A._();
  factory A() => A._();
//        ^
// [context 1] The complete declaration is here.
  augment factory A() => A._();
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_unnamed_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  factory A();
//        ^
// [diag.factoryWithoutBody] A non-redirecting 'factory' constructor must have a body.
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_unnamed_noBody_beforeAugmentations() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: augmentations
class A {
  factory A();
//           ^
// [diag.missingFunctionBody] A function body must be provided.
}
''');
  }

  test_class_inBodyConstructor_factory_typeName_unnamed_redirecting_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A._();
  factory A() = A._;
//        ^
// [context 1] The complete declaration is here.
  augment factory A() => A._();
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_generative_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external C() {}
//             ^
// [diag.externalMethodWithBody] An external or native method can't have a body.
}
''');
  }

  test_class_inBodyConstructor_generative_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external C();
}
''');
  }

  test_class_inBodyConstructor_generative_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class C {
  external C() => null;
//             ^^
// [diag.externalMethodWithBody] An external or native method can't have a body.
//             ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'C.new' because it has a return type of 'C'.
}
''');
  }

  test_class_inBodyConstructor_generative_newHead_unnamed_hasBody_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  new () {}
//^^^
// [context 1] The complete declaration is here.
  augment new () {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_generative_unnamed_assertInitializer_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A() : assert(true);
//^
// [context 1] The complete declaration is here.
  augment A() {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_generative_unnamed_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
  augment A() {}
}
''');
  }

  test_class_inBodyConstructor_generative_unnamed_augmentation_hasBody_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
  augment A() {}
//        ^
// [context 1] The complete declaration is here.
  augment A() {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_generative_unnamed_fieldFormalParameter_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  final int x;
  A(this.x);
//^
// [context 1] The complete declaration is here.
  augment A(int x) {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_generative_unnamed_fieldInitializer_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  final int x;
  A() : x = 0;
//^
// [context 1] The complete declaration is here.
  augment A() {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_generative_unnamed_hasBody_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A() {}
//^
// [context 1] The complete declaration is here.
  augment A() {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_inBodyConstructor_generative_unnamed_superFormalParameter_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int x);
}
class B extends A {
  B(super.x);
//^
// [context 1] The complete declaration is here.
  augment B(int x) {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
//        ^
// [diag.implicitSuperInitializerMissingArguments] The implicitly invoked unnamed constructor from 'A' has required parameters.
}
''');
  }

  test_class_primaryConstructor_assertInitializer_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A() {
//    ^
// [context 1] The complete declaration is here.
  this : assert(true);
}
augment class A {
  augment A() {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_primaryConstructor_const_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class const C() {
  this {}
//     ^
// [diag.constPrimaryConstructorWithBlockBody] The body part of a constant primary constructor can't have a block body.
}
''');
  }

  test_class_primaryConstructor_const_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class const C() {
  this;
}
''');
  }

  test_class_primaryConstructor_const_emptyBody_hasAssert() async {
    await resolveTestCodeWithDiagnostics(r'''
class const C() {
  this : assert(true);
}
''');
  }

  test_class_primaryConstructor_const_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class const C() {
  this => null;
//     ^^
// [diag.constPrimaryConstructorWithExpressionBody] The body part of a constant primary constructor can't have an expression body.
}
''');
  }

  test_class_primaryConstructor_const_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class const C() {}
''');
  }

  test_class_primaryConstructor_declaringFormalParameter_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A(final int x) {}
//    ^
// [context 1] The complete declaration is here.
augment class A {
  augment A(int x) {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_primaryConstructor_declaringFormalParameter_augmentation_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A(final int x);

augment class A {
  augment A(int x);
}
''');
  }

  test_class_primaryConstructor_emptyBody_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A() {
  this;
}
augment class A {
  augment A() {}
}
''');
  }

  test_class_primaryConstructor_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A() {
  this => 0;
//     ^^
// [diag.primaryConstructorBodyWithExpressionBody] A primary constructor body can't use '=>'.
}
''');
  }

  test_class_primaryConstructor_fieldFormalParameter_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A(this.x) {
//    ^
// [context 1] The complete declaration is here.
  final int x;
}
augment class A {
  augment A(int x) {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_class_primaryConstructor_formalParameter_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A(int x);

augment class A {
  augment A(int x) {}
}
''');
  }

  test_class_primaryConstructor_modifier_async() async {
    await resolveTestCodeWithDiagnostics(r'''
class A() {
  this async {}
//     ^^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'async'.
}
''');
  }

  test_class_primaryConstructor_modifier_asyncStar() async {
    await resolveTestCodeWithDiagnostics(r'''
class A() {
  this async* {}
//     ^^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'async*'.
}
''');
  }

  test_class_primaryConstructor_modifier_syncStar() async {
    await resolveTestCodeWithDiagnostics(r'''
class A() {
  this sync* {}
//     ^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'sync*'.
}
''');
  }

  test_class_primaryConstructor_nothing_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A() {}

augment class A {
  augment A() {}
}
''');
  }

  test_class_primaryConstructor_superFormalParameter_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class B {
  B(int x);
}
class A(super.x) extends B {}
//    ^
// [context 1] The complete declaration is here.
augment class A {
  augment A(int x) {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
//        ^
// [diag.implicitSuperInitializerMissingArguments] The implicitly invoked unnamed constructor from 'B' has required parameters.
}
''');
  }

  test_class_primaryConstructor_thisBody_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
class A() {
//    ^
// [context 1] The complete declaration is here.
  this {}
}
augment class A {
  augment A() {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_enum_inBodyConstructor_constFactory_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  const factory E.named() {
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
    return v;
  }
}
''');
  }

  test_enum_inBodyConstructor_constFactory_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  const factory E.named();
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//              ^^^^^^^
// [diag.factoryWithoutBody] A non-redirecting 'factory' constructor must have a body.
}
''');
  }

  test_enum_inBodyConstructor_constFactory_emptyBody_beforeAugmentations() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: augmentations
enum E {
  v;
  const E();
  const factory E.named();
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//                       ^
// [diag.missingFunctionBody] A function body must be provided.
}
''');
  }

  test_enum_inBodyConstructor_constFactory_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  const factory E.named() => null;
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//                           ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_enum_inBodyConstructor_constFactory_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  external const factory E.named() {}
//                       ^^^^^^^
// [diag.bodyMightCompleteNormally] The body might complete normally, causing 'null' to be returned, but the return type, 'E', is a potentially non-nullable type.
//                                 ^
// [diag.externalFactoryWithBody] External factories can't have a body.
}
''');
  }

  test_enum_inBodyConstructor_constFactory_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  external const factory E.named();
}
''');
  }

  test_enum_inBodyConstructor_constFactory_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  external const factory E.named() => null;
//                                 ^^
// [diag.externalFactoryWithBody] External factories can't have a body.
//                                    ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_enum_inBodyConstructor_constFactory_redirecting() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  const factory E.named() = E;
//                          ^
// [diag.invalidReferenceToGenerativeEnumConstructor] Generative enum constructors can only be used to create an enum constant.
}
''');
  }

  test_enum_inBodyConstructor_constGenerative_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E() {}
//          ^
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_enum_inBodyConstructor_constGenerative_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
}
''');
  }

  test_enum_inBodyConstructor_constGenerative_emptyBody_hasAssert() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E() : assert(true);
}
''');
  }

  test_enum_inBodyConstructor_constGenerative_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  const E.named() => null;
//        ^^^^^
// [diag.unusedElement] The declaration 'E.named' isn't referenced.
//                ^^
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                   ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_enum_inBodyConstructor_constGenerative_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  external const E() {}
//                   ^
// [diag.externalMethodWithBody] An external or native method can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_enum_inBodyConstructor_constGenerative_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  external const E();
}
''');
  }

  test_enum_inBodyConstructor_constGenerative_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  external const E() => null;
//                   ^^
// [diag.externalMethodWithBody] An external or native method can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                   ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                      ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.new' because it has a return type of 'E'.
}
''');
  }

  test_enum_inBodyConstructor_constGenerativeRedirecting_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v1, v2.named();
  const E();
  const E.named() : this() {}
//                         ^
// [diag.redirectingConstructorWithBody] Redirecting constructors can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_enum_inBodyConstructor_constGenerativeRedirecting_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v1, v2.named();
  const E();
  const E.named() : this();
}
''');
  }

  test_enum_inBodyConstructor_constGenerativeRedirecting_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v1, v2.named();
  const E();
  const E.named() : this() => null;
//                         ^^
// [diag.redirectingConstructorWithBody] Redirecting constructors can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                         ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                            ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_enum_inBodyConstructor_factory_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  external factory E.named() {}
//                 ^^^^^^^
// [diag.bodyMightCompleteNormally] The body might complete normally, causing 'null' to be returned, but the return type, 'E', is a potentially non-nullable type.
//                           ^
// [diag.externalFactoryWithBody] External factories can't have a body.
}
''');
  }

  test_enum_inBodyConstructor_factory_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  external factory E.named();
}
''');
  }

  test_enum_inBodyConstructor_factory_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E {
  v;
  const E();
  external factory E.named() => null;
//                           ^^
// [diag.externalFactoryWithBody] External factories can't have a body.
//                              ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_enum_primaryConstructor_assertInitializer_augmentation_assertInitializer() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E(int x) {
//   ^
// [context 1] The complete declaration is here.
  v(0);
  this : assert(true);
}
augment enum E {;
  augment E(int x) : assert(true);
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }

  test_enum_primaryConstructor_const_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum const E() {
  v;
  this {}
//     ^
// [diag.constPrimaryConstructorWithBlockBody] The body part of a constant primary constructor can't have a block body.
}
''');
  }

  test_enum_primaryConstructor_const_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum const E() {
  v;
  this;
}
''');
  }

  test_enum_primaryConstructor_const_emptyBody_hasAssert() async {
    await resolveTestCodeWithDiagnostics(r'''
enum const E() {
  v;
  this : assert(true);
}
''');
  }

  test_enum_primaryConstructor_const_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum const E() {
  v;
  this => null;
//     ^^
// [diag.constPrimaryConstructorWithExpressionBody] The body part of a constant primary constructor can't have an expression body.
}
''');
  }

  test_enum_primaryConstructor_const_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum const E() {
  v;
}
''');
  }

  test_enum_primaryConstructor_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E() {
  v;
  this => 0;
//     ^^
// [diag.constPrimaryConstructorWithExpressionBody] The body part of a constant primary constructor can't have an expression body.
}
''');
  }

  test_enum_primaryConstructor_formalParameter_augmentation_hasInitializer() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E(int x) {
  v(0);
}
augment enum E {;
  augment E(int x) : assert(true);
}
''');
  }

  test_enum_primaryConstructor_modifier_async() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E() {
  v;
  this async {}
//     ^^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'async'.
//           ^
// [diag.constPrimaryConstructorWithBlockBody] The body part of a constant primary constructor can't have a block body.
}
''');
  }

  test_enum_primaryConstructor_modifier_asyncStar() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E() {
  v;
  this async* {}
//     ^^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'async*'.
//            ^
// [diag.constPrimaryConstructorWithBlockBody] The body part of a constant primary constructor can't have a block body.
}
''');
  }

  test_enum_primaryConstructor_modifier_syncStar() async {
    await resolveTestCodeWithDiagnostics(r'''
enum E() {
  v;
  this sync* {}
//     ^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'sync*'.
//           ^
// [diag.constPrimaryConstructorWithBlockBody] The body part of a constant primary constructor can't have a block body.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory named() => A();
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_noOnDeclaration() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A? {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_noOnDeclaration_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}
extension E on A? {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_noOnDeclaration_multiple() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A? {
  factory foo() => throw 0;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
  factory bar() => throw 0;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_noOnDeclaration_redirecting() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A? {
  factory named() = A;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
extension E on A<dynamic> {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<dynamic>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A<T extends A<T>> {}
extension E on A<dynamic> {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_extensionType() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A<T extends A<T>>(int it) {}
extension E on A<dynamic> {
//               ^^^^^^^
// [diag.typeArgumentNotMatchingBounds] 'dynamic' doesn't conform to the bound 'A<dynamic>' of the type parameter 'T'.
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<dynamic>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_functionTypeWithNever() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends void Function(int)> {}
extension E on A<void Function(Never)> {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<void Function(Never)>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_multiple() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
extension E on A<dynamic> {
  factory foo() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<dynamic>' can't declare constructors.
  factory bar() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<dynamic>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_notFBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {}
extension E on A<Object?> {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<Object?>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_nullable() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
extension E on A<dynamic>? {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_rawType() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
extension E on A {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<A<dynamic>>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_redirecting() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
extension E on A<dynamic> {
  factory named() = A<Never>;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<dynamic>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notRegularBounded_typeAlias() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
typedef B<T extends A<T>> = A<T>;
extension E on B<dynamic> {
  factory named() => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'B<dynamic>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_notWellBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
extension E on A<int> {
//             ^^^^^^
// [context 1] The inverted type 'A<int>' is also not regular-bounded, so the type is not well-bounded.
//               ^^^
// [diag.typeArgumentNotMatchingBounds][context 1] 'int' doesn't conform to the bound 'A<int>' of the type parameter 'T'.
  factory named() => throw 0;
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_regularBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
class B extends A<B> {}
extension E on A<B> {
  factory named() => throw 0;
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_regularBounded_typeArgument() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
class B<T> {}
extension E on B<A<dynamic>> {
  factory named() => throw 0;
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_regularBounded_typeParameter() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
extension E<T extends A<T>> on A<T> {
  factory named() => throw 0;
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_unresolvedOnType() async {
    await resolveTestCodeWithDiagnostics(r'''
extension E on Unresolved {
//             ^^^^^^^^^^
// [diag.undefinedClass] Undefined class 'Unresolved'.
  factory named() => throw 0;
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_named_wrongNumberOfTypeArguments() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends num> {}
extension E on A<int, int> {
//             ^^^^^^^^^^^
// [diag.wrongNumberOfTypeArguments] The type 'A' is declared with 1 type parameters, but 2 type arguments were given.
  factory named() => throw 0;
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory A() => throw 0;
//        ^
// [diag.extensionFactoryInvalidNameOnDeclaration] Factory constructors in extensions can't have the same name as the extended type.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}
extension E on A {
  factory A() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

extension E on prefix.A {
  factory A() => throw 0;
//        ^
// [diag.extensionFactoryInvalidNameOnDeclaration] Factory constructors in extensions can't have the same name as the extended type.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended_nullable() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A? {
  factory A() => throw 0;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended_private() async {
    await resolveTestCodeWithDiagnostics(r'''
class _A {}
extension E on _A {
  factory _A() => throw 0;
//        ^^
// [diag.extensionFactoryInvalidNameOnDeclaration] Factory constructors in extensions can't have the same name as the extended type.
// [diag.unusedElement] The declaration 'E._A' isn't referenced.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended_private_otherLibrary() async {
    newFile('$testPackageLibPath/a.dart', r'''
class _A {}
typedef X = _A;
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';

extension E on X {
  factory _A() => throw 0;
//        ^^
// [diag.unusedElement] The declaration 'E._A' isn't referenced.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended_redirecting() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory A() = A;
//        ^
// [diag.extensionFactoryInvalidNameOnDeclaration] Factory constructors in extensions can't have the same name as the extended type.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended_typedef() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
typedef X = A;
extension E on X {
  factory A() => throw 0;
//        ^
// [diag.extensionFactoryInvalidNameOnDeclaration] Factory constructors in extensions can't have the same name as the extended type.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtended_unnamedExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension on A {
  factory A() => throw 0;
//        ^
// [diag.extensionFactoryInvalidNameOnDeclaration] Factory constructors in extensions can't have the same name as the extended type.
// [diag.unusedElement] The declaration 'A' isn't referenced.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory E() => throw 0;
//        ^
// [diag.extensionFactoryInvalidNameExtension] Factory constructors in extensions can't have the same name as the extension.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtension_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}
extension E on A {
  factory E() => throw 0;
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtension_noOnDeclaration() async {
    await resolveTestCodeWithDiagnostics(r'''
extension E on int? {
  factory E() => throw 0;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
//        ^
// [diag.extensionFactoryInvalidNameExtension] Factory constructors in extensions can't have the same name as the extension.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsExtensionAndExtended() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

extension A on prefix.A {
  factory A() => throw 0;
//        ^
// [diag.extensionFactoryInvalidNameExtension] Factory constructors in extensions can't have the same name as the extension.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_sameAsTypedef() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
typedef X = A;
extension E on X {
  factory X() => throw 0;
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_unnamed() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory () => throw 0;
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_unnamed_noOnDeclaration() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A? {
  factory () => throw 0;
//^^^^^^^
// [diag.extensionFactoryWithoutOnDeclaration] Extensions can declare constructors only if they extend a class, enum, extension type, or mixin.
}
''');
  }

  test_extension_inBodyConstructor_factory_factoryHead_unnamed_notRegularBounded() async {
    await resolveTestCodeWithDiagnostics(r'''
class A<T extends A<T>> {}
extension E on A<dynamic> {
  factory () => throw 0;
//^^^^^^^
// [diag.extensionFactoryNotRegularBounded] Extensions of the super-bounded type 'A<dynamic>' can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extended_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory A.named() => A();
//        ^
// [diag.extensionFactoryWithTypeName] Factory constructors in extensions can't be declared with a type name.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extended_named_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}
extension E on A {
  factory A.named() => A();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extended_new() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory A.new() => A();
//        ^
// [diag.extensionFactoryWithTypeName] Factory constructors in extensions can't be declared with a type name.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extended_new_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}
extension E on A {
  factory A.new() => A();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extended_sameAsExtended() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory A.A() => A();
//        ^
// [diag.extensionFactoryWithTypeName] Factory constructors in extensions can't be declared with a type name.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extension_named() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory E.named() => A();
//        ^
// [diag.extensionFactoryWithTypeName] Factory constructors in extensions can't be declared with a type name.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extension_named_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}
extension E on A {
  factory E.named() => A();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extension_new() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory E.new() => A();
//        ^
// [diag.extensionFactoryWithTypeName] Factory constructors in extensions can't be declared with a type name.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extension_new_beforeStaticExtensions() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: static-extensions
class A {}
extension E on A {
  factory E.new() => A();
//^^^^^^^
// [diag.extensionDeclaresConstructor] Extensions can't declare constructors.
}
''');
  }

  test_extension_inBodyConstructor_factory_typeName_extension_sameAsExtension() async {
    await resolveTestCodeWithDiagnostics(r'''
class A {}
extension E on A {
  factory E.E() => A();
//        ^
// [diag.extensionFactoryWithTypeName] Factory constructors in extensions can't be declared with a type name.
}
''');
  }

  test_extensionType_inBodyConstructor_constFactory_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const factory E.named() {
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
    return const E(0);
  }
}
''');
  }

  test_extensionType_inBodyConstructor_constFactory_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const factory E.named();
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//              ^^^^^^^
// [diag.factoryWithoutBody] A non-redirecting 'factory' constructor must have a body.
}
''');
  }

  test_extensionType_inBodyConstructor_constFactory_emptyBody_beforeAugmentations() async {
    await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: augmentations
extension type const E(int it) {
  const factory E.named();
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//                       ^
// [diag.missingFunctionBody] A function body must be provided.
}
''');
  }

  test_extensionType_inBodyConstructor_constFactory_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const factory E.named() => null;
//^^^^^
// [diag.constFactory] Only redirecting factory constructors can be declared to be 'const'.
//                           ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_extensionType_inBodyConstructor_constFactory_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external const factory E.named() {}
//                       ^^^^^^^
// [diag.bodyMightCompleteNormally] The body might complete normally, causing 'null' to be returned, but the return type, 'E', is a potentially non-nullable type.
//                                 ^
// [diag.externalFactoryWithBody] External factories can't have a body.
}
''');
  }

  test_extensionType_inBodyConstructor_constFactory_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external const factory E.named();
}
''');
  }

  test_extensionType_inBodyConstructor_constFactory_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external const factory E.named() => null;
//                                 ^^
// [diag.externalFactoryWithBody] External factories can't have a body.
//                                    ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_extensionType_inBodyConstructor_constFactory_redirecting() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const factory E.named(int i) = E;
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerative_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const E.named() : it = 0 {}
//                         ^
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerative_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const E.named() : it = 0;
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerative_emptyBody_hasAssert() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const E.named() : it = 0, assert(true);
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerative_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const E.named() : it = 0 => E(0);
//                         ^^
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                         ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerative_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external const E.named() {}
//                         ^
// [diag.externalMethodWithBody] An external or native method can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerative_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external const E.named();
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerative_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external const E.named() => null;
//                         ^^
// [diag.externalMethodWithBody] An external or native method can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                         ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                            ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerativeRedirecting_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const E.named() : this(0) {}
//                          ^
// [diag.redirectingConstructorWithBody] Redirecting constructors can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerativeRedirecting_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const E.named() : this(0);
}
''');
  }

  test_extensionType_inBodyConstructor_constGenerativeRedirecting_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  const E.named() : this(0) => null;
//                          ^^
// [diag.redirectingConstructorWithBody] Redirecting constructors can't have a body.
// [diag.constConstructorWithBody] Const constructors can't have a body.
//                          ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                             ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_extensionType_inBodyConstructor_factory_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external factory E.named() {}
//                 ^^^^^^^
// [diag.bodyMightCompleteNormally] The body might complete normally, causing 'null' to be returned, but the return type, 'E', is a potentially non-nullable type.
//                           ^
// [diag.externalFactoryWithBody] External factories can't have a body.
}
''');
  }

  test_extensionType_inBodyConstructor_factory_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external factory E.named();
}
''');
  }

  test_extensionType_inBodyConstructor_factory_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  external factory E.named() => null;
//                           ^^
// [diag.externalFactoryWithBody] External factories can't have a body.
//                              ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_extensionType_inBodyConstructor_generative_external_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type E(int it) {
  external E.named() {}
//                   ^
// [diag.externalMethodWithBody] An external or native method can't have a body.
}
''');
  }

  test_extensionType_inBodyConstructor_generative_external_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type E(int it) {
  external E.named();
}
''');
  }

  test_extensionType_inBodyConstructor_generative_external_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type E(int it) {
  external E.named() => null;
//                   ^^
// [diag.externalMethodWithBody] An external or native method can't have a body.
//                   ^^^^^^^^
// [diag.returnInGenerativeConstructor] Constructors can't return values.
//                      ^^^^
// [diag.returnOfInvalidTypeFromConstructor] A value of type 'Null' can't be returned from the constructor 'E.named' because it has a return type of 'E'.
}
''');
  }

  test_extensionType_primaryConstructor_const_blockBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  this {}
//     ^
// [diag.constPrimaryConstructorWithBlockBody] The body part of a constant primary constructor can't have a block body.
}
''');
  }

  test_extensionType_primaryConstructor_const_emptyBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  this;
}
''');
  }

  test_extensionType_primaryConstructor_const_emptyBody_hasAssert() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  this : assert(true);
}
''');
  }

  test_extensionType_primaryConstructor_const_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {
  this => null;
//     ^^
// [diag.constPrimaryConstructorWithExpressionBody] The body part of a constant primary constructor can't have an expression body.
}
''');
  }

  test_extensionType_primaryConstructor_const_noBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type const E(int it) {}
''');
  }

  test_extensionType_primaryConstructor_expressionBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A(int x) {
  this => 0;
//     ^^
// [diag.primaryConstructorBodyWithExpressionBody] A primary constructor body can't use '=>'.
}
''');
  }

  test_extensionType_primaryConstructor_modifier_async() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A(int x) {
  this async {}
//     ^^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'async'.
}
''');
  }

  test_extensionType_primaryConstructor_modifier_asyncStar() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A(int x) {
  this async* {}
//     ^^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'async*'.
}
''');
  }

  test_extensionType_primaryConstructor_modifier_syncStar() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A(int x) {
  this sync* {}
//     ^^^^
// [diag.primaryConstructorBodyWithModifier] A primary constructor body can't have the modifier 'sync*'.
}
''');
  }

  test_extensionType_primaryConstructor_representationField_augmentation_hasBody() async {
    await resolveTestCodeWithDiagnostics(r'''
extension type A(int it) {}
//             ^
// [context 1] The complete declaration is here.
augment extension type A {
  augment A(int it) {}
//^^^^^^^
// [diag.constructorAlreadyComplete][context 1] The augmentation can't provide a body, initializers, or initializing formal or super formal parameters because the constructor is already complete.
}
''');
  }
}
